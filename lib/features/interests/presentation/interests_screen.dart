import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/widgets/app_state_widgets.dart';
import '../data/interests_repository.dart';
import '../../../core/widgets/premium_ui.dart';

class InterestsScreen extends StatefulWidget {
  const InterestsScreen({super.key});

  @override
  State<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends State<InterestsScreen> {
  late Future<List<Map<String, dynamic>>> _requests;
  final Map<String, String> _updatedStatuses = {};
  final Set<String> _workingIds = {};
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _requests = context.read<InterestsRepository>().getInterests();
  }

  Future<void> _refresh() async {
    final future = context.read<InterestsRepository>().getInterests();
    setState(() => _requests = future);
    await future;
  }

  String _id(Map<String, dynamic> request) =>
      (request['id'] ?? request['interestId'] ?? '').toString();

  String _status(Map<String, dynamic> request) {
    final id = _id(request);
    return (_updatedStatuses[id] ?? request['status'] ?? 'pending')
        .toString()
        .toLowerCase();
  }

  Future<void> _respond(String id, String status) async {
    if (id.isEmpty || _workingIds.contains(id)) return;
    setState(() => _workingIds.add(id));
    try {
      final response = await context.read<InterestsRepository>().respond(
        id,
        status,
      );
      if (!mounted) return;
      setState(() {
        _updatedStatuses[id] = (response['status'] ?? status).toString();
        _workingIds.remove(id);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _workingIds.remove(id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('request_action_failed'))),
      );
    }
  }

  String _value(Map<String, dynamic> request, List<String> keys) {
    for (final key in keys) {
      final value = request[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _requests,
      builder: (context, snapshot) {
        final requests = snapshot.data ?? const <Map<String, dynamic>>[];
        final visible = requests.where((request) {
          final status = _status(request);
          if (status == 'rejected' || status == 'declined') return false;
          if (_filter == 'pending') return status == 'pending';
          if (_filter == 'accepted') return status == 'accepted';
          return true;
        }).toList();
        final acceptedCount = requests
            .where((request) => _status(request) == 'accepted')
            .length;

        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 112),
            children: [
              const SoftEntrance(
                child: EditorialHeader(
                  eyebrow: 'Family invitations',
                  title: 'Interest requests',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.tr('review_family'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 64),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (snapshot.hasError)
                AppErrorState(
                  message: context.tr('interests_load_failed'),
                  onRetry: _refresh,
                )
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: _CountLabel(
                        value: requests.length.toString(),
                        label: context.tr('received'),
                      ),
                    ),
                    Expanded(
                      child: _CountLabel(
                        value: acceptedCount.toString(),
                        label: context.tr('accepted'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  children:
                      [
                        ('all', 'all'),
                        ('pending', 'pending'),
                        ('accepted', 'accepted'),
                      ].map((option) {
                        final selected = _filter == option.$1;
                        return ChoiceChip(
                          label: Text(context.tr(option.$2)),
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => _filter = option.$1),
                        );
                      }).toList(),
                ),
                const SizedBox(height: 4),
                if (visible.isEmpty)
                  _EmptyRequests(isFiltered: _filter != 'all')
                else
                  ...visible.map((request) {
                    final id = _id(request);
                    final sender = request['sender'] ?? request['profile'];
                    final nested = sender is Map
                        ? Map<String, dynamic>.from(sender)
                        : const <String, dynamic>{};
                    final name =
                        _value(request, [
                          'profileName',
                          'senderName',
                          'name',
                        ]).isNotEmpty
                        ? _value(request, ['profileName', 'senderName', 'name'])
                        : _value(nested, ['name', 'profileName']);
                    final code = _value(request, [
                      'registrationCode',
                      'profileCode',
                      'senderId',
                    ]);
                    final status = _status(request);
                    final accepted = status == 'accepted';
                    return _InterestRequestRow(
                      name: name,
                      code: code,
                      accepted: accepted,
                      statusLabel: accepted
                          ? context.tr('accepted')
                          : context.tr('awaiting_response'),
                      loading: _workingIds.contains(id),
                      onAccept: () => _respond(id, 'accepted'),
                      onPass: () => _respond(id, 'rejected'),
                    );
                  }),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CountLabel extends StatelessWidget {
  const _CountLabel({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colors.primaryContainer.withValues(alpha: .72),
            colors.secondaryContainer.withValues(alpha: .40),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(value, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _InterestRequestRow extends StatelessWidget {
  const _InterestRequestRow({
    required this.name,
    required this.code,
    required this.accepted,
    required this.statusLabel,
    required this.loading,
    required this.onAccept,
    required this.onPass,
  });

  final String name;
  final String code;
  final bool accepted;
  final String statusLabel;
  final bool loading;
  final VoidCallback onAccept;
  final VoidCallback onPass;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final displayName = name.isEmpty ? context.tr('profile') : name;
    final displayCode = code.isEmpty ? context.tr('id_unavailable') : code;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.onPrimaryContainer,
                child: Text(
                  displayName.substring(0, 1).toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(displayName, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 3),
                    Text(
                      '${context.tr('profile_id')}  $displayCode',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                statusLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: accepted ? colors.primary : colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 56, bottom: 8),
          child: Row(
            children: [
              Icon(
                accepted ? Icons.call_outlined : Icons.lock_outline_rounded,
                size: 15,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  context.tr(
                    accepted ? 'mobile_revealed' : 'mobile_after_acceptance',
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!accepted)
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              spacing: 4,
              children: [
                TextButton(
                  onPressed: loading ? null : onPass,
                  child: Text(context.tr('pass')),
                ),
                TextButton.icon(
                  onPressed: loading ? null : onAccept,
                  icon: const Icon(Icons.favorite_border_rounded, size: 17),
                  label: Text(context.tr('accept_interest')),
                ),
              ],
            ),
          ),
        const Divider(height: 1),
      ],
    );
  }
}

class _EmptyRequests extends StatelessWidget {
  const _EmptyRequests({required this.isFiltered});
  final bool isFiltered;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 20),
      child: Column(
        children: [
          Icon(Icons.favorite_border_rounded, size: 30, color: colors.primary),
          const SizedBox(height: 12),
          Text(
            context.tr(isFiltered ? 'nothing_here' : 'no_interest_requests'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 5),
          Text(
            context.tr('new_requests_review'),
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
