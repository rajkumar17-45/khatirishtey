import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/widgets/profile_portrait.dart';
import '../../../core/widgets/premium_ui.dart';
import '../../profile/domain/profile_models.dart';
import '../../../core/constants/family_categories.dart';
import '../data/profile_repository.dart';

class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen>
    with SingleTickerProviderStateMixin {
  final Set<String> _sent = {};
  final TextEditingController _search = TextEditingController();
  String _category = 'all';
  String _sort = 'recent';
  String _manglik = 'all';
  String _village = '';
  String _occupationFilter = 'all';
  late Future<List<ProfileModel>> _profiles;

  @override
  void initState() {
    super.initState();
    _profiles = context.read<MatchRepository>().getMatches();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final future = context.read<MatchRepository>().getMatches();
    setState(() => _profiles = future);
    await future;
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

  void _openFilters() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        String category = _category;
        String sort = _sort;
        String manglik = _manglik;
        String occupation = _occupationFilter;
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('filter_profiles'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    context.tr('registration_category'),
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _FilterChip(
                        label: context.tr('filter_all'),
                        selected: category == 'all',
                        onTap: () => setSheetState(() => category = 'all'),
                      ),
                      for (final code in FamilyCategories.all)
                        _FilterChip(
                          label: '$code – ${FamilyCategories.labels[code]}',
                          selected: category == code,
                          onTap: () => setSheetState(() => category = code),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    context.tr('manglik'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'all',
                        label: Text(context.tr('filter_all')),
                      ),
                      ButtonSegment(
                        value: 'yes',
                        label: Text(context.tr('yes')),
                      ),
                      ButtonSegment(value: 'no', label: Text(context.tr('no'))),
                    ],
                    selected: {manglik},
                    onSelectionChanged: (value) =>
                        setSheetState(() => manglik = value.first),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    context.tr('occupation'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'all',
                        label: Text(context.tr('filter_all')),
                      ),
                      ButtonSegment(
                        value: 'government',
                        label: Text(context.tr('government_job')),
                      ),
                      ButtonSegment(
                        value: 'business',
                        label: Text(context.tr('business')),
                      ),
                      ButtonSegment(
                        value: 'farming',
                        label: Text(context.tr('farming')),
                      ),
                    ],
                    selected: {occupation},
                    onSelectionChanged: (value) =>
                        setSheetState(() => occupation = value.first),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    context.tr('sort_by'),
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'recent',
                        label: Text(context.tr('recently_added')),
                      ),
                      ButtonSegment(
                        value: 'age',
                        label: Text(context.tr('age')),
                      ),
                      ButtonSegment(
                        value: 'name',
                        label: Text(context.tr('name')),
                      ),
                    ],
                    selected: {sort},
                    onSelectionChanged: (value) =>
                        setSheetState(() => sort = value.first),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        setState(() {
                          _category = category;
                          _sort = sort;
                          _manglik = manglik;
                          _occupationFilter = occupation;
                        });
                        Navigator.pop(sheetContext);
                      },
                      child: Text(context.tr('apply_filters')),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return RefreshIndicator(
      onRefresh: _refresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SoftEntrance(
                    child: EditorialHeader(
                      eyebrow: 'Your discovery',
                      title: 'Find a meaningful match',
                      subtitle: 'Thoughtful matches for you and your family',
                    ),
                  ),
                  const SizedBox(height: 16),
                  const SoftEntrance(
                    delay: Duration(milliseconds: 100),
                    child: PremiumCard(
                      hero: true,
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Profile completion',
                                  style: TextStyle(fontWeight: FontWeight.w900),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Complete details to receive better matches',
                                ),
                              ],
                            ),
                          ),
                          StatusPill(
                            label: '76%',
                            icon: Icons.auto_awesome_rounded,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.tr('discover_subtitle'),
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: _openFilters,
                        tooltip: context.tr('filters'),
                        icon: const Icon(Icons.tune_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SearchBar(
                    controller: _search,
                    elevation: const WidgetStatePropertyAll(0),
                    hintText: context.tr('profile_search_hint'),
                    leading: const Icon(Icons.search_rounded),
                    padding: const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: 14),
                    ),
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(17),
                        side: BorderSide(color: scheme.outlineVariant),
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  if (_category != 'all')
                    Align(
                      alignment: Alignment.centerLeft,
                      child: InputChip(
                        label: Text(
                          '$_category – ${FamilyCategories.labels[_category] ?? _category}',
                        ),
                        avatar: const Icon(
                          Icons.check_circle_outline,
                          size: 18,
                        ),
                        onDeleted: () => setState(() => _category = 'all'),
                      ),
                    ),
                ],
              ),
            ),
          ),
          FutureBuilder<List<ProfileModel>>(
            future: _profiles,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return SliverFillRemaining(
                  child: _DiscoveryError(onRetry: _refresh),
                );
              }
              final profiles = _filter(snapshot.data ?? const []);
              if (profiles.isEmpty) {
                return SliverFillRemaining(
                  child: _DiscoveryEmpty(
                    hasFilters: _category != 'all' || _search.text.isNotEmpty,
                    onClear: () => setState(() {
                      _category = 'all';
                      _manglik = 'all';
                      _occupationFilter = 'all';
                      _village = '';
                      _search.clear();
                    }),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                sliver: SliverLayoutBuilder(
                  builder: (context, constraints) {
                    final columns = (constraints.crossAxisExtent / 190)
                        .floor()
                        .clamp(2, 6)
                        .toInt();
                    final tileWidth =
                        (constraints.crossAxisExtent - 12 * (columns - 1)) /
                        columns;
                    final tileHeight = (tileWidth * 1.5)
                        .clamp(250.0, 310.0)
                        .toDouble();
                    return SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisExtent: tileHeight,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final profile = profiles[index];
                        return _ProfileCard(
                          profile: profile,
                          age: _age(profile.birthDate),
                          sent: _sent.contains(profile.id),
                          onOpen: () =>
                              context.push('/profile-detail/${profile.id}'),
                          onInterest: () async {
                            HapticFeedback.mediumImpact();
                            final messenger = ScaffoldMessenger.of(context);
                            final sentText = context.tr('interest_sent');
                            await context.read<MatchRepository>().sendInterest(
                              profile.id,
                            );
                            if (!mounted) return;
                            setState(() => _sent.add(profile.id));
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(sentText),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                        );
                      }, childCount: profiles.length),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: selected,
    onSelected: (_) => onTap(),
  );
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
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
    final scheme = theme.colorScheme;
    final location = profile.city?.trim().isNotEmpty == true
        ? profile.city!.trim()
        : profile.village;

    return Material(
      color: scheme.surfaceContainer,
      elevation: 5,
      shadowColor: Colors.black.withValues(alpha: .16),
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            fit: StackFit.expand,
            children: [
              Hero(
                tag: 'profile-${profile.id}',
                child: ProfilePortrait(
                  profileId: profile.id,
                  name: profile.name,
                  gender: profile.gender,
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,
                  borderRadius: 0,
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x30000000),
                      Color(0x00000000),
                      Color(0x17000000),
                      Color(0xE6000000),
                    ],
                    stops: [0, .34, .55, 1],
                  ),
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .42),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    context.tr('representative_photo'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 5,
                right: 5,
                child: Material(
                  color: Colors.black.withValues(alpha: .38),
                  shape: const CircleBorder(),
                  child: IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: context.tr(
                      sent ? 'interest_sent_label' : 'send_interest',
                    ),
                    onPressed: sent ? null : onInterest,
                    icon: Icon(
                      sent
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: sent ? const Color(0xFFFFD083) : Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 13,
                right: 13,
                bottom: 13,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        shadows: const [
                          Shadow(color: Colors.black45, blurRadius: 8),
                        ],
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          color: Colors.white.withValues(alpha: .88),
                          size: 14,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: .9),
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          '$age ${context.tr('years')}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    if (profile.registrationCode != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        profile.registrationCode!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white.withValues(alpha: .68),
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiscoveryEmpty extends StatelessWidget {
  const _DiscoveryEmpty({required this.hasFilters, required this.onClear});
  final bool hasFilters;
  final VoidCallback onClear;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.groups_outlined, size: 64),
          const SizedBox(height: 14),
          Text(
            context.tr(
              hasFilters ? 'no_filtered_profiles' : 'profiles_unavailable',
            ),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            context.tr(hasFilters ? 'change_filters_hint' : 'new_matches_here'),
            textAlign: TextAlign.center,
          ),
          if (hasFilters) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onClear,
              child: Text(context.tr('clear_filters')),
            ),
          ],
        ],
      ),
    ),
  );
}

class _DiscoveryError extends StatelessWidget {
  const _DiscoveryError({required this.onRetry});
  final Future<void> Function() onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.cloud_off_outlined, size: 64),
        const SizedBox(height: 14),
        Text(
          context.tr('profiles_load_failed'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: onRetry,
          child: Text(context.tr('try_again')),
        ),
      ],
    ),
  );
}
