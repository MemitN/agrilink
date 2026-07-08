enum AppNotificationKind { loanApproval, priceAlert, weatherAlert, inquiry, communityMessage, system }

class AppNotification {
  final String id;
  final String title;
  final String body;
  final AppNotificationKind kind;
  final DateTime timestamp;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.kind,
    required this.timestamp,
    this.isRead = false,
  });

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      kind: kind,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
    );
  }
}
