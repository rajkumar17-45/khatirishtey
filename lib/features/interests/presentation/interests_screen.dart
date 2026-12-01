// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
//
// import '../../../app/localization/localization_extension.dart';
// import '../../../core/widgets/app_state_widgets.dart';
// import '../data/interests_repository.dart';
// import '../../../core/widgets/premium_ui.dart';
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
//   final Map<String, String> _updatedStatuses = {};
//   final Set<String> _workingIds = {};
//   String _filter = 'all';
//
//   @override
//   void initState() {
//     super.initState();
//     _requests = context.read<InterestsRepository>().getInterests();
//   }
//
//   Future<void> _refresh() async {
//     final future = context.read<InterestsRepository>().getInterests();
//     setState(() => _requests = future);
//     await future;
//   }
//
//   String _id(Map<String, dynamic> r) =>
//       (r['id'] ?? r['interestId'] ?? '').toString();
//
//   String _status(Map<String, dynamic> r) {
//     final id = _id(r);
//     return (_updatedStatuses[id] ?? r['status'] ?? 'pending')
//         .toString()
//         .toLowerCase();
//   }
//
//   Future<void> _respond(String id, String status) async {
//     if (id.isEmpty || _workingIds.contains(id)) return;
//     setState(() => _workingIds.add(id));
//     try {
//       final response = await context.read<InterestsRepository>().respond(
//         id,
//         status,
//       );
//       if (!mounted) return;
//       setState(() {
//         _updatedStatuses[id] = (response['status'] ?? status).toString();
//         _workingIds.remove(id);
//       });
//     } catch (_) {
//       if (!mounted) return;
//       setState(() => _workingIds.remove(id));
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(context.tr('request_action_failed'))),
//       );
//     }
//   }
//
//   String _value(Map<String, dynamic> r, List<String> keys) {
//     for (final key in keys) {
//       final v = r[key];
//       if (v != null && v.toString().trim().isNotEmpty) {
//         return v.toString().trim();
//       }
//     }
//     return '';
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//
//     return FutureBuilder<List<Map<String, dynamic>>>(
//       future: _requests,
//       builder: (context, snapshot) {
//         final requests = snapshot.data ?? const <Map<String, dynamic>>[];
//         final pending =
//         requests.where((r) => _status(r) == 'pending').toList();
//         final accepted =
//         requests.where((r) => _status(r) == 'accepted').toList();
//         final visible = switch (_filter) {
//           'pending' => pending,
//           'accepted' => accepted,
//           _ => [...pending, ...accepted],
//         };
//
//         return RefreshIndicator(
//           onRefresh: _refresh,
//           color: colors.primary,
//           backgroundColor: colors.surface,
//           child: ListView(
//             physics: const AlwaysScrollableScrollPhysics(),
//             padding: const EdgeInsets.fromLTRB(24, 18, 24, 120),
//             children: [
//               const SoftEntrance(
//                 child: EditorialHeader(
//                   eyebrow: 'Family invitations',
//                   title: 'Interest requests',
//                 ),
//               ),
//               const SizedBox(height: 6),
//               Text(
//                 context.tr('review_family'),
//                 style: theme.textTheme.bodyMedium?.copyWith(
//                   color: colors.onSurfaceVariant,
//                   height: 1.4,
//                 ),
//               ),
//               const SizedBox(height: 28),
//               if (snapshot.connectionState == ConnectionState.waiting)
//                 Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 80),
//                   child: Center(
//                     child: SizedBox(
//                       width: 22,
//                       height: 22,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2,
//                         color: colors.primary,
//                       ),
//                     ),
//                   ),
//                 )
//               else if (snapshot.hasError)
//                 Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 24),
//                   child: AppErrorState(
//                     message: context.tr('interests_load_failed'),
//                     onRetry: _refresh,
//                   ),
//                 )
//               else ...[
//                   _FilterBar(
//                     filter: _filter,
//                     counts: {
//                       'all': requests.length,
//                       'pending': pending.length,
//                       'accepted': accepted.length,
//                     },
//                     onChanged: (f) => setState(() => _filter = f),
//                   ),
//                   const SizedBox(height: 20),
//                   if (visible.isEmpty)
//                     _Empty(isFiltered: _filter != 'all')
//                   else
//                     ...visible.map((r) {
//                       final id = _id(r);
//                       final sender = r['sender'] ?? r['profile'];
//                       final nested = sender is Map
//                           ? Map<String, dynamic>.from(sender)
//                           : const <String, dynamic>{};
//                       final name = _value(r, [
//                         'profileName',
//                         'senderName',
//                         'name',
//                       ]).isNotEmpty
//                           ? _value(r, ['profileName', 'senderName', 'name'])
//                           : _value(nested, ['name', 'profileName']);
//                       final code = _value(r, [
//                         'registrationCode',
//                         'profileCode',
//                         'senderId',
//                       ]);
//                       final isAccepted = _status(r) == 'accepted';
//
//                       return Padding(
//                         padding: const EdgeInsets.only(bottom: 12),
//                         child: _Tile(
//                           name: name,
//                           code: code,
//                           accepted: isAccepted,
//                           loading: _workingIds.contains(id),
//                           onAccept: () => _respond(id, 'accepted'),
//                           onPass: () => _respond(id, 'rejected'),
//                         ),
//                       );
//                     }),
//                 ],
//             ],
//           ),
//         );
//       },
//     );
//   }
// }
//
// /* ------------------------------------------------------------------ */
// /*  Filter bar                                                        */
// /* ------------------------------------------------------------------ */
//
// class _FilterBar extends StatelessWidget {
//   const _FilterBar({
//     required this.filter,
//     required this.counts,
//     required this.onChanged,
//   });
//
//   final String filter;
//   final Map<String, int> counts;
//   final ValueChanged<String> onChanged;
//
//   static const _items = [
//     ('all', 'all'),
//     ('pending', 'pending'),
//     ('accepted', 'accepted'),
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//
//     return Container(
//       height: 40,
//       padding: const EdgeInsets.all(3),
//       decoration: BoxDecoration(
//         color: colors.surfaceContainerHighest.withValues(alpha: .6),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Row(
//         children: _items.map((item) {
//           final (key, labelKey) = item;
//           final selected = filter == key;
//           return Expanded(
//             child: GestureDetector(
//               behavior: HitTestBehavior.opaque,
//               onTap: () => onChanged(key),
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 200),
//                 curve: Curves.easeOut,
//                 decoration: BoxDecoration(
//                   color: selected ? colors.surface : Colors.transparent,
//                   borderRadius: BorderRadius.circular(10),
//                   boxShadow: selected
//                       ? [
//                     BoxShadow(
//                       color: colors.shadow.withValues(alpha: .06),
//                       blurRadius: 6,
//                       offset: const Offset(0, 2),
//                     ),
//                   ]
//                       : null,
//                 ),
//                 alignment: Alignment.center,
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text(
//                       context.tr(labelKey),
//                       style: theme.textTheme.labelMedium?.copyWith(
//                         color: selected
//                             ? colors.onSurface
//                             : colors.onSurfaceVariant,
//                         fontWeight:
//                         selected ? FontWeight.w700 : FontWeight.w500,
//                       ),
//                     ),
//                     const SizedBox(width: 6),
//                     Text(
//                       '${counts[key] ?? 0}',
//                       style: theme.textTheme.labelSmall?.copyWith(
//                         color: selected
//                             ? colors.primary
//                             : colors.onSurfaceVariant
//                             .withValues(alpha: .7),
//                         fontWeight: FontWeight.w700,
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
//
// /* ------------------------------------------------------------------ */
// /*  Tile — the whole card                                             */
// /* ------------------------------------------------------------------ */
//
// class _Tile extends StatelessWidget {
//   const _Tile({
//     required this.name,
//     required this.code,
//     required this.accepted,
//     required this.loading,
//     required this.onAccept,
//     required this.onPass,
//   });
//
//   final String name;
//   final String code;
//   final bool accepted;
//   final bool loading;
//   final VoidCallback onAccept;
//   final VoidCallback onPass;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//     final displayName = name.isEmpty ? context.tr('profile') : name;
//     final displayCode = code.isEmpty ? context.tr('id_unavailable') : code;
//
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: colors.surface,
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(
//           color: colors.outlineVariant.withValues(alpha: .35),
//         ),
//       ),
//       child: Column(
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: 42,
//                 height: 42,
//                 decoration: BoxDecoration(
//                   color: accepted
//                       ? colors.primary
//                       : colors.primaryContainer.withValues(alpha: .7),
//                   borderRadius: BorderRadius.circular(14),
//                 ),
//                 alignment: Alignment.center,
//                 child: Text(
//                   displayName.substring(0, 1).toUpperCase(),
//                   style: TextStyle(
//                     fontWeight: FontWeight.w700,
//                     fontSize: 16,
//                     color: accepted
//                         ? colors.onPrimary
//                         : colors.onPrimaryContainer,
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 14),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       displayName,
//                       style: theme.textTheme.titleSmall?.copyWith(
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     const SizedBox(height: 3),
//                     Text(
//                       displayCode,
//                       style: theme.textTheme.labelSmall?.copyWith(
//                         color: colors.onSurfaceVariant,
//                         letterSpacing: .3,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               if (accepted)
//                 Icon(
//                   Icons.check_circle_rounded,
//                   size: 20,
//                   color: colors.primary,
//                 )
//               else
//                 Icon(
//                   Icons.schedule_rounded,
//                   size: 18,
//                   color: colors.onSurfaceVariant.withValues(alpha: .6),
//                 ),
//             ],
//           ),
//           const SizedBox(height: 14),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//             decoration: BoxDecoration(
//               color: colors.surfaceContainerHighest.withValues(alpha: .5),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Row(
//               children: [
//                 Icon(
//                   accepted
//                       ? Icons.call_outlined
//                       : Icons.lock_outline_rounded,
//                   size: 14,
//                   color: accepted
//                       ? colors.primary
//                       : colors.onSurfaceVariant,
//                 ),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: Text(
//                     context.tr(
//                       accepted
//                           ? 'mobile_revealed'
//                           : 'mobile_after_acceptance',
//                     ),
//                     style: theme.textTheme.bodySmall?.copyWith(
//                       color: accepted
//                           ? colors.primary
//                           : colors.onSurfaceVariant,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           if (!accepted) ...[
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Expanded(
//                   child: _Btn(
//                     label: context.tr('pass'),
//                     onTap: loading ? null : onPass,
//                     loading: loading,
//                     filled: false,
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   flex: 2,
//                   child: _Btn(
//                     label: context.tr('accept_interest'),
//                     onTap: loading ? null : onAccept,
//                     loading: loading,
//                     filled: true,
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ],
//       ),
//     );
//   }
// }
//
// /* ------------------------------------------------------------------ */
// /*  Button — one widget, two states                                   */
// /* ------------------------------------------------------------------ */
//
// class _Btn extends StatelessWidget {
//   const _Btn({
//     required this.label,
//     required this.onTap,
//     required this.loading,
//     required this.filled,
//   });
//
//   final String label;
//   final VoidCallback? onTap;
//   final bool loading;
//   final bool filled;
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//
//     return Material(
//       color: filled ? colors.primary : Colors.transparent,
//       borderRadius: BorderRadius.circular(12),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(12),
//         child: Container(
//           height: 44,
//           alignment: Alignment.center,
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(12),
//             border: filled
//                 ? null
//                 : Border.all(
//               color: colors.outlineVariant.withValues(alpha: .7),
//             ),
//           ),
//           child: loading
//               ? SizedBox(
//             width: 16,
//             height: 16,
//             child: CircularProgressIndicator(
//               strokeWidth: 2,
//               valueColor: AlwaysStoppedAnimation(
//                 filled ? colors.onPrimary : colors.primary,
//               ),
//             ),
//           )
//               : Text(
//             label,
//             style: TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w700,
//               color: filled ? colors.onPrimary : colors.onSurface,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// /* ------------------------------------------------------------------ */
// /*  Empty state                                                       */
// /* ------------------------------------------------------------------ */
//
// class _Empty extends StatelessWidget {
//   const _Empty({required this.isFiltered});
//   final bool isFiltered;
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
//       child: Column(
//         children: [
//           Container(
//             width: 64,
//             height: 64,
//             decoration: BoxDecoration(
//               color: colors.primaryContainer.withValues(alpha: .5),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               isFiltered
//                   ? Icons.filter_alt_off_rounded
//                   : Icons.favorite_border_rounded,
//               size: 26,
//               color: colors.primary,
//             ),
//           ),
//           const SizedBox(height: 18),
//           Text(
//             context.tr(isFiltered ? 'nothing_here' : 'no_interest_requests'),
//             textAlign: TextAlign.center,
//             style: Theme.of(context).textTheme.titleSmall?.copyWith(
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           const SizedBox(height: 6),
//           Text(
//             context.tr('new_requests_review'),
//             textAlign: TextAlign.center,
//             style: Theme.of(context)
//                 .textTheme
//                 .bodySmall
//                 ?.copyWith(color: colors.onSurfaceVariant),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/widgets/profile_portrait.dart';
import '../../../core/widgets/premium_ui.dart';
import '../../discovery/presentation/profile_detail_screen.dart';

/* ------------------------------------------------------------------ */
/*  STATIC DEMO DATA                                                  */
/* ------------------------------------------------------------------ */

class _InterestItem {
  _InterestItem({
    required this.id,
    required this.profileId,
    required this.name,
    required this.age,
    required this.city,
    required this.occupation,
    required this.education,
    required this.gender,
    required this.code,
    required this.timeAgo,
    this.status = 'pending',
  });

  final String id;
  final String profileId;
  final String name;
  final int age;
  final String city;
  final String occupation;
  final String education;
  final String gender;
  final String code;
  final String timeAgo;
  String status;
}

final List<_InterestItem> _staticInterests = <_InterestItem>[
  _InterestItem(
    id: 'i-1001',
    profileId: 'C-48291',
    name: 'Priya Sharma',
    age: 25,
    city: 'Jaipur',
    occupation: 'Software Engineer',
    education: 'B.Tech, MNIT',
    gender: 'female',
    code: 'C-48291',
    timeAgo: '2h ago',
  ),
  _InterestItem(
    id: 'i-1002',
    profileId: 'C-71520',
    name: 'Anjali Verma',
    age: 27,
    city: 'Udaipur',
    occupation: 'Teacher',
    education: 'M.A., Rajasthan Univ.',
    gender: 'female',
    code: 'C-71520',
    timeAgo: '5h ago',
  ),
  _InterestItem(
    id: 'i-1003',
    profileId: 'E-13984',
    name: 'Rohit Meena',
    age: 29,
    city: 'Ajmer',
    occupation: 'Bank Manager',
    education: 'MBA, IIM Indore',
    gender: 'male',
    code: 'E-13984',
    timeAgo: '1d ago',
    status: 'accepted',
  ),
  _InterestItem(
    id: 'i-1004',
    profileId: 'C-88104',
    name: 'Neha Agarwal',
    age: 24,
    city: 'Kota',
    occupation: 'Doctor',
    education: 'MBBS, SMS Medical',
    gender: 'female',
    code: 'C-88104',
    timeAgo: '2d ago',
  ),
  _InterestItem(
    id: 'i-1005',
    profileId: 'E-55231',
    name: 'Vikram Singh',
    age: 31,
    city: 'Jodhpur',
    occupation: 'Civil Engineer',
    education: 'B.E., MBM',
    gender: 'male',
    code: 'E-55231',
    timeAgo: '3d ago',
    status: 'accepted',
  ),
  _InterestItem(
    id: 'i-1006',
    profileId: 'C-30774',
    name: 'Kavita Rathore',
    age: 26,
    city: 'Bikaner',
    occupation: 'Chartered Accountant',
    education: 'CA, ICAI',
    gender: 'female',
    code: 'C-30774',
    timeAgo: '4d ago',
  ),
  _InterestItem(
    id: 'i-1007',
    profileId: 'E-62018',
    name: 'Amit Joshi',
    age: 28,
    city: 'Alwar',
    occupation: 'Govt. Officer',
    education: 'B.A., Rajasthan Univ.',
    gender: 'male',
    code: 'E-62018',
    timeAgo: '1w ago',
  ),
  _InterestItem(
    id: 'i-1008',
    profileId: 'C-94612',
    name: 'Meera Gupta',
    age: 23,
    city: 'Bhilwara',
    occupation: 'Designer',
    education: 'B.Des, NIFT',
    gender: 'female',
    code: 'C-94612',
    timeAgo: '1w ago',
  ),
];

/* ------------------------------------------------------------------ */
/*  Screen                                                            */
/* ------------------------------------------------------------------ */

class InterestsScreen extends StatefulWidget {
  const InterestsScreen({super.key});

  @override
  State<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends State<InterestsScreen> {
  String _filter = 'all';

  void _setStatus(String id, String status) {
    final item = _staticInterests.firstWhere((e) => e.id == id);
    setState(() => item.status = status);
  }

  void _openDetail(_InterestItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfileDetailScreen(profileId: item.profileId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final pending =
    _staticInterests.where((e) => e.status == 'pending').toList();
    final accepted =
    _staticInterests.where((e) => e.status == 'accepted').toList();
    final visible = switch (_filter) {
      'pending' => pending,
      'accepted' => accepted,
      _ => [...pending, ...accepted],
    };

    return Scaffold(
      backgroundColor: colors.surface,
      body: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 120),
        children: [
          const SoftEntrance(
            child: EditorialHeader(
              eyebrow: 'Family invitations',
              title: 'Interest requests',
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr('review_family'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 28),
          _FilterBar(
            filter: _filter,
            counts: {
              'all': _staticInterests.length,
              'pending': pending.length,
              'accepted': accepted.length,
            },
            onChanged: (f) => setState(() => _filter = f),
          ),
          const SizedBox(height: 20),
          if (visible.isEmpty)
            _Empty(isFiltered: _filter != 'all')
          else
            ...visible.map(
                  (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _Tile(
                  item: item,
                  loading: false,
                  onOpen: () => _openDetail(item), // 👈 tap card → detail
                  onAccept: () => _setStatus(item.id, 'accepted'),
                  onPass: () => _setStatus(item.id, 'rejected'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/*  Filter bar                                                        */
/* ------------------------------------------------------------------ */

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.filter,
    required this.counts,
    required this.onChanged,
  });

  final String filter;
  final Map<String, int> counts;
  final ValueChanged<String> onChanged;

  static const _items = [
    ('all', 'all'),
    ('pending', 'pending'),
    ('accepted', 'accepted'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      height: 40,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: _items.map((item) {
          final (key, labelKey) = item;
          final selected = filter == key;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                decoration: BoxDecoration(
                  color: selected ? colors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: selected
                      ? [
                    BoxShadow(
                      color:
                      colors.shadow.withValues(alpha: .06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.tr(labelKey),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: selected
                            ? colors.onSurface
                            : colors.onSurfaceVariant,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${counts[key] ?? 0}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: selected
                            ? colors.primary
                            : colors.onSurfaceVariant
                            .withValues(alpha: .7),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/*  Tile                                                              */
/* ------------------------------------------------------------------ */

class _Tile extends StatelessWidget {
  const _Tile({
    required this.item,
    required this.loading,
    required this.onOpen,
    required this.onAccept,
    required this.onPass,
  });

  final _InterestItem item;
  final bool loading;
  final VoidCallback onOpen;    // 👈 tap the card
  final VoidCallback onAccept;
  final VoidCallback onPass;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final accepted = item.status == 'accepted';
    final rejected = item.status == 'rejected';

    final metaLine =
        '${item.age} yrs · ${item.city} · ${item.occupation}';

    final (statusLabel, statusColor, statusBg) = accepted
        ? (
    'Accepted',
    colors.primary,
    colors.primaryContainer.withValues(alpha: .5),
    )
        : rejected
        ? (
    'Rejected',
    colors.error,
    colors.errorContainer.withValues(alpha: .4),
    )
        : (
    'Pending',
    colors.onSurfaceVariant,
    colors.surfaceContainerHighest.withValues(alpha: .7),
    );

    // 👇 Wrap the whole card in an InkWell so a tap opens the detail
    return Material(
      color: colors.surfaceContainerHighest.withOpacity(.6),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onOpen,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: .35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: ProfilePortrait(
                        profileId: item.profileId,
                        name: item.name,
                        gender: item.gender,
                        width: 56,
                        height: 56,
                        borderRadius: 16,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall
                                    ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            Text(
                              item.timeAgo,
                              style:
                              theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant
                                    .withValues(alpha: .7),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          metaLine,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.code}  ·  ${item.education}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                          theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant
                                .withValues(alpha: .85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          accepted
                              ? Icons.check_circle_rounded
                              : rejected
                              ? Icons.cancel_rounded
                              : Icons.schedule_rounded,
                          size: 12,
                          color: statusColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          statusLabel,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Mobile reveal row
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colors.surface
                      ,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      accepted
                          ? Icons.call_outlined
                          : Icons.lock_outline_rounded,
                      size: 14,
                      color: accepted
                          ? colors.primary
                          : colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr(
                          accepted
                              ? 'mobile_revealed'
                              : 'mobile_after_acceptance',
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: accepted
                              ? colors.primary
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Actions — stopPropagation not needed because InkWell
              // outside still fires for taps that miss these buttons.
              if (!accepted && !rejected) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _Btn(
                        label: context.tr('pass'),
                        onTap: loading ? null : onPass,
                        loading: loading,
                        filled: false,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: _Btn(
                        label: context.tr('accept_interest'),
                        onTap: loading ? null : onAccept,
                        loading: loading,
                        filled: true,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/*  Button                                                            */
/* ------------------------------------------------------------------ */

class _Btn extends StatelessWidget {
  const _Btn({
    required this.label,
    required this.onTap,
    required this.loading,
    required this.filled,
  });

  final String label;
  final VoidCallback? onTap;
  final bool loading;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: filled ? colors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: filled
                ? null
                : Border.all(
              color:
              colors.outlineVariant.withValues(alpha: .7),
            ),
          ),
          child: loading
              ? SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation(
                filled ? colors.onPrimary : colors.primary,
              ),
            ),
          )
              : Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: filled ? colors.onPrimary : colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/*  Empty state                                                       */
/* ------------------------------------------------------------------ */

class _Empty extends StatelessWidget {
  const _Empty({required this.isFiltered});
  final bool isFiltered;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding:
      const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: .5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isFiltered
                  ? Icons.filter_alt_off_rounded
                  : Icons.favorite_border_rounded,
              size: 26,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            context.tr(
              isFiltered ? 'nothing_here' : 'no_interest_requests',
            ),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr('new_requests_review'),
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}