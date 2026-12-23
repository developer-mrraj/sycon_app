class AppNotification {
  final int id;
  final String title;
  final String message;
  final String timestamp;
  final String type;
  final String severity;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.type,
    required this.severity,
    this.isRead = false,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      timestamp: json['timestamp']?.toString() ?? DateTime.now().toIso8601String(),
      type: json['type']?.toString() ?? 'INFO',
      severity: json['severity']?.toString() ?? 'INFO',
      isRead: json['read'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'timestamp': timestamp,
      'type': type,
      'severity': severity,
      'read': isRead,
    };
  }

  bool get isCritical => severity.toUpperCase() == 'CRITICAL';
  bool get isTrip => type == 'POWER_CUT_TRIP';
}

class NotificationsResponse {
  final List<AppNotification> notifications;
  final int unreadCount;
  final int total;

  NotificationsResponse({
    required this.notifications,
    required this.unreadCount,
    required this.total,
  });

  factory NotificationsResponse.fromJson(Map<String, dynamic> json) {
    final list = (json['notifications'] as List?)
            ?.map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    return NotificationsResponse(
      notifications: list,
      unreadCount: json['unread_count'] is int ? json['unread_count'] : list.where((n) => !n.isRead).length,
      total: json['total'] is int ? json['total'] : list.length,
    );
  }
}

