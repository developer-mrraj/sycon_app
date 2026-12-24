class SimulatorState {
  final String motorStatus; // "OFF" | "RUNNING"
  final String powerStatus; // "AVAILABLE" | "UNAVAILABLE"
  final bool autoCycleEnabled;
  final bool autoStartEnabled;
  final int cycleIntervalSeconds;
  final int nextToggleInSeconds;

  SimulatorState({
    required this.motorStatus,
    required this.powerStatus,
    required this.autoCycleEnabled,
    this.autoStartEnabled = false,
    required this.cycleIntervalSeconds,
    required this.nextToggleInSeconds,
  });

  factory SimulatorState.fromJson(Map<String, dynamic> json) {
    return SimulatorState(
      motorStatus: json['motor_status'] ?? 'OFF',
      powerStatus: json['power_status'] ?? 'UNKNOWN',
      autoCycleEnabled: json['auto_cycle_enabled'] ?? false,
      autoStartEnabled: json['auto_start_enabled'] ?? false,
      cycleIntervalSeconds: json['cycle_interval_seconds'] ?? 30,
      nextToggleInSeconds: json['next_toggle_in_seconds'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'motor_status': motorStatus,
      'power_status': powerStatus,
      'auto_cycle_enabled': autoCycleEnabled,
      'auto_start_enabled': autoStartEnabled,
      'cycle_interval_seconds': cycleIntervalSeconds,
      'next_toggle_in_seconds': nextToggleInSeconds,
    };
  }

  bool get isMotorRunning => motorStatus.toUpperCase() == 'RUNNING';
  bool get isPowerAvailable => powerStatus.toUpperCase() == 'AVAILABLE';

  SimulatorState copyWith({
    String? motorStatus,
    String? powerStatus,
    bool? autoCycleEnabled,
    bool? autoStartEnabled,
    int? cycleIntervalSeconds,
    int? nextToggleInSeconds,
  }) {
    return SimulatorState(
      motorStatus: motorStatus ?? this.motorStatus,
      powerStatus: powerStatus ?? this.powerStatus,
      autoCycleEnabled: autoCycleEnabled ?? this.autoCycleEnabled,
      autoStartEnabled: autoStartEnabled ?? this.autoStartEnabled,
      cycleIntervalSeconds: cycleIntervalSeconds ?? this.cycleIntervalSeconds,
      nextToggleInSeconds: nextToggleInSeconds ?? this.nextToggleInSeconds,
    );
  }
}

class UIAction {
  final String actionId;
  final String type;
  final String? screen;
  final Map<String, dynamic> data;

  UIAction({
    this.actionId = '',
    required this.type,
    this.screen,
    this.data = const {},
  });

  factory UIAction.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'] ?? json['payload'] ?? json['params'];
    return UIAction(
      actionId: (json['action_id'] ?? '').toString(),
      type: (json['type'] ?? json['action'] ?? '').toString(),
      screen: json['screen']?.toString() ??
          json['target']?.toString() ??
          json['route']?.toString(),
      data: rawData is Map
          ? Map<String, dynamic>.from(rawData)
          : const {},
    );
  }

  Map<String, dynamic> toJson() => {
        if (actionId.isNotEmpty) 'action_id': actionId,
        'type': type,
        if (screen != null) 'screen': screen,
        if (data.isNotEmpty) 'data': data,
      };
}

class OperationResult {
  final String tool;
  final bool success;
  final String message;

  OperationResult({
    required this.tool,
    required this.success,
    this.message = '',
  });

  factory OperationResult.fromJson(Map<String, dynamic> json) {
    return OperationResult(
      tool: (json['tool'] ?? json['name'] ?? '').toString(),
      success: json['success'] ?? false,
      message: (json['message'] ?? json['error'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'tool': tool,
        'success': success,
        if (message.isNotEmpty) 'message': message,
      };
}

class PendingConfirmation {
  final String action;
  final String prompt;
  final String? targetMotor;

  PendingConfirmation({
    required this.action,
    required this.prompt,
    this.targetMotor,
  });

  factory PendingConfirmation.fromJson(Map<String, dynamic> json) {
    return PendingConfirmation(
      action: (json['action'] ?? json['tool'] ?? '').toString(),
      prompt: (json['prompt'] ?? json['message'] ?? '').toString(),
      targetMotor: json['target_motor']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'action': action,
        'prompt': prompt,
        if (targetMotor != null) 'target_motor': targetMotor,
      };
}

class ChatResponse {
  final bool success;
  final String language;
  final String intent;
  final SimulatorState simulatedState;
  final ElectricalState? electricalState;
  final String assistantReply;
  final String assistantState;
  final String appMode;
  final bool llmAvailable;
  final String llmStatus;
  final PendingConfirmation? pendingConfirmation;
  final List<OperationResult> operations;
  final List<UIAction> uiActions;

  ChatResponse({
    required this.success,
    required this.language,
    required this.intent,
    required this.simulatedState,
    this.electricalState,
    required this.assistantReply,
    this.assistantState = 'idle',
    this.appMode = 'simulator',
    this.llmAvailable = false,
    this.llmStatus = '',
    this.pendingConfirmation,
    this.operations = const [],
    this.uiActions = const [],
  });

  factory ChatResponse.fromJson(Map<String, dynamic> json) {
    final rawOps = json['operations'];
    final rawActions = json['ui_actions'];
    return ChatResponse(
      success: json['success'] ?? false,
      language: json['language'] ?? 'mr',
      intent: json['intent'] ?? 'UNKNOWN',
      simulatedState: SimulatorState.fromJson(
        json['simulated_state'] != null
            ? Map<String, dynamic>.from(json['simulated_state'])
            : {},
      ),
      electricalState: json['electrical_state'] != null
          ? ElectricalState.fromJson(
              Map<String, dynamic>.from(json['electrical_state']))
          : null,
      assistantReply: json['assistant_reply'] ?? '',
      assistantState: (json['assistant_state'] ?? 'idle').toString(),
      appMode: (json['app_mode'] ?? 'simulator').toString(),
      llmAvailable: json['llm_available'] ?? false,
      llmStatus: (json['llm_status'] ?? '').toString(),
      pendingConfirmation: json['pending_confirmation'] is Map
          ? PendingConfirmation.fromJson(
              Map<String, dynamic>.from(json['pending_confirmation']))
          : null,
      operations: rawOps is List
          ? rawOps
              .whereType<Map>()
              .map((e) => OperationResult.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      uiActions: rawActions is List
          ? rawActions
              .whereType<Map>()
              .map((e) => UIAction.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'language': language,
      'intent': intent,
      'simulated_state': simulatedState.toJson(),
      if (electricalState != null) 'electrical_state': electricalState!.toJson(),
      'assistant_reply': assistantReply,
      'assistant_state': assistantState,
      if (pendingConfirmation != null)
        'pending_confirmation': pendingConfirmation!.toJson(),
      if (operations.isNotEmpty)
        'operations': operations.map((e) => e.toJson()).toList(),
      if (uiActions.isNotEmpty)
        'ui_actions': uiActions.map((e) => e.toJson()).toList(),
    };
  }
}

class HistoryEntry {
  final int id;
  final String timestamp;
  final String rawMessage;
  final String language;
  final String intent;
  final String powerStatus;
  final String motorStatusBefore;
  final String motorStatusAfter;
  final String assistantReply;
  final String trigger;

  HistoryEntry({
    required this.id,
    required this.timestamp,
    required this.rawMessage,
    required this.language,
    required this.intent,
    required this.powerStatus,
    required this.motorStatusBefore,
    required this.motorStatusAfter,
    required this.assistantReply,
    required this.trigger,
  });

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      timestamp: json['timestamp']?.toString() ?? '',
      rawMessage: json['raw_message']?.toString() ?? '',
      language: json['language']?.toString() ?? '',
      intent: json['intent']?.toString() ?? '',
      powerStatus: json['power_status']?.toString() ?? '',
      motorStatusBefore: json['motor_status_before']?.toString() ?? '',
      motorStatusAfter: json['motor_status_after']?.toString() ?? '',
      assistantReply: json['assistant_reply']?.toString() ?? '',
      trigger: json['trigger']?.toString() ?? 'USER_COMMAND',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp,
      'raw_message': rawMessage,
      'language': language,
      'intent': intent,
      'power_status': powerStatus,
      'motor_status_before': motorStatusBefore,
      'motor_status_after': motorStatusAfter,
      'assistant_reply': assistantReply,
      'trigger': trigger,
    };
  }
}

// ── 3-Phase Electrical & Diagnostics Models ──

class PhaseReading {
  final double voltage;
  final bool available;
  final String status; // NORMAL, LOW, HIGH, MISSING, ZERO

  const PhaseReading({
    required this.voltage,
    required this.available,
    required this.status,
  });

  factory PhaseReading.fromJson(Map<String, dynamic> json) {
    final v = (json['voltage'] is num) ? (json['voltage'] as num).toDouble() : 0.0;
    return PhaseReading(
      voltage: v,
      available: json['available'] ?? (v > 0),
      status: json['status']?.toString() ?? (v > 0 ? 'NORMAL' : 'MISSING'),
    );
  }

  Map<String, dynamic> toJson() => {
        'voltage': voltage,
        'available': available,
        'status': status,
      };
}

class ElectricalState {
  final bool simulationMode;
  final String scenarioId;
  final String scenarioName;
  final PhaseReading r;
  final PhaseReading y;
  final PhaseReading b;
  final int phasesAvailable;
  final int phasesTotal;
  final double voltageImbalancePct;
  final String motorStatus;
  final String tripStatus;
  final bool overloadActive;
  final bool overtemperatureActive;
  final double temperatureCelsius;
  final double currentAmps;
  final double frequencyHz;
  final List<String> activeFaults;

  ElectricalState({
    required this.simulationMode,
    required this.scenarioId,
    required this.scenarioName,
    required this.r,
    required this.y,
    required this.b,
    required this.phasesAvailable,
    required this.phasesTotal,
    required this.voltageImbalancePct,
    required this.motorStatus,
    required this.tripStatus,
    this.overloadActive = false,
    this.overtemperatureActive = false,
    this.temperatureCelsius = 40.0,
    this.currentAmps = 0.0,
    this.frequencyHz = 50.0,
    this.activeFaults = const [],
  });

  factory ElectricalState.fromJson(Map<String, dynamic> json) {
    final rJson = json['r_phase'] ?? json['r'] ?? {};
    final yJson = json['y_phase'] ?? json['y'] ?? {};
    final bJson = json['b_phase'] ?? json['b'] ?? {};

    final faultsRaw = json['active_faults'];
    final List<String> faults = faultsRaw is List
        ? faultsRaw.map((e) => e.toString()).toList()
        : [];

    return ElectricalState(
      simulationMode: json['simulation_mode'] ?? true,
      scenarioId: json['scenario_id']?.toString() ?? 'V01',
      scenarioName: json['scenario_name']?.toString() ?? 'Normal voltage',
      r: PhaseReading.fromJson(Map<String, dynamic>.from(rJson)),
      y: PhaseReading.fromJson(Map<String, dynamic>.from(yJson)),
      b: PhaseReading.fromJson(Map<String, dynamic>.from(bJson)),
      phasesAvailable: json['phases_available'] ?? 3,
      phasesTotal: json['phases_total'] ?? 3,
      voltageImbalancePct: (json['voltage_imbalance_pct'] is num)
          ? (json['voltage_imbalance_pct'] as num).toDouble()
          : 0.0,
      motorStatus: json['motor_status']?.toString() ?? 'OFF',
      tripStatus: json['trip_status']?.toString() ?? 'NONE',
      overloadActive: json['overload_active'] ?? false,
      overtemperatureActive: json['overtemperature_active'] ?? false,
      temperatureCelsius: (json['temperature_celsius'] is num)
          ? (json['temperature_celsius'] as num).toDouble()
          : 40.0,
      currentAmps: (json['current_amps'] is num)
          ? (json['current_amps'] as num).toDouble()
          : 0.0,
      frequencyHz: (json['frequency_hz'] is num)
          ? (json['frequency_hz'] as num).toDouble()
          : 50.0,
      activeFaults: faults,
    );
  }

  Map<String, dynamic> toJson() => {
        'simulation_mode': simulationMode,
        'scenario_id': scenarioId,
        'scenario_name': scenarioName,
        'r_phase': r.toJson(),
        'y_phase': y.toJson(),
        'b_phase': b.toJson(),
        'phases_available': phasesAvailable,
        'phases_total': phasesTotal,
        'voltage_imbalance_pct': voltageImbalancePct,
        'motor_status': motorStatus,
        'trip_status': tripStatus,
        'overload_active': overloadActive,
        'overtemperature_active': overtemperatureActive,
        'temperature_celsius': temperatureCelsius,
        'current_amps': currentAmps,
        'frequency_hz': frequencyHz,
        'active_faults': activeFaults,
      };
}

class ScenarioItem {
  final String id;
  final String title;
  final String description;
  final String expectedDiagnosis;

  ScenarioItem({
    required this.id,
    required this.title,
    required this.description,
    required this.expectedDiagnosis,
  });

  factory ScenarioItem.fromJson(Map<String, dynamic> json) {
    return ScenarioItem(
      id: json['id']?.toString() ?? '',
      title: json['scenario']?.toString() ??
          json['title']?.toString() ??
          json['id']?.toString() ??
          '',
      description: json['description']?.toString() ?? '',
      expectedDiagnosis: json['expected_diagnosis']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'scenario': title,
        'description': description,
        'expected_diagnosis': expectedDiagnosis,
      };
}

