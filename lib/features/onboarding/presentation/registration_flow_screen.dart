import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/business/gotra_verification.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/premium_ui.dart';
import '../data/onboarding_repository.dart';

class RegistrationFlowScreen extends StatefulWidget {
  const RegistrationFlowScreen({super.key, this.gotraConfiguration});

  final GotraVerificationConfiguration? gotraConfiguration;

  @override
  State<RegistrationFlowScreen> createState() => _RegistrationFlowScreenState();
}

class _RegistrationFlowScreenState extends State<RegistrationFlowScreen> {
  final _controller = PageController();
  int _page = 0;
  bool _legalAccepted = false;
  bool _gotraAccepted = false;
  bool _introRead = false;
  bool _termsRead = false;
  bool _saving = false;
  final _gotraFirst = TextEditingController();
  final _gotraSecond = TextEditingController();
  GotraVerificationConfiguration get _gotraConfiguration =>
      widget.gotraConfiguration ??
      const GotraVerificationConfiguration(approvedPairs: null);

  bool get _gotrasVerified =>
      _gotraConfiguration.verify(_gotraFirst.text, _gotraSecond.text) ==
      GotraVerificationResult.approved;

  Future<void> _continue() async {
    if ((_page == 0 && !_legalAccepted) ||
        (_page == 1 && (!_gotrasVerified || !_gotraAccepted)) ||
        (_page == 2 && !_introRead) ||
        (_page == 3 && !_termsRead)) {
      _showRequired();
      return;
    }

    if (_page == 0 || _page == 1 || _page == 3) {
      setState(() => _saving = true);
      try {
        final repository = context.read<OnboardingRepository>();
        if (_page == 0) {
          await repository.acceptLegalNotice();
        } else if (_page == 1) {
          await repository.saveGotraSelection([
            _gotraFirst.text.trim(),
            _gotraSecond.text.trim(),
          ]);
        } else {
          await repository.acceptTerms();
        }
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.tr('onboarding_save_failed'))),
          );
        }
        return;
      } finally {
        if (mounted) setState(() => _saving = false);
      }
    }

    if (!mounted) return;
    if (_page < 4) {
      setState(() => _page++);
      _controller.animateToPage(
        _page,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      context.go('/registration');
    }
  }

  void _showRequired() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('roadmap_accept_required'))),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _gotraFirst.dispose();
    _gotraSecond.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('registration_process')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: StatusPill(
                label: '${_page + 1}/5',
                icon: Icons.auto_stories_rounded,
              ),
            ),
          ),
        ],
      ),
      body: PremiumPage(
        padding: EdgeInsets.zero,
        scrollable: false,
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: (_page + 1) / 5),
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutCubic,
                    builder: (_, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 7,
                      color: scheme.primary,
                      backgroundColor: scheme.primaryContainer.withValues(
                        alpha: .55,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (value) => setState(() => _page = value),
                  children: [
                    _noticePage(),
                    _gotraPage(),
                    _readPage(
                      titleKey: 'introduction_title',
                      bodyKey: 'introduction_body',
                      value: _introRead,
                      checkKey: 'i_have_read_introduction',
                      onChanged: (value) => setState(() => _introRead = value),
                    ),
                    _readPage(
                      titleKey: 'terms_title',
                      bodyKey: 'terms_body',
                      value: _termsRead,
                      checkKey: 'i_have_read_terms',
                      onChanged: (value) => setState(() => _termsRead = value),
                    ),
                    _profilePromptPage(),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                child: AppButton(
                  label: _page == 4
                      ? context.tr('open_profile_registration')
                      : context.tr('continue'),
                  loading: _saving,
                  onPressed: _continue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _noticePage() => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              Icons.family_restroom_rounded,
              size: 26,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.tr('registration_process'),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      Text(
        context.tr('legal_notice_title'),
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 10),
      Text(
        context.tr('legal_notice_body'),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6),
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        value: _legalAccepted,
        onChanged: (value) => setState(() => _legalAccepted = value ?? false),
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(
          context.tr('accept_legal_notice'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );

  Widget _gotraPage() => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text(
        context.tr('gotra_verification'),
        style: Theme.of(
          context,
        ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 8),
      if (!_gotraConfiguration.isValid) ...[
        const SizedBox(height: 10),
        Text(
          context.tr('gotra_verification_unconfigured'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.warning_amber_rounded),
            title: Text(context.tr('gotra_verification_unconfigured')),
          ),
        ),
      ] else ...[
        const SizedBox(height: 16),
        TextField(
          controller: _gotraFirst,
          decoration: InputDecoration(
            labelText: _gotraConfiguration.firstInputLabel,
          ),
          onChanged: (_) => setState(() => _gotraAccepted = false),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _gotraSecond,
          decoration: InputDecoration(
            labelText: _gotraConfiguration.secondInputLabel,
          ),
          onChanged: (_) => setState(() => _gotraAccepted = false),
        ),
        const SizedBox(height: 12),
        if (_gotraFirst.text.isNotEmpty && _gotraSecond.text.isNotEmpty)
          Text(
            context.tr(
              _gotrasVerified ? 'gotra_system_verified' : 'gotra_not_verified',
            ),
          ),
        if (_gotrasVerified)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _gotraAccepted,
            onChanged: (value) =>
                setState(() => _gotraAccepted = value ?? false),
            title: Text(context.tr('accept_gotra_verification')),
          ),
      ],
    ],
  );

  Widget _readPage({
    required String titleKey,
    required String bodyKey,
    required bool value,
    required String checkKey,
    required ValueChanged<bool> onChanged,
  }) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text(
        context.tr(titleKey),
        style: Theme.of(
          context,
        ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 16),
      Container(
        constraints: const BoxConstraints(minHeight: 280),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(context.tr(bodyKey), style: const TextStyle(height: 1.65)),
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        value: value,
        onChanged: (checked) => onChanged(checked ?? false),
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(
          context.tr(checkKey),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );

  Widget _profilePromptPage() => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.assignment_outlined,
            size: 44,
            color: AppColors.primary,
          ),
          const SizedBox(height: 14),
          Text(
            context.tr('profile_registration_title'),
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Text(
            context.tr('profile_registration_prompt'),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
