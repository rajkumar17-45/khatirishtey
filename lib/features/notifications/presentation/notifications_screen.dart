// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
//
// import '../../../app/localization/localization_extension.dart';
// import '../../../core/widgets/app_state_widgets.dart';
// import '../data/notifications_repository.dart';
// import '../../../core/widgets/premium_ui.dart';
//
// class NotificationsScreen extends StatefulWidget {
//   const NotificationsScreen({super.key});
//
//   @override
//   State<NotificationsScreen> createState() => _NotificationsScreenState();
// }
//
// class _NotificationsScreenState extends State<NotificationsScreen> {
//   late Future<List<Map<String, dynamic>>> _notifications;
//   final Set<String> _readIds = {};
//
//   @override
//   void initState() {
//     super.initState();
//     _notifications = context.read<NotificationsRepository>().getNotifications();
//   }
//
//   Future<void> _refresh() async {
//     final future = context.read<NotificationsRepository>().getNotifications();
//     setState(() => _notifications = future);
//     await future;
//   }
//
//   String _text(Map<String, dynamic> item, List<String> keys) {
//     for (final key in keys) {
//       final value = item[key];
//       if (value != null && value.toString().trim().isNotEmpty) {
//         return value.toString().trim();
//       }
//     }
//     return '';
//   }
//
//   Future<void> _markRead(String id) async {
//     if (id.isEmpty || _readIds.contains(id)) return;
//     try {
//       await context.read<NotificationsRepository>().markRead(id);
//       if (mounted) setState(() => _readIds.add(id));
//     } catch (_) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(context.tr('notification_read_failed'))),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//
//     return FutureBuilder<List<Map<String, dynamic>>>(
//       future: _notifications,
//       builder: (context, snapshot) {
//         final items = snapshot.data ?? const <Map<String, dynamic>>[];
//         return RefreshIndicator(
//           onRefresh: _refresh,
//           child: ListView(
//             physics: const AlwaysScrollableScrollPhysics(),
//             padding: const EdgeInsets.fromLTRB(20, 18, 20, 112),
//             children: [
//               const SoftEntrance(
//                 child: EditorialHeader(
//                   eyebrow: 'Latest activity',
//                   title: 'Updates',
//                 ),
//               ),
//               const SizedBox(height: 5),
//               Text(
//                 context.tr('notifications_subtitle'),
//                 style: TextStyle(color: colors.onSurfaceVariant),
//               ),
//               const SizedBox(height: 20),
//               if (snapshot.connectionState == ConnectionState.waiting)
//                 const Padding(
//                   padding: EdgeInsets.symmetric(vertical: 64),
//                   child: Center(child: CircularProgressIndicator()),
//                 )
//               else if (snapshot.hasError)
//                 AppErrorState(
//                   message: context.tr('notifications_load_failed'),
//                   onRetry: _refresh,
//                 )
//               else if (items.isEmpty)
//                 _EmptyNotifications()
//               else
//                 ...items.map((item) {
//                   final id = _text(item, ['id', 'notificationId']);
//                   final title = _text(item, ['title', 'heading']);
//                   final body = _text(item, ['message', 'body', 'description']);
//                   final isRead =
//                       _readIds.contains(id) ||
//                       item['isRead'] == true ||
//                       item['read'] == true;
//                   final icon = _notificationIcon(
//                     _text(item, ['type', 'event', 'category']),
//                   );
//
//                   return Padding(
//                     padding: const EdgeInsets.only(bottom: 10),
//                     child: Container(
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                           colors: isRead
//                               ? [colors.surface, colors.surfaceContainerLow]
//                               : [
//                                   colors.primaryContainer.withValues(
//                                     alpha: .72,
//                                   ),
//                                   colors.surface,
//                                   colors.secondaryContainer.withValues(
//                                     alpha: .18,
//                                   ),
//                                 ],
//                         ),
//                         borderRadius: BorderRadius.circular(18),
//                         boxShadow: [
//                           BoxShadow(
//                             color: colors.primary.withValues(
//                               alpha: isRead ? .05 : .11,
//                             ),
//                             blurRadius: 20,
//                             offset: const Offset(0, 8),
//                           ),
//                         ],
//                       ),
//                       child: Material(
//                         color: Colors.transparent,
//                         borderRadius: BorderRadius.circular(18),
//                         child: InkWell(
//                           borderRadius: BorderRadius.circular(15),
//                           onTap: isRead ? null : () => _markRead(id),
//                           child: Container(
//                             padding: const EdgeInsets.all(15),
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(15),
//                               border: Border.all(
//                                 color: colors.outlineVariant.withValues(
//                                   alpha: .65,
//                                 ),
//                               ),
//                             ),
//                             child: Row(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Container(
//                                   width: 42,
//                                   height: 42,
//                                   decoration: BoxDecoration(
//                                     color: isRead
//                                         ? colors.surfaceContainerHigh
//                                         : colors.primaryContainer,
//                                     borderRadius: BorderRadius.circular(13),
//                                   ),
//                                   child: Icon(
//                                     icon,
//                                     color: isRead
//                                         ? colors.onSurfaceVariant
//                                         : colors.primary,
//                                     size: 20,
//                                   ),
//                                 ),
//                                 const SizedBox(width: 13),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Row(
//                                         children: [
//                                           Expanded(
//                                             child: Text(
//                                               title.isEmpty
//                                                   ? context.tr('notification')
//                                                   : title,
//                                               style: theme.textTheme.titleSmall
//                                                   ?.copyWith(
//                                                     fontWeight: FontWeight.w700,
//                                                   ),
//                                             ),
//                                           ),
//                                           if (!isRead)
//                                             Container(
//                                               width: 7,
//                                               height: 7,
//                                               decoration: BoxDecoration(
//                                                 color: colors.primary,
//                                                 shape: BoxShape.circle,
//                                               ),
//                                             ),
//                                         ],
//                                       ),
//                                       if (body.isNotEmpty) ...[
//                                         const SizedBox(height: 5),
//                                         Text(
//                                           body,
//                                           style: theme.textTheme.bodySmall
//                                               ?.copyWith(
//                                                 color: colors.onSurfaceVariant,
//                                                 height: 1.45,
//                                               ),
//                                         ),
//                                       ],
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   );
//                 }),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   IconData _notificationIcon(String type) {
//     final value = type.toLowerCase();
//     if (value.contains('interest') || value.contains('match')) {
//       return Icons.favorite_outline_rounded;
//     }
//     if (value.contains('member') || value.contains('payment')) {
//       return Icons.workspace_premium_outlined;
//     }
//     return Icons.notifications_none_rounded;
//   }
// }
//
// class _EmptyNotifications extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 18),
//       child: Column(
//         children: [
//           Icon(
//             Icons.notifications_none_rounded,
//             size: 32,
//             color: colors.primary,
//           ),
//           const SizedBox(height: 12),
//           Text(
//             context.tr('notifications_empty'),
//             textAlign: TextAlign.center,
//             style: Theme.of(context).textTheme.titleSmall,
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';

import '../../../app/localization/localization_extension.dart';

/* ------------------------------------------------------------------ */
/*  STATIC DATA                                                       */
/* ------------------------------------------------------------------ */

class _NotificationItem {
  _NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.timeAgo,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final String type;
  final String timeAgo;
  bool isRead;
}

final List<_NotificationItem> _staticNotifications = <_NotificationItem>[
  _NotificationItem(
    id: 'n-1001',
    title: 'New Interest Received',
    body:
    'Priya Sharma (C-48291) from Indore has sent you an interest request.',
    type: 'interest',
    timeAgo: '2m',
  ),
  _NotificationItem(
    id: 'n-1002',
    title: 'Interest Accepted',
    body:
    'Anjali Verma accepted your interest. You can now view her contact details.',
    type: 'match',
    timeAgo: '18m',
  ),
  _NotificationItem(
    id: 'n-1003',
    title: 'Premium Activated',
    body:
    'Your Gold plan is active until 12 Dec 2026.',
    type: 'payment',
    timeAgo: '1h',
  ),
  _NotificationItem(
    id: 'n-1004',
    title: 'New Profile Match',
    body:
    'Neha Agarwal (E-13984) matches your preferences.',
    type: 'match',
    timeAgo: '3h',
  ),
  _NotificationItem(
    id: 'n-1005',
    title: 'Profile Verified',
    body: 'Your profile E-55231 is now active for matching.',
    type: 'member',
    timeAgo: '5h',
    isRead: true,
  ),
  _NotificationItem(
    id: 'n-1006',
    title: 'Interest Declined',
    body: 'Kavita Rathore declined your interest request.',
    type: 'interest',
    timeAgo: '1d',
    isRead: true,
  ),
  _NotificationItem(
    id: 'n-1007',
    title: 'Weekly Match Report',
    body: '12 new profiles match your criteria this week.',
    type: 'match',
    timeAgo: '2d',
    isRead: true,
  ),
  _NotificationItem(
    id: 'n-1008',
    title: 'Security Alert',
    body: 'A new device signed in to your account.',
    type: 'system',
    timeAgo: '3d',
    isRead: true,
  ),
];

/* ------------------------------------------------------------------ */
/*  Screen                                                            */
/* ------------------------------------------------------------------ */

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final unread =
    _staticNotifications.where((n) => !n.isRead).toList();
    final read =
    _staticNotifications.where((n) => n.isRead).toList();

    return Scaffold(
      // backgroundColor: colors.surface,
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          children: [
            // ── Header ──
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Latest activity',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Notifications',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (unread.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${unread.length} new',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              context.tr('notifications_subtitle'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),

            // ── NEW section ──
            if (unread.isNotEmpty) ...[
              _SectionLabel(label: 'New', count: unread.length),
              const SizedBox(height: 10),
              ...unread.asMap().entries.map(
                    (e) => _Tile(
                  item: e.value,
                  index: e.key,
                  onTap: () => setState(() => e.value.isRead = true),
                ),
              ),
              const SizedBox(height: 22),
            ],

            // ── EARLIER section ──
            if (read.isNotEmpty) ...[
              _SectionLabel(label: 'Earlier', count: read.length),
              const SizedBox(height: 10),
              ...read.asMap().entries.map(
                    (e) => _Tile(
                  item: e.value,
                  index: unread.length + e.key,
                  onTap: () {},
                ),
              ),
            ],

            if (unread.isEmpty && read.isEmpty)
              const _Empty(),
          ],
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/*  Section label                                                     */
/* ------------------------------------------------------------------ */

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            letterSpacing: .6,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$count',
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant.withValues(alpha: .5),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/* ------------------------------------------------------------------ */
/*  Tile                                                              */
/* ------------------------------------------------------------------ */

class _Tile extends StatefulWidget {
  const _Tile({
    required this.item,
    required this.index,
    required this.onTap,
  });

  final _NotificationItem item;
  final int index;
  final VoidCallback onTap;

  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    Future.delayed(Duration(milliseconds: 50 * widget.index), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  IconData _icon() {
    final t = widget.item.type;
    if (t == 'interest') return Icons.favorite_rounded;
    if (t == 'match') return Icons.people_alt_rounded;
    if (t == 'payment') return Icons.workspace_premium_rounded;
    if (t == 'member') return Icons.verified_rounded;
    return Icons.notifications_rounded;
  }

  Color _accent(ColorScheme colors) {
    final t = widget.item.type;
    if (t == 'interest') return colors.error;
    if (t == 'match') return colors.primary;
    if (t == 'payment') return colors.tertiary;
    if (t == 'member') return colors.secondary;
    return colors.onSurfaceVariant;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final item = widget.item;
    final accent = _accent(colors);
    final unread = !item.isRead;

    return FadeTransition(
      opacity: CurvedAnimation(parent: _c, curve: Curves.easeOut),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, .06),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: _c, curve: Curves.easeOutCubic),
        ),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: unread
                ? accent.withValues(alpha: .06)
                : colors.surfaceContainerHighest.withValues(alpha: .35),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: unread ? widget.onTap : null,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: unread
                            ? accent.withValues(alpha: .15)
                            : colors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _icon(),
                        size: 19,
                        color: unread
                            ? accent
                            : colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Text
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall
                                      ?.copyWith(
                                    fontWeight: unread
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                item.timeAgo,
                                style: theme.textTheme.labelSmall
                                    ?.copyWith(
                                  color: colors.onSurfaceVariant
                                      .withValues(alpha: .7),
                                  fontSize: 10.5,
                                ),
                              ),
                              if (unread) ...[
                                const SizedBox(width: 6),
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: accent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.body,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.4,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/*  Empty                                                             */
/* ------------------------------------------------------------------ */

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Icon(
            Icons.notifications_none_rounded,
            size: 40,
            color: colors.onSurfaceVariant.withValues(alpha: .4),
          ),
          const SizedBox(height: 12),
          Text(
            context.tr('notifications_empty'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}