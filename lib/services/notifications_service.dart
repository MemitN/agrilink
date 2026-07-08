import '../core/api_client.dart';
import '../core/result.dart';
import '../models/notification.dart';

abstract class NotificationsService {
  Future<Result<List<AppNotification>>> getNotifications();
  Future<Result<void>> markAsRead(String id);
  Future<Result<void>> markAllAsRead();
}

class MockNotificationsService implements NotificationsService {
  final ApiClient _client;
  final List<AppNotification> _notifications = [
    AppNotification(
      id: 'n1',
      title: 'Seed loan approved',
      body: 'Your loan of KSh 15,000 for seeds has been approved and disbursed.',
      kind: AppNotificationKind.loanApproval,
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    AppNotification(
      id: 'n2',
      title: 'Maize price update',
      body: 'Maize is now KSh 4,200 per bag in Kisii county, down 6% this week.',
      kind: AppNotificationKind.priceAlert,
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
    ),
    AppNotification(
      id: 'n3',
      title: 'Heavy rain expected Wednesday',
      body: 'Up to 40mm forecast. Consider delaying fertilizer application.',
      kind: AppNotificationKind.weatherAlert,
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
    ),
    AppNotification(
      id: 'n4',
      title: 'New inquiry on your listing',
      body: 'James M. is interested in your 10 acres, Kisii county listing.',
      kind: AppNotificationKind.inquiry,
      timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
      isRead: true,
    ),
    AppNotification(
      id: 'n5',
      title: 'New reply in Kisii farmers community',
      body: 'Peter K. replied to your post about tomato leafminer treatment.',
      kind: AppNotificationKind.communityMessage,
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      isRead: true,
    ),
  ];

  MockNotificationsService(this._client);

  @override
  Future<Result<List<AppNotification>>> getNotifications() async {
    final res = await _client.get('/notifications');
    return res.when(ok: (_) => Result.ok(List.unmodifiable(_notifications)), error: (m) => Result.error(m));
  }

  @override
  Future<Result<void>> markAsRead(String id) async {
    final res = await _client.patch('/notifications/$id', body: {'isRead': true});
    return res.when(
      ok: (_) {
        final index = _notifications.indexWhere((n) => n.id == id);
        if (index != -1) {
          _notifications[index] = _notifications[index].copyWith(isRead: true);
        }
        return const Result.ok(null);
      },
      error: (m) => Result.error(m),
    );
  }

  @override
  Future<Result<void>> markAllAsRead() async {
    final res = await _client.patch('/notifications/mark-all-read');
    return res.when(
      ok: (_) {
        for (int i = 0; i < _notifications.length; i++) {
          _notifications[i] = _notifications[i].copyWith(isRead: true);
        }
        return const Result.ok(null);
      },
      error: (m) => Result.error(m),
    );
  }
}
