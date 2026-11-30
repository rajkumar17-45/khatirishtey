// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';
// import 'package:url_launcher/url_launcher.dart';
//
// import '../../../app/localization/locale_controller.dart';
// import '../../../app/localization/localization_extension.dart';
// import '../../../app/theme/theme_controller.dart';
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
//       duration: const Duration(milliseconds: 850),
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
//                         await repository.switchProfile(profile.id);
//                         if (!mounted) return;
//                         navigator.pop();
//                         setState(() => _profile = repository.getProfile());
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
//   String _membershipLabel(
//     BuildContext context,
//     Map<String, dynamic> membership,
//   ) {
//     final active = membership['active'] == true;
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
//     final start = index * .1;
//     final end = (start + .5).clamp(0.0, 1.0).toDouble();
//     final animation = CurvedAnimation(
//       parent: _entranceController,
//       curve: Interval(start, end, curve: Curves.easeOutCubic),
//     );
//
//     return FadeTransition(
//       opacity: animation,
//       child: SlideTransition(
//         position: Tween<Offset>(
//           begin: const Offset(0, .035),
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
//         .clamp(0.0, 620.0)
//         .toDouble();
//
//     return ListView(
//       padding: const EdgeInsets.fromLTRB(20, 18, 20, 112),
//       children: [
//         Center(
//           child: SizedBox(
//             width: width,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _entrance(
//                   0,
//                   FutureBuilder<ProfileModel>(
//                     future: _profile,
//                     builder: (context, snapshot) => _AccountOverview(
//                       name: snapshot.data?.name ?? '',
//                       code:
//                           snapshot.data?.registrationCode ??
//                           snapshot.data?.id ??
//                           '',
//                       onTap: () => context.push('/profile-edit'),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 28),
//                 _entrance(
//                   1,
//                   _Section(
//                     title: context.tr('preferences'),
//                     subtitle: context.tr('settings_personalize'),
//                     child: Column(
//                       children: [
//                         _LanguageSelector(languageCode: locale.languageCode),
//                         const SizedBox(height: 18),
//                         _AppearanceSelector(mode: themeMode),
//                       ],
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 26),
//                 _entrance(
//                   2,
//                   _Section(
//                     title: context.tr('account_profile'),
//                     child: _SettingsGroup(
//                       children: [
//                         _SettingRow(
//                           icon: Icons.assignment_ind_outlined,
//                           title: context.tr('registration_title'),
//                           subtitle: context.tr('registration_subtitle'),
//                           onTap: () => context.push('/registration-flow'),
//                         ),
//                         _SettingDivider(color: colors.outlineVariant),
//                         _SettingRow(
//                           icon: Icons.tune_rounded,
//                           title: context.tr('partner_preferences'),
//                           onTap: () => context.push('/partner-preferences'),
//                         ),
//                         _SettingDivider(color: colors.outlineVariant),
//                         _SettingRow(
//                           icon: Icons.switch_account_outlined,
//                           title: context.tr('switch_profile'),
//                           subtitle: context.tr('switch_profile_hint'),
//                           onTap: _showProfileSwitcher,
//                         ),
//                         _SettingDivider(color: colors.outlineVariant),
//                         _SettingRow(
//                           icon: Icons.shield_outlined,
//                           title: context.tr('privacy_safety'),
//                           onTap: () => context.push('/privacy-policy'),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 26),
//                 _entrance(
//                   3,
//                   _Section(
//                     title: context.tr('membership_relationship'),
//                     child: _SettingsGroup(
//                       children: [
//                         FutureBuilder<Map<String, dynamic>>(
//                           future: _membership,
//                           builder: (context, snapshot) {
//                             final status = snapshot.hasError
//                                 ? context.tr('settings_load_failed')
//                                 : !snapshot.hasData
//                                 ? context.tr('loading')
//                                 : _membershipLabel(context, snapshot.data!);
//                             return _SettingRow(
//                               icon: Icons.verified_user_outlined,
//                               title: context.tr('active_membership'),
//                               subtitle: status,
//                               onTap: () => context.push('/membership'),
//                             );
//                           },
//                         ),
//                         _SettingDivider(color: colors.outlineVariant),
//                         _SettingRow(
//                           icon: Icons.schedule_outlined,
//                           title: context.tr('profile_editing'),
//                           subtitle: context.tr('profile_editing_wait'),
//                           onTap: () => context.push('/profile-edit'),
//                         ),
//                         _SettingDivider(color: colors.outlineVariant),
//                         _SettingRow(
//                           icon: Icons.visibility_off_outlined,
//                           title: context.tr('hide_profile'),
//                           subtitle: context.tr('hide_profile_hint'),
//                           trailing: FutureBuilder<ProfileModel>(
//                             future: _profile,
//                             builder: (context, snapshot) => Switch.adaptive(
//                               value:
//                                   _profileHidden ??
//                                   snapshot.data?.hidden ??
//                                   false,
//                               activeTrackColor: colors.primary,
//                               onChanged: snapshot.hasData
//                                   ? (value) => _setProfileHidden(value)
//                                   : null,
//                             ),
//                           ),
//                         ),
//                         _SettingDivider(color: colors.outlineVariant),
//                         _SettingRow(
//                           icon: Icons.favorite_outline_rounded,
//                           title: context.tr('relationship_completed'),
//                           subtitle: context.tr('relationship_completed_hint'),
//                           trailing: FutureBuilder<ProfileModel>(
//                             future: _profile,
//                             builder: (context, snapshot) => Switch.adaptive(
//                               value:
//                                   _relationshipCompleted ??
//                                   snapshot.data?.relationshipCompleted ??
//                                   false,
//                               activeTrackColor: colors.primary,
//                               onChanged: snapshot.hasData
//                                   ? (value) => _setRelationshipCompleted(value)
//                                   : null,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 26),
//                 _entrance(
//                   4,
//                   _Section(
//                     title: context.tr('trust_support'),
//                     child: _SettingsGroup(
//                       children: [
//                         _SettingRow(
//                           icon: Icons.block_outlined,
//                           title: context.tr('blocklist'),
//                           subtitle: context.tr('blocklist_hint'),
//                           onTap: () => context.push('/blocklist'),
//                         ),
//                         _SettingDivider(color: colors.outlineVariant),
//                         _SettingRow(
//                           icon: Icons.info_outline_rounded,
//                           title: context.tr('responsibility_disclaimer'),
//                           subtitle: context.tr('responsibility_hint'),
//                           onTap: () => context.push('/disclaimer'),
//                         ),
//                         _SettingDivider(color: colors.outlineVariant),
//                         _SettingRow(
//                           icon: Icons.chat_outlined,
//                           title: context.tr('whatsapp_support'),
//                           subtitle: context.tr('support_description'),
//                           onTap: () => launchUrl(
//                             Uri.parse('https://wa.me/'),
//                             mode: LaunchMode.externalApplication,
//                           ),
//                         ),
//                         _SettingDivider(color: colors.outlineVariant),
//                         _SettingRow(
//                           icon: Icons.email_outlined,
//                           title: context.tr('email_support'),
//                           subtitle: context.tr('support_description'),
//                           onTap: () => launchUrl(
//                             Uri.parse(
//                               'mailto:support@khatirishtey.com?subject=App%20support',
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 22),
//                 _entrance(
//                   5,
//                   _SettingsGroup(
//                     children: [
//                       _SettingRow(
//                         icon: _signingOut
//                             ? Icons.hourglass_top_rounded
//                             : Icons.logout_rounded,
//                         title: context.tr('sign_out'),
//                         iconColor: colors.error,
//                         titleColor: colors.error,
//                         showArrow: false,
//                         onTap: _signingOut ? null : _signOut,
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 22),
//                 Center(
//                   child: Text(
//                     '${context.tr('made_with_care')}  ·  ${context.tr('version')} 1.0.0',
//                     style: Theme.of(context).textTheme.labelSmall?.copyWith(
//                       color: colors.onSurfaceVariant,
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
// class _AccountOverview extends StatelessWidget {
//   const _AccountOverview({
//     required this.name,
//     required this.code,
//     required this.onTap,
//   });
//   final String name;
//   final String code;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//
//     return Container(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             colors.primaryContainer,
//             colors.secondaryContainer.withValues(alpha: .82),
//             colors.primaryContainer.withValues(alpha: .62),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(24),
//         boxShadow: [
//           BoxShadow(
//             color: colors.primary.withValues(alpha: .16),
//             blurRadius: 28,
//             offset: const Offset(0, 12),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         borderRadius: BorderRadius.circular(24),
//         child: InkWell(
//           onTap: onTap,
//           borderRadius: BorderRadius.circular(20),
//           child: Padding(
//             padding: const EdgeInsets.all(18),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       width: 48,
//                       height: 48,
//                       decoration: BoxDecoration(
//                         color: colors.surface.withValues(alpha: .8),
//                         borderRadius: BorderRadius.circular(15),
//                       ),
//                       child: Icon(
//                         Icons.family_restroom_rounded,
//                         color: colors.primary,
//                       ),
//                     ),
//                     const SizedBox(width: 13),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             name.isEmpty ? context.tr('profile') : name,
//                             style: theme.textTheme.titleMedium?.copyWith(
//                               color: colors.onPrimaryContainer,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                           const SizedBox(height: 3),
//                           Text(
//                             code.isEmpty
//                                 ? context.tr('registration_pending')
//                                 : code,
//                             style: theme.textTheme.bodySmall?.copyWith(
//                               color: colors.onPrimaryContainer.withValues(
//                                 alpha: .75,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Icon(
//                       Icons.arrow_forward_rounded,
//                       color: colors.onPrimaryContainer,
//                       size: 19,
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 13),
//                 Text(
//                   context.tr('registration_subtitle'),
//                   style: theme.textTheme.bodySmall?.copyWith(
//                     color: colors.onPrimaryContainer.withValues(alpha: .78),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _Section extends StatelessWidget {
//   const _Section({required this.title, required this.child, this.subtitle});
//   final String title;
//   final String? subtitle;
//   final Widget child;
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     final theme = Theme.of(context);
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: const EdgeInsets.only(left: 2, bottom: 10),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 title,
//                 style: theme.textTheme.titleSmall?.copyWith(
//                   color: colors.onSurface,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//               if (subtitle != null) ...[
//                 const SizedBox(height: 3),
//                 Text(
//                   subtitle!,
//                   style: theme.textTheme.bodySmall?.copyWith(
//                     color: colors.onSurfaceVariant,
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ),
//         child,
//       ],
//     );
//   }
// }
//
// class _SettingsGroup extends StatelessWidget {
//   const _SettingsGroup({required this.children});
//   final List<Widget> children;
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//
//     return Container(
//       decoration: BoxDecoration(
//         color: colors.surface,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: colors.shadow.withValues(alpha: .07),
//             blurRadius: 22,
//             offset: const Offset(0, 8),
//           ),
//         ],
//       ),
//       child: Column(children: children),
//     );
//   }
// }
//
// class _SettingDivider extends StatelessWidget {
//   const _SettingDivider({required this.color});
//   final Color color;
//
//   @override
//   Widget build(BuildContext context) =>
//       Divider(height: 1, indent: 56, endIndent: 14, color: color);
// }
//
// class _SettingRow extends StatelessWidget {
//   const _SettingRow({
//     required this.icon,
//     required this.title,
//     this.subtitle,
//     this.trailing,
//     this.iconColor,
//     this.titleColor,
//     this.showArrow = true,
//     this.onTap,
//   });
//
//   final IconData icon;
//   final String title;
//   final String? subtitle;
//   final Widget? trailing;
//   final Color? iconColor;
//   final Color? titleColor;
//   final bool showArrow;
//   final VoidCallback? onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//     final tint = iconColor ?? colors.primary;
//
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(17),
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//         child: Row(
//           children: [
//             SizedBox(width: 28, child: Icon(icon, color: tint, size: 19)),
//             const SizedBox(width: 10),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     title,
//                     style: theme.textTheme.bodyMedium?.copyWith(
//                       color: titleColor ?? colors.onSurface,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   if (subtitle != null) ...[
//                     const SizedBox(height: 3),
//                     Text(
//                       subtitle!,
//                       style: theme.textTheme.bodySmall?.copyWith(
//                         color: colors.onSurfaceVariant,
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//             if (trailing != null)
//               trailing!
//             else if (showArrow)
//               Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _LanguageSelector extends StatelessWidget {
//   const _LanguageSelector({required this.languageCode});
//   final String languageCode;
//
//   @override
//   Widget build(BuildContext context) {
//     final isHindi = languageCode == 'hi';
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           context.tr('language'),
//           style: Theme.of(
//             context,
//           ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
//         ),
//         const SizedBox(height: 9),
//         Row(
//           children: [
//             Expanded(
//               child: _ChoiceButton(
//                 label: context.tr('english'),
//                 selected: !isHindi,
//                 onTap: () => context.read<LocaleController>().setLocale(
//                   const Locale('en', 'IN'),
//                 ),
//               ),
//             ),
//             const SizedBox(width: 9),
//             Expanded(
//               child: _ChoiceButton(
//                 label: context.tr('hindi'),
//                 selected: isHindi,
//                 onTap: () => context.read<LocaleController>().setLocale(
//                   const Locale('hi', 'IN'),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
// }
//
// class _AppearanceSelector extends StatelessWidget {
//   const _AppearanceSelector({required this.mode});
//   final ThemeMode mode;
//
//   @override
//   Widget build(BuildContext context) {
//     final options = [
//       (ThemeMode.system, 'theme_system', Icons.settings_brightness_rounded),
//       (ThemeMode.light, 'theme_light', Icons.light_mode_rounded),
//       (ThemeMode.dark, 'theme_dark', Icons.dark_mode_rounded),
//     ];
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           context.tr('appearance'),
//           style: Theme.of(
//             context,
//           ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
//         ),
//         const SizedBox(height: 9),
//         Row(
//           children: options.map((option) {
//             return Expanded(
//               child: Padding(
//                 padding: EdgeInsets.only(
//                   right: option.$1 == ThemeMode.dark ? 0 : 8,
//                 ),
//                 child: _ChoiceButton(
//                   label: context.tr(option.$2),
//                   icon: option.$3,
//                   selected: mode == option.$1,
//                   onTap: () =>
//                       context.read<ThemeController>().setThemeMode(option.$1),
//                 ),
//               ),
//             );
//           }).toList(),
//         ),
//       ],
//     );
//   }
// }
//
// class _ChoiceButton extends StatelessWidget {
//   const _ChoiceButton({
//     required this.label,
//     required this.selected,
//     required this.onTap,
//     this.icon,
//   });
//
//   final String label;
//   final bool selected;
//   final VoidCallback onTap;
//   final IconData? icon;
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(12),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         curve: Curves.easeOutCubic,
//         constraints: const BoxConstraints(minHeight: 42),
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//         decoration: BoxDecoration(
//           color: selected ? colors.primaryContainer : colors.surface,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [
//             BoxShadow(
//               color: colors.shadow.withValues(alpha: .08),
//               blurRadius: 18,
//               offset: const Offset(0, 8),
//             ),
//           ],
//           border: Border.all(
//             color: selected ? colors.primary : colors.outlineVariant,
//           ),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             if (icon != null) ...[
//               Icon(
//                 icon,
//                 size: 16,
//                 color: selected ? colors.primary : colors.onSurfaceVariant,
//               ),
//               const SizedBox(width: 5),
//             ],
//             Flexible(
//               child: Text(
//                 label,
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 style: Theme.of(context).textTheme.labelSmall?.copyWith(
//                   color: selected
//                       ? colors.onPrimaryContainer
//                       : colors.onSurfaceVariant,
//                   fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/localization/locale_controller.dart';
import '../../../app/localization/localization_extension.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../features/auth/data/auth_repository.dart';
import '../data/profile_repository.dart';
import '../domain/profile_models.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Future<ProfileModel> _profile;
  late final Future<Map<String, dynamic>> _membership;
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
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  Future<void> _setRelationshipCompleted(bool value) async {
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
        SnackBar(content: Text(context.tr('setting_update_failed'))),
      );
    }
  }

  Future<void> _showProfileSwitcher() async {
    final repository = context.read<ProfileRepository>();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: FutureBuilder<List<ProfileModel>>(
          future: repository.getAssociatedProfiles(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final profiles = snapshot.data ?? const <ProfileModel>[];
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('switch_profile'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  for (final profile in profiles)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        child: Icon(Icons.person_outline),
                      ),
                      title: Text(profile.name),
                      subtitle: Text(profile.registrationCode ?? profile.id),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        final navigator = Navigator.of(sheetContext);
                        await repository.switchProfile(profile.id);
                        if (!mounted) return;
                        navigator.pop();
                        setState(() => _profile = repository.getProfile());
                      },
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _setProfileHidden(bool hidden) async {
    final previous = _profileHidden ?? (await _profile).hidden;
    if (!mounted) return;
    setState(() => _profileHidden = hidden);
    try {
      await context.read<ProfileRepository>().setProfileHidden(hidden);
    } catch (_) {
      if (!mounted) return;
      setState(() => _profileHidden = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('setting_update_failed'))),
      );
    }
  }

  Future<void> _signOut() async {
    setState(() => _signingOut = true);
    try {
      await context.read<AuthRepository>().logout();
      if (mounted) context.go('/login');
    } catch (_) {
      if (!mounted) return;
      setState(() => _signingOut = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr('sign_out_failed'))));
    }
  }

  String _membershipLabel(
      BuildContext context,
      Map<String, dynamic> membership,
      ) {
    final active = membership['active'] == true;
    if (!active) return context.tr('membership_inactive');
    final end = DateTime.tryParse(
      membership['membershipEnd']?.toString() ?? '',
    );
    if (end == null) return context.tr('membership_active');
    final date = MaterialLocalizations.of(context).formatMediumDate(end);
    return context.tr('membership_until', params: {'date': date});
  }

  Widget _entrance(int index, Widget child) {
    final start = (index * .08).clamp(0.0, 1.0).toDouble();
    final end = (start + .6).clamp(0.0, 1.0).toDouble();
    final animation = CurvedAnimation(
      parent: _entranceController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, .03),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleController>().locale;
    final themeMode = context.watch<ThemeController>().themeMode;
    final colors = Theme.of(context).colorScheme;
    final width = (MediaQuery.sizeOf(context).width - 40)
        .clamp(0.0, 640.0)
        .toDouble();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        Center(
          child: SizedBox(
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Dashboard header ─────────────────────────────────
                _entrance(
                  0,
                  FutureBuilder<ProfileModel>(
                    future: _profile,
                    builder: (context, pSnap) => FutureBuilder<Map<String, dynamic>>(
                      future: _membership,
                      builder: (context, mSnap) => _DashboardHeader(
                        name: pSnap.data?.name ?? '',
                        code: pSnap.data?.registrationCode ??
                            pSnap.data?.id ??
                            '',
                        membershipLabel: mSnap.hasError
                            ? context.tr('settings_load_failed')
                            : !mSnap.hasData
                            ? context.tr('loading')
                            : _membershipLabel(context, mSnap.data!),
                        membershipActive:
                        mSnap.data?['active'] == true,
                        onTap: () => context.push('/profile-edit'),
                        onMembershipTap: () => context.push('/membership'),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 26),

                // ── Preferences ──────────────────────────────────────
                _entrance(
                  1,
                  _SectionLabel(
                    title: context.tr('preferences'),
                    subtitle: context.tr('settings_personalize'),
                  ),
                ),
                const SizedBox(height: 12),
                _entrance(
                  2,
                  _PreferencesCard(
                    languageCode: locale.languageCode,
                    themeMode: themeMode,
                  ),
                ),
                const SizedBox(height: 26),

                // ── Quick actions (2-col tile grid) ──────────────────
                _entrance(
                  3,
                  _SectionLabel(title: context.tr('account_profile')),
                ),
                const SizedBox(height: 12),
                _entrance(
                  4,
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            _ActionTile(
                              icon: Icons.assignment_ind_outlined,
                              title: context.tr('registration_title'),
                              onTap: () =>
                                  context.push('/registration-flow'),
                            ),
                            const SizedBox(height: 10),
                            _ActionTile(
                              icon: Icons.switch_account_outlined,
                              title: context.tr('switch_profile'),
                              onTap: _showProfileSwitcher,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          children: [
                            _ActionTile(
                              icon: Icons.tune_rounded,
                              title: context.tr('partner_preferences'),
                              onTap: () =>
                                  context.push('/partner-preferences'),
                            ),
                            const SizedBox(height: 10),
                            _ActionTile(
                              icon: Icons.shield_outlined,
                              title: context.tr('privacy_safety'),
                              onTap: () => context.push('/privacy-policy'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),

                // ── Toggles ──────────────────────────────────────────
                _entrance(
                  5,
                  _SectionLabel(title: context.tr('membership_relationship')),
                ),
                const SizedBox(height: 12),
                _entrance(
                  6,
                  _ToggleGroup(
                    children: [
                      FutureBuilder<ProfileModel>(
                        future: _profile,
                        builder: (context, snapshot) => _ToggleRow(
                          icon: Icons.visibility_off_outlined,
                          title: context.tr('hide_profile'),
                          subtitle: context.tr('hide_profile_hint'),
                          value: _profileHidden ??
                              snapshot.data?.hidden ??
                              false,
                          enabled: snapshot.hasData,
                          onChanged: _setProfileHidden,
                        ),
                      ),
                      FutureBuilder<ProfileModel>(
                        future: _profile,
                        builder: (context, snapshot) => _ToggleRow(
                          icon: Icons.favorite_outline_rounded,
                          title: context.tr('relationship_completed'),
                          subtitle:
                          context.tr('relationship_completed_hint'),
                          value: _relationshipCompleted ??
                              snapshot.data?.relationshipCompleted ??
                              false,
                          enabled: snapshot.hasData,
                          onChanged: _setRelationshipCompleted,
                          isLast: true,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),

                // ── Support & safety ─────────────────────────────────
                _entrance(
                  7,
                  _SectionLabel(title: context.tr('trust_support')),
                ),
                const SizedBox(height: 12),
                _entrance(
                  8,
                  _LinkGroup(
                    children: [
                      _LinkRow(
                        icon: Icons.block_outlined,
                        title: context.tr('blocklist'),
                        subtitle: context.tr('blocklist_hint'),
                        onTap: () => context.push('/blocklist'),
                      ),
                      _LinkRow(
                        icon: Icons.info_outline_rounded,
                        title: context.tr('responsibility_disclaimer'),
                        subtitle: context.tr('responsibility_hint'),
                        onTap: () => context.push('/disclaimer'),
                      ),
                      _LinkRow(
                        icon: Icons.chat_outlined,
                        title: context.tr('whatsapp_support'),
                        subtitle: context.tr('support_description'),
                        onTap: () => launchUrl(
                          Uri.parse('https://wa.me/'),
                          mode: LaunchMode.externalApplication,
                        ),
                      ),
                      _LinkRow(
                        icon: Icons.email_outlined,
                        title: context.tr('email_support'),
                        subtitle: context.tr('support_description'),
                        onTap: () => launchUrl(
                          Uri.parse(
                            'mailto:support@khatirishtey.com?subject=App%20support',
                          ),
                        ),
                        isLast: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),

                // ── Sign out ─────────────────────────────────────────
                _entrance(
                  9,
                  _SignOutCard(
                    signingOut: _signingOut,
                    onTap: _signingOut ? null : _signOut,
                  ),
                ),
                const SizedBox(height: 28),
                Center(
                  child: Text(
                    '${context.tr('made_with_care')}  ·  ${context.tr('version')} 1.0.0',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      letterSpacing: .3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/* ================================================================== */
/*  Dashboard header                                                  */
/* ================================================================== */

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.name,
    required this.code,
    required this.membershipLabel,
    required this.membershipActive,
    required this.onTap,
    required this.onMembershipTap,
  });

  final String name;
  final String code;
  final String membershipLabel;
  final bool membershipActive;
  final VoidCallback onTap;
  final VoidCallback onMembershipTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final displayName = name.isEmpty ? context.tr('profile') : name;

    return Container(
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          // Top section — avatar, name, chevron
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: colors.onPrimary.withValues(alpha: .18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        displayName.substring(0, 1).toUpperCase(),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: colors.onPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: colors.onPrimary,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            code.isEmpty
                                ? context.tr('registration_pending')
                                : code,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color:
                              colors.onPrimary.withValues(alpha: .75),
                              letterSpacing: .3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 15,
                      color: colors.onPrimary.withValues(alpha: .7),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Divider
          Container(
            height: 1,
            color: colors.onPrimary.withValues(alpha: .12),
          ),
          // Bottom strip — membership row
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onMembershipTap,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(28),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: colors.onPrimary.withValues(alpha: .18),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        membershipActive
                            ? Icons.verified_rounded
                            : Icons.verified_outlined,
                        size: 15,
                        color: colors.onPrimary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        membershipLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onPrimary.withValues(alpha: .88),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: colors.onPrimary.withValues(alpha: .55),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ================================================================== */
/*  Section label                                                     */
/* ================================================================== */

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title, this.subtitle});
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
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w800,
              letterSpacing: -.1,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 3),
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

/* ================================================================== */
/*  Preferences card — language pills + appearance segmented control */
/* ================================================================== */

class _PreferencesCard extends StatelessWidget {
  const _PreferencesCard({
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: .4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Language row
          Row(
            children: [
              Icon(Icons.translate_rounded,
                  size: 16, color: colors.onSurfaceVariant),
              const SizedBox(width: 8),
              Text(
                context.tr('language'),
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: .2,
                ),
              ),
              const Spacer(),
              _MiniPill(
                label: context.tr('english'),
                selected: !isHindi,
                onTap: () => context.read<LocaleController>().setLocale(
                  const Locale('en', 'IN'),
                ),
              ),
              const SizedBox(width: 6),
              _MiniPill(
                label: context.tr('hindi'),
                selected: isHindi,
                onTap: () => context.read<LocaleController>().setLocale(
                  const Locale('hi', 'IN'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Appearance row
          Row(
            children: [
              Icon(Icons.palette_outlined,
                  size: 16, color: colors.onSurfaceVariant),
              const SizedBox(width: 8),
              Text(
                context.tr('appearance'),
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: .2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _Segmented(
            mode: themeMode,
            onChanged: (mode) =>
                context.read<ThemeController>().setThemeMode(mode),
          ),
        ],
      ),
    );
  }
}

class _MiniPill extends StatelessWidget {
  const _MiniPill({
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
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? colors.primary
              : colors.surfaceContainerHighest.withValues(alpha: .6),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.mode, required this.onChanged});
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

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: options.map((option) {
          final selected = mode == option.$1;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(option.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? colors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: selected
                      ? [
                    BoxShadow(
                      color: colors.shadow.withValues(alpha: .08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      option.$3,
                      size: 15,
                      color: selected
                          ? colors.primary
                          : colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        context.tr(option.$2),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: selected
                              ? colors.onSurface
                              : colors.onSurfaceVariant,
                          fontWeight: selected
                              ? FontWeight.w700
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
    );
  }
}

/* ================================================================== */
/*  Action tile                                                       */
/* ================================================================== */

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: .4),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 18, color: colors.primary),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                  letterSpacing: -.1,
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
/*  Toggle group with ToggleRows                                      */
/* ================================================================== */

class _ToggleGroup extends StatelessWidget {
  const _ToggleGroup({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: .4),
        ),
      ),
      child: Column(children: children),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.enabled,
    required this.onChanged,
    this.isLast = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withValues(alpha: .7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: colors.onSurfaceVariant),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: -.1,
                      ),
                    ),
                    const SizedBox(height: 3),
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
        ),
        if (!isLast)
          Divider(
            height: 1,
            thickness: 1,
            indent: 62,
            endIndent: 16,
            color: colors.outlineVariant.withValues(alpha: .35),
          ),
      ],
    );
  }
}

/* ================================================================== */
/*  Link group                                                        */
/* ================================================================== */

class _LinkGroup extends StatelessWidget {
  const _LinkGroup({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: .4),
        ),
      ),
      child: Column(children: children),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.isLast = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withValues(alpha: .7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 17, color: colors.onSurfaceVariant),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: -.1,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 3),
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
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: colors.onSurfaceVariant.withValues(alpha: .6),
                ),
              ],
            ),
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            thickness: 1,
            indent: 62,
            endIndent: 16,
            color: colors.outlineVariant.withValues(alpha: .35),
          ),
      ],
    );
  }
}

/* ================================================================== */
/*  Sign out                                                          */
/* ================================================================== */

class _SignOutCard extends StatelessWidget {
  const _SignOutCard({required this.signingOut, required this.onTap});
  final bool signingOut;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: .4),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: colors.error.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  signingOut
                      ? Icons.hourglass_top_rounded
                      : Icons.logout_rounded,
                  size: 17,
                  color: colors.error,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.tr('sign_out'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.error,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.1,
                  ),
                ),
              ),
              if (signingOut)
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(colors.error),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}