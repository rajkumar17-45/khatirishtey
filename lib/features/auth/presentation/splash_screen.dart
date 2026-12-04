// import 'dart:async';
//
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../app/localization/localization_extension.dart';
//
// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});
//
//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }
//
// class _SplashScreenState extends State<SplashScreen>
//     with SingleTickerProviderStateMixin {
//   late final AnimationController _controller;
//   Timer? _timer;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 900),
//     )..forward();
//     _timer = Timer(const Duration(milliseconds: 1400), () {
//       if (mounted) context.go('/login');
//       // if (mounted) context.go('/onboarding');
//     });
//   }
//
//   @override
//   void dispose() {
//     _timer?.cancel();
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final scheme = Theme.of(context).colorScheme;
//     return Scaffold(
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               scheme.surface,
//               scheme.primaryContainer.withValues(alpha: .42),
//             ],
//           ),
//         ),
//         child: Center(
//           child: ScaleTransition(
//             scale: CurvedAnimation(
//               parent: _controller,
//               curve: Curves.easeOutBack,
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Container(
//                   width: 92,
//                   height: 92,
//                   decoration: BoxDecoration(
//                     color: scheme.primary,
//                     borderRadius: BorderRadius.circular(27),
//                     border: Border.all(
//                       color: scheme.secondary.withValues(alpha: .9),
//                       width: 1.2,
//                     ),
//                     boxShadow: [
//                       BoxShadow(
//                         color: scheme.primary.withValues(alpha: .24),
//                         blurRadius: 32,
//                         offset: const Offset(0, 15),
//                       ),
//                     ],
//                   ),
//                   alignment: Alignment.center,
//                   child: Stack(
//                     alignment: Alignment.center,
//                     children: [
//                       Text(
//                         'K',
//                         style: TextStyle(
//                           color: scheme.onPrimary,
//                           fontSize: 54,
//                           height: 1,
//                           fontWeight: FontWeight.w800,
//                           letterSpacing: -4,
//                         ),
//                       ),
//                       Positioned(
//                         right: 16,
//                         top: 16,
//                         child: Icon(
//                           Icons.auto_awesome_rounded,
//                           size: 13,
//                           color: scheme.secondary,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 22),
//                 Text(
//                   context.tr('app_name'),
//                   style: Theme.of(context).textTheme.headlineMedium?.copyWith(
//                     color: scheme.primary,
//                     fontWeight: FontWeight.w900,
//                     letterSpacing: -.8,
//                   ),
//                 ),
//                 const SizedBox(height: 6),
//                 Text(
//                   context.tr('khati_samaj_splash'),
//                   style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                     color: scheme.onSurfaceVariant,
//                   ),
//                 ),
//                 const SizedBox(height: 28),
//                 SizedBox(
//                   width: 28,
//                   height: 28,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2.5,
//                     color: scheme.primary,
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
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/localization_extension.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _monogramScale;
  late final Animation<double> _shimmerPos;
  late final Animation<Offset> _titleReveal;
  late final Animation<double> _lineExpand;
  late final Animation<Offset> _subtitleReveal;
  late final Animation<double> _footerOpacity;

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();

    _monogramScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack),
    );

    _shimmerPos = Tween<double>(begin: -1.5, end: 2.5).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 0.9, curve: Curves.easeInOutCubic),
      ),
    );

    _titleReveal = Tween<Offset>(
      begin: const Offset(0, 1.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.25, 0.65, curve: Curves.easeOutCubic),
      ),
    );

    _lineExpand = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.45, 0.8, curve: Curves.easeOutCubic),
    );

    _subtitleReveal = Tween<Offset>(
      begin: const Offset(0, -1.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 0.85, curve: Curves.easeOutCubic),
      ),
    );

    _footerOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.65, 1.0, curve: Curves.easeOut),
    );

    _timer = Timer(const Duration(milliseconds: 1650), () {
      if (mounted) context.go('/onboarding');
      // if (mounted) context.go('/login');
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: Stack(
        children: [
          // ── 1. Architectural Diagonal Corner Accent ──────────────
          Positioned(
            top: -120,
            right: -120,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.primary.withValues(alpha: 0.05),
              ),
            ),
          ),
          Positioned(
            bottom: -140,
            left: -100,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.tertiary.withValues(alpha: 0.05),
              ),
            ),
          ),

          // ── 2. Center Masked Editorial Title Sequence ────────────
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Monogram Tile with Specular Shimmer Sweep
                  ScaleTransition(
                    scale: _monogramScale,
                    child: AnimatedBuilder(
                      animation: _shimmerPos,
                      builder: (context, child) {
                        return Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: colors.primary.withValues(alpha: 0.22),
                                blurRadius: 24,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              child!,
                              // Diagonal light sweep
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment(
                                        _shimmerPos.value - 0.8,
                                        -1.0,
                                      ),
                                      end: Alignment(
                                        _shimmerPos.value + 0.8,
                                        1.0,
                                      ),
                                      colors: [
                                        Colors.white.withValues(alpha: 0.0),
                                        Colors.white.withValues(alpha: 0.24),
                                        Colors.white.withValues(alpha: 0.0),
                                      ],
                                      stops: const [0.2, 0.5, 0.8],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      child: Text(
                        'K',
                        style: TextStyle(
                          color: colors.onPrimary,
                          fontSize: 44,
                          height: 1,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.5,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 26),

                  // Masked Upward Title Reveal
                  ClipRect(
                    child: SlideTransition(
                      position: _titleReveal,
                      child: Text(
                        context.tr('app_name'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.9,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Center-Out Expanding Hairline Divider
                  SizedBox(
                    width: 64,
                    height: 1.5,
                    child: AnimatedBuilder(
                      animation: _lineExpand,
                      builder: (context, child) {
                        return FractionallySizedBox(
                          widthFactor: _lineExpand.value,
                          alignment: Alignment.center,
                          child: child,
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Masked Downward Subtitle Reveal
                  ClipRect(
                    child: SlideTransition(
                      position: _subtitleReveal,
                      child: Text(
                        context.tr('khati_samaj_splash'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── 3. Quiet Editorial Footer ────────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: MediaQuery.paddingOf(context).bottom + 28,
            child: FadeTransition(
              opacity: _footerOpacity,
              child: Text(
                context.tr('made_with_care').toUpperCase(),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant.withValues(alpha: 0.65),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}