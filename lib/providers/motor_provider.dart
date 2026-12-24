import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/analytics_model.dart';
import '../models/motor_models.dart';
import '../models/motor_state.dart' show AppLanguage;
import '../models/notification_model.dart';
import '../models/schedule_entry.dart';
import '../services/motor_api_client.dart';
import '../services/voice_service.dart';

class MotorProvider extends ChangeNotifier {
  final MotorApiClient apiClient;
  final VoiceService voiceService;

  SimulatorState _simulatorState = SimulatorState(
    motorStatus: 'OFF',
    powerStatus: 'AVAILABLE',
    autoCycleEnabled: true,
    cycleIntervalSeconds: 30,
    nextToggleInSeconds: 30,
  );

  List<HistoryEntry> _history = [];
  List<AppNotification> _notifications = [];
  int _unreadNotificationCount = 0;
  bool _isLoading = false;
  bool _isBackendOnline = false;
  String _userTranscript = '';
  String _assistantReply = '';
  String _feedbackMessage = 'Tap to speak';
  String? _safetyAlertMessage;
  bool _wasMotorRunning = false;
  AppLanguage _currentLanguage = AppLanguage.marathi;
  Timer? _pollTimer;
  Timer? _countdownTimer;
  bool _isListeningVoice = false;
  String _pendingVoiceTranscript = '';
  Timer? _silenceTimer;
  DateTime? _lastVoiceTapTime;
  bool _isVoiceToggling = false;

  ElectricalState? _electricalState;
  List<ScenarioItem> _availableScenarios = [];
  String _currentScenarioId = 'V01';

  // Schedule slots synced with Go backend (/api/v1/schedules) with offline fallback
  List<ScheduleEntry> _schedules = [
    const ScheduleEntry(
      id: 'sch_morning',
      name: 'Morning Watering Slot',
      motorId: 'main',
      motorName: 'Main Pump (5.0 HP)',
      startHour: 6,
      startIsPm: false,
      stopHour: 10,
      stopIsPm: false,
      days: {'Mon', 'Tue', 'Wed', 'Thu', 'Fri'},
      enabled: true,
    ),
    const ScheduleEntry(
      id: 'sch_evening',
      name: 'Evening Drip Cycle',
      motorId: 'main',
      motorName: 'Main Pump (5.0 HP)',
      startHour: 5,
      startIsPm: true,
      stopHour: 8,
      stopIsPm: true,
      days: {'Mon', 'Wed', 'Fri', 'Sun'},
      enabled: false,
    ),
  ];

  Map<String, dynamic>? _lastDiagnosticResult;
  AnalyticsData? _analyticsData;
  String _analyticsRange = 'today';

  MotorProvider({
    MotorApiClient? apiClient,
    VoiceService? voiceService,
  })  : apiClient = apiClient ?? MotorApiClient(),
        voiceService = voiceService ?? VoiceService() {
    this.voiceService.cloudTtsFetcher = (text, lang) async {
      if (!_isBackendOnline) return null;
      return this.apiClient.synthesizeSpeech(text, language: lang);
    };
  }

  // Getters
  SimulatorState get simulatorState => _simulatorState;
  List<HistoryEntry> get history => _history;
  List<AppNotification> get notifications => _notifications;
  int get unreadNotificationCount => _unreadNotificationCount;
  bool get isAutoStartEnabled => _simulatorState.autoStartEnabled;
  bool get isLoading => _isLoading;
  bool get isBackendOnline => _isBackendOnline;
  bool get isListening => _isListeningVoice || voiceService.isListening;
  String get userTranscript => _userTranscript;
  String get assistantReply => _assistantReply;
  String get feedbackMessage => _feedbackMessage;
  String? get safetyAlertMessage => _safetyAlertMessage;
  AppLanguage get currentLanguage => _currentLanguage;
  String get baseUrl => apiClient.baseUrl;
  String get sessionId => apiClient.sessionId;
  ElectricalState? get electricalState => _electricalState;
  List<ScenarioItem> get availableScenarios => _availableScenarios;
  String get currentScenarioId => _currentScenarioId;
  List<ScheduleEntry> get schedules => List.unmodifiable(_schedules);
  Map<String, dynamic>? get lastDiagnosticResult => _lastDiagnosticResult;
  AnalyticsData? get analyticsData => _analyticsData;
  String get analyticsRange => _analyticsRange;

  Future<void> fetchAnalytics({String? range}) async {
    if (range != null) {
      _analyticsRange = range;
      notifyListeners();
    }
    if (!_isBackendOnline) return;
    try {
      _analyticsData = await apiClient.getAnalytics(range: _analyticsRange);
      notifyListeners();
    } catch (_) {
      // Keep local fallback metrics when running against an older backend
    }
  }

  Future<void> fetchSchedules() async {
    if (!_isBackendOnline) return;
    try {
      final list = await apiClient.getSchedules();
      _schedules = list;
      notifyListeners();
    } catch (_) {
      // Keep local/cached schedule list when backend endpoint is unavailable
    }
  }

  Future<void> addSchedule(ScheduleEntry entry, {bool activateNow = false}) async {
    // Optimistic local update
    _schedules = [entry, ..._schedules];
    notifyListeners();

    if (_isBackendOnline) {
      try {
        final serverList = await apiClient.createSchedule(
          entry,
          activateImmediately: activateNow,
        );
        _schedules = serverList;
        if (activateNow && entry.enabled) {
          await fetchStatus();
          await fetchNotifications();
        }
        notifyListeners();
        return;
      } catch (_) {
        // Fallback if backend is unreachable or running older build
      }
    }

    if (activateNow && entry.enabled) {
      await toggleAutoStart(enable: true);
    }
  }

  Future<void> toggleScheduleEnabled(String id, bool enabled) async {
    final idx = _schedules.indexWhere((s) => s.id == id);
    if (idx != -1) {
      _schedules[idx] = _schedules[idx].copyWith(enabled: enabled);
      notifyListeners();
    }

    if (_isBackendOnline) {
      try {
        _schedules = await apiClient.toggleSchedule(id, enabled);
        notifyListeners();
      } catch (_) {}
    }
  }

  Future<void> deleteSchedule(String id) async {
    _schedules.removeWhere((s) => s.id == id);
    notifyListeners();

    if (_isBackendOnline) {
      try {
        _schedules = await apiClient.deleteSchedule(id);
        notifyListeners();
      } catch (_) {}
    }
  }

  /// Calls the real Go backend diagnostic endpoints and stores the latest result.
  Future<Map<String, dynamic>?> runDiagnosticEndpoint(String type) async {
    if (!_isBackendOnline) return null;
    try {
      Map<String, dynamic> res;
      switch (type) {
        case 'phases':
          res = await apiClient.checkPhases();
          break;
        case 'voltage':
          res = await apiClient.checkVoltage();
          break;
        case 'imbalance':
          res = await apiClient.checkImbalance();
          break;
        default:
          res = await apiClient.diagnoseMotor();
      }
      _lastDiagnosticResult = {
        'type': type,
        'timestamp': DateTime.now().toIso8601String(),
        'data': res,
      };
      notifyListeners();
      return res;
    } catch (_) {
      return null;
    }
  }

  String get localeId {
    switch (_currentLanguage) {
      case AppLanguage.marathi:
        return 'mr_IN';
      case AppLanguage.hindi:
        return 'hi_IN';
      case AppLanguage.english:
        return 'en_IN';
    }
  }

  bool _isStatusFetchInFlight = false;
  int _pollTickCounter = 0;

  Future<void> init() async {
    // Initialize voice engine & start polling immediately without blocking UI
    unawaited(voiceService.init());
    unawaited(_bootstrapData());
    _startPolling();
  }

  Future<void> _bootstrapData() async {
    await fetchStatus();
    if (_isBackendOnline) {
      await Future.wait([
        fetchScenarios(),
        fetchHistory(),
        fetchNotifications(),
        fetchSchedules(),
        fetchAnalytics(),
      ]);
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(milliseconds: 4000), (timer) {
      _pollTickCounter++;
      fetchStatus(includeNotifications: _pollTickCounter % 2 == 0);
    });

    // Local countdown ticker between polls (only notifies when value changes)
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_simulatorState.nextToggleInSeconds > 0) {
        _simulatorState = _simulatorState.copyWith(
          nextToggleInSeconds: _simulatorState.nextToggleInSeconds - 1,
        );
        notifyListeners();
      } else if (!_isBackendOnline && _simulatorState.autoCycleEnabled) {
        // Local simulation auto-cycle toggle
        final newPower = !_simulatorState.isPowerAvailable;
        _simulatorState = _simulatorState.copyWith(
          powerStatus: newPower ? 'AVAILABLE' : 'UNAVAILABLE',
          nextToggleInSeconds: _simulatorState.cycleIntervalSeconds,
        );

        if (!newPower && _simulatorState.isMotorRunning) {
          _triggerPowerCutSafetyShutdown();
        } else if (newPower &&
            _simulatorState.autoStartEnabled &&
            !_simulatorState.isMotorRunning) {
          _triggerAutoStartPowerRestored();
        }
        notifyListeners();
      }
    });
  }

  void setBaseUrl(String newUrl) {
    apiClient.baseUrl = newUrl;
    fetchStatus();
    fetchHistory();
    fetchSchedules();
    fetchAnalytics();
    notifyListeners();
  }

  void setLanguage(AppLanguage language) {
    _currentLanguage = language;
    if (_isListeningVoice) {
      _finishVoiceSession(forceSubmitIfAvailable: false);
    }
    notifyListeners();
  }

  void dismissSafetyAlert() {
    _safetyAlertMessage = null;
    notifyListeners();
  }

  void setTtsSpeechRate(double rate) {
    voiceService.setTtsRate(rate);
    notifyListeners();
  }

  Future<void> testVoiceOutput() async {
    String testSentence;
    switch (_currentLanguage) {
      case AppLanguage.marathi:
        testSentence =
            'नमस्कार! हा स्मार्ट मोटर साहाय्यकाचा आवाज आहे. आवाज व्यवस्थित आणि स्पष्ट ऐकू येत आहे.';
        break;
      case AppLanguage.hindi:
        testSentence =
            'नमस्ते! यह स्मार्ट मोटर सहायक की आवाज़ है। आवाज़ साफ़ और स्पष्ट सुनाई दे रही है।';
        break;
      case AppLanguage.english:
        testSentence =
            'Hello! This is the Smart Motor Assistant voice. Audio is loud and clear.';
        break;
    }
    await voiceService.speakReply(testSentence, _currentLanguage.code);
  }

  Future<void> fetchStatus({bool includeNotifications = true}) async {
    if (_isStatusFetchInFlight) return;
    _isStatusFetchInFlight = true;
    try {
      final state = await apiClient.getStatus();
      final bool hadMotorRunning =
          _simulatorState.isMotorRunning || _wasMotorRunning;
      final bool wasOffline = !_isBackendOnline;

      _simulatorState = state;
      _isBackendOnline = true;

      // DETECT POWER CUT WHILE MOTOR WAS RUNNING:
      if (hadMotorRunning &&
          (!state.isPowerAvailable || state.powerStatus == 'UNAVAILABLE')) {
        _triggerPowerCutSafetyShutdown();
      } else if (!hadMotorRunning &&
          state.isMotorRunning &&
          state.autoStartEnabled &&
          state.isPowerAvailable) {
        _wasMotorRunning = true;
        _triggerAutoStartPowerRestored();
      } else {
        _wasMotorRunning = state.isMotorRunning;
      }

      if (!state.isPowerAvailable || state.powerStatus == 'UNAVAILABLE') {
        _electricalState = ElectricalState(
          simulationMode: true,
          scenarioId: 'V06',
          scenarioName: _currentLanguage == AppLanguage.marathi
              ? 'वीज पुरवठा खंडित (0 V Outage)'
              : (_currentLanguage == AppLanguage.hindi
                  ? 'बिजली बंद (0 V Outage)'
                  : 'All phases unavailable (0V Outage)'),
          r: const PhaseReading(voltage: 0, available: false, status: 'MISSING'),
          y: const PhaseReading(voltage: 0, available: false, status: 'MISSING'),
          b: const PhaseReading(voltage: 0, available: false, status: 'MISSING'),
          phasesAvailable: 0,
          phasesTotal: 3,
          voltageImbalancePct: 0.0,
          motorStatus: state.motorStatus,
          tripStatus: 'POWER_CUT',
          activeFaults: const ['POWER_OUTAGE_TRIP'],
        );
        _currentScenarioId = 'V06';
      } else {
        unawaited(fetchElectricalStatus());
      }
      if (includeNotifications || wasOffline) {
        unawaited(fetchNotifications());
      }
      notifyListeners();
    } catch (e) {
      if (_isBackendOnline) {
        _isBackendOnline = false;
        notifyListeners();
      }
    } finally {
      _isStatusFetchInFlight = false;
    }
  }

  Future<void> fetchElectricalStatus() async {
    if (!_isBackendOnline) return;
    try {
      final elec = await apiClient.getElectricalStatus();
      _electricalState = elec;
      _currentScenarioId = elec.scenarioId;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> fetchScenarios() async {
    if (!_isBackendOnline) return;
    try {
      final list = await apiClient.getScenarios();
      _availableScenarios = list;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> applyScenario(String scenarioId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final elec = await apiClient.setScenario(scenarioId);
      _electricalState = elec;
      _currentScenarioId = scenarioId;
      await fetchStatus();
      await fetchNotifications();
      await fetchHistory();
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  void setSessionId(String id) {
    apiClient.sessionId = id;
    fetchStatus();
    fetchElectricalStatus();
    fetchHistory();
    fetchNotifications();
    fetchSchedules();
    fetchAnalytics();
    notifyListeners();
  }

  void regenerateSession() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final rand = (DateTime.now().microsecondsSinceEpoch % 1000000)
        .toString()
        .padLeft(6, '0');
    apiClient.sessionId = 'phone_${now}_$rand';
    fetchStatus();
    fetchElectricalStatus();
    fetchHistory();
    fetchNotifications();
    fetchSchedules();
    fetchAnalytics();
    notifyListeners();
  }

  // Automatic Safety Shutdown when power cuts while motor is on
  void _triggerPowerCutSafetyShutdown() {
    // 1. Force motor state OFF immediately & powerStatus to UNAVAILABLE
    _simulatorState = _simulatorState.copyWith(
      motorStatus: 'OFF',
      powerStatus: 'UNAVAILABLE',
    );
    _wasMotorRunning = false;

    // 1b. Immediately zero out 3-phase voltages on power cut
    _electricalState = ElectricalState(
      simulationMode: true,
      scenarioId: 'V06',
      scenarioName: _currentLanguage == AppLanguage.marathi
          ? 'वीज पुरवठा खंडित (0 V Outage)'
          : (_currentLanguage == AppLanguage.hindi
              ? 'बिजली बंद (0 V Outage)'
              : 'All phases unavailable (0V Outage)'),
      r: const PhaseReading(voltage: 0, available: false, status: 'MISSING'),
      y: const PhaseReading(voltage: 0, available: false, status: 'MISSING'),
      b: const PhaseReading(voltage: 0, available: false, status: 'MISSING'),
      phasesAvailable: 0,
      phasesTotal: 3,
      voltageImbalancePct: 0.0,
      motorStatus: 'OFF',
      tripStatus: 'POWER_CUT',
      activeFaults: const ['POWER_OUTAGE_TRIP'],
    );
    _currentScenarioId = 'V06';

    // 2. Audible notification sound & heavy haptic feedback
    try {
      SystemSound.play(SystemSoundType.alert);
      HapticFeedback.heavyImpact();
    } catch (_) {}

    // 3. Spoken warning in user's preferred language
    String alertText;
    switch (_currentLanguage) {
      case AppLanguage.marathi:
        alertText =
            'सावधान! वीज पुरवठा खंडित झाल्यामुळे मोटर आपोआप बंद करण्यात आली आहे.';
        break;
      case AppLanguage.hindi:
        alertText =
            'सावधान! बिजली जाने के कारण मोटर स्वचालित रूप से बंद कर दी गई है।';
        break;
      case AppLanguage.english:
        alertText =
            'Warning! Power cut detected. Motor has been automatically stopped for safety.';
        break;
    }

    _safetyAlertMessage = alertText;
    _feedbackMessage = alertText;
    _assistantReply = alertText;

    // Speak alert out loud
    voiceService.speakReply(alertText, _currentLanguage.code);

    // 4. Create local bell icon notification
    final notifTitle = _currentLanguage == AppLanguage.marathi
        ? 'सावधान! वीज खंडित · Safety Trip'
        : (_currentLanguage == AppLanguage.hindi
            ? 'सावधान! बिजली बंद · Safety Trip'
            : 'Warning! Power Outage · Safety Trip');

    final localNotif = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch,
      title: notifTitle,
      message: alertText,
      timestamp: DateTime.now().toIso8601String(),
      type: 'POWER_CUT_TRIP',
      severity: 'CRITICAL',
      isRead: false,
    );
    _notifications.insert(0, localNotif);
    _unreadNotificationCount++;

    // 5. Record Safety Event in audit history
    _history.insert(
      0,
      HistoryEntry(
        id: DateTime.now().millisecondsSinceEpoch,
        timestamp: DateTime.now().toIso8601String(),
        rawMessage: '[AUTOMATIC SAFETY SHUTDOWN]',
        language: _currentLanguage.code,
        intent: 'POWER_OUTAGE_TRIP',
        powerStatus: 'UNAVAILABLE',
        motorStatusBefore: 'RUNNING',
        motorStatusAfter: 'OFF',
        assistantReply: alertText,
        trigger: 'POWER_OUTAGE_TRIP',
      ),
    );

    // Sync with Go backend if online
    if (_isBackendOnline) {
      apiClient.configureSimulator(motorStatus: 'OFF');
      fetchHistory();
      fetchNotifications();
    }

    notifyListeners();
  }

  // Automatic Motor Start when power is restored in Auto-Start mode
  void _triggerAutoStartPowerRestored() {
    _simulatorState = _simulatorState.copyWith(motorStatus: 'RUNNING');
    _wasMotorRunning = true;

    try {
      SystemSound.play(SystemSoundType.alert);
      HapticFeedback.mediumImpact();
    } catch (_) {}

    String announcement;
    switch (_currentLanguage) {
      case AppLanguage.marathi:
        announcement =
            'वीज पुरवठा सुरू झाला आहे! ऑटो स्टार्ट मोड सक्रिय असल्याने मोटर आपोआप चालू झाली आहे.';
        break;
      case AppLanguage.hindi:
        announcement =
            'बिजली आ गई है! ऑटो स्टार्ट मोड सक्रिय होने के कारण मोटर स्वचालित रूप से चालू हो गई है।';
        break;
      case AppLanguage.english:
        announcement =
            'Power restored! Motor has been automatically started by Auto-Start mode.';
        break;
    }

    _feedbackMessage = announcement;
    _assistantReply = announcement;
    voiceService.speakReply(announcement, _currentLanguage.code);

    final notifTitle = _currentLanguage == AppLanguage.marathi
        ? 'ऑटो स्टार्ट: मोटर सुरू · Auto-Start Active'
        : (_currentLanguage == AppLanguage.hindi
            ? 'ऑटो स्टार्ट: मोटर चालू · Auto-Start Active'
            : 'Auto-Start: Motor Started');

    final autoStartNotif = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch,
      title: notifTitle,
      message: announcement,
      timestamp: DateTime.now().toIso8601String(),
      type: 'AUTO_START_TRIGGERED',
      severity: 'INFO',
      isRead: false,
    );
    _notifications.insert(0, autoStartNotif);
    _unreadNotificationCount++;

    _history.insert(
      0,
      HistoryEntry(
        id: DateTime.now().millisecondsSinceEpoch,
        timestamp: DateTime.now().toIso8601String(),
        rawMessage: '[AUTOMATIC MOTOR START - AUTO-START MODE]',
        language: _currentLanguage.code,
        intent: 'START_MOTOR',
        powerStatus: 'AVAILABLE',
        motorStatusBefore: 'OFF',
        motorStatusAfter: 'RUNNING',
        assistantReply: announcement,
        trigger: 'AUTO_START_TRIGGERED',
      ),
    );

    if (_isBackendOnline) {
      apiClient.configureSimulator(motorStatus: 'RUNNING');
      fetchHistory();
      fetchNotifications();
    }

    notifyListeners();
  }

  // Toggle or explicitly set Auto-Start mode
  Future<void> toggleAutoStart({bool? enable}) async {
    final target = enable ?? !_simulatorState.autoStartEnabled;
    _simulatorState = _simulatorState.copyWith(autoStartEnabled: target);

    String feedback;
    if (target) {
      if (_simulatorState.isPowerAvailable) {
        _simulatorState = _simulatorState.copyWith(motorStatus: 'RUNNING');
        _wasMotorRunning = true;
        feedback = _currentLanguage == AppLanguage.marathi
            ? 'ऑटो स्टार्ट सक्रिय: वीज उपलब्ध असल्याने मोटर सुरू करण्यात आली आहे.'
            : (_currentLanguage == AppLanguage.hindi
                ? 'ऑटो स्टार्ट सक्रिय: बिजली उपलब्ध होने के कारण मोटर शुरू कर दी गई है।'
                : 'Auto-Start enabled: Power is available, motor is now RUNNING.');
      } else {
        feedback = _currentLanguage == AppLanguage.marathi
            ? 'ऑटो स्टार्ट सक्रिय: वीज पुरवठा येताच मोटर आपोआप सुरू होईल.'
            : (_currentLanguage == AppLanguage.hindi
                ? 'ऑटो स्टार्ट सक्रिय: बिजली आते ही मोटर अपने आप शुरू हो जाएगी।'
                : 'Auto-Start armed: Motor will start automatically as soon as power returns.');
      }
    } else {
      feedback = _currentLanguage == AppLanguage.marathi
          ? 'ऑटो स्टार्ट मोड बंद करण्यात आला आहे.'
          : (_currentLanguage == AppLanguage.hindi
              ? 'ऑटो स्टार्ट मोड बंद कर दिया गया है।'
              : 'Auto-Start mode has been disabled.');
    }

    _feedbackMessage = feedback;
    _assistantReply = feedback;
    voiceService.speakReply(feedback, _currentLanguage.code);
    notifyListeners();

    if (_isBackendOnline) {
      try {
        await apiClient.toggleAutoStart(enabled: target);
        await fetchStatus();
        await fetchNotifications();
        await fetchHistory();
      } catch (_) {}
    }
  }

  Future<void> fetchNotifications() async {
    if (!_isBackendOnline) {
      _unreadNotificationCount = _notifications.where((n) => !n.isRead).length;
      return;
    }
    try {
      final res = await apiClient.getNotifications(limit: 50);
      _notifications = res.notifications;
      _unreadNotificationCount = res.unreadCount;
      notifyListeners();
    } catch (_) {
      _unreadNotificationCount = _notifications.where((n) => !n.isRead).length;
    }
  }

  Future<void> markNotificationsAsRead() async {
    for (final n in _notifications) {
      n.isRead = true;
    }
    _unreadNotificationCount = 0;
    notifyListeners();

    if (_isBackendOnline) {
      try {
        await apiClient.markNotificationsRead();
      } catch (_) {}
    }
  }

  Future<void> clearNotifications() async {
    _notifications.clear();
    _unreadNotificationCount = 0;
    notifyListeners();

    if (_isBackendOnline) {
      try {
        await apiClient.clearNotifications();
      } catch (_) {}
    }
  }

  Future<void> fetchHistory() async {
    try {
      final events = await apiClient.getHistory(limit: 20);
      _history = events;
      notifyListeners();
    } catch (_) {
      // Keep existing history on network error
    }
  }

  /// Minimizes overly verbose or academic assistant replies into concise, farmer-friendly answers
  static String minimizeReply(String text, AppLanguage lang) {
    var cleaned = text.trim();

    // Strip any debug markers and robotic simulation strings
    cleaned = cleaned.replaceAll('(MISSING)', '');
    cleaned = cleaned.replaceAll('(NORMAL)', '');
    cleaned = cleaned.replaceAll('(LOW)', '');
    cleaned = cleaned.replaceAll('(HIGH)', '');
    cleaned = cleaned.replaceAll('(ZERO)', '');
    cleaned = cleaned.replaceAll('सिम्युलेशननुसार ', '');
    cleaned = cleaned.replaceAll('सिम्युलेशनमध्ये ', '');
    cleaned = cleaned.replaceAll('सिम्युलेशनमधील ', '');
    cleaned = cleaned.replaceAll('सिम्युलेशन अनुसार ', '');
    cleaned = cleaned.replaceAll('सिम्युलेशन के अनुसार ', '');
    cleaned = cleaned.replaceAll('सिम्युलेशन में ', '');
    cleaned = cleaned.replaceAll('In the simulation, ', '');
    cleaned = cleaned.replaceAll('In this simulation, ', '');
    cleaned = cleaned.replaceAll(' in the simulation.', '.');
    cleaned = cleaned.replaceAll(' in the simulation', '');
    cleaned = cleaned.replaceAll(' (Simulation)', '');
    cleaned = cleaned.replaceAll(' (सिम्युलेशन)', '');

    // 1. If asking about all phase voltages and all are 0V
    if ((cleaned.contains('R फेज: 0 V') || cleaned.contains('R Phase: 0 V') || cleaned.contains('R: 0V') || cleaned.contains('R फेज: 0V')) &&
        (cleaned.contains('Y फेज: 0 V') || cleaned.contains('Y Phase: 0 V') || cleaned.contains('Y: 0V') || cleaned.contains('Y फेज: 0V')) &&
        (cleaned.contains('B फेज: 0 V') || cleaned.contains('B Phase: 0 V') || cleaned.contains('B: 0V') || cleaned.contains('B फेज: 0V'))) {
      switch (lang) {
        case AppLanguage.marathi:
          return 'सध्या वीज पुरवठा बंद आहे (लाईट गेलेली आहे). तिन्ही फेजवर व्होल्टेज शून्य (०V) आहे.';
        case AppLanguage.hindi:
          return 'अभी बिजली बंद है (लाइट गई हुई है)। तीनों फेज पर 0V है।';
        case AppLanguage.english:
          return 'Power is currently cut off. All three phases show 0V.';
      }
    }

    // 2. Historical problem / normal voltage stopped
    // (e.g. "कालपासून माझी मोटर बंद आहे बोलतेस प्रॉब्लेम आहे का")
    if (cleaned.contains('कालपासून') ||
        cleaned.contains('कालची रीडिंग') ||
        cleaned.contains('ऐतिहासिक') ||
        (cleaned.contains('व्होल्टेज सामान्य आहे') &&
            (cleaned.contains('फक्त व्होल्टेजवरून') ||
                cleaned.contains('निश्चित करता येत नाही')))) {
      switch (lang) {
        case AppLanguage.marathi:
          return 'व्होल्टेज सामान्य आहे, पण मोटर बंद आहे. स्टार्टर किंवा ओव्हरलोड रिले तपासा (कालची फॉल्ट हिस्ट्री उपलब्ध नाही).';
        case AppLanguage.hindi:
          return 'वोल्टेज सामान्य है, लेकिन मोटर बंद है। स्टार्टर या रिले जांचें (ऐतिहासिक फॉल्ट डेटा उपलब्ध नहीं है)।';
        case AppLanguage.english:
          return 'Voltage is normal, but motor is OFF. Check starter or overload protection (historical fault data unavailable).';
      }
    }

    // 3. Start permissibility / Check power then start
    if (cleaned.contains('सर्व अटी पूर्ण') ||
        cleaned.contains('आधी वीज उपलब्धता तपासतो')) {
      switch (lang) {
        case AppLanguage.marathi:
          return 'तिन्ही फेज सुरक्षित आहेत. मोटर सुरू करण्यात आली आहे.';
        case AppLanguage.hindi:
          return 'तीनों फेज सुरक्षित हैं। मोटर चालू कर दी गई है।';
        case AppLanguage.english:
          return 'All 3 phases are healthy. Motor started successfully.';
      }
    }

    // Clean excessive spaces
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ');

    return cleaned.trim();
  }

  // 1. Send Command (via voice transcription or typed text)
  Future<void> sendCommand(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    _userTranscript = trimmed;
    _feedbackMessage = 'Processing command...';
    _isLoading = true;
    notifyListeners();

    try {
      final response = await apiClient.sendCommand(trimmed);
      final hadMotorRunning = _simulatorState.isMotorRunning;

      final minimized = minimizeReply(response.assistantReply, _currentLanguage);
      _simulatorState = response.simulatedState;
      _assistantReply = minimized;
      _feedbackMessage = _currentLanguage == AppLanguage.marathi
          ? 'माईक दाबा आणि बोला'
          : (_currentLanguage == AppLanguage.hindi ? 'माइक दबाएं और बोलें' : 'Tap mic to speak');
      _isBackendOnline = true;
      _isLoading = false;

      // Check if command result triggered a safety shutdown
      if (hadMotorRunning && !_simulatorState.isPowerAvailable) {
        _triggerPowerCutSafetyShutdown();
      } else {
        _wasMotorRunning = _simulatorState.isMotorRunning;
        // Speak assistant reply out loud in user's detected language
        await voiceService.speakReply(
            minimized, response.language);
      }

      if (response.electricalState != null) {
        _electricalState = response.electricalState;
        _currentScenarioId = response.electricalState!.scenarioId;
      }

      notifyListeners();

      // Refresh audit history
      await fetchHistory();
    } catch (e) {
      _isLoading = false;
      // Graceful local simulation fallback if backend isn't running yet
      _handleLocalFallback(trimmed);
      notifyListeners();
    }
  }

  // Fallback simulator if backend is offline
  void _handleLocalFallback(String text) {
    final lower = text.toLowerCase();

    // Scenario 0: Auto-Start command
    if (lower.contains('auto start') ||
        lower.contains('autostart') ||
        lower.contains('ऑटो स्टार्ट') ||
        lower.contains('ऑटोस्टार्ट') ||
        lower.contains('ऑटो-स्टार्ट')) {
      final isDisable = lower.contains('off') ||
          lower.contains('बंद') ||
          lower.contains('disable') ||
          lower.contains('stop');
      toggleAutoStart(enable: !isDisable);
      return;
    }

    bool targetMotor = _simulatorState.isMotorRunning;
    String reply = '';

    final hasPower = lower.contains('power') ||
        lower.contains('पावर') ||
        lower.contains('पॉवर') ||
        lower.contains('वीज') ||
        lower.contains('लाईट') ||
        lower.contains('लाइट') ||
        lower.contains('बिजली') ||
        lower.contains('करंट') ||
        lower.contains('electricity') ||
        lower.contains('phase') ||
        lower.contains('फेस') ||
        lower.contains('फेज') ||
        lower.contains('फेझ') ||
        lower.contains('थ्री फेस') ||
        lower.contains('तीन फेज');

    final hasPhase = lower.contains('phase') ||
        lower.contains('फेस') ||
        lower.contains('फेज') ||
        lower.contains('फेझ') ||
        lower.contains('थ्री') ||
        lower.contains('तीन') ||
        lower.contains('teen');

    final hasAvailability = lower.contains('available') ||
        lower.contains('अवेलेबल') ||
        lower.contains('अव्हेलेबल') ||
        lower.contains('उपलब्ध') ||
        lower.contains('आहे');

    final hasStart = lower.contains('start') ||
        lower.contains('चालू') ||
        lower.contains('सुरू') ||
        lower.contains('शुरू') ||
        lower.contains('सुरु') ||
        lower.contains('स्टार्ट') ||
        lower.contains('चालवा') ||
        lower.contains('लाव') ||
        (lower.contains('on') && !lower.contains('condition'));

    final hasStop = lower.contains('stop') ||
        lower.contains('off') ||
        lower.contains('बंद') ||
        lower.contains('थांब') ||
        lower.contains('थांबव') ||
        lower.contains('स्टॉप') ||
        lower.contains('ऑफ') ||
        lower.contains('रोको');

    final hasCondition = lower.contains('तर') ||
        lower.contains('असेल') ||
        lower.contains('जर') ||
        lower.contains('असल्यास') ||
        lower.contains('आणि') ||
        lower.contains('मग') ||
        lower.contains('and') ||
        lower.contains('then') ||
        lower.contains('if') ||
        lower.contains('when') ||
        lower.contains('अगर') ||
        lower.contains('तो') ||
        lower.contains('और');

    final hasQuestionOrCheck = lower.contains('check') ||
        lower.contains('चेक') ||
        lower.contains('का') ||
        lower.contains('काय') ||
        lower.contains('status') ||
        lower.contains('स्थिती') ||
        lower.contains('तपास') ||
        lower.contains('जांच') ||
        lower.contains('बघ');

    final isAskingWhyOrDiagnostic = lower.contains('का बंद') ||
        lower.contains('का बंद आहे') ||
        lower.contains('का बंद झाली') ||
        lower.contains('क्यों बंद') ||
        lower.contains('why') ||
        lower.contains('कालपासून') ||
        lower.contains('काल') ||
        lower.contains('kal') ||
        lower.contains('प्रॉब्लेम') ||
        lower.contains('problem') ||
        (hasStop && (lower.contains('का') || lower.contains('क्यों') || lower.contains('सांग') || lower.contains('बताओ') || lower.contains('सांगा') || lower.contains('तपास')));

    final hasVoltage = lower.contains('voltage') ||
        lower.contains('व्होल्टेज') ||
        lower.contains('वोल्टेज') ||
        lower.contains('व्होल्ट') ||
        lower.contains('volt');

    // Scenario 1: Conditional Command (e.g. "लाईट आहे का चेक कर असेल तर मोटर चालू कर" / "start if power available")
    if (hasStart && hasPower && (hasCondition || hasQuestionOrCheck)) {
      if (!_simulatorState.isPowerAvailable) {
        reply = _currentLanguage == AppLanguage.hindi
            ? 'बिजली बंद है (लाइट गई हुई है)। मोटर चालू नहीं की जा सकती।'
            : (_currentLanguage == AppLanguage.english
                ? 'Power is cut off. Cannot start the motor.'
                : 'सध्या वीज पुरवठा बंद आहे (लाईट गेलेली आहे). मोटर चालू करता येत नाही.');
      } else {
        targetMotor = true;
        _wasMotorRunning = true;
        reply = _currentLanguage == AppLanguage.hindi
            ? 'बिजली उपलब्ध है! मोटर चालू कर दी गई है।'
            : (_currentLanguage == AppLanguage.english
                ? 'Power is available! The motor has been started.'
                : 'वीज उपलब्ध आहे! मोटर चालू करण्यात आली आहे.');
      }
    }
    // Scenario 2: Pure Motor Start Command (e.g. "मोटर चालू करा", "start motor")
    else if (hasStart && !hasQuestionOrCheck && !hasStop) {
      if (!_simulatorState.isPowerAvailable) {
        try {
          SystemSound.play(SystemSoundType.alert);
          HapticFeedback.mediumImpact();
        } catch (_) {}
        reply = _currentLanguage == AppLanguage.hindi
            ? 'बिजली उपलब्ध नहीं है! मोटर चालू नहीं कर सकते।'
            : (_currentLanguage == AppLanguage.english
                ? 'Power is unavailable! Cannot start the motor.'
                : 'सध्या वीज पुरवठा बंद आहे (लाईट नाही). मोटर चालू करता येत नाही.');
      } else {
        targetMotor = true;
        _wasMotorRunning = true;
        reply = _currentLanguage == AppLanguage.hindi
            ? 'मोटर चालू कर दी गई है।'
            : (_currentLanguage == AppLanguage.english
                ? 'The motor has been turned ON.'
                : 'मोटर चालू करण्यात आली आहे.');
      }
    }
    // Scenario 2b: Diagnostic enquiry on why motor is stopped
    else if (isAskingWhyOrDiagnostic && hasStop) {
      if (!_simulatorState.isPowerAvailable) {
        reply = _currentLanguage == AppLanguage.hindi
            ? 'बिजली बंद होने के कारण मोटर बंद है। बिजली आने पर चालू करें।'
            : (_currentLanguage == AppLanguage.english
                ? 'Motor is stopped because power is cut off.'
                : 'वीज पुरवठा खंडित असल्यामुळे मोटर बंद आहे. लाईट आल्यावर चालू करा.');
      } else if ((_electricalState?.phasesAvailable ?? 3) < 3) {
        reply = _currentLanguage == AppLanguage.hindi
            ? 'एक फेज उपलब्ध नहीं है। सिंगल फेजिंग में मोटर न चलाएं।'
            : (_currentLanguage == AppLanguage.english
                ? 'One phase is unavailable. Check for single-phasing.'
                : 'एक फेज बंद असल्यामुळे मोटर बंद आहे. सिंगल फेजिंगमुळे मोटर सुरू करू नका.');
      } else {
        reply = _currentLanguage == AppLanguage.hindi
            ? 'वोल्टेज सामान्य है, लेकिन मोटर बंद है। स्टार्टर या रिले जांचें (ऐतिहासिक फॉल्ट डेटा उपलब्ध नहीं है)।'
            : (_currentLanguage == AppLanguage.english
                ? 'Voltage is normal, but motor is OFF. Check starter or overload protection (historical fault data unavailable).'
                : 'व्होल्टेज सामान्य आहे, पण मोटर बंद आहे. स्टार्टर किंवा ओव्हरलोड रिले तपासा (कालची फॉल्ट हिस्ट्री उपलब्ध नाही).');
      }
    }
    // Scenario 3: Pure Motor Stop Command (e.g. "मोटर बंद करा", "stop motor")
    else if (hasStop) {
      targetMotor = false;
      _wasMotorRunning = false;
      reply = _currentLanguage == AppLanguage.hindi
          ? 'मोटर बंद कर दी गई है।'
          : (_currentLanguage == AppLanguage.english
              ? 'The motor has been turned OFF.'
              : 'मोटर बंद करण्यात आली आहे.');
    }
    // Scenario 4: Voltage Check Query (e.g. "वोल्टेज चेक कर", "व्होल्टेज किती आहे", "voltage check")
    else if (hasVoltage && (hasQuestionOrCheck || hasPhase || hasPower || lower.contains('कर') || lower.contains('सांग'))) {
      if (!_simulatorState.isPowerAvailable || _electricalState?.phasesAvailable == 0) {
        reply = _currentLanguage == AppLanguage.hindi
            ? 'अभी बिजली बंद है (लाइट गई हुई है)। तीनों फेज पर 0V है।'
            : (_currentLanguage == AppLanguage.english
                ? 'Power is cut off. 0V across all three phases.'
                : 'सध्या वीज पुरवठा बंद आहे (लाईट गेलेली आहे). तिन्ही फेजवर व्होल्टेज शून्य (०V) आहे.');
      } else if ((_electricalState?.phasesAvailable ?? 3) < 3) {
        reply = _currentLanguage == AppLanguage.hindi
            ? 'सावधान! बिजली में समस्या है — एक फेज बंद है (0V)। बाकी फेज चालू हैं। सिंगल फेजिंग में मोटर न चलाएं।'
            : (_currentLanguage == AppLanguage.english
                ? 'Warning: One phase is missing (0V). Single-phasing detected. Do not start motor.'
                : 'सावधान! वीज पुरवठ्यात अडचण आहे — एक फेज बंद आहे (०V). बाकी फेज चालू आहेत. सिंगल फेजिंगमुळे मोटर चालवू नका.');
      } else {
        final rV = _electricalState?.r.voltage.round() ?? 229;
        final yV = _electricalState?.y.voltage.round() ?? 231;
        final bV = _electricalState?.b.voltage.round() ?? 227;
        reply = _currentLanguage == AppLanguage.hindi
            ? 'तीनों फेज पर बिजली ठीक है — R: ${rV}V, Y: ${yV}V, B: ${bV}V। वोल्टेज सही है।'
            : (_currentLanguage == AppLanguage.english
                ? 'Three-phase voltage is normal (R: ${rV}V, Y: ${yV}V, B: ${bV}V). Safe to run the motor.'
                : 'तिन्ही फेजवर वीज एकदम सुरळीत आहे — R: ${rV}V, Y: ${yV}V, B: ${bV}V. व्होल्टेज योग्य आहे.');
      }
    }
    // Scenario 5: Motor Status Query (e.g. "मोटर चालू आहे का?", "is motor running?")
    else if (hasStart && hasQuestionOrCheck && !hasPower) {
      reply = _simulatorState.isMotorRunning
          ? (_currentLanguage == AppLanguage.hindi ? 'मोटर अभी चालू है।' : (_currentLanguage == AppLanguage.english ? 'The motor is currently running.' : 'मोटर सध्या चालू आहे.'))
          : (_currentLanguage == AppLanguage.hindi ? 'मोटर अभी बंद है।' : (_currentLanguage == AppLanguage.english ? 'The motor is currently stopped.' : 'मोटर सध्या बंद आहे.'));
    }
    // Scenario 6: Three-Phase Availability Query (e.g. "थ्री फेस अवेलेबल आहे का", "3 phase available", "तीन फेस आहेत का")
    else if (hasPhase && (hasAvailability || hasQuestionOrCheck || hasPower)) {
      if (!_simulatorState.isPowerAvailable || _electricalState?.phasesAvailable == 0) {
        reply = _currentLanguage == AppLanguage.hindi
            ? 'अभी बिजली बंद है (लाइट गई हुई है)। तीनों फेज बंद हैं।'
            : (_currentLanguage == AppLanguage.english
                ? 'Power is cut off. All three phases are OFF.'
                : 'सध्या वीज पुरवठा बंद आहे (लाईट गेलेली आहे). तिन्ही फेज बंद आहेत.');
      } else if ((_electricalState?.phasesAvailable ?? 3) < 3) {
        reply = _currentLanguage == AppLanguage.hindi
            ? 'सावधान! एक फेज उपलब्ध नहीं है। सिंगल फेजिंग में मोटर न चलाएं।'
            : (_currentLanguage == AppLanguage.english
                ? 'Warning: One phase is missing. Do not run motor on single-phasing.'
                : 'सावधान! एक फेज बंद आहे. सिंगल फेजिंगमुळे मोटर चालवू नका, मोटर जळू शकते.');
      } else {
        reply = _currentLanguage == AppLanguage.hindi
            ? 'हाँ, तीनों फेज उपलब्ध हैं और वोल्टेज सही है।'
            : (_currentLanguage == AppLanguage.english
                ? 'Yes, all three phases are available and safe.'
                : 'हो, तिन्ही फेज उपलब्ध आहेत आणि व्होल्टेज योग्य आहे.');
      }
    }
    // Scenario 7: Power Check Query (e.g. "लाईट आहे का?", "check power", "वीज तपासा")
    else if (hasPower) {
      if (_simulatorState.isPowerAvailable) {
        reply = _currentLanguage == AppLanguage.hindi
            ? 'हाँ, बिजली उपलब्ध है (लाइट है)।'
            : (_currentLanguage == AppLanguage.english
                ? 'Electricity is currently available.'
                : 'हो, सध्या वीज पुरवठा सुरू आहे (लाईट आहे).');
      } else {
        reply = _currentLanguage == AppLanguage.hindi
            ? 'अभी बिजली बंद है (लाइट गई हुई है)।'
            : (_currentLanguage == AppLanguage.english
                ? 'Power is currently cut off.'
                : 'सध्या वीज पुरवठा बंद आहे (लाईट गेलेली आहे).');
      }
    }
    // Scenario 8: Water Check Query (e.g. "पाणी आहे का?", "check water")
    else if (lower.contains('water') ||
        lower.contains('पाणी') ||
        lower.contains('पानी') ||
        lower.contains('वॉटर')) {
      reply = _simulatorState.isMotorRunning
          ? (_currentLanguage == AppLanguage.hindi ? 'पानी चालू है।' : (_currentLanguage == AppLanguage.english ? 'Water flow is normal.' : 'पाणी व्यवस्थित सुरू आहे.'))
          : (_currentLanguage == AppLanguage.hindi ? 'मोटर बंद है, पानी नहीं है।' : (_currentLanguage == AppLanguage.english ? 'Motor is stopped, no water.' : 'मोटर बंद आहे, पाणी नाही.'));
    }
    // Scenario 9: General Status Query
    else if (hasQuestionOrCheck ||
        lower.contains('status') ||
        lower.contains('स्थिती') ||
        lower.contains('अवस्था')) {
      final motorText = _simulatorState.isMotorRunning
          ? (_currentLanguage == AppLanguage.hindi ? 'मोटर चालू है' : (_currentLanguage == AppLanguage.english ? 'Motor is ON' : 'मोटर चालू आहे'))
          : (_currentLanguage == AppLanguage.hindi ? 'मोटर बंद है' : (_currentLanguage == AppLanguage.english ? 'Motor is OFF' : 'मोटर बंद आहे'));
      final powerText = _simulatorState.isPowerAvailable
          ? (_currentLanguage == AppLanguage.hindi ? 'बिजली चालू है' : (_currentLanguage == AppLanguage.english ? 'Power is ON' : 'वीज सुरू आहे'))
          : (_currentLanguage == AppLanguage.hindi ? 'बिजली बंद है' : (_currentLanguage == AppLanguage.english ? 'Power is OFF' : 'लाईट गेलेली आहे'));
      reply = '$motorText, $powerText.';
    }
    // Fallback: Echo message with acknowledgment
    else {
      reply = _currentLanguage == AppLanguage.hindi
          ? 'ठीक है! समझ गया: "$text"'
          : (_currentLanguage == AppLanguage.english ? 'Understood: "$text"' : 'ठीक आहे! समजले: "$text"');
    }

    final minimized = minimizeReply(reply, _currentLanguage);
    _simulatorState = _simulatorState.copyWith(
      motorStatus: targetMotor ? 'RUNNING' : 'OFF',
    );
    _assistantReply = minimized;
    _feedbackMessage = _currentLanguage == AppLanguage.marathi
        ? 'माईक दाबा आणि बोला'
        : (_currentLanguage == AppLanguage.hindi ? 'माइक दबाएं और बोलें' : 'Tap mic to speak');

    // Add local history item
    _history.insert(
      0,
      HistoryEntry(
        id: DateTime.now().millisecondsSinceEpoch,
        timestamp: DateTime.now().toIso8601String(),
        rawMessage: text,
        language: _currentLanguage.code,
        intent: targetMotor ? 'MOTOR_ON' : 'MOTOR_OFF',
        powerStatus: _simulatorState.powerStatus,
        motorStatusBefore: _simulatorState.motorStatus,
        motorStatusAfter: targetMotor ? 'RUNNING' : 'OFF',
        assistantReply: minimized,
        trigger: 'USER_COMMAND',
      ),
    );

    voiceService.speakReply(minimized, _currentLanguage.code);
  }

  // 2. Voice Listening & Lifecycle Management

  /// Toggles Voice Listening with rapid-tap debounce and intelligent session completion
  Future<void> toggleVoiceListening() async {
    final now = DateTime.now();
    if (_lastVoiceTapTime != null &&
        now.difference(_lastVoiceTapTime!) < const Duration(milliseconds: 400)) {
      debugPrint('MotorProvider: Throttled rapid voice tap (< 400ms)');
      return;
    }
    _lastVoiceTapTime = now;

    if (_isVoiceToggling) {
      debugPrint('MotorProvider: Voice toggle is already in progress');
      return;
    }
    _isVoiceToggling = true;

    try {
      if (_isListeningVoice || voiceService.isListening) {
        // Tapped while listening:
        // If user already spoke something, immediately finish and submit it!
        // If nothing was spoken yet, cancel session and return to idle.
        await _finishVoiceSession(forceSubmitIfAvailable: true);
      } else {
        await startVoiceListening();
      }
    } finally {
      _isVoiceToggling = false;
    }
  }

  /// Start Voice Listening session
  Future<void> startVoiceListening() async {
    _silenceTimer?.cancel();
    _pendingVoiceTranscript = '';
    _feedbackMessage = 'Listening... बोलत रहा';
    _isListeningVoice = true;
    notifyListeners();

    await voiceService.startListening(
      localeId: localeId,
      onPartialResult: (partialWords) {
        if (!_isListeningVoice) return;
        _pendingVoiceTranscript = partialWords;
        _userTranscript = partialWords;
        _feedbackMessage = partialWords;
        notifyListeners();

        // 2-second silence timer: automatically submit after 2 seconds of pause
        _silenceTimer?.cancel();
        _silenceTimer = Timer(const Duration(milliseconds: 2000), () {
          if (_isListeningVoice && _pendingVoiceTranscript.trim().isNotEmpty) {
            _finishVoiceSession(forceSubmitIfAvailable: true);
          }
        });
      },
      onFinalResult: (finalWords) {
        _silenceTimer?.cancel();
        if (!_isListeningVoice) return;
        final candidate = finalWords.trim().isNotEmpty
            ? finalWords
            : _pendingVoiceTranscript;
        _finishVoiceSession(
          forceSubmitIfAvailable: true,
          recognizedText: candidate,
        );
      },
      onStatus: (status) {
        debugPrint('MotorProvider onStatus: $status');
        if (status == 'listening') {
          _isListeningVoice = true;
          notifyListeners();
        } else if (status == 'notListening' || status == 'done') {
          if (_isListeningVoice) {
            if (_pendingVoiceTranscript.trim().isNotEmpty) {
              _finishVoiceSession(forceSubmitIfAvailable: true);
            } else {
              _isListeningVoice = false;
              _feedbackMessage = 'Tap to speak';
              notifyListeners();
            }
          }
        }
      },
      onError: (err) {
        debugPrint('Voice recognition error in MotorProvider: $err');
        _silenceTimer?.cancel();
        _isListeningVoice = false;
        _feedbackMessage = 'Tap to speak';
        notifyListeners();
      },
    );
  }

  /// Stop Voice Listening and submit any accumulated speech
  Future<void> stopVoiceListening() async {
    await _finishVoiceSession(forceSubmitIfAvailable: true);
  }

  /// Internal session completion
  Future<void> _finishVoiceSession({
    bool forceSubmitIfAvailable = false,
    String? recognizedText,
  }) async {
    _silenceTimer?.cancel();
    _isListeningVoice = false;
    await voiceService.stopListening();

    final text = (recognizedText ?? _pendingVoiceTranscript).trim();
    _pendingVoiceTranscript = '';

    if (forceSubmitIfAvailable && text.isNotEmpty) {
      await sendCommand(text);
    } else {
      _feedbackMessage = 'Tap to speak';
      notifyListeners();
    }
  }

  // 3. Test Power Override / Config
  Future<void> configureSimulator({
    String? powerStatus,
    String? motorStatus,
    bool? autoCycle,
    bool? autoStart,
  }) async {
    final willCutPower = powerStatus == 'UNAVAILABLE';
    final wasRunning = _simulatorState.isMotorRunning;

    if (willCutPower) {
      _simulatorState = _simulatorState.copyWith(
        powerStatus: 'UNAVAILABLE',
        motorStatus: wasRunning ? 'OFF' : (motorStatus ?? _simulatorState.motorStatus),
      );
      _electricalState = ElectricalState(
        simulationMode: true,
        scenarioId: 'V06',
        scenarioName: _currentLanguage == AppLanguage.marathi
            ? 'वीज पुरवठा खंडित (0 V Outage)'
            : 'All phases unavailable (0V Outage)',
        r: const PhaseReading(voltage: 0, available: false, status: 'MISSING'),
        y: const PhaseReading(voltage: 0, available: false, status: 'MISSING'),
        b: const PhaseReading(voltage: 0, available: false, status: 'MISSING'),
        phasesAvailable: 0,
        phasesTotal: 3,
        voltageImbalancePct: 0.0,
        motorStatus: wasRunning ? 'OFF' : (motorStatus ?? _simulatorState.motorStatus),
        tripStatus: 'POWER_CUT',
        activeFaults: const ['POWER_OUTAGE_TRIP'],
      );
      _currentScenarioId = 'V06';
      notifyListeners();
    }

    try {
      await apiClient.configureSimulator(
        powerStatus: powerStatus,
        motorStatus: motorStatus,
        autoCycle: autoCycle,
        autoStart: autoStart,
      );
      await fetchStatus();
    } catch (_) {
      // Local fallback
      _simulatorState = _simulatorState.copyWith(
        powerStatus: powerStatus ?? _simulatorState.powerStatus,
        motorStatus: willCutPower && wasRunning
            ? 'OFF'
            : (motorStatus ?? _simulatorState.motorStatus),
        autoCycleEnabled: autoCycle ?? _simulatorState.autoCycleEnabled,
        autoStartEnabled: autoStart ?? _simulatorState.autoStartEnabled,
      );

      if (willCutPower && wasRunning) {
        _triggerPowerCutSafetyShutdown();
      } else if (powerStatus == 'AVAILABLE' &&
          _simulatorState.autoStartEnabled &&
          !_simulatorState.isMotorRunning) {
        _triggerAutoStartPowerRestored();
      } else {
        notifyListeners();
      }
    }
  }

  Future<void> clearHistory() async {
    try {
      await apiClient.clearHistory();
    } catch (_) {}
    _history.clear();
    notifyListeners();
  }

  Future<void> resetSimulation() async {
    try {
      await apiClient.resetSimulation();
      _currentScenarioId = 'V01';
      await fetchStatus();
      await fetchElectricalStatus();
      await fetchNotifications();
      await fetchHistory();
    } catch (_) {}
    notifyListeners();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _countdownTimer?.cancel();
    _silenceTimer?.cancel();
    voiceService.stopListening();
    voiceService.stopTts();
    super.dispose();
  }
}
