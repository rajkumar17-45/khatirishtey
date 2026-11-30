// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../app/localization/localization_extension.dart';
// import '../data/profile_repository.dart';
//
// class PolicyScreen extends StatelessWidget {
//   const PolicyScreen({super.key, this.disclaimerOnly = false});
//   final bool disclaimerOnly;
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     final sections = disclaimerOnly
//         ? const [
//             ('responsibility_disclaimer', 'responsibility_hint'),
//             ('user_responsibility', 'user_responsibility_body'),
//           ]
//         : const [
//             ('privacy_safety', 'privacy_policy_body'),
//             ('mobile_privacy', 'mobile_privacy_body'),
//             ('terms_title', 'terms_body'),
//             ('responsibility_disclaimer', 'responsibility_hint'),
//           ];
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           context.tr(
//             disclaimerOnly ? 'responsibility_disclaimer' : 'privacy_policy',
//           ),
//         ),
//       ),
//       body: ListView(
//         padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
//         children: [
//           for (final section in sections) ...[
//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(18),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Icon(Icons.shield_outlined, color: colors.primary),
//                         const SizedBox(width: 10),
//                         Expanded(
//                           child: Text(
//                             context.tr(section.$1),
//                             style: Theme.of(context).textTheme.titleMedium
//                                 ?.copyWith(fontWeight: FontWeight.w800),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 10),
//                     Text(
//                       context.tr(section.$2),
//                       style: Theme.of(
//                         context,
//                       ).textTheme.bodyMedium?.copyWith(height: 1.55),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 12),
//           ],
//         ],
//       ),
//     );
//   }
// }
//
// class MembershipScreen extends StatelessWidget {
//   const MembershipScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     final future = context.read<ProfileRepository>().getMembershipStatus();
//     return Scaffold(
//       appBar: AppBar(title: Text(context.tr('active_membership'))),
//       body: FutureBuilder<Map<String, dynamic>>(
//         future: future,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           if (snapshot.hasError) {
//             return Center(child: Text(context.tr('settings_load_failed')));
//           }
//           final membership = snapshot.data ?? const <String, dynamic>{};
//           final active = membership['active'] == true;
//           final end = membership['membershipEnd']?.toString();
//           return ListView(
//             padding: const EdgeInsets.all(20),
//             children: [
//               Card(
//                 color: active
//                     ? colors.primaryContainer
//                     : colors.surfaceContainerHighest,
//                 child: Padding(
//                   padding: const EdgeInsets.all(22),
//                   child: Column(
//                     children: [
//                       Icon(
//                         active
//                             ? Icons.verified_rounded
//                             : Icons.pause_circle_outline,
//                         size: 52,
//                         color: colors.primary,
//                       ),
//                       const SizedBox(height: 12),
//                       Text(
//                         active
//                             ? context.tr('membership_active')
//                             : context.tr('membership_inactive'),
//                         style: Theme.of(context).textTheme.titleLarge?.copyWith(
//                           fontWeight: FontWeight.w900,
//                         ),
//                       ),
//                       if (end != null) ...[
//                         const SizedBox(height: 6),
//                         Text(
//                           context.tr('valid_until', params: {'date': end}),
//                           style: TextStyle(color: colors.onSurfaceVariant),
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 14),
//               Card(
//                 child: ListTile(
//                   leading: const Icon(Icons.groups_outlined),
//                   title: Text(context.tr('matching_available')),
//                   subtitle: Text(
//                     membership['matchingAvailable'] == true
//                         ? context.tr('enabled')
//                         : context.tr('disabled'),
//                   ),
//                 ),
//               ),
//               Card(
//                 child: ListTile(
//                   leading: const Icon(Icons.history_rounded),
//                   title: Text(context.tr('payment_history')),
//                   trailing: const Icon(Icons.chevron_right),
//                   onTap: () => context.push('/payment-history'),
//                 ),
//               ),
//               Card(
//                 child: ListTile(
//                   leading: const Icon(Icons.payments_outlined),
//                   title: Text(context.tr('refund_eligible')),
//                   subtitle: Text(
//                     membership['refundEligible'] == true
//                         ? context.tr('yes')
//                         : context.tr('no'),
//                   ),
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
// class PartnerPreferencesScreen extends StatefulWidget {
//   const PartnerPreferencesScreen({super.key});
//
//   @override
//   State<PartnerPreferencesScreen> createState() =>
//       _PartnerPreferencesScreenState();
// }
//
// class _PartnerPreferencesScreenState extends State<PartnerPreferencesScreen> {
//   String _status = 'engagement';
//   String _manglik = 'no';
//   bool _saving = false;
//
//   Future<void> _save() async {
//     setState(() => _saving = true);
//     await Future<void>.delayed(const Duration(milliseconds: 400));
//     if (!mounted) return;
//     setState(() => _saving = false);
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(SnackBar(content: Text(context.tr('preferences_saved'))));
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text(context.tr('partner_preferences'))),
//       body: ListView(
//         padding: const EdgeInsets.all(20),
//         children: [
//           Text(
//             context.tr('marital_status'),
//             style: Theme.of(context).textTheme.titleSmall,
//           ),
//           const SizedBox(height: 8),
//           SegmentedButton<String>(
//             segments: [
//               ButtonSegment(
//                 value: 'engagement',
//                 label: Text(context.tr('engaged')),
//               ),
//               ButtonSegment(
//                 value: 'unmarried',
//                 label: Text(context.tr('unmarried')),
//               ),
//               ButtonSegment(
//                 value: 'widowed',
//                 label: Text(context.tr('widowed')),
//               ),
//             ],
//             selected: {_status},
//             onSelectionChanged: (value) =>
//                 setState(() => _status = value.first),
//           ),
//           const SizedBox(height: 22),
//           Text(
//             context.tr('manglik'),
//             style: Theme.of(context).textTheme.titleSmall,
//           ),
//           const SizedBox(height: 8),
//           SegmentedButton<String>(
//             segments: [
//               ButtonSegment(value: 'no', label: Text(context.tr('no'))),
//               ButtonSegment(value: 'yes', label: Text(context.tr('yes'))),
//               ButtonSegment(
//                 value: 'unknown',
//                 label: Text(context.tr('dont_mind')),
//               ),
//             ],
//             selected: {_manglik},
//             onSelectionChanged: (value) =>
//                 setState(() => _manglik = value.first),
//           ),
//           const SizedBox(height: 28),
//           FilledButton.icon(
//             onPressed: _saving ? null : _save,
//             icon: _saving
//                 ? const SizedBox.square(
//                     dimension: 18,
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   )
//                 : const Icon(Icons.save_outlined),
//             label: Text(context.tr('save_changes')),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/localization_extension.dart';
import '../data/profile_repository.dart';

/* ================================================================== */
/*  POLICY SCREEN                                                     */
/* ================================================================== */

class PolicyScreen extends StatelessWidget {
  const PolicyScreen({super.key, this.disclaimerOnly = false});
  final bool disclaimerOnly;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final sections = disclaimerOnly
        ? const [
      ('responsibility_disclaimer', 'responsibility_hint'),
      ('user_responsibility', 'user_responsibility_body'),
    ]
        : const [
      ('privacy_safety', 'privacy_policy_body'),
      ('mobile_privacy', 'mobile_privacy_body'),
      ('terms_title', 'terms_body'),
      ('responsibility_disclaimer', 'responsibility_hint'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.tr(
            disclaimerOnly ? 'responsibility_disclaimer' : 'privacy_policy',
          ),
        ),
        elevation: 0,
        scrolledUnderElevation: 0.5,
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          // ── Intro block ────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'DOCUMENT',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2.4,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 1,
                        color: colors.outlineVariant.withValues(alpha: .6),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Icon(
                      Icons.shield_outlined,
                      size: 15,
                      color: colors.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  context.tr(
                    disclaimerOnly
                        ? 'responsibility_disclaimer'
                        : 'privacy_policy',
                  ),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.8,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),

          // ── Sections with numbered editorial headers ──────────
          ...sections.asMap().entries.map((entry) {
            final i = entry.key;
            final section = entry.value;
            return _PolicySection(
              index: (i + 1).toString().padLeft(2, '0'),
              title: context.tr(section.$1),
              body: context.tr(section.$2),
              isLast: i == sections.length - 1,
            );
          }),
        ],
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  const _PolicySection({
    required this.index,
    required this.title,
    required this.body,
    required this.isLast,
  });

  final String index;
  final String title;
  final String body;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                index,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colors.primary.withValues(alpha: .45),
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.3,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 40),
            child: Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.65,
                letterSpacing: .1,
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (!isLast)
            Container(
              height: 1,
              color: colors.outlineVariant.withValues(alpha: .35),
            ),
          if (!isLast) const SizedBox(height: 20),
        ],
      ),
    );
  }
}

/* ================================================================== */
/*  MEMBERSHIP SCREEN                                                 */
/* ================================================================== */

class MembershipScreen extends StatelessWidget {
  const MembershipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final future = context.read<ProfileRepository>().getMembershipStatus();

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('active_membership')),
        elevation: 0,
        scrolledUnderElevation: 0.5,
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.primary,
                ),
              ),
            );
          }
          if (snapshot.hasError) {
            return Center(child: Text(context.tr('settings_load_failed')));
          }
          final membership = snapshot.data ?? const <String, dynamic>{};
          final active = membership['active'] == true;
          final end = membership['membershipEnd']?.toString();
          final dateLabel = end == null
              ? null
              : MaterialLocalizations.of(context)
              .formatMediumDate(DateTime.tryParse(end) ?? DateTime.now());

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              // ── Hero status card ───────────────────────────────
              _MembershipHero(
                active: active,
                dateLabel: dateLabel,
              ),
              const SizedBox(height: 24),

              // ── Detail rows ────────────────────────────────────
              _SectionLabel(text: context.tr('membership_details')),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: colors.outlineVariant.withValues(alpha: .4),
                  ),
                ),
                child: Column(
                  children: [
                    _DetailRow(
                      icon: Icons.groups_outlined,
                      title: context.tr('matching_available'),
                      value: membership['matchingAvailable'] == true
                          ? context.tr('enabled')
                          : context.tr('disabled'),
                    ),
                    _Hairline(colors: colors),
                    _DetailRow(
                      icon: Icons.payments_outlined,
                      title: context.tr('refund_eligible'),
                      value: membership['refundEligible'] == true
                          ? context.tr('yes')
                          : context.tr('no'),
                    ),
                    _Hairline(colors: colors),
                    _DetailRow(
                      icon: Icons.history_rounded,
                      title: context.tr('payment_history'),
                      value: '',
                      showArrow: true,
                      onTap: () => context.push('/payment-history'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MembershipHero extends StatelessWidget {
  const _MembershipHero({required this.active, required this.dateLabel});
  final bool active;
  final String? dateLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: active ? colors.primary : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          // Radial-ish ring around the icon
          SizedBox(
            width: 88,
            height: 88,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: (active ? colors.onPrimary : colors.onSurfaceVariant)
                          .withValues(alpha: .22),
                      width: 2,
                    ),
                  ),
                ),
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (active ? colors.onPrimary : colors.onSurfaceVariant)
                        .withValues(alpha: .12),
                  ),
                ),
                Icon(
                  active
                      ? Icons.verified_rounded
                      : Icons.pause_circle_outline_rounded,
                  size: 32,
                  color: active ? colors.onPrimary : colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            active
                ? context.tr('membership_active')
                : context.tr('membership_inactive'),
            style: theme.textTheme.headlineSmall?.copyWith(
              color: active ? colors.onPrimary : colors.onSurface,
              fontWeight: FontWeight.w800,
              letterSpacing: -.8,
            ),
            textAlign: TextAlign.center,
          ),
          if (dateLabel != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: (active ? colors.onPrimary : colors.onSurfaceVariant)
                    .withValues(alpha: .14),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.event_outlined,
                    size: 13,
                    color: active
                        ? colors.onPrimary
                        : colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    context.tr('valid_until', params: {'date': dateLabel!}),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: active
                          ? colors.onPrimary
                          : colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          color: colors.onSurfaceVariant,
          fontWeight: FontWeight.w800,
          letterSpacing: .8,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.title,
    required this.value,
    this.showArrow = false,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final bool showArrow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: .09),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 17, color: colors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: -.1,
                ),
              ),
            ),
            if (value.isNotEmpty)
              Text(
                value,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (showArrow) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: colors.onSurfaceVariant.withValues(alpha: .7),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline({required this.colors});
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 62, right: 16),
    child: Container(
      height: 1,
      color: colors.outlineVariant.withValues(alpha: .35),
    ),
  );
}

/* ================================================================== */
/*  PARTNER PREFERENCES SCREEN                                        */
/* ================================================================== */

class PartnerPreferencesScreen extends StatefulWidget {
  const PartnerPreferencesScreen({super.key});

  @override
  State<PartnerPreferencesScreen> createState() =>
      _PartnerPreferencesScreenState();
}

class _PartnerPreferencesScreenState extends State<PartnerPreferencesScreen> {
  String _status = 'engagement';
  String _manglik = 'no';
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.tr('preferences_saved'))));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('partner_preferences')),
        elevation: 0,
        scrolledUnderElevation: 0.5,
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          // ── Intro ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'PREFERENCES',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2.4,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 1,
                        color: colors.outlineVariant.withValues(alpha: .6),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  context.tr('partner_preferences'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.8,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),

          // ── Marital status ─────────────────────────────────────
          _PreferenceSection(
            index: '01',
            title: context.tr('marital_status'),
            child: _SegmentGroup(
              options: [
                ('engagement', context.tr('engaged')),
                ('unmarried', context.tr('unmarried')),
                ('widowed', context.tr('widowed')),
              ],
              value: _status,
              onChanged: (v) => setState(() => _status = v),
            ),
          ),
          const SizedBox(height: 20),

          // ── Manglik ────────────────────────────────────────────
          _PreferenceSection(
            index: '02',
            title: context.tr('manglik'),
            child: _SegmentGroup(
              options: [
                ('no', context.tr('no')),
                ('yes', context.tr('yes')),
                ('unknown', context.tr('dont_mind')),
              ],
              value: _manglik,
              onChanged: (v) => setState(() => _manglik = v),
            ),
          ),
          const SizedBox(height: 32),

          // ── Save ───────────────────────────────────────────────
          FilledButton(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: _saving ? null : _save,
            child: _saving
                ? SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor:
                AlwaysStoppedAnimation(colors.onPrimary),
              ),
            )
                : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_rounded, size: 18),
                const SizedBox(width: 8),
                Text(
                  context.tr('save_changes'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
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

class _PreferenceSection extends StatelessWidget {
  const _PreferenceSection({
    required this.index,
    required this.title,
    required this.child,
  });

  final String index;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              index,
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.primary.withValues(alpha: .45),
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.3,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.only(left: 40),
          child: child,
        ),
      ],
    );
  }
}

class _SegmentGroup extends StatelessWidget {
  const _SegmentGroup({
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<(String, String)> options;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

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
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 12),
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
                    fontWeight:
                    selected ? FontWeight.w700 : FontWeight.w500,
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