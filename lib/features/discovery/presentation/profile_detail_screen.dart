// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';
//
// import '../../../app/localization/localization_extension.dart';
// import '../../../core/business/matching_rules.dart';
// import '../../../core/widgets/profile_portrait.dart';
// import '../../profile/domain/profile_models.dart';
// import '../../profile/data/profile_repository.dart';
// import '../data/profile_repository.dart';
//
// class ProfileDetailScreen extends StatefulWidget {
//   const ProfileDetailScreen({
//     super.key,
//     required this.profileId,
//     this.initialProfile,
//   });
//   final String profileId;
//   final ProfileModel? initialProfile;
//
//   @override
//   State<ProfileDetailScreen> createState() => _ProfileDetailScreenState();
// }
//
// class _ProfileDetailScreenState extends State<ProfileDetailScreen> {
//   late Future<ProfileModel?> _profile;
//   bool _interestSent = false;
//   bool _blocked = false;
//   bool _sendingInterest = false;
//   bool _updatingBlocklist = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _profile = _loadProfile();
//   }
//
//   Future<ProfileModel?> _loadProfile() async {
//     final matchRepository = context.read<MatchRepository>();
//     final profileRepository = context.read<ProfileRepository>();
//     final candidate =
//         widget.initialProfile ??
//         await matchRepository.getProfileDetail(widget.profileId);
//     if (candidate == null) return null;
//
//     final viewer = await profileRepository.getProfile();
//     final blockedIds = await profileRepository.getBlocklist();
//     final visible = MatchingRules.eligibleCandidates(
//       candidates: [candidate],
//       selfProfileId: viewer.id,
//       blockedProfileIds: blockedIds,
//       profileId: (profile) => profile.id,
//       isHidden: (profile) => profile.hidden,
//       relationshipCompleted: (profile) => profile.relationshipCompleted,
//     );
//     return visible.isEmpty ? null : visible.single;
//   }
//
//   int _age(DateTime birthDate) {
//     final now = DateTime.now();
//     var value = now.year - birthDate.year;
//     if (now.month < birthDate.month ||
//         (now.month == birthDate.month && now.day < birthDate.day)) {
//       value--;
//     }
//     return value;
//   }
//
//   Future<void> _sendInterest(ProfileModel p) async {
//     if (_interestSent || _sendingInterest) return;
//     setState(() => _sendingInterest = true);
//     final messenger = ScaffoldMessenger.of(context);
//     final ok = context.tr('interest_request_sent');
//     final fail = context.tr('profile_action_failed');
//     try {
//       await context.read<MatchRepository>().sendInterest(p.id);
//       if (!mounted) return;
//       setState(() => _interestSent = true);
//       messenger.showSnackBar(SnackBar(content: Text(ok)));
//     } catch (_) {
//       if (!mounted) return;
//       messenger.showSnackBar(SnackBar(content: Text(fail)));
//     } finally {
//       if (mounted) setState(() => _sendingInterest = false);
//     }
//   }
//
//   Future<void> _block(ProfileModel p) async {
//     if (_blocked || _updatingBlocklist) return;
//     setState(() => _updatingBlocklist = true);
//     final messenger = ScaffoldMessenger.of(context);
//     final ok = context.tr('profile_blocked');
//     final fail = context.tr('profile_action_failed');
//     try {
//       final repo = context.read<ProfileRepository>();
//       final ids = await repo.getBlocklist();
//       await repo.updateBlocklist({...ids, p.id}.toList());
//       if (!mounted) return;
//       setState(() => _blocked = true);
//       messenger.showSnackBar(SnackBar(content: Text(ok)));
//     } catch (_) {
//       if (!mounted) return;
//       messenger.showSnackBar(SnackBar(content: Text(fail)));
//     } finally {
//       if (mounted) setState(() => _updatingBlocklist = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//
//     return FutureBuilder<ProfileModel?>(
//       future: _profile,
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return Scaffold(
//             body: Center(
//               child: SizedBox(
//                 width: 22,
//                 height: 22,
//                 child: CircularProgressIndicator(
//                   strokeWidth: 2,
//                   color: colors.primary,
//                 ),
//               ),
//             ),
//           );
//         }
//         if (snapshot.hasError) {
//           return Scaffold(
//             body: _ErrorView(
//               message: context.tr('profile_load_failed'),
//               onRetry: () => setState(() => _profile = _loadProfile()),
//             ),
//           );
//         }
//         final p = snapshot.data;
//         if (p == null) {
//           return Scaffold(
//             body: Center(child: Text(context.tr('profile_not_found'))),
//           );
//         }
//         final age = _age(p.birthDate);
//
//         return Scaffold(
//           body: CustomScrollView(
//             physics: const BouncingScrollPhysics(),
//             slivers: [
//               _HeroSliver(
//                 profile: p,
//                 age: age,
//                 onImageTap: () => _openFullScreenImage(p),
//               ),
//               SliverPadding(
//                 padding: const EdgeInsets.fromLTRB(20, 20, 20, 130),
//                 sliver: SliverList(
//                   delegate: SliverChildListDelegate([
//                     _Entrance(delay: 0, child: _StatusRow(profile: p)),
//                     const SizedBox(height: 22),
//                     _Entrance(
//                       delay: 60,
//                       child: _FactsGrid(profile: p, age: age),
//                     ),
//                     const SizedBox(height: 24),
//                     _Entrance(
//                       delay: 120,
//                       child: _Section(
//                         title: context.tr('profile_information'),
//                         items: [
//                           if (p.birthPlace != null)
//                             _Kv(context.tr('birth_place_label'), p.birthPlace!),
//                           if (p.birthTime != null)
//                             _Kv(context.tr('birth_time_label'), p.birthTime!),
//                           if (p.height != null)
//                             _Kv(context.tr('height_label'), p.height!),
//                           if (p.weight != null)
//                             _Kv(context.tr('weight_label'), p.weight!),
//                           if (p.complexion != null)
//                             _Kv(context.tr('complexion_label'), p.complexion!),
//                           if (p.disability != null)
//                             _Kv(
//                               context.tr('disability_support'),
//                               p.disability!,
//                             ),
//                           _Kv(
//                             context.tr('manglik_label'),
//                             p.manglik == 'yes'
//                                 ? context.tr('yes')
//                                 : context.tr('not_manglik'),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 18),
//                     _Entrance(
//                       delay: 180,
//                       child: _Section(
//                         title: context.tr('education_occupation'),
//                         items: [
//                           if (p.education != null)
//                             _Kv(context.tr('education_label'), p.education!),
//                           if (p.occupation != null)
//                             _Kv(context.tr('occupation'), p.occupation!),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 18),
//                     _Entrance(
//                       delay: 240,
//                       child: _Section(
//                         title: context.tr('family_details'),
//                         items: [
//                           if (p.fatherName != null)
//                             _Kv(context.tr('father_label'), p.fatherName!),
//                           if (p.guardianName != null)
//                             _Kv(context.tr('guardian_label'), p.guardianName!),
//                           _Kv(context.tr('village_label'), p.village),
//                           if (p.city != null)
//                             _Kv(context.tr('city_label'), p.city!),
//                           _Kv(
//                             context.tr('paternal_gotra'),
//                             p.paternalGotra ??
//                                 (p.gotras.isNotEmpty
//                                     ? p.gotras.first
//                                     : context.tr('not_provided')),
//                           ),
//                           _Kv(
//                             context.tr('maternal_gotra'),
//                             p.maternalGotra ?? context.tr('not_provided'),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 18),
//                     _Entrance(
//                       delay: 300,
//                       child: _Section(
//                         title: context.tr('registration'),
//                         items: [
//                           _Kv(
//                             context.tr('registration_code'),
//                             p.registrationCode ?? context.tr('not_generated'),
//                           ),
//                           _Kv(
//                             context.tr('category_label'),
//                             context.tr(p.category),
//                           ),
//                           _Kv(
//                             context.tr('profile_type'),
//                             p.maritalStatus == 'remarriage'
//                                 ? context.tr('remarriage')
//                                 : context.tr('engagement'),
//                           ),
//                           _Kv(
//                             context.tr('profile_status'),
//                             p.relationshipCompleted
//                                 ? context.tr('relationship_completed_status')
//                                 : context.tr('active_for_matching'),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//                     _Entrance(delay: 360, child: _NoticeGroup()),
//                   ]),
//                 ),
//               ),
//             ],
//           ),
//           bottomNavigationBar: _ActionDock(
//             interestSent: _interestSent,
//             sending: _sendingInterest,
//             blocked: _blocked,
//             blocking: _updatingBlocklist,
//             onSendInterest: () => _sendInterest(p),
//             onBlock: () => _block(p),
//           ),
//         );
//       },
//     );
//   }
//
//   void _openFullScreenImage(ProfileModel p) {
//     Navigator.of(context).push(
//       PageRouteBuilder(
//         opaque: false,
//         barrierColor: Colors.black,
//         transitionDuration: const Duration(milliseconds: 260),
//         reverseTransitionDuration: const Duration(milliseconds: 220),
//         pageBuilder: (_, __, ___) => _FullScreenImagePage(profile: p),
//         transitionsBuilder: (_, animation, __, child) {
//           return FadeTransition(opacity: animation, child: child);
//         },
//       ),
//     );
//   }
// }
//
// /* ------------------------------------------------------------------ */
// /*  Hero sliver                                                       */
// /* ------------------------------------------------------------------ */
//
// class _HeroSliver extends StatelessWidget {
//   const _HeroSliver({
//     required this.profile,
//     required this.age,
//     required this.onImageTap,
//   });
//   final ProfileModel profile;
//   final int age;
//   final VoidCallback onImageTap;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//     final media = MediaQuery.of(context);
//     final topInset = media.padding.top;
//
//     final screenWidth = media.size.width;
//     final imageHeight = screenWidth * 5 / 4; // 4:5 portrait ratio
//
//     return SliverAppBar(
//       // Exact height: status bar + image → image reaches the top
//       expandedHeight: topInset + imageHeight,
//       pinned: true,
//       stretch: true,
//       backgroundColor: colors.surface,
//       foregroundColor: colors.onSurface,
//       surfaceTintColor: Colors.transparent,
//       elevation: 0,
//
//       // 👇 Tell the OS status bar how to render over this image
//       systemOverlayStyle: SystemUiOverlayStyle(
//         // White clock/battery/signal over the photo
//         statusBarColor: Colors.transparent, // transparent → image shows through
//         statusBarIconBrightness: Brightness.light, // Android: white icons
//         statusBarBrightness: Brightness.dark, // iOS: white icons
//         systemNavigationBarColor: colors.surface,
//         systemNavigationBarIconBrightness: theme.brightness == Brightness.dark
//             ? Brightness.light
//             : Brightness.dark,
//       ),
//
//       leadingWidth: 68,
//       leading: Padding(
//         padding: EdgeInsets.only(left: 12, top: topInset > 0 ? 4 : 0),
//         child: _GlassButton(
//           icon: Icons.arrow_back_rounded,
//           onTap: () => Navigator.of(context).maybePop(),
//         ),
//       ),
//       flexibleSpace: FlexibleSpaceBar(
//         stretchModes: const [
//           StretchMode.zoomBackground,
//           StretchMode.blurBackground,
//         ],
//         background: Stack(
//           fit: StackFit.expand,
//           children: [
//             // IMAGE — fills the entire hero from the very top
//             Positioned(
//               top: 0, // 👈 start at true top so no colored gap
//               left: 0,
//               right: 0,
//               bottom: 0,
//               child: GestureDetector(
//                 behavior: HitTestBehavior.opaque,
//                 onTap: onImageTap,
//                 child: Hero(
//                   tag: 'profile-${profile.id}',
//                   child: ProfilePortrait(
//                     profileId: profile.id,
//                     name: profile.name,
//                     gender: profile.gender,
//                     width: screenWidth,
//                     height: topInset + imageHeight,
//                     borderRadius: 0,
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//               ),
//             ),
//
//             // 👇 Dark scrim ONLY behind the status bar, so the time/battery
//             // stay readable even over a bright photo
//             Positioned(
//               top: 0,
//               left: 0,
//               right: 0,
//               height: topInset + 8,
//               child: IgnorePointer(
//                 child: DecoratedBox(
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       begin: Alignment.topCenter,
//                       end: Alignment.bottomCenter,
//                       colors: [
//                         Colors.black.withValues(alpha: .35),
//                         Colors.black.withValues(alpha: .0),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//
//             // Bottom gradient for text readability
//             Positioned(
//               left: 0,
//               right: 0,
//               bottom: 0,
//               height: 220,
//               child: IgnorePointer(
//                 child: DecoratedBox(
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       begin: Alignment.topCenter,
//                       end: Alignment.bottomCenter,
//                       colors: [
//                         colors.surface.withValues(alpha: .0),
//                         colors.surface.withValues(alpha: .7),
//                         colors.surface,
//                       ],
//                       stops: const [0, .55, 1],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//
//             // "Tap to view" pill
//             Positioned(
//               top: topInset + 12,
//               right: 16,
//               child: IgnorePointer(
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 10,
//                     vertical: 6,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.black.withValues(alpha: .45),
//                     borderRadius: BorderRadius.circular(999),
//                   ),
//                   child: const Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(
//                         Icons.zoom_out_map_rounded,
//                         size: 13,
//                         color: Colors.white,
//                       ),
//                       SizedBox(width: 5),
//                       Text(
//                         'Tap to view',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 11,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//
//             // Name + age + city — anchored to the bottom of the image
//             Positioned(
//               left: 0,
//               right: 0,
//               bottom: 0,
//               child: Padding(
//                 padding: EdgeInsets.fromLTRB(
//                   24,
//                   0,
//                   24,
//                   16 + media.viewPadding.bottom,
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text(
//                       profile.name,
//                       style: theme.textTheme.displaySmall?.copyWith(
//                         color: colors.onSurface,
//                         fontWeight: FontWeight.w800,
//                         letterSpacing: -1.3,
//                         height: 1.05,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Row(
//                       children: [
//                         Text(
//                           '$age ${context.tr('years')}',
//                           style: theme.textTheme.titleMedium?.copyWith(
//                             color: colors.onSurfaceVariant,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 10),
//                           child: Container(
//                             width: 3,
//                             height: 3,
//                             decoration: BoxDecoration(
//                               shape: BoxShape.circle,
//                               color: colors.onSurfaceVariant.withValues(
//                                 alpha: .6,
//                               ),
//                             ),
//                           ),
//                         ),
//                         Flexible(
//                           child: Text(
//                             profile.city ?? profile.village,
//                             overflow: TextOverflow.ellipsis,
//                             style: theme.textTheme.titleMedium?.copyWith(
//                               color: colors.onSurfaceVariant,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _GlassButton extends StatelessWidget {
//   const _GlassButton({required this.icon, this.onTap});
//   final IconData icon;
//   final VoidCallback? onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     return Material(
//       color: colors.surface.withValues(alpha: .7),
//       shape: const CircleBorder(),
//       child: InkWell(
//         customBorder: const CircleBorder(),
//         onTap: onTap,
//         child: SizedBox(
//           width: 42,
//           height: 42,
//           child: Icon(icon, size: 20, color: colors.onSurface),
//         ),
//       ),
//     );
//   }
// }
//
// /* ------------------------------------------------------------------ */
// /*  Status pills                                                      */
// /* ------------------------------------------------------------------ */
//
// class _StatusRow extends StatelessWidget {
//   const _StatusRow({required this.profile});
//   final ProfileModel profile;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//
//     return Wrap(
//       spacing: 8,
//       runSpacing: 8,
//       children: [
//         _Chip(
//           icon: Icons.auto_awesome_rounded,
//           text: context.tr('suitable_profile'),
//           bg: colors.primary,
//           fg: colors.onPrimary,
//         ),
//         _Chip(
//           icon: Icons.badge_outlined,
//           text: profile.registrationCode ?? context.tr('not_generated'),
//           bg: colors.surfaceContainerHighest,
//           fg: colors.onSurface,
//         ),
//         _Chip(
//           icon: profile.relationshipCompleted
//               ? Icons.check_circle_rounded
//               : Icons.radio_button_checked_rounded,
//           text: profile.relationshipCompleted
//               ? context.tr('relationship_completed_status')
//               : context.tr('active_for_matching'),
//           bg: colors.surfaceContainerHighest,
//           fg: colors.onSurfaceVariant,
//         ),
//       ],
//     );
//   }
// }
//
// class _Chip extends StatelessWidget {
//   const _Chip({
//     required this.icon,
//     required this.text,
//     required this.bg,
//     required this.fg,
//   });
//   final IconData icon;
//   final String text;
//   final Color bg;
//   final Color fg;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       decoration: BoxDecoration(
//         color: bg,
//         borderRadius: BorderRadius.circular(999),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 13, color: fg),
//           const SizedBox(width: 6),
//           Flexible(
//             child: Text(
//               text,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               style: TextStyle(
//                 color: fg,
//                 fontSize: 12,
//                 fontWeight: FontWeight.w700,
//                 letterSpacing: .1,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// /* ------------------------------------------------------------------ */
// /*  Facts grid — three stat blocks                                    */
// /* ------------------------------------------------------------------ */
//
// class _FactsGrid extends StatelessWidget {
//   const _FactsGrid({required this.profile, required this.age});
//   final ProfileModel profile;
//   final int age;
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         Expanded(
//           child: _FactCard(
//             icon: Icons.cake_outlined,
//             label: context.tr('age_label'),
//             value: '$age',
//           ),
//         ),
//         const SizedBox(width: 10),
//         Expanded(
//           child: _FactCard(
//             icon: Icons.wc_rounded,
//             label: context.tr('gender'),
//             value: profile.gender == 'female'
//                 ? context.tr('girl')
//                 : profile.gender == 'male'
//                 ? context.tr('boy')
//                 : profile.gender,
//           ),
//         ),
//         const SizedBox(width: 10),
//         Expanded(
//           child: _FactCard(
//             icon: Icons.location_on_outlined,
//             label: context.tr('city_label'),
//             value: profile.city ?? profile.village,
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// class _FactCard extends StatelessWidget {
//   const _FactCard({
//     required this.icon,
//     required this.label,
//     required this.value,
//   });
//   final IconData icon;
//   final String label;
//   final String value;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: colors.surface,
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(color: colors.outlineVariant.withValues(alpha: .4)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, size: 16, color: colors.primary),
//           const SizedBox(height: 14),
//           Text(
//             value,
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//             style: theme.textTheme.titleMedium?.copyWith(
//               fontWeight: FontWeight.w700,
//               letterSpacing: -.3,
//             ),
//           ),
//           const SizedBox(height: 2),
//           Text(
//             label,
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//             style: theme.textTheme.labelSmall?.copyWith(
//               color: colors.onSurfaceVariant,
//               letterSpacing: .2,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// /* ------------------------------------------------------------------ */
// /*  Section — hairline card with labeled rows                         */
// /* ------------------------------------------------------------------ */
//
// class _Kv {
//   const _Kv(this.k, this.v);
//   final String k;
//   final String v;
// }
//
// class _Section extends StatelessWidget {
//   const _Section({required this.title, required this.items});
//   final String title;
//   final List<_Kv> items;
//
//   @override
//   Widget build(BuildContext context) {
//     if (items.isEmpty) return const SizedBox.shrink();
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: const EdgeInsets.only(left: 4, bottom: 10),
//           child: Text(
//             title,
//             style: theme.textTheme.labelLarge?.copyWith(
//               color: colors.onSurfaceVariant,
//               fontWeight: FontWeight.w800,
//               letterSpacing: .8,
//             ),
//           ),
//         ),
//         Container(
//           decoration: BoxDecoration(
//             color: colors.surface,
//             borderRadius: BorderRadius.circular(20),
//             border: Border.all(
//               color: colors.outlineVariant.withValues(alpha: .4),
//             ),
//           ),
//           child: Column(
//             children: items.asMap().entries.map((entry) {
//               final i = entry.key;
//               final item = entry.value;
//               final isLast = i == items.length - 1;
//               return Column(
//                 children: [
//                   Padding(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 16,
//                       vertical: 13,
//                     ),
//                     child: Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Expanded(
//                           flex: 5,
//                           child: Text(
//                             item.k,
//                             style: theme.textTheme.bodySmall?.copyWith(
//                               color: colors.onSurfaceVariant,
//                               height: 1.4,
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           flex: 7,
//                           child: Text(
//                             item.v,
//                             textAlign: TextAlign.right,
//                             style: theme.textTheme.bodyMedium?.copyWith(
//                               fontWeight: FontWeight.w600,
//                               height: 1.4,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   if (!isLast)
//                     Divider(
//                       height: 1,
//                       thickness: 1,
//                       indent: 16,
//                       endIndent: 16,
//                       color: colors.outlineVariant.withValues(alpha: .3),
//                     ),
//                 ],
//               );
//             }).toList(),
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// /* ------------------------------------------------------------------ */
// /*  Notices                                                           */
// /* ------------------------------------------------------------------ */
//
// class _NoticeGroup extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     final notices = [
//       (
//         Icons.family_restroom_outlined,
//         'family_elders_contact',
//         'family_elders_contact_body',
//       ),
//       (
//         Icons.verified_user_outlined,
//         'user_responsibility',
//         'user_responsibility_body',
//       ),
//       (Icons.lock_outline_rounded, 'mobile_privacy', 'mobile_privacy_body'),
//     ];
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: const EdgeInsets.only(left: 4, bottom: 10),
//           child: Text(
//             context.tr('privacy_and_safety'),
//             style: theme.textTheme.labelLarge?.copyWith(
//               color: colors.onSurfaceVariant,
//               fontWeight: FontWeight.w800,
//               letterSpacing: .8,
//             ),
//           ),
//         ),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           decoration: BoxDecoration(
//             color: colors.surface,
//             borderRadius: BorderRadius.circular(20),
//             border: Border.all(
//               color: colors.outlineVariant.withValues(alpha: .4),
//             ),
//           ),
//           child: Column(
//             children: notices.asMap().entries.map((entry) {
//               final i = entry.key;
//               final (icon, title, body) = entry.value;
//               final isLast = i == notices.length - 1;
//               return Column(
//                 children: [
//                   Padding(
//                     padding: const EdgeInsets.symmetric(vertical: 14),
//                     child: Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Icon(icon, size: 17, color: colors.primary),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 context.tr(title),
//                                 style: theme.textTheme.titleSmall?.copyWith(
//                                   fontWeight: FontWeight.w700,
//                                 ),
//                               ),
//                               const SizedBox(height: 4),
//                               Text(
//                                 context.tr(body),
//                                 style: theme.textTheme.bodySmall?.copyWith(
//                                   color: colors.onSurfaceVariant,
//                                   height: 1.45,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   if (!isLast)
//                     Divider(
//                       height: 1,
//                       color: colors.outlineVariant.withValues(alpha: .3),
//                     ),
//                 ],
//               );
//             }).toList(),
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// /* ------------------------------------------------------------------ */
// /*  Bottom action dock — always visible                               */
// /* ------------------------------------------------------------------ */
//
// class _ActionDock extends StatelessWidget {
//   const _ActionDock({
//     required this.interestSent,
//     required this.sending,
//     required this.blocked,
//     required this.blocking,
//     required this.onSendInterest,
//     required this.onBlock,
//   });
//
//   final bool interestSent;
//   final bool sending;
//   final bool blocked;
//   final bool blocking;
//   final VoidCallback onSendInterest;
//   final VoidCallback onBlock;
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//
//     return SafeArea(
//       minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
//       child: Container(
//         padding: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           color: colors.surface,
//           borderRadius: BorderRadius.circular(22),
//           border: Border.all(
//             color: colors.outlineVariant.withValues(alpha: .4),
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: colors.shadow.withValues(alpha: .1),
//               blurRadius: 24,
//               offset: const Offset(0, 8),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             // Block icon button
//             Material(
//               color: colors.surfaceContainerHighest,
//               borderRadius: BorderRadius.circular(16),
//               child: InkWell(
//                 onTap: blocked || blocking ? null : onBlock,
//                 borderRadius: BorderRadius.circular(16),
//                 child: SizedBox(
//                   width: 52,
//                   height: 52,
//                   child: Icon(
//                     blocking
//                         ? Icons.hourglass_top_rounded
//                         : blocked
//                         ? Icons.block
//                         : Icons.block_outlined,
//                     size: 20,
//                     color: blocked || blocking
//                         ? colors.onSurfaceVariant.withValues(alpha: .5)
//                         : colors.onSurfaceVariant,
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(width: 10),
//             // Interest button
//             Expanded(
//               child: Material(
//                 color: interestSent
//                     ? colors.surfaceContainerHighest
//                     : colors.primary,
//                 borderRadius: BorderRadius.circular(16),
//                 child: InkWell(
//                   onTap: interestSent || sending ? null : onSendInterest,
//                   borderRadius: BorderRadius.circular(16),
//                   child: SizedBox(
//                     height: 52,
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(
//                           sending
//                               ? Icons.hourglass_top_rounded
//                               : interestSent
//                               ? Icons.check_circle_rounded
//                               : Icons.favorite_rounded,
//                           size: 18,
//                           color: interestSent
//                               ? colors.onSurfaceVariant
//                               : colors.onPrimary,
//                         ),
//                         const SizedBox(width: 8),
//                         Text(
//                           interestSent
//                               ? context.tr('interest_sent_label')
//                               : context.tr('send_interest_label'),
//                           style: TextStyle(
//                             fontSize: 14,
//                             fontWeight: FontWeight.w700,
//                             color: interestSent
//                                 ? colors.onSurfaceVariant
//                                 : colors.onPrimary,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// /* ------------------------------------------------------------------ */
// /*  Entrance                                                          */
// /* ------------------------------------------------------------------ */
//
// class _Entrance extends StatelessWidget {
//   const _Entrance({required this.delay, required this.child});
//   final int delay;
//   final Widget child;
//
//   @override
//   Widget build(BuildContext context) => TweenAnimationBuilder<double>(
//     tween: Tween(begin: 0, end: 1),
//     duration: Duration(milliseconds: 400 + delay),
//     curve: Curves.easeOutCubic,
//     builder: (context, value, _) => Opacity(
//       opacity: value,
//       child: Transform.translate(
//         offset: Offset(0, 12 * (1 - value)),
//         child: child,
//       ),
//     ),
//   );
// }
//
// /* ------------------------------------------------------------------ */
// /*  Error                                                             */
// /* ------------------------------------------------------------------ */
//
// class _ErrorView extends StatelessWidget {
//   const _ErrorView({required this.message, required this.onRetry});
//   final String message;
//   final VoidCallback onRetry;
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     return Center(
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             width: 64,
//             height: 64,
//             decoration: BoxDecoration(
//               color: colors.primary.withValues(alpha: .08),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               Icons.cloud_off_outlined,
//               size: 26,
//               color: colors.primary,
//             ),
//           ),
//           const SizedBox(height: 16),
//           Text(message),
//           TextButton(onPressed: onRetry, child: Text(context.tr('try_again'))),
//         ],
//       ),
//     );
//   }
// }
//
// class _FullScreenImagePage extends StatelessWidget {
//   const _FullScreenImagePage({required this.profile});
//   final ProfileModel profile;
//
//   @override
//   Widget build(BuildContext context) {
//     final media = MediaQuery.of(context);
//     final size = media.size;
//
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: Stack(
//         children: [
//           Positioned.fill(
//             child: InteractiveViewer(
//               minScale: 1,
//               maxScale: 5,
//               boundaryMargin: const EdgeInsets.all(24),
//               child: Center(
//                 child: Hero(
//                   tag: 'profile-${profile.id}',
//                   child: ProfilePortrait(
//                     profileId: profile.id,
//                     name: profile.name,
//                     gender: profile.gender,
//                     width: size.width,
//                     height: size.height,
//                     borderRadius: 0,
//                     fit: BoxFit.contain, // whole image visible, correct ratio
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           // Close button
//           Positioned(
//             top: media.padding.top + 8,
//             right: 8,
//             child: Material(
//               color: Colors.black.withValues(alpha: .45),
//               shape: const CircleBorder(),
//               child: InkWell(
//                 customBorder: const CircleBorder(),
//                 onTap: () => Navigator.of(context).maybePop(),
//                 child: const SizedBox(
//                   width: 44,
//                   height: 44,
//                   child: Icon(
//                     Icons.close_rounded,
//                     size: 22,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           // Name label
//           Positioned(
//             left: 0,
//             right: 0,
//             bottom: media.padding.bottom + 16,
//             child: Center(
//               child: Text(
//                 profile.name,
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 15,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/business/matching_rules.dart';
import '../../../core/widgets/profile_portrait.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/domain/profile_models.dart';
import '../data/profile_repository.dart';

class ProfileDetailScreen extends StatefulWidget {
  const ProfileDetailScreen({
    super.key,
    required this.profileId,
    this.initialProfile,
  });

  final String profileId;
  final ProfileModel? initialProfile;

  @override
  State<ProfileDetailScreen> createState() => _ProfileDetailScreenState();
}

class _ProfileDetailScreenState extends State<ProfileDetailScreen> {
  late Future<ProfileModel?> _profile;
  late final ScrollController _scrollController;
  late final PageController _carouselController;

  double _scrollOffset = 0.0;
  double _carouselPage = 0.0;

  bool _interestSent = false;
  bool _blocked = false;
  bool _sendingInterest = false;
  bool _updatingBlocklist = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()
      ..addListener(() {
        if (_scrollController.hasClients) {
          setState(() => _scrollOffset = _scrollController.offset);
        }
      });

    _carouselController = PageController(viewportFraction: 0.92)
      ..addListener(() {
        if (_carouselController.hasClients) {
          setState(() => _carouselPage = _carouselController.page ?? 0.0);
        }
      });

    _profile = _loadProfile();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _carouselController.dispose();
    super.dispose();
  }

  Future<ProfileModel?> _loadProfile() async {
    final matchRepository = context.read<MatchRepository>();
    final profileRepository = context.read<ProfileRepository>();
    final candidate =
        widget.initialProfile ??
            await matchRepository.getProfileDetail(widget.profileId);
    if (candidate == null) return null;

    final viewer = await profileRepository.getProfile();
    final blockedIds = await profileRepository.getBlocklist();
    final visible = MatchingRules.eligibleCandidates(
      candidates: [candidate],
      selfProfileId: viewer.id,
      blockedProfileIds: blockedIds,
      profileId: (profile) => profile.id,
      isHidden: (profile) => profile.hidden,
      relationshipCompleted: (profile) => profile.relationshipCompleted,
    );
    return visible.isEmpty ? null : visible.single;
  }

  int _age(DateTime birthDate) {
    final now = DateTime.now();
    var value = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      value--;
    }
    return value;
  }

  /// Safely resolves multiple image URLs if present on ProfileModel,
  /// while guaranteeing at least 1 primary portrait entry.
  List<String?> _resolvePhotoSources(ProfileModel p) {
    final sources = <String?>[];
    try {
      final dynamic dyn = p;
      final dynamic rawList =
          dyn.photoUrls ?? dyn.photos ?? dyn.images ?? dyn.gallery;
      if (rawList is Iterable) {
        for (final item in rawList) {
          final url = item?.toString().trim();
          if (url != null && url.isNotEmpty && !sources.contains(url)) {
            sources.add(url);
          }
        }
      }
    } catch (_) {
      // Model does not expose a list property; fall back to primary portrait.
    }

    if (sources.isEmpty) {
      sources.add(null); // null represents the default ProfilePortrait(profileId)
    }
    return sources;
  }

  Future<void> _sendInterest(ProfileModel p) async {
    if (_interestSent || _sendingInterest) return;
    HapticFeedback.heavyImpact();
    setState(() => _sendingInterest = true);

    final messenger = ScaffoldMessenger.of(context);
    final ok = context.tr('interest_request_sent');
    final fail = context.tr('profile_action_failed');
    try {
      await context.read<MatchRepository>().sendInterest(p.id);
      if (!mounted) return;
      setState(() => _interestSent = true);
      messenger.showSnackBar(
        SnackBar(
          content: Text(ok),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(fail),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _sendingInterest = false);
    }
  }

  Future<void> _block(ProfileModel p) async {
    if (_blocked || _updatingBlocklist) return;
    HapticFeedback.heavyImpact();
    setState(() => _updatingBlocklist = true);
    final messenger = ScaffoldMessenger.of(context);
    final ok = context.tr('profile_blocked');
    final fail = context.tr('profile_action_failed');
    try {
      final repo = context.read<ProfileRepository>();
      final ids = await repo.getBlocklist();
      await repo.updateBlocklist({...ids, p.id}.toList());
      if (!mounted) return;
      setState(() => _blocked = true);
      messenger.showSnackBar(
        SnackBar(
          content: Text(ok),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(fail),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _updatingBlocklist = false);
    }
  }

  void _openFullScreenGallery(
      ProfileModel p,
      List<String?> photoSources,
      int initialIndex,
      ) {
    HapticFeedback.selectionClick();
    final safeIndex = initialIndex.clamp(0, photoSources.length - 1);
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black,
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, _, _) => _FullScreenGalleryPage(
          profile: p,
          photoSources: photoSources,
          initialIndex: safeIndex,
        ),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final media = MediaQuery.of(context);

    final headerCollapse = ((_scrollOffset - 260) / 100).clamp(0.0, 1.0);

    return FutureBuilder<ProfileModel?>(
      future: _profile,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: colors.surface,
            body: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: colors.primary,
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: colors.surface,
            body: _ErrorView(
              message: context.tr('profile_load_failed'),
              onRetry: () => setState(() => _profile = _loadProfile()),
            ),
          );
        }
        final p = snapshot.data;
        if (p == null) {
          return Scaffold(
            backgroundColor: colors.surface,
            body: Center(child: Text(context.tr('profile_not_found'))),
          );
        }

        final age = _age(p.birthDate);
        final paternalGotra =
            p.paternalGotra ??
                (p.gotras.isNotEmpty ? p.gotras.first : context.tr('not_provided'));
        final photoSources = _resolvePhotoSources(p);
        // Total slides = all photos + 1 interactive Gotra/Kundli summary card
        final totalSlides = photoSources.length + 1;
        final activeSlide = _carouselPage.round().clamp(0, totalSlides - 1);

        return Scaffold(
          backgroundColor: colors.surface,
          extendBody: true,
          body: Stack(
            children: [
              // ── 1. Main Editorial Scroll Stage ─────────────────────
              CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(
                    child: SizedBox(height: media.padding.top + 64),
                  ),

                  // ── Interactive Multi-Image + Kundli Carousel ──────
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        AspectRatio(
                          aspectRatio: 4 / 4.4,
                          child: PageView.builder(
                            controller: _carouselController,
                            physics: const BouncingScrollPhysics(),
                            itemCount: totalSlides,
                            onPageChanged: (_) =>
                                HapticFeedback.selectionClick(),
                            itemBuilder: (context, index) {
                              final diff = index - _carouselPage;
                              final scale =
                              (1.0 - (diff.abs() * 0.06)).clamp(0.9, 1.0);
                              final isKundliSlide =
                                  index == photoSources.length;

                              return Transform.scale(
                                scale: scale,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  child: isKundliSlide
                                      ? _KundliCarouselCard(
                                    profile: p,
                                    paternalGotra: paternalGotra,
                                    onBackToFirst: () {
                                      _carouselController.animateToPage(
                                        0,
                                        duration: const Duration(
                                          milliseconds: 360,
                                        ),
                                        curve: Curves.easeOutCubic,
                                      );
                                    },
                                  )
                                      : _PhotoCarouselCard(
                                    profile: p,
                                    age: age,
                                    photoUrl: photoSources[index],
                                    slideIndex: index,
                                    totalPhotos: photoSources.length,
                                    onTap: () => _openFullScreenGallery(
                                      p,
                                      photoSources,
                                      index,
                                    ),
                                    onJumpToKundli: () {
                                      _carouselController.animateToPage(
                                        photoSources.length,
                                        duration: const Duration(
                                          milliseconds: 360,
                                        ),
                                        curve: Curves.easeOutCubic,
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Interactive Carousel Indicator Bar
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(totalSlides, (i) {
                            final selected = i == activeSlide;
                            final isKundliDot = i == photoSources.length;
                            return GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                _carouselController.animateToPage(
                                  i,
                                  duration: const Duration(milliseconds: 320),
                                  curve: Curves.easeOutCubic,
                                );
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 240),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                width: selected ? 22 : 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? colors.primary
                                      : isKundliDot
                                      ? colors.primary.withValues(alpha: 0.35)
                                      : colors.outlineVariant.withValues(
                                    alpha: 0.45,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 20)),

                  // ── Bento Quick-Vitals Cluster ─────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _StaggeredEntrance(
                        delayMs: 0,
                        child: _BentoVitalsGrid(
                          age: age,
                          gender: p.gender == 'female'
                              ? context.tr('girl')
                              : p.gender == 'male'
                              ? context.tr('boy')
                              : p.gender,
                          gotra: paternalGotra,
                          manglik: p.manglik == 'yes'
                              ? context.tr('yes')
                              : context.tr('not_manglik'),
                        ),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 22)),

                  // ── Structured Editorial Chapters ──────────────────
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 150),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _StaggeredEntrance(
                          delayMs: 60,
                          child: _EditorialCard(
                            icon: Icons.person_outline_rounded,
                            title: context.tr('profile_information'),
                            rows: [
                              if (p.birthPlace != null)
                                _Kv(
                                  context.tr('birth_place_label'),
                                  p.birthPlace!,
                                ),
                              if (p.birthTime != null)
                                _Kv(
                                  context.tr('birth_time_label'),
                                  p.birthTime!,
                                ),
                              if (p.height != null)
                                _Kv(context.tr('height_label'), p.height!),
                              if (p.weight != null)
                                _Kv(context.tr('weight_label'), p.weight!),
                              if (p.complexion != null)
                                _Kv(
                                  context.tr('complexion_label'),
                                  p.complexion!,
                                ),
                              if (p.disability != null)
                                _Kv(
                                  context.tr('disability_support'),
                                  p.disability!,
                                ),
                              _Kv(
                                context.tr('manglik_label'),
                                p.manglik == 'yes'
                                    ? context.tr('yes')
                                    : context.tr('not_manglik'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _StaggeredEntrance(
                          delayMs: 120,
                          child: _EditorialCard(
                            icon: Icons.school_outlined,
                            title: context.tr('education_occupation'),
                            rows: [
                              if (p.education != null)
                                _Kv(
                                  context.tr('education_label'),
                                  p.education!,
                                ),
                              if (p.occupation != null)
                                _Kv(context.tr('occupation'), p.occupation!),
                              _Kv(
                                context.tr('profile_type'),
                                p.maritalStatus == 'remarriage'
                                    ? context.tr('remarriage')
                                    : context.tr('engagement'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _StaggeredEntrance(
                          delayMs: 180,
                          child: _EditorialCard(
                            icon: Icons.diversity_3_outlined,
                            title: context.tr('family_details'),
                            rows: [
                              if (p.fatherName != null)
                                _Kv(context.tr('father_label'), p.fatherName!),
                              if (p.guardianName != null)
                                _Kv(
                                  context.tr('guardian_label'),
                                  p.guardianName!,
                                ),
                              _Kv(context.tr('village_label'), p.village),
                              if (p.city != null)
                                _Kv(context.tr('city_label'), p.city!),
                              _Kv(context.tr('paternal_gotra'), paternalGotra),
                              _Kv(
                                context.tr('maternal_gotra'),
                                p.maternalGotra ?? context.tr('not_provided'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _StaggeredEntrance(
                          delayMs: 240,
                          child: _EditorialCard(
                            icon: Icons.badge_outlined,
                            title: context.tr('registration'),
                            rows: [
                              _Kv(
                                context.tr('registration_code'),
                                p.registrationCode ??
                                    context.tr('not_generated'),
                              ),
                              _Kv(
                                context.tr('category_label'),
                                context.tr(p.category),
                              ),
                              _Kv(
                                context.tr('profile_status'),
                                p.relationshipCompleted
                                    ? context.tr(
                                  'relationship_completed_status',
                                )
                                    : context.tr('active_for_matching'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _StaggeredEntrance(
                          delayMs: 300,
                          child: const _TrustCharterCard(),
                        ),
                      ]),
                    ),
                  ),
                ],
              ),

              // ── 2. Frosted Glass Top Bar ───────────────────────────
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: 16 * headerCollapse,
                      sigmaY: 16 * headerCollapse,
                    ),
                    child: Container(
                      padding: EdgeInsets.fromLTRB(
                        18,
                        media.padding.top + 6,
                        18,
                        10,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface.withValues(
                          alpha: 0.86 * headerCollapse,
                        ),
                        border: Border(
                          bottom: BorderSide(
                            color: colors.outlineVariant.withValues(
                              alpha: 0.35 * headerCollapse,
                            ),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          _CircleBtn(
                            icon: Icons.arrow_back_rounded,
                            onTap: () => Navigator.of(context).maybePop(),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Opacity(
                              opacity: headerCollapse,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ClipOval(
                                    child: SizedBox(
                                      width: 28,
                                      height: 28,
                                      child: ProfilePortrait(
                                        profileId: p.id,
                                        name: p.name,
                                        gender: p.gender,
                                        width: 28,
                                        height: 28,
                                        borderRadius: 0,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      '${p.name}, $age',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          _CircleBtn(
                            icon: Icons.fullscreen_rounded,
                            onTap: () => _openFullScreenGallery(
                              p,
                              photoSources,
                              activeSlide.clamp(0, photoSources.length - 1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // ── 3. Tactile Spring Action Dock ──────────────────────────
          bottomNavigationBar: _SpringActionDock(
            interestSent: _interestSent,
            sending: _sendingInterest,
            blocked: _blocked,
            blocking: _updatingBlocklist,
            onSendInterest: () => _sendInterest(p),
            onBlock: () => _block(p),
          ),
        );
      },
    );
  }
}

/* ================================================================== */
/*  1. Multi-Image Carousel Card & Kundli Back Slide                  */
/* ================================================================== */

class _PhotoCarouselCard extends StatelessWidget {
  const _PhotoCarouselCard({
    required this.profile,
    required this.age,
    required this.photoUrl,
    required this.slideIndex,
    required this.totalPhotos,
    required this.onTap,
    required this.onJumpToKundli,
  });

  final ProfileModel profile;
  final int age;
  final String? photoUrl;
  final int slideIndex;
  final int totalPhotos;
  final VoidCallback onTap;
  final VoidCallback onJumpToKundli;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    Widget imageWidget;
    if (photoUrl != null) {
      imageWidget = Image.network(
        photoUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => ProfilePortrait(
          profileId: profile.id,
          name: profile.name,
          gender: profile.gender,
          width: double.infinity,
          height: double.infinity,
          borderRadius: 0,
          fit: BoxFit.cover,
        ),
      );
    } else {
      imageWidget = ProfilePortrait(
        profileId: profile.id,
        name: profile.name,
        gender: profile.gender,
        width: double.infinity,
        height: double.infinity,
        borderRadius: 0,
        fit: BoxFit.cover,
      );
    }

    if (slideIndex == 0) {
      imageWidget = Hero(
        tag: 'profile-${profile.id}',
        child: imageWidget,
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          color: colors.surfaceContainerLow,
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(alpha: 0.14),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            imageWidget,

            // Atmospheric Bottom Scrim
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.15),
                    Colors.black.withValues(alpha: 0.72),
                    Colors.black.withValues(alpha: 0.94),
                  ],
                  stops: const [0.0, 0.45, 0.78, 1.0],
                ),
              ),
            ),

            // Top Badges: Suitable Status / Counter + Kundli Slide Shortcut
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          size: 12,
                          color: colors.onPrimary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          totalPhotos > 1
                              ? '${slideIndex + 1} / $totalPhotos'
                              : context.tr('suitable_profile').toUpperCase(),
                          style: TextStyle(
                            color: colors.onPrimary,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: GestureDetector(
                        onTap: onJumpToKundli,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.42),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.22),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.auto_awesome_rounded,
                                size: 13,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                context.tr('paternal_gotra'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Editorial Identity
            Positioned(
              left: 22,
              right: 22,
              bottom: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.1,
                            height: 1.05,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$age',
                        style: theme.textTheme.headlineSmall?.copyWith(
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
                        size: 15,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          [
                            profile.city ?? profile.village,
                            context.tr(profile.category),
                            if (profile.occupation?.isNotEmpty == true)
                              profile.occupation!,
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontWeight: FontWeight.w500,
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

class _KundliCarouselCard extends StatelessWidget {
  const _KundliCarouselCard({
    required this.profile,
    required this.paternalGotra,
    required this.onBackToFirst,
  });

  final ProfileModel profile;
  final String paternalGotra;
  final VoidCallback onBackToFirst;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        color: colors.surfaceContainerLow,
        border: Border.all(
          color: colors.primary.withValues(alpha: 0.28),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.12),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: colors.primary.withValues(alpha: 0.12),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: colors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      profile.registrationCode ?? context.tr('not_generated'),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: onBackToFirst,
                icon: const Icon(Icons.photo_library_outlined, size: 19),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: colors.outlineVariant.withValues(alpha: 0.3)),
          const SizedBox(height: 10),
          _BackRow(context.tr('paternal_gotra'), paternalGotra),
          _BackRow(
            context.tr('maternal_gotra'),
            profile.maternalGotra ?? context.tr('not_provided'),
          ),
          _BackRow(
            context.tr('manglik_label'),
            profile.manglik == 'yes'
                ? context.tr('yes')
                : context.tr('not_manglik'),
          ),
          if (profile.birthPlace != null)
            _BackRow(context.tr('birth_place_label'), profile.birthPlace!),
          if (profile.birthTime != null)
            _BackRow(context.tr('birth_time_label'), profile.birthTime!),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 15,
                  color: colors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr('mobile_privacy_body'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BackRow extends StatelessWidget {
  const _BackRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/* ================================================================== */
/*  2. Bento Vitals Grid                                              */
/* ================================================================== */

class _BentoVitalsGrid extends StatelessWidget {
  const _BentoVitalsGrid({
    required this.age,
    required this.gender,
    required this.gotra,
    required this.manglik,
  });

  final int age;
  final String gender;
  final String gotra;
  final String manglik;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _BentoTile(
                icon: Icons.cake_outlined,
                label: context.tr('age_label'),
                value: '$age ${context.tr('years')}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _BentoTile(
                icon: Icons.wc_rounded,
                label: context.tr('gender'),
                value: gender,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _BentoTile(
                icon: Icons.account_tree_outlined,
                label: context.tr('paternal_gotra'),
                value: gotra,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _BentoTile(
                icon: Icons.auto_awesome_outlined,
                label: context.tr('manglik_label'),
                value: manglik,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BentoTile extends StatelessWidget {
  const _BentoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 17, color: colors.primary),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* ================================================================== */
/*  3. Editorial Chapters & Trust Charter                             */
/* ================================================================== */

class _Kv {
  const _Kv(this.k, this.v);
  final String k;
  final String v;
}

class _EditorialCard extends StatelessWidget {
  const _EditorialCard({
    required this.icon,
    required this.title,
    required this.rows,
  });

  final IconData icon;
  final String title;
  final List<_Kv> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: Row(
              children: [
                Icon(icon, size: 17, color: colors.primary),
                const SizedBox(width: 9),
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: colors.outlineVariant.withValues(alpha: 0.28),
          ),
          ...rows.asMap().entries.map((entry) {
            final isLast = entry.key == rows.length - 1;
            final r = entry.value;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 13,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Text(
                          r.k,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 7,
                        child: Text(
                          r.v,
                          textAlign: TextAlign.right,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Divider(
                    height: 1,
                    indent: 18,
                    endIndent: 18,
                    color: colors.outlineVariant.withValues(alpha: 0.2),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _TrustCharterCard extends StatelessWidget {
  const _TrustCharterCard();

  @override
  Widget build(BuildContext context) {
    final notices = [
      (
      Icons.family_restroom_outlined,
      'family_elders_contact',
      'family_elders_contact_body',
      ),
      (
      Icons.verified_user_outlined,
      'user_responsibility',
      'user_responsibility_body',
      ),
      (Icons.lock_outline_rounded, 'mobile_privacy', 'mobile_privacy_body'),
    ];
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.primary.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shield_outlined, size: 17, color: colors.primary),
              const SizedBox(width: 8),
              Text(
                context.tr('privacy_and_safety'),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...notices.asMap().entries.map((entry) {
            final isLast = entry.key == notices.length - 1;
            final (icon, title, body) = entry.value;
            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 16, color: colors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr(title),
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.tr(body),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

/* ================================================================== */
/*  4. Tactile Spring Action Dock                                     */
/* ================================================================== */

class _SpringActionDock extends StatefulWidget {
  const _SpringActionDock({
    required this.interestSent,
    required this.sending,
    required this.blocked,
    required this.blocking,
    required this.onSendInterest,
    required this.onBlock,
  });

  final bool interestSent;
  final bool sending;
  final bool blocked;
  final bool blocking;
  final VoidCallback onSendInterest;
  final VoidCallback onBlock;

  @override
  State<_SpringActionDock> createState() => _SpringActionDockState();
}

class _SpringActionDockState extends State<_SpringActionDock> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final disabled = widget.interestSent || widget.sending;

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.88),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: 0.4),
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.shadow.withValues(alpha: 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                // Material(
                //   color: colors.surfaceContainerHighest.withValues(alpha: 0.7),
                //   borderRadius: BorderRadius.circular(20),
                //   child: InkWell(
                //     onTap: widget.blocked || widget.blocking
                //         ? null
                //         : widget.onBlock,
                //     borderRadius: BorderRadius.circular(20),
                //     child: SizedBox(
                //       width: 54,
                //       height: 54,
                //       child: Icon(
                //         widget.blocking
                //             ? Icons.hourglass_top_rounded
                //             : widget.blocked
                //             ? Icons.block_rounded
                //             : Icons.block_outlined,
                //         size: 20,
                //         color: widget.blocked || widget.blocking
                //             ? colors.onSurfaceVariant.withValues(alpha: 0.45)
                //             : colors.onSurfaceVariant,
                //       ),
                //     ),
                //   ),
                // ),
                // Inside _SpringActionDock in profile_detail_screen.dart

                Material(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: widget.blocked || widget.blocking
                        ? null
                        : () async {
                      // Show confirmation dialog
                      final confirmed = await showAdaptiveDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog.adaptive(
                          title: Text(context.tr('block_confirm_title')),
                          content: Text(context.tr('block_confirm_msg')),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: Text(context.tr('action_cancel')),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: Text(
                                context.tr('action_block'),
                                style: TextStyle(color: Theme.of(context).colorScheme.error),
                              ),
                            ),
                          ],
                        ),
                      );

                      if (confirmed == true) {
                        widget.onBlock();
                      }
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: SizedBox(
                      width: 54,
                      height: 54,
                      child: Icon(
                        widget.blocking
                            ? Icons.hourglass_top_rounded
                            : widget.blocked
                            ? Icons.block_rounded
                            : Icons.block_outlined,
                        size: 20,
                        color: widget.blocked || widget.blocking
                            ? colors.onSurfaceVariant.withValues(alpha: 0.45)
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTapDown: disabled
                        ? null
                        : (_) => setState(() => _pressed = true),
                    onTapUp: disabled
                        ? null
                        : (_) {
                      setState(() => _pressed = false);
                      widget.onSendInterest();
                    },
                    onTapCancel: () => setState(() => _pressed = false),
                    child: AnimatedScale(
                      scale: _pressed ? 0.96 : 1.0,
                      duration: const Duration(milliseconds: 140),
                      curve: Curves.easeOutBack,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 280),
                        height: 54,
                        decoration: BoxDecoration(
                          color: widget.interestSent
                              ? colors.secondaryContainer
                              : colors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              widget.sending
                                  ? Icons.hourglass_top_rounded
                                  : widget.interestSent
                                  ? Icons.check_circle_rounded
                                  : Icons.favorite_rounded,
                              size: 20,
                              color: widget.interestSent
                                  ? colors.onSecondaryContainer
                                  : colors.onPrimary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              widget.interestSent
                                  ? context.tr('interest_sent_label')
                                  : context.tr('send_interest_label'),
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: widget.interestSent
                                    ? colors.onSecondaryContainer
                                    : colors.onPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ================================================================== */
/*  Helpers: Circle Button, Staggered Entrance, Error & Gallery       */
/* ================================================================== */

class _CircleBtn extends StatelessWidget {
  const _CircleBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerHighest.withValues(alpha: 0.65),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 19, color: colors.onSurface),
        ),
      ),
    );
  }
}

class _StaggeredEntrance extends StatelessWidget {
  const _StaggeredEntrance({required this.delayMs, required this.child});
  final int delayMs;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 380 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - value)),
          child: child,
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.cloud_off_rounded,
              size: 28,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          FilledButton.tonal(
            onPressed: onRetry,
            child: Text(context.tr('try_again')),
          ),
        ],
      ),
    );
  }
}

class _FullScreenGalleryPage extends StatefulWidget {
  const _FullScreenGalleryPage({
    required this.profile,
    required this.photoSources,
    required this.initialIndex,
  });

  final ProfileModel profile;
  final List<String?> photoSources;
  final int initialIndex;

  @override
  State<_FullScreenGalleryPage> createState() => _FullScreenGalleryPageState();
}

class _FullScreenGalleryPageState extends State<_FullScreenGalleryPage> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final size = media.size;
    final total = widget.photoSources.length;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: PageView.builder(
              controller: _pageController,
              itemCount: total,
              onPageChanged: (idx) {
                HapticFeedback.selectionClick();
                setState(() => _currentIndex = idx);
              },
              itemBuilder: (context, index) {
                final url = widget.photoSources[index];
                Widget content = url != null
                    ? Image.network(
                  url,
                  width: size.width,
                  height: size.height,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => ProfilePortrait(
                    profileId: widget.profile.id,
                    name: widget.profile.name,
                    gender: widget.profile.gender,
                    width: size.width,
                    height: size.height,
                    borderRadius: 0,
                    fit: BoxFit.contain,
                  ),
                )
                    : ProfilePortrait(
                  profileId: widget.profile.id,
                  name: widget.profile.name,
                  gender: widget.profile.gender,
                  width: size.width,
                  height: size.height,
                  borderRadius: 0,
                  fit: BoxFit.contain,
                );

                if (index == 0) {
                  content = Hero(
                    tag: 'profile-${widget.profile.id}',
                    child: content,
                  );
                }

                return InteractiveViewer(
                  minScale: 1,
                  maxScale: 5,
                  boundaryMargin: const EdgeInsets.all(24),
                  child: Center(child: content),
                );
              },
            ),
          ),

          // Top Bar: Photo Counter & Close Button
          Positioned(
            top: media.padding.top + 10,
            left: 16,
            right: 14,
            child: Row(
              children: [
                if (total > 1)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${_currentIndex + 1} / $total',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                const Spacer(),
                Material(
                  color: Colors.black.withValues(alpha: 0.55),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).maybePop(),
                    child: const SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.close_rounded,
                        size: 22,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Name Pill & Dot Indicators
          Positioned(
            left: 0,
            right: 0,
            bottom: media.padding.bottom + 20,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (total > 1) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(total, (i) {
                      final active = i == _currentIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: active ? 20 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 10),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    widget.profile.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}