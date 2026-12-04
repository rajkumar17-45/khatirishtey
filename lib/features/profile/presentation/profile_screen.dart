// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';
//
// import '../../../app/localization/locale_controller.dart';
// import '../../../app/localization/localization_extension.dart';
// import '../../../app/theme/theme_controller.dart';
// import '../../../core/widgets/app_state_widgets.dart';
// import '../../../features/auth/data/auth_repository.dart';
// import '../data/profile_repository.dart';
// import '../domain/profile_models.dart';
//
// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({super.key});
//
//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }
//
// class _ProfileScreenState extends State<ProfileScreen>
//     with SingleTickerProviderStateMixin {
//   late final AnimationController _entranceController;
//   late final Future<ProfileModel> _profile;
//   late final Future<Map<String, dynamic>> _membership;
//   bool? _relationshipCompleted;
//   bool? _profileHidden;
//   bool _signingOut = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _profile = context.read<ProfileRepository>().getProfile();
//     _membership = context.read<ProfileRepository>().getMembershipStatus();
//     _entranceController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 900),
//     )..forward();
//   }
//
//   @override
//   void dispose() {
//     _entranceController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _setRelationshipCompleted(bool value) async {
//     final previous =
//         _relationshipCompleted ?? (await _profile).relationshipCompleted;
//     if (!mounted) return;
//     setState(() => _relationshipCompleted = value);
//     try {
//       await context.read<ProfileRepository>().completeRelationship(value);
//     } catch (_) {
//       if (!mounted) return;
//       setState(() => _relationshipCompleted = previous);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(context.tr('setting_update_failed'))),
//       );
//     }
//   }
//
//   Future<void> _showProfileSwitcher() async {
//     final repository = context.read<ProfileRepository>();
//     await showModalBottomSheet<void>(
//       context: context,
//       showDragHandle: true,
//       builder: (sheetContext) => SafeArea(
//         child: FutureBuilder<List<ProfileModel>>(
//           future: repository.getAssociatedProfiles(),
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const Padding(
//                 padding: EdgeInsets.all(24),
//                 child: Center(child: CircularProgressIndicator()),
//               );
//             }
//             if (snapshot.hasError) {
//               return Padding(
//                 padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
//                 child: SizedBox(
//                   height: 180,
//                   child: AppErrorState(
//                     message: context.tr('associated_profiles_unavailable'),
//                     onRetry: () {
//                       Navigator.of(sheetContext).pop();
//                       _showProfileSwitcher();
//                     },
//                   ),
//                 ),
//               );
//             }
//             final profiles = snapshot.data ?? const <ProfileModel>[];
//             return Padding(
//               padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     context.tr('switch_profile'),
//                     style: Theme.of(context).textTheme.titleLarge,
//                   ),
//                   const SizedBox(height: 12),
//                   if (profiles.isEmpty)
//                     Padding(
//                       padding: const EdgeInsets.symmetric(vertical: 20),
//                       child: Text(context.tr('no_linked_profiles')),
//                     ),
//                   for (final profile in profiles)
//                     ListTile(
//                       contentPadding: EdgeInsets.zero,
//                       leading: const CircleAvatar(
//                         child: Icon(Icons.person_outline),
//                       ),
//                       title: Text(profile.name),
//                       subtitle: Text(profile.registrationCode ?? profile.id),
//                       trailing: const Icon(Icons.chevron_right),
//                       onTap: () async {
//                         final navigator = Navigator.of(sheetContext);
//                         final messenger = ScaffoldMessenger.of(context);
//                         final switchFailure = context.tr(
//                           'profile_switch_failed',
//                         );
//                         try {
//                           await repository.switchProfile(profile.id);
//                           if (!mounted) return;
//                           navigator.pop();
//                           setState(() => _profile = repository.getProfile());
//                         } catch (_) {
//                           if (!mounted) return;
//                           messenger.showSnackBar(
//                             SnackBar(content: Text(switchFailure)),
//                           );
//                         }
//                       },
//                     ),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
//
//   Future<void> _setProfileHidden(bool hidden) async {
//     final previous = _profileHidden ?? (await _profile).hidden;
//     if (!mounted) return;
//     setState(() => _profileHidden = hidden);
//     try {
//       await context.read<ProfileRepository>().setProfileHidden(hidden);
//     } catch (_) {
//       if (!mounted) return;
//       setState(() => _profileHidden = previous);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(context.tr('setting_update_failed'))),
//       );
//     }
//   }
//
//   Future<void> _signOut() async {
//     setState(() => _signingOut = true);
//     try {
//       await context.read<AuthRepository>().logout();
//       if (mounted) context.go('/login');
//     } catch (_) {
//       if (!mounted) return;
//       setState(() => _signingOut = false);
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text(context.tr('sign_out_failed'))));
//     }
//   }
//
//   Future<void> _showSupportNotConfigured() => showDialog<void>(
//     context: context,
//     builder: (context) => AlertDialog(
//       icon: const Icon(Icons.support_agent_rounded),
//       title: Text(context.tr('support_not_configured_title')),
//       content: Text(context.tr('support_not_configured_body')),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.of(context).pop(),
//           child: Text(context.tr('close')),
//         ),
//       ],
//     ),
//   );
//
//   String _membershipLabel(
//     BuildContext context,
//     Map<String, dynamic> membership,
//   ) {
//     final active = membership['active'];
//     if (active is! bool) return context.tr('membership_pending_title');
//     if (!active) return context.tr('membership_inactive');
//     final end = DateTime.tryParse(
//       membership['membershipEnd']?.toString() ?? '',
//     );
//     if (end == null) return context.tr('membership_active');
//     final date = MaterialLocalizations.of(context).formatMediumDate(end);
//     return context.tr('membership_until', params: {'date': date});
//   }
//
//   Widget _entrance(int index, Widget child) {
//     final start = (index * .08).clamp(0.0, 1.0).toDouble();
//     final end = (start + .6).clamp(0.0, 1.0).toDouble();
//     final animation = CurvedAnimation(
//       parent: _entranceController,
//       curve: Interval(start, end, curve: Curves.easeOutCubic),
//     );
//     return FadeTransition(
//       opacity: animation,
//       child: SlideTransition(
//         position: Tween<Offset>(
//           begin: const Offset(0, .03),
//           end: Offset.zero,
//         ).animate(animation),
//         child: child,
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final locale = context.watch<LocaleController>().locale;
//     final themeMode = context.watch<ThemeController>().themeMode;
//     final colors = Theme.of(context).colorScheme;
//     final width = (MediaQuery.sizeOf(context).width - 40)
//         .clamp(0.0, 640.0)
//         .toDouble();
//
//     return ListView(
//       padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
//       children: [
//         Center(
//           child: SizedBox(
//             width: width,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // ── Dashboard header ─────────────────────────────────
//                 _entrance(
//                   0,
//                   FutureBuilder<ProfileModel>(
//                     future: _profile,
//                     builder: (context, pSnap) =>
//                         FutureBuilder<Map<String, dynamic>>(
//                           future: _membership,
//                           builder: (context, mSnap) => _DashboardHeader(
//                             name: pSnap.data?.name ?? '',
//                             code:
//                                 pSnap.data?.registrationCode ??
//                                 pSnap.data?.id ??
//                                 '',
//                             membershipLabel: mSnap.hasError
//                                 ? context.tr('membership_load_failed')
//                                 : !mSnap.hasData
//                                 ? context.tr('loading')
//                                 : _membershipLabel(context, mSnap.data!),
//                             membershipActive: mSnap.data?['active'] == true,
//                             onTap: () => context.push('/profile-edit'),
//                             onMembershipTap: () => context.push('/membership'),
//                           ),
//                         ),
//                   ),
//                 ),
//                 const SizedBox(height: 26),
//
//                 // ── Preferences ──────────────────────────────────────
//                 _entrance(
//                   1,
//                   _SectionLabel(
//                     title: context.tr('preferences'),
//                     subtitle: context.tr('settings_personalize'),
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 _entrance(
//                   2,
//                   _PreferencesCard(
//                     languageCode: locale.languageCode,
//                     themeMode: themeMode,
//                   ),
//                 ),
//                 const SizedBox(height: 26),
//
//                 // ── Quick actions (2-col tile grid) ──────────────────
//                 _entrance(
//                   3,
//                   _SectionLabel(title: context.tr('account_profile')),
//                 ),
//                 const SizedBox(height: 12),
//                 _entrance(
//                   4,
//                   Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Expanded(
//                         child: Column(
//                           children: [
//                             _ActionTile(
//                               icon: Icons.assignment_ind_outlined,
//                               title: context.tr('registration_title'),
//                               onTap: () => context.push('/registration-flow'),
//                             ),
//                             const SizedBox(height: 10),
//                             _ActionTile(
//                               icon: Icons.switch_account_outlined,
//                               title: context.tr('switch_profile'),
//                               onTap: _showProfileSwitcher,
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: Column(
//                           children: [
//                             _ActionTile(
//                               icon: Icons.tune_rounded,
//                               title: context.tr('partner_preferences'),
//                               onTap: () => context.push('/partner-preferences'),
//                             ),
//                             const SizedBox(height: 10),
//                             _ActionTile(
//                               icon: Icons.shield_outlined,
//                               title: context.tr('privacy_safety'),
//                               onTap: () => context.push('/privacy-policy'),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 26),
//
//                 // ── Toggles ──────────────────────────────────────────
//                 _entrance(
//                   5,
//                   _SectionLabel(title: context.tr('membership_relationship')),
//                 ),
//                 const SizedBox(height: 12),
//                 _entrance(
//                   6,
//                   _ToggleGroup(
//                     children: [
//                       FutureBuilder<ProfileModel>(
//                         future: _profile,
//                         builder: (context, snapshot) => _ToggleRow(
//                           icon: Icons.visibility_off_outlined,
//                           title: context.tr('hide_profile'),
//                           subtitle: context.tr('hide_profile_hint'),
//                           value:
//                               _profileHidden ?? snapshot.data?.hidden ?? false,
//                           enabled: snapshot.hasData,
//                           onChanged: _setProfileHidden,
//                         ),
//                       ),
//                       FutureBuilder<ProfileModel>(
//                         future: _profile,
//                         builder: (context, snapshot) => _ToggleRow(
//                           icon: Icons.favorite_outline_rounded,
//                           title: context.tr('relationship_completed'),
//                           subtitle: context.tr('relationship_completed_hint'),
//                           value:
//                               _relationshipCompleted ??
//                               snapshot.data?.relationshipCompleted ??
//                               false,
//                           enabled: snapshot.hasData,
//                           onChanged: _setRelationshipCompleted,
//                           isLast: true,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 26),
//
//                 // ── Support & safety ─────────────────────────────────
//                 _entrance(7, _SectionLabel(title: context.tr('trust_support'))),
//                 const SizedBox(height: 12),
//                 _entrance(
//                   8,
//                   _LinkGroup(
//                     children: [
//                       _LinkRow(
//                         icon: Icons.block_outlined,
//                         title: context.tr('blocklist'),
//                         subtitle: context.tr('blocklist_hint'),
//                         onTap: () => context.push('/blocklist'),
//                       ),
//                       _LinkRow(
//                         icon: Icons.info_outline_rounded,
//                         title: context.tr('responsibility_disclaimer'),
//                         subtitle: context.tr('responsibility_hint'),
//                         onTap: () => context.push('/disclaimer'),
//                       ),
//                       _LinkRow(
//                         icon: Icons.chat_outlined,
//                         title: context.tr('whatsapp_support'),
//                         subtitle: context.tr('support_description'),
//                         onTap: _showSupportNotConfigured,
//                       ),
//                       _LinkRow(
//                         icon: Icons.email_outlined,
//                         title: context.tr('email_support'),
//                         subtitle: context.tr('support_description'),
//                         onTap: _showSupportNotConfigured,
//                         isLast: true,
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 26),
//
//                 // ── Sign out ─────────────────────────────────────────
//                 _entrance(
//                   9,
//                   _SignOutCard(
//                     signingOut: _signingOut,
//                     onTap: _signingOut ? null : _signOut,
//                   ),
//                 ),
//                 const SizedBox(height: 28),
//                 Center(
//                   child: Text(
//                     '${context.tr('made_with_care')}  ·  ${context.tr('version')} 1.0.0',
//                     style: Theme.of(context).textTheme.labelSmall?.copyWith(
//                       color: colors.onSurfaceVariant,
//                       letterSpacing: .3,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// /* ================================================================== */
// /*  Dashboard header                                                  */
// /* ================================================================== */
//
// class _DashboardHeader extends StatelessWidget {
//   const _DashboardHeader({
//     required this.name,
//     required this.code,
//     required this.membershipLabel,
//     required this.membershipActive,
//     required this.onTap,
//     required this.onMembershipTap,
//   });
//
//   final String name;
//   final String code;
//   final String membershipLabel;
//   final bool membershipActive;
//   final VoidCallback onTap;
//   final VoidCallback onMembershipTap;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//     final displayName = name.isEmpty ? context.tr('profile') : name;
//
//     return Container(
//       decoration: BoxDecoration(
//         color: colors.primary,
//         borderRadius: BorderRadius.circular(28),
//       ),
//       child: Column(
//         children: [
//           // Top section — avatar, name, chevron
//           Material(
//             color: Colors.transparent,
//             child: InkWell(
//               onTap: onTap,
//               borderRadius: const BorderRadius.vertical(
//                 top: Radius.circular(28),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
//                 child: Row(
//                   children: [
//                     Container(
//                       width: 60,
//                       height: 60,
//                       decoration: BoxDecoration(
//                         color: colors.onPrimary.withValues(alpha: .18),
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       alignment: Alignment.center,
//                       child: Text(
//                         displayName.substring(0, 1).toUpperCase(),
//                         style: TextStyle(
//                           fontSize: 24,
//                           fontWeight: FontWeight.w800,
//                           color: colors.onPrimary,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             displayName,
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                             style: theme.textTheme.titleLarge?.copyWith(
//                               color: colors.onPrimary,
//                               fontWeight: FontWeight.w800,
//                               letterSpacing: -.4,
//                             ),
//                           ),
//                           const SizedBox(height: 4),
//                           Text(
//                             code.isEmpty
//                                 ? context.tr('registration_pending')
//                                 : code,
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                             style: theme.textTheme.bodySmall?.copyWith(
//                               color: colors.onPrimary.withValues(alpha: .75),
//                               letterSpacing: .3,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Icon(
//                       Icons.arrow_forward_ios_rounded,
//                       size: 15,
//                       color: colors.onPrimary.withValues(alpha: .7),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//           // Divider
//           Container(height: 1, color: colors.onPrimary.withValues(alpha: .12)),
//           // Bottom strip — membership row
//           Material(
//             color: Colors.transparent,
//             child: InkWell(
//               onTap: onMembershipTap,
//               borderRadius: const BorderRadius.vertical(
//                 bottom: Radius.circular(28),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
//                 child: Row(
//                   children: [
//                     Container(
//                       width: 28,
//                       height: 28,
//                       decoration: BoxDecoration(
//                         color: colors.onPrimary.withValues(alpha: .18),
//                         shape: BoxShape.circle,
//                       ),
//                       child: Icon(
//                         membershipActive
//                             ? Icons.verified_rounded
//                             : Icons.verified_outlined,
//                         size: 15,
//                         color: colors.onPrimary,
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: Text(
//                         membershipLabel,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: theme.textTheme.bodySmall?.copyWith(
//                           color: colors.onPrimary.withValues(alpha: .88),
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                     Icon(
//                       Icons.chevron_right_rounded,
//                       size: 18,
//                       color: colors.onPrimary.withValues(alpha: .55),
//                     ),
//                   ],
//                 ),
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
// /*  Section label                                                     */
// /* ================================================================== */
//
// class _SectionLabel extends StatelessWidget {
//   const _SectionLabel({required this.title, this.subtitle});
//   final String title;
//   final String? subtitle;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//     return Padding(
//       padding: const EdgeInsets.only(left: 4),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: theme.textTheme.labelLarge?.copyWith(
//               color: colors.onSurface,
//               fontWeight: FontWeight.w800,
//               letterSpacing: -.1,
//             ),
//           ),
//           if (subtitle != null) ...[
//             const SizedBox(height: 3),
//             Text(
//               subtitle!,
//               style: theme.textTheme.bodySmall?.copyWith(
//                 color: colors.onSurfaceVariant,
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
// }
//
// /* ================================================================== */
// /*  Preferences card — language pills + appearance segmented control */
// /* ================================================================== */
//
// class _PreferencesCard extends StatelessWidget {
//   const _PreferencesCard({required this.languageCode, required this.themeMode});
//   final String languageCode;
//   final ThemeMode themeMode;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//     final isHindi = languageCode == 'hi';
//
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: colors.surface,
//         borderRadius: BorderRadius.circular(22),
//         border: Border.all(color: colors.outlineVariant.withValues(alpha: .4)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Language row
//           Row(
//             children: [
//               Icon(
//                 Icons.translate_rounded,
//                 size: 16,
//                 color: colors.onSurfaceVariant,
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 context.tr('language'),
//                 style: theme.textTheme.labelMedium?.copyWith(
//                   fontWeight: FontWeight.w700,
//                   letterSpacing: .2,
//                 ),
//               ),
//               const Spacer(),
//               _MiniPill(
//                 label: context.tr('english'),
//                 selected: !isHindi,
//                 onTap: () => context.read<LocaleController>().setLocale(
//                   const Locale('en', 'IN'),
//                 ),
//               ),
//               const SizedBox(width: 6),
//               _MiniPill(
//                 label: context.tr('hindi'),
//                 selected: isHindi,
//                 onTap: () => context.read<LocaleController>().setLocale(
//                   const Locale('hi', 'IN'),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 18),
//           // Appearance row
//           Row(
//             children: [
//               Icon(
//                 Icons.palette_outlined,
//                 size: 16,
//                 color: colors.onSurfaceVariant,
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 context.tr('appearance'),
//                 style: theme.textTheme.labelMedium?.copyWith(
//                   fontWeight: FontWeight.w700,
//                   letterSpacing: .2,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           _Segmented(
//             mode: themeMode,
//             onChanged: (mode) =>
//                 context.read<ThemeController>().setThemeMode(mode),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _MiniPill extends StatelessWidget {
//   const _MiniPill({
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
//         duration: const Duration(milliseconds: 200),
//         curve: Curves.easeOutCubic,
//         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//         decoration: BoxDecoration(
//           color: selected
//               ? colors.primary
//               : colors.surfaceContainerHighest.withValues(alpha: .6),
//           borderRadius: BorderRadius.circular(999),
//         ),
//         child: Text(
//           label,
//           style: theme.textTheme.labelSmall?.copyWith(
//             color: selected ? colors.onPrimary : colors.onSurfaceVariant,
//             fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _Segmented extends StatelessWidget {
//   const _Segmented({required this.mode, required this.onChanged});
//   final ThemeMode mode;
//   final ValueChanged<ThemeMode> onChanged;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//     final options = [
//       (ThemeMode.system, 'theme_system', Icons.settings_brightness_rounded),
//       (ThemeMode.light, 'theme_light', Icons.light_mode_rounded),
//       (ThemeMode.dark, 'theme_dark', Icons.dark_mode_rounded),
//     ];
//
//     return Container(
//       padding: const EdgeInsets.all(4),
//       decoration: BoxDecoration(
//         color: colors.surfaceContainerHighest.withValues(alpha: .6),
//         borderRadius: BorderRadius.circular(14),
//       ),
//       child: Row(
//         children: options.map((option) {
//           final selected = mode == option.$1;
//           return Expanded(
//             child: GestureDetector(
//               behavior: HitTestBehavior.opaque,
//               onTap: () => onChanged(option.$1),
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 220),
//                 curve: Curves.easeOutCubic,
//                 padding: const EdgeInsets.symmetric(vertical: 10),
//                 decoration: BoxDecoration(
//                   color: selected ? colors.surface : Colors.transparent,
//                   borderRadius: BorderRadius.circular(10),
//                   boxShadow: selected
//                       ? [
//                           BoxShadow(
//                             color: colors.shadow.withValues(alpha: .08),
//                             blurRadius: 8,
//                             offset: const Offset(0, 2),
//                           ),
//                         ]
//                       : null,
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       option.$3,
//                       size: 15,
//                       color: selected
//                           ? colors.primary
//                           : colors.onSurfaceVariant,
//                     ),
//                     const SizedBox(width: 6),
//                     Flexible(
//                       child: Text(
//                         context.tr(option.$2),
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
//
// /* ================================================================== */
// /*  Action tile                                                       */
// /* ================================================================== */
//
// class _ActionTile extends StatelessWidget {
//   const _ActionTile({
//     required this.icon,
//     required this.title,
//     required this.onTap,
//   });
//   final IconData icon;
//   final String title;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//
//     return Material(
//       color: colors.surface,
//       borderRadius: BorderRadius.circular(20),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(20),
//         child: Container(
//           width: double.infinity,
//           padding: const EdgeInsets.all(14),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(20),
//             border: Border.all(
//               color: colors.outlineVariant.withValues(alpha: .4),
//             ),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 width: 36,
//                 height: 36,
//                 decoration: BoxDecoration(
//                   color: colors.primary.withValues(alpha: .1),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Icon(icon, size: 18, color: colors.primary),
//               ),
//               const SizedBox(height: 14),
//               Text(
//                 title,
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//                 style: theme.textTheme.bodyMedium?.copyWith(
//                   fontWeight: FontWeight.w700,
//                   height: 1.3,
//                   letterSpacing: -.1,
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
// /*  Toggle group with ToggleRows                                      */
// /* ================================================================== */
//
// class _ToggleGroup extends StatelessWidget {
//   const _ToggleGroup({required this.children});
//   final List<Widget> children;
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     return Container(
//       decoration: BoxDecoration(
//         color: colors.surface,
//         borderRadius: BorderRadius.circular(22),
//         border: Border.all(color: colors.outlineVariant.withValues(alpha: .4)),
//       ),
//       child: Column(children: children),
//     );
//   }
// }
//
// class _ToggleRow extends StatelessWidget {
//   const _ToggleRow({
//     required this.icon,
//     required this.title,
//     required this.subtitle,
//     required this.value,
//     required this.enabled,
//     required this.onChanged,
//     this.isLast = false,
//   });
//
//   final IconData icon;
//   final String title;
//   final String subtitle;
//   final bool value;
//   final bool enabled;
//   final ValueChanged<bool> onChanged;
//   final bool isLast;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//
//     return Column(
//       children: [
//         Padding(
//           padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
//           child: Row(
//             children: [
//               Container(
//                 width: 34,
//                 height: 34,
//                 decoration: BoxDecoration(
//                   color: colors.surfaceContainerHighest.withValues(alpha: .7),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Icon(icon, size: 17, color: colors.onSurfaceVariant),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       title,
//                       style: theme.textTheme.bodyMedium?.copyWith(
//                         fontWeight: FontWeight.w600,
//                         letterSpacing: -.1,
//                       ),
//                     ),
//                     const SizedBox(height: 3),
//                     Text(
//                       subtitle,
//                       style: theme.textTheme.bodySmall?.copyWith(
//                         color: colors.onSurfaceVariant,
//                         height: 1.35,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Switch.adaptive(
//                 value: value,
//                 activeTrackColor: colors.primary,
//                 onChanged: enabled ? onChanged : null,
//               ),
//             ],
//           ),
//         ),
//         if (!isLast)
//           Divider(
//             height: 1,
//             thickness: 1,
//             indent: 62,
//             endIndent: 16,
//             color: colors.outlineVariant.withValues(alpha: .35),
//           ),
//       ],
//     );
//   }
// }
//
// /* ================================================================== */
// /*  Link group                                                        */
// /* ================================================================== */
//
// class _LinkGroup extends StatelessWidget {
//   const _LinkGroup({required this.children});
//   final List<Widget> children;
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     return Container(
//       decoration: BoxDecoration(
//         color: colors.surface,
//         borderRadius: BorderRadius.circular(22),
//         border: Border.all(color: colors.outlineVariant.withValues(alpha: .4)),
//       ),
//       child: Column(children: children),
//     );
//   }
// }
//
// class _LinkRow extends StatelessWidget {
//   const _LinkRow({
//     required this.icon,
//     required this.title,
//     this.subtitle,
//     required this.onTap,
//     this.isLast = false,
//   });
//
//   final IconData icon;
//   final String title;
//   final String? subtitle;
//   final VoidCallback onTap;
//   final bool isLast;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//     return Column(
//       children: [
//         InkWell(
//           onTap: onTap,
//           borderRadius: BorderRadius.circular(22),
//           child: Padding(
//             padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
//             child: Row(
//               children: [
//                 Container(
//                   width: 34,
//                   height: 34,
//                   decoration: BoxDecoration(
//                     color: colors.surfaceContainerHighest.withValues(alpha: .7),
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Icon(icon, size: 17, color: colors.onSurfaceVariant),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         title,
//                         style: theme.textTheme.bodyMedium?.copyWith(
//                           fontWeight: FontWeight.w600,
//                           letterSpacing: -.1,
//                         ),
//                       ),
//                       if (subtitle != null) ...[
//                         const SizedBox(height: 3),
//                         Text(
//                           subtitle!,
//                           style: theme.textTheme.bodySmall?.copyWith(
//                             color: colors.onSurfaceVariant,
//                             height: 1.35,
//                           ),
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),
//                 Icon(
//                   Icons.chevron_right_rounded,
//                   size: 20,
//                   color: colors.onSurfaceVariant.withValues(alpha: .6),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         if (!isLast)
//           Divider(
//             height: 1,
//             thickness: 1,
//             indent: 62,
//             endIndent: 16,
//             color: colors.outlineVariant.withValues(alpha: .35),
//           ),
//       ],
//     );
//   }
// }
//
// /* ================================================================== */
// /*  Sign out                                                          */
// /* ================================================================== */
//
// class _SignOutCard extends StatelessWidget {
//   const _SignOutCard({required this.signingOut, required this.onTap});
//   final bool signingOut;
//   final VoidCallback? onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//
//     return Material(
//       color: colors.surface,
//       borderRadius: BorderRadius.circular(20),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(20),
//         child: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(20),
//             border: Border.all(
//               color: colors.outlineVariant.withValues(alpha: .4),
//             ),
//           ),
//           child: Row(
//             children: [
//               Container(
//                 width: 34,
//                 height: 34,
//                 decoration: BoxDecoration(
//                   color: colors.error.withValues(alpha: .1),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Icon(
//                   signingOut
//                       ? Icons.hourglass_top_rounded
//                       : Icons.logout_rounded,
//                   size: 17,
//                   color: colors.error,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Text(
//                   context.tr('sign_out'),
//                   style: theme.textTheme.bodyMedium?.copyWith(
//                     color: colors.error,
//                     fontWeight: FontWeight.w700,
//                     letterSpacing: -.1,
//                   ),
//                 ),
//               ),
//               if (signingOut)
//                 SizedBox(
//                   width: 16,
//                   height: 16,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     valueColor: AlwaysStoppedAnimation(colors.error),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/locale_controller.dart';
import '../../../app/localization/localization_extension.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../core/widgets/app_state_widgets.dart';
import '../../../features/auth/data/auth_repository.dart';
import '../data/profile_repository.dart';
import '../domain/profile_models.dart';

typedef MembershipMap = Map<String, dynamic>;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late Future<ProfileModel> _profile;
  late Future<MembershipMap> _membership;

  bool? _relationshipCompleted;
  bool? _profileHidden;
  bool _signingOut = false;

  @override
  void initState() {
    super.initState();
    _profile = context.read<ProfileRepository>().getProfile();
    _membership = context.read<ProfileRepository>().getMembershipStatus();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    HapticFeedback.selectionClick();
    final nextProfile = context.read<ProfileRepository>().getProfile();
    final nextMembership = context
        .read<ProfileRepository>()
        .getMembershipStatus();
    setState(() {
      _profile = nextProfile;
      _membership = nextMembership;
    });
    await Future.wait([nextProfile, nextMembership]);
  }

  Future<void> _setRelationshipCompleted(bool value) async {
    HapticFeedback.selectionClick();
    final previous =
        _relationshipCompleted ?? (await _profile).relationshipCompleted;
    if (!mounted) return;
    setState(() => _relationshipCompleted = value);
    try {
      await context.read<ProfileRepository>().completeRelationship(value);
    } catch (_) {
      if (!mounted) return;
      setState(() => _relationshipCompleted = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('setting_update_failed')),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    }
  }

  Future<void> _setProfileHidden(bool hidden) async {
    HapticFeedback.selectionClick();
    final previous = _profileHidden ?? (await _profile).hidden;
    if (!mounted) return;
    setState(() => _profileHidden = hidden);
    try {
      await context.read<ProfileRepository>().setProfileHidden(hidden);
    } catch (_) {
      if (!mounted) return;
      setState(() => _profileHidden = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('setting_update_failed')),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    }
  }

  Future<void> _showProfileSwitcher() async {
    HapticFeedback.selectionClick();
    final repository = context.read<ProfileRepository>();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (sheetContext) => SafeArea(
        child: FutureBuilder<List<ProfileModel>>(
          future: repository.getAssociatedProfiles(),
          builder: (context, snapshot) {
            final theme = Theme.of(context);
            final colors = theme.colorScheme;

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                ),
              );
            }
            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: SizedBox(
                  height: 180,
                  child: AppErrorState(
                    message: context.tr('associated_profiles_unavailable'),
                    onRetry: () {
                      Navigator.of(sheetContext).pop();
                      _showProfileSwitcher();
                    },
                  ),
                ),
              );
            }
            final profiles = snapshot.data ?? const <ProfileModel>[];
            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('switch_profile'),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (profiles.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          context.tr('no_linked_profiles'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  for (final profile in profiles)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () async {
                          HapticFeedback.mediumImpact();
                          final navigator = Navigator.of(sheetContext);
                          final messenger = ScaffoldMessenger.of(context);
                          final switchFailure = context.tr(
                            'profile_switch_failed',
                          );
                          try {
                            await repository.switchProfile(profile.id);
                            if (!mounted) return;
                            navigator.pop();
                            setState(() {
                              _profile = repository.getProfile();
                              _relationshipCompleted = null;
                              _profileHidden = null;
                            });
                          } catch (_) {
                            if (!mounted) return;
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(switchFailure),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: colors.outlineVariant.withValues(
                                alpha: 0.35,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: colors.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  profile.name.isNotEmpty
                                      ? profile.name
                                      .substring(0, 1)
                                      .toUpperCase()
                                      : '•',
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
                                      profile.name,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      profile.registrationCode ?? profile.id,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.north_east_rounded,
                                size: 18,
                                color: colors.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _signOut() async {
    HapticFeedback.heavyImpact();
    setState(() => _signingOut = true);
    try {
      await context.read<AuthRepository>().logout();
      if (mounted) context.go('/login');
    } catch (_) {
      if (!mounted) return;
      setState(() => _signingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('sign_out_failed')),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    }
  }

  Future<void> _showSupportNotConfigured() {
    HapticFeedback.selectionClick();
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        icon: const Icon(Icons.support_agent_rounded, size: 30),
        title: Text(context.tr('support_not_configured_title')),
        content: Text(context.tr('support_not_configured_body')),
        actions: [
          FilledButton.tonal(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.tr('close')),
          ),
        ],
      ),
    );
  }

  String _membershipLabel(BuildContext context, MembershipMap membership) {
    final active = membership['active'];
    if (active is! bool) return context.tr('membership_pending_title');
    if (!active) return context.tr('membership_inactive');
    final end = DateTime.tryParse(
      membership['membershipEnd']?.toString() ?? '',
    );
    if (end == null) return context.tr('membership_active');
    final date = MaterialLocalizations.of(context).formatMediumDate(end);
    return context.tr('membership_until', params: {'date': date});
  }

  Widget _stagger(int index, Widget child) {
    final start = (index * 0.07).clamp(0.0, 0.7);
    final end = (start + 0.55).clamp(0.0, 1.0);
    final anim = CurvedAnimation(
      parent: _entranceController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleController>().locale;
    final themeMode = context.watch<ThemeController>().themeMode;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final maxWidth = (MediaQuery.sizeOf(context).width - 40)
        .clamp(0.0, 620.0)
        .toDouble();

    return RefreshIndicator(
      onRefresh: _refresh,
      color: colors.primary,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 130),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: SizedBox(
                  width: maxWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── 1. 3D Holographic Identity Passport Card ─────
                      _stagger(
                        0,
                        FutureBuilder<ProfileModel>(
                          future: _profile,
                          builder: (context, pSnap) =>
                              FutureBuilder<MembershipMap>(
                                future: _membership,
                                builder: (context, mSnap) =>
                                    _HolographicPassportStage(
                                      name: pSnap.data?.name ?? '',
                                      code:
                                      pSnap.data?.registrationCode ??
                                          pSnap.data?.id ??
                                          '',
                                      isHidden:
                                      _profileHidden ??
                                          pSnap.data?.hidden ??
                                          false,
                                      membershipLabel: mSnap.hasError
                                          ? context.tr('membership_load_failed')
                                          : !mSnap.hasData
                                          ? context.tr('loading')
                                          : _membershipLabel(
                                        context,
                                        mSnap.data!,
                                      ),
                                      membershipActive:
                                      mSnap.data?['active'] == true,
                                      onEditProfile: () {
                                        HapticFeedback.selectionClick();
                                        context.push('/profile-edit');
                                      },
                                      onSwitchProfile: _showProfileSwitcher,
                                      onMembershipTap: () {
                                        HapticFeedback.selectionClick();
                                        context.push('/membership');
                                      },
                                    ),
                              ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // ── 2. Asymmetric Bento Command Hub ──────────────
                      _stagger(
                        1,
                        _SectionHeader(title: context.tr('account_profile')),
                      ),
                      const SizedBox(height: 12),
                      _stagger(
                        2,
                        _AsymmetricBentoHub(
                          onRegistration: () {
                            HapticFeedback.selectionClick();
                            context.push('/registration-flow');
                          },
                          onPartnerPrefs: () {
                            HapticFeedback.selectionClick();
                            context.push('/partner-preferences');
                          },
                          onSwitchProfile: _showProfileSwitcher,
                          onPrivacy: () {
                            HapticFeedback.selectionClick();
                            context.push('/privacy-policy');
                          },
                        ),
                      ),

                      const SizedBox(height: 28),

                      // ── 3. Fluid Studio Preferences ──────────────────
                      _stagger(
                        3,
                        _SectionHeader(
                          title: context.tr('preferences'),
                          subtitle: context.tr('settings_personalize'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _stagger(
                        4,
                        _StudioPreferencesCard(
                          languageCode: locale.languageCode,
                          themeMode: themeMode,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // ── 4. Visibility & Relationship Controls ────────
                      _stagger(
                        5,
                        _SectionHeader(
                          title: context.tr('membership_relationship'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _stagger(
                        6,
                        Container(
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerLow.withValues(
                              alpha: 0.72,
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: colors.outlineVariant.withValues(
                                alpha: 0.32,
                              ),
                            ),
                          ),
                          child: Column(
                            children: [
                              FutureBuilder<ProfileModel>(
                                future: _profile,
                                builder: (context, snapshot) =>
                                    _TactileSwitchRow(
                                      icon: Icons.visibility_off_outlined,
                                      title: context.tr('hide_profile'),
                                      subtitle: context.tr('hide_profile_hint'),
                                      value:
                                      _profileHidden ??
                                          snapshot.data?.hidden ??
                                          false,
                                      enabled: snapshot.hasData,
                                      onChanged: _setProfileHidden,
                                    ),
                              ),
                              Divider(
                                height: 1,
                                indent: 62,
                                endIndent: 18,
                                color: colors.outlineVariant.withValues(
                                  alpha: 0.25,
                                ),
                              ),
                              FutureBuilder<ProfileModel>(
                                future: _profile,
                                builder: (context, snapshot) =>
                                    _TactileSwitchRow(
                                      icon: Icons.favorite_outline_rounded,
                                      title: context.tr(
                                        'relationship_completed',
                                      ),
                                      subtitle: context.tr(
                                        'relationship_completed_hint',
                                      ),
                                      value:
                                      _relationshipCompleted ??
                                          snapshot
                                              .data
                                              ?.relationshipCompleted ??
                                          false,
                                      enabled: snapshot.hasData,
                                      onChanged: _setRelationshipCompleted,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // ── 5. Trust, Safety & Support ───────────────────
                      _stagger(
                        7,
                        _SectionHeader(title: context.tr('trust_support')),
                      ),
                      const SizedBox(height: 12),
                      _stagger(
                        8,
                        Container(
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerLow.withValues(
                              alpha: 0.72,
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: colors.outlineVariant.withValues(
                                alpha: 0.32,
                              ),
                            ),
                          ),
                          child: Column(
                            children: [
                              _CleanLinkRow(
                                icon: Icons.block_outlined,
                                title: context.tr('blocklist'),
                                subtitle: context.tr('blocklist_hint'),
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  context.push('/blocklist');
                                },
                              ),
                              _divider(colors),
                              _CleanLinkRow(
                                icon: Icons.info_outline_rounded,
                                title: context.tr('responsibility_disclaimer'),
                                subtitle: context.tr('responsibility_hint'),
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  context.push('/disclaimer');
                                },
                              ),
                              _divider(colors),
                              _CleanLinkRow(
                                icon: Icons.chat_outlined,
                                title: context.tr('whatsapp_support'),
                                subtitle: context.tr('support_description'),
                                onTap: _showSupportNotConfigured,
                              ),
                              _divider(colors),
                              _CleanLinkRow(
                                icon: Icons.email_outlined,
                                title: context.tr('email_support'),
                                subtitle: context.tr('support_description'),
                                onTap: _showSupportNotConfigured,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 26),

                      // ── 6. Spring Sign-Out Pill ──────────────────────
                      _stagger(
                        9,
                        _SignOutActionPill(
                          signingOut: _signingOut,
                          onTap: _signingOut ? null : _signOut,
                        ),
                      ),

                      const SizedBox(height: 24),

                      Center(
                        child: Text(
                          '${context.tr('made_with_care')}  ·  ${context.tr('version')} 1.0.0',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant.withValues(
                              alpha: 0.72,
                            ),
                            letterSpacing: 0.4,
                          ),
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
    );
  }

  Widget _divider(ColorScheme colors) => Divider(
    height: 1,
    indent: 62,
    endIndent: 18,
    color: colors.outlineVariant.withValues(alpha: 0.25),
  );
}

/* ================================================================== */
/*  1. 3D-Tilting Holographic Identity Passport Stage                 */
/* ================================================================== */

class _HolographicPassportStage extends StatefulWidget {
  const _HolographicPassportStage({
    required this.name,
    required this.code,
    required this.isHidden,
    required this.membershipLabel,
    required this.membershipActive,
    required this.onEditProfile,
    required this.onSwitchProfile,
    required this.onMembershipTap,
  });

  final String name;
  final String code;
  final bool isHidden;
  final String membershipLabel;
  final bool membershipActive;
  final VoidCallback onEditProfile;
  final VoidCallback onSwitchProfile;
  final VoidCallback onMembershipTap;

  @override
  State<_HolographicPassportStage> createState() =>
      _HolographicPassportStageState();
}

class _HolographicPassportStageState extends State<_HolographicPassportStage> {
  Offset _pointerNorm = Offset.zero;
  bool _isTouching = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final displayName = widget.name.isEmpty
        ? context.tr('profile')
        : widget.name;
    final initial = displayName.substring(0, 1).toUpperCase();

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        const h = 168.0;
        final rotX = -_pointerNorm.dy * 0.1;
        final rotY = _pointerNorm.dx * 0.12;

        return Listener(
          onPointerMove: (e) {
            final nx = ((e.localPosition.dx / w) * 2 - 1).clamp(-1.0, 1.0);
            final ny = ((e.localPosition.dy / h) * 2 - 1).clamp(-1.0, 1.0);
            setState(() {
              _isTouching = true;
              _pointerNorm = Offset(nx, ny);
            });
          },
          onPointerUp: (_) => setState(() {
            _isTouching = false;
            _pointerNorm = Offset.zero;
          }),
          onPointerCancel: (_) => setState(() {
            _isTouching = false;
            _pointerNorm = Offset.zero;
          }),
          child: TweenAnimationBuilder<Offset>(
            tween: Tween(begin: Offset.zero, end: Offset(rotX, rotY)),
            duration: Duration(milliseconds: _isTouching ? 50 : 380),
            curve: _isTouching ? Curves.linear : Curves.easeOutBack,
            builder: (context, tilt, child) {
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0014)
                  ..rotateX(tilt.dx)
                  ..rotateY(tilt.dy),
                child: child,
              );
            },
            child: GestureDetector(
              onTap: widget.onEditProfile,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colors.primary,
                      Color.lerp(colors.primary, colors.tertiary, 0.3) ??
                          colors.primary,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withValues(alpha: 0.25),
                      blurRadius: 26,
                      offset: Offset(
                        -_pointerNorm.dx * 10,
                        12 - (_pointerNorm.dy * 8),
                      ),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    // Dynamic Specular Light Reflection
                    Positioned.fill(
                      child: IgnorePointer(
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: _isTouching ? 0.26 : 0.0,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                center: Alignment(
                                  _pointerNorm.dx,
                                  _pointerNorm.dy,
                                ),
                                radius: 0.95,
                                colors: [
                                  Colors.white.withValues(alpha: 0.8),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
                          child: Row(
                            children: [
                              // Monogram Emblem
                              Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  color: colors.onPrimary.withValues(
                                    alpha: 0.16,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: colors.onPrimary.withValues(
                                      alpha: 0.26,
                                    ),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  initial,
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: colors.onPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 15),

                              // Name & Registration Code
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            displayName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.titleLarge
                                                ?.copyWith(
                                              color: colors.onPrimary,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: -0.5,
                                            ),
                                          ),
                                        ),
                                        if (widget.isHidden) ...[
                                          const SizedBox(width: 6),
                                          Icon(
                                            Icons.visibility_off_rounded,
                                            size: 15,
                                            color: colors.onPrimary.withValues(
                                              alpha: 0.85,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.onPrimary.withValues(
                                          alpha: 0.14,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        widget.code.isEmpty
                                            ? context.tr('registration_pending')
                                            : widget.code,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: colors.onPrimary
                                              .withValues(alpha: 0.92),
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Switch Profile Action Orb
                              IconButton(
                                onPressed: widget.onSwitchProfile,
                                tooltip: context.tr('switch_profile'),
                                style: IconButton.styleFrom(
                                  backgroundColor: colors.onPrimary.withValues(
                                    alpha: 0.15,
                                  ),
                                  foregroundColor: colors.onPrimary,
                                ),
                                icon: const Icon(
                                  Icons.swap_horiz_rounded,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Bottom Frosted Membership Strip
                        InkWell(
                          onTap: widget.onMembershipTap,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(20, 12, 18, 13),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.14),
                              border: Border(
                                top: BorderSide(
                                  color: colors.onPrimary.withValues(
                                    alpha: 0.12,
                                  ),
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  widget.membershipActive
                                      ? Icons.verified_rounded
                                      : Icons.workspace_premium_outlined,
                                  size: 16,
                                  color: colors.onPrimary,
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Text(
                                    widget.membershipLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onPrimary.withValues(
                                        alpha: 0.94,
                                      ),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.north_east_rounded,
                                  size: 15,
                                  color: colors.onPrimary.withValues(
                                    alpha: 0.72,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/* ================================================================== */
/*  2. Asymmetric Bento Command Hub                                   */
/* ================================================================== */

class _AsymmetricBentoHub extends StatelessWidget {
  const _AsymmetricBentoHub({
    required this.onRegistration,
    required this.onPartnerPrefs,
    required this.onSwitchProfile,
    required this.onPrivacy,
  });

  final VoidCallback onRegistration;
  final VoidCallback onPartnerPrefs;
  final VoidCallback onSwitchProfile;
  final VoidCallback onPrivacy;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Wide Featured Primary Action Card
        _BentoTile(
          icon: Icons.assignment_ind_outlined,
          title: context.tr('registration_title'),
          featured: true,
          height: 76,
          horizontal: true,
          onTap: onRegistration,
        ),
        const SizedBox(height: 10),
        // 3-Column Compact Action Dock
        Row(
          children: [
            Expanded(
              child: _BentoTile(
                icon: Icons.tune_rounded,
                title: context.tr('partner_preferences'),
                height: 98,
                onTap: onPartnerPrefs,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _BentoTile(
                icon: Icons.switch_account_outlined,
                title: context.tr('switch_profile'),
                height: 98,
                onTap: onSwitchProfile,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _BentoTile(
                icon: Icons.shield_outlined,
                title: context.tr('privacy_safety'),
                height: 98,
                onTap: onPrivacy,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BentoTile extends StatefulWidget {
  const _BentoTile({
    required this.icon,
    required this.title,
    this.featured = false,
    this.horizontal = false,
    required this.height,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final bool featured;
  final bool horizontal;
  final double height;
  final VoidCallback onTap;

  @override
  State<_BentoTile> createState() => _BentoTileState();
}

class _BentoTileState extends State<_BentoTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: Container(
          height: widget.height,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: widget.featured
                ? colors.primary.withValues(alpha: 0.08)
                : colors.surfaceContainerLow.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: widget.featured
                  ? colors.primary.withValues(alpha: 0.24)
                  : colors.outlineVariant.withValues(alpha: 0.34),
            ),
          ),
          child: widget.horizontal
              ? Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  widget.icon,
                  size: 20,
                  color: colors.onPrimary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Icon(
                Icons.north_east_rounded,
                size: 18,
                color: colors.primary,
              ),
            ],
          )
              : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  widget.icon,
                  size: 17,
                  color: colors.primary,
                ),
              ),
              Text(
                widget.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.18,
                  letterSpacing: -0.2,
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
/*  3. Studio Preferences Card with Fluid Animated Track              */
/* ================================================================== */

class _StudioPreferencesCard extends StatelessWidget {
  const _StudioPreferencesCard({
    required this.languageCode,
    required this.themeMode,
  });

  final String languageCode;
  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isHindi = languageCode == 'hi';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.translate_rounded,
                size: 17,
                color: colors.primary,
              ),
              const SizedBox(width: 9),
              Text(
                context.tr('language'),
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              _LangPill(
                label: context.tr('english'),
                selected: !isHindi,
                onTap: () {
                  HapticFeedback.selectionClick();
                  context.read<LocaleController>().setLocale(
                    const Locale('en', 'IN'),
                  );
                },
              ),
              const SizedBox(width: 6),
              _LangPill(
                label: context.tr('hindi'),
                selected: isHindi,
                onTap: () {
                  HapticFeedback.selectionClick();
                  context.read<LocaleController>().setLocale(
                    const Locale('hi', 'IN'),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Icon(
                Icons.palette_outlined,
                size: 17,
                color: colors.primary,
              ),
              const SizedBox(width: 9),
              Text(
                context.tr('appearance'),
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _FluidThemeTrack(
            mode: themeMode,
            onChanged: (mode) {
              HapticFeedback.selectionClick();
              context.read<ThemeController>().setThemeMode(mode);
            },
          ),
        ],
      ),
    );
  }
}

class _LangPill extends StatelessWidget {
  const _LangPill({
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? colors.onSurface
              : colors.surfaceContainerHighest.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: selected ? colors.surface : colors.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _FluidThemeTrack extends StatelessWidget {
  const _FluidThemeTrack({required this.mode, required this.onChanged});
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final options = [
      (ThemeMode.system, 'theme_system', Icons.settings_brightness_rounded),
      (ThemeMode.light, 'theme_light', Icons.light_mode_rounded),
      (ThemeMode.dark, 'theme_dark', Icons.dark_mode_rounded),
    ];

    final activeIdx = options.indexWhere((o) => o.$1 == mode).clamp(0, 2);
    final alignX = activeIdx == 0
        ? -1.0
        : activeIdx == 1
        ? 0.0
        : 1.0;

    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Stack(
        children: [
          // Physics-animated sliding thumb
          AnimatedAlign(
            alignment: Alignment(alignX, 0),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutBack,
            child: FractionallySizedBox(
              widthFactor: 1 / 3,
              child: Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: [
                    BoxShadow(
                      color: colors.shadow.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: options.map((opt) {
              final selected = mode == opt.$1;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(opt.$1),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          opt.$3,
                          size: 15,
                          color: selected
                              ? colors.primary
                              : colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            context.tr(opt.$2),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: selected
                                  ? colors.onSurface
                                  : colors.onSurfaceVariant,
                              fontWeight: selected
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

/* ================================================================== */
/*  4. Section Header, Switches, Links & Spring Sign-Out              */
/* ================================================================== */

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TactileSwitchRow extends StatelessWidget {
  const _TactileSwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: value
                  ? colors.primary.withValues(alpha: 0.12)
                  : colors.surfaceContainerHighest.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              size: 18,
              color: value ? colors.primary : colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch.adaptive(
            value: value,
            activeTrackColor: colors.primary,
            onChanged: enabled ? onChanged : null,
          ),
        ],
      ),
    );
  }
}

class _CleanLinkRow extends StatelessWidget {
  const _CleanLinkRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 18, color: colors.onSurfaceVariant),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.north_east_rounded,
              size: 16,
              color: colors.onSurfaceVariant.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignOutActionPill extends StatefulWidget {
  const _SignOutActionPill({required this.signingOut, required this.onTap});
  final bool signingOut;
  final VoidCallback? onTap;

  @override
  State<_SignOutActionPill> createState() => _SignOutActionPillState();
}

class _SignOutActionPillState extends State<_SignOutActionPill> {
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
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: colors.error.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: colors.error.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.signingOut)
                SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.error,
                  ),
                )
              else
                Icon(Icons.logout_rounded, size: 18, color: colors.error),
              const SizedBox(width: 10),
              Text(
                context.tr('sign_out'),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.error,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}