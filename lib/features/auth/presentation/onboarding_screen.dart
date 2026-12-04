// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../app/localization/localization_extension.dart';
// import '../../../core/widgets/app_button.dart';
// import '../../../core/widgets/immersive_widgets.dart';
//
// class OnboardingScreen extends StatelessWidget {
//   const OnboardingScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//
//     return Scaffold(
//       body: AuraBackground(
//         intensity: 1.15,
//         child: SafeArea(
//           child: Padding(
//             padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
//             child: Column(
//               children: [
//                 Align(
//                   alignment: Alignment.centerRight,
//                   child: TextButton(
//                     onPressed: () => context.go('/login'),
//                     child: Text(context.tr('sign_in')),
//                   ),
//                 ),
//                 const Spacer(),
//                 SoftReveal(
//                   child: Container(
//                     width: 78,
//                     height: 78,
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         colors: [
//                           colors.primaryContainer,
//                           colors.secondaryContainer,
//                         ],
//                       ),
//                       borderRadius: BorderRadius.circular(26),
//                       boxShadow: [
//                         BoxShadow(
//                           color: colors.primary.withValues(alpha: .18),
//                           blurRadius: 30,
//                           offset: const Offset(0, 14),
//                         ),
//                       ],
//                     ),
//                     child: Icon(
//                       Icons.favorite_rounded,
//                       size: 34,
//                       color: colors.primary,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 28),
//                 SoftReveal(
//                   delay: 100,
//                   begin: 18,
//                   child: Text(
//                     context.tr('onboarding_title'),
//                     textAlign: TextAlign.center,
//                     style: Theme.of(context).textTheme.headlineMedium?.copyWith(
//                       fontWeight: FontWeight.w900,
//                       height: 1.12,
//                       letterSpacing: -.9,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 14),
//                 SoftReveal(
//                   delay: 180,
//                   begin: 14,
//                   child: Text(
//                     context.tr('onboarding_text'),
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       color: colors.onSurfaceVariant,
//                       height: 1.65,
//                       fontSize: 15,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 26),
//                 SoftReveal(delay: 260, begin: 12, child: _GlassWelcomePoints()),
//                 const Spacer(),
//                 SoftReveal(
//                   delay: 320,
//                   begin: 10,
//                   child: AppButton(
//                     label: context.tr('continue'),
//                     onPressed: () => context.go('/registration-flow'),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _GlassWelcomePoints extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
//       decoration: BoxDecoration(
//         color: colors.surface.withValues(alpha: .72),
//         borderRadius: BorderRadius.circular(22),
//         boxShadow: [
//           BoxShadow(
//             color: colors.shadow.withValues(alpha: .08),
//             blurRadius: 24,
//             offset: const Offset(0, 10),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           _WelcomePoint(
//             icon: Icons.verified_user_outlined,
//             label: context.tr('verified_profiles'),
//           ),
//           _WelcomePoint(
//             icon: Icons.family_restroom_rounded,
//             label: context.tr('family_first'),
//           ),
//           _WelcomePoint(
//             icon: Icons.lock_outline_rounded,
//             label: context.tr('privacy_by_design'),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _WelcomePoint extends StatelessWidget {
//   const _WelcomePoint({required this.icon, required this.label});
//
//   final IconData icon;
//   final String label;
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 18, color: colors.primary),
//           const SizedBox(width: 10),
//           Text(
//             label,
//             style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/locale_controller.dart';
import '../../../app/localization/localization_extension.dart';

class _OnboardingChapter {
  const _OnboardingChapter({
    required this.numeral,
    required this.eyebrowKey,
    required this.titleKey,
    required this.subtitleKey,
    required this.heroIcon,
    required this.tagIcon,
    required this.tagKey,
    required this.chipKeys,
  });

  final String numeral;
  final String eyebrowKey;
  final String titleKey;
  final String subtitleKey;
  final IconData heroIcon;
  final IconData tagIcon;
  final String tagKey;
  final List<String> chipKeys;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _ambientController;

  double _pageOffset = 0.0;
  int _activeIndex = 0;

  static const List<_OnboardingChapter> _chapters = [
    _OnboardingChapter(
      numeral: '01',
      eyebrowKey: 'onboarding_eyebrow_1',
      titleKey: 'onboarding_title_1',
      subtitleKey: 'onboarding_body_1',
      heroIcon: Icons.diversity_3_rounded,
      tagIcon: Icons.account_tree_outlined,
      tagKey: 'paternal_gotra',
      chipKeys: ['paternal_gotra', 'maternal_gotra'],
    ),
    _OnboardingChapter(
      numeral: '02',
      eyebrowKey: 'onboarding_eyebrow_2',
      titleKey: 'onboarding_title_2',
      subtitleKey: 'onboarding_body_2',
      heroIcon: Icons.verified_user_outlined,
      tagIcon: Icons.lock_outline_rounded,
      tagKey: 'mobile_privacy',
      chipKeys: ['family_elders_contact', 'mobile_privacy'],
    ),
    _OnboardingChapter(
      numeral: '03',
      eyebrowKey: 'onboarding_eyebrow_3',
      titleKey: 'onboarding_title_3',
      subtitleKey: 'onboarding_body_3',
      heroIcon: Icons.auto_awesome_rounded,
      tagIcon: Icons.favorite_rounded,
      tagKey: 'active_for_matching',
      chipKeys: ['education_occupation', 'manglik_label'],
    ),
  ];

  static const Map<String, String> _enFallback = {
    'skip': 'Skip',
    'get_started': 'Get Started',
    'onboarding_eyebrow_1': 'KHATI SAMAJ HERITAGE',
    'onboarding_title_1': 'Trusted Matches Rooted in Tradition',
    'onboarding_body_1':
    'Connect with verified Khati Samaj families with complete Gotra compatibility and shared cultural values.',
    'onboarding_eyebrow_2': 'DIGNIFIED & PRIVATE',
    'onboarding_title_2': 'Family-Guided & Safe Introductions',
    'onboarding_body_2':
    'Your mobile number stays protected while family elders coordinate meaningful conversations with confidence.',
    'onboarding_eyebrow_3': 'TAILORED DISCOVERY',
    'onboarding_title_3': 'Curated Profiles That Fit Your Future',
    'onboarding_body_3':
    'Filter effortlessly by education, profession, city, and horoscope preferences to find your ideal life partner.',
  };

  static const Map<String, String> _hiFallback = {
    'skip': 'छोड़ें',
    'get_started': 'शुरू करें',
    'onboarding_eyebrow_1': 'खाती समाज विरासत',
    'onboarding_title_1': 'परंपरा और विश्वास से जुड़े रिश्ते',
    'onboarding_body_1':
    'गोत्र मिलान और पारिवारिक संस्कारों के साथ खाती समाज के सत्यापित परिवारों से जुड़ें।',
    'onboarding_eyebrow_2': 'सुरक्षित एवं मर्यादित',
    'onboarding_title_2': 'परिवार की सहमति से सुरक्षित परिचय',
    'onboarding_body_2':
    'आपका मोबाइल नंबर पूरी तरह गोपनीय रहता है और परिवार के बड़ों की देखरेख में सार्थक संवाद होता है।',
    'onboarding_eyebrow_3': 'सटीक जीवनसाथी खोज',
    'onboarding_title_3': 'आपकी पसंद के अनुरूप योग्य प्रोफ़ाइल',
    'onboarding_body_3':
    'शिक्षा, व्यवसाय, शहर और मांगलिक प्राथमिकताओं के आधार पर अपने योग्य जीवनसाथी का चयन करें।',
  };

  String _text(BuildContext context, String key, bool isHindi) {
    final translated = context.tr(key);
    if (translated != key && translated.trim().isNotEmpty) {
      return translated;
    }
    return (isHindi ? _hiFallback[key] : _enFallback[key]) ?? translated;
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController()
      ..addListener(() {
        if (_pageController.hasClients) {
          setState(() => _pageOffset = _pageController.page ?? 0.0);
        }
      });

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  void _goToLogin() {
    HapticFeedback.mediumImpact();
    context.go('/login');
  }

  void _nextSlide() {
    HapticFeedback.selectionClick();
    if (_activeIndex < _chapters.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 440),
        curve: Curves.easeOutCubic,
      );
    } else {
      _goToLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = context.watch<LocaleController>().locale;
    final isHindi = locale.languageCode == 'hi';
    final isLast = _activeIndex == _chapters.length - 1;

    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,
      body: Stack(
        children: [
          // ── 1. Kinetic Bhagwa & Antique Gold Atmospheric Aura ──────
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _ambientController,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _BhagwaAuraPainter(
                      phase: _ambientController.value,
                      pageProgress: _pageOffset / (_chapters.length - 1),
                      primary: colors.primary,
                      secondary: colors.secondary,
                    ),
                  );
                },
              ),
            ),
          ),

          // ── 2. Foreground Bilingual Lookbook ─────────────────────
          SafeArea(
            child: Column(
              children: [
                // Top Bar: Brand Monogram + Live EN/हिं Switcher + Skip
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              colors.primary,
                              Color.lerp(
                                colors.primary,
                                colors.tertiary,
                                0.32,
                              ) ??
                                  colors.primary,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'K',
                          style: TextStyle(
                            color: colors.onPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Flexible(
                        child: Text(
                          context.tr('app_name'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Instant Bilingual Switch Pill (EN | हिं)
                      _BilingualSwitchPill(
                        isHindi: isHindi,
                        onToggle: (toHindi) {
                          HapticFeedback.selectionClick();
                          context.read<LocaleController>().setLocale(
                            toHindi
                                ? const Locale('hi', 'IN')
                                : const Locale('en', 'IN'),
                          );
                        },
                      ),

                      const SizedBox(width: 6),

                      // Skip Action
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 200),
                        opacity: isLast ? 0.0 : 1.0,
                        child: IgnorePointer(
                          ignoring: isLast,
                          child: TextButton(
                            onPressed: _goToLogin,
                            style: TextButton.styleFrom(
                              foregroundColor: colors.onSurfaceVariant,
                              minimumSize: const Size(44, 34),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                            ),
                            child: Text(
                              _text(context, 'skip', isHindi),
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Top 3-Segment Hairline Progress Track
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 4, 22, 0),
                  child: Row(
                    children: List.generate(_chapters.length, (i) {
                      final active = i == _activeIndex;
                      final passed = i < _activeIndex;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            _pageController.animateToPage(
                              i,
                              duration: const Duration(milliseconds: 360),
                              curve: Curves.easeOutCubic,
                            );
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                            height: 3.5,
                            margin: EdgeInsets.only(
                              right: i < _chapters.length - 1 ? 6 : 0,
                            ),
                            decoration: BoxDecoration(
                              color: active || passed
                                  ? colors.primary
                                  : colors.outlineVariant.withValues(
                                alpha: 0.45,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                // Paged Interactive Editorial Cards
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    physics: const BouncingScrollPhysics(),
                    itemCount: _chapters.length,
                    onPageChanged: (idx) {
                      HapticFeedback.selectionClick();
                      setState(() => _activeIndex = idx);
                    },
                    itemBuilder: (context, index) {
                      final chapter = _chapters[index];
                      final delta = (index - _pageOffset).clamp(-1.0, 1.0);
                      final absDelta = delta.abs();

                      return Padding(
                        padding: const EdgeInsets.fromLTRB(22, 16, 22, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 3D Parallax Heritage Card
                            Expanded(
                              flex: 11,
                              child: Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, 0.0014)
                                  ..rotateY(delta * 0.22)
                                  ..scale(
                                    (1.0 - (absDelta * 0.08)).clamp(0.88, 1.0),
                                  ),
                                child: Opacity(
                                  opacity: (1.0 - (absDelta * 0.35)).clamp(
                                    0.4,
                                    1.0,
                                  ),
                                  child: _HeritageLookbookCard(
                                    chapter: chapter,
                                    delta: delta,
                                    resolveText: (key) =>
                                        _text(context, key, isHindi),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 22),

                            // Kinetic Editorial Typography
                            Transform.translate(
                              offset: Offset(delta * 24, 0),
                              child: Opacity(
                                opacity: (1.0 - (absDelta * 0.5)).clamp(
                                  0.0,
                                  1.0,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _text(
                                        context,
                                        chapter.eyebrowKey,
                                        isHindi,
                                      ).toUpperCase(),
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.1,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _text(
                                        context,
                                        chapter.titleKey,
                                        isHindi,
                                      ),
                                      style: theme.textTheme.headlineMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.8,
                                        height: 1.12,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      _text(
                                        context,
                                        chapter.subtitleKey,
                                        isHindi,
                                      ),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                        color: colors.onSurfaceVariant,
                                        height: 1.52,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Bottom Dock: Back Orb + Tactile Spring Primary CTA
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        width: _activeIndex > 0 ? 54 : 0,
                        height: 54,
                        margin: EdgeInsets.only(
                          right: _activeIndex > 0 ? 10 : 0,
                        ),
                        child: _activeIndex > 0
                            ? Material(
                          color: colors.surfaceContainerLow,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              _pageController.previousPage(
                                duration: const Duration(
                                  milliseconds: 360,
                                ),
                                curve: Curves.easeOutCubic,
                              );
                            },
                            child: Icon(
                              Icons.arrow_back_rounded,
                              size: 20,
                              color: colors.onSurface,
                            ),
                          ),
                        )
                            : const SizedBox.shrink(),
                      ),
                      Expanded(
                        child: _TactileCtaPill(
                          label: isLast
                              ? _text(context, 'get_started', isHindi)
                              : _text(context, 'next', isHindi),
                          isLast: isLast,
                          onTap: _nextSlide,
                        ),
                      ),
                    ],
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

/* ================================================================== */
/*  1. Instant Bilingual Switch Pill (EN | हिं)                       */
/* ================================================================== */

class _BilingualSwitchPill extends StatelessWidget {
  const _BilingualSwitchPill({
    required this.isHindi,
    required this.onToggle,
  });

  final bool isHindi;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _langItem(
            label: 'EN',
            selected: !isHindi,
            onTap: () => onToggle(false),
            theme: theme,
            colors: colors,
          ),
          _langItem(
            label: 'हिं',
            selected: isHindi,
            onTap: () => onToggle(true),
            theme: theme,
            colors: colors,
          ),
        ],
      ),
    );
  }

  Widget _langItem({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required ThemeData theme,
    required ColorScheme colors,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? colors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            fontWeight: FontWeight.w900,
            fontSize: 10.5,
          ),
        ),
      ),
    );
  }
}

/* ================================================================== */
/*  2. 3D Parallax Heritage Lookbook Card                             */
/* ================================================================== */

class _HeritageLookbookCard extends StatelessWidget {
  const _HeritageLookbookCard({
    required this.chapter,
    required this.delta,
    required this.resolveText,
  });

  final _OnboardingChapter chapter;
  final double delta;
  final String Function(String key) resolveText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.primary,
            Color.lerp(colors.primary, colors.tertiary, 0.34) ?? colors.primary,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.24),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Oversized Parallax Numeral Watermark
          Positioned(
            right: -10 + (delta * 36),
            bottom: -22,
            child: Text(
              chapter.numeral,
              style: TextStyle(
                fontSize: 150,
                height: 0.9,
                fontWeight: FontWeight.w900,
                letterSpacing: -6,
                color: colors.onPrimary.withValues(alpha: 0.08),
              ),
            ),
          ),

          // Decorative Antique Gold Concentric Arc
          Positioned(
            top: -48,
            left: -38 - (delta * 24),
            child: Container(
              width: 186,
              height: 186,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: colors.secondary.withValues(alpha: 0.28),
                  width: 1.5,
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Numeral Pill + Frosted Tag
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: colors.onPrimary.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        chapter.numeral,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onPrimary,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const Spacer(),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: colors.onPrimary.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                chapter.tagIcon,
                                size: 13,
                                color: colors.secondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                resolveText(chapter.tagKey),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.onPrimary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                // Central Tactile Emblem
                Transform.translate(
                  offset: Offset(-delta * 18, 0),
                  child: Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      color: colors.onPrimary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: colors.secondary.withValues(alpha: 0.45),
                        width: 1.4,
                      ),
                    ),
                    child: Icon(
                      chapter.heroIcon,
                      size: 34,
                      color: colors.onPrimary,
                    ),
                  ),
                ),

                const Spacer(),

                // Bottom Attribute Chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: chapter.chipKeys.map((key) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: colors.onPrimary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            size: 13,
                            color: colors.secondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            resolveText(key),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* ================================================================== */
/*  3. Kinetic Bhagwa & Antique Gold Aura Painter                     */
/* ================================================================== */

class _BhagwaAuraPainter extends CustomPainter {
  const _BhagwaAuraPainter({
    required this.phase,
    required this.pageProgress,
    required this.primary,
    required this.secondary,
  });

  final double phase;
  final double pageProgress;
  final Color primary;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    final angle = phase * 2 * math.pi;
    final shiftX = (pageProgress - 0.5) * 90;

    final center = Offset(
      size.width * 0.5 + shiftX + math.sin(angle) * 20,
      size.height * 0.25 + math.cos(angle) * 14,
    );

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          primary.withValues(alpha: 0.1),
          secondary.withValues(alpha: 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 260));

    canvas.drawCircle(center, 260, glow);
  }

  @override
  bool shouldRepaint(covariant _BhagwaAuraPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.pageProgress != pageProgress;
}

/* ================================================================== */
/*  4. Tactile Spring Primary CTA Pill                                */
/* ================================================================== */

class _TactileCtaPill extends StatefulWidget {
  const _TactileCtaPill({
    required this.label,
    required this.isLast,
    required this.onTap,
  });

  final String label;
  final bool isLast;
  final VoidCallback onTap;

  @override
  State<_TactileCtaPill> createState() => _TactileCtaPillState();
}

class _TactileCtaPillState extends State<_TactileCtaPill> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.965 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            color: colors.primary,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: colors.primary.withValues(alpha: 0.26),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.onPrimary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.1,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                widget.isLast
                    ? Icons.check_rounded
                    : Icons.arrow_forward_rounded,
                size: 19,
                color: colors.onPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}