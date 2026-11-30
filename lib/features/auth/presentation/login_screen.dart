import 'package:flutter/material.dart';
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

  Future<void> _continue() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);
    try {
      await context.read<AuthRepository>().sendOtp(_phone.text.trim());
      if (mounted) {
        context.push(
          '/otp?mobile=${Uri.encodeQueryComponent(_phone.text.trim())}',
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to send OTP. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final width = (MediaQuery.sizeOf(context).width - 48)
        .clamp(0.0, 520.0)
        .toDouble();

    return Scaffold(
      body: AuraBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
            child: Center(
              child: SizedBox(
                width: width,
                child: Form(
                  key: _formKey,
                  child: SoftReveal(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                colors.primaryContainer,
                                colors.secondaryContainer,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: colors.primary.withValues(alpha: .14),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.favorite_rounded,
                            color: colors.primary,
                            size: 26,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          context.tr('welcome_back'),
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: -.7,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.tr('signin_mobile'),
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 30),
                        AppTextField(
                          controller: _phone,
                          label: context.tr('mobile_number'),
                          hint: context.tr('mobile_hint'),
                          keyboardType: TextInputType.phone,
                          prefix: const Icon(Icons.phone_outlined),
                          validator: (value) =>
                              value == null || value.trim().length < 10
                              ? context.tr('mobile_error')
                              : null,
                        ),
                        const SizedBox(height: 18),
                        AppButton(
                          label: context.tr('send_otp'),
                          loading: _loading,
                          onPressed: _continue,
                        ),
                        const SizedBox(height: 18),
                        Center(
                          child: Text(
                            context.tr('terms_accept_login'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.onSurfaceVariant,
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
      ),
    );
  }
}
