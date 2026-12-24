import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/analytics_model.dart';
import '../models/motor_models.dart';
import '../models/notification_model.dart';
import '../models/schedule_entry.dart';

class MotorApiClient {
  String _baseUrl;
  String sessionId;
  final http.Client _client;

  MotorApiClient({String? baseUrl, String? sessionId, http.Client? httpClient})
      : _baseUrl = sanitizeUrl(baseUrl ?? _defaultBaseUrl()),
        sessionId = sessionId ?? _generateSessionId(),
        _client = httpClient ?? http.Client();

  void close() => _client.close();

  static String _defaultBaseUrl() {
    return 'https://smart-motor-assistant.onrender.com';
  }

  static String _generateSessionId() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final rand = (DateTime.now().microsecondsSinceEpoch % 1000000)
        .toString()
        .padLeft(6, '0');
    return 'phone_${now}_$rand';
  }

  static String sanitizeUrl(String url) {
    var cleaned = url.trim();
    if (cleaned.endsWith('/')) {
      cleaned = cleaned.substring(0, cleaned.length - 1);
    }
    if (cleaned.endsWith('/swagger')) {
      cleaned = cleaned.substring(0, cleaned.length - '/swagger'.length);
    }
    if (cleaned.endsWith('/')) {
      cleaned = cleaned.substring(0, cleaned.length - 1);
    }
    return cleaned;
  }

  String get baseUrl => _baseUrl;
  set baseUrl(String url) => _baseUrl = sanitizeUrl(url);

  /// Builds headers with the device isolation session identifier
  Map<String, String> _headers([Map<String, String>? extra]) {
    final h = <String, String>{
      'X-Session-ID': sessionId,
    };
    if (extra != null) {
      h.addAll(extra);
    }
    return h;
  }

  // 1. Send Command (Voice transcription or typed text)
  Future<ChatResponse> sendCommand(
    String text, {
    Map<String, dynamic>? context,
    String? commandId,
    bool? confirm,
  }) async {
    final uri = Uri.parse('$_baseUrl/api/v1/assistant/chat');
    final payload = <String, dynamic>{
      'message': text,
      if (context != null) 'context': context,
      if (commandId != null && commandId.isNotEmpty) 'command_id': commandId,
      if (confirm != null) 'confirm': confirm,
    };
    final response = await _client
        .post(
          uri,
          headers: _headers({'Content-Type': 'application/json; charset=utf-8'}),
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 25));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return ChatResponse.fromJson(decoded);
    } else {
      throw Exception('Server error (${response.statusCode}): ${response.body}');
    }
  }

  // 2. Poll Simulation Status (Motor, Power, Countdown)
  Future<SimulatorState> getStatus() async {
    final uri = Uri.parse('$_baseUrl/api/v1/simulation/status');
    final response = await _client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return SimulatorState.fromJson(decoded);
    } else {
      throw Exception('Failed to fetch status: ${response.statusCode}');
    }
  }

  // 3. Fetch Command & Safety Trip History
  Future<List<HistoryEntry>> getHistory({int limit = 20}) async {
    final uri = Uri.parse('$_baseUrl/api/v1/assistant/history?limit=$limit');
    final response = await _client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final List events =
          data is Map ? (data['events'] ?? []) : (data is List ? data : []);
      return events.map((e) => HistoryEntry.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch history: ${response.statusCode}');
    }
  }

  // 4. Test Power Override / Auto-Cycle Config
  Future<void> configureSimulator({
    String? powerStatus,
    String? motorStatus,
    bool? autoCycle,
    bool? autoStart,
    int? cycleIntervalSeconds,
  }) async {
    final body = <String, dynamic>{};
    if (powerStatus != null) body['power_status'] = powerStatus;
    if (motorStatus != null) body['motor_status'] = motorStatus;
    if (autoCycle != null) body['auto_cycle'] = autoCycle;
    if (autoStart != null) body['auto_start'] = autoStart;
    if (cycleIntervalSeconds != null) {
      body['cycle_interval_seconds'] = cycleIntervalSeconds;
    }

    final uri = Uri.parse('$_baseUrl/api/v1/simulation/config');
    final response = await _client
        .post(
          uri,
          headers: _headers({'Content-Type': 'application/json'}),
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 5));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to configure simulator: ${response.statusCode}');
    }
  }

  // 5. Clear History on Backend
  Future<void> clearHistory() async {
    final uri = Uri.parse('$_baseUrl/api/v1/assistant/history');
    final response = await _client
        .delete(uri, headers: _headers())
        .timeout(const Duration(seconds: 5));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to clear history: ${response.statusCode}');
    }
  }

  // 6. Reset Simulation to default state (Scenario V01)
  Future<Map<String, dynamic>> resetSimulation() async {
    final uri = Uri.parse('$_baseUrl/api/v1/simulation/reset');
    final response = await _client
        .post(uri, headers: _headers())
        .timeout(const Duration(seconds: 5));
    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else if (response.statusCode == 204) {
      return {};
    } else {
      throw Exception('Failed to reset simulation: ${response.statusCode}');
    }
  }

  // 7. Get Notifications
  Future<NotificationsResponse> getNotifications({int limit = 50}) async {
    final uri = Uri.parse('$_baseUrl/api/v1/notifications?limit=$limit');
    final response = await _client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 5));
    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return NotificationsResponse.fromJson(decoded);
    } else {
      throw Exception('Failed to fetch notifications: ${response.statusCode}');
    }
  }

  // 8. Mark all Notifications as Read
  Future<void> markNotificationsRead() async {
    final uri = Uri.parse('$_baseUrl/api/v1/notifications/read');
    final response = await _client
        .post(uri, headers: _headers())
        .timeout(const Duration(seconds: 5));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception(
          'Failed to mark notifications read: ${response.statusCode}');
    }
  }

  // 9. Clear Notifications
  Future<void> clearNotifications() async {
    final uri = Uri.parse('$_baseUrl/api/v1/notifications/clear');
    final response = await _client
        .post(uri, headers: _headers())
        .timeout(const Duration(seconds: 5));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to clear notifications: ${response.statusCode}');
    }
  }

  // 10. Toggle / Set Auto-Start
  Future<Map<String, dynamic>> toggleAutoStart({bool? enabled}) async {
    final uri = Uri.parse('$_baseUrl/api/v1/simulation/autostart');
    final Map<String, dynamic> body = {};
    if (enabled != null) body['enabled'] = enabled;

    final response = await _client
        .post(
          uri,
          headers: _headers({'Content-Type': 'application/json; charset=utf-8'}),
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Failed to toggle auto-start: ${response.statusCode}');
    }
  }

  // 11. Live 3-Phase Electrical Diagnostics State (GET /api/v1/diagnostics/status)
  Future<ElectricalState> getElectricalStatus() async {
    final uri = Uri.parse('$_baseUrl/api/v1/diagnostics/status');
    final response = await _client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return ElectricalState.fromJson(decoded);
    } else {
      throw Exception('Failed to fetch electrical state: ${response.statusCode}');
    }
  }

  // 12. List Simulation Scenarios V01–V15 (GET /api/v1/simulation/scenarios)
  Future<List<ScenarioItem>> getScenarios() async {
    final uri = Uri.parse('$_baseUrl/api/v1/simulation/scenarios');
    final response = await _client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final List list = decoded['scenarios'] ?? [];
      return list.map((e) => ScenarioItem.fromJson(e)).toList();
    } else {
      throw Exception('Failed to list scenarios: ${response.statusCode}');
    }
  }

  // 13. Inject Simulation Scenario (POST /api/v1/simulation/scenarios)
  Future<ElectricalState> setScenario(String scenarioId) async {
    final uri = Uri.parse('$_baseUrl/api/v1/simulation/scenarios');
    final response = await _client
        .post(
          uri,
          headers: _headers({'Content-Type': 'application/json'}),
          body: jsonEncode({'scenario_id': scenarioId}),
        )
        .timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final stateMap = decoded['electrical_state'] ?? decoded['scenario']?['state'] ?? decoded;
      return ElectricalState.fromJson(Map<String, dynamic>.from(stateMap));
    } else {
      throw Exception('Failed to apply scenario: ${response.statusCode}');
    }
  }

  // 14. Check 3-Phase Availability (GET/POST /api/v1/diagnostics/check-phases)
  Future<Map<String, dynamic>> checkPhases() async {
    final uri = Uri.parse('$_baseUrl/api/v1/diagnostics/check-phases');
    final response = await _client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Failed to check phases: ${response.statusCode}');
    }
  }

  // 15. Check Voltage Thresholds (GET/POST /api/v1/diagnostics/check-voltage)
  Future<Map<String, dynamic>> checkVoltage() async {
    final uri = Uri.parse('$_baseUrl/api/v1/diagnostics/check-voltage');
    final response = await _client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Failed to check voltage: ${response.statusCode}');
    }
  }

  // 16. Check Voltage Imbalance (GET/POST /api/v1/diagnostics/check-imbalance)
  Future<Map<String, dynamic>> checkImbalance() async {
    final uri = Uri.parse('$_baseUrl/api/v1/diagnostics/check-imbalance');
    final response = await _client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Failed to check imbalance: ${response.statusCode}');
    }
  }

  // 17. Run Full Motor Diagnostics (POST /api/v1/diagnostics/diagnose-motor)
  Future<Map<String, dynamic>> diagnoseMotor({
    String? intent,
    String? target,
  }) async {
    final uri = Uri.parse('$_baseUrl/api/v1/diagnostics/diagnose-motor');
    final body = <String, dynamic>{};
    if (intent != null) body['intent'] = intent;
    if (target != null) body['target'] = target;

    final response = await _client
        .post(
          uri,
          headers: _headers({'Content-Type': 'application/json'}),
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Failed to diagnose motor: ${response.statusCode}');
    }
  }

  // 18. List Motor Schedules (GET /api/v1/schedules)
  Future<List<ScheduleEntry>> getSchedules() async {
    final uri = Uri.parse('$_baseUrl/api/v1/schedules');
    final response = await _client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final List list = decoded['schedules'] ?? [];
      return list
          .map((e) => ScheduleEntry.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      throw Exception('Failed to fetch schedules: ${response.statusCode}');
    }
  }

  // 19. Create & Optionally Activate Schedule (POST /api/v1/schedules)
  Future<List<ScheduleEntry>> createSchedule(
    ScheduleEntry entry, {
    bool activateImmediately = false,
  }) async {
    final uri = Uri.parse('$_baseUrl/api/v1/schedules');
    final response = await _client
        .post(
          uri,
          headers: _headers({'Content-Type': 'application/json; charset=utf-8'}),
          body: jsonEncode(
            entry.toJson(activateImmediately: activateImmediately),
          ),
        )
        .timeout(const Duration(seconds: 6));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final List list = decoded['schedules'] ?? [];
      return list
          .map((e) => ScheduleEntry.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      throw Exception('Failed to create schedule: ${response.statusCode}');
    }
  }

  // 20. Toggle Schedule Enabled (POST /api/v1/schedules/toggle)
  Future<List<ScheduleEntry>> toggleSchedule(String id, bool enabled) async {
    final uri = Uri.parse('$_baseUrl/api/v1/schedules/toggle');
    final response = await _client
        .post(
          uri,
          headers: _headers({'Content-Type': 'application/json'}),
          body: jsonEncode({'id': id, 'enabled': enabled}),
        )
        .timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final List list = decoded['schedules'] ?? [];
      return list
          .map((e) => ScheduleEntry.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      throw Exception('Failed to toggle schedule: ${response.statusCode}');
    }
  }

  // 21. Delete Schedule (POST /api/v1/schedules/delete)
  Future<List<ScheduleEntry>> deleteSchedule(String id) async {
    final uri = Uri.parse('$_baseUrl/api/v1/schedules/delete');
    final response = await _client
        .post(
          uri,
          headers: _headers({'Content-Type': 'application/json'}),
          body: jsonEncode({'id': id}),
        )
        .timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final List list = decoded['schedules'] ?? [];
      return list
          .map((e) => ScheduleEntry.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      throw Exception('Failed to delete schedule: ${response.statusCode}');
    }
  }

  // 22. Fetch Live Analytics (GET /api/v1/analytics?range=today|7d|30d)
  Future<AnalyticsData> getAnalytics({String range = 'today'}) async {
    final uri = Uri.parse('$_baseUrl/api/v1/analytics?range=$range');
    final response = await _client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 6));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return AnalyticsData.fromJson(Map<String, dynamic>.from(decoded));
    } else {
      throw Exception('Failed to fetch analytics: ${response.statusCode}');
    }
  }

  // 23. Cloud Human Voice Synthesis via ElevenLabs proxy (POST /api/v1/tts)
  Future<Uint8List?> synthesizeSpeech(
    String text, {
    String language = 'mr',
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/v1/tts');
      final response = await _client
          .post(
            uri,
            headers: _headers({'Content-Type': 'application/json; charset=utf-8'}),
            body: jsonEncode({
              'text': text,
              'language': language,
              'gender': 'male',
              'voice_id': 'pNInz6obpgDQGcFmaJgB',
            }),
          )
          .timeout(const Duration(seconds: 25));

      if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
        return response.bodyBytes;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  // 24. Check if Cloud TTS is configured on backend (GET /api/v1/tts/status)
  Future<bool> isCloudTtsConfigured() async {
    try {
      final uri = Uri.parse('$_baseUrl/api/v1/tts/status');
      final response = await _client
          .get(uri, headers: _headers())
          .timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        return decoded['configured'] == true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  // 25. Fetch localized Namaste greeting + backend male MP3 (GET /api/v1/assistant/greeting)
  Future<Map<String, dynamic>?> fetchGreeting({
    String language = 'mr',
  }) async {
    try {
      final uri =
          Uri.parse('$_baseUrl/api/v1/assistant/greeting?language=$language');
      final response = await _client
          .get(uri, headers: _headers())
          .timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        return Map<String, dynamic>.from(
          jsonDecode(utf8.decode(response.bodyBytes)),
        );
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  // 26. Acknowledge UI action execution back to backend (POST /api/v1/assistant/ui-ack)
  Future<Map<String, dynamic>?> acknowledgeUiAction({
    required String actionId,
    required bool success,
    String? error,
    String language = 'mr',
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/v1/assistant/ui-ack');
      final response = await _client
          .post(
            uri,
            headers: _headers({'Content-Type': 'application/json; charset=utf-8'}),
            body: jsonEncode({
              'action_id': actionId,
              'success': success,
              if (error != null && error.isNotEmpty) 'error': error,
              'language': language,
            }),
          )
          .timeout(const Duration(seconds: 25));
      if (response.statusCode == 200) {
        return Map<String, dynamic>.from(
          jsonDecode(utf8.decode(response.bodyBytes)),
        );
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  // 27. Verify backend version, LLM status, and registered capabilities (GET /api/v1/assistant/capabilities)
  Future<Map<String, dynamic>?> getAssistantCapabilities() async {
    try {
      final uri = Uri.parse('$_baseUrl/api/v1/assistant/capabilities');
      final response = await _client
          .get(uri, headers: _headers())
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        return Map<String, dynamic>.from(
          jsonDecode(utf8.decode(response.bodyBytes)),
        );
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// If localhost:8080 is unreachable (e.g., physical phone over Wi-Fi),
  /// probe LAN/emulator local host alternatives so local commands still work.
  Future<bool> tryAutoDiscoverLocalHost() async {
    final candidates = <String>[
      if (_baseUrl != 'http://localhost:8080') 'http://localhost:8080',
      if (_baseUrl != 'http://192.168.1.6:8080') 'http://192.168.1.6:8080',
      if (_baseUrl != 'http://10.0.2.2:8080') 'http://10.0.2.2:8080',
    ];
    for (final candidate in candidates) {
      try {
        final uri = Uri.parse('$candidate/health');
        final res =
            await _client.get(uri).timeout(const Duration(milliseconds: 1200));
        if (res.statusCode == 200) {
          _baseUrl = candidate;
          return true;
        }
      } catch (_) {}
    }
    return false;
  }
}
