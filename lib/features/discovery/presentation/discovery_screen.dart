// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';
//
// import '../../../app/localization/localization_extension.dart';
// import '../../../core/widgets/profile_portrait.dart';
// import '../../../core/widgets/premium_ui.dart';
// import '../../profile/domain/profile_models.dart';
// import '../../../core/constants/family_categories.dart';
// import '../data/profile_repository.dart';
//
// class DiscoveryScreen extends StatefulWidget {
//   const DiscoveryScreen({super.key});
//
//   @override
//   State<DiscoveryScreen> createState() => _DiscoveryScreenState();
// }
//
// class _DiscoveryScreenState extends State<DiscoveryScreen>
//     with SingleTickerProviderStateMixin {
//   final Set<String> _sent = {};
//   final TextEditingController _search = TextEditingController();
//   String _category = 'all';
//   String _sort = 'recent';
//   String _manglik = 'all';
//   String _village = '';
//   String _occupationFilter = 'all';
//   late Future<List<ProfileModel>> _profiles;
//
//   @override
//   void initState() {
//     super.initState();
//     _profiles = context.read<MatchRepository>().getMatches();
//   }
//
//   @override
//   void dispose() {
//     _search.dispose();
//     super.dispose();
//   }
//
//   Future<void> _refresh() async {
//     final future = context.read<MatchRepository>().getMatches();
//     setState(() => _profiles = future);
//     await future;
//   }
//
//   int _age(DateTime birthDate) {
//     final now = DateTime.now();
//     var age = now.year - birthDate.year;
//     if (now.month < birthDate.month ||
//         (now.month == birthDate.month && now.day < birthDate.day)) {
//       age--;
//     }
//     return age;
//   }
//
//   List<ProfileModel> _filter(List<ProfileModel> profiles) {
//     final query = _search.text.trim().toLowerCase();
//     final list = profiles.where((profile) {
//       final matchesSearch =
//           query.isEmpty ||
//           profile.name.toLowerCase().contains(query) ||
//           (profile.city ?? '').toLowerCase().contains(query) ||
//           profile.village.toLowerCase().contains(query) ||
//           (profile.occupation ?? '').toLowerCase().contains(query) ||
//           (profile.registrationCode ?? '').toLowerCase().contains(query);
//       final matchesCategory =
//           _category == 'all' ||
//           profile.category.toUpperCase() == _category.toUpperCase();
//       final matchesManglik =
//           _manglik == 'all' || profile.manglik.toLowerCase() == _manglik;
//       final matchesVillage =
//           _village.isEmpty || profile.village.toLowerCase().contains(_village);
//       final matchesOccupation =
//           _occupationFilter == 'all' ||
//           (_occupationFilter == 'government' && profile.governmentJob) ||
//           (_occupationFilter == 'business' && profile.business) ||
//           (_occupationFilter == 'farming' && profile.farming);
//       return matchesSearch &&
//           matchesCategory &&
//           matchesManglik &&
//           matchesVillage &&
//           matchesOccupation;
//     }).toList();
//
//     if (_sort == 'age') {
//       list.sort((a, b) => _age(a.birthDate).compareTo(_age(b.birthDate)));
//     } else if (_sort == 'name') {
//       list.sort((a, b) => a.name.compareTo(b.name));
//     }
//     return list;
//   }
//
//   void _openFilters() {
//     showModalBottomSheet<void>(
//       context: context,
//       showDragHandle: true,
//       isScrollControlled: true,
//       builder: (sheetContext) {
//         String category = _category;
//         String sort = _sort;
//         String manglik = _manglik;
//         String occupation = _occupationFilter;
//         return StatefulBuilder(
//           builder: (context, setSheetState) {
//             return Padding(
//               padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     context.tr('filter_profiles'),
//                     style: const TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.w900,
//                     ),
//                   ),
//                   const SizedBox(height: 18),
//                   Text(
//                     context.tr('registration_category'),
//                     style: TextStyle(fontWeight: FontWeight.w700),
//                   ),
//                   const SizedBox(height: 8),
//                   Wrap(
//                     spacing: 8,
//                     runSpacing: 8,
//                     children: [
//                       _FilterChip(
//                         label: context.tr('filter_all'),
//                         selected: category == 'all',
//                         onTap: () => setSheetState(() => category = 'all'),
//                       ),
//                       for (final code in FamilyCategories.all)
//                         _FilterChip(
//                           label: '$code – ${FamilyCategories.labels[code]}',
//                           selected: category == code,
//                           onTap: () => setSheetState(() => category = code),
//                         ),
//                     ],
//                   ),
//                   const SizedBox(height: 18),
//                   Text(
//                     context.tr('manglik'),
//                     style: const TextStyle(fontWeight: FontWeight.w700),
//                   ),
//                   const SizedBox(height: 8),
//                   SegmentedButton<String>(
//                     segments: [
//                       ButtonSegment(
//                         value: 'all',
//                         label: Text(context.tr('filter_all')),
//                       ),
//                       ButtonSegment(
//                         value: 'yes',
//                         label: Text(context.tr('yes')),
//                       ),
//                       ButtonSegment(value: 'no', label: Text(context.tr('no'))),
//                     ],
//                     selected: {manglik},
//                     onSelectionChanged: (value) =>
//                         setSheetState(() => manglik = value.first),
//                   ),
//                   const SizedBox(height: 18),
//                   Text(
//                     context.tr('occupation'),
//                     style: const TextStyle(fontWeight: FontWeight.w700),
//                   ),
//                   const SizedBox(height: 8),
//                   SegmentedButton<String>(
//                     segments: [
//                       ButtonSegment(
//                         value: 'all',
//                         label: Text(context.tr('filter_all')),
//                       ),
//                       ButtonSegment(
//                         value: 'government',
//                         label: Text(context.tr('government_job')),
//                       ),
//                       ButtonSegment(
//                         value: 'business',
//                         label: Text(context.tr('business')),
//                       ),
//                       ButtonSegment(
//                         value: 'farming',
//                         label: Text(context.tr('farming')),
//                       ),
//                     ],
//                     selected: {occupation},
//                     onSelectionChanged: (value) =>
//                         setSheetState(() => occupation = value.first),
//                   ),
//                   const SizedBox(height: 18),
//                   Text(
//                     context.tr('sort_by'),
//                     style: TextStyle(fontWeight: FontWeight.w700),
//                   ),
//                   const SizedBox(height: 8),
//                   SegmentedButton<String>(
//                     segments: [
//                       ButtonSegment(
//                         value: 'recent',
//                         label: Text(context.tr('recently_added')),
//                       ),
//                       ButtonSegment(
//                         value: 'age',
//                         label: Text(context.tr('age')),
//                       ),
//                       ButtonSegment(
//                         value: 'name',
//                         label: Text(context.tr('name')),
//                       ),
//                     ],
//                     selected: {sort},
//                     onSelectionChanged: (value) =>
//                         setSheetState(() => sort = value.first),
//                   ),
//                   const SizedBox(height: 22),
//                   SizedBox(
//                     width: double.infinity,
//                     child: FilledButton(
//                       onPressed: () {
//                         setState(() {
//                           _category = category;
//                           _sort = sort;
//                           _manglik = manglik;
//                           _occupationFilter = occupation;
//                         });
//                         Navigator.pop(sheetContext);
//                       },
//                       child: Text(context.tr('apply_filters')),
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final scheme = theme.colorScheme;
//
//     return RefreshIndicator(
//       onRefresh: _refresh,
//       child: CustomScrollView(
//         physics: const AlwaysScrollableScrollPhysics(
//           parent: BouncingScrollPhysics(),
//         ),
//         slivers: [
//           SliverToBoxAdapter(
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const SoftEntrance(
//                     child: EditorialHeader(
//                       eyebrow: 'Your discovery',
//                       title: 'Find a meaningful match',
//                       subtitle: 'Thoughtful matches for you and your family',
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   const SoftEntrance(
//                     delay: Duration(milliseconds: 100),
//                     child: PremiumCard(
//                       hero: true,
//                       child: Row(
//                         children: [
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   'Profile completion',
//                                   style: TextStyle(fontWeight: FontWeight.w900),
//                                 ),
//                                 SizedBox(height: 6),
//                                 Text(
//                                   'Complete details to receive better matches',
//                                 ),
//                               ],
//                             ),
//                           ),
//                           StatusPill(
//                             label: '76%',
//                             icon: Icons.auto_awesome_rounded,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 18),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         context.tr('discover_subtitle'),
//                         style: TextStyle(
//                           color: scheme.onSurfaceVariant,
//                           fontSize: 13,
//                         ),
//                       ),
//                       IconButton.filledTonal(
//                         onPressed: _openFilters,
//                         tooltip: context.tr('filters'),
//                         icon: const Icon(Icons.tune_rounded),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 14),
//                   SearchBar(
//                     controller: _search,
//                     elevation: const WidgetStatePropertyAll(0),
//                     hintText: context.tr('profile_search_hint'),
//                     leading: const Icon(Icons.search_rounded),
//                     padding: const WidgetStatePropertyAll(
//                       EdgeInsets.symmetric(horizontal: 14),
//                     ),
//                     shape: WidgetStatePropertyAll(
//                       RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(17),
//                         side: BorderSide(color: scheme.outlineVariant),
//                       ),
//                     ),
//                     onChanged: (_) => setState(() {}),
//                   ),
//                   const SizedBox(height: 12),
//                   if (_category != 'all')
//                     Align(
//                       alignment: Alignment.centerLeft,
//                       child: InputChip(
//                         label: Text(
//                           '$_category – ${FamilyCategories.labels[_category] ?? _category}',
//                         ),
//                         avatar: const Icon(
//                           Icons.check_circle_outline,
//                           size: 18,
//                         ),
//                         onDeleted: () => setState(() => _category = 'all'),
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           ),
//           FutureBuilder<List<ProfileModel>>(
//             future: _profiles,
//             builder: (context, snapshot) {
//               if (snapshot.connectionState == ConnectionState.waiting) {
//                 return const SliverFillRemaining(
//                   child: Center(child: CircularProgressIndicator()),
//                 );
//               }
//               if (snapshot.hasError) {
//                 return SliverFillRemaining(
//                   child: _DiscoveryError(onRetry: _refresh),
//                 );
//               }
//               final profiles = _filter(snapshot.data ?? const []);
//               if (profiles.isEmpty) {
//                 return SliverFillRemaining(
//                   child: _DiscoveryEmpty(
//                     hasFilters: _category != 'all' || _search.text.isNotEmpty,
//                     onClear: () => setState(() {
//                       _category = 'all';
//                       _manglik = 'all';
//                       _occupationFilter = 'all';
//                       _village = '';
//                       _search.clear();
//                     }),
//                   ),
//                 );
//               }
//
//               final featured = profiles.first;
//               return SliverMainAxisGroup(
//                 slivers: [
//                   SliverPadding(
//                     padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
//                     sliver: SliverToBoxAdapter(
//                       child: SoftEntrance(
//                         child: EditorialProfileFrame(
//                           featured: true,
//                           name: featured.name,
//                           details:
//                               '${_age(featured.birthDate)} · ${featured.city ?? featured.village} · ${featured.education ?? featured.occupation ?? ''}',
//                           onTap: () =>
//                               context.push('/profile-detail/${featured.id}'),
//                           image: ProfilePortrait(
//                             profileId: featured.id,
//                             name: featured.name,
//                             gender: featured.gender,
//                             width: double.infinity,
//                             height: 420,
//                             borderRadius: 30,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                   SliverPadding(
//                     padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
//                     sliver: SliverLayoutBuilder(
//                       builder: (context, constraints) {
//                         final columns = (constraints.crossAxisExtent / 190)
//                             .floor()
//                             .clamp(2, 6)
//                             .toInt();
//                         final tileWidth =
//                             (constraints.crossAxisExtent - 12 * (columns - 1)) /
//                             columns;
//                         final tileHeight = (tileWidth * 1.5)
//                             .clamp(250.0, 310.0)
//                             .toDouble();
//                         return SliverGrid(
//                           gridDelegate:
//                               SliverGridDelegateWithFixedCrossAxisCount(
//                                 crossAxisCount: columns,
//                                 mainAxisExtent: tileHeight,
//                                 crossAxisSpacing: 12,
//                                 mainAxisSpacing: 12,
//                               ),
//                           delegate: SliverChildBuilderDelegate((
//                             context,
//                             index,
//                           ) {
//                             final profile = profiles[index];
//                             return _ProfileCard(
//                               profile: profile,
//                               age: _age(profile.birthDate),
//                               sent: _sent.contains(profile.id),
//                               onOpen: () =>
//                                   context.push('/profile-detail/${profile.id}'),
//                               onInterest: () async {
//                                 HapticFeedback.mediumImpact();
//                                 final messenger = ScaffoldMessenger.of(context);
//                                 final sentText = context.tr('interest_sent');
//                                 await context
//                                     .read<MatchRepository>()
//                                     .sendInterest(profile.id);
//                                 if (!mounted) return;
//                                 setState(() => _sent.add(profile.id));
//                                 messenger.showSnackBar(
//                                   SnackBar(
//                                     content: Text(sentText),
//                                     behavior: SnackBarBehavior.floating,
//                                   ),
//                                 );
//                               },
//                             );
//                           }, childCount: profiles.length),
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _FilterChip extends StatelessWidget {
//   const _FilterChip({
//     required this.label,
//     required this.selected,
//     required this.onTap,
//   });
//   final String label;
//   final bool selected;
//   final VoidCallback onTap;
//   @override
//   Widget build(BuildContext context) => ChoiceChip(
//     label: Text(label),
//     selected: selected,
//     onSelected: (_) => onTap(),
//   );
// }
//
// class _ProfileCard extends StatelessWidget {
//   const _ProfileCard({
//     required this.profile,
//     required this.age,
//     required this.sent,
//     required this.onOpen,
//     required this.onInterest,
//   });
//   final ProfileModel profile;
//   final int age;
//   final bool sent;
//   final VoidCallback onOpen;
//   final VoidCallback onInterest;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final scheme = theme.colorScheme;
//     final location = profile.city?.trim().isNotEmpty == true
//         ? profile.city!.trim()
//         : profile.village;
//
//     return Material(
//       color: scheme.surfaceContainer,
//       elevation: 5,
//       shadowColor: Colors.black.withValues(alpha: .16),
//       borderRadius: BorderRadius.circular(22),
//       clipBehavior: Clip.antiAlias,
//       child: InkWell(
//         onTap: onOpen,
//         child: LayoutBuilder(
//           builder: (context, constraints) => Stack(
//             fit: StackFit.expand,
//             children: [
//               Hero(
//                 tag: 'profile-${profile.id}',
//                 child: ProfilePortrait(
//                   profileId: profile.id,
//                   name: profile.name,
//                   gender: profile.gender,
//                   width: constraints.maxWidth,
//                   height: constraints.maxHeight,
//                   borderRadius: 0,
//                 ),
//               ),
//               const DecoratedBox(
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topCenter,
//                     end: Alignment.bottomCenter,
//                     colors: [
//                       Color(0x30000000),
//                       Color(0x00000000),
//                       Color(0x17000000),
//                       Color(0xE6000000),
//                     ],
//                     stops: [0, .34, .55, 1],
//                   ),
//                 ),
//               ),
//               Positioned(
//                 top: 10,
//                 left: 10,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 7,
//                     vertical: 4,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.black.withValues(alpha: .42),
//                     borderRadius: BorderRadius.circular(99),
//                   ),
//                   child: Text(
//                     context.tr('representative_photo'),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 8,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ),
//               Positioned(
//                 top: 5,
//                 right: 5,
//                 child: Material(
//                   color: Colors.black.withValues(alpha: .38),
//                   shape: const CircleBorder(),
//                   child: IconButton(
//                     visualDensity: VisualDensity.compact,
//                     tooltip: context.tr(
//                       sent ? 'interest_sent_label' : 'send_interest',
//                     ),
//                     onPressed: sent ? null : onInterest,
//                     icon: Icon(
//                       sent
//                           ? Icons.favorite_rounded
//                           : Icons.favorite_border_rounded,
//                       color: sent ? const Color(0xFFFFD083) : Colors.white,
//                       size: 20,
//                     ),
//                   ),
//                 ),
//               ),
//               Positioned(
//                 left: 13,
//                 right: 13,
//                 bottom: 13,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text(
//                       profile.name,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: theme.textTheme.titleMedium?.copyWith(
//                         color: Colors.white,
//                         fontWeight: FontWeight.w800,
//                         shadows: const [
//                           Shadow(color: Colors.black45, blurRadius: 8),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 5),
//                     Row(
//                       children: [
//                         Icon(
//                           Icons.location_on_outlined,
//                           color: Colors.white.withValues(alpha: .88),
//                           size: 14,
//                         ),
//                         const SizedBox(width: 3),
//                         Expanded(
//                           child: Text(
//                             location,
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                             style: theme.textTheme.bodySmall?.copyWith(
//                               color: Colors.white.withValues(alpha: .9),
//                               fontSize: 11,
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 7),
//                         Text(
//                           '$age ${context.tr('years')}',
//                           style: theme.textTheme.labelSmall?.copyWith(
//                             color: Colors.white,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                       ],
//                     ),
//                     if (profile.registrationCode != null) ...[
//                       const SizedBox(height: 3),
//                       Text(
//                         profile.registrationCode!,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: theme.textTheme.labelSmall?.copyWith(
//                           color: Colors.white.withValues(alpha: .68),
//                           fontSize: 9,
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _DiscoveryEmpty extends StatelessWidget {
//   const _DiscoveryEmpty({required this.hasFilters, required this.onClear});
//   final bool hasFilters;
//   final VoidCallback onClear;
//   @override
//   Widget build(BuildContext context) => Center(
//     child: Padding(
//       padding: const EdgeInsets.all(32),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           const Icon(Icons.groups_outlined, size: 64),
//           const SizedBox(height: 14),
//           Text(
//             context.tr(
//               hasFilters ? 'no_filtered_profiles' : 'profiles_unavailable',
//             ),
//             style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
//             textAlign: TextAlign.center,
//           ),
//           const SizedBox(height: 6),
//           Text(
//             context.tr(hasFilters ? 'change_filters_hint' : 'new_matches_here'),
//             textAlign: TextAlign.center,
//           ),
//           if (hasFilters) ...[
//             const SizedBox(height: 16),
//             OutlinedButton(
//               onPressed: onClear,
//               child: Text(context.tr('clear_filters')),
//             ),
//           ],
//         ],
//       ),
//     ),
//   );
// }
//
// class _DiscoveryError extends StatelessWidget {
//   const _DiscoveryError({required this.onRetry});
//   final Future<void> Function() onRetry;
//   @override
//   Widget build(BuildContext context) => Center(
//     child: Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         const Icon(Icons.cloud_off_outlined, size: 64),
//         const SizedBox(height: 14),
//         Text(
//           context.tr('profiles_load_failed'),
//           style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
//         ),
//         const SizedBox(height: 12),
//         OutlinedButton(
//           onPressed: onRetry,
//           child: Text(context.tr('try_again')),
//         ),
//       ],
//     ),
//   );
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/widgets/profile_portrait.dart';
import '../../../core/widgets/premium_ui.dart';
import '../../profile/domain/profile_models.dart';
import '../../../core/constants/family_categories.dart';
import '../data/profile_repository.dart';

class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen>
    with SingleTickerProviderStateMixin {
  final Set<String> _sent = {};
  final TextEditingController _search = TextEditingController();
  String _category = 'all';
  String _sort = 'recent';
  String _manglik = 'all';
  String _village = '';
  String _occupationFilter = 'all';
  late Future<List<ProfileModel>> _profiles;

  @override
  void initState() {
    super.initState();
    _profiles = context.read<MatchRepository>().getMatches();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final future = context.read<MatchRepository>().getMatches();
    setState(() => _profiles = future);
    await future;
  }

  int _age(DateTime birthDate) {
    final now = DateTime.now();
    var age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  List<ProfileModel> _filter(List<ProfileModel> profiles) {
    final query = _search.text.trim().toLowerCase();
    final list = profiles.where((profile) {
      final matchesSearch =
          query.isEmpty ||
              profile.name.toLowerCase().contains(query) ||
              (profile.city ?? '').toLowerCase().contains(query) ||
              profile.village.toLowerCase().contains(query) ||
              (profile.occupation ?? '').toLowerCase().contains(query) ||
              (profile.registrationCode ?? '').toLowerCase().contains(query);
      final matchesCategory =
          _category == 'all' ||
              profile.category.toUpperCase() == _category.toUpperCase();
      final matchesManglik =
          _manglik == 'all' || profile.manglik.toLowerCase() == _manglik;
      final matchesVillage =
          _village.isEmpty || profile.village.toLowerCase().contains(_village);
      final matchesOccupation =
          _occupationFilter == 'all' ||
              (_occupationFilter == 'government' && profile.governmentJob) ||
              (_occupationFilter == 'business' && profile.business) ||
              (_occupationFilter == 'farming' && profile.farming);
      return matchesSearch &&
          matchesCategory &&
          matchesManglik &&
          matchesVillage &&
          matchesOccupation;
    }).toList();

    if (_sort == 'age') {
      list.sort((a, b) => _age(a.birthDate).compareTo(_age(b.birthDate)));
    } else if (_sort == 'name') {
      list.sort((a, b) => a.name.compareTo(b.name));
    }
    return list;
  }

  int get _activeFilterCount {
    var n = 0;
    if (_category != 'all') n++;
    if (_manglik != 'all') n++;
    if (_occupationFilter != 'all') n++;
    if (_village.isNotEmpty) n++;
    if (_sort != 'recent') n++;
    return n;
  }

  void _openFilters() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        String category = _category;
        String sort = _sort;
        String manglik = _manglik;
        String occupation = _occupationFilter;
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final theme = Theme.of(context);
            final colors = theme.colorScheme;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                28 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        context.tr('filter_profiles'),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.4,
                        ),
                      ),
                      const Spacer(),
                      if (_activeFilterCount > 0)
                        TextButton(
                          onPressed: () => setSheetState(() {
                            category = 'all';
                            manglik = 'all';
                            occupation = 'all';
                            sort = 'recent';
                          }),
                          child: Text(context.tr('clear_filters')),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _FilterLabel(text: context.tr('registration_category')),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Pill(
                        label: context.tr('filter_all'),
                        selected: category == 'all',
                        onTap: () => setSheetState(() => category = 'all'),
                      ),
                      for (final code in FamilyCategories.all)
                        _Pill(
                          label: '$code · ${FamilyCategories.labels[code]}',
                          selected: category == code,
                          onTap: () => setSheetState(() => category = code),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _FilterLabel(text: context.tr('manglik')),
                  const SizedBox(height: 10),
                  _Segment(
                    options: [
                      ('all', context.tr('filter_all')),
                      ('yes', context.tr('yes')),
                      ('no', context.tr('no')),
                    ],
                    value: manglik,
                    onChanged: (v) => setSheetState(() => manglik = v),
                  ),
                  const SizedBox(height: 20),
                  _FilterLabel(text: context.tr('occupation')),
                  const SizedBox(height: 10),
                  _Segment(
                    options: [
                      ('all', context.tr('filter_all')),
                      ('government', context.tr('government_job')),
                      ('business', context.tr('business')),
                      ('farming', context.tr('farming')),
                    ],
                    value: occupation,
                    onChanged: (v) => setSheetState(() => occupation = v),
                    scrollable: true,
                  ),
                  const SizedBox(height: 20),
                  _FilterLabel(text: context.tr('sort_by')),
                  const SizedBox(height: 10),
                  _Segment(
                    options: [
                      ('recent', context.tr('recently_added')),
                      ('age', context.tr('age')),
                      ('name', context.tr('name')),
                    ],
                    value: sort,
                    onChanged: (v) => setSheetState(() => sort = v),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          _category = category;
                          _sort = sort;
                          _manglik = manglik;
                          _occupationFilter = occupation;
                        });
                        Navigator.pop(sheetContext);
                      },
                      child: Text(
                        context.tr('apply_filters'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return RefreshIndicator(
      onRefresh: _refresh,
      color: scheme.primary,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          // ── Search + chips ────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            floating: false,
            elevation: 0,
            scrolledUnderElevation: 0.5,
            // backgroundColor: scheme.surface,
            surfaceTintColor: Colors.transparent,
            toolbarHeight: 70,
            titleSpacing: 20,
            title: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest
                          .withValues(alpha: .55),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      style: theme.textTheme.bodyMedium,
                      decoration: InputDecoration(
                        hintText: context.tr('profile_search_hint'),
                        hintStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: scheme.onSurfaceVariant,
                        ),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        suffixIcon: _search.text.isEmpty
                            ? null
                            : IconButton(
                          onPressed: () {
                            _search.clear();
                            setState(() {});
                          },
                          icon: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        border: InputBorder.none,
                        contentPadding:
                        const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _FilterButton(
                  count: _activeFilterCount,
                  onTap: _openFilters,
                ),
              ],
            ),
          ),

          // ── Category ribbon ──────────────────────────────────────
          SliverToBoxAdapter(
            child: SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                children: [
                  _RibbonChip(
                    label: context.tr('filter_all'),
                    selected: _category == 'all',
                    onTap: () => setState(() => _category = 'all'),
                  ),
                  for (final code in FamilyCategories.all)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: _RibbonChip(
                        label: code,
                        selected: _category == code,
                        onTap: () => setState(() => _category = code),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ── Body ─────────────────────────────────────────────────
          FutureBuilder<List<ProfileModel>>(
            future: _profiles,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: _DiscoveryError(onRetry: _refresh),
                );
              }
              final profiles = _filter(snapshot.data ?? const []);
              if (profiles.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: _DiscoveryEmpty(
                    hasFilters:
                    _category != 'all' || _search.text.isNotEmpty,
                    onClear: () => setState(() {
                      _category = 'all';
                      _manglik = 'all';
                      _occupationFilter = 'all';
                      _village = '';
                      _search.clear();
                    }),
                  ),
                );
              }

              final featured = profiles.first;
              final rest = profiles.skip(1).toList();

              return SliverMainAxisGroup(
                slivers: [
                  // Editorial header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: const SoftEntrance(
                        child: EditorialHeader(
                          eyebrow: 'Your discovery',
                          title: 'Find a meaningful match',
                        ),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),

                  // Featured profile — full bleed card
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: SoftEntrance(
                        child: _FeaturedCard(
                          profile: featured,
                          age: _age(featured.birthDate),
                          sent: _sent.contains(featured.id),
                          onOpen: () => context
                              .push('/profile-detail/${featured.id}'),
                          onInterest: () =>
                              _sendInterest(context, featured),
                        ),
                      ),
                    ),
                  ),

                  // Grid of remaining
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                    sliver: SliverLayoutBuilder(
                      builder: (context, constraints) {
                        final columns = (constraints.crossAxisExtent / 180)
                            .floor()
                            .clamp(2, 6)
                            .toInt();
                        return SliverGrid(
                          gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            childAspectRatio: .68,
                          ),
                          delegate: SliverChildBuilderDelegate(
                                (context, index) {
                              final p = rest[index];
                              return SoftEntrance(
                                delay: Duration(
                                  milliseconds: (index * 40).clamp(0, 320),
                                ),
                                child: _GridCard(
                                  profile: p,
                                  age: _age(p.birthDate),
                                  sent: _sent.contains(p.id),
                                  onOpen: () => context
                                      .push('/profile-detail/${p.id}'),
                                  onInterest: () => _sendInterest(context, p),
                                ),
                              );
                            },
                            childCount: rest.length,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _sendInterest(BuildContext context, ProfileModel profile) async {
    if (_sent.contains(profile.id)) return;
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    final sentText = context.tr('interest_sent');
    final repo = context.read<MatchRepository>();
    try {
      await repo.sendInterest(profile.id);
      if (!mounted) return;
      setState(() => _sent.add(profile.id));
      messenger.showSnackBar(
        SnackBar(
          content: Text(sentText),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(context.tr('profile_action_failed')),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

/* ================================================================== */
/*  Filter button — count badge                                       */
/* ================================================================== */

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final has = count > 0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: has ? colors.primary : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.tune_rounded,
              size: 20,
              color: has ? colors.onPrimary : colors.onSurfaceVariant,
            ),
            if (has)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  constraints:
                  const BoxConstraints(minWidth: 14, minHeight: 14),
                  decoration: BoxDecoration(
                    color: colors.onPrimary,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: colors.primary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/* ================================================================== */
/*  Ribbon chip                                                       */
/* ================================================================== */

class _RibbonChip extends StatelessWidget {
  const _RibbonChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? colors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? colors.primary
                : colors.outlineVariant.withValues(alpha: .7),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            letterSpacing: .1,
          ),
        ),
      ),
    );
  }
}

/* ================================================================== */
/*  Featured card — large, editorial                                  */
/* ================================================================== */

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({
    required this.profile,
    required this.age,
    required this.sent,
    required this.onOpen,
    required this.onInterest,
  });

  final ProfileModel profile;
  final int age;
  final bool sent;
  final VoidCallback onOpen;
  final VoidCallback onInterest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final location = profile.city?.trim().isNotEmpty == true
        ? profile.city!.trim()
        : profile.village;

    return GestureDetector(
      onTap: onOpen,
      child: AspectRatio(
        aspectRatio: 4 / 5,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Hero(
                tag: 'profile-${profile.id}',
                child: ProfilePortrait(
                  profileId: profile.id,
                  name: profile.name,
                  gender: profile.gender,
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: 0,
                ),
              ),
              // Gradient scrim
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      colors.surface.withValues(alpha: .1),
                      colors.surface.withValues(alpha: .85),
                      colors.surface,
                    ],
                    stops: const [0, .35, .78, 1],
                  ),
                ),
              ),
              // Top-left badge + top-right favorite
              Positioned(
                top: 14,
                left: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 11,
                        color: colors.onPrimary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        context.tr('representative_photo'),
                        style: TextStyle(
                          color: colors.onPrimary,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: _CircleButton(
                  icon: sent
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  active: sent,
                  onTap: sent ? null : onInterest,
                ),
              ),
              // Bottom info
              Positioned(
                left: 20,
                right: 20,
                bottom: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: .12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            context.tr('featured'),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4,
                              fontSize: 9,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (profile.registrationCode != null)
                          Text(
                            profile.registrationCode!,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              letterSpacing: .4,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.0,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _MetaChip(
                          icon: Icons.cake_outlined,
                          text: '$age ${context.tr('years')}',
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _MetaChip(
                            icon: Icons.location_on_outlined,
                            text: location,
                          ),
                        ),
                      ],
                    ),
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

/* ================================================================== */
/*  Grid card — compact, elegant                                      */
/* ================================================================== */

class _GridCard extends StatelessWidget {
  const _GridCard({
    required this.profile,
    required this.age,
    required this.sent,
    required this.onOpen,
    required this.onInterest,
  });

  final ProfileModel profile;
  final int age;
  final bool sent;
  final VoidCallback onOpen;
  final VoidCallback onInterest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final location = profile.city?.trim().isNotEmpty == true
        ? profile.city!.trim()
        : profile.village;

    return GestureDetector(
      onTap: onOpen,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'profile-${profile.id}',
              child: ProfilePortrait(
                profileId: profile.id,
                name: profile.name,
                gender: profile.gender,
                width: double.infinity,
                height: double.infinity,
                borderRadius: 0,
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    colors.surface.withValues(alpha: .85),
                    colors.surface,
                  ],
                  stops: const [.4, .8, 1],
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: _CircleButton(
                icon: sent
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                active: sent,
                onTap: sent ? null : onInterest,
                size: 34,
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    profile.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 11,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Text(
                        '$age',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ================================================================== */
/*  Circle button overlay                                             */
/* ================================================================== */

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.active,
    required this.onTap,
    this.size = 40,
  });

  final IconData icon;
  final bool active;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: active
          ? colors.primary
          : colors.surface.withValues(alpha: .85),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: size * .45,
            color: active ? colors.onPrimary : colors.onSurface,
          ),
        ),
      ),
    );
  }
}

/* ================================================================== */
/*  Meta chip                                                         */
/* ================================================================== */

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: colors.onSurfaceVariant),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ================================================================== */
/*  Filter sheet helpers                                              */
/* ================================================================== */

class _FilterLabel extends StatelessWidget {
  const _FilterLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Text(
      text,
      style: theme.textTheme.labelLarge?.copyWith(
        color: colors.onSurfaceVariant,
        fontWeight: FontWeight.w800,
        letterSpacing: .8,
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? colors.primary : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.options,
    required this.value,
    required this.onChanged,
    this.scrollable = false,
  });

  final List<(String, String)> options;
  final String value;
  final ValueChanged<String> onChanged;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (scrollable) {
      return SizedBox(
        height: 42,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: options.length,
          separatorBuilder: (_, __) => const SizedBox(width: 6),
          itemBuilder: (context, i) {
            final (key, label) = options[i];
            final selected = key == value;
            return GestureDetector(
              onTap: () => onChanged(key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: selected
                      ? colors.primary
                      : colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: selected
                        ? colors.onPrimary
                        : colors.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: options.map((option) {
          final (key, label) = option;
          final selected = key == value;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: selected ? colors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: selected
                      ? [
                    BoxShadow(
                      color: colors.shadow.withValues(alpha: .06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: selected
                        ? colors.onSurface
                        : colors.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/* ================================================================== */
/*  Empty & error                                                     */
/* ================================================================== */

class _DiscoveryEmpty extends StatelessWidget {
  const _DiscoveryEmpty({required this.hasFilters, required this.onClear});
  final bool hasFilters;
  final VoidCallback onClear;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: .08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.groups_outlined,
                size: 28,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.tr(
                hasFilters ? 'no_filtered_profiles' : 'profiles_unavailable',
              ),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              context.tr(
                hasFilters ? 'change_filters_hint' : 'new_matches_here',
              ),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (hasFilters) ...[
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: onClear,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(context.tr('clear_filters')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DiscoveryError extends StatelessWidget {
  const _DiscoveryError({required this.onRetry});
  final Future<void> Function() onRetry;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: .08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.cloud_off_outlined,
              size: 28,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            context.tr('profiles_load_failed'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: onRetry,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(context.tr('try_again')),
          ),
        ],
      ),
    );
  }
}