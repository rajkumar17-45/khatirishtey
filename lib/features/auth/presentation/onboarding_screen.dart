import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/immersive_widgets.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: AuraBackground(
        intensity: 1.15,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.go('/login'),
                    child: Text(context.tr('sign_in')),
                  ),
                ),
                const Spacer(),
                SoftReveal(
                  child: Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          colors.primaryContainer,
                          colors.secondaryContainer,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: colors.primary.withValues(alpha: .18),
                          blurRadius: 30,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.favorite_rounded,
                      size: 34,
                      color: colors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                SoftReveal(
                  delay: 100,
                  begin: 18,
                  child: Text(
                    context.tr('onboarding_title'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      height: 1.12,
                      letterSpacing: -.9,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SoftReveal(
                  delay: 180,
                  begin: 14,
                  child: Text(
                    context.tr('onboarding_text'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      height: 1.65,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                SoftReveal(delay: 260, begin: 12, child: _GlassWelcomePoints()),
                const Spacer(),
                SoftReveal(
                  delay: 320,
                  begin: 10,
                  child: AppButton(
                    label: context.tr('continue'),
                    onPressed: () => context.go('/registration-flow'),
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

class _GlassWelcomePoints extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: .08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          _WelcomePoint(
            icon: Icons.verified_user_outlined,
            label: context.tr('verified_profiles'),
          ),
          _WelcomePoint(
            icon: Icons.family_restroom_rounded,
            label: context.tr('family_first'),
          ),
          _WelcomePoint(
            icon: Icons.lock_outline_rounded,
            label: context.tr('privacy_by_design'),
          ),
        ],
      ),
    );
  }
}

class _WelcomePoint extends StatelessWidget {
  const _WelcomePoint({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: colors.primary),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
