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
      duration: const Duration(milliseconds: 850),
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
    final start = index * .1;
    final end = (start + .5).clamp(0.0, 1.0).toDouble();
    final animation = CurvedAnimation(
      parent: _entranceController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, .035),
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
        .clamp(0.0, 620.0)
        .toDouble();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 112),
      children: [
        Center(
          child: SizedBox(
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _entrance(
                  0,
                  FutureBuilder<ProfileModel>(
                    future: _profile,
                    builder: (context, snapshot) => _AccountOverview(
                      name: snapshot.data?.name ?? '',
                      code:
                          snapshot.data?.registrationCode ??
                          snapshot.data?.id ??
                          '',
                      onTap: () => context.push('/profile-edit'),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                _entrance(
                  1,
                  _Section(
                    title: context.tr('preferences'),
                    subtitle: context.tr('settings_personalize'),
                    child: Column(
                      children: [
                        _LanguageSelector(languageCode: locale.languageCode),
                        const SizedBox(height: 18),
                        _AppearanceSelector(mode: themeMode),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                _entrance(
                  2,
                  _Section(
                    title: context.tr('account_profile'),
                    child: _SettingsGroup(
                      children: [
                        _SettingRow(
                          icon: Icons.assignment_ind_outlined,
                          title: context.tr('registration_title'),
                          subtitle: context.tr('registration_subtitle'),
                          onTap: () => context.push('/registration-flow'),
                        ),
                        _SettingDivider(color: colors.outlineVariant),
                        _SettingRow(
                          icon: Icons.tune_rounded,
                          title: context.tr('partner_preferences'),
                          onTap: () => context.push('/partner-preferences'),
                        ),
                        _SettingDivider(color: colors.outlineVariant),
                        _SettingRow(
                          icon: Icons.switch_account_outlined,
                          title: context.tr('switch_profile'),
                          subtitle: context.tr('switch_profile_hint'),
                          onTap: _showProfileSwitcher,
                        ),
                        _SettingDivider(color: colors.outlineVariant),
                        _SettingRow(
                          icon: Icons.shield_outlined,
                          title: context.tr('privacy_safety'),
                          onTap: () => context.push('/privacy-policy'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                _entrance(
                  3,
                  _Section(
                    title: context.tr('membership_relationship'),
                    child: _SettingsGroup(
                      children: [
                        FutureBuilder<Map<String, dynamic>>(
                          future: _membership,
                          builder: (context, snapshot) {
                            final status = snapshot.hasError
                                ? context.tr('settings_load_failed')
                                : !snapshot.hasData
                                ? context.tr('loading')
                                : _membershipLabel(context, snapshot.data!);
                            return _SettingRow(
                              icon: Icons.verified_user_outlined,
                              title: context.tr('active_membership'),
                              subtitle: status,
                              onTap: () => context.push('/membership'),
                            );
                          },
                        ),
                        _SettingDivider(color: colors.outlineVariant),
                        _SettingRow(
                          icon: Icons.schedule_outlined,
                          title: context.tr('profile_editing'),
                          subtitle: context.tr('profile_editing_wait'),
                          onTap: () => context.push('/profile-edit'),
                        ),
                        _SettingDivider(color: colors.outlineVariant),
                        _SettingRow(
                          icon: Icons.visibility_off_outlined,
                          title: context.tr('hide_profile'),
                          subtitle: context.tr('hide_profile_hint'),
                          trailing: FutureBuilder<ProfileModel>(
                            future: _profile,
                            builder: (context, snapshot) => Switch.adaptive(
                              value:
                                  _profileHidden ??
                                  snapshot.data?.hidden ??
                                  false,
                              activeTrackColor: colors.primary,
                              onChanged: snapshot.hasData
                                  ? (value) => _setProfileHidden(value)
                                  : null,
                            ),
                          ),
                        ),
                        _SettingDivider(color: colors.outlineVariant),
                        _SettingRow(
                          icon: Icons.favorite_outline_rounded,
                          title: context.tr('relationship_completed'),
                          subtitle: context.tr('relationship_completed_hint'),
                          trailing: FutureBuilder<ProfileModel>(
                            future: _profile,
                            builder: (context, snapshot) => Switch.adaptive(
                              value:
                                  _relationshipCompleted ??
                                  snapshot.data?.relationshipCompleted ??
                                  false,
                              activeTrackColor: colors.primary,
                              onChanged: snapshot.hasData
                                  ? (value) => _setRelationshipCompleted(value)
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                _entrance(
                  4,
                  _Section(
                    title: context.tr('trust_support'),
                    child: _SettingsGroup(
                      children: [
                        _SettingRow(
                          icon: Icons.block_outlined,
                          title: context.tr('blocklist'),
                          subtitle: context.tr('blocklist_hint'),
                          onTap: () => context.push('/blocklist'),
                        ),
                        _SettingDivider(color: colors.outlineVariant),
                        _SettingRow(
                          icon: Icons.info_outline_rounded,
                          title: context.tr('responsibility_disclaimer'),
                          subtitle: context.tr('responsibility_hint'),
                          onTap: () => context.push('/disclaimer'),
                        ),
                        _SettingDivider(color: colors.outlineVariant),
                        _SettingRow(
                          icon: Icons.chat_outlined,
                          title: context.tr('whatsapp_support'),
                          subtitle: context.tr('support_description'),
                          onTap: () => launchUrl(
                            Uri.parse('https://wa.me/'),
                            mode: LaunchMode.externalApplication,
                          ),
                        ),
                        _SettingDivider(color: colors.outlineVariant),
                        _SettingRow(
                          icon: Icons.email_outlined,
                          title: context.tr('email_support'),
                          subtitle: context.tr('support_description'),
                          onTap: () => launchUrl(
                            Uri.parse(
                              'mailto:support@khatirishtey.com?subject=App%20support',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _entrance(
                  5,
                  _SettingsGroup(
                    children: [
                      _SettingRow(
                        icon: _signingOut
                            ? Icons.hourglass_top_rounded
                            : Icons.logout_rounded,
                        title: context.tr('sign_out'),
                        iconColor: colors.error,
                        titleColor: colors.error,
                        showArrow: false,
                        onTap: _signingOut ? null : _signOut,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Center(
                  child: Text(
                    '${context.tr('made_with_care')}  ·  ${context.tr('version')} 1.0.0',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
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

class _AccountOverview extends StatelessWidget {
  const _AccountOverview({
    required this.name,
    required this.code,
    required this.onTap,
  });
  final String name;
  final String code;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.primaryContainer,
            colors.secondaryContainer.withValues(alpha: .82),
            colors.primaryContainer.withValues(alpha: .62),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: .16),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: colors.surface.withValues(alpha: .8),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        Icons.family_restroom_rounded,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name.isEmpty ? context.tr('profile') : name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            code.isEmpty
                                ? context.tr('registration_pending')
                                : code,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onPrimaryContainer.withValues(
                                alpha: .75,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: colors.onPrimaryContainer,
                      size: 19,
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                Text(
                  context.tr('registration_subtitle'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onPrimaryContainer.withValues(alpha: .78),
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

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.subtitle});
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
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
        ),
        child,
      ],
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: .07),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _SettingDivider extends StatelessWidget {
  const _SettingDivider({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, indent: 56, endIndent: 14, color: color);
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.iconColor,
    this.titleColor,
    this.showArrow = true,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Color? iconColor;
  final Color? titleColor;
  final bool showArrow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tint = iconColor ?? colors.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            SizedBox(width: 28, child: Icon(icon, color: tint, size: 19)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: titleColor ?? colors.onSurface,
                      fontWeight: FontWeight.w600,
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
            ),
            if (trailing != null)
              trailing!
            else if (showArrow)
              Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector({required this.languageCode});
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final isHindi = languageCode == 'hi';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('language'),
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            Expanded(
              child: _ChoiceButton(
                label: context.tr('english'),
                selected: !isHindi,
                onTap: () => context.read<LocaleController>().setLocale(
                  const Locale('en', 'IN'),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _ChoiceButton(
                label: context.tr('hindi'),
                selected: isHindi,
                onTap: () => context.read<LocaleController>().setLocale(
                  const Locale('hi', 'IN'),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AppearanceSelector extends StatelessWidget {
  const _AppearanceSelector({required this.mode});
  final ThemeMode mode;

  @override
  Widget build(BuildContext context) {
    final options = [
      (ThemeMode.system, 'theme_system', Icons.settings_brightness_rounded),
      (ThemeMode.light, 'theme_light', Icons.light_mode_rounded),
      (ThemeMode.dark, 'theme_dark', Icons.dark_mode_rounded),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('appearance'),
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 9),
        Row(
          children: options.map((option) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: option.$1 == ThemeMode.dark ? 0 : 8,
                ),
                child: _ChoiceButton(
                  label: context.tr(option.$2),
                  icon: option.$3,
                  selected: mode == option.$1,
                  onTap: () =>
                      context.read<ThemeController>().setThemeMode(option.$1),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        constraints: const BoxConstraints(minHeight: 42),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? colors.primaryContainer : colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? colors.primary : colors.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: selected ? colors.primary : colors.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: selected
                      ? colors.onPrimaryContainer
                      : colors.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
