import 'dart:async';
import 'dart:convert';
import 'dart:io' show Directory, File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
    autoCycleEnabled: false,
    cycleIntervalSeconds: 0,
    nextToggleInSeconds: 0,
  );
  bool _disabledInitialAutoCycle = false;

  List<HistoryEntry> _history = [];
  List<AppNotification> _notifications = [];
  int _unreadNotificationCount = 0;
  bool _isLoading = false;
  bool _isBackendOnline = false;
  String _userTranscript = '';
  String _assistantReply = '';
  String _feedbackMessage = 'Tap to speak';
  String? _pendingFollowUp; // 'schedule_timer' | 'set_voltage' | 'set_ampere'
  String? _safetyAlertMessage;
  PendingConfirmation? _pendingConfirmation;
  String _assistantState = 'idle';
  int? _pendingNavigationTab;
  bool _pendingOpenProtection = false;
  String _currentScreen = 'home';
  String _selectedMotorId = 'main';
  String _backendVersion = '';
  String _llmStatus = '';
  String _llmModel = '';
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
    AppLanguage initialLanguage = AppLanguage.marathi,
  })  : apiClient = apiClient ?? MotorApiClient(),
        voiceService = voiceService ?? VoiceService(),
        _currentLanguage = initialLanguage {
    this.voiceService.cloudTtsFetcher = (text, lang) async {
      return this.apiClient.synthesizeSpeech(text, language: lang);
    };
  }

  static Future<AppLanguage> loadInitialLanguage() async {
    String? savedCode;

    // 1. Try SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
      savedCode = prefs.getString(_languagePrefKey);
    } catch (_) {}

    // 2. Fallback to file in app documents or system temp (works even before cold rebuild)
    if (savedCode == null && !kIsWeb) {
      for (final file in await _languageFallbackFiles()) {
        try {
          if (await file.exists()) {
            final content = (await file.readAsString()).trim();
            if (content.isNotEmpty) {
              savedCode = content;
              break;
            }
          }
        } catch (_) {}
      }
    }

    if (savedCode != null) {
      final match = AppLanguage.values.where((l) => l.code == savedCode);
      if (match.isNotEmpty) {
        return match.first;
      }
    }
    return AppLanguage.marathi;
  }

  static Future<List<File>> _languageFallbackFiles() async {
    final files = <File>[];
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      files.add(File('${docsDir.path}/sycon_app_language.txt'));
    } catch (_) {}
    try {
      files.add(File('${Directory.systemTemp.path}/sycon_app_language.txt'));
    } catch (_) {}
    return files;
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
  PendingConfirmation? get pendingConfirmation => _pendingConfirmation;
  String get assistantState => _assistantState;
  int? get pendingNavigationTab => _pendingNavigationTab;
  void clearPendingNavigationTab() => _pendingNavigationTab = null;
  bool get pendingOpenProtection => _pendingOpenProtection;
  void clearPendingOpenProtection() => _pendingOpenProtection = false;
  String get currentScreen => _currentScreen;
  void setCurrentScreen(String screen) => _currentScreen = screen;
  String get selectedMotorId => _selectedMotorId;
  void setSelectedMotorId(String motorId) => _selectedMotorId = motorId;
  String get backendVersion => _backendVersion;
  String get llmStatus => _llmStatus;
  String get llmModel => _llmModel;

  Future<void> fetchCapabilities() async {
    final caps = await apiClient.getAssistantCapabilities();
    if (caps != null) {
      _backendVersion = (caps['backend_version'] ?? '').toString();
      _llmStatus = (caps['llm_status'] ?? '').toString();
      _llmModel = (caps['llm_model'] ?? '').toString();
      notifyListeners();
    }
  }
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

  static const String _languagePrefKey = 'selected_app_language';

  Future<void> init() async {
    await _loadSavedLanguage();
    // Pre-warm greeting audio during splash so Home speaks within < 1s
    unawaited(getOrFetchGreetingAudio(_currentLanguage.code));
    // Initialize voice engine & start polling immediately without blocking UI
    unawaited(voiceService.init());
    unawaited(_bootstrapData());
    _startPolling();
  }

  final Map<String, Uint8List> _greetingAudioCache = {};

  Future<Uint8List?> getOrFetchGreetingAudio(String langCode) async {
    final mem = _greetingAudioCache[langCode];
    if (mem != null && mem.isNotEmpty) return mem;

    if (!kIsWeb) {
      try {
        final cacheFile =
            File('${Directory.systemTemp.path}/sycon_greeting_$langCode.mp3');
        if (await cacheFile.exists()) {
          final diskBytes = await cacheFile.readAsBytes();
          if (diskBytes.isNotEmpty) {
            _greetingAudioCache[langCode] = diskBytes;
            return diskBytes;
          }
        }
      } catch (_) {}
    }

    try {
      final greeting = await apiClient.fetchGreeting(language: langCode);
      final b64 = greeting?['audio_base64']?.toString() ?? '';
      if (b64.isNotEmpty) {
        final bytes = base64Decode(b64.trim());
        if (bytes.isNotEmpty) {
          _greetingAudioCache[langCode] = bytes;
          if (!kIsWeb) {
            try {
              final cacheFile = File(
                  '${Directory.systemTemp.path}/sycon_greeting_$langCode.mp3');
              await cacheFile.writeAsBytes(bytes, flush: true);
            } catch (_) {}
          }
          return bytes;
        }
      }
    } catch (_) {}
    return null;
  }

  Future<void> _loadSavedLanguage() async {
    final loaded = await loadInitialLanguage();
    if (loaded != _currentLanguage) {
      _currentLanguage = loaded;
      notifyListeners();
    }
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

    // Local countdown ticker between polls (only runs when autoCycle is enabled)
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_simulatorState.autoCycleEnabled) return;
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
    unawaited(_saveLanguage(language));
  }

  Future<void> _saveLanguage(AppLanguage language) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languagePrefKey, language.code);
    } catch (_) {
      // Ignore SharedPreferences errors (e.g. before cold rebuild)
    }
    if (!kIsWeb) {
      for (final file in await _languageFallbackFiles()) {
        try {
          await file.writeAsString(language.code, flush: true);
        } catch (_) {}
      }
    }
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

      if (!_disabledInitialAutoCycle && state.autoCycleEnabled) {
        _disabledInitialAutoCycle = true;
        _simulatorState = _simulatorState.copyWith(
          autoCycleEnabled: false,
          nextToggleInSeconds: 0,
        );
        unawaited(apiClient.configureSimulator(autoCycle: false));
      }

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
      if (wasOffline || _backendVersion.isEmpty) {
        unawaited(fetchCapabilities());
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

    // Strip Markdown formatting (**bold**, * bullets, # headings, `code`)
    cleaned = cleaned.replaceAll('**', '');
    cleaned = cleaned.replaceAll('__', '');
    cleaned = cleaned.replaceAll('`', '');
    cleaned = cleaned.replaceAll(RegExp(r'^#{1,6}\s*', multiLine: true), '');
    cleaned = cleaned.replaceAll(RegExp(r'(^|\s)[*\-•]\s+'), ', ');
    cleaned = cleaned.replaceAll('*', '');
    cleaned = cleaned.replaceAll(RegExp(r'\r?\n+'), ', ');
    cleaned = cleaned.replaceAll(RegExp(r':\s*,'), ':');
    cleaned = cleaned.replaceAll(RegExp(r',\s*,+'), ', ');
    cleaned = cleaned.replaceAll(RegExp(r'^\s*,\s*'), '');

    // Strip English boolean/debug parentheticals
    cleaned = cleaned.replaceAll(
      RegExp(r'\s*\((?:False|True|ON|OFF|Normal|MISSING|NORMAL|LOW|HIGH|ZERO)\)', caseSensitive: false),
      '',
    );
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
  Future<void> sendCommand(
    String text, {
    bool? confirm,
    bool fromVoice = false,
    bool allowHostRetry = true,
    bool allowModelRetry = true,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    _userTranscript = trimmed;
    _feedbackMessage = 'Processing command...';
    _assistantState = 'thinking';
    _isLoading = true;
    notifyListeners();

    try {
      final commandId =
          'cmd_${DateTime.now().millisecondsSinceEpoch}_${trimmed.hashCode}';
      final appContext = <String, dynamic>{
        'language': _currentLanguage.code,
        'current_screen': _currentScreen,
        'selected_motor_id': _selectedMotorId,
        'is_motor_running': _simulatorState.isMotorRunning,
        'is_power_available': _simulatorState.isPowerAvailable,
        'auto_start_enabled': _simulatorState.autoStartEnabled,
      };
      final response = await apiClient.sendCommand(
        trimmed,
        context: appContext,
        commandId: commandId,
        confirm: confirm,
      );
      if (allowModelRetry &&
          (response.llmStatus == 'model_unavailable' ||
              response.assistantReply.contains('model_unavailable'))) {
        await Future.delayed(const Duration(milliseconds: 400));
        await sendCommand(
          trimmed,
          confirm: confirm,
          fromVoice: fromVoice,
          allowHostRetry: allowHostRetry,
          allowModelRetry: false,
        );
        return;
      }
      final hadMotorRunning = _simulatorState.isMotorRunning;

      final minimized = minimizeReply(response.assistantReply, _currentLanguage);
      _simulatorState = response.simulatedState;
      _assistantReply = minimized;
      _pendingConfirmation = response.pendingConfirmation;
      _assistantState = response.assistantState;
      _feedbackMessage = _currentLanguage == AppLanguage.marathi
          ? 'माईक दाबा आणि बोला'
          : (_currentLanguage == AppLanguage.hindi ? 'माइक दबाएं और बोलें' : 'Tap mic to speak');
      _isBackendOnline = true;
      _isLoading = false;

      await _handleUiActions(response.uiActions, response.language);

      // Self-voice echo suppression: ensure mic is stopped before speaking
      if (_isListeningVoice || voiceService.isListening) {
        _isListeningVoice = false;
        await voiceService.stopListening();
      }

      if (response.llmStatus.isNotEmpty) {
        _llmStatus = response.llmStatus;
      }

      if (response.electricalState != null) {
        _electricalState = response.electricalState;
        _currentScenarioId = response.electricalState!.scenarioId;
      }

      // Refresh history, settings, and schedules in parallel without blocking TTS
      unawaited(fetchHistory());
      if (response.operations.any((op) =>
          op.tool.contains('voltage') ||
          op.tool.contains('ampere') ||
          op.tool.contains('dry_run') ||
          op.tool.contains('settings'))) {
        unawaited(fetchElectricalStatus());
      }
      if (response.intent == 'SCHEDULE_TIMER' ||
          response.operations.any((op) => op.tool.contains('schedule'))) {
        unawaited(fetchSchedules());
      }

      // Check if command result triggered a safety shutdown
      final needsFollowUpListen =
          response.assistantState == 'CLARIFICATION_REQUIRED' ||
          response.assistantState == 'CONFIRMATION_REQUIRED' ||
          _pendingConfirmation != null;

      if (hadMotorRunning && !_simulatorState.isPowerAvailable) {
        _triggerPowerCutSafetyShutdown();
      } else {
        _wasMotorRunning = _simulatorState.isMotorRunning;
        _assistantState = 'speaking';
        notifyListeners();
        // Speak assistant reply out loud in user's detected language
        // Never retry motor mutation if TTS fails
        try {
          await voiceService.speakReply(minimized, response.language);
        } catch (ttsErr) {
          debugPrint('TTS playback error (text reply preserved): $ttsErr');
        }
        _assistantState = response.assistantState.isNotEmpty &&
                response.assistantState != 'idle'
            ? response.assistantState
            : (_pendingConfirmation != null
                ? 'CONFIRMATION_REQUIRED'
                : 'COMPLETED');
      }

      notifyListeners();

      if (fromVoice && needsFollowUpListen) {
        await startVoiceListening();
      }
    } catch (e) {
      if (allowHostRetry && await apiClient.tryAutoDiscoverLocalHost()) {
        await sendCommand(
          trimmed,
          confirm: confirm,
          fromVoice: fromVoice,
          allowHostRetry: false,
        );
        return;
      }
      _isLoading = false;
      _assistantState = 'idle';
      // Graceful local simulation fallback if backend isn't running yet
      _handleLocalFallback(trimmed);
      notifyListeners();
    }
  }

  Future<void> respondToConfirmation(bool confirm) async {
    _pendingConfirmation = null;
    final replyText = confirm
        ? (_currentLanguage == AppLanguage.marathi
            ? 'होय'
            : (_currentLanguage == AppLanguage.hindi ? 'हाँ' : 'yes'))
        : (_currentLanguage == AppLanguage.marathi
            ? 'नाही'
            : (_currentLanguage == AppLanguage.hindi ? 'नहीं' : 'no'));
    await sendCommand(replyText, confirm: confirm);
  }

  Future<void> _handleUiActions(List<UIAction> actions, String langCode) async {
    for (final action in actions) {
      final type = action.type.toLowerCase();
      var executed = false;
      String? errorMsg;

      try {
        if (type == 'update_app_language' || type == 'set_language') {
          final code = (action.data['language'] ?? action.screen ?? '')
              .toString()
              .toLowerCase();
          if (code == 'mr' || code == 'marathi') {
            setLanguage(AppLanguage.marathi);
            executed = true;
          } else if (code == 'hi' || code == 'hindi') {
            setLanguage(AppLanguage.hindi);
            executed = true;
          } else if (code == 'en' || code == 'english') {
            setLanguage(AppLanguage.english);
            executed = true;
          } else {
            errorMsg = 'Unsupported language: $code';
          }
        } else if (type == 'navigate_to_screen' || type == 'navigate') {
          final target =
              (action.screen ?? action.data['screen']?.toString() ?? '')
                  .toLowerCase();
          if (target.contains('home')) {
            _pendingNavigationTab = 0;
            executed = true;
          } else if (target.contains('motor')) {
            _pendingNavigationTab = 1;
            executed = true;
          } else if (target.contains('schedule') || target.contains('timer')) {
            _pendingNavigationTab = 2;
            executed = true;
          } else if (target.contains('analytic') ||
              target.contains('history') ||
              target.contains('report')) {
            _pendingNavigationTab = 3;
            executed = true;
          } else if (target.contains('protection')) {
            _pendingOpenProtection = true;
            executed = true;
          } else if (target.contains('profile') ||
              target.contains('setting') ||
              target.contains('notification') ||
              target.contains('help') ||
              target.contains('support')) {
            _pendingNavigationTab = 4;
            executed = true;
          } else {
            errorMsg = 'Unknown navigation target: $target';
          }
        } else if (type == 'update_app_theme' ||
            type == 'update_notification_preferences' ||
            type == 'get_support_information' ||
            type == 'set_speaking_language') {
          executed = true;
        }
      } catch (e) {
        errorMsg = e.toString();
      }

      if (action.actionId.isNotEmpty) {
        final ack = await apiClient.acknowledgeUiAction(
          actionId: action.actionId,
          success: executed,
          error: errorMsg,
          language: langCode,
        );
        if (ack != null) {
          final reply = ack['assistant_reply']?.toString() ?? '';
          if (reply.isNotEmpty) {
            _assistantReply = minimizeReply(reply, _currentLanguage);
          }
          final audioB64 = ack['audio_base64']?.toString() ?? '';
          if (audioB64.isNotEmpty) {
            await voiceService.playBase64Audio(audioB64);
          }
        }
      }
    }
  }

  // Fallback simulator if backend is offline (with multi-turn slot-filling)
  void _handleLocalFallback(String text) {
    final lower = text.toLowerCase();

    // Multi-turn follow-up resolution when user answers a clarifying question
    if (_pendingFollowUp == 'schedule_timer' &&
        RegExp(r'[\d०-९]').hasMatch(text)) {
      _pendingFollowUp = null;
      final parsed = _parseLocalTimerCommand(text);
      final entry = ScheduleEntry(
        id: 'sch_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Voice Timer Schedule',
        motorId: 'main',
        motorName: 'Borewell Pump • 5 HP',
        startHour: parsed.startHour,
        startMinute: parsed.startMinute,
        startIsPm: parsed.startIsPm,
        stopHour: parsed.stopHour,
        stopMinute: parsed.stopMinute,
        stopIsPm: parsed.stopIsPm,
        days: const {'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'},
        enabled: true,
      );
      _schedules.insert(0, entry);
      final reply = _currentLanguage == AppLanguage.hindi
          ? 'मोटर टाइमर ${entry.startFormatted} से ${entry.stopFormatted} तक सेव हो गया है।'
          : (_currentLanguage == AppLanguage.english
              ? 'Saved! Motor timer scheduled from ${entry.startFormatted} to ${entry.stopFormatted}.'
              : 'जतन केले! मोटरचा टायमर ${entry.startFormatted} ते ${entry.stopFormatted} पर्यंत सेट केला आहे.');
      _emitLocalReply(
          text, reply, 'SCHEDULE_TIMER', _simulatorState.isMotorRunning);
      return;
    }

    if (_pendingFollowUp == 'set_voltage' && RegExp(r'\d').hasMatch(text)) {
      _pendingFollowUp = null;
      final nums = RegExp(r'\d{2,3}')
          .allMatches(text)
          .map((m) => int.tryParse(m.group(0)!) ?? 0)
          .toList();
      final minV = nums.isNotEmpty ? nums.first : 380;
      final maxV = nums.length >= 2 ? nums[1] : 440;
      final reply = _currentLanguage == AppLanguage.hindi
          ? 'वोल्टेज प्रोटेक्शन सीमा ${minV}V से ${maxV}V पर सेट हो गई है।'
          : (_currentLanguage == AppLanguage.english
              ? 'Voltage protection range set to ${minV}V – ${maxV}V.'
              : 'व्होल्टेज संरक्षण मर्यादा ${minV}V ते ${maxV}V सेट केली आहे.');
      _emitLocalReply(
          text, reply, 'SET_VOLTAGE_LIMIT', _simulatorState.isMotorRunning);
      return;
    }

    if (_pendingFollowUp == 'set_ampere' && RegExp(r'\d').hasMatch(text)) {
      _pendingFollowUp = null;
      final match = RegExp(r'\d+(?:\.\d+)?').firstMatch(text);
      final amps = match?.group(0) ?? '14';
      final reply = _currentLanguage == AppLanguage.hindi
          ? 'एम्पीयर ओवरलोड सीमा $amps A पर सेट हो गई है।'
          : (_currentLanguage == AppLanguage.english
              ? 'Motor overload limit set to $amps A.'
              : 'मोटर ओव्हरलोड मर्यादा $amps A वर सेट केली आहे.');
      _emitLocalReply(
          text, reply, 'SET_AMPERE_LIMIT', _simulatorState.isMotorRunning);
      return;
    }

    // ── Pre-guards for offline fallback (never mis-trigger motor mutations!) ──
    final hasNegatedStart = lower.contains('चालू करू नको') ||
        lower.contains('चालू करू नका') ||
        lower.contains('सुरू करू नको') ||
        lower.contains('चालू मत') ||
        lower.contains("don't start") ||
        lower.contains('do not start');
    if (hasNegatedStart) {
      final reply = _currentLanguage == AppLanguage.hindi
          ? 'ठीक है, मोटर चालू नहीं की जाएगी।'
          : (_currentLanguage == AppLanguage.english
              ? 'Understood, I will not start the motor.'
              : 'ठीक आहे, मोटर चालू केली जाणार नाही.');
      _emitLocalReply(text, reply, 'PROHIBIT_START', false);
      return;
    }

    // Switch speaking language offline too
    if ((lower.contains('हिंदी') && (lower.contains('बोल') || lower.contains('भाषा'))) ||
        (lower.contains('speak') && lower.contains('hindi'))) {
      setLanguage(AppLanguage.hindi);
      _emitLocalReply(text, 'ठीक है! अब से मैं हिंदी में बात करूँगा।',
          'SET_LANGUAGE', _simulatorState.isMotorRunning);
      return;
    }
    if ((lower.contains('मराठी') && (lower.contains('बोल') || lower.contains('भाषा'))) ||
        (lower.contains('speak') && lower.contains('marathi'))) {
      setLanguage(AppLanguage.marathi);
      _emitLocalReply(text, 'ठीक आहे! आतापासून मी मराठीमध्ये बोलेन.',
          'SET_LANGUAGE', _simulatorState.isMotorRunning);
      return;
    }
    if ((lower.contains('english') || lower.contains('इंग्रजी')) &&
        (lower.contains('बोल') || lower.contains('speak'))) {
      setLanguage(AppLanguage.english);
      _emitLocalReply(text, 'Sure! I will speak in English now.',
          'SET_LANGUAGE', _simulatorState.isMotorRunning);
      return;
    }

    // Navigation commands offline
    if (lower.contains('उघड') || lower.contains('open') ||
        lower.contains('हिस्ट्री दाखव') || lower.contains('रिपोर्ट दाखव')) {
      if (lower.contains('प्रोटेक्शन') || lower.contains('protection')) {
        _pendingOpenProtection = true;
        _emitLocalReply(
            text,
            _currentLanguage == AppLanguage.english
                ? 'Opening motor protection settings.'
                : 'मोटर सुरक्षा सेटिंग उघडत आहे.',
            'NAVIGATE',
            _simulatorState.isMotorRunning);
        return;
      }
      if (lower.contains('टाइमर') || lower.contains('टायमर') ||
          lower.contains('schedule') || lower.contains('timer')) {
        _pendingNavigationTab = 2;
        _emitLocalReply(
            text,
            _currentLanguage == AppLanguage.english
                ? 'Opening motor schedules.'
                : 'मोटारीचे टाइमर स्क्रीन उघडत आहे.',
            'NAVIGATE',
            _simulatorState.isMotorRunning);
        return;
      }
      if (lower.contains('हिस्ट्री') || lower.contains('history') ||
          lower.contains('रिपोर्ट') || lower.contains('report')) {
        _pendingNavigationTab = 3;
        _emitLocalReply(
            text,
            _currentLanguage == AppLanguage.english
                ? 'Opening motor history and report.'
                : 'मोटारीची हिस्ट्री व रिपोर्ट स्क्रीन उघडत आहे.',
            'NAVIGATE',
            _simulatorState.isMotorRunning);
        return;
      }
    }

    // Support & add-motor guide offline
    if (lower.contains('नवीन मोटर') || lower.contains('कशी जोडायची') ||
        lower.contains('add motor')) {
      _emitLocalReply(
          text,
          _currentLanguage == AppLanguage.english
              ? 'Open the Motors tab, tap Add Motor (+), enter Starter ID, name and HP, then save.'
              : "नवीन मोटर जोडण्यासाठी 'मोटर्स' टॅब उघडा, '+' वर टॅप करा आणि स्टार्टर ID व माहिती भरून सेव्ह करा.",
          'APP_KNOWLEDGE',
          _simulatorState.isMotorRunning);
      return;
    }

    // Read-only telemetry & settings questions (avoid mis-triggering setters!)
    final isReadQuestion = lower.contains('किती') ||
        lower.contains('कितना') ||
        lower.contains('आहे का') ||
        lower.contains('है क्या') ||
        lower.contains('सांग') ||
        lower.contains('बताओ');

    if (lower.contains('सगळी सेटिंग') || lower.contains('सर्व सेटिंग') ||
        lower.contains('all setting')) {
      _emitLocalReply(
          text,
          'सेटिंग्ज: किमान व्होल्टेज 180V, कमाल व्होल्टेज 250V, अँपिअर लिमिट 14.0A, ड्राय-रन चालू.',
          'GET_MOTOR_SETTINGS',
          _simulatorState.isMotorRunning);
      return;
    }
    if (lower.contains('तापमान') || lower.contains('temperature')) {
      final t = (_electricalState?.temperatureCelsius ?? 40.0).round();
      _emitLocalReply(
          text,
          _currentLanguage == AppLanguage.english
              ? 'Motor temperature is $t°C.'
              : 'मोटारीचे सध्याचे तापमान $t°C आहे.',
          'GET_TELEMETRY',
          _simulatorState.isMotorRunning);
      return;
    }
    if (lower.contains('ऑनलाइन') || lower.contains('ऑनलाईन') || lower.contains('online')) {
      _emitLocalReply(
          text,
          _isBackendOnline
              ? 'मोटर सध्या ऑनलाईन आहे.'
              : 'बॅकएंड ऑफलाईन आहे (सिम्युलेटर मोड).',
          'GET_TELEMETRY',
          _simulatorState.isMotorRunning);
      return;
    }
    if (lower.contains('किती वेळ चालली') || lower.contains('रनिंग सांग') ||
        lower.contains('running time')) {
      _emitLocalReply(
          text,
          'सिम्युलेटर मोडमध्ये ${_history.length} नोंदी उपलब्ध आहेत.',
          'GET_MOTOR_USAGE',
          _simulatorState.isMotorRunning);
      return;
    }
    if ((lower.contains('व्होल्टेज') || lower.contains('वोल्टेज') || lower.contains('voltage')) &&
        (lower.contains('लिमिट') || lower.contains('मर्यादा') || lower.contains('limit')) &&
        isReadQuestion && !lower.contains('बदल')) {
      _emitLocalReply(
          text,
          'सध्याची व्होल्टेज लिमिट: किमान 180V आणि कमाल 250V.',
          'GET_MOTOR_SETTINGS',
          _simulatorState.isMotorRunning);
      return;
    }
    if ((lower.contains('अँपिअर') || lower.contains('एम्पीयर') || lower.contains('amp')) &&
        isReadQuestion && !lower.contains('बदल')) {
      if (lower.contains('लिमिट') || lower.contains('मर्यादा') || lower.contains('limit')) {
        _emitLocalReply(
            text,
            'सध्याची ओव्हरलोड अँपिअर लिमिट 14.0A आहे.',
            'GET_MOTOR_SETTINGS',
            _simulatorState.isMotorRunning);
      } else {
        final amps = _simulatorState.isMotorRunning
            ? (_electricalState?.currentAmps ?? 8.4)
            : 0.0;
        _emitLocalReply(
            text,
            'सध्या मोटर ${amps.toStringAsFixed(1)} अँपिअर करंट घेत आहे.',
            'GET_TELEMETRY',
            _simulatorState.isMotorRunning);
      }
      return;
    }
    if ((lower.contains('ड्राय रन') || lower.contains('ड्राई रन') || lower.contains('dry run')) &&
        isReadQuestion) {
      _emitLocalReply(
          text,
          'ड्राय-रन प्रोटेक्शन सध्या चालू आहे (सिम्युलेटर).',
          'GET_MOTOR_SETTINGS',
          _simulatorState.isMotorRunning);
      return;
    }
    if ((lower.contains('टाइमर') || lower.contains('टायमर') || lower.contains('schedule')) &&
        (lower.contains('सगळे') || lower.contains('सर्व') || lower.contains('सांग'))) {
      final summary = _schedules.isEmpty
          ? 'सध्या कोणतेही टाइमर सेट नाहीत.'
          : 'सध्या ${_schedules.length} टाइमर आहेत: ${_schedules.map((s) => s.name).join(", ")}.';
      _emitLocalReply(
          text, summary, 'GET_SCHEDULES', _simulatorState.isMotorRunning);
      return;
    }
    // Scheduled future start/stop must NEVER immediately start/stop motor offline!
    if ((lower.contains('उद्या') || lower.contains('संध्याकाळी') ||
            lower.contains('सकाळी') || lower.contains('वाजता') || lower.contains('बजे')) &&
        (lower.contains('चालू') || lower.contains('बंद') ||
            lower.contains('start') || lower.contains('stop')) &&
        !lower.contains('आत्ता')) {
      _pendingFollowUp = 'schedule_timer';
      _emitLocalReply(
          text,
          'हे शेड्यूल बदलण्यासाठी कृपया बॅकएंडशी जोडा किंवा वेळापत्रक टॅब वापरा. मोटर आत्ता चालू/बंद केलेली नाही.',
          'SCHEDULE_TIMER',
          _simulatorState.isMotorRunning);
      return;
    }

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
    // Scenario 9: Schedule Timer (asks for time if none spoken; otherwise parses & saves)
    else if (lower.contains('schedule') ||
        lower.contains('timer') ||
        lower.contains('टायमर') ||
        lower.contains('टाइमर') ||
        lower.contains('वेळापत्रक')) {
      final hasDigits = RegExp(r'[\d०-९]').hasMatch(text);
      if (!hasDigits) {
        _pendingFollowUp = 'schedule_timer';
        reply = _currentLanguage == AppLanguage.hindi
            ? 'आपको किस समय से किस समय तक टाइमर लगाना है? जैसे: 4 से 9 बजे शाम।'
            : (_currentLanguage == AppLanguage.english
                ? 'What start and stop time should I set? For example, say "4 to 9 PM".'
                : 'कोणत्या वेळेपासून कोणत्या वेळेपर्यंत टायमर लावायचा? जसे: संध्याकाळी ४ ते ९.');
      } else {
        _pendingFollowUp = null;
        final parsed = _parseLocalTimerCommand(text);
        final entry = ScheduleEntry(
          id: 'sch_${DateTime.now().millisecondsSinceEpoch}',
          name: 'Voice Timer Schedule',
          motorId: 'main',
          motorName: 'Borewell Pump • 5 HP',
          startHour: parsed.startHour,
          startMinute: parsed.startMinute,
          startIsPm: parsed.startIsPm,
          stopHour: parsed.stopHour,
          stopMinute: parsed.stopMinute,
          stopIsPm: parsed.stopIsPm,
          days: const {'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'},
          enabled: true,
        );
        _schedules.insert(0, entry);
        reply = _currentLanguage == AppLanguage.hindi
            ? 'मोटर टाइमर ${entry.startFormatted} से ${entry.stopFormatted} तक सेट हो गया है।'
            : (_currentLanguage == AppLanguage.english
                ? 'Motor timer scheduled from ${entry.startFormatted} to ${entry.stopFormatted}.'
                : 'मोटरचा टायमर ${entry.startFormatted} ते ${entry.stopFormatted} पर्यंत सेट केला आहे.');
      }
    }
    // Scenario 10: Dry Run Protection
    else if (lower.contains('dry run') ||
        lower.contains('dry-run') ||
        lower.contains('ड्राय रन') ||
        lower.contains('ड्राई रन')) {
      reply = _currentLanguage == AppLanguage.hindi
          ? 'ड्राई रन प्रोटेक्शन चालू हो गया है।'
          : (_currentLanguage == AppLanguage.english
              ? 'Dry run protection is enabled for the motor.'
              : 'मोटरसाठी ड्राय रन संरक्षण सुरू केले आहे.');
    }
    // Scenario 11: Set Voltage Limit (asks if no numbers spoken)
    else if (lower.contains('voltage') ||
        lower.contains('volt') ||
        lower.contains('व्होल्टेज') ||
        lower.contains('वोल्टेज')) {
      if (!RegExp(r'\d').hasMatch(text)) {
        _pendingFollowUp = 'set_voltage';
        reply = _currentLanguage == AppLanguage.hindi
            ? 'कृपया न्यूनतम और अधिकतम वोल्टेज बताएं, जैसे 380 से 440।'
            : (_currentLanguage == AppLanguage.english
                ? 'What voltage range should I set? For example, "380 to 440".'
                : 'किमान आणि कमाल व्होल्टेज मर्यादा सांगा, जसे ३८० ते ४४०.');
      } else {
        _pendingFollowUp = null;
        final nums = RegExp(r'\d{2,3}')
            .allMatches(text)
            .map((m) => int.tryParse(m.group(0)!) ?? 0)
            .toList();
        final minV = nums.isNotEmpty ? nums.first : 380;
        final maxV = nums.length >= 2 ? nums[1] : 440;
        reply = _currentLanguage == AppLanguage.hindi
            ? 'वोल्टेज प्रोटेक्शन सीमा ${minV}V से ${maxV}V पर सेट हो गई है।'
            : (_currentLanguage == AppLanguage.english
                ? 'Voltage protection range set to ${minV}V – ${maxV}V.'
                : 'व्होल्टेज संरक्षण मर्यादा ${minV}V ते ${maxV}V सेट केली आहे.');
      }
    }
    // Scenario 12: Set Ampere / Current Limit (asks if no number spoken)
    else if (lower.contains('amp') ||
        lower.contains('ampere') ||
        lower.contains('अँपिअर') ||
        lower.contains('एम्पीयर')) {
      if (!RegExp(r'\d').hasMatch(text)) {
        _pendingFollowUp = 'set_ampere';
        reply = _currentLanguage == AppLanguage.hindi
            ? 'आपको कितने एम्पीयर की सीमा सेट करनी है? जैसे 14 एम्पीयर।'
            : (_currentLanguage == AppLanguage.english
                ? 'How many amperes should I set the overload limit to?'
                : 'किती अँपिअरची मर्यादा सेट करायची आहे? जसे १४ अँपिअर.');
      } else {
        _pendingFollowUp = null;
        final match = RegExp(r'\d+(?:\.\d+)?').firstMatch(text);
        final amps = match?.group(0) ?? '14';
        reply = _currentLanguage == AppLanguage.hindi
            ? 'एम्पीयर ओवरलोड सीमा $amps A पर सेट हो गई है।'
            : (_currentLanguage == AppLanguage.english
                ? 'Motor overload current limit set to $amps A.'
                : 'मोटर ओव्हरलोड अँपिअर मर्यादा $amps A वर सेट केली आहे.');
      }
    }
    // Scenario 13: How Many Motors
    else if (lower.contains('how many motor') ||
        lower.contains('motors') ||
        lower.contains('किती मोटर') ||
        lower.contains('कितनी मोटर')) {
      reply = _currentLanguage == AppLanguage.hindi
          ? 'आपके खाते में 1 मोटर (बोरवेल पंप 5 HP) जुड़ी हुई है।'
          : (_currentLanguage == AppLanguage.english
              ? 'You have 1 connected motor: Borewell Pump 5 HP.'
              : 'तुमच्या खात्यात १ मोटर (बोअरवेल पंप ५ HP) जोडलेली आहे.');
    }
    // Scenario 14: General Status Query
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

    _emitLocalReply(
        text, reply, targetMotor ? 'MOTOR_ON' : 'MOTOR_OFF', targetMotor);
  }

  void _emitLocalReply(
      String rawText, String reply, String intent, bool targetMotor) {
    final minimized = minimizeReply(reply, _currentLanguage);
    _simulatorState = _simulatorState.copyWith(
      motorStatus: targetMotor ? 'RUNNING' : 'OFF',
    );
    _assistantReply = minimized;
    _feedbackMessage = _currentLanguage == AppLanguage.marathi
        ? 'माईक दाबा आणि बोला'
        : (_currentLanguage == AppLanguage.hindi ? 'माइक दबाएं और बोलें' : 'Tap mic to speak');

    _history.insert(
      0,
      HistoryEntry(
        id: DateTime.now().millisecondsSinceEpoch,
        timestamp: DateTime.now().toIso8601String(),
        rawMessage: rawText,
        language: _currentLanguage.code,
        intent: intent,
        powerStatus: _simulatorState.powerStatus,
        motorStatusBefore: _simulatorState.motorStatus,
        motorStatusAfter: targetMotor ? 'RUNNING' : 'OFF',
        assistantReply: minimized,
        trigger: 'USER_COMMAND',
      ),
    );

    voiceService.speakReply(minimized, _currentLanguage.code);
  }

  ({
    int startHour,
    int startMinute,
    bool startIsPm,
    int stopHour,
    int stopMinute,
    bool stopIsPm,
  }) _parseLocalTimerCommand(String raw) {
    // Normalize Devanagari digits to ASCII
    const dev = ['०', '१', '२', '३', '४', '५', '६', '७', '८', '९'];
    var normalized = raw.toLowerCase();
    for (int i = 0; i < 10; i++) {
      normalized = normalized.replaceAll(dev[i], '$i');
    }
    normalized = normalized.replaceAll('p.m.', 'pm').replaceAll('a.m.', 'am');

    final matches = RegExp(r'(\d{1,2})(?::(\d{2}))?\s*(am|pm)?')
        .allMatches(normalized)
        .toList();

    final hasPm = normalized.contains('pm') ||
        raw.contains('संध्याकाळ') ||
        raw.contains('सायंकाळ') ||
        raw.contains('शाम') ||
        raw.contains('रात्री') ||
        raw.contains('रात');
    final hasAm = normalized.contains('am') ||
        raw.contains('सकाळ') ||
        raw.contains('सुबह');

    (int, bool) normHour(int h, bool defaultPm) {
      if (h == 0) return (12, false);
      if (h > 12 && h <= 23) return (h - 12, true);
      if (h == 12) return (12, true);
      return (h.clamp(1, 12), defaultPm);
    }

    if (matches.length >= 2) {
      final m1 = matches[0];
      final m2 = matches[1];
      final rawH1 = int.tryParse(m1.group(1) ?? '6') ?? 6;
      final min1 = (int.tryParse(m1.group(2) ?? '0') ?? 0).clamp(0, 59);
      final tag1 = m1.group(3);

      final rawH2 = int.tryParse(m2.group(1) ?? '10') ?? 10;
      final min2 = (int.tryParse(m2.group(2) ?? '0') ?? 0).clamp(0, 59);
      final tag2 = m2.group(3);

      final stopDefaultPm = tag2 == 'pm' || (tag2 == null && hasPm);
      final startDefaultPm =
          tag1 == 'pm' || (tag1 == null && hasPm && !hasAm);

      final (sh, spm) = normHour(rawH1, startDefaultPm);
      final (eh, epm) = normHour(rawH2, stopDefaultPm);
      return (
        startHour: sh,
        startMinute: min1,
        startIsPm: spm,
        stopHour: eh,
        stopMinute: min2,
        stopIsPm: epm,
      );
    } else if (matches.length == 1) {
      final m1 = matches[0];
      final rawH1 = int.tryParse(m1.group(1) ?? '6') ?? 6;
      final min1 = (int.tryParse(m1.group(2) ?? '0') ?? 0).clamp(0, 59);
      final tag1 = m1.group(3);
      final (sh, spm) = normHour(rawH1, tag1 == 'pm' || (hasPm && !hasAm));
      var eh = sh + 4;
      var epm = spm;
      if (eh > 12) {
        eh -= 12;
        epm = !epm;
      }
      return (
        startHour: sh,
        startMinute: min1,
        startIsPm: spm,
        stopHour: eh,
        stopMinute: min1,
        stopIsPm: epm,
      );
    }

    return (
      startHour: 6,
      startMinute: 0,
      startIsPm: false,
      stopHour: 10,
      stopMinute: 0,
      stopIsPm: false,
    );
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

        // 1.1-second silence timer: submit promptly after user finishes speaking
        _silenceTimer?.cancel();
        _silenceTimer = Timer(const Duration(milliseconds: 1100), () {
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
      await sendCommand(text, fromVoice: true);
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
    } else if (powerStatus == 'AVAILABLE') {
      _simulatorState = _simulatorState.copyWith(
        powerStatus: 'AVAILABLE',
        autoCycleEnabled: autoCycle ?? _simulatorState.autoCycleEnabled,
      );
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
    apiClient.close();
    super.dispose();
  }
}
