// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
//
// import '../../../app/localization/localization_extension.dart';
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
//     if (widget.initialProfile != null) return widget.initialProfile;
//     return context.read<MatchRepository>().getProfileDetail(widget.profileId);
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
//   @override
//   Widget build(BuildContext context) {
//     final scheme = Theme.of(context).colorScheme;
//     return Scaffold(
//       body: FutureBuilder<ProfileModel?>(
//         future: _profile,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           if (snapshot.hasError) {
//             return Center(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const Icon(Icons.cloud_off_outlined, size: 52),
//                   const SizedBox(height: 12),
//                   Text(context.tr('profile_load_failed')),
//                   TextButton(
//                     onPressed: () => setState(() => _profile = _loadProfile()),
//                     child: Text(context.tr('try_again')),
//                   ),
//                 ],
//               ),
//             );
//           }
//           final p = snapshot.data;
//           if (p == null) {
//             return Center(child: Text(context.tr('profile_not_found')));
//           }
//
//           final age = _age(p.birthDate);
//           return CustomScrollView(
//             physics: const BouncingScrollPhysics(),
//             slivers: [
//               SliverAppBar(
//                 expandedHeight: 480,
//                 pinned: true,
//                 stretch: true,
//                 backgroundColor: scheme.surface,
//                 foregroundColor: scheme.onSurface,
//                 flexibleSpace: FlexibleSpaceBar(
//                   stretchModes: const [
//                     StretchMode.zoomBackground,
//                     StretchMode.blurBackground,
//                   ],
//                   background: Stack(
//                     fit: StackFit.expand,
//                     children: [
//                       Hero(
//                         tag: 'profile-${p.id}',
//                         child: ProfilePortrait(
//                           profileId: p.id,
//                           name: p.name,
//                           gender: p.gender,
//                           width: MediaQuery.sizeOf(context).width,
//                           height: 480,
//                           borderRadius: 0,
//                         ),
//                       ),
//                       const DecoratedBox(
//                         decoration: BoxDecoration(
//                           gradient: LinearGradient(
//                             begin: Alignment.topCenter,
//                             end: Alignment.bottomCenter,
//                             colors: [
//                               Color(0x00000000),
//                               Color(0x26000000),
//                               Color(0xD9000000),
//                             ],
//                             stops: [0, .48, 1],
//                           ),
//                         ),
//                       ),
//                       SafeArea(
//                         child: Padding(
//                           padding: const EdgeInsets.fromLTRB(22, 78, 22, 24),
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.end,
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 9,
//                                   vertical: 5,
//                                 ),
//                                 decoration: BoxDecoration(
//                                   color: Colors.black.withValues(alpha: .45),
//                                   borderRadius: BorderRadius.circular(99),
//                                 ),
//                                 child: Text(
//                                   context.tr('representative_photo'),
//                                   style: const TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 10,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                               ),
//                               const SizedBox(height: 10),
//                               Text(
//                                 p.name,
//                                 style: const TextStyle(
//                                   color: Colors.white,
//                                   fontSize: 36,
//                                   fontWeight: FontWeight.w700,
//                                   letterSpacing: -1.2,
//                                 ),
//                               ),
//                               const SizedBox(height: 9),
//                               Wrap(
//                                 spacing: 7,
//                                 runSpacing: 7,
//                                 children: [
//                                   _HeaderChip(
//                                     icon: Icons.cake_outlined,
//                                     text: '$age ${context.tr('years')}',
//                                   ),
//                                   _HeaderChip(
//                                     icon: Icons.location_on_outlined,
//                                     text: p.city ?? p.village,
//                                   ),
//                                   _HeaderChip(
//                                     icon: Icons.badge_outlined,
//                                     text:
//                                         p.registrationCode ??
//                                         context.tr('registered'),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               SliverPadding(
//                 padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
//                 sliver: SliverList(
//                   delegate: SliverChildListDelegate([
//                     _Entrance(delay: 0, child: _StatusStrip(profile: p)),
//                     const SizedBox(height: 12),
//                     _Entrance(
//                       delay: 80,
//                       child: _SectionCard(
//                         title: context.tr('profile_information'),
//                         icon: Icons.person_outline_rounded,
//                         children: [
//                           _DetailTile(
//                             context.tr('age_label'),
//                             '$age ${context.tr('years')}',
//                           ),
//                           _DetailTile(
//                             context.tr('gender'),
//                             p.gender == 'female'
//                                 ? context.tr('girl')
//                                 : p.gender == 'male'
//                                 ? context.tr('boy')
//                                 : p.gender,
//                           ),
//                           _DetailTile(
//                             context.tr('date_of_birth'),
//                             MaterialLocalizations.of(
//                               context,
//                             ).formatMediumDate(p.birthDate),
//                           ),
//                           if (p.birthPlace != null)
//                             _DetailTile(
//                               context.tr('birth_place_label'),
//                               p.birthPlace!,
//                             ),
//                           if (p.birthTime != null)
//                             _DetailTile(
//                               context.tr('birth_time_label'),
//                               p.birthTime!,
//                             ),
//                           if (p.height != null)
//                             _DetailTile(context.tr('height_label'), p.height!),
//                           if (p.weight != null)
//                             _DetailTile(context.tr('weight_label'), p.weight!),
//                           if (p.complexion != null)
//                             _DetailTile(
//                               context.tr('complexion_label'),
//                               p.complexion!,
//                             ),
//                           if (p.disability != null)
//                             _DetailTile(
//                               context.tr('disability_support'),
//                               p.disability!,
//                             ),
//                         ],
//                       ),
//                     ),
//                     _Entrance(
//                       delay: 140,
//                       child: _SectionCard(
//                         title: context.tr('education_occupation'),
//                         icon: Icons.work_outline_rounded,
//                         children: [
//                           if (p.education != null)
//                             _DetailTile(
//                               context.tr('education_label'),
//                               p.education!,
//                             ),
//                           if (p.occupation != null)
//                             _DetailTile(
//                               context.tr('occupation'),
//                               p.occupation!,
//                             ),
//                           _DetailTile(
//                             context.tr('manglik_label'),
//                             p.manglik == 'yes'
//                                 ? context.tr('yes')
//                                 : context.tr('not_manglik'),
//                           ),
//                         ],
//                       ),
//                     ),
//                     _Entrance(
//                       delay: 200,
//                       child: _SectionCard(
//                         title: context.tr('family_details'),
//                         icon: Icons.family_restroom_rounded,
//                         children: [
//                           if (p.fatherName != null)
//                             _DetailTile(
//                               context.tr('father_label'),
//                               p.fatherName!,
//                             ),
//                           if (p.guardianName != null)
//                             _DetailTile(
//                               context.tr('guardian_label'),
//                               p.guardianName!,
//                             ),
//                           _DetailTile(context.tr('village_label'), p.village),
//                           if (p.city != null)
//                             _DetailTile(context.tr('city_label'), p.city!),
//                           _DetailTile(
//                             context.tr('paternal_gotra'),
//                             p.paternalGotra ??
//                                 (p.gotras.isNotEmpty
//                                     ? p.gotras.first
//                                     : context.tr('not_provided')),
//                           ),
//                           _DetailTile(
//                             context.tr('maternal_gotra'),
//                             p.maternalGotra ?? context.tr('not_provided'),
//                           ),
//                         ],
//                       ),
//                     ),
//                     _Entrance(
//                       delay: 260,
//                       child: _SectionCard(
//                         title: context.tr('registration'),
//                         icon: Icons.badge_outlined,
//                         children: [
//                           _DetailTile(
//                             context.tr('registration_code'),
//                             p.registrationCode ?? context.tr('not_generated'),
//                           ),
//                           _DetailTile(
//                             context.tr('category_label'),
//                             context.tr(p.category),
//                           ),
//                           _DetailTile(
//                             context.tr('profile_type'),
//                             p.maritalStatus == 'remarriage'
//                                 ? context.tr('remarriage')
//                                 : context.tr('engagement'),
//                           ),
//                           _DetailTile(
//                             context.tr('profile_status'),
//                             p.relationshipCompleted
//                                 ? context.tr('relationship_completed_status')
//                                 : context.tr('active_for_matching'),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Container(
//                       margin: const EdgeInsets.only(bottom: 14),
//                       child: Row(
//                         children: [
//                           Expanded(
//                             child: FilledButton.icon(
//                               onPressed: _interestSent || _sendingInterest
//                                   ? null
//                                   : () async {
//                                       setState(() => _sendingInterest = true);
//                                       final messenger = ScaffoldMessenger.of(
//                                         context,
//                                       );
//                                       final sentText = context.tr(
//                                         'interest_request_sent',
//                                       );
//                                       final failedText = context.tr(
//                                         'profile_action_failed',
//                                       );
//                                       try {
//                                         await context
//                                             .read<MatchRepository>()
//                                             .sendInterest(p.id);
//                                         if (!mounted) return;
//                                         setState(() => _interestSent = true);
//                                         messenger.showSnackBar(
//                                           SnackBar(content: Text(sentText)),
//                                         );
//                                       } catch (_) {
//                                         if (!mounted) return;
//                                         messenger.showSnackBar(
//                                           SnackBar(content: Text(failedText)),
//                                         );
//                                       } finally {
//                                         if (mounted) {
//                                           setState(
//                                             () => _sendingInterest = false,
//                                           );
//                                         }
//                                       }
//                                     },
//                               icon: Icon(
//                                 _sendingInterest
//                                     ? Icons.hourglass_top_rounded
//                                     : _interestSent
//                                     ? Icons.check_circle
//                                     : Icons.favorite_outline,
//                               ),
//                               label: Text(
//                                 _interestSent
//                                     ? context.tr('interest_sent_label')
//                                     : context.tr('send_interest_label'),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           Expanded(
//                             child: OutlinedButton.icon(
//                               onPressed: _blocked || _updatingBlocklist
//                                   ? null
//                                   : () async {
//                                       setState(() => _updatingBlocklist = true);
//                                       final messenger = ScaffoldMessenger.of(
//                                         context,
//                                       );
//                                       final blockedText = context.tr(
//                                         'profile_blocked',
//                                       );
//                                       final failedText = context.tr(
//                                         'profile_action_failed',
//                                       );
//                                       try {
//                                         final repo = context
//                                             .read<ProfileRepository>();
//                                         final ids = await repo.getBlocklist();
//                                         await repo.updateBlocklist(
//                                           {...ids, p.id}.toList(),
//                                         );
//                                         if (!mounted) return;
//                                         setState(() => _blocked = true);
//                                         messenger.showSnackBar(
//                                           SnackBar(content: Text(blockedText)),
//                                         );
//                                       } catch (_) {
//                                         if (!mounted) return;
//                                         messenger.showSnackBar(
//                                           SnackBar(content: Text(failedText)),
//                                         );
//                                       } finally {
//                                         if (mounted) {
//                                           setState(
//                                             () => _updatingBlocklist = false,
//                                           );
//                                         }
//                                       }
//                                     },
//                               icon: Icon(
//                                 _updatingBlocklist
//                                     ? Icons.hourglass_top_rounded
//                                     : _blocked
//                                     ? Icons.block
//                                     : Icons.block_outlined,
//                               ),
//                               label: Text(
//                                 _blocked
//                                     ? context.tr('blocked')
//                                     : context.tr('block_profile'),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     _NoticeCard(
//                       icon: Icons.family_restroom_outlined,
//                       title: context.tr('family_elders_contact'),
//                       message: context.tr('family_elders_contact_body'),
//                     ),
//                     _NoticeCard(
//                       icon: Icons.verified_user_outlined,
//                       title: context.tr('user_responsibility'),
//                       message: context.tr('user_responsibility_body'),
//                     ),
//                     _NoticeCard(
//                       icon: Icons.lock_outline_rounded,
//                       title: context.tr('mobile_privacy'),
//                       message: context.tr('mobile_privacy_body'),
//                     ),
//                   ]),
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }
//
// class _HeaderChip extends StatelessWidget {
//   const _HeaderChip({required this.icon, required this.text});
//   final IconData icon;
//   final String text;
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
//       decoration: BoxDecoration(
//         color: Colors.black.withValues(alpha: .48),
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 14, color: Colors.white),
//           const SizedBox(width: 5),
//           Text(
//             text,
//             style: TextStyle(
//               color: Colors.white,
//               fontWeight: FontWeight.w600,
//               fontSize: 11,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _Entrance extends StatelessWidget {
//   const _Entrance({required this.delay, required this.child});
//   final int delay;
//   final Widget child;
//
//   @override
//   Widget build(BuildContext context) => TweenAnimationBuilder<double>(
//     tween: Tween(begin: 0, end: 1),
//     duration: Duration(milliseconds: 480 + delay),
//     curve: Curves.easeOutCubic,
//     builder: (context, value, _) => Opacity(
//       opacity: value,
//       child: Transform.translate(
//         offset: Offset(0, 16 * (1 - value)),
//         child: child,
//       ),
//     ),
//   );
// }
//
// class _StatusStrip extends StatelessWidget {
//   const _StatusStrip({required this.profile});
//   final ProfileModel profile;
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         children: [
//           Container(
//             width: 46,
//             height: 46,
//             decoration: BoxDecoration(
//               color: colors.primaryContainer,
//               borderRadius: BorderRadius.circular(16),
//             ),
//             child: Icon(Icons.auto_awesome_rounded, color: colors.primary),
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   context.tr('suitable_profile'),
//                   style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//                 const SizedBox(height: 3),
//                 Text(
//                   profile.relationshipCompleted
//                       ? context.tr('relationship_marked_completed')
//                       : context.tr('matching_category_active'),
//                   style: TextStyle(
//                     color: Theme.of(context).colorScheme.onSurfaceVariant,
//                     fontSize: 13,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _SectionCard extends StatelessWidget {
//   const _SectionCard({
//     required this.title,
//     required this.icon,
//     required this.children,
//   });
//   final String title;
//   final IconData icon;
//   final List<Widget> children;
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     return Container(
//       margin: const EdgeInsets.only(bottom: 14),
//       padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
//       decoration: BoxDecoration(
//         color: colors.surfaceContainerLow,
//         borderRadius: BorderRadius.circular(26),
//         boxShadow: [
//           BoxShadow(
//             color: colors.shadow.withValues(alpha: .07),
//             blurRadius: 24,
//             offset: const Offset(0, 10),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: 34,
//                 height: 34,
//                 decoration: BoxDecoration(
//                   color: colors.primaryContainer.withValues(alpha: .7),
//                   borderRadius: BorderRadius.circular(11),
//                 ),
//                 child: Icon(icon, size: 18, color: colors.primary),
//               ),
//               const SizedBox(width: 10),
//               Text(
//                 title,
//                 style: Theme.of(
//                   context,
//                 ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
//               ),
//             ],
//           ),
//           const SizedBox(height: 8),
//           ...children,
//         ],
//       ),
//     );
//   }
// }
//
// class _DetailTile extends StatelessWidget {
//   const _DetailTile(this.label, this.value);
//   final String label;
//   final String value;
//   @override
//   Widget build(BuildContext context) => Padding(
//     padding: const EdgeInsets.symmetric(vertical: 9),
//     child: Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Expanded(
//           flex: 5,
//           child: Text(
//             label,
//             style: TextStyle(
//               color: Theme.of(context).colorScheme.onSurfaceVariant,
//             ),
//           ),
//         ),
//         Expanded(
//           flex: 7,
//           child: Text(
//             value,
//             textAlign: TextAlign.right,
//             style: const TextStyle(fontWeight: FontWeight.w700),
//           ),
//         ),
//       ],
//     ),
//   );
// }
//
// class _NoticeCard extends StatelessWidget {
//   const _NoticeCard({
//     required this.icon,
//     required this.title,
//     required this.message,
//   });
//   final IconData icon;
//   final String title;
//   final String message;
//   @override
//   Widget build(BuildContext context) => Container(
//     margin: const EdgeInsets.only(bottom: 14),
//     padding: const EdgeInsets.symmetric(vertical: 10),
//     child: Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
//         const SizedBox(width: 12),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 title,
//                 style: Theme.of(
//                   context,
//                 ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
//               ),
//               const SizedBox(height: 5),
//               Text(
//                 message,
//                 style: TextStyle(
//                   height: 1.45,
//                   color: Theme.of(context).colorScheme.onSurfaceVariant,
//                   fontSize: 13,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );
// }
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/widgets/profile_portrait.dart';
import '../../profile/domain/profile_models.dart';
import '../../profile/data/profile_repository.dart';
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
  bool _interestSent = false;
  bool _blocked = false;
  bool _sendingInterest = false;
  bool _updatingBlocklist = false;

  @override
  void initState() {
    super.initState();
    _profile = _loadProfile();
  }

  Future<ProfileModel?> _loadProfile() async {
    if (widget.initialProfile != null) return widget.initialProfile;
    return context.read<MatchRepository>().getProfileDetail(widget.profileId);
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

  Future<void> _sendInterest(ProfileModel p) async {
    if (_interestSent || _sendingInterest) return;
    setState(() => _sendingInterest = true);
    final messenger = ScaffoldMessenger.of(context);
    final ok = context.tr('interest_request_sent');
    final fail = context.tr('profile_action_failed');
    try {
      await context.read<MatchRepository>().sendInterest(p.id);
      if (!mounted) return;
      setState(() => _interestSent = true);
      messenger.showSnackBar(SnackBar(content: Text(ok)));
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(fail)));
    } finally {
      if (mounted) setState(() => _sendingInterest = false);
    }
  }

  Future<void> _block(ProfileModel p) async {
    if (_blocked || _updatingBlocklist) return;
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
      messenger.showSnackBar(SnackBar(content: Text(ok)));
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(fail)));
    } finally {
      if (mounted) setState(() => _updatingBlocklist = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return FutureBuilder<ProfileModel?>(
      future: _profile,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.primary,
                ),
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: _ErrorView(
              message: context.tr('profile_load_failed'),
              onRetry: () => setState(() => _profile = _loadProfile()),
            ),
          );
        }
        final p = snapshot.data;
        if (p == null) {
          return Scaffold(
            body: Center(child: Text(context.tr('profile_not_found'))),
          );
        }
        final age = _age(p.birthDate);

        return Scaffold(
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _HeroSliver(profile: p, age: age),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 130),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _Entrance(
                      delay: 0,
                      child: _StatusRow(profile: p),
                    ),
                    const SizedBox(height: 22),
                    _Entrance(
                      delay: 60,
                      child: _FactsGrid(profile: p, age: age),
                    ),
                    const SizedBox(height: 24),
                    _Entrance(
                      delay: 120,
                      child: _Section(
                        title: context.tr('profile_information'),
                        items: [
                          if (p.birthPlace != null)
                            _Kv(context.tr('birth_place_label'), p.birthPlace!),
                          if (p.birthTime != null)
                            _Kv(context.tr('birth_time_label'), p.birthTime!),
                          if (p.height != null)
                            _Kv(context.tr('height_label'), p.height!),
                          if (p.weight != null)
                            _Kv(context.tr('weight_label'), p.weight!),
                          if (p.complexion != null)
                            _Kv(context.tr('complexion_label'), p.complexion!),
                          if (p.disability != null)
                            _Kv(context.tr('disability_support'), p.disability!),
                          _Kv(
                            context.tr('manglik_label'),
                            p.manglik == 'yes'
                                ? context.tr('yes')
                                : context.tr('not_manglik'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _Entrance(
                      delay: 180,
                      child: _Section(
                        title: context.tr('education_occupation'),
                        items: [
                          if (p.education != null)
                            _Kv(context.tr('education_label'), p.education!),
                          if (p.occupation != null)
                            _Kv(context.tr('occupation'), p.occupation!),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _Entrance(
                      delay: 240,
                      child: _Section(
                        title: context.tr('family_details'),
                        items: [
                          if (p.fatherName != null)
                            _Kv(context.tr('father_label'), p.fatherName!),
                          if (p.guardianName != null)
                            _Kv(context.tr('guardian_label'), p.guardianName!),
                          _Kv(context.tr('village_label'), p.village),
                          if (p.city != null)
                            _Kv(context.tr('city_label'), p.city!),
                          _Kv(
                            context.tr('paternal_gotra'),
                            p.paternalGotra ??
                                (p.gotras.isNotEmpty
                                    ? p.gotras.first
                                    : context.tr('not_provided')),
                          ),
                          _Kv(
                            context.tr('maternal_gotra'),
                            p.maternalGotra ?? context.tr('not_provided'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _Entrance(
                      delay: 300,
                      child: _Section(
                        title: context.tr('registration'),
                        items: [
                          _Kv(
                            context.tr('registration_code'),
                            p.registrationCode ?? context.tr('not_generated'),
                          ),
                          _Kv(context.tr('category_label'),
                              context.tr(p.category)),
                          _Kv(
                            context.tr('profile_type'),
                            p.maritalStatus == 'remarriage'
                                ? context.tr('remarriage')
                                : context.tr('engagement'),
                          ),
                          _Kv(
                            context.tr('profile_status'),
                            p.relationshipCompleted
                                ? context.tr('relationship_completed_status')
                                : context.tr('active_for_matching'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    _Entrance(
                      delay: 360,
                      child: _NoticeGroup(),
                    ),
                  ]),
                ),
              ),
            ],
          ),
          bottomNavigationBar: _ActionDock(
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

/* ------------------------------------------------------------------ */
/*  Hero sliver                                                       */
/* ------------------------------------------------------------------ */

class _HeroSliver extends StatelessWidget {
  const _HeroSliver({required this.profile, required this.age});
  final ProfileModel profile;
  final int age;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SliverAppBar(
      expandedHeight: 500,
      pinned: true,
      stretch: true,
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leadingWidth: 68,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: _GlassButton(
          icon: Icons.arrow_back_rounded,
          onTap: () => Navigator.of(context).maybePop(),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [
          StretchMode.zoomBackground,
          StretchMode.blurBackground,
        ],
        background: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'profile-${profile.id}',
              child: ProfilePortrait(
                profileId: profile.id,
                name: profile.name,
                gender: profile.gender,
                width: MediaQuery.sizeOf(context).width,
                height: 500,
                borderRadius: 0,
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.surface.withValues(alpha: .0),
                    colors.surface.withValues(alpha: .55),
                    colors.surface,
                  ],
                  stops: const [0, .62, 1],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.3,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          '$age ${context.tr('years')}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Container(
                            width: 3,
                            height: 3,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.onSurfaceVariant
                                  .withValues(alpha: .6),
                            ),
                          ),
                        ),
                        Flexible(
                          child: Text(
                            profile.city ?? profile.village,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.icon, this.onTap});
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface.withValues(alpha: .7),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 20, color: colors.onSurface),
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/*  Status pills                                                      */
/* ------------------------------------------------------------------ */

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.profile});
  final ProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _Chip(
          icon: Icons.auto_awesome_rounded,
          text: context.tr('suitable_profile'),
          bg: colors.primary,
          fg: colors.onPrimary,
        ),
        _Chip(
          icon: Icons.badge_outlined,
          text: profile.registrationCode ?? context.tr('not_generated'),
          bg: colors.surfaceContainerHighest,
          fg: colors.onSurface,
        ),
        _Chip(
          icon: profile.relationshipCompleted
              ? Icons.check_circle_rounded
              : Icons.radio_button_checked_rounded,
          text: profile.relationshipCompleted
              ? context.tr('relationship_completed_status')
              : context.tr('active_for_matching'),
          bg: colors.surfaceContainerHighest,
          fg: colors.onSurfaceVariant,
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.icon,
    required this.text,
    required this.bg,
    required this.fg,
  });
  final IconData icon;
  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: .1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/*  Facts grid — three stat blocks                                    */
/* ------------------------------------------------------------------ */

class _FactsGrid extends StatelessWidget {
  const _FactsGrid({required this.profile, required this.age});
  final ProfileModel profile;
  final int age;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _FactCard(
            icon: Icons.cake_outlined,
            label: context.tr('age_label'),
            value: '$age',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _FactCard(
            icon: Icons.wc_rounded,
            label: context.tr('gender'),
            value: profile.gender == 'female'
                ? context.tr('girl')
                : profile.gender == 'male'
                ? context.tr('boy')
                : profile.gender,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _FactCard(
            icon: Icons.location_on_outlined,
            label: context.tr('city_label'),
            value: profile.city ?? profile.village,
          ),
        ),
      ],
    );
  }
}

class _FactCard extends StatelessWidget {
  const _FactCard({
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: .4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: colors.primary),
          const SizedBox(height: 14),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              letterSpacing: .2,
            ),
          ),
        ],
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/*  Section — hairline card with labeled rows                         */
/* ------------------------------------------------------------------ */

class _Kv {
  const _Kv(this.k, this.v);
  final String k;
  final String v;
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.items});
  final String title;
  final List<_Kv> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w800,
              letterSpacing: .8,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: .4),
            ),
          ),
          child: Column(
            children: items.asMap().entries.map((entry) {
              final i = entry.key;
              final item = entry.value;
              final isLast = i == items.length - 1;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Text(
                            item.k,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 7,
                          child: Text(
                            item.v,
                            textAlign: TextAlign.right,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 16,
                      endIndent: 16,
                      color: colors.outlineVariant.withValues(alpha: .3),
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

/* ------------------------------------------------------------------ */
/*  Notices                                                           */
/* ------------------------------------------------------------------ */

class _NoticeGroup extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final notices = [
      (Icons.family_restroom_outlined, 'family_elders_contact',
      'family_elders_contact_body'),
      (Icons.verified_user_outlined, 'user_responsibility',
      'user_responsibility_body'),
      (Icons.lock_outline_rounded, 'mobile_privacy', 'mobile_privacy_body'),
    ];
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            context.tr('privacy_and_safety'),
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w800,
              letterSpacing: .8,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: .4),
            ),
          ),
          child: Column(
            children: notices.asMap().entries.map((entry) {
              final i = entry.key;
              final (icon, title, body) = entry.value;
              final isLast = i == notices.length - 1;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icon, size: 17, color: colors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.tr(title),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                context.tr(body),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Divider(
                      height: 1,
                      color: colors.outlineVariant.withValues(alpha: .3),
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

/* ------------------------------------------------------------------ */
/*  Bottom action dock — always visible                               */
/* ------------------------------------------------------------------ */

class _ActionDock extends StatelessWidget {
  const _ActionDock({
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
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: .4),
          ),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(alpha: .1),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            // Block icon button
            Material(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: blocked || blocking ? null : onBlock,
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: 52,
                  height: 52,
                  child: Icon(
                    blocking
                        ? Icons.hourglass_top_rounded
                        : blocked
                        ? Icons.block
                        : Icons.block_outlined,
                    size: 20,
                    color: blocked || blocking
                        ? colors.onSurfaceVariant.withValues(alpha: .5)
                        : colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Interest button
            Expanded(
              child: Material(
                color: interestSent
                    ? colors.surfaceContainerHighest
                    : colors.primary,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: interestSent || sending ? null : onSendInterest,
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 52,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          sending
                              ? Icons.hourglass_top_rounded
                              : interestSent
                              ? Icons.check_circle_rounded
                              : Icons.favorite_rounded,
                          size: 18,
                          color: interestSent
                              ? colors.onSurfaceVariant
                              : colors.onPrimary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          interestSent
                              ? context.tr('interest_sent_label')
                              : context.tr('send_interest_label'),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: interestSent
                                ? colors.onSurfaceVariant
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
    );
  }
}

/* ------------------------------------------------------------------ */
/*  Entrance                                                          */
/* ------------------------------------------------------------------ */

class _Entrance extends StatelessWidget {
  const _Entrance({required this.delay, required this.child});
  final int delay;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 400 + delay),
    curve: Curves.easeOutCubic,
    builder: (context, value, _) => Opacity(
      opacity: value,
      child: Transform.translate(
        offset: Offset(0, 12 * (1 - value)),
        child: child,
      ),
    ),
  );
}

/* ------------------------------------------------------------------ */
/*  Error                                                             */
/* ------------------------------------------------------------------ */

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
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: .08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.cloud_off_outlined,
              size: 26,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(message),
          TextButton(
            onPressed: onRetry,
            child: Text(context.tr('try_again')),
          ),
        ],
      ),
    );
  }
}