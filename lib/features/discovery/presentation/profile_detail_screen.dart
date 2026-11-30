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

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: FutureBuilder<ProfileModel?>(
        future: _profile,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 52),
                  const SizedBox(height: 12),
                  Text(context.tr('profile_load_failed')),
                  TextButton(
                    onPressed: () => setState(() => _profile = _loadProfile()),
                    child: Text(context.tr('try_again')),
                  ),
                ],
              ),
            );
          }
          final p = snapshot.data;
          if (p == null) {
            return Center(child: Text(context.tr('profile_not_found')));
          }

          final age = _age(p.birthDate);
          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 430,
                pinned: true,
                stretch: true,
                backgroundColor: scheme.surface,
                foregroundColor: scheme.onSurface,
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [
                    StretchMode.zoomBackground,
                    StretchMode.blurBackground,
                  ],
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'profile-${p.id}',
                        child: ProfilePortrait(
                          profileId: p.id,
                          name: p.name,
                          gender: p.gender,
                          width: MediaQuery.sizeOf(context).width,
                          height: 430,
                          borderRadius: 0,
                        ),
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0x00000000),
                              Color(0x26000000),
                              Color(0xD9000000),
                            ],
                            stops: [0, .48, 1],
                          ),
                        ),
                      ),
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(22, 78, 22, 24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: .45),
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: .32),
                                  ),
                                ),
                                child: Text(
                                  context.tr('representative_photo'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                p.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 36,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -1.2,
                                ),
                              ),
                              const SizedBox(height: 9),
                              Wrap(
                                spacing: 7,
                                runSpacing: 7,
                                children: [
                                  _HeaderChip(
                                    icon: Icons.cake_outlined,
                                    text: '$age ${context.tr('years')}',
                                  ),
                                  _HeaderChip(
                                    icon: Icons.location_on_outlined,
                                    text: p.city ?? p.village,
                                  ),
                                  _HeaderChip(
                                    icon: Icons.badge_outlined,
                                    text:
                                        p.registrationCode ??
                                        context.tr('registered'),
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
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _Entrance(delay: 0, child: _StatusStrip(profile: p)),
                    const SizedBox(height: 12),
                    _Entrance(
                      delay: 80,
                      child: _SectionCard(
                        title: context.tr('profile_information'),
                        icon: Icons.person_outline_rounded,
                        children: [
                          _DetailTile(
                            context.tr('age_label'),
                            '$age ${context.tr('years')}',
                          ),
                          _DetailTile(
                            context.tr('gender'),
                            p.gender == 'female'
                                ? context.tr('girl')
                                : p.gender == 'male'
                                ? context.tr('boy')
                                : p.gender,
                          ),
                          _DetailTile(
                            context.tr('date_of_birth'),
                            MaterialLocalizations.of(
                              context,
                            ).formatMediumDate(p.birthDate),
                          ),
                          if (p.birthPlace != null)
                            _DetailTile(
                              context.tr('birth_place_label'),
                              p.birthPlace!,
                            ),
                          if (p.birthTime != null)
                            _DetailTile(
                              context.tr('birth_time_label'),
                              p.birthTime!,
                            ),
                          if (p.height != null)
                            _DetailTile(context.tr('height_label'), p.height!),
                          if (p.weight != null)
                            _DetailTile(context.tr('weight_label'), p.weight!),
                          if (p.complexion != null)
                            _DetailTile(
                              context.tr('complexion_label'),
                              p.complexion!,
                            ),
                          if (p.disability != null)
                            _DetailTile(
                              context.tr('disability_support'),
                              p.disability!,
                            ),
                        ],
                      ),
                    ),
                    _Entrance(
                      delay: 140,
                      child: _SectionCard(
                        title: context.tr('education_occupation'),
                        icon: Icons.work_outline_rounded,
                        children: [
                          if (p.education != null)
                            _DetailTile(
                              context.tr('education_label'),
                              p.education!,
                            ),
                          if (p.occupation != null)
                            _DetailTile(
                              context.tr('occupation'),
                              p.occupation!,
                            ),
                          _DetailTile(
                            context.tr('manglik_label'),
                            p.manglik == 'yes'
                                ? context.tr('yes')
                                : context.tr('not_manglik'),
                          ),
                        ],
                      ),
                    ),
                    _Entrance(
                      delay: 200,
                      child: _SectionCard(
                        title: context.tr('family_details'),
                        icon: Icons.family_restroom_rounded,
                        children: [
                          if (p.fatherName != null)
                            _DetailTile(
                              context.tr('father_label'),
                              p.fatherName!,
                            ),
                          if (p.guardianName != null)
                            _DetailTile(
                              context.tr('guardian_label'),
                              p.guardianName!,
                            ),
                          _DetailTile(context.tr('village_label'), p.village),
                          if (p.city != null)
                            _DetailTile(context.tr('city_label'), p.city!),
                          _DetailTile(
                            context.tr('paternal_gotra'),
                            p.paternalGotra ??
                                (p.gotras.isNotEmpty
                                    ? p.gotras.first
                                    : context.tr('not_provided')),
                          ),
                          _DetailTile(
                            context.tr('maternal_gotra'),
                            p.maternalGotra ?? context.tr('not_provided'),
                          ),
                        ],
                      ),
                    ),
                    _Entrance(
                      delay: 260,
                      child: _SectionCard(
                        title: context.tr('registration'),
                        icon: Icons.badge_outlined,
                        children: [
                          _DetailTile(
                            context.tr('registration_code'),
                            p.registrationCode ?? context.tr('not_generated'),
                          ),
                          _DetailTile(
                            context.tr('category_label'),
                            context.tr(p.category),
                          ),
                          _DetailTile(
                            context.tr('profile_type'),
                            p.maritalStatus == 'remarriage'
                                ? context.tr('remarriage')
                                : context.tr('engagement'),
                          ),
                          _DetailTile(
                            context.tr('profile_status'),
                            p.relationshipCompleted
                                ? context.tr('relationship_completed_status')
                                : context.tr('active_for_matching'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _interestSent || _sendingInterest
                                  ? null
                                  : () async {
                                      setState(() => _sendingInterest = true);
                                      final messenger = ScaffoldMessenger.of(
                                        context,
                                      );
                                      final sentText = context.tr(
                                        'interest_request_sent',
                                      );
                                      final failedText = context.tr(
                                        'profile_action_failed',
                                      );
                                      try {
                                        await context
                                            .read<MatchRepository>()
                                            .sendInterest(p.id);
                                        if (!mounted) return;
                                        setState(() => _interestSent = true);
                                        messenger.showSnackBar(
                                          SnackBar(content: Text(sentText)),
                                        );
                                      } catch (_) {
                                        if (!mounted) return;
                                        messenger.showSnackBar(
                                          SnackBar(content: Text(failedText)),
                                        );
                                      } finally {
                                        if (mounted) {
                                          setState(
                                            () => _sendingInterest = false,
                                          );
                                        }
                                      }
                                    },
                              icon: Icon(
                                _sendingInterest
                                    ? Icons.hourglass_top_rounded
                                    : _interestSent
                                    ? Icons.check_circle
                                    : Icons.favorite_outline,
                              ),
                              label: Text(
                                _interestSent
                                    ? context.tr('interest_sent_label')
                                    : context.tr('send_interest_label'),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _blocked || _updatingBlocklist
                                  ? null
                                  : () async {
                                      setState(() => _updatingBlocklist = true);
                                      final messenger = ScaffoldMessenger.of(
                                        context,
                                      );
                                      final blockedText = context.tr(
                                        'profile_blocked',
                                      );
                                      final failedText = context.tr(
                                        'profile_action_failed',
                                      );
                                      try {
                                        final repo = context
                                            .read<ProfileRepository>();
                                        final ids = await repo.getBlocklist();
                                        await repo.updateBlocklist(
                                          {...ids, p.id}.toList(),
                                        );
                                        if (!mounted) return;
                                        setState(() => _blocked = true);
                                        messenger.showSnackBar(
                                          SnackBar(content: Text(blockedText)),
                                        );
                                      } catch (_) {
                                        if (!mounted) return;
                                        messenger.showSnackBar(
                                          SnackBar(content: Text(failedText)),
                                        );
                                      } finally {
                                        if (mounted) {
                                          setState(
                                            () => _updatingBlocklist = false,
                                          );
                                        }
                                      }
                                    },
                              icon: Icon(
                                _updatingBlocklist
                                    ? Icons.hourglass_top_rounded
                                    : _blocked
                                    ? Icons.block
                                    : Icons.block_outlined,
                              ),
                              label: Text(
                                _blocked
                                    ? context.tr('blocked')
                                    : context.tr('block_profile'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _NoticeCard(
                      icon: Icons.family_restroom_outlined,
                      title: context.tr('family_elders_contact'),
                      message: context.tr('family_elders_contact_body'),
                    ),
                    _NoticeCard(
                      icon: Icons.verified_user_outlined,
                      title: context.tr('user_responsibility'),
                      message: context.tr('user_responsibility_body'),
                    ),
                    _NoticeCard(
                      icon: Icons.lock_outline_rounded,
                      title: context.tr('mobile_privacy'),
                      message: context.tr('mobile_privacy_body'),
                    ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: .48),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: .26)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _Entrance extends StatelessWidget {
  const _Entrance({required this.delay, required this.child});
  final int delay;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 480 + delay),
    curve: Curves.easeOutCubic,
    builder: (context, value, _) => Opacity(
      opacity: value,
      child: Transform.translate(
        offset: Offset(0, 16 * (1 - value)),
        child: child,
      ),
    ),
  );
}

class _StatusStrip extends StatelessWidget {
  const _StatusStrip({required this.profile});
  final ProfileModel profile;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.auto_awesome_rounded, color: colors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('suitable_profile'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  profile.relationshipCompleted
                      ? context.tr('relationship_marked_completed')
                      : context.tr('matching_category_active'),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 13,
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

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });
  final String title;
  final IconData icon;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: .45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withValues(alpha: .7),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 18, color: colors.primary),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          flex: 7,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 5),
              Text(
                message,
                style: TextStyle(
                  height: 1.45,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
