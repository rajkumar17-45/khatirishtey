// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';
//
// import '../../../app/localization/localization_extension.dart';
// import '../../../core/widgets/app_button.dart';
// import '../../../core/widgets/app_text_field.dart';
// import '../../../core/widgets/immersive_widgets.dart';
// import '../data/auth_repository.dart';
//
// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});
//
//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }
//
// class _LoginScreenState extends State<LoginScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _phone = TextEditingController();
//   bool _loading = false;
//
//   @override
//   void dispose() {
//     _phone.dispose();
//     super.dispose();
//   }
//
//   Future<void> _continue() async {
//     if (!(_formKey.currentState?.validate() ?? false)) return;
//
//     setState(() => _loading = true);
//     try {
//       await context.read<AuthRepository>().sendOtp(_phone.text.trim());
//       if (mounted) {
//         context.push(
//           '/otp?mobile=${Uri.encodeQueryComponent(_phone.text.trim())}',
//         );
//       }
//     } catch (_) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text(context.tr('send_otp_failed'))));
//     } finally {
//       if (mounted) setState(() => _loading = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     final width = (MediaQuery.sizeOf(context).width - 48)
//         .clamp(0.0, 520.0)
//         .toDouble();
//
//     return Scaffold(
//       body: AuraBackground(
//         child: SafeArea(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
//             child: Center(
//               child: SizedBox(
//                 width: width,
//                 child: Form(
//                   key: _formKey,
//                   child: SoftReveal(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Container(
//                           width: 56,
//                           height: 56,
//                           decoration: BoxDecoration(
//                             gradient: LinearGradient(
//                               colors: [
//                                 colors.primaryContainer,
//                                 colors.secondaryContainer,
//                               ],
//                             ),
//                             borderRadius: BorderRadius.circular(18),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: colors.primary.withValues(alpha: .14),
//                                 blurRadius: 24,
//                                 offset: const Offset(0, 10),
//                               ),
//                             ],
//                           ),
//                           child: Icon(
//                             Icons.favorite_rounded,
//                             color: colors.primary,
//                             size: 26,
//                           ),
//                         ),
//                         const SizedBox(height: 24),
//                         Text(
//                           context.tr('welcome_back'),
//                           style: Theme.of(context).textTheme.headlineMedium
//                               ?.copyWith(
//                                 fontWeight: FontWeight.w900,
//                                 letterSpacing: -.7,
//                               ),
//                         ),
//                         const SizedBox(height: 8),
//                         Text(
//                           context.tr('signin_mobile'),
//                           style: TextStyle(
//                             color: colors.onSurfaceVariant,
//                             height: 1.5,
//                           ),
//                         ),
//                         const SizedBox(height: 30),
//                         AppTextField(
//                           controller: _phone,
//                           label: context.tr('mobile_number'),
//                           hint: context.tr('mobile_hint'),
//                           keyboardType: TextInputType.phone,
//                           prefix: const Icon(Icons.phone_outlined),
//                           validator: (value) {
//                             final mobile = value?.trim() ?? '';
//                             return RegExp(r'^\d{10}$').hasMatch(mobile)
//                                 ? null
//                                 : context.tr('mobile_error');
//                           },
//                         ),
//                         const SizedBox(height: 18),
//                         AppButton(
//                           label: context.tr('send_otp'),
//                           loading: _loading,
//                           onPressed: _continue,
//                         ),
//                         const SizedBox(height: 18),
//                         Center(
//                           child: Text(
//                             context.tr('terms_accept_login'),
//                             textAlign: TextAlign.center,
//                             style: TextStyle(
//                               fontSize: 12,
//                               color: colors.onSurfaceVariant,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/immersive_widgets.dart';
import '../data/auth_repository.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  bool get _isValidMobile => RegExp(r'^\d{10}$').hasMatch(_phone.text.trim());

  Future<void> _continue() async {
    if (_loading) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      HapticFeedback.vibrate();
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _loading = true);
    try {
      final mobile = _phone.text.trim();
      await context.read<AuthRepository>().sendOtp(mobile);
      if (mounted) {
        context.push('/otp?mobile=${Uri.encodeQueryComponent(mobile)}');
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('send_otp_failed')),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final width = (MediaQuery.sizeOf(context).width - 48)
        .clamp(0.0, 500.0)
        .toDouble();
    final digitCount = _phone.text.trim().length;

    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,
      body: AuraBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
              child: SizedBox(
                width: width,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── 1. Brand Monogram Crest ──────────────────────
                      SoftReveal(
                        child: Row(
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    colors.primary,
                                    Color.lerp(
                                      colors.primary,
                                      colors.tertiary,
                                      0.3,
                                    ) ??
                                        colors.primary,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: colors.primary.withValues(
                                      alpha: 0.24,
                                    ),
                                    blurRadius: 22,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'K',
                                style: TextStyle(
                                  color: colors.onPrimary,
                                  fontSize: 30,
                                  height: 1,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -1.2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primaryContainer.withValues(
                                  alpha: 0.65,
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                context.tr('app_name').toUpperCase(),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.onPrimaryContainer,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // ── 2. Editorial Headline & Subtitle ─────────────
                      SoftReveal(
                        delay: 70,
                        child: Text(
                          context.tr('welcome_back'),
                          style: theme.textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.0,
                            height: 1.08,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SoftReveal(
                        delay: 120,
                        child: Text(
                          context.tr('signin_mobile'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // ── 3. Mobile Input with +91 Pill & Progress ─────
                      SoftReveal(
                        delay: 160,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.surfaceContainer,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: colors.outlineVariant.withValues(
                                        alpha: 0.5,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    'IN  +91',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: colors.onSurface,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 200),
                                  style: theme.textTheme.labelSmall!.copyWith(
                                    color: _isValidMobile
                                        ? colors.primary
                                        : colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  child: Text('$digitCount / 10'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            AppTextField(
                              controller: _phone,
                              label: context.tr('mobile_number'),
                              hint: context.tr('mobile_hint'),
                              keyboardType: TextInputType.phone,
                              prefix: Icon(
                                Icons.phone_iphone_rounded,
                                color: _isValidMobile
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                              ),
                              onChanged: (val) {
                                setState(() {});
                                if (val.trim().length == 10) {
                                  HapticFeedback.selectionClick();
                                }
                              },
                              validator: (value) {
                                final mobile = value?.trim() ?? '';
                                return RegExp(r'^\d{10}$').hasMatch(mobile)
                                    ? null
                                    : context.tr('mobile_error');
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      // ── 4. Send OTP Primary Action ───────────────────
                      SoftReveal(
                        delay: 200,
                        child: AppButton(
                          label: context.tr('send_otp'),
                          loading: _loading,
                          onPressed: _continue,
                        ),
                      ),

                      const SizedBox(height: 22),

                      // ── 5. Quiet Legal Footer ────────────────────────
                      SoftReveal(
                        delay: 240,
                        child: Center(
                          child: Text(
                            context.tr('terms_accept_login'),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}