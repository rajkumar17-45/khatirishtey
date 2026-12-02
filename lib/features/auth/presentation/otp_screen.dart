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

class _OtpScreenState extends State<OtpScreen> {
  final _otp = TextEditingController();
  bool _loading = false;
  bool _resending = false;
  bool _resent = false;

  @override
  void dispose() {
    _otp.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_otp.text.trim().length != 6) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr('otp_error'))));
      return;
    }
    setState(() => _loading = true);
    try {
      await context.read<AuthRepository>().verifyOtp(
        widget.mobile,
        _otp.text.trim(),
      );
      if (mounted) context.go('/home');
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr('otp_verify_failed'))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    if (_resending || _resent) return;
    if (context.read<AuthRepository>().isStaticDataMode) return;
    setState(() => _resending = true);
    try {
      await context.read<AuthRepository>().sendOtp(widget.mobile);
      if (!mounted) return;
      setState(() => _resent = true);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr('otp_resent'))));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr('send_otp_failed'))));
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final authRepository = context.watch<AuthRepository>();
    return Scaffold(
      body: AuraBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                const Spacer(),
                SoftReveal(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [scheme.primary, scheme.primaryContainer],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.message_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                SoftReveal(
                  delay: 80,
                  child: Text(
                    context.tr('verify_otp'),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  authRepository.isStaticDataMode
                      ? context.tr(
                          'static_otp_notice',
                          params: {'otp': authRepository.developmentOtp ?? ''},
                        )
                      : '${context.tr('otp_sent_to')} +91 ${widget.mobile}',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 28),
                TextField(
                  controller: _otp,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(
                    fontSize: 24,
                    letterSpacing: 10,
                    fontWeight: FontWeight.w800,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: '• • • • • •',
                  ),
                ),
                const SizedBox(height: 18),
                AppButton(
                  label: context.tr('verify_and_continue'),
                  loading: _loading,
                  onPressed: _verify,
                ),
                const SizedBox(height: 14),
                Center(
                  child: TextButton(
                    onPressed:
                        authRepository.isStaticDataMode || _resent || _resending
                        ? null
                        : _resend,
                    child: Text(
                      authRepository.isStaticDataMode
                          ? context.tr('static_otp_mode')
                          : _resending
                          ? context.tr('sending_otp')
                          : _resent
                          ? context.tr('otp_sent')
                          : context.tr('resend_otp'),
                    ),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
