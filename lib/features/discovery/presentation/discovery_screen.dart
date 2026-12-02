import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/business/matching_rules.dart';
import '../../../core/widgets/profile_portrait.dart';
import '../../../core/widgets/premium_ui.dart';
import '../../profile/domain/profile_models.dart';
import '../../profile/data/profile_repository.dart';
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
    _profiles = _loadEligibleProfiles();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final future = _loadEligibleProfiles();
    setState(() => _profiles = future);
    await future;
  }

  Future<List<ProfileModel>> _loadEligibleProfiles() async {
    final matchRepository = context.read<MatchRepository>();
    final profileRepository = context.read<ProfileRepository>();
    final candidates = await matchRepository.getMatches();
    final viewer = await profileRepository.getProfile();
    final blockedIds = await profileRepository.getBlocklist();

    return MatchingRules.eligibleCandidates(
      candidates: candidates,
      selfProfileId: viewer.id,
      blockedProfileIds: blockedIds,
      profileId: (profile) => profile.id,
      isHidden: (profile) => profile.hidden,
      relationshipCompleted: (profile) => profile.relationshipCompleted,
    );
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

  int get _activeFilterCount {
    var n = 0;
    if (_category != 'all') n++;
    if (_manglik != 'all') n++;
    if (_occupationFilter != 'all') n++;
    if (_village.isNotEmpty) n++;
    if (_sort != 'recent') n++;
    return n;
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
            final theme = Theme.of(context);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                28 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        context.tr('filter_profiles'),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.4,
                        ),
                      ),
                      const Spacer(),
                      if (_activeFilterCount > 0)
                        TextButton(
                          onPressed: () => setSheetState(() {
                            category = 'all';
                            manglik = 'all';
                            occupation = 'all';
                            sort = 'recent';
                          }),
                          child: Text(context.tr('clear_filters')),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _FilterLabel(text: context.tr('registration_category')),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Pill(
                        label: context.tr('filter_all'),
                        selected: category == 'all',
                        onTap: () => setSheetState(() => category = 'all'),
                      ),
                      for (final code in FamilyCategories.all)
                        _Pill(
                          label: '$code · ${FamilyCategories.labels[code]}',
                          selected: category == code,
                          onTap: () => setSheetState(() => category = code),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _FilterLabel(text: context.tr('manglik')),
                  const SizedBox(height: 10),
                  _Segment(
                    options: [
                      ('all', context.tr('filter_all')),
                      ('yes', context.tr('yes')),
                      ('no', context.tr('no')),
                    ],
                    value: manglik,
                    onChanged: (v) => setSheetState(() => manglik = v),
                  ),
                  const SizedBox(height: 20),
                  _FilterLabel(text: context.tr('occupation')),
                  const SizedBox(height: 10),
                  _Segment(
                    options: [
                      ('all', context.tr('filter_all')),
                      ('government', context.tr('government_job')),
                      ('business', context.tr('business')),
                      ('farming', context.tr('farming')),
                    ],
                    value: occupation,
                    onChanged: (v) => setSheetState(() => occupation = v),
                    scrollable: true,
                  ),
                  const SizedBox(height: 20),
                  _FilterLabel(text: context.tr('sort_by')),
                  const SizedBox(height: 10),
                  _Segment(
                    options: [
                      ('recent', context.tr('recently_added')),
                      ('age', context.tr('age')),
                      ('name', context.tr('name')),
                    ],
                    value: sort,
                    onChanged: (v) => setSheetState(() => sort = v),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          _category = category;
                          _sort = sort;
                          _manglik = manglik;
                          _occupationFilter = occupation;
                        });
                        Navigator.pop(sheetContext);
                      },
                      child: Text(
                        context.tr('apply_filters'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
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
      color: scheme.primary,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          // ── Search + chips ────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            floating: false,
            elevation: 0,
            scrolledUnderElevation: 0.5,
            // backgroundColor: scheme.surface,
            surfaceTintColor: Colors.transparent,
            toolbarHeight: 70,
            titleSpacing: 20,
            title: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(
                        alpha: .55,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      style: theme.textTheme.bodyMedium,
                      decoration: InputDecoration(
                        hintText: context.tr('profile_search_hint'),
                        hintStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: scheme.onSurfaceVariant,
                        ),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        suffixIcon: _search.text.isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  _search.clear();
                                  setState(() {});
                                },
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _FilterButton(count: _activeFilterCount, onTap: _openFilters),
              ],
            ),
          ),

          // ── Category ribbon ──────────────────────────────────────
          SliverToBoxAdapter(
            child: SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                children: [
                  _RibbonChip(
                    label: context.tr('filter_all'),
                    selected: _category == 'all',
                    onTap: () => setState(() => _category = 'all'),
                  ),
                  for (final code in FamilyCategories.all)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: _RibbonChip(
                        label: code,
                        selected: _category == code,
                        onTap: () => setState(() => _category = code),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ── Body ─────────────────────────────────────────────────
          FutureBuilder<List<ProfileModel>>(
            future: _profiles,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: _DiscoveryError(onRetry: _refresh),
                );
              }
              final profiles = _filter(snapshot.data ?? const []);
              if (profiles.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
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

              final featured = profiles.first;
              final rest = profiles.skip(1).toList();

              return SliverMainAxisGroup(
                slivers: [
                  // Editorial header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: const SoftEntrance(
                        child: EditorialHeader(
                          eyebrow: 'Your discovery',
                          title: 'Find a meaningful match',
                        ),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),

                  // Featured profile — full bleed card
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: SoftEntrance(
                        child: _FeaturedCard(
                          profile: featured,
                          age: _age(featured.birthDate),
                          sent: _sent.contains(featured.id),
                          onOpen: () =>
                              context.push('/profile-detail/${featured.id}'),
                          onInterest: () => _sendInterest(context, featured),
                        ),
                      ),
                    ),
                  ),

                  // Grid of remaining
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                    sliver: SliverLayoutBuilder(
                      builder: (context, constraints) {
                        final columns = (constraints.crossAxisExtent / 180)
                            .floor()
                            .clamp(2, 6)
                            .toInt();
                        return SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                mainAxisSpacing: 14,
                                crossAxisSpacing: 14,
                                childAspectRatio: .68,
                              ),
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final p = rest[index];
                            return SoftEntrance(
                              delay: Duration(
                                milliseconds: (index * 40).clamp(0, 320),
                              ),
                              child: _GridCard(
                                profile: p,
                                age: _age(p.birthDate),
                                sent: _sent.contains(p.id),
                                onOpen: () =>
                                    context.push('/profile-detail/${p.id}'),
                                onInterest: () => _sendInterest(context, p),
                              ),
                            );
                          }, childCount: rest.length),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _sendInterest(BuildContext context, ProfileModel profile) async {
    if (_sent.contains(profile.id)) return;
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    final sentText = context.tr('interest_sent');
    final failedText = context.tr('profile_action_failed');
    final repo = context.read<MatchRepository>();
    try {
      await repo.sendInterest(profile.id);
      if (!mounted) return;
      setState(() => _sent.add(profile.id));
      messenger.showSnackBar(
        SnackBar(content: Text(sentText), behavior: SnackBarBehavior.floating),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(failedText),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

/* ================================================================== */
/*  Filter button — count badge                                       */
/* ================================================================== */

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final has = count > 0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: has ? colors.primary : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.tune_rounded,
              size: 20,
              color: has ? colors.onPrimary : colors.onSurfaceVariant,
            ),
            if (has)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 14,
                    minHeight: 14,
                  ),
                  decoration: BoxDecoration(
                    color: colors.onPrimary,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: colors.primary,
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

/* ================================================================== */
/*  Ribbon chip                                                       */
/* ================================================================== */

class _RibbonChip extends StatelessWidget {
  const _RibbonChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? colors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? colors.primary
                : colors.outlineVariant.withValues(alpha: .7),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            letterSpacing: .1,
          ),
        ),
      ),
    );
  }
}

/* ================================================================== */
/*  Featured card — large, editorial                                  */
/* ================================================================== */

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({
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
    final colors = theme.colorScheme;
    final location = profile.city?.trim().isNotEmpty == true
        ? profile.city!.trim()
        : profile.village;

    return GestureDetector(
      onTap: onOpen,
      child: AspectRatio(
        aspectRatio: 4 / 5,
        child: Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(28)),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Hero(
                tag: 'profile-${profile.id}',
                child: ProfilePortrait(
                  profileId: profile.id,
                  name: profile.name,
                  gender: profile.gender,
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: 0,
                ),
              ),
              // Gradient scrim
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      colors.surface.withValues(alpha: .1),
                      colors.surface.withValues(alpha: .85),
                      colors.surface,
                    ],
                    stops: const [0, .7, .8, 1],
                  ),
                ),
              ),
              // Top-left badge + top-right favorite
              Positioned(
                top: 14,
                left: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 11,
                        color: colors.onPrimary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        context.tr('representative_photo'),
                        style: TextStyle(
                          color: colors.onPrimary,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: _CircleButton(
                  icon: sent
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  active: sent,
                  onTap: sent ? null : onInterest,
                ),
              ),
              // Bottom info
              Positioned(
                left: 20,
                right: 20,
                bottom: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: .12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            context.tr('featured'),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4,
                              fontSize: 9,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (profile.registrationCode != null)
                          Text(
                            profile.registrationCode!,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              letterSpacing: .4,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.0,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _MetaChip(
                          icon: Icons.cake_outlined,
                          text: '$age ${context.tr('years')}',
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _MetaChip(
                            icon: Icons.location_on_outlined,
                            text: location,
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
      ),
    );
  }
}

/* ================================================================== */
/*  Grid card — compact, elegant                                      */
/* ================================================================== */

class _GridCard extends StatelessWidget {
  const _GridCard({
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
    final colors = theme.colorScheme;
    final location = profile.city?.trim().isNotEmpty == true
        ? profile.city!.trim()
        : profile.village;

    return GestureDetector(
      onTap: onOpen,
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'profile-${profile.id}',
              child: ProfilePortrait(
                profileId: profile.id,
                name: profile.name,
                gender: profile.gender,
                width: double.infinity,
                height: double.infinity,
                borderRadius: 0,
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    colors.surface.withValues(alpha: .85),
                    colors.surface,
                  ],
                  stops: const [.4, .8, 1],
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: _CircleButton(
                icon: sent
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                active: sent,
                onTap: sent ? null : onInterest,
                size: 34,
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    profile.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 11,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Text(
                        '$age',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w800,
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

/* ================================================================== */
/*  Circle button overlay                                             */
/* ================================================================== */

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.active,
    required this.onTap,
    this.size = 40,
  });

  final IconData icon;
  final bool active;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: active ? colors.primary : colors.surface.withValues(alpha: .85),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: size * .45,
            color: active ? colors.onPrimary : colors.onSurface,
          ),
        ),
      ),
    );
  }
}

/* ================================================================== */
/*  Meta chip                                                         */
/* ================================================================== */

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: colors.onSurfaceVariant),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ================================================================== */
/*  Filter sheet helpers                                              */
/* ================================================================== */

class _FilterLabel extends StatelessWidget {
  const _FilterLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Text(
      text,
      style: theme.textTheme.labelLarge?.copyWith(
        color: colors.onSurfaceVariant,
        fontWeight: FontWeight.w800,
        letterSpacing: .8,
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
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
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? colors.primary : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.options,
    required this.value,
    required this.onChanged,
    this.scrollable = false,
  });

  final List<(String, String)> options;
  final String value;
  final ValueChanged<String> onChanged;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (scrollable) {
      return SizedBox(
        height: 42,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: options.length,
          separatorBuilder: (_, _) => const SizedBox(width: 6),
          itemBuilder: (context, i) {
            final (key, label) = options[i];
            final selected = key == value;
            return GestureDetector(
              onTap: () => onChanged(key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? colors.primary
                      : colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: selected
                        ? colors.onPrimary
                        : colors.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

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
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 9),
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
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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

/* ================================================================== */
/*  Empty & error                                                     */
/* ================================================================== */

class _DiscoveryEmpty extends StatelessWidget {
  const _DiscoveryEmpty({required this.hasFilters, required this.onClear});
  final bool hasFilters;
  final VoidCallback onClear;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: .08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.groups_outlined,
                size: 28,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.tr(
                hasFilters ? 'no_filtered_profiles' : 'profiles_unavailable',
              ),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              context.tr(
                hasFilters ? 'change_filters_hint' : 'new_matches_here',
              ),
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
            if (hasFilters) ...[
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: onClear,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(context.tr('clear_filters')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DiscoveryError extends StatelessWidget {
  const _DiscoveryError({required this.onRetry});
  final Future<void> Function() onRetry;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: .08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.cloud_off_outlined,
              size: 28,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            context.tr('profiles_load_failed'),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: onRetry,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(context.tr('try_again')),
          ),
        ],
      ),
    );
  }
}
