// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';
//
// import '../../../app/localization/localization_extension.dart';
// import '../../../core/business/matching_rules.dart';
// import '../../../core/widgets/profile_portrait.dart';
// import '../../../core/widgets/premium_ui.dart';
// import '../../profile/domain/profile_models.dart';
// import '../../profile/data/profile_repository.dart';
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
//     _profiles = _loadEligibleProfiles();
//   }
//
//   @override
//   void dispose() {
//     _search.dispose();
//     super.dispose();
//   }
//
//   Future<void> _refresh() async {
//     final future = _loadEligibleProfiles();
//     setState(() => _profiles = future);
//     await future;
//   }
//
//   Future<List<ProfileModel>> _loadEligibleProfiles() async {
//     final matchRepository = context.read<MatchRepository>();
//     final profileRepository = context.read<ProfileRepository>();
//     final candidates = await matchRepository.getMatches();
//     final viewer = await profileRepository.getProfile();
//     final blockedIds = await profileRepository.getBlocklist();
//
//     return MatchingRules.eligibleCandidates(
//       candidates: candidates,
//       selfProfileId: viewer.id,
//       blockedProfileIds: blockedIds,
//       profileId: (profile) => profile.id,
//       isHidden: (profile) => profile.hidden,
//       relationshipCompleted: (profile) => profile.relationshipCompleted,
//     );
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
//   int get _activeFilterCount {
//     var n = 0;
//     if (_category != 'all') n++;
//     if (_manglik != 'all') n++;
//     if (_occupationFilter != 'all') n++;
//     if (_village.isNotEmpty) n++;
//     if (_sort != 'recent') n++;
//     return n;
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
//             final theme = Theme.of(context);
//             return Padding(
//               padding: EdgeInsets.fromLTRB(
//                 20,
//                 4,
//                 20,
//                 28 + MediaQuery.viewInsetsOf(context).bottom,
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Text(
//                         context.tr('filter_profiles'),
//                         style: theme.textTheme.titleLarge?.copyWith(
//                           fontWeight: FontWeight.w800,
//                           letterSpacing: -.4,
//                         ),
//                       ),
//                       const Spacer(),
//                       if (_activeFilterCount > 0)
//                         TextButton(
//                           onPressed: () => setSheetState(() {
//                             category = 'all';
//                             manglik = 'all';
//                             occupation = 'all';
//                             sort = 'recent';
//                           }),
//                           child: Text(context.tr('clear_filters')),
//                         ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   _FilterLabel(text: context.tr('registration_category')),
//                   const SizedBox(height: 10),
//                   Wrap(
//                     spacing: 8,
//                     runSpacing: 8,
//                     children: [
//                       _Pill(
//                         label: context.tr('filter_all'),
//                         selected: category == 'all',
//                         onTap: () => setSheetState(() => category = 'all'),
//                       ),
//                       for (final code in FamilyCategories.all)
//                         _Pill(
//                           label: '$code · ${FamilyCategories.labels[code]}',
//                           selected: category == code,
//                           onTap: () => setSheetState(() => category = code),
//                         ),
//                     ],
//                   ),
//                   const SizedBox(height: 20),
//                   _FilterLabel(text: context.tr('manglik')),
//                   const SizedBox(height: 10),
//                   _Segment(
//                     options: [
//                       ('all', context.tr('filter_all')),
//                       ('yes', context.tr('yes')),
//                       ('no', context.tr('no')),
//                     ],
//                     value: manglik,
//                     onChanged: (v) => setSheetState(() => manglik = v),
//                   ),
//                   const SizedBox(height: 20),
//                   _FilterLabel(text: context.tr('occupation')),
//                   const SizedBox(height: 10),
//                   _Segment(
//                     options: [
//                       ('all', context.tr('filter_all')),
//                       ('government', context.tr('government_job')),
//                       ('business', context.tr('business')),
//                       ('farming', context.tr('farming')),
//                     ],
//                     value: occupation,
//                     onChanged: (v) => setSheetState(() => occupation = v),
//                     scrollable: true,
//                   ),
//                   const SizedBox(height: 20),
//                   _FilterLabel(text: context.tr('sort_by')),
//                   const SizedBox(height: 10),
//                   _Segment(
//                     options: [
//                       ('recent', context.tr('recently_added')),
//                       ('age', context.tr('age')),
//                       ('name', context.tr('name')),
//                     ],
//                     value: sort,
//                     onChanged: (v) => setSheetState(() => sort = v),
//                   ),
//                   const SizedBox(height: 24),
//                   SizedBox(
//                     width: double.infinity,
//                     child: FilledButton(
//                       style: FilledButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(vertical: 16),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(16),
//                         ),
//                       ),
//                       onPressed: () {
//                         setState(() {
//                           _category = category;
//                           _sort = sort;
//                           _manglik = manglik;
//                           _occupationFilter = occupation;
//                         });
//                         Navigator.pop(sheetContext);
//                       },
//                       child: Text(
//                         context.tr('apply_filters'),
//                         style: const TextStyle(
//                           fontWeight: FontWeight.w700,
//                           fontSize: 14,
//                         ),
//                       ),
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
//       color: scheme.primary,
//       child: CustomScrollView(
//         physics: const AlwaysScrollableScrollPhysics(
//           parent: BouncingScrollPhysics(),
//         ),
//         slivers: [
//           // ── Search + chips ────────────────────────────────────────
//           SliverAppBar(
//             pinned: true,
//             floating: false,
//             elevation: 0,
//             scrolledUnderElevation: 0.5,
//             // backgroundColor: scheme.surface,
//             surfaceTintColor: Colors.transparent,
//             toolbarHeight: 70,
//             titleSpacing: 20,
//             title: Row(
//               children: [
//                 Expanded(
//                   child: Container(
//                     height: 44,
//                     decoration: BoxDecoration(
//                       color: scheme.surfaceContainerHighest.withValues(
//                         alpha: .55,
//                       ),
//                       borderRadius: BorderRadius.circular(14),
//                     ),
//                     child: TextField(
//                       controller: _search,
//                       onChanged: (_) => setState(() {}),
//                       style: theme.textTheme.bodyMedium,
//                       decoration: InputDecoration(
//                         hintText: context.tr('profile_search_hint'),
//                         hintStyle: theme.textTheme.bodyMedium?.copyWith(
//                           color: scheme.onSurfaceVariant,
//                         ),
//                         prefixIcon: Icon(
//                           Icons.search_rounded,
//                           size: 20,
//                           color: scheme.onSurfaceVariant,
//                         ),
//                         prefixIconConstraints: const BoxConstraints(
//                           minWidth: 44,
//                           minHeight: 44,
//                         ),
//                         suffixIcon: _search.text.isEmpty
//                             ? null
//                             : IconButton(
//                                 onPressed: () {
//                                   _search.clear();
//                                   setState(() {});
//                                 },
//                                 icon: Icon(
//                                   Icons.close_rounded,
//                                   size: 18,
//                                   color: scheme.onSurfaceVariant,
//                                 ),
//                               ),
//                         border: InputBorder.none,
//                         contentPadding: const EdgeInsets.symmetric(
//                           vertical: 14,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 _FilterButton(count: _activeFilterCount, onTap: _openFilters),
//               ],
//             ),
//           ),
//
//           // ── Category ribbon ──────────────────────────────────────
//           SliverToBoxAdapter(
//             child: SizedBox(
//               height: 44,
//               child: ListView(
//                 scrollDirection: Axis.horizontal,
//                 padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
//                 children: [
//                   _RibbonChip(
//                     label: context.tr('filter_all'),
//                     selected: _category == 'all',
//                     onTap: () => setState(() => _category = 'all'),
//                   ),
//                   for (final code in FamilyCategories.all)
//                     Padding(
//                       padding: const EdgeInsets.only(left: 8),
//                       child: _RibbonChip(
//                         label: code,
//                         selected: _category == code,
//                         onTap: () => setState(() => _category = code),
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           ),
//
//           // ── Body ─────────────────────────────────────────────────
//           FutureBuilder<List<ProfileModel>>(
//             future: _profiles,
//             builder: (context, snapshot) {
//               if (snapshot.connectionState == ConnectionState.waiting) {
//                 return const SliverFillRemaining(
//                   hasScrollBody: false,
//                   child: Center(child: CircularProgressIndicator()),
//                 );
//               }
//               if (snapshot.hasError) {
//                 return SliverFillRemaining(
//                   hasScrollBody: false,
//                   child: _DiscoveryError(onRetry: _refresh),
//                 );
//               }
//               final profiles = _filter(snapshot.data ?? const []);
//               if (profiles.isEmpty) {
//                 return SliverFillRemaining(
//                   hasScrollBody: false,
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
//               final rest = profiles.skip(1).toList();
//
//               return SliverMainAxisGroup(
//                 slivers: [
//                   // Editorial header
//                   SliverToBoxAdapter(
//                     child: Padding(
//                       padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
//                       child: const SoftEntrance(
//                         child: EditorialHeader(
//                           eyebrow: 'Your discovery',
//                           title: 'Find a meaningful match',
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SliverToBoxAdapter(child: SizedBox(height: 16)),
//
//                   // Featured profile — full bleed card
//                   SliverToBoxAdapter(
//                     child: Padding(
//                       padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
//                       child: SoftEntrance(
//                         child: _FeaturedCard(
//                           profile: featured,
//                           age: _age(featured.birthDate),
//                           sent: _sent.contains(featured.id),
//                           onOpen: () =>
//                               context.push('/profile-detail/${featured.id}'),
//                           onInterest: () => _sendInterest(context, featured),
//                         ),
//                       ),
//                     ),
//                   ),
//
//                   // Grid of remaining
//                   SliverPadding(
//                     padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
//                     sliver: SliverLayoutBuilder(
//                       builder: (context, constraints) {
//                         final columns = (constraints.crossAxisExtent / 180)
//                             .floor()
//                             .clamp(2, 6)
//                             .toInt();
//                         return SliverGrid(
//                           gridDelegate:
//                               SliverGridDelegateWithFixedCrossAxisCount(
//                                 crossAxisCount: columns,
//                                 mainAxisSpacing: 14,
//                                 crossAxisSpacing: 14,
//                                 childAspectRatio: .68,
//                               ),
//                           delegate: SliverChildBuilderDelegate((
//                             context,
//                             index,
//                           ) {
//                             final p = rest[index];
//                             return SoftEntrance(
//                               delay: Duration(
//                                 milliseconds: (index * 40).clamp(0, 320),
//                               ),
//                               child: _GridCard(
//                                 profile: p,
//                                 age: _age(p.birthDate),
//                                 sent: _sent.contains(p.id),
//                                 onOpen: () =>
//                                     context.push('/profile-detail/${p.id}'),
//                                 onInterest: () => _sendInterest(context, p),
//                               ),
//                             );
//                           }, childCount: rest.length),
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
//
//   Future<void> _sendInterest(BuildContext context, ProfileModel profile) async {
//     if (_sent.contains(profile.id)) return;
//     HapticFeedback.mediumImpact();
//     final messenger = ScaffoldMessenger.of(context);
//     final sentText = context.tr('interest_sent');
//     final failedText = context.tr('profile_action_failed');
//     final repo = context.read<MatchRepository>();
//     try {
//       await repo.sendInterest(profile.id);
//       if (!mounted) return;
//       setState(() => _sent.add(profile.id));
//       messenger.showSnackBar(
//         SnackBar(content: Text(sentText), behavior: SnackBarBehavior.floating),
//       );
//     } catch (_) {
//       if (!mounted) return;
//       messenger.showSnackBar(
//         SnackBar(
//           content: Text(failedText),
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//     }
//   }
// }
//
// /* ================================================================== */
// /*  Filter button — count badge                                       */
// /* ================================================================== */
//
// class _FilterButton extends StatelessWidget {
//   const _FilterButton({required this.count, required this.onTap});
//   final int count;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     final has = count > 0;
//
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: 44,
//         height: 44,
//         decoration: BoxDecoration(
//           color: has ? colors.primary : colors.surfaceContainerHighest,
//           borderRadius: BorderRadius.circular(14),
//         ),
//         child: Stack(
//           alignment: Alignment.center,
//           children: [
//             Icon(
//               Icons.tune_rounded,
//               size: 20,
//               color: has ? colors.onPrimary : colors.onSurfaceVariant,
//             ),
//             if (has)
//               Positioned(
//                 top: 6,
//                 right: 6,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 4,
//                     vertical: 1,
//                   ),
//                   constraints: const BoxConstraints(
//                     minWidth: 14,
//                     minHeight: 14,
//                   ),
//                   decoration: BoxDecoration(
//                     color: colors.onPrimary,
//                     borderRadius: BorderRadius.circular(7),
//                   ),
//                   alignment: Alignment.center,
//                   child: Text(
//                     '$count',
//                     style: TextStyle(
//                       fontSize: 9,
//                       fontWeight: FontWeight.w800,
//                       color: colors.primary,
//                     ),
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// /* ================================================================== */
// /*  Ribbon chip                                                       */
// /* ================================================================== */
//
// class _RibbonChip extends StatelessWidget {
//   const _RibbonChip({
//     required this.label,
//     required this.selected,
//     required this.onTap,
//   });
//   final String label;
//   final bool selected;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//
//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//         decoration: BoxDecoration(
//           color: selected ? colors.primary : Colors.transparent,
//           borderRadius: BorderRadius.circular(999),
//           border: Border.all(
//             color: selected
//                 ? colors.primary
//                 : colors.outlineVariant.withValues(alpha: .7),
//           ),
//         ),
//         alignment: Alignment.center,
//         child: Text(
//           label,
//           style: theme.textTheme.labelMedium?.copyWith(
//             color: selected ? colors.onPrimary : colors.onSurfaceVariant,
//             fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
//             letterSpacing: .1,
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// /* ================================================================== */
// /*  Featured card — large, editorial                                  */
// /* ================================================================== */
//
// class _FeaturedCard extends StatelessWidget {
//   const _FeaturedCard({
//     required this.profile,
//     required this.age,
//     required this.sent,
//     required this.onOpen,
//     required this.onInterest,
//   });
//
//   final ProfileModel profile;
//   final int age;
//   final bool sent;
//   final VoidCallback onOpen;
//   final VoidCallback onInterest;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//     final location = profile.city?.trim().isNotEmpty == true
//         ? profile.city!.trim()
//         : profile.village;
//
//     return GestureDetector(
//       onTap: onOpen,
//       child: AspectRatio(
//         aspectRatio: 4 / 5,
//         child: Container(
//           decoration: BoxDecoration(borderRadius: BorderRadius.circular(28)),
//           clipBehavior: Clip.antiAlias,
//           child: Stack(
//             fit: StackFit.expand,
//             children: [
//               Hero(
//                 tag: 'profile-${profile.id}',
//                 child: ProfilePortrait(
//                   profileId: profile.id,
//                   name: profile.name,
//                   gender: profile.gender,
//                   width: double.infinity,
//                   height: double.infinity,
//                   borderRadius: 0,
//                 ),
//               ),
//               // Gradient scrim
//               DecoratedBox(
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topCenter,
//                     end: Alignment.bottomCenter,
//                     colors: [
//                       Colors.transparent,
//                       colors.surface.withValues(alpha: .1),
//                       colors.surface.withValues(alpha: .85),
//                       colors.surface,
//                     ],
//                     stops: const [0, .7, .8, 1],
//                   ),
//                 ),
//               ),
//               // Top-left badge + top-right favorite
//               Positioned(
//                 top: 14,
//                 left: 14,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 10,
//                     vertical: 5,
//                   ),
//                   decoration: BoxDecoration(
//                     color: colors.primary,
//                     borderRadius: BorderRadius.circular(999),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(
//                         Icons.auto_awesome_rounded,
//                         size: 11,
//                         color: colors.onPrimary,
//                       ),
//                       const SizedBox(width: 5),
//                       Text(
//                         context.tr('representative_photo'),
//                         style: TextStyle(
//                           color: colors.onPrimary,
//                           fontSize: 9,
//                           fontWeight: FontWeight.w800,
//                           letterSpacing: .3,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               Positioned(
//                 top: 10,
//                 right: 10,
//                 child: _CircleButton(
//                   icon: sent
//                       ? Icons.favorite_rounded
//                       : Icons.favorite_border_rounded,
//                   active: sent,
//                   onTap: sent ? null : onInterest,
//                 ),
//               ),
//               // Bottom info
//               Positioned(
//                 left: 20,
//                 right: 20,
//                 bottom: 20,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 8,
//                             vertical: 3,
//                           ),
//                           decoration: BoxDecoration(
//                             color: colors.primary.withValues(alpha: .12),
//                             borderRadius: BorderRadius.circular(6),
//                           ),
//                           child: Text(
//                             context.tr('featured'),
//                             style: theme.textTheme.labelSmall?.copyWith(
//                               color: colors.primary,
//                               fontWeight: FontWeight.w800,
//                               letterSpacing: 1.4,
//                               fontSize: 9,
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         if (profile.registrationCode != null)
//                           Text(
//                             profile.registrationCode!,
//                             style: theme.textTheme.labelSmall?.copyWith(
//                               color: colors.onSurfaceVariant,
//                               letterSpacing: .4,
//                             ),
//                           ),
//                       ],
//                     ),
//                     const SizedBox(height: 10),
//                     Text(
//                       profile.name,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: theme.textTheme.headlineMedium?.copyWith(
//                         color: colors.onSurface,
//                         fontWeight: FontWeight.w800,
//                         letterSpacing: -1.0,
//                         height: 1.05,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Row(
//                       children: [
//                         _MetaChip(
//                           icon: Icons.cake_outlined,
//                           text: '$age ${context.tr('years')}',
//                         ),
//                         const SizedBox(width: 8),
//                         Expanded(
//                           child: _MetaChip(
//                             icon: Icons.location_on_outlined,
//                             text: location,
//                           ),
//                         ),
//                       ],
//                     ),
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
// /* ================================================================== */
// /*  Grid card — compact, elegant                                      */
// /* ================================================================== */
//
// class _GridCard extends StatelessWidget {
//   const _GridCard({
//     required this.profile,
//     required this.age,
//     required this.sent,
//     required this.onOpen,
//     required this.onInterest,
//   });
//
//   final ProfileModel profile;
//   final int age;
//   final bool sent;
//   final VoidCallback onOpen;
//   final VoidCallback onInterest;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//     final location = profile.city?.trim().isNotEmpty == true
//         ? profile.city!.trim()
//         : profile.village;
//
//     return GestureDetector(
//       onTap: onOpen,
//       child: Container(
//         decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
//         clipBehavior: Clip.antiAlias,
//         child: Stack(
//           fit: StackFit.expand,
//           children: [
//             Hero(
//               tag: 'profile-${profile.id}',
//               child: ProfilePortrait(
//                 profileId: profile.id,
//                 name: profile.name,
//                 gender: profile.gender,
//                 width: double.infinity,
//                 height: double.infinity,
//                 borderRadius: 0,
//               ),
//             ),
//             DecoratedBox(
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [
//                     Colors.transparent,
//                     colors.surface.withValues(alpha: .85),
//                     colors.surface,
//                   ],
//                   stops: const [.4, .8, 1],
//                 ),
//               ),
//             ),
//             Positioned(
//               top: 8,
//               right: 8,
//               child: _CircleButton(
//                 icon: sent
//                     ? Icons.favorite_rounded
//                     : Icons.favorite_border_rounded,
//                 active: sent,
//                 onTap: sent ? null : onInterest,
//                 size: 34,
//               ),
//             ),
//             Positioned(
//               left: 12,
//               right: 12,
//               bottom: 12,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(
//                     profile.name,
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style: theme.textTheme.titleSmall?.copyWith(
//                       color: colors.onSurface,
//                       fontWeight: FontWeight.w800,
//                       letterSpacing: -.3,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Row(
//                     children: [
//                       Icon(
//                         Icons.location_on_outlined,
//                         size: 11,
//                         color: colors.onSurfaceVariant,
//                       ),
//                       const SizedBox(width: 3),
//                       Expanded(
//                         child: Text(
//                           location,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                           style: theme.textTheme.labelSmall?.copyWith(
//                             color: colors.onSurfaceVariant,
//                           ),
//                         ),
//                       ),
//                       Text(
//                         '$age',
//                         style: theme.textTheme.labelSmall?.copyWith(
//                           color: colors.onSurfaceVariant,
//                           fontWeight: FontWeight.w800,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// /* ================================================================== */
// /*  Circle button overlay                                             */
// /* ================================================================== */
//
// class _CircleButton extends StatelessWidget {
//   const _CircleButton({
//     required this.icon,
//     required this.active,
//     required this.onTap,
//     this.size = 40,
//   });
//
//   final IconData icon;
//   final bool active;
//   final VoidCallback? onTap;
//   final double size;
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     return Material(
//       color: active ? colors.primary : colors.surface.withValues(alpha: .85),
//       shape: const CircleBorder(),
//       child: InkWell(
//         customBorder: const CircleBorder(),
//         onTap: onTap,
//         child: SizedBox(
//           width: size,
//           height: size,
//           child: Icon(
//             icon,
//             size: size * .45,
//             color: active ? colors.onPrimary : colors.onSurface,
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// /* ================================================================== */
// /*  Meta chip                                                         */
// /* ================================================================== */
//
// class _MetaChip extends StatelessWidget {
//   const _MetaChip({required this.icon, required this.text});
//   final IconData icon;
//   final String text;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//       decoration: BoxDecoration(
//         color: colors.surfaceContainerHighest.withValues(alpha: .55),
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 12, color: colors.onSurfaceVariant),
//           const SizedBox(width: 5),
//           Flexible(
//             child: Text(
//               text,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               style: theme.textTheme.labelSmall?.copyWith(
//                 color: colors.onSurfaceVariant,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// /* ================================================================== */
// /*  Filter sheet helpers                                              */
// /* ================================================================== */
//
// class _FilterLabel extends StatelessWidget {
//   const _FilterLabel({required this.text});
//   final String text;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//     return Text(
//       text,
//       style: theme.textTheme.labelLarge?.copyWith(
//         color: colors.onSurfaceVariant,
//         fontWeight: FontWeight.w800,
//         letterSpacing: .8,
//       ),
//     );
//   }
// }
//
// class _Pill extends StatelessWidget {
//   const _Pill({
//     required this.label,
//     required this.selected,
//     required this.onTap,
//   });
//   final String label;
//   final bool selected;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 180),
//         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
//         decoration: BoxDecoration(
//           color: selected ? colors.primary : colors.surfaceContainerHighest,
//           borderRadius: BorderRadius.circular(999),
//         ),
//         child: Text(
//           label,
//           style: theme.textTheme.labelMedium?.copyWith(
//             color: selected ? colors.onPrimary : colors.onSurfaceVariant,
//             fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _Segment extends StatelessWidget {
//   const _Segment({
//     required this.options,
//     required this.value,
//     required this.onChanged,
//     this.scrollable = false,
//   });
//
//   final List<(String, String)> options;
//   final String value;
//   final ValueChanged<String> onChanged;
//   final bool scrollable;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//
//     if (scrollable) {
//       return SizedBox(
//         height: 42,
//         child: ListView.separated(
//           scrollDirection: Axis.horizontal,
//           itemCount: options.length,
//           separatorBuilder: (_, _) => const SizedBox(width: 6),
//           itemBuilder: (context, i) {
//             final (key, label) = options[i];
//             final selected = key == value;
//             return GestureDetector(
//               onTap: () => onChanged(key),
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 180),
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 14,
//                   vertical: 9,
//                 ),
//                 decoration: BoxDecoration(
//                   color: selected
//                       ? colors.primary
//                       : colors.surfaceContainerHighest,
//                   borderRadius: BorderRadius.circular(999),
//                 ),
//                 alignment: Alignment.center,
//                 child: Text(
//                   label,
//                   style: theme.textTheme.labelMedium?.copyWith(
//                     color: selected
//                         ? colors.onPrimary
//                         : colors.onSurfaceVariant,
//                     fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//       );
//     }
//
//     return Container(
//       padding: const EdgeInsets.all(4),
//       decoration: BoxDecoration(
//         color: colors.surfaceContainerHighest.withValues(alpha: .55),
//         borderRadius: BorderRadius.circular(14),
//       ),
//       child: Row(
//         children: options.map((option) {
//           final (key, label) = option;
//           final selected = key == value;
//           return Expanded(
//             child: GestureDetector(
//               behavior: HitTestBehavior.opaque,
//               onTap: () => onChanged(key),
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 200),
//                 padding: const EdgeInsets.symmetric(vertical: 9),
//                 decoration: BoxDecoration(
//                   color: selected ? colors.surface : Colors.transparent,
//                   borderRadius: BorderRadius.circular(10),
//                   boxShadow: selected
//                       ? [
//                           BoxShadow(
//                             color: colors.shadow.withValues(alpha: .06),
//                             blurRadius: 6,
//                             offset: const Offset(0, 2),
//                           ),
//                         ]
//                       : null,
//                 ),
//                 alignment: Alignment.center,
//                 child: Text(
//                   label,
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: theme.textTheme.labelMedium?.copyWith(
//                     color: selected
//                         ? colors.onSurface
//                         : colors.onSurfaceVariant,
//                     fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
//                   ),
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
// /* ================================================================== */
// /*  Empty & error                                                     */
// /* ================================================================== */
//
// class _DiscoveryEmpty extends StatelessWidget {
//   const _DiscoveryEmpty({required this.hasFilters, required this.onClear});
//   final bool hasFilters;
//   final VoidCallback onClear;
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(32),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               width: 72,
//               height: 72,
//               decoration: BoxDecoration(
//                 color: colors.primary.withValues(alpha: .08),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.groups_outlined,
//                 size: 28,
//                 color: colors.primary,
//               ),
//             ),
//             const SizedBox(height: 16),
//             Text(
//               context.tr(
//                 hasFilters ? 'no_filtered_profiles' : 'profiles_unavailable',
//               ),
//               style: Theme.of(
//                 context,
//               ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 6),
//             Text(
//               context.tr(
//                 hasFilters ? 'change_filters_hint' : 'new_matches_here',
//               ),
//               textAlign: TextAlign.center,
//               style: Theme.of(
//                 context,
//               ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
//             ),
//             if (hasFilters) ...[
//               const SizedBox(height: 20),
//               OutlinedButton(
//                 onPressed: onClear,
//                 style: OutlinedButton.styleFrom(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 24,
//                     vertical: 12,
//                   ),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 child: Text(context.tr('clear_filters')),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _DiscoveryError extends StatelessWidget {
//   const _DiscoveryError({required this.onRetry});
//   final Future<void> Function() onRetry;
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     return Center(
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             width: 72,
//             height: 72,
//             decoration: BoxDecoration(
//               color: colors.primary.withValues(alpha: .08),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               Icons.cloud_off_outlined,
//               size: 28,
//               color: colors.primary,
//             ),
//           ),
//           const SizedBox(height: 16),
//           Text(
//             context.tr('profiles_load_failed'),
//             style: Theme.of(
//               context,
//             ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
//           ),
//           const SizedBox(height: 16),
//           OutlinedButton(
//             onPressed: onRetry,
//             style: OutlinedButton.styleFrom(
//               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//             ),
//             child: Text(context.tr('try_again')),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/business/matching_rules.dart';
import '../../../core/constants/family_categories.dart';
import '../../../core/widgets/premium_ui.dart';
import '../../../core/widgets/profile_portrait.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/domain/profile_models.dart';
import '../data/profile_repository.dart';

enum _DiscoveryLayout { deck, list }

class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  final Set<String> _sent = {};
  final TextEditingController _search = TextEditingController();
  late final PageController _deckController;

  String _category = 'all';
  String _sort = 'recent';
  String _manglik = 'all';
  String _village = '';
  String _occupationFilter = 'all';
  _DiscoveryLayout _layout = _DiscoveryLayout.deck;

  double _currentPage = 0.0;
  late Future<List<ProfileModel>> _profiles;

  @override
  void initState() {
    super.initState();
    _deckController = PageController(viewportFraction: 0.85)
      ..addListener(() {
        if (_deckController.hasClients) {
          setState(() => _currentPage = _deckController.page ?? 0.0);
        }
      });
    _profiles = _loadEligibleProfiles();
  }

  @override
  void dispose() {
    _search.dispose();
    _deckController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final future = _loadEligibleProfiles();
    setState(() {
      _profiles = future;
      _currentPage = 0.0;
    });
    if (_deckController.hasClients) {
      _deckController.jumpToPage(0);
    }
    await future;
  }

  Future<List<ProfileModel>> _loadEligibleProfiles() async {
    final matchRepository = context.read<MatchRepository>();
    final profileRepository = context.read<ProfileRepository>();
    final candidates = await matchRepository.getMatches();
    final viewer = await profileRepository.getProfile();
    final blockedIds = await profileRepository.getBlocklist();

    return MatchingRules.eligibleCandidates(
      candidates: candidates,
      selfProfileId: viewer.id,
      blockedProfileIds: blockedIds,
      profileId: (profile) => profile.id,
      isHidden: (profile) => profile.hidden,
      relationshipCompleted: (profile) => profile.relationshipCompleted,
    );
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

  void _resetFilters() {
    setState(() {
      _category = 'all';
      _manglik = 'all';
      _occupationFilter = 'all';
      _village = '';
      _sort = 'recent';
      _search.clear();
    });
  }

  void _openFilters() {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (sheetContext) {
        String category = _category;
        String sort = _sort;
        String manglik = _manglik;
        String occupation = _occupationFilter;

        return StatefulBuilder(
          builder: (context, setSheetState) {
            final theme = Theme.of(context);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                0,
                24,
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
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.6,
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
                  const SizedBox(height: 16),
                  _SectionHeading(text: context.tr('registration_category')),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _FilterPill(
                        label: context.tr('filter_all'),
                        selected: category == 'all',
                        onTap: () => setSheetState(() => category = 'all'),
                      ),
                      for (final code in FamilyCategories.all)
                        _FilterPill(
                          label: '$code · ${FamilyCategories.labels[code]}',
                          selected: category == code,
                          onTap: () => setSheetState(() => category = code),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _SectionHeading(text: context.tr('manglik')),
                  const SizedBox(height: 10),
                  _SlidingSegment(
                    options: [
                      ('all', context.tr('filter_all')),
                      ('yes', context.tr('yes')),
                      ('no', context.tr('no')),
                    ],
                    value: manglik,
                    onChanged: (v) => setSheetState(() => manglik = v),
                  ),
                  const SizedBox(height: 22),
                  _SectionHeading(text: context.tr('occupation')),
                  const SizedBox(height: 10),
                  _SlidingSegment(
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
                  const SizedBox(height: 22),
                  _SectionHeading(text: context.tr('sort_by')),
                  const SizedBox(height: 10),
                  _SlidingSegment(
                    options: [
                      ('recent', context.tr('recently_added')),
                      ('age', context.tr('age')),
                      ('name', context.tr('name')),
                    ],
                    value: sort,
                    onChanged: (v) => setSheetState(() => sort = v),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: () {
                        HapticFeedback.mediumImpact();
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
                          fontSize: 15,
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

  Future<void> _sendInterest(BuildContext context, ProfileModel profile) async {
    if (_sent.contains(profile.id)) return;
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    final sentText = context.tr('interest_sent');
    final failedText = context.tr('profile_action_failed');
    final repo = context.read<MatchRepository>();
    try {
      await repo.sendInterest(profile.id);
      if (!mounted) return;
      setState(() => _sent.add(profile.id));
      messenger.showSnackBar(
        SnackBar(
          content: Text(sentText),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(failedText),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── Minimalist Floating Top Bar ──────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest.withValues(
                          alpha: 0.45,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: colors.outlineVariant.withValues(alpha: 0.3),
                        ),
                      ),
                      child: TextField(
                        controller: _search,
                        onChanged: (_) => setState(() {}),
                        style: theme.textTheme.bodyMedium,
                        decoration: InputDecoration(
                          hintText: context.tr('profile_search_hint'),
                          hintStyle: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: colors.onSurfaceVariant,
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
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _LayoutModeSwitch(
                    mode: _layout,
                    onChanged: (next) {
                      HapticFeedback.selectionClick();
                      setState(() => _layout = next);
                    },
                  ),
                  const SizedBox(width: 8),
                  _FilterTrigger(
                    count: _activeFilterCount,
                    onTap: _openFilters,
                  ),
                ],
              ),
            ),

            // ── Category Pills ──────────────────────────────────────
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _CategoryTab(
                    label: context.tr('filter_all'),
                    selected: _category == 'all',
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _category = 'all');
                    },
                  ),
                  for (final code in FamilyCategories.all)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: _CategoryTab(
                        label: code,
                        selected: _category == code,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _category = code);
                        },
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Main Content Stage ──────────────────────────────────
            Expanded(
              child: FutureBuilder<List<ProfileModel>>(
                future: _profiles,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: colors.primary,
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return _StateFeedback(
                      icon: Icons.cloud_off_rounded,
                      title: context.tr('profiles_load_failed'),
                      actionLabel: context.tr('try_again'),
                      onAction: _refresh,
                    );
                  }

                  final profiles = _filter(snapshot.data ?? const []);
                  if (profiles.isEmpty) {
                    final hasFilters =
                        _activeFilterCount > 0 || _search.text.isNotEmpty;
                    return _StateFeedback(
                      icon: Icons.explore_off_rounded,
                      title: context.tr(
                        hasFilters
                            ? 'no_filtered_profiles'
                            : 'profiles_unavailable',
                      ),
                      subtitle: context.tr(
                        hasFilters ? 'change_filters_hint' : 'new_matches_here',
                      ),
                      actionLabel: hasFilters
                          ? context.tr('clear_filters')
                          : null,
                      onAction: hasFilters ? _resetFilters : null,
                    );
                  }

                  return AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: _layout == _DiscoveryLayout.deck
                        ? _SpotlightDeckView(
                      key: const ValueKey('deck'),
                      controller: _deckController,
                      currentPage: _currentPage,
                      profiles: profiles,
                      sentIds: _sent,
                      ageResolver: _age,
                      onRefresh: _refresh,
                      onOpen: (p) =>
                          context.push('/profile-detail/${p.id}'),
                      onInterest: (p) => _sendInterest(context, p),
                    )
                        : _EditorialListView(
                      key: const ValueKey('list'),
                      profiles: profiles,
                      sentIds: _sent,
                      ageResolver: _age,
                      onRefresh: _refresh,
                      onOpen: (p) =>
                          context.push('/profile-detail/${p.id}'),
                      onInterest: (p) => _sendInterest(context, p),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ================================================================== */
/*  1. Spotlight Deck View (Interactive Carousel with Scale Physics)   */
/* ================================================================== */

class _SpotlightDeckView extends StatelessWidget {
  const _SpotlightDeckView({
    super.key,
    required this.controller,
    required this.currentPage,
    required this.profiles,
    required this.sentIds,
    required this.ageResolver,
    required this.onRefresh,
    required this.onOpen,
    required this.onInterest,
  });

  final PageController controller;
  final double currentPage;
  final List<ProfileModel> profiles;
  final Set<String> sentIds;
  final int Function(DateTime) ageResolver;
  final Future<void> Function() onRefresh;
  final ValueChanged<ProfileModel> onOpen;
  final ValueChanged<ProfileModel> onInterest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final activeIndex = currentPage.round().clamp(0, profiles.length - 1);

    return Column(
      children: [
        // Subtle counter & refresh header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Text(
                '${activeIndex + 1} / ${profiles.length}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onRefresh,
                icon: Icon(
                  Icons.refresh_rounded,
                  size: 18,
                  color: colors.onSurfaceVariant,
                ),
                tooltip: context.tr('try_again'),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),

        // Perspective Deck
        Expanded(
          child: PageView.builder(
            controller: controller,
            physics: const BouncingScrollPhysics(),
            itemCount: profiles.length,
            itemBuilder: (context, index) {
              final profile = profiles[index];
              final delta = (index - currentPage).abs();
              final scale = (1.0 - (delta * 0.07)).clamp(0.88, 1.0);
              final opacity = (1.0 - (delta * 0.35)).clamp(0.55, 1.0);

              return Transform.scale(
                scale: scale,
                child: Opacity(
                  opacity: opacity,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 24),
                    child: _SpotlightCard(
                      profile: profile,
                      age: ageResolver(profile.birthDate),
                      sent: sentIds.contains(profile.id),
                      onOpen: () => onOpen(profile),
                      onInterest: () => onInterest(profile),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SpotlightCard extends StatelessWidget {
  const _SpotlightCard({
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
          borderRadius: BorderRadius.circular(32),
          color: colors.surfaceContainerLow,
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(alpha: 0.08),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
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

            // Smooth atmospheric gradient
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.15),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.65),
                    Colors.black.withValues(alpha: 0.92),
                  ],
                  stops: const [0.0, 0.45, 0.78, 1.0],
                ),
              ),
            ),

            // Top Glass Badge
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Text(
                          profile.category.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (profile.registrationCode != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        profile.registrationCode!,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Bottom Typography & Tactile Action Dock
            Positioned(
              left: 22,
              right: 22,
              bottom: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Text(
                          profile.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$age',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          [
                            location,
                            if (profile.occupation?.isNotEmpty == true)
                              profile.occupation!,
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Action Dock
                  Row(
                    children: [
                      Expanded(
                        child: _SpringInterestButton(
                          sent: sent,
                          label: sent
                              ? context.tr('interest_sent')
                              : context.tr('send_interest'),
                          onTap: sent ? null : onInterest,
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: onOpen,
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                          ),
                          child: const Icon(
                            Icons.north_east_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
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
/*  2. Editorial List View (Clean Scannable Cards)                     */
/* ================================================================== */

class _EditorialListView extends StatelessWidget {
  const _EditorialListView({
    super.key,
    required this.profiles,
    required this.sentIds,
    required this.ageResolver,
    required this.onRefresh,
    required this.onOpen,
    required this.onInterest,
  });

  final List<ProfileModel> profiles;
  final Set<String> sentIds;
  final int Function(DateTime) ageResolver;
  final Future<void> Function() onRefresh;
  final ValueChanged<ProfileModel> onOpen;
  final ValueChanged<ProfileModel> onInterest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return RefreshIndicator(
      onRefresh: onRefresh,
      color: colors.primary,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 100),
        itemCount: profiles.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final p = profiles[index];
          final sent = sentIds.contains(p.id);
          final age = ageResolver(p.birthDate);
          final location = p.city?.trim().isNotEmpty == true
              ? p.city!.trim()
              : p.village;

          return SoftEntrance(
            delay: Duration(milliseconds: (index * 35).clamp(0, 280)),
            child: InkWell(
              onTap: () => onOpen(p),
              borderRadius: BorderRadius.circular(22),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: colors.outlineVariant.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        width: 74,
                        height: 86,
                        child: ProfilePortrait(
                          profileId: p.id,
                          name: p.name,
                          gender: p.gender,
                          width: 74,
                          height: 86,
                          borderRadius: 0,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  p.category,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                              if (p.registrationCode != null) ...[
                                const SizedBox(width: 6),
                                Text(
                                  p.registrationCode!,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${p.name}, $age',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            [
                              location,
                              if (p.occupation?.isNotEmpty == true)
                                p.occupation!,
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
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      onPressed: sent ? null : () => onInterest(p),
                      style: IconButton.styleFrom(
                        backgroundColor: sent
                            ? colors.primary
                            : colors.primary.withValues(alpha: 0.12),
                        foregroundColor: sent
                            ? colors.onPrimary
                            : colors.primary,
                      ),
                      icon: Icon(
                        sent
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/* ================================================================== */
/*  Interactive Micro-Components                                      */
/* ================================================================== */

class _SpringInterestButton extends StatefulWidget {
  const _SpringInterestButton({
    required this.sent,
    required this.label,
    required this.onTap,
  });

  final bool sent;
  final String label;
  final VoidCallback? onTap;

  @override
  State<_SpringInterestButton> createState() => _SpringInterestButtonState();
}

class _SpringInterestButtonState extends State<_SpringInterestButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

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
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          height: 50,
          decoration: BoxDecoration(
            color: widget.sent ? colors.secondaryContainer : colors.primary,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.sent
                    ? Icons.check_circle_rounded
                    : Icons.favorite_rounded,
                size: 18,
                color: widget.sent
                    ? colors.onSecondaryContainer
                    : colors.onPrimary,
              ),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: TextStyle(
                  color: widget.sent
                      ? colors.onSecondaryContainer
                      : colors.onPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LayoutModeSwitch extends StatelessWidget {
  const _LayoutModeSwitch({required this.mode, required this.onChanged});

  final _DiscoveryLayout mode;
  final ValueChanged<_DiscoveryLayout> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDeck = mode == _DiscoveryLayout.deck;

    return GestureDetector(
      onTap: () =>
          onChanged(isDeck ? _DiscoveryLayout.list : _DiscoveryLayout.deck),
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: Icon(
            isDeck ? Icons.view_agenda_outlined : Icons.style_outlined,
            key: ValueKey(mode),
            size: 20,
            color: colors.onSurface,
          ),
        ),
      ),
    );
  }
}

class _FilterTrigger extends StatelessWidget {
  const _FilterTrigger({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final active = count > 0;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: active
              ? colors.primary
              : colors.surfaceContainerHighest.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active
                ? colors.primary
                : colors.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.tune_rounded,
              size: 20,
              color: active ? colors.onPrimary : colors.onSurface,
            ),
            if (active)
              Positioned(
                top: 7,
                right: 7,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: colors.onPrimary,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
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

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({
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
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? colors.onSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? colors.onSurface
                : colors.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: selected ? colors.surface : colors.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/* ================================================================== */
/*  Filter Sheet & Feedback Helpers                                   */
/* ================================================================== */

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text.toUpperCase(),
      style: theme.textTheme.labelSmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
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

class _SlidingSegment extends StatelessWidget {
  const _SlidingSegment({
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
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: options.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, i) {
            final (key, label) = options[i];
            final selected = key == value;
            return _FilterPill(
              label: label,
              selected: selected,
              onTap: () => onChanged(key),
            );
          },
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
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
                      color: colors.shadow.withValues(alpha: 0.06),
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

class _StateFeedback extends StatelessWidget {
  const _StateFeedback({
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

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
                color: colors.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 30, color: colors.primary),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 22),
              FilledButton.tonal(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}