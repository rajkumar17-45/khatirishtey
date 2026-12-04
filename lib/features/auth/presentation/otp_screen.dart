// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';
//
// import '../../../app/localization/localization_extension.dart';
// import '../../../core/widgets/app_button.dart';
// import '../../../core/widgets/immersive_widgets.dart';
// import '../data/auth_repository.dart';
//
// class OtpScreen extends StatefulWidget {
//   const OtpScreen({super.key, required this.mobile});
//   final String mobile;
//
//   @override
//   State<OtpScreen> createState() => _OtpScreenState();
// }
//
// class _OtpScreenState extends State<OtpScreen> {
//   final _otp = TextEditingController();
//   bool _loading = false;
//   bool _resending = false;
//   bool _resent = false;
//
//   @override
//   void dispose() {
//     _otp.dispose();
//     super.dispose();
//   }
//
//   Future<void> _verify() async {
//     if (_otp.text.trim().length != 6) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text(context.tr('otp_error'))));
//       return;
//     }
//     setState(() => _loading = true);
//     try {
//       await context.read<AuthRepository>().verifyOtp(
//         widget.mobile,
//         _otp.text.trim(),
//       );
//       if (mounted) context.go('/home');
//     } catch (_) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text(context.tr('otp_verify_failed'))));
//     } finally {
//       if (mounted) setState(() => _loading = false);
//     }
//   }
//
//   Future<void> _resend() async {
//     if (_resending || _resent) return;
//     if (context.read<AuthRepository>().isStaticDataMode) return;
//     setState(() => _resending = true);
//     try {
//       await context.read<AuthRepository>().sendOtp(widget.mobile);
//       if (!mounted) return;
//       setState(() => _resent = true);
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text(context.tr('otp_resent'))));
//     } catch (_) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text(context.tr('send_otp_failed'))));
//     } finally {
//       if (mounted) setState(() => _resending = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final scheme = Theme.of(context).colorScheme;
//     final authRepository = context.watch<AuthRepository>();
//     return Scaffold(
//       body: AuraBackground(
//         child: SafeArea(
//           child: Padding(
//             padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 IconButton(
//                   onPressed: () => context.pop(),
//                   icon: const Icon(Icons.arrow_back_rounded),
//                 ),
//                 const Spacer(),
//                 SoftReveal(
//                   child: Container(
//                     width: 64,
//                     height: 64,
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         colors: [scheme.primary, scheme.primaryContainer],
//                       ),
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: const Icon(
//                       Icons.message_rounded,
//                       color: Colors.white,
//                       size: 28,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 22),
//                 SoftReveal(
//                   delay: 80,
//                   child: Text(
//                     context.tr('verify_otp'),
//                     style: Theme.of(context).textTheme.headlineMedium?.copyWith(
//                       fontWeight: FontWeight.w900,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   authRepository.isStaticDataMode
//                       ? context.tr(
//                           'static_otp_notice',
//                           params: {'otp': authRepository.developmentOtp ?? ''},
//                         )
//                       : '${context.tr('otp_sent_to')} +91 ${widget.mobile}',
//                   style: TextStyle(color: scheme.onSurfaceVariant),
//                 ),
//                 const SizedBox(height: 28),
//                 TextField(
//                   controller: _otp,
//                   keyboardType: TextInputType.number,
//                   textAlign: TextAlign.center,
//                   maxLength: 6,
//                   inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                   style: const TextStyle(
//                     fontSize: 24,
//                     letterSpacing: 10,
//                     fontWeight: FontWeight.w800,
//                   ),
//                   decoration: InputDecoration(
//                     counterText: '',
//                     hintText: '• • • • • •',
//                   ),
//                 ),
//                 const SizedBox(height: 18),
//                 AppButton(
//                   label: context.tr('verify_and_continue'),
//                   loading: _loading,
//                   onPressed: _verify,
//                 ),
//                 const SizedBox(height: 14),
//                 Center(
//                   child: TextButton(
//                     onPressed:
//                         authRepository.isStaticDataMode || _resent || _resending
//                         ? null
//                         : _resend,
//                     child: Text(
//                       authRepository.isStaticDataMode
//                           ? context.tr('static_otp_mode')
//                           : _resending
//                           ? context.tr('sending_otp')
//                           : _resent
//                           ? context.tr('otp_sent')
//                           : context.tr('resend_otp'),
//                     ),
//                   ),
//                 ),
//                 const Spacer(),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/immersive_widgets.dart';
import '../data/auth_repository.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.mobile});
  final String mobile;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen>
    with SingleTickerProviderStateMixin {
  final _otpController = TextEditingController();
  final _focusNode = FocusNode();
  late final AnimationController _shakeController;

  Timer? _resendTimer;
  int _secondsRemaining = 30;
  bool _loading = false;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _startCountdown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _shakeController.dispose();
    _otpController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _resendTimer?.cancel();
    setState(() => _secondsRemaining = 30);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  void _triggerShake() {
    HapticFeedback.heavyImpact();
    _shakeController.forward(from: 0.0);
  }

  Future<void> _verify() async {
    if (_loading) return;
    final code = _otpController.text.trim();
    if (code.length != 6) {
      _triggerShake();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('otp_error')),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _loading = true);
    try {
      await context.read<AuthRepository>().verifyOtp(widget.mobile, code);
      if (mounted) context.go('/home');
    } catch (_) {
      if (!mounted) return;
      _triggerShake();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('otp_verify_failed')),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    if (_resending || _secondsRemaining > 0) return;
    if (context.read<AuthRepository>().isStaticDataMode) return;

    HapticFeedback.selectionClick();
    setState(() => _resending = true);
    try {
      await context.read<AuthRepository>().sendOtp(widget.mobile);
      if (!mounted) return;
      _otpController.clear();
      _startCountdown();
      _focusNode.requestFocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('otp_resent')),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('send_otp_failed')),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final authRepository = context.watch<AuthRepository>();
    final code = _otpController.text;
    final width = (MediaQuery.sizeOf(context).width - 48)
        .clamp(0.0, 500.0)
        .toDouble();

    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,
      body: AuraBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              children: [
                // ── Top Bar: Back Button + Editable Mobile Chip ───────
                Row(
                  children: [
                    Material(
                      color: colors.surfaceContainerLow,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          context.pop();
                        },
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            Icons.arrow_back_rounded,
                            size: 20,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        context.pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: colors.outlineVariant.withValues(
                              alpha: 0.45,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.phone_iphone_rounded,
                              size: 14,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '+91 ${widget.mobile}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Icon(
                              Icons.edit_outlined,
                              size: 12,
                              color: colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const Spacer(flex: 2),

                // ── Centered Responsive Verification Stage ───────────
                SizedBox(
                  width: width,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SoftReveal(
                        child: Container(
                          width: 60,
                          height: 60,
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
                                color: colors.primary.withValues(alpha: 0.24),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.lock_open_rounded,
                            color: colors.onPrimary,
                            size: 26,
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      SoftReveal(
                        delay: 70,
                        child: Text(
                          context.tr('verify_otp'),
                          style: theme.textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.0,
                            height: 1.08,
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      SoftReveal(
                        delay: 120,
                        child: Text(
                          authRepository.isStaticDataMode
                              ? context.tr(
                            'static_otp_notice',
                            params: {
                              'otp': authRepository.developmentOtp ?? '',
                            },
                          )
                              : '${context.tr('otp_sent_to')} +91 ${widget.mobile}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.45,
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // 6-Cell Tactile OTP Grid with Shake Feedback
                      SoftReveal(
                        delay: 160,
                        child: AnimatedBuilder(
                          animation: _shakeController,
                          builder: (context, child) {
                            final offset =
                                math.sin(_shakeController.value * math.pi * 4) *
                                    10 *
                                    (1 - _shakeController.value);
                            return Transform.translate(
                              offset: Offset(offset, 0),
                              child: child,
                            );
                          },
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              GestureDetector(
                                onTap: () => _focusNode.requestFocus(),
                                child: Row(
                                  children: List.generate(6, (index) {
                                    final hasDigit = index < code.length;
                                    final isActive =
                                        _focusNode.hasFocus &&
                                            index == code.length.clamp(0, 5);
                                    final digit = hasDigit ? code[index] : '';

                                    return Expanded(
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        curve: Curves.easeOutCubic,
                                        height: 58,
                                        margin: EdgeInsets.only(
                                          right: index < 5 ? 8 : 0,
                                        ),
                                        decoration: BoxDecoration(
                                          color: hasDigit
                                              ? colors.primaryContainer
                                              .withValues(alpha: 0.45)
                                              : colors.surface,
                                          borderRadius: BorderRadius.circular(
                                            17,
                                          ),
                                          border: Border.all(
                                            color: isActive || hasDigit
                                                ? colors.primary
                                                : colors.outlineVariant
                                                .withValues(alpha: 0.65),
                                            width: isActive ? 2.0 : 1.3,
                                          ),
                                          boxShadow: isActive
                                              ? [
                                            BoxShadow(
                                              color: colors.primary
                                                  .withValues(
                                                alpha: 0.14,
                                              ),
                                              blurRadius: 14,
                                              offset: const Offset(0, 6),
                                            ),
                                          ]
                                              : null,
                                        ),
                                        alignment: Alignment.center,
                                        child: AnimatedSwitcher(
                                          duration: const Duration(
                                            milliseconds: 160,
                                          ),
                                          switchInCurve: Curves.easeOutBack,
                                          transitionBuilder: (child, anim) =>
                                              ScaleTransition(
                                                scale: anim,
                                                child: FadeTransition(
                                                  opacity: anim,
                                                  child: child,
                                                ),
                                              ),
                                          child: hasDigit
                                              ? Text(
                                            digit,
                                            key: ValueKey(
                                              'd_${index}_$digit',
                                            ),
                                            style: theme
                                                .textTheme
                                                .headlineSmall
                                                ?.copyWith(
                                              fontWeight:
                                              FontWeight.w900,
                                              color: colors.onSurface,
                                            ),
                                          )
                                              : Container(
                                            key: ValueKey('empty_$index'),
                                            width: isActive ? 14 : 6,
                                            height: isActive ? 2.5 : 6,
                                            decoration: BoxDecoration(
                                              color: isActive
                                                  ? colors.primary
                                                  : colors.outlineVariant,
                                              borderRadius:
                                              BorderRadius.circular(
                                                99,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                              Opacity(
                                opacity: 0.0,
                                child: SizedBox(
                                  height: 58,
                                  child: TextField(
                                    controller: _otpController,
                                    focusNode: _focusNode,
                                    keyboardType: TextInputType.number,
                                    autofillHints: const [
                                      AutofillHints.oneTimeCode,
                                    ],
                                    maxLength: 6,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    decoration: const InputDecoration(
                                      counterText: '',
                                      border: InputBorder.none,
                                    ),
                                    onChanged: (value) {
                                      HapticFeedback.selectionClick();
                                      setState(() {});
                                      if (value.length == 6) {
                                        _verify();
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      SoftReveal(
                        delay: 200,
                        child: AppButton(
                          label: context.tr('verify_and_continue'),
                          loading: _loading,
                          onPressed: _verify,
                        ),
                      ),

                      const SizedBox(height: 16),

                      Center(
                        child: authRepository.isStaticDataMode
                            ? Text(
                          context.tr('static_otp_mode'),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        )
                            : TextButton(
                          onPressed: _secondsRemaining > 0 || _resending
                              ? null
                              : _resend,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            shape: const StadiumBorder(),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_resending) ...[
                                SizedBox.square(
                                  dimension: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: colors.primary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(context.tr('sending_otp')),
                              ] else if (_secondsRemaining > 0) ...[
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 15,
                                  color: colors.onSurfaceVariant,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${context.tr('resend_otp')} · 00:${_secondsRemaining.toString().padLeft(2, '0')}',
                                  style: theme.textTheme.labelLarge
                                      ?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ] else ...[
                                Icon(
                                  Icons.refresh_rounded,
                                  size: 16,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  context.tr('resend_otp'),
                                  style: theme.textTheme.labelLarge
                                      ?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(flex: 3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}