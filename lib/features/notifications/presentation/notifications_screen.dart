import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/widgets/app_state_widgets.dart';
import '../../../core/widgets/premium_ui.dart';
import '../data/notifications_repository.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<Map<String, dynamic>>> _notifications;
  final Set<String> _readIds = {};
  final Set<String> _workingIds = {};

  @override
  void initState() {
    super.initState();
    _notifications = _load();
  }

  Future<List<Map<String, dynamic>>> _load() {
    final repository = context.read<NotificationsRepository>();
    return repository.isAvailable
        ? repository.getNotifications()
        : Future.value(const []);
  }

  Future<void> _refresh() async {
    final future = _load();
    setState(() => _notifications = future);
    await future;
  }

  String _value(Map<String, dynamic> item, List<String> keys) {
    for (final key in keys) {
      final value = item[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return '';
  }

  Future<void> _markRead(String id) async {
    if (id.isEmpty || !_workingIds.add(id)) return;
    setState(() {});
    try {
      await context.read<NotificationsRepository>().markRead(id);
      if (mounted) setState(() => _readIds.add(id));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('notification_read_failed'))),
      );
    } finally {
      if (mounted) setState(() => _workingIds.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final repository = context.watch<NotificationsRepository>();
    if (!repository.isAvailable) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 112),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EditorialHeader(
              eyebrow: context.tr('latest_activity'),
              title: context.tr('updates'),
              subtitle: context.tr('notifications_subtitle'),
            ),
            Expanded(
              child: AppEmptyState(
                icon: Icons.notifications_none_rounded,
                title: context.tr('notifications_pending_title'),
                message: context.tr('notifications_pending_body'),
              ),
            ),
          ],
        ),
      );
    }

    final colors = Theme.of(context).colorScheme;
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
              EditorialHeader(
                eyebrow: context.tr('latest_activity'),
                title: context.tr('updates'),
                subtitle: context.tr('notifications_subtitle'),
              ),
              const SizedBox(height: 16),
              if (snapshot.connectionState == ConnectionState.waiting)
                const SizedBox(height: 260, child: AppLoading())
              else if (snapshot.hasError)
                SizedBox(
                  height: 300,
                  child: AppErrorState(
                    message: context.tr('notifications_load_failed'),
                    onRetry: _refresh,
                  ),
                )
              else if (items.isEmpty)
                SizedBox(
                  height: 300,
                  child: AppEmptyState(
                    icon: Icons.notifications_none_rounded,
                    title: context.tr('notifications_empty_title'),
                    message: context.tr('notifications_empty_body'),
                  ),
                )
              else
                ...items.map((item) {
                  final id = _value(item, ['id', 'notificationId']);
                  final title = _value(item, ['title', 'heading']);
                  final body = _value(item, ['message', 'body', 'description']);
                  final read =
                      _readIds.contains(id) ||
                      item['isRead'] == true ||
                      item['read'] == true;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: id.isEmpty || read ? null : () => _markRead(id),
                        child: PremiumCard(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                backgroundColor: read
                                    ? colors.surfaceContainerHigh
                                    : colors.primaryContainer,
                                child: Icon(
                                  Icons.notifications_outlined,
                                  color: read
                                      ? colors.onSurfaceVariant
                                      : colors.primary,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title.isEmpty
                                          ? context.tr('notification')
                                          : title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    if (body.isNotEmpty) ...[
                                      const SizedBox(height: 5),
                                      Text(
                                        body,
                                        style: TextStyle(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                    if (id.isEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        context.tr('action_unavailable'),
                                        style: TextStyle(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (_workingIds.contains(id))
                                const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              else if (read)
                                Icon(
                                  Icons.done_all_rounded,
                                  color: colors.primary,
                                ),
                            ],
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
}
