// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';
// import '../../../core/business/gotra_verification.dart';
//
// import '../../../app/localization/localization_extension.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../../core/widgets/app_button.dart';
// import '../../../core/widgets/premium_ui.dart';
// import '../data/onboarding_repository.dart';
//
// class RegistrationFlowScreen extends StatefulWidget {
//   const RegistrationFlowScreen({super.key, this.gotraConfiguration});
//
//   final GotraVerificationConfiguration? gotraConfiguration;
//
//   @override
//   State<RegistrationFlowScreen> createState() => _RegistrationFlowScreenState();
// }
//
// class _RegistrationFlowScreenState extends State<RegistrationFlowScreen> {
//   final _controller = PageController();
//   int _page = 0;
//   bool _legalAccepted = false;
//   bool _gotraAccepted = false;
//   bool _introRead = false;
//   bool _termsRead = false;
//   bool _saving = false;
//   final _gotraFirst = TextEditingController();
//   final _gotraSecond = TextEditingController();
//   GotraVerificationConfiguration get _gotraConfiguration =>
//       widget.gotraConfiguration ??
//       const GotraVerificationConfiguration(approvedPairs: null);
//
//   bool get _gotrasVerified =>
//       _gotraConfiguration.verify(_gotraFirst.text, _gotraSecond.text) ==
//       GotraVerificationResult.approved;
//
//   Future<void> _continue() async {
//     if ((_page == 0 && !_legalAccepted) ||
//         (_page == 1 && (!_gotrasVerified || !_gotraAccepted)) ||
//         (_page == 2 && !_introRead) ||
//         (_page == 3 && !_termsRead)) {
//       _showRequired();
//       return;
//     }
//
//     if (_page == 0 || _page == 1 || _page == 3) {
//       setState(() => _saving = true);
//       try {
//         final repository = context.read<OnboardingRepository>();
//         if (_page == 0) {
//           await repository.acceptLegalNotice();
//         } else if (_page == 1) {
//           await repository.saveGotraSelection([
//             _gotraFirst.text.trim(),
//             _gotraSecond.text.trim(),
//           ]);
//         } else {
//           await repository.acceptTerms();
//         }
//       } catch (_) {
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text(context.tr('onboarding_save_failed'))),
//           );
//         }
//         return;
//       } finally {
//         if (mounted) setState(() => _saving = false);
//       }
//     }
//
//     if (!mounted) return;
//     if (_page < 4) {
//       setState(() => _page++);
//       _controller.animateToPage(
//         _page,
//         duration: const Duration(milliseconds: 300),
//         curve: Curves.easeOut,
//       );
//     } else {
//       context.go('/registration');
//     }
//   }
//
//   void _showRequired() {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(context.tr('roadmap_accept_required'))),
//     );
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     _gotraFirst.dispose();
//     _gotraSecond.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final scheme = Theme.of(context).colorScheme;
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(context.tr('registration_process')),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.only(right: 16),
//             child: Center(
//               child: StatusPill(
//                 label: '${_page + 1}/5',
//                 icon: Icons.auto_stories_rounded,
//               ),
//             ),
//           ),
//         ],
//       ),
//       body: PremiumPage(
//         padding: EdgeInsets.zero,
//         scrollable: false,
//         body: SafeArea(
//           top: false,
//           child: Column(
//             children: [
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(99),
//                   child: TweenAnimationBuilder<double>(
//                     tween: Tween(begin: 0, end: (_page + 1) / 5),
//                     duration: const Duration(milliseconds: 420),
//                     curve: Curves.easeOutCubic,
//                     builder: (_, value, _) => LinearProgressIndicator(
//                       value: value,
//                       minHeight: 7,
//                       color: scheme.primary,
//                       backgroundColor: scheme.primaryContainer.withValues(
//                         alpha: .55,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//               Expanded(
//                 child: PageView(
//                   controller: _controller,
//                   physics: const NeverScrollableScrollPhysics(),
//                   onPageChanged: (value) => setState(() => _page = value),
//                   children: [
//                     _noticePage(),
//                     _gotraPage(),
//                     _readPage(
//                       titleKey: 'introduction_title',
//                       bodyKey: 'introduction_body',
//                       value: _introRead,
//                       checkKey: 'i_have_read_introduction',
//                       onChanged: (value) => setState(() => _introRead = value),
//                     ),
//                     _readPage(
//                       titleKey: 'terms_title',
//                       bodyKey: 'terms_body',
//                       value: _termsRead,
//                       checkKey: 'i_have_read_terms',
//                       onChanged: (value) => setState(() => _termsRead = value),
//                     ),
//                     _profilePromptPage(),
//                   ],
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
//                 child: AppButton(
//                   label: _page == 4
//                       ? context.tr('open_profile_registration')
//                       : context.tr('continue'),
//                   loading: _saving,
//                   onPressed: _continue,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _noticePage() => ListView(
//     padding: const EdgeInsets.all(20),
//     children: [
//       Container(
//         padding: const EdgeInsets.all(18),
//         decoration: BoxDecoration(
//           color: Theme.of(context).colorScheme.primaryContainer,
//           borderRadius: BorderRadius.circular(16),
//         ),
//         child: Row(
//           children: [
//             Icon(
//               Icons.family_restroom_rounded,
//               size: 26,
//               color: Theme.of(context).colorScheme.primary,
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Text(
//                 context.tr('registration_process'),
//                 style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                   color: Theme.of(context).colorScheme.onPrimaryContainer,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//       const SizedBox(height: 24),
//       Text(
//         context.tr('legal_notice_title'),
//         style: Theme.of(
//           context,
//         ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
//       ),
//       const SizedBox(height: 10),
//       Text(
//         context.tr('legal_notice_body'),
//         style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6),
//       ),
//       CheckboxListTile(
//         contentPadding: EdgeInsets.zero,
//         value: _legalAccepted,
//         onChanged: (value) => setState(() => _legalAccepted = value ?? false),
//         controlAffinity: ListTileControlAffinity.leading,
//         title: Text(
//           context.tr('accept_legal_notice'),
//           style: const TextStyle(fontWeight: FontWeight.w700),
//         ),
//       ),
//     ],
//   );
//
//   Widget _gotraPage() => ListView(
//     padding: const EdgeInsets.all(20),
//     children: [
//       Text(
//         context.tr('gotra_verification'),
//         style: Theme.of(
//           context,
//         ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
//       ),
//       const SizedBox(height: 8),
//       if (_gotraConfiguration.demoMode) ...[
//         const SizedBox(height: 10),
//         Text(
//           context.tr('demo_gotra_notice'),
//           style: TextStyle(
//             color: Theme.of(context).colorScheme.onSurfaceVariant,
//             fontSize: 12,
//           ),
//         ),
//       ],
//       if (!_gotraConfiguration.isValid && !_gotraConfiguration.demoMode) ...[
//         const SizedBox(height: 10),
//         Text(
//           context.tr('gotra_verification_unconfigured'),
//           style: Theme.of(context).textTheme.bodyMedium,
//         ),
//         const SizedBox(height: 16),
//         Card(
//           child: ListTile(
//             leading: const Icon(Icons.warning_amber_rounded),
//             title: Text(context.tr('gotra_verification_unconfigured')),
//           ),
//         ),
//       ] else ...[
//         const SizedBox(height: 16),
//         TextField(
//           controller: _gotraFirst,
//           decoration: InputDecoration(
//             labelText: _gotraConfiguration.firstInputLabel,
//           ),
//           onChanged: (_) => setState(() => _gotraAccepted = false),
//         ),
//         const SizedBox(height: 14),
//         TextField(
//           controller: _gotraSecond,
//           decoration: InputDecoration(
//             labelText: _gotraConfiguration.secondInputLabel,
//           ),
//           onChanged: (_) => setState(() => _gotraAccepted = false),
//         ),
//         const SizedBox(height: 12),
//         if (_gotraFirst.text.isNotEmpty && _gotraSecond.text.isNotEmpty)
//           Text(
//             context.tr(
//               _gotrasVerified ? 'gotra_system_verified' : 'gotra_not_verified',
//             ),
//           ),
//         if (_gotrasVerified)
//           CheckboxListTile(
//             contentPadding: EdgeInsets.zero,
//             value: _gotraAccepted,
//             onChanged: (value) =>
//                 setState(() => _gotraAccepted = value ?? false),
//             title: Text(context.tr('accept_gotra_verification')),
//           ),
//       ],
//     ],
//   );
//
//   Widget _readPage({
//     required String titleKey,
//     required String bodyKey,
//     required bool value,
//     required String checkKey,
//     required ValueChanged<bool> onChanged,
//   }) => ListView(
//     padding: const EdgeInsets.all(20),
//     children: [
//       Text(
//         context.tr(titleKey),
//         style: Theme.of(
//           context,
//         ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
//       ),
//       const SizedBox(height: 16),
//       Container(
//         constraints: const BoxConstraints(minHeight: 280),
//         padding: const EdgeInsets.all(18),
//         decoration: BoxDecoration(
//           color: Theme.of(context).colorScheme.surfaceContainer,
//           borderRadius: BorderRadius.circular(15),
//         ),
//         child: Text(context.tr(bodyKey), style: const TextStyle(height: 1.65)),
//       ),
//       CheckboxListTile(
//         contentPadding: EdgeInsets.zero,
//         value: value,
//         onChanged: (checked) => onChanged(checked ?? false),
//         controlAffinity: ListTileControlAffinity.leading,
//         title: Text(
//           context.tr(checkKey),
//           style: const TextStyle(fontWeight: FontWeight.w700),
//         ),
//       ),
//     ],
//   );
//
//   Widget _profilePromptPage() => Center(
//     child: Padding(
//       padding: const EdgeInsets.all(32),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           const Icon(
//             Icons.assignment_outlined,
//             size: 44,
//             color: AppColors.primary,
//           ),
//           const SizedBox(height: 14),
//           Text(
//             context.tr('profile_registration_title'),
//             textAlign: TextAlign.center,
//             style: Theme.of(
//               context,
//             ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
//           ),
//           const SizedBox(height: 10),
//           Text(
//             context.tr('profile_registration_prompt'),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     ),
//   );
// }
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/business/gotra_verification.dart';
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

  static const _stepIcons = [
    Icons.gavel_rounded,
    Icons.account_tree_outlined,
    Icons.auto_stories_outlined,
    Icons.verified_user_outlined,
    Icons.assignment_turned_in_outlined,
  ];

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

    HapticFeedback.mediumImpact();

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
            SnackBar(
              content: Text(context.tr('onboarding_save_failed')),
              behavior: SnackBarBehavior.floating,
            ),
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
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      context.go('/registration');
    }
  }

  void _jumpToPage(int target) {
    if (target >= _page || _saving) return;
    HapticFeedback.selectionClick();
    setState(() => _page = target);
    _controller.animateToPage(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    if (_page <= 0 || _saving) return;
    _jumpToPage(_page - 1);
  }

  void _showRequired() {
    HapticFeedback.vibrate();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('roadmap_accept_required')),
        behavior: SnackBarBehavior.floating,
      ),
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final stepTitles = [
      context.tr('legal_notice_title'),
      context.tr('gotra_verification'),
      context.tr('introduction_title'),
      context.tr('terms_title'),
      context.tr('profile_registration_title'),
    ];

    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: colors.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: _page > 0
            ? IconButton(
          onPressed: _back,
          icon: const Icon(Icons.arrow_back_rounded),
        )
            : IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.close_rounded),
        ),
        title: Text(
          context.tr('registration_process'),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${_page + 1} / 5',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // ── 1. Connected 5-Step Circular Node Track ──────────────
            _FlowNodeHeader(
              step: _page,
              titles: stepTitles,
              icons: _stepIcons,
              onTapPreviousStep: _jumpToPage,
            ),

            // ── 2. Step Viewport ─────────────────────────────────────
            Expanded(
              child: PageView(
                controller: _controller,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (value) => setState(() => _page = value),
                children: [
                  _noticePage(context),
                  _gotraPage(context),
                  _readPage(
                    context,
                    eyebrow: context.tr('registration_process'),
                    titleKey: 'introduction_title',
                    bodyKey: 'introduction_body',
                    value: _introRead,
                    checkKey: 'i_have_read_introduction',
                    onChanged: (value) => setState(() => _introRead = value),
                  ),
                  _readPage(
                    context,
                    eyebrow: context.tr('registration_process'),
                    titleKey: 'terms_title',
                    bodyKey: 'terms_body',
                    value: _termsRead,
                    checkKey: 'i_have_read_terms',
                    onChanged: (value) => setState(() => _termsRead = value),
                  ),
                  _profilePromptPage(context),
                ],
              ),
            ),

            // ── 3. Frosted Bottom Action Bar ─────────────────────────
            _FrostedFlowFooter(
              showBack: _page > 0,
              label: _page == 4
                  ? context.tr('open_profile_registration')
                  : context.tr('continue'),
              loading: _saving,
              onBack: _back,
              onContinue: _continue,
            ),
          ],
        ),
      ),
    );
  }

  /* ================================================================== */
  /*  Step 0: Legal Notice                                              */
  /* ================================================================== */

  Widget _noticePage(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        SoftEntrance(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _EditorialCardContainer(
                eyebrow: context.tr('registration_process'),
                children: [
                  Text(
                    context.tr('legal_notice_title'),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.tr('legal_notice_body'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.65,
                      color: colors.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _TactileConsentCard(
                label: context.tr('accept_legal_notice'),
                checked: _legalAccepted,
                onChanged: (val) => setState(() => _legalAccepted = val),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /* ================================================================== */
  /*  Step 1: Gotra Lineage Verification                                */
  /* ================================================================== */

  Widget _gotraPage(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasInput =
        _gotraFirst.text.trim().isNotEmpty &&
            _gotraSecond.text.trim().isNotEmpty;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        SoftEntrance(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_gotraConfiguration.demoMode) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    context.tr('demo_gotra_notice'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              if (!_gotraConfiguration.isValid &&
                  !_gotraConfiguration.demoMode)
                _EditorialCardContainer(
                  eyebrow: context.tr('gotra_verification'),
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: colors.tertiary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            context.tr('gotra_verification_unconfigured'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              else ...[
                _EditorialCardContainer(
                  eyebrow: context.tr('gotra_verification'),
                  children: [
                    TextField(
                      controller: _gotraFirst,
                      decoration: InputDecoration(
                        labelText: _gotraConfiguration.firstInputLabel,
                        prefixIcon: Icon(
                          Icons.person_outline_rounded,
                          color: colors.primary,
                          size: 20,
                        ),
                      ),
                      onChanged: (_) => setState(() => _gotraAccepted = false),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: colors.outlineVariant.withValues(
                                alpha: 0.5,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.sync_alt_rounded,
                                size: 15,
                                color: colors.primary,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: colors.outlineVariant.withValues(
                                alpha: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextField(
                      controller: _gotraSecond,
                      decoration: InputDecoration(
                        labelText: _gotraConfiguration.secondInputLabel,
                        prefixIcon: Icon(
                          Icons.diversity_3_outlined,
                          color: colors.primary,
                          size: 20,
                        ),
                      ),
                      onChanged: (_) => setState(() => _gotraAccepted = false),
                    ),
                  ],
                ),

                if (hasInput) ...[
                  const SizedBox(height: 14),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: _gotrasVerified
                          ? colors.primaryContainer.withValues(alpha: 0.55)
                          : colors.errorContainer.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: _gotrasVerified
                            ? colors.primary.withValues(alpha: 0.45)
                            : colors.error.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _gotrasVerified
                              ? Icons.verified_rounded
                              : Icons.info_outline_rounded,
                          size: 19,
                          color: _gotrasVerified
                              ? colors.primary
                              : colors.error,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            context.tr(
                              _gotrasVerified
                                  ? 'gotra_system_verified'
                                  : 'gotra_not_verified',
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: _gotrasVerified
                                  ? colors.onPrimaryContainer
                                  : colors.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (_gotrasVerified) ...[
                  const SizedBox(height: 16),
                  _TactileConsentCard(
                    label: context.tr('accept_gotra_verification'),
                    checked: _gotraAccepted,
                    onChanged: (val) => setState(() => _gotraAccepted = val),
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }

  /* ================================================================== */
  /*  Steps 2 & 3: Editorial Reading Chapters                           */
  /* ================================================================== */

  Widget _readPage(
      BuildContext context, {
        required String eyebrow,
        required String titleKey,
        required String bodyKey,
        required bool value,
        required String checkKey,
        required ValueChanged<bool> onChanged,
      }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        SoftEntrance(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _EditorialCardContainer(
                eyebrow: eyebrow,
                children: [
                  Text(
                    context.tr(titleKey),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    context.tr(bodyKey),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.65,
                      color: colors.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _TactileConsentCard(
                label: context.tr(checkKey),
                checked: value,
                onChanged: onChanged,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /* ================================================================== */
  /*  Step 4: Ready to Register Prompt                                  */
  /* ================================================================== */

  Widget _profilePromptPage(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: SoftEntrance(
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: 0.55),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.primary.withValues(alpha: 0.35),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.assignment_turned_in_outlined,
                    size: 36,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  context.tr('profile_registration_title'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  context.tr('profile_registration_prompt'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.5,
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

/* ================================================================== */
/*  1. Connected 5-Step Node Track Header                             */
/* ================================================================== */

class _FlowNodeHeader extends StatelessWidget {
  const _FlowNodeHeader({
    required this.step,
    required this.titles,
    required this.icons,
    required this.onTapPreviousStep,
  });

  final int step;
  final List<String> titles;
  final List<IconData> icons;
  final ValueChanged<int> onTapPreviousStep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(titles.length * 2 - 1, (rawIdx) {
              if (rawIdx.isOdd) {
                final lineStep = rawIdx ~/ 2;
                final completed = lineStep < step;
                return Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 2.5,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: completed
                          ? colors.primary
                          : colors.outlineVariant.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                );
              }

              final nodeIdx = rawIdx ~/ 2;
              final isCurrent = nodeIdx == step;
              final isDone = nodeIdx < step;

              return GestureDetector(
                onTap: isDone ? () => onTapPreviousStep(nodeIdx) : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  width: isCurrent ? 40 : 32,
                  height: isCurrent ? 40 : 32,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? colors.primary
                        : isDone
                        ? colors.primaryContainer
                        : colors.surfaceContainer,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isCurrent || isDone
                          ? colors.primary
                          : colors.outlineVariant.withValues(alpha: 0.6),
                      width: isCurrent ? 1.8 : 1.0,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    isDone ? Icons.check_rounded : icons[nodeIdx],
                    size: isCurrent ? 19 : 15,
                    color: isCurrent
                        ? colors.onPrimary
                        : isDone
                        ? colors.primary
                        : colors.onSurfaceVariant,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                alignment: Alignment.centerLeft,
                children: [
                  ...previousChildren,
                  if (currentChild != null) currentChild,
                ],
              );
            },
            child: Text(
              titles[step],
              key: ValueKey(step),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ================================================================== */
/*  2. Grouped Editorial Card Container                               */
/* ================================================================== */

class _EditorialCardContainer extends StatelessWidget {
  const _EditorialCardContainer({
    required this.eyebrow,
    required this.children,
  });

  final String eyebrow;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

/* ================================================================== */
/*  3. Tactile Consent Card                                           */
/* ================================================================== */

class _TactileConsentCard extends StatefulWidget {
  const _TactileConsentCard({
    required this.label,
    required this.checked,
    required this.onChanged,
  });

  final String label;
  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  State<_TactileConsentCard> createState() => _TactileConsentCardState();
}

class _TactileConsentCardState extends State<_TactileConsentCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        HapticFeedback.selectionClick();
        widget.onChanged(!widget.checked);
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.975 : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            color: widget.checked
                ? colors.primaryContainer.withValues(alpha: 0.6)
                : colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.checked
                  ? colors.primary
                  : colors.outlineVariant.withValues(alpha: 0.6),
              width: widget.checked ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: widget.checked ? colors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: widget.checked
                        ? colors.primary
                        : colors.onSurfaceVariant,
                    width: 1.6,
                  ),
                ),
                child: widget.checked
                    ? Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: colors.onPrimary,
                )
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  widget.label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: widget.checked
                        ? colors.onPrimaryContainer
                        : colors.onSurface,
                  ),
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
/*  4. Frosted Bottom Action Bar                                      */
/* ================================================================== */

class _FrostedFlowFooter extends StatelessWidget {
  const _FrostedFlowFooter({
    required this.showBack,
    required this.label,
    required this.loading,
    required this.onBack,
    required this.onContinue,
  });

  final bool showBack;
  final String label;
  final bool loading;
  final VoidCallback onBack;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: 0.9),
            border: Border(
              top: BorderSide(
                color: colors.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
          ),
          child: Row(
            children: [
              if (showBack) ...[
                Material(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: loading ? null : onBack,
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      width: 52,
                      height: 52,
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: colors.onSurface,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: AppButton(
                  label: label,
                  loading: loading,
                  onPressed: onContinue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}