enum HistoryEventType {
  motorStarted,
  motorStopped,
  powerCheck,
  waterFlow,
  voltageAlert,
}

class HistoryEntry {
  final String id;
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final HistoryEventType type;
  final String? duration;

  const HistoryEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    required this.type,
    this.duration,
  });
}
