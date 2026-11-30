// import 'dart:async';
//
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../app/localization/localization_extension.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../../core/widgets/app_button.dart';
//
// class CategoryScreen extends StatefulWidget {
//   const CategoryScreen({super.key, this.requireAadhaar = true});
//
//   final bool requireAadhaar;
//
//   @override
//   State<CategoryScreen> createState() => _CategoryScreenState();
// }
//
// class _CategoryScreenState extends State<CategoryScreen> {
//   String? _category;
//   bool _aadhaarVerified = false;
//
//   @override
//   Widget build(BuildContext context) {
//     final categories = ['category_general', 'category_divyang', 'category_service'];
//     return Scaffold(
//       appBar: AppBar(title: Text(context.tr('choose_category'))),
//       body: ListView(
//         padding: const EdgeInsets.all(20),
//         children: [
//           Text(context.tr('category_title'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
//           const SizedBox(height: 8),
//           Text(context.tr('category_text')),
//           const SizedBox(height: 16),
//            RadioGroup<String>(
//              groupValue: _category,
//              onChanged: (value) => setState(() => _category = value),
//              child: Column(
//                children: categories.map((key) => Card(
//                  child: RadioListTile<String>(
//                    value: key,
//                    title: Text(context.tr(key)),
//                    secondary: Icon(key == 'category_divyang' ? Icons.accessible : key == 'category_service' ? Icons.badge_outlined : Icons.person_outline),
//                  ),
//                )).toList(),
//              ),
//            ),
//           const SizedBox(height: 12),
//           Card(
//             child: SwitchListTile(
//               value: _aadhaarVerified,
//               onChanged: _category == null ? null : (value) => setState(() => _aadhaarVerified = value),
//               secondary: const Icon(Icons.verified_user_outlined),
//               title: Text(context.tr('aadhaar_verification')),
//               subtitle: Text(context.tr('aadhaar_required_21')),
//             ),
//           ),
//           const SizedBox(height: 20),
//           AppButton(
//             label: context.tr('continue_to_payment'),
//             onPressed: _category == null
//                 ? null
//                 : () {
//                     if (!_aadhaarVerified) {
//                       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('aadhaar_verify_prompt'))));
//                       return;
//                     }
//                     context.push('/payment');
//                   },
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class PaymentScreen extends StatefulWidget {
//   const PaymentScreen({super.key});
//
//   @override
//   State<PaymentScreen> createState() => _PaymentScreenState();
// }
//
// class _PaymentScreenState extends State<PaymentScreen> {
//   bool _loading = false;
//
//   Future<void> _pay() async {
//     setState(() => _loading = true);
//     await Future<void>.delayed(const Duration(milliseconds: 900));
//     if (mounted) context.go('/payment-success');
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text(context.tr('payment'))),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Row(children: [
//                   const CircleAvatar(backgroundColor: AppColors.primary, foregroundColor: Colors.white, child: Icon(Icons.account_balance_wallet_outlined)),
//                   const SizedBox(width: 14),
//                   Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(context.tr('registration_fee'), style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 4), Text(context.tr('secure_payment'))])),
//                 ]),
//               ),
//             ),
//             const Spacer(),
//             AppButton(label: context.tr('pay_now'), loading: _loading, onPressed: _pay),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class PaymentSuccessScreen extends StatelessWidget {
//   const PaymentSuccessScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(28),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const CircleAvatar(radius: 54, backgroundColor: Color(0xFFE4F4E7), child: Icon(Icons.check_rounded, size: 64, color: AppColors.success)),
//               const SizedBox(height: 24),
//               Text(context.tr('payment_successful'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
//               const SizedBox(height: 10),
//               Text(context.tr('payment_success_text'), textAlign: TextAlign.center),
//               const SizedBox(height: 28),
//               AppButton(label: context.tr('view_profile'), onPressed: () => context.go('/profile-success')),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class SuccessfulProfileScreen extends StatelessWidget {
//   const SuccessfulProfileScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text(context.tr('registered_profile'))),
//       body: ListView(padding: const EdgeInsets.all(20), children: [
//         Card(child: Padding(padding: const EdgeInsets.all(24), child: Column(children: [
//           CircleAvatar(radius: 48, backgroundColor: AppColors.primary.withValues(alpha: 0.12), child: const Icon(Icons.person_rounded, size: 54, color: AppColors.primary)),
//           const SizedBox(height: 14),
//           Text(context.tr('registration_complete'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
//           const SizedBox(height: 8),
//           Chip(avatar: const Icon(Icons.verified, size: 18, color: AppColors.success), label: Text(context.tr('payment_verified'))),
//         ]))),
//         const SizedBox(height: 14),
//         Card(child: ListTile(leading: const Icon(Icons.family_restroom), title: Text(context.tr('khati')), subtitle: Text(context.tr('hindu')))),
//         Card(child: ListTile(leading: const Icon(Icons.verified_user_outlined), title: Text(context.tr('aadhaar_verified_status')), trailing: const Icon(Icons.check_circle, color: AppColors.success))),
//         const SizedBox(height: 16),
//         AppButton(label: context.tr('go_to_app'), onPressed: () => context.go('/home')),
//       ]),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/registration_repository.dart';
import '../../../app/localization/localization_extension.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/constants/family_categories.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/domain/profile_models.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key, this.requireAadhaar = true});

  final bool requireAadhaar;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  String? _category;
  bool _aadhaarVerified = false;

  final _categories = FamilyCategories.all
      .map(
        (code) => {
          'key': code,
          'icon': code == FamilyCategories.e
              ? Icons.accessible_rounded
              : code == FamilyCategories.a
              ? Icons.workspace_premium_rounded
              : Icons.family_restroom_rounded,
        },
      )
      .toList();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('choose_category'))),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Text(
                    context.tr('category_title'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr('category_text'),
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Category cards
                  ..._categories.map((item) {
                    final key = item['key'] as String;
                    final icon = item['icon'] as IconData;
                    final selected = _category == key;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Material(
                        color: selected
                            ? scheme.primaryContainer.withValues(alpha: 0.55)
                            : scheme.surface,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => setState(() => _category = key),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      (selected
                                              ? scheme.primary
                                              : scheme.shadow)
                                          .withValues(
                                            alpha: selected ? .14 : .06,
                                          ),
                                  blurRadius: selected ? 24 : 16,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? scheme.primary.withValues(alpha: 0.15)
                                        : scheme.surfaceContainerHighest
                                              .withValues(alpha: 0.6),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    icon,
                                    color: selected
                                        ? scheme.primary
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '$key – ${FamilyCategories.labels[key]}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                          color: selected
                                              ? scheme.onPrimaryContainer
                                              : scheme.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        FamilyCategories.descriptions[key]!,
                                        style: TextStyle(
                                          fontSize: 12,
                                          height: 1.35,
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (selected)
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: scheme.primary,
                                  )
                                else
                                  Icon(
                                    Icons.circle_outlined,
                                    color: scheme.outlineVariant,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 20),

                  // Aadhaar verification card
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          scheme.primaryContainer,
                          scheme.secondaryContainer.withValues(alpha: .70),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: scheme.primary.withValues(alpha: .12),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      value: _aadhaarVerified,
                      onChanged: _category == null
                          ? null
                          : (value) => setState(() => _aadhaarVerified = value),
                      secondary: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.verified_user_outlined,
                          color: scheme.primary,
                        ),
                      ),
                      title: Text(
                        context.tr('aadhaar_verification'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        context.tr('aadhaar_required_21'),
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      activeThumbColor: scheme.primary,
                    ),
                  ),
                ],
              ),
            ),

            // Bottom button
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: scheme.surface,
                border: Border(top: BorderSide(color: scheme.outlineVariant)),
              ),
              child: AppButton(
                label: context.tr('continue_to_payment'),
                onPressed: _category == null
                    ? null
                    : () {
                        if (!_aadhaarVerified) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                context.tr('aadhaar_verify_prompt'),
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          return;
                        }
                        context.push('/payment');
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Payment Screen
// ─────────────────────────────────────────────────────────────
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _loading = false;

  Future<void> _pay() async {
    setState(() => _loading = true);
    try {
      // API: POST /payments in API mode; static implementation performs no network call.
      await context.read<RegistrationRepository>().createPayment(
        amount: 0,
        currency: 'INR',
      );
      if (mounted) context.go('/payment-success');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('payment'))),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Fee card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.primary.withValues(alpha: .10),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 32,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.tr('registration_fee'),
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr('secure_payment'),
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Info rows
              _infoRow(
                context,
                Icons.lock_outline_rounded,
                context.tr('secure_payment'),
              ),
              const SizedBox(height: 12),
              _infoRow(
                context,
                Icons.verified_user_outlined,
                context.tr('aadhaar_verified_status'),
              ),

              const Spacer(),

              AppButton(
                label: context.tr('pay_now'),
                loading: _loading,
                onPressed: _pay,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(BuildContext context, IconData icon, String text) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: scheme.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Payment Success
// ─────────────────────────────────────────────────────────────
class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 38,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                context.tr('payment_successful'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                context.tr('payment_success_text'),
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant, height: 1.45),
              ),
              const SizedBox(height: 36),
              AppButton(
                label: context.tr('view_profile'),
                onPressed: () => context.go('/profile-success'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Successful Profile
// ─────────────────────────────────────────────────────────────
class SuccessfulProfileScreen extends StatefulWidget {
  const SuccessfulProfileScreen({super.key});

  @override
  State<SuccessfulProfileScreen> createState() =>
      _SuccessfulProfileScreenState();
}

class _SuccessfulProfileScreenState extends State<SuccessfulProfileScreen> {
  late final Future<ProfileModel> _profile;

  @override
  void initState() {
    super.initState();
    _profile = context.read<ProfileRepository>().getProfile();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('registered_profile'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Profile header card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: .10),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 42,
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(
                      Icons.person_rounded,
                      size: 48,
                      color: scheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  context.tr('registration_complete'),
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified, size: 18, color: scheme.primary),
                      const SizedBox(width: 6),
                      Text(
                        context.tr('payment_verified'),
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Info cards
          _infoCard(
            context,
            icon: Icons.family_restroom_rounded,
            title: context.tr('khati'),
            subtitle: context.tr('hindu'),
          ),
          const SizedBox(height: 12),
          _infoCard(
            context,
            icon: Icons.verified_user_outlined,
            title: context.tr('aadhaar_verified_status'),
            trailing: Icon(Icons.check_circle_rounded, color: scheme.primary),
          ),
          const SizedBox(height: 12),
          FutureBuilder<ProfileModel>(
            future: _profile,
            builder: (context, snapshot) => _infoCard(
              context,
              icon: Icons.badge_outlined,
              title: context.tr('registration_code'),
              subtitle:
                  snapshot.data?.registrationCode ??
                  (snapshot.hasError
                      ? context.tr('registration_pending')
                      : snapshot.data?.id ?? context.tr('loading')),
            ),
          ),

          const SizedBox(height: 28),

          AppButton(
            label: context.tr('go_to_app'),
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: scheme.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
