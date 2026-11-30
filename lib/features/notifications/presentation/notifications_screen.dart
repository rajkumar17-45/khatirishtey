import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/widgets/app_state_widgets.dart';
import '../data/notifications_repository.dart';
import '../../../core/widgets/premium_ui.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<Map<String, dynamic>>> _notifications;
  final Set<String> _readIds = {};

  @override
  void initState() {
    super.initState();
    _notifications = context.read<NotificationsRepository>().getNotifications();
  }

  Future<void> _refresh() async {
    final future = context.read<NotificationsRepository>().getNotifications();
    setState(() => _notifications = future);
    await future;
  }

  String _text(Map<String, dynamic> item, List<String> keys) {
    for (final key in keys) {
      final value = item[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return '';
  }

  Future<void> _markRead(String id) async {
    if (id.isEmpty || _readIds.contains(id)) return;
    try {
      await context.read<NotificationsRepository>().markRead(id);
      if (mounted) setState(() => _readIds.add(id));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('notification_read_failed'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _notifications,
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <Map<String, dynamic>>[];
        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 112),
            children: [
              const SoftEntrance(
                child: EditorialHeader(
                  eyebrow: 'Latest activity',
                  title: 'Updates',
                ),
              ),
              const SizedBox(height: 5),
              Text(
                context.tr('notifications_subtitle'),
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 64),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (snapshot.hasError)
                AppErrorState(
                  message: context.tr('notifications_load_failed'),
                  onRetry: _refresh,
                )
              else if (items.isEmpty)
                _EmptyNotifications()
              else
                ...items.map((item) {
                  final id = _text(item, ['id', 'notificationId']);
                  final title = _text(item, ['title', 'heading']);
                  final body = _text(item, ['message', 'body', 'description']);
                  final isRead =
                      _readIds.contains(id) ||
                      item['isRead'] == true ||
                      item['read'] == true;
                  final icon = _notificationIcon(
                    _text(item, ['type', 'event', 'category']),
                  );

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isRead
                              ? [colors.surface, colors.surfaceContainerLow]
                              : [
                                  colors.primaryContainer.withValues(
                                    alpha: .72,
                                  ),
                                  colors.surface,
                                  colors.secondaryContainer.withValues(
                                    alpha: .18,
                                  ),
                                ],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: colors.primary.withValues(
                              alpha: isRead ? .05 : .11,
                            ),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(15),
                          onTap: isRead ? null : () => _markRead(id),
                          child: Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: colors.outlineVariant.withValues(
                                  alpha: .65,
                                ),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: isRead
                                        ? colors.surfaceContainerHigh
                                        : colors.primaryContainer,
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: Icon(
                                    icon,
                                    color: isRead
                                        ? colors.onSurfaceVariant
                                        : colors.primary,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 13),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              title.isEmpty
                                                  ? context.tr('notification')
                                                  : title,
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                          if (!isRead)
                                            Container(
                                              width: 7,
                                              height: 7,
                                              decoration: BoxDecoration(
                                                color: colors.primary,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                        ],
                                      ),
                                      if (body.isNotEmpty) ...[
                                        const SizedBox(height: 5),
                                        Text(
                                          body,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: colors.onSurfaceVariant,
                                                height: 1.45,
                                              ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  IconData _notificationIcon(String type) {
    final value = type.toLowerCase();
    if (value.contains('interest') || value.contains('match')) {
      return Icons.favorite_outline_rounded;
    }
    if (value.contains('member') || value.contains('payment')) {
      return Icons.workspace_premium_outlined;
    }
    return Icons.notifications_none_rounded;
  }
}

class _EmptyNotifications extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 18),
      child: Column(
        children: [
          Icon(
            Icons.notifications_none_rounded,
            size: 32,
            color: colors.primary,
          ),
          const SizedBox(height: 12),
          Text(
            context.tr('notifications_empty'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}
