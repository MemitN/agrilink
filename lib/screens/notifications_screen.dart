import 'package:flutter/material.dart';
import '../core/haptics.dart';
import '../core/service_locator.dart';
import '../models/notification.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';
import '../widgets/async_builder.dart';
import '../widgets/empty_state.dart';
import '../widgets/skeleton.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification>? _notifications;

  Future<void> _markAllRead() async {
    AppHaptics.tick();
    final result = await ServiceLocator.notifications.markAllAsRead();
    result.when(
      ok: (_) {
        if (_notifications != null) {
          setState(() {
            _notifications = _notifications!.map((n) => n.copyWith(isRead: true)).toList();
          });
        }
      },
      error: (_) {},
    );
  }

  Future<void> _markOneRead(String id) async {
    final result = await ServiceLocator.notifications.markAsRead(id);
    result.when(
      ok: (_) {
        if (_notifications != null) {
          setState(() {
            _notifications = _notifications!
                .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
                .toList();
          });
        }
      },
      error: (_) {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: _markAllRead,
            child: Text('Mark all read', style: AppType.body(size: 12, color: AppColors.textOnDark)),
          ),
        ],
      ),
      body: AsyncBuilder<List<AppNotification>>(
        load: () => ServiceLocator.notifications.getNotifications(),
        skeleton: const SkeletonList(count: 4),
        builder: (context, notifications) {
          _notifications ??= notifications;
          final list = _notifications!;
          if (list.isEmpty) {
            return const _EmptyNotifications();
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpace.lg),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpace.sm),
            itemBuilder: (context, index) {
              final n = list[index];
              return _NotificationTile(notification: n, onTap: () => _markOneRead(n.id));
            },
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;
  const _NotificationTile({required this.notification, required this.onTap});

  IconData get _icon {
    switch (notification.kind) {
      case AppNotificationKind.loanApproval:
        return Icons.account_balance_wallet_outlined;
      case AppNotificationKind.priceAlert:
        return Icons.trending_up;
      case AppNotificationKind.weatherAlert:
        return Icons.cloud_outlined;
      case AppNotificationKind.inquiry:
        return Icons.mail_outline;
      case AppNotificationKind.communityMessage:
        return Icons.forum_outlined;
      case AppNotificationKind.system:
        return Icons.info_outline;
    }
  }

  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: notification.isRead ? AppColors.white : AppColors.verifiedBg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.cardBorder, width: 0.75),
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.all(AppSpace.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: AppColors.parchmentDeep, shape: BoxShape.circle),
                child: Icon(_icon, size: 17, color: AppColors.forest),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(notification.title, style: AppType.body(size: 13, weight: FontWeight.w500))),
                        if (!notification.isRead)
                          Container(width: 7, height: 7, decoration: BoxDecoration(color: AppColors.forest, shape: BoxShape.circle)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(notification.body, style: AppType.body(size: 12, color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    Text(_timeAgo(notification.timestamp), style: AppType.data(size: 10, color: AppColors.textHint, weight: FontWeight.w400)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications();

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.notifications_none,
      title: "You're all caught up",
      message: 'New loan, price, and weather alerts will show up here.',
    );
  }
}
