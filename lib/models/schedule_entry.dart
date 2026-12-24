class ScheduleEntry {
  final String id;
  final String name;
  final String motorId;
  final String motorName;
  final int startHour; // 1-12
  final int startMinute; // 0-59
  final bool startIsPm;
  final int stopHour; // 1-12
  final int stopMinute; // 0-59
  final bool stopIsPm;
  final Set<String> days; // {'Mon', 'Tue', ...}
  final bool enabled;

  const ScheduleEntry({
    required this.id,
    required this.name,
    this.motorId = 'main',
    this.motorName = 'Main Pump',
    required this.startHour,
    this.startMinute = 0,
    required this.startIsPm,
    required this.stopHour,
    this.stopMinute = 0,
    required this.stopIsPm,
    required this.days,
    this.enabled = true,
  });

  int get start24 => (startHour % 12) + (startIsPm ? 12 : 0);
  int get stop24 => (stopHour % 12) + (stopIsPm ? 12 : 0);

  int get durationHours {
    final startTotal = start24 * 60 + startMinute;
    final stopTotal = stop24 * 60 + stopMinute;
    final diff = stopTotal - startTotal;
    final mins = diff <= 0 ? diff + 24 * 60 : diff;
    return (mins / 60).round();
  }

  String get startFormatted =>
      '${startHour.toString().padLeft(2, '0')}:${startMinute.toString().padLeft(2, '0')} ${startIsPm ? 'PM' : 'AM'}';

  String get stopFormatted =>
      '${stopHour.toString().padLeft(2, '0')}:${stopMinute.toString().padLeft(2, '0')} ${stopIsPm ? 'PM' : 'AM'}';

  factory ScheduleEntry.fromJson(Map<String, dynamic> json) {
    final daysRaw = json['days'];
    final daysSet = daysRaw is List
        ? daysRaw.map((e) => e.toString()).toSet()
        : <String>{};
    return ScheduleEntry(
      id: json['id']?.toString() ??
          'sch_${DateTime.now().millisecondsSinceEpoch}',
      name: json['name']?.toString() ?? 'Custom Schedule',
      motorId: json['motor_id']?.toString() ?? 'main',
      motorName: json['motor_name']?.toString() ?? 'Main Pump (5.0 HP)',
      startHour: (json['start_hour'] is num)
          ? (json['start_hour'] as num).toInt()
          : 6,
      startMinute: (json['start_minute'] is num)
          ? (json['start_minute'] as num).toInt()
          : 0,
      startIsPm: json['start_is_pm'] == true,
      stopHour: (json['stop_hour'] is num)
          ? (json['stop_hour'] as num).toInt()
          : 10,
      stopMinute: (json['stop_minute'] is num)
          ? (json['stop_minute'] as num).toInt()
          : 0,
      stopIsPm: json['stop_is_pm'] == true,
      days: daysSet,
      enabled: json['enabled'] == true,
    );
  }

  Map<String, dynamic> toJson({bool activateImmediately = false}) {
    return {
      'name': name,
      'motor_id': motorId,
      'motor_name': motorName,
      'start_hour': startHour,
      'start_minute': startMinute,
      'start_is_pm': startIsPm,
      'stop_hour': stopHour,
      'stop_minute': stopMinute,
      'stop_is_pm': stopIsPm,
      'days': days.toList(),
      'enabled': enabled,
      if (activateImmediately) 'activate_immediately': true,
    };
  }

  ScheduleEntry copyWith({
    String? name,
    String? motorId,
    String? motorName,
    int? startHour,
    int? startMinute,
    bool? startIsPm,
    int? stopHour,
    int? stopMinute,
    bool? stopIsPm,
    Set<String>? days,
    bool? enabled,
  }) {
    return ScheduleEntry(
      id: id,
      name: name ?? this.name,
      motorId: motorId ?? this.motorId,
      motorName: motorName ?? this.motorName,
      startHour: startHour ?? this.startHour,
      startMinute: startMinute ?? this.startMinute,
      startIsPm: startIsPm ?? this.startIsPm,
      stopHour: stopHour ?? this.stopHour,
      stopMinute: stopMinute ?? this.stopMinute,
      stopIsPm: stopIsPm ?? this.stopIsPm,
      days: days ?? this.days,
      enabled: enabled ?? this.enabled,
    );
  }
}
