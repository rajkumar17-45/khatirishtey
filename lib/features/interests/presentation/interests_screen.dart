// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';
//
// import '../../../app/localization/localization_extension.dart';
// import '../../../app/theme/theme_controller.dart';
// import '../../../core/widgets/app_state_widgets.dart';
// import '../../../core/widgets/premium_ui.dart';
// import '../data/interests_repository.dart';
//
// class InterestsScreen extends StatefulWidget {
//   const InterestsScreen({super.key});
//
//   @override
//   State<InterestsScreen> createState() => _InterestsScreenState();
// }
//
// class _InterestsScreenState extends State<InterestsScreen> {
//   late Future<List<Map<String, dynamic>>> _requests;
//   final Map<String, String> _statuses = {};
//   final Set<String> _working = {};
//   String _filter = 'all';
//
//   @override
//   void initState() {
//     super.initState();
//     _requests = _load();
//   }
//
//   Future<List<Map<String, dynamic>>> _load() {
//     final repository = context.read<InterestsRepository>();
//     return repository.isAvailable
//         ? repository.getInterests()
//         : Future.value(const []);
//   }
//
//   Future<void> _refresh() async {
//     final next = _load();
//     setState(() => _requests = next);
//     await next;
//   }
//
//   String _value(Map<String, dynamic> item, List<String> keys) {
//     for (final key in keys) {
//       final value = item[key];
//       if (value != null && value.toString().trim().isNotEmpty) {
//         return value.toString().trim();
//       }
//     }
//     return '';
//   }
//
//   String _status(Map<String, dynamic> item) {
//     final id = _value(item, ['id', 'interestId']);
//     return (_statuses[id] ?? _value(item, ['status'])).toLowerCase();
//   }
//
//   Future<void> _respond(String id, String status) async {
//     if (id.isEmpty || !_working.add(id)) return;
//     setState(() {});
//     try {
//       final result = await context.read<InterestsRepository>().respond(
//         id,
//         status,
//       );
//       if (!mounted) return;
//       final confirmed = _value(result, ['status']).toLowerCase();
//       if (confirmed.isEmpty) {
//         await _refresh();
//         return;
//       }
//       setState(() => _statuses[id] = confirmed);
//     } catch (_) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(context.tr('request_action_failed'))),
//       );
//     } finally {
//       if (mounted) setState(() => _working.remove(id));
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     final repository = context.watch<InterestsRepository>();
//     if (!repository.isAvailable) {
//       return _page(
//         context,
//         child: AppEmptyState(
//           icon: Icons.favorite_border_rounded,
//           title: context.tr('interests_pending_title'),
//           message: context.tr('interests_pending_body'),
//         ),
//       );
//     }
//
//     return FutureBuilder<List<Map<String, dynamic>>>(
//       future: _requests,
//       builder: (context, snapshot) {
//         final items = snapshot.data ?? const <Map<String, dynamic>>[];
//         final pending = items
//             .where((item) => _status(item) == 'pending')
//             .toList();
//         final accepted = items
//             .where((item) => _status(item) == 'accepted')
//             .toList();
//         final visible = switch (_filter) {
//           'pending' => pending,
//           'accepted' => accepted,
//           _ => items,
//         };
//         return RefreshIndicator(
//           onRefresh: _refresh,
//           child: ListView(
//             physics: const AlwaysScrollableScrollPhysics(),
//             padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
//             children: [
//               const SizedBox(height: 10),
//               // _Segmented(
//               //   mode: themeMode,
//               //   onChanged: (mode) =>
//               //       context.read<ThemeController>().setThemeMode(mode),
//               // ),
//               SoftEntrance(
//                 child: EditorialHeader(
//                   eyebrow: context.tr('family_invitations'),
//                   title: context.tr('interest_requests'),
//                   subtitle: context.tr('review_family'),
//                 ),
//               ),
//               const SizedBox(height: 20),
//               if (snapshot.connectionState == ConnectionState.waiting)
//                 const Padding(
//                   padding: EdgeInsets.symmetric(vertical: 72),
//                   child: AppLoading(),
//                 )
//               else if (snapshot.hasError)
//                 SizedBox(
//                   height: 300,
//                   child: AppErrorState(
//                     message: context.tr('interests_load_failed'),
//                     onRetry: _refresh,
//                   ),
//                 )
//               else ...[
//                 _RequestFilters(
//                   value: _filter,
//                   counts: {
//                     'all': items.length,
//                     'pending': pending.length,
//                     'accepted': accepted.length,
//                   },
//                   onChanged: (value) => setState(() => _filter = value),
//                 ),
//                 const SizedBox(height: 16),
//                 if (visible.isEmpty)
//                   SizedBox(
//                     height: 300,
//                     child: AppEmptyState(
//                       icon: Icons.favorite_outline_rounded,
//                       title: context.tr('no_interest_requests'),
//                       message: context.tr('new_requests_review'),
//                     ),
//                   )
//                 else
//                   ...visible.map((item) {
//                     final id = _value(item, ['id', 'interestId']);
//                     final profileId = _value(item, ['profileId', 'senderId']);
//                     final status = _status(item);
//                     final direction = _value(item, ['direction']);
//                     final canRespond =
//                         status == 'pending' &&
//                         direction != 'sent' &&
//                         id.isNotEmpty;
//                     return Padding(
//                       padding: const EdgeInsets.only(bottom: 12),
//                       child: _InterestCard(
//                         item: item,
//                         name: _value(item, [
//                           'profileName',
//                           'name',
//                           'senderName',
//                         ]),
//                         subtitle: _value(item, [
//                           'city',
//                           'village',
//                           'occupation',
//                         ]),
//                         status: status,
//                         direction: direction,
//                         loading: _working.contains(id),
//                         actionUnavailable:
//                             status == 'pending' &&
//                             direction != 'sent' &&
//                             id.isEmpty,
//                         onOpen: profileId.isEmpty
//                             ? null
//                             : () => context.push('/profile-detail/$profileId'),
//                         onAccept: canRespond
//                             ? () => _respond(id, 'accepted')
//                             : null,
//                         onReject: canRespond
//                             ? () => _respond(id, 'rejected')
//                             : null,
//                       ),
//                     );
//                   }),
//               ],
//               if (snapshot.connectionState != ConnectionState.waiting &&
//                   !snapshot.hasError &&
//                   items.isEmpty)
//                 Text(
//                   context.tr('requests_refresh_hint'),
//                   textAlign: TextAlign.center,
//                   style: TextStyle(color: colors.onSurfaceVariant),
//                 ),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _page(BuildContext context, {required Widget child}) => Padding(
//     padding: const EdgeInsets.fromLTRB(20, 18, 20, 112),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//
//         EditorialHeader(
//           eyebrow: context.tr('family_invitations'),
//           title: context.tr('interest_requests'),
//           subtitle: context.tr('review_family'),
//         ),
//         Expanded(child: child),
//       ],
//     ),
//   );
// }
//
//
// class _RequestFilters extends StatelessWidget {
//   const _RequestFilters({
//     required this.value,
//     required this.counts,
//     required this.onChanged,
//   });
//
//   final String value;
//   final Map<String, int> counts;
//   final ValueChanged<String> onChanged;
//
//   static const _keys = ['all', 'pending', 'accepted'];
//   static const _icons = <String, IconData>{
//     'all': Icons.inbox_rounded,
//     'pending': Icons.hourglass_top_rounded,
//     'accepted': Icons.check_circle_outline_rounded,
//   };
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//
//     return Container(
//       padding: const EdgeInsets.all(4),
//       decoration: BoxDecoration(
//         color: colors.surfaceContainerHighest.withValues(alpha: .6),
//         borderRadius: BorderRadius.circular(14),
//       ),
//       child: Row(
//         children: _keys.map((key) {
//           final selected = value == key;
//           final count = counts[key] ?? 0;
//           return Expanded(
//             child: GestureDetector(
//               behavior: HitTestBehavior.opaque,
//               onTap: () => onChanged(key),
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 220),
//                 curve: Curves.easeOutCubic,
//                 padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
//                 decoration: BoxDecoration(
//                   color: selected ? colors.surface : Colors.transparent,
//                   borderRadius: BorderRadius.circular(10),
//                   boxShadow: selected
//                       ? [
//                     BoxShadow(
//                       color: colors.shadow.withValues(alpha: .08),
//                       blurRadius: 8,
//                       offset: const Offset(0, 2),
//                     ),
//                   ]
//                       : null,
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       _icons[key],
//                       size: 15,
//                       color: selected
//                           ? colors.primary
//                           : colors.onSurfaceVariant,
//                     ),
//                     const SizedBox(width: 6),
//                     Flexible(
//                       child: Text(
//                         '${context.tr(key)} · $count',
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: theme.textTheme.labelSmall?.copyWith(
//                           color: selected
//                               ? colors.onSurface
//                               : colors.onSurfaceVariant,
//                           fontWeight: selected
//                               ? FontWeight.w700
//                               : FontWeight.w500,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         }).toList(),
//       ),
//     );
//   }
// }
// class _InterestCard extends StatelessWidget {
//   const _InterestCard({
//     required this.item,
//     required this.name,
//     required this.subtitle,
//     required this.status,
//     required this.direction,
//     required this.loading,
//     required this.actionUnavailable,
//     required this.onOpen,
//     required this.onAccept,
//     required this.onReject,
//   });
//
//   final Map<String, dynamic> item;
//   final String name;
//   final String subtitle;
//   final String status;
//   final String direction;
//   final bool loading;
//   final bool actionUnavailable;
//   final VoidCallback? onOpen;
//   final VoidCallback? onAccept;
//   final VoidCallback? onReject;
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     final timestamp = (item['createdAt'] ?? item['sentAt'] ?? '').toString();
//     return PremiumCard(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           ListTile(
//             contentPadding: EdgeInsets.zero,
//             leading: CircleAvatar(
//               backgroundColor: colors.primaryContainer,
//               child: Icon(Icons.person_outline_rounded, color: colors.primary),
//             ),
//             title: Text(
//               name.isEmpty ? context.tr('profile_details') : name,
//               style: const TextStyle(fontWeight: FontWeight.w800),
//             ),
//             subtitle: Text(
//               [
//                 if (subtitle.isNotEmpty) subtitle,
//                 if (direction == 'sent') context.tr('interest_sent_by_you'),
//                 context.tr(status.isEmpty ? 'status_unknown' : status),
//                 if (timestamp.isNotEmpty) timestamp,
//               ].join(' · '),
//             ),
//             trailing: onOpen == null
//                 ? null
//                 : IconButton(
//                     tooltip: context.tr('view_profile'),
//                     onPressed: onOpen,
//                     icon: const Icon(Icons.chevron_right_rounded),
//                   ),
//           ),
//           if (onAccept != null || onReject != null)
//             Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton(
//                     onPressed: loading ? null : onReject,
//                     child: Text(context.tr('reject')),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: FilledButton(
//                     onPressed: loading ? null : onAccept,
//                     child: loading
//                         ? const SizedBox.square(
//                             dimension: 18,
//                             child: CircularProgressIndicator(strokeWidth: 2),
//                           )
//                         : Text(context.tr('accept')),
//                   ),
//                 ),
//               ],
//             ),
//           if (actionUnavailable) ...[
//             const SizedBox(height: 8),
//             Text(
//               context.tr('action_unavailable'),
//               style: TextStyle(color: colors.onSurfaceVariant),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
// }
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/widgets/app_state_widgets.dart';
import '../../../core/widgets/premium_ui.dart';
import '../data/interests_repository.dart';

typedef InterestItem = Map<String, dynamic>;

class InterestsScreen extends StatefulWidget {
  const InterestsScreen({super.key});

  @override
  State<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends State<InterestsScreen>
    with TickerProviderStateMixin {
  late Future<List<InterestItem>> _requests;
  late final AnimationController _pulseController;
  late final PageController _stageController;

  final Map<String, String> _statuses = {};
  final Set<String> _working = {};

  String _filter = 'all';
  bool _isStageMode = true;
  double _stagePage = 0.0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _stageController = PageController(viewportFraction: 0.86)
      ..addListener(() {
        if (_stageController.hasClients) {
          setState(() => _stagePage = _stageController.page ?? 0.0);
        }
      });

    _requests = _load();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _stageController.dispose();
    super.dispose();
  }

  Future<List<InterestItem>> _load() {
    final repository = context.read<InterestsRepository>();
    return repository.isAvailable
        ? repository.getInterests()
        : Future.value(const <InterestItem>[]);
  }

  Future<void> _refresh() async {
    final next = _load();
    setState(() {
      _requests = next;
      _stagePage = 0.0;
    });
    if (_stageController.hasClients) {
      _stageController.jumpToPage(0);
    }
    await next;
  }

  String _value(InterestItem item, List<String> keys) {
    for (final key in keys) {
      final value = item[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return '';
  }

  String _status(InterestItem item) {
    final id = _value(item, ['id', 'interestId']);
    return (_statuses[id] ?? _value(item, ['status'])).toLowerCase();
  }

  Future<void> _respond(String id, String status) async {
    if (id.isEmpty || !_working.add(id)) return;
    HapticFeedback.heavyImpact();
    setState(() {});
    try {
      final result = await context.read<InterestsRepository>().respond(
        id,
        status,
      );
      if (!mounted) return;
      final confirmed = _value(result, ['status']).toLowerCase();
      if (confirmed.isEmpty) {
        await _refresh();
        return;
      }
      setState(() => _statuses[id] = confirmed);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('request_action_failed')),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _working.remove(id));
    }
  }

  void _setFilter(String next) {
    HapticFeedback.selectionClick();
    setState(() {
      _filter = next;
      _stagePage = 0.0;
    });
    if (_stageController.hasClients) {
      _stageController.jumpToPage(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final repository = context.watch<InterestsRepository>();

    if (!repository.isAvailable) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 112),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EditorialHeader(
              eyebrow: context.tr('family_invitations'),
              title: context.tr('interest_requests'),
              subtitle: context.tr('review_family'),
            ),
            Expanded(
              child: AppEmptyState(
                icon: Icons.favorite_border_rounded,
                title: context.tr('interests_pending_title'),
                message: context.tr('interests_pending_body'),
              ),
            ),
          ],
        ),
      );
    }

    return FutureBuilder<List<InterestItem>>(
      future: _requests,
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <InterestItem>[];
        final pending = items
            .where((item) => _status(item) == 'pending')
            .toList();
        final accepted = items
            .where((item) => _status(item) == 'accepted')
            .toList();

        List<InterestItem> visible;
        if (_filter == 'pending') {
          visible = pending;
        } else if (_filter == 'accepted') {
          visible = accepted;
        } else {
          visible = items;
        }

        return Stack(
          children: [
            // ── 1. Living Ambient Chromatic Aura ─────────────────────
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: _AmbientPulsePainter(
                        phase: _pulseController.value,
                        primary: colors.primary,
                        tertiary: colors.tertiary,
                      ),
                    );
                  },
                ),
              ),
            ),

            // ── 2. Main Interactive Viewport ─────────────────────────
            RefreshIndicator(
              onRefresh: _refresh,
              color: colors.primary,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  // Header + View Mode Switcher
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: SoftEntrance(
                              child: EditorialHeader(
                                eyebrow: context.tr('family_invitations'),
                                title: context.tr('interest_requests'),
                                subtitle: context.tr('review_family'),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          _ViewModeToggle(
                            isStage: _isStageMode,
                            onToggle: () {
                              HapticFeedback.selectionClick();
                              setState(() => _isStageMode = !_isStageMode);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 16)),

                  if (snapshot.connectionState == ConnectionState.waiting)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: AppLoading()),
                    )
                  else if (snapshot.hasError)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: AppErrorState(
                          message: context.tr('interests_load_failed'),
                          onRetry: _refresh,
                        ),
                      ),
                    )
                  else ...[
                      // Interactive Orbital Telemetry Ribbon
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: _TelemetryOrbRibbon(
                            activeFilter: _filter,
                            allCount: items.length,
                            pendingCount: pending.length,
                            acceptedCount: accepted.length,
                            onSelectFilter: _setFilter,
                          ),
                        ),
                      ),

                      const SliverToBoxAdapter(child: SizedBox(height: 18)),

                      if (visible.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AppEmptyState(
                                  icon: Icons.favorite_outline_rounded,
                                  title: context.tr('no_interest_requests'),
                                  message: context.tr('new_requests_review'),
                                ),
                                if (items.isEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    context.tr('requests_refresh_hint'),
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        )
                      else if (_isStageMode)
                      // ── 3D Perspective Spotlight Stage ──────────────
                        SliverToBoxAdapter(
                          child: Column(
                            children: [
                              SizedBox(
                                height: 365,
                                child: PageView.builder(
                                  controller: _stageController,
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: visible.length,
                                  onPageChanged: (idx) {
                                    HapticFeedback.selectionClick();
                                  },
                                  itemBuilder: (context, index) {
                                    final diff = index - _stagePage;
                                    final absDiff = diff.abs();
                                    final scale =
                                    (1.0 - (absDiff * 0.1)).clamp(0.86, 1.0);
                                    final rotY = (diff * 0.34).clamp(-0.5, 0.5);
                                    final opacity =
                                    (1.0 - (absDiff * 0.35)).clamp(0.55, 1.0);

                                    final item = visible[index];
                                    final id = _value(item, ['id', 'interestId']);
                                    final profileId = _value(item, [
                                      'profileId',
                                      'senderId',
                                    ]);
                                    final status = _status(item);
                                    final direction = _value(item, ['direction']);
                                    final canRespond =
                                        status == 'pending' &&
                                            direction != 'sent' &&
                                            id.isNotEmpty;

                                    return Transform(
                                      alignment: Alignment.center,
                                      transform: Matrix4.identity()
                                        ..setEntry(3, 2, 0.0016)
                                        ..rotateY(rotY)
                                        ..scale(scale),
                                      child: Opacity(
                                        opacity: opacity,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 6,
                                          ),
                                          child: _SpotlightInvitationCard(
                                            item: item,
                                            index: index,
                                            total: visible.length,
                                            name: _value(item, [
                                              'profileName',
                                              'name',
                                              'senderName',
                                            ]),
                                            subtitle: _value(item, [
                                              'city',
                                              'village',
                                              'occupation',
                                            ]),
                                            status: status,
                                            direction: direction,
                                            loading: _working.contains(id),
                                            actionUnavailable:
                                            status == 'pending' &&
                                                direction != 'sent' &&
                                                id.isEmpty,
                                            onOpen: profileId.isEmpty
                                                ? null
                                                : () {
                                              HapticFeedback.selectionClick();
                                              context.push(
                                                '/profile-detail/$profileId',
                                              );
                                            },
                                            onAccept: canRespond
                                                ? () => _respond(id, 'accepted')
                                                : null,
                                            onReject: canRespond
                                                ? () => _respond(id, 'rejected')
                                                : null,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 12),
                              // Stage Pagination Indicator
                              _StageIndicatorBar(
                                count: visible.length,
                                activeIndex: _stagePage
                                    .round()
                                    .clamp(0, visible.length - 1),
                                onTapIndex: (idx) {
                                  HapticFeedback.selectionClick();
                                  _stageController.animateToPage(
                                    idx,
                                    duration: const Duration(milliseconds: 340),
                                    curve: Curves.easeOutCubic,
                                  );
                                },
                              ),
                              const SizedBox(height: 120),
                            ],
                          ),
                        )
                      else
                      // ── Compact Editorial Stream Mode ───────────────
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 130),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                final item = visible[index];
                                final id = _value(item, ['id', 'interestId']);
                                final profileId = _value(item, [
                                  'profileId',
                                  'senderId',
                                ]);
                                final status = _status(item);
                                final direction = _value(item, ['direction']);
                                final canRespond =
                                    status == 'pending' &&
                                        direction != 'sent' &&
                                        id.isNotEmpty;

                                return Padding(
                                  padding: EdgeInsets.only(
                                    bottom: index < visible.length - 1 ? 12 : 0,
                                  ),
                                  child: SoftEntrance(
                                    delay: Duration(
                                      milliseconds: (index * 45).clamp(0, 320),
                                    ),
                                    child: _CompactStreamCard(
                                      item: item,
                                      name: _value(item, [
                                        'profileName',
                                        'name',
                                        'senderName',
                                      ]),
                                      subtitle: _value(item, [
                                        'city',
                                        'village',
                                        'occupation',
                                      ]),
                                      status: status,
                                      direction: direction,
                                      loading: _working.contains(id),
                                      actionUnavailable:
                                      status == 'pending' &&
                                          direction != 'sent' &&
                                          id.isEmpty,
                                      onOpen: profileId.isEmpty
                                          ? null
                                          : () {
                                        HapticFeedback.selectionClick();
                                        context.push(
                                          '/profile-detail/$profileId',
                                        );
                                      },
                                      onAccept: canRespond
                                          ? () => _respond(id, 'accepted')
                                          : null,
                                      onReject: canRespond
                                          ? () => _respond(id, 'rejected')
                                          : null,
                                    ),
                                  ),
                                );
                              },
                              childCount: visible.length,
                            ),
                          ),
                        ),
                    ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/* ================================================================== */
/*  1. Ambient Chromatic Pulse Canvas                                 */
/* ================================================================== */

class _AmbientPulsePainter extends CustomPainter {
  const _AmbientPulsePainter({
    required this.phase,
    required this.primary,
    required this.tertiary,
  });

  final double phase;
  final Color primary;
  final Color tertiary;

  @override
  void paint(Canvas canvas, Size size) {
    final angle = phase * 2 * math.pi;
    final center = Offset(
      size.width * 0.5 + math.sin(angle) * 28,
      size.height * 0.32 + math.cos(angle) * 18,
    );

    final aura = Paint()
      ..shader = RadialGradient(
        colors: [
          primary.withValues(alpha: 0.12),
          tertiary.withValues(alpha: 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 240));

    canvas.drawCircle(center, 240, aura);
  }

  @override
  bool shouldRepaint(covariant _AmbientPulsePainter oldDelegate) =>
      oldDelegate.phase != phase;
}

/* ================================================================== */
/*  2. View Mode Switcher & Orbital Telemetry Ribbon                  */
/* ================================================================== */

class _ViewModeToggle extends StatelessWidget {
  const _ViewModeToggle({required this.isStage, required this.onToggle});
  final bool isStage;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: Icon(
            isStage ? Icons.view_agenda_outlined : Icons.style_outlined,
            key: ValueKey(isStage),
            size: 20,
            color: colors.onSurface,
          ),
        ),
      ),
    );
  }
}

class _TelemetryOrbRibbon extends StatelessWidget {
  const _TelemetryOrbRibbon({
    required this.activeFilter,
    required this.allCount,
    required this.pendingCount,
    required this.acceptedCount,
    required this.onSelectFilter,
  });

  final String activeFilter;
  final int allCount;
  final int pendingCount;
  final int acceptedCount;
  final ValueChanged<String> onSelectFilter;

  @override
  Widget build(BuildContext context) {
    final nodes = [
      ('all', Icons.inbox_rounded, allCount),
      ('pending', Icons.hourglass_top_rounded, pendingCount),
      ('accepted', Icons.check_circle_rounded, acceptedCount),
    ];

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: nodes.asMap().entries.map((entry) {
        final idx = entry.key;
        final item = entry.value;
        final key = item.$1;
        final icon = item.$2;
        final count = item.$3;
        final selected = activeFilter == key;

        return Expanded(
          child: GestureDetector(
            onTap: () => onSelectFilter(key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              margin: EdgeInsets.only(right: idx < 2 ? 10 : 0),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: selected
                    ? colors.primary
                    : colors.surfaceContainerLow.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: selected
                      ? colors.primary
                      : colors.outlineVariant.withValues(alpha: 0.35),
                ),
                boxShadow: selected
                    ? [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(
                        icon,
                        size: 16,
                        color: selected ? colors.onPrimary : colors.primary,
                      ),
                      Text(
                        '$count',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: selected ? colors.onPrimary : colors.onSurface,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr(key),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: selected
                          ? colors.onPrimary.withValues(alpha: 0.9)
                          : colors.onSurfaceVariant,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

/* ================================================================== */
/*  3. 3D Perspective Spotlight Invitation Card                       */
/* ================================================================== */

class _SpotlightInvitationCard extends StatelessWidget {
  const _SpotlightInvitationCard({
    required this.item,
    required this.index,
    required this.total,
    required this.name,
    required this.subtitle,
    required this.status,
    required this.direction,
    required this.loading,
    required this.actionUnavailable,
    required this.onOpen,
    required this.onAccept,
    required this.onReject,
  });

  final InterestItem item;
  final int index;
  final int total;
  final String name;
  final String subtitle;
  final String status;
  final String direction;
  final bool loading;
  final bool actionUnavailable;
  final VoidCallback? onOpen;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final timestamp = (item['createdAt'] ?? item['sentAt'] ?? '')
        .toString()
        .trim();
    final displayName = name.isEmpty ? context.tr('profile_details') : name;
    final initial = displayName.isNotEmpty
        ? displayName.substring(0, 1).toUpperCase()
        : '•';

    final isAccepted = status == 'accepted';
    final isRejected = status == 'rejected';

    final badgeBg = isAccepted
        ? colors.secondaryContainer
        : isRejected
        ? colors.errorContainer.withValues(alpha: 0.7)
        : colors.primary.withValues(alpha: 0.14);

    final badgeFg = isAccepted
        ? colors.onSecondaryContainer
        : isRejected
        ? colors.onErrorContainer
        : colors.primary;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: colors.primary.withValues(alpha: 0.25),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.1),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Index + Status Badge
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  context
                      .tr(status.isEmpty ? 'status_unknown' : status)
                      .toUpperCase(),
                  style: TextStyle(
                    color: badgeFg,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${index + 1} / $total',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const Spacer(),

          // Center Monogram Emblem & Editorial Identity
          Center(
            child: Column(
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.primary.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (subtitle.isNotEmpty) subtitle,
                    if (direction == 'sent') context.tr('interest_sent_by_you'),
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (timestamp.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    timestamp,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant.withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const Spacer(),

          // Bottom Action Controls
          if (onAccept != null || onReject != null)
            Row(
              children: [
                Expanded(
                  child: _SpringButton(
                    label: context.tr('reject'),
                    filled: false,
                    loading: false,
                    onTap: loading ? null : onReject,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: _SpringButton(
                    label: context.tr('accept'),
                    icon: Icons.check_rounded,
                    filled: true,
                    loading: loading,
                    onTap: loading ? null : onAccept,
                  ),
                ),
              ],
            )
          else if (onOpen != null)
            _SpringButton(
              label: context.tr('view_profile'),
              icon: Icons.north_east_rounded,
              filled: false,
              loading: false,
              onTap: onOpen,
            ),

          if (actionUnavailable) ...[
            const SizedBox(height: 8),
            Center(
              child: Text(
                context.tr('action_unavailable'),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StageIndicatorBar extends StatelessWidget {
  const _StageIndicatorBar({
    required this.count,
    required this.activeIndex,
    required this.onTapIndex,
  });

  final int count;
  final int activeIndex;
  final ValueChanged<int> onTapIndex;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final visibleDots = count.clamp(1, 8);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(visibleDots, (i) {
        final selected = i == (activeIndex % visibleDots);
        return GestureDetector(
          onTap: () => onTapIndex(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: selected ? 22 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: selected
                  ? colors.primary
                  : colors.outlineVariant.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        );
      }),
    );
  }
}

/* ================================================================== */
/*  4. Compact Stream Card                                            */
/* ================================================================== */

class _CompactStreamCard extends StatelessWidget {
  const _CompactStreamCard({
    required this.item,
    required this.name,
    required this.subtitle,
    required this.status,
    required this.direction,
    required this.loading,
    required this.actionUnavailable,
    required this.onOpen,
    required this.onAccept,
    required this.onReject,
  });

  final InterestItem item;
  final String name;
  final String subtitle;
  final String status;
  final String direction;
  final bool loading;
  final bool actionUnavailable;
  final VoidCallback? onOpen;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final timestamp = (item['createdAt'] ?? item['sentAt'] ?? '')
        .toString()
        .trim();
    final displayName = name.isEmpty ? context.tr('profile_details') : name;
    final initial = displayName.isNotEmpty
        ? displayName.substring(0, 1).toUpperCase()
        : '•';

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initial,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          [
                            if (subtitle.isNotEmpty) subtitle,
                            if (direction == 'sent')
                              context.tr('interest_sent_by_you'),
                            context.tr(
                              status.isEmpty ? 'status_unknown' : status,
                            ),
                            if (timestamp.isNotEmpty) timestamp,
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onOpen != null)
                    Icon(
                      Icons.north_east_rounded,
                      size: 18,
                      color: colors.onSurfaceVariant,
                    ),
                ],
              ),
              if (onAccept != null || onReject != null) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _SpringButton(
                        label: context.tr('reject'),
                        filled: false,
                        loading: false,
                        onTap: loading ? null : onReject,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: _SpringButton(
                        label: context.tr('accept'),
                        icon: Icons.check_rounded,
                        filled: true,
                        loading: loading,
                        onTap: loading ? null : onAccept,
                      ),
                    ),
                  ],
                ),
              ],
              if (actionUnavailable) ...[
                const SizedBox(height: 8),
                Text(
                  context.tr('action_unavailable'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/* ================================================================== */
/*  5. Spring Press Button                                            */
/* ================================================================== */

class _SpringButton extends StatefulWidget {
  const _SpringButton({
    required this.label,
    this.icon,
    required this.filled,
    required this.loading,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final bool filled;
  final bool loading;
  final VoidCallback? onTap;

  @override
  State<_SpringButton> createState() => _SpringButtonState();
}

class _SpringButtonState extends State<_SpringButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return GestureDetector(
      onTapDown: widget.onTap == null
          ? null
          : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null
          ? null
          : (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOutBack,
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: widget.filled
                ? colors.primary
                : colors.surfaceContainerHighest.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.loading)
                SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: widget.filled ? colors.onPrimary : colors.primary,
                  ),
                )
              else ...[
                if (widget.icon != null) ...[
                  Icon(
                    widget.icon,
                    size: 16,
                    color: widget.filled
                        ? colors.onPrimary
                        : colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  widget.label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: widget.filled
                        ? colors.onPrimary
                        : colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}