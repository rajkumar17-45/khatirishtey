import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/widgets/app_state_widgets.dart';
import '../../../core/widgets/premium_ui.dart';
import '../data/interests_repository.dart';

class InterestsScreen extends StatefulWidget {
  const InterestsScreen({super.key});

  @override
  State<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends State<InterestsScreen> {
  late Future<List<Map<String, dynamic>>> _requests;
  final Map<String, String> _statuses = {};
  final Set<String> _working = {};
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _requests = _load();
  }

  Future<List<Map<String, dynamic>>> _load() {
    final repository = context.read<InterestsRepository>();
    return repository.isAvailable
        ? repository.getInterests()
        : Future.value(const []);
  }

  Future<void> _refresh() async {
    final next = _load();
    setState(() => _requests = next);
    await next;
  }

  String _value(Map<String, dynamic> item, List<String> keys) {
    for (final key in keys) {
      final value = item[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return '';
  }

  String _status(Map<String, dynamic> item) {
    final id = _value(item, ['id', 'interestId']);
    return (_statuses[id] ?? _value(item, ['status'])).toLowerCase();
  }

  Future<void> _respond(String id, String status) async {
    if (id.isEmpty || !_working.add(id)) return;
    setState(() {});
    try {
      final result = await context.read<InterestsRepository>().respond(
        id,
        status,
      );
      if (!mounted) return;
      final confirmed = _value(result, ['status']).toLowerCase();
      if (confirmed.isEmpty) {
        await _refresh();
        return;
      }
      setState(() => _statuses[id] = confirmed);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('request_action_failed'))),
      );
    } finally {
      if (mounted) setState(() => _working.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final repository = context.watch<InterestsRepository>();
    if (!repository.isAvailable) {
      return _page(
        context,
        child: AppEmptyState(
          icon: Icons.favorite_border_rounded,
          title: context.tr('interests_pending_title'),
          message: context.tr('interests_pending_body'),
        ),
      );
    }

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _requests,
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <Map<String, dynamic>>[];
        final pending = items
            .where((item) => _status(item) == 'pending')
            .toList();
        final accepted = items
            .where((item) => _status(item) == 'accepted')
            .toList();
        final visible = switch (_filter) {
          'pending' => pending,
          'accepted' => accepted,
          _ => items,
        };
        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
            children: [
              SoftEntrance(
                child: EditorialHeader(
                  eyebrow: context.tr('family_invitations'),
                  title: context.tr('interest_requests'),
                  subtitle: context.tr('review_family'),
                ),
              ),
              const SizedBox(height: 20),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 72),
                  child: AppLoading(),
                )
              else if (snapshot.hasError)
                SizedBox(
                  height: 300,
                  child: AppErrorState(
                    message: context.tr('interests_load_failed'),
                    onRetry: _refresh,
                  ),
                )
              else ...[
                _RequestFilters(
                  value: _filter,
                  counts: {
                    'all': items.length,
                    'pending': pending.length,
                    'accepted': accepted.length,
                  },
                  onChanged: (value) => setState(() => _filter = value),
                ),
                const SizedBox(height: 16),
                if (visible.isEmpty)
                  SizedBox(
                    height: 300,
                    child: AppEmptyState(
                      icon: Icons.favorite_outline_rounded,
                      title: context.tr('no_interest_requests'),
                      message: context.tr('new_requests_review'),
                    ),
                  )
                else
                  ...visible.map((item) {
                    final id = _value(item, ['id', 'interestId']);
                    final profileId = _value(item, ['profileId', 'senderId']);
                    final status = _status(item);
                    final direction = _value(item, ['direction']);
                    final canRespond =
                        status == 'pending' &&
                        direction != 'sent' &&
                        id.isNotEmpty;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _InterestCard(
                        item: item,
                        name: _value(item, [
                          'profileName',
                          'name',
                          'senderName',
                        ]),
                        subtitle: _value(item, [
                          'city',
                          'village',
                          'occupation',
                        ]),
                        status: status,
                        direction: direction,
                        loading: _working.contains(id),
                        actionUnavailable:
                            status == 'pending' &&
                            direction != 'sent' &&
                            id.isEmpty,
                        onOpen: profileId.isEmpty
                            ? null
                            : () => context.push('/profile-detail/$profileId'),
                        onAccept: canRespond
                            ? () => _respond(id, 'accepted')
                            : null,
                        onReject: canRespond
                            ? () => _respond(id, 'rejected')
                            : null,
                      ),
                    );
                  }),
              ],
              if (snapshot.connectionState != ConnectionState.waiting &&
                  !snapshot.hasError &&
                  items.isEmpty)
                Text(
                  context.tr('requests_refresh_hint'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _page(BuildContext context, {required Widget child}) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 112),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EditorialHeader(
          eyebrow: context.tr('family_invitations'),
          title: context.tr('interest_requests'),
          subtitle: context.tr('review_family'),
        ),
        Expanded(child: child),
      ],
    ),
  );
}

class _RequestFilters extends StatelessWidget {
  const _RequestFilters({
    required this.value,
    required this.counts,
    required this.onChanged,
  });

  final String value;
  final Map<String, int> counts;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => SegmentedButton<String>(
    segments: [
      for (final key in ['all', 'pending', 'accepted'])
        ButtonSegment(
          value: key,
          label: Text('${context.tr(key)} · ${counts[key] ?? 0}'),
        ),
    ],
    selected: {value},
    onSelectionChanged: (selection) => onChanged(selection.first),
    showSelectedIcon: false,
  );
}

class _InterestCard extends StatelessWidget {
  const _InterestCard({
    required this.item,
    required this.name,
    required this.subtitle,
    required this.status,
    required this.direction,
    required this.loading,
    required this.actionUnavailable,
    required this.onOpen,
    required this.onAccept,
    required this.onReject,
  });

  final Map<String, dynamic> item;
  final String name;
  final String subtitle;
  final String status;
  final String direction;
  final bool loading;
  final bool actionUnavailable;
  final VoidCallback? onOpen;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final timestamp = (item['createdAt'] ?? item['sentAt'] ?? '').toString();
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: colors.primaryContainer,
              child: Icon(Icons.person_outline_rounded, color: colors.primary),
            ),
            title: Text(
              name.isEmpty ? context.tr('profile_details') : name,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            subtitle: Text(
              [
                if (subtitle.isNotEmpty) subtitle,
                if (direction == 'sent') context.tr('interest_sent_by_you'),
                context.tr(status.isEmpty ? 'status_unknown' : status),
                if (timestamp.isNotEmpty) timestamp,
              ].join(' · '),
            ),
            trailing: onOpen == null
                ? null
                : IconButton(
                    tooltip: context.tr('view_profile'),
                    onPressed: onOpen,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
          ),
          if (onAccept != null || onReject != null)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: loading ? null : onReject,
                    child: Text(context.tr('reject')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: loading ? null : onAccept,
                    child: loading
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(context.tr('accept')),
                  ),
                ),
              ],
            ),
          if (actionUnavailable) ...[
            const SizedBox(height: 8),
            Text(
              context.tr('action_unavailable'),
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}
