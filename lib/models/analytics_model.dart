import 'motor_models.dart';

class AnalyticsDayPoint {
  final String label;
  final String date;
  final int events;
  final int starts;
  final int trips;

  const AnalyticsDayPoint({
    required this.label,
    required this.date,
    required this.events,
    required this.starts,
    required this.trips,
  });

  factory AnalyticsDayPoint.fromJson(Map<String, dynamic> json) {
    return AnalyticsDayPoint(
      label: json['label']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      events: (json['events'] is num) ? (json['events'] as num).toInt() : 0,
      starts: (json['starts'] is num) ? (json['starts'] as num).toInt() : 0,
      trips: (json['trips'] is num) ? (json['trips'] as num).toInt() : 0,
    );
  }
}

class ProtectionSummary {
  final bool overtempOk;
  final bool overloadOk;
  final bool voltageOk;
  final bool phaseOk;

  const ProtectionSummary({
    this.overtempOk = true,
    this.overloadOk = true,
    this.voltageOk = true,
    this.phaseOk = true,
  });

  bool get allSafe => overtempOk && overloadOk && voltageOk && phaseOk;

  factory ProtectionSummary.fromJson(Map<String, dynamic> json) {
    return ProtectionSummary(
      overtempOk: json['overtemp_ok'] != false,
      overloadOk: json['overload_ok'] != false,
      voltageOk: json['voltage_ok'] != false,
      phaseOk: json['phase_ok'] != false,
    );
  }
}

class AnalyticsData {
  final String range;
  final int totalCommands;
  final int totalStarts;
  final int totalAutoStarts;
  final int totalSafetyTrips;
  final int totalPowerOutages;
  final int activeSchedules;
  final double currentAmps;
  final double frequencyHz;
  final double temperatureCelsius;
  final int phasesAvailable;
  final double voltageImbalancePct;
  final ProtectionSummary protection;
  final List<AnalyticsDayPoint> weeklySeries;
  final List<HistoryEntry> recentEvents;

  const AnalyticsData({
    required this.range,
    required this.totalCommands,
    required this.totalStarts,
    required this.totalAutoStarts,
    required this.totalSafetyTrips,
    required this.totalPowerOutages,
    required this.activeSchedules,
    required this.currentAmps,
    required this.frequencyHz,
    required this.temperatureCelsius,
    required this.phasesAvailable,
    required this.voltageImbalancePct,
    required this.protection,
    required this.weeklySeries,
    required this.recentEvents,
  });

  factory AnalyticsData.fromJson(Map<String, dynamic> json) {
    final seriesRaw = json['weekly_series'];
    final eventsRaw = json['recent_events'];
    final protRaw = json['protection'];

    return AnalyticsData(
      range: json['range']?.toString() ?? 'today',
      totalCommands: (json['total_commands'] is num)
          ? (json['total_commands'] as num).toInt()
          : 0,
      totalStarts: (json['total_starts'] is num)
          ? (json['total_starts'] as num).toInt()
          : 0,
      totalAutoStarts: (json['total_auto_starts'] is num)
          ? (json['total_auto_starts'] as num).toInt()
          : 0,
      totalSafetyTrips: (json['total_safety_trips'] is num)
          ? (json['total_safety_trips'] as num).toInt()
          : 0,
      totalPowerOutages: (json['total_power_outages'] is num)
          ? (json['total_power_outages'] as num).toInt()
          : 0,
      activeSchedules: (json['active_schedules'] is num)
          ? (json['active_schedules'] as num).toInt()
          : 0,
      currentAmps: (json['current_amps'] is num)
          ? (json['current_amps'] as num).toDouble()
          : 0.0,
      frequencyHz: (json['frequency_hz'] is num)
          ? (json['frequency_hz'] as num).toDouble()
          : 50.0,
      temperatureCelsius: (json['temperature_celsius'] is num)
          ? (json['temperature_celsius'] as num).toDouble()
          : 40.0,
      phasesAvailable: (json['phases_available'] is num)
          ? (json['phases_available'] as num).toInt()
          : 3,
      voltageImbalancePct: (json['voltage_imbalance_pct'] is num)
          ? (json['voltage_imbalance_pct'] as num).toDouble()
          : 0.0,
      protection: protRaw is Map
          ? ProtectionSummary.fromJson(Map<String, dynamic>.from(protRaw))
          : const ProtectionSummary(),
      weeklySeries: seriesRaw is List
          ? seriesRaw
              .map((e) =>
                  AnalyticsDayPoint.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      recentEvents: eventsRaw is List
          ? eventsRaw
              .map((e) => HistoryEntry.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
    );
  }
}
