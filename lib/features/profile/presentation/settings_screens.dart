import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/localization_extension.dart';
import '../data/profile_repository.dart';

class PolicyScreen extends StatelessWidget {
  const PolicyScreen({super.key, this.disclaimerOnly = false});
  final bool disclaimerOnly;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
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
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
        children: [
          for (final section in sections) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.shield_outlined, color: colors.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            context.tr(section.$1),
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.tr(section.$2),
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(height: 1.55),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class MembershipScreen extends StatelessWidget {
  const MembershipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final future = context.read<ProfileRepository>().getMembershipStatus();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('active_membership'))),
      body: FutureBuilder<Map<String, dynamic>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(context.tr('settings_load_failed')));
          }
          final membership = snapshot.data ?? const <String, dynamic>{};
          final active = membership['active'] == true;
          final end = membership['membershipEnd']?.toString();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                color: active
                    ? colors.primaryContainer
                    : colors.surfaceContainerHighest,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      Icon(
                        active
                            ? Icons.verified_rounded
                            : Icons.pause_circle_outline,
                        size: 52,
                        color: colors.primary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        active
                            ? context.tr('membership_active')
                            : context.tr('membership_inactive'),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (end != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          context.tr('valid_until', params: {'date': end}),
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.groups_outlined),
                  title: Text(context.tr('matching_available')),
                  subtitle: Text(
                    membership['matchingAvailable'] == true
                        ? context.tr('enabled')
                        : context.tr('disabled'),
                  ),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.history_rounded),
                  title: Text(context.tr('payment_history')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/payment-history'),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.payments_outlined),
                  title: Text(context.tr('refund_eligible')),
                  subtitle: Text(
                    membership['refundEligible'] == true
                        ? context.tr('yes')
                        : context.tr('no'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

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
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('partner_preferences'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            context.tr('marital_status'),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: 'engagement',
                label: Text(context.tr('engaged')),
              ),
              ButtonSegment(
                value: 'unmarried',
                label: Text(context.tr('unmarried')),
              ),
              ButtonSegment(
                value: 'widowed',
                label: Text(context.tr('widowed')),
              ),
            ],
            selected: {_status},
            onSelectionChanged: (value) =>
                setState(() => _status = value.first),
          ),
          const SizedBox(height: 22),
          Text(
            context.tr('manglik'),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'no', label: Text(context.tr('no'))),
              ButtonSegment(value: 'yes', label: Text(context.tr('yes'))),
              ButtonSegment(
                value: 'unknown',
                label: Text(context.tr('dont_mind')),
              ),
            ],
            selected: {_manglik},
            onSelectionChanged: (value) =>
                setState(() => _manglik = value.first),
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(context.tr('save_changes')),
          ),
        ],
      ),
    );
  }
}
