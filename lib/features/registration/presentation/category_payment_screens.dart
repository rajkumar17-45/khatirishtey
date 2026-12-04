// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';
//
// import '../../../app/config/app_config.dart';
// import '../data/registration_repository.dart';
// import '../../../app/localization/localization_extension.dart';
// import '../../../core/widgets/app_button.dart';
// import '../../../core/constants/family_categories.dart';
//
// class CategoryScreen extends StatefulWidget {
//   const CategoryScreen({
//     super.key,
//     this.requireAadhaar = true,
//     this.categoryConfiguration = FamilyCategories.unconfigured,
//   });
//
//   final bool requireAadhaar;
//   final FamilyCategoryConfiguration categoryConfiguration;
//
//   @override
//   State<CategoryScreen> createState() => _CategoryScreenState();
// }
//
// class _CategoryScreenState extends State<CategoryScreen> {
//   String? _category;
//
//   final _categories = FamilyCategories.all
//       .map(
//         (code) => {
//           'key': code,
//           'icon': code == FamilyCategories.e
//               ? Icons.accessible_rounded
//               : code == FamilyCategories.a
//               ? Icons.workspace_premium_rounded
//               : Icons.family_restroom_rounded,
//         },
//       )
//       .toList();
//
//   @override
//   Widget build(BuildContext context) {
//     final scheme = Theme.of(context).colorScheme;
//
//     return Scaffold(
//       appBar: AppBar(title: Text(context.tr('choose_category'))),
//       body: SafeArea(
//         child: Column(
//           children: [
//             Expanded(
//               child: ListView(
//                 padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
//                 children: [
//                   Text(
//                     context.tr('category_title'),
//                     style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//                       fontWeight: FontWeight.w800,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     context.tr('category_text'),
//                     style: TextStyle(
//                       color: scheme.onSurfaceVariant,
//                       height: 1.4,
//                     ),
//                   ),
//                   const SizedBox(height: 24),
//
//                   // Category cards
//                   ..._categories.map((item) {
//                     final key = item['key'] as String;
//                     final icon = item['icon'] as IconData;
//                     final selected = _category == key;
//
//                     return Padding(
//                       padding: const EdgeInsets.only(bottom: 12),
//                       child: Material(
//                         color: selected
//                             ? scheme.primaryContainer.withValues(alpha: 0.55)
//                             : scheme.surface,
//                         borderRadius: BorderRadius.circular(18),
//                         child: InkWell(
//                           borderRadius: BorderRadius.circular(18),
//                           onTap: () => setState(() => _category = key),
//                           child: Container(
//                             padding: const EdgeInsets.all(16),
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(22),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color:
//                                       (selected
//                                               ? scheme.primary
//                                               : scheme.shadow)
//                                           .withValues(
//                                             alpha: selected ? .14 : .06,
//                                           ),
//                                   blurRadius: selected ? 24 : 16,
//                                   offset: const Offset(0, 8),
//                                 ),
//                               ],
//                             ),
//                             child: Row(
//                               children: [
//                                 Container(
//                                   width: 48,
//                                   height: 48,
//                                   decoration: BoxDecoration(
//                                     color: selected
//                                         ? scheme.primary.withValues(alpha: 0.15)
//                                         : scheme.surfaceContainerHighest
//                                               .withValues(alpha: 0.6),
//                                     borderRadius: BorderRadius.circular(14),
//                                   ),
//                                   child: Icon(
//                                     icon,
//                                     color: selected
//                                         ? scheme.primary
//                                         : scheme.onSurfaceVariant,
//                                   ),
//                                 ),
//                                 const SizedBox(width: 14),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         '$key – ${FamilyCategories.labels[key]}',
//                                         style: TextStyle(
//                                           fontWeight: FontWeight.w800,
//                                           fontSize: 15,
//                                           color: selected
//                                               ? scheme.onPrimaryContainer
//                                               : scheme.onSurface,
//                                         ),
//                                       ),
//                                       const SizedBox(height: 4),
//                                       Text(
//                                         widget.categoryConfiguration
//                                                 .criteriaFor(key) ??
//                                             context.tr(
//                                               'category_criteria_unconfigured',
//                                             ),
//                                         style: TextStyle(
//                                           fontSize: 12,
//                                           height: 1.35,
//                                           color: scheme.onSurfaceVariant,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 if (selected)
//                                   Icon(
//                                     Icons.check_circle_rounded,
//                                     color: scheme.primary,
//                                   )
//                                 else
//                                   Icon(
//                                     Icons.circle_outlined,
//                                     color: scheme.outlineVariant,
//                                   ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                     );
//                   }),
//
//                   const SizedBox(height: 20),
//
//                   // A local control cannot verify Aadhaar. Keep the gate
//                   // closed until a real verification integration is present.
//                   Container(
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                         colors: [
//                           scheme.primaryContainer,
//                           scheme.secondaryContainer.withValues(alpha: .70),
//                         ],
//                       ),
//                       borderRadius: BorderRadius.circular(26),
//                       boxShadow: [
//                         BoxShadow(
//                           color: scheme.primary.withValues(alpha: .12),
//                           blurRadius: 28,
//                           offset: const Offset(0, 12),
//                         ),
//                       ],
//                     ),
//                     padding: const EdgeInsets.all(16),
//                     child: Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.all(10),
//                           decoration: BoxDecoration(
//                             color: scheme.primaryContainer.withValues(
//                               alpha: 0.5,
//                             ),
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: Icon(
//                             Icons.verified_user_outlined,
//                             color: scheme.primary,
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 context.tr('aadhaar_verification'),
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.w700,
//                                 ),
//                               ),
//                               const SizedBox(height: 4),
//                               Text(
//                                 context.tr('aadhaar_integration_unavailable'),
//                                 style: TextStyle(
//                                   fontSize: 13,
//                                   color: scheme.onSurfaceVariant,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             // Bottom button
//             Container(
//               padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
//               decoration: BoxDecoration(
//                 color: scheme.surface,
//                 border: Border(top: BorderSide(color: scheme.outlineVariant)),
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(
//                     context.tr('registration_setup_pending'),
//                     textAlign: TextAlign.center,
//                     style: TextStyle(color: scheme.onSurfaceVariant),
//                   ),
//                   const SizedBox(height: 10),
//                   AppButton(
//                     label: context.tr('continue_to_payment'),
//                     onPressed: null,
//                   ),
//                   TextButton.icon(
//                     onPressed: () => context.go('/registration'),
//                     icon: const Icon(Icons.edit_outlined),
//                     label: Text(context.tr('return_to_registration')),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// // ─────────────────────────────────────────────────────────────
// // Payment Screen
// // ─────────────────────────────────────────────────────────────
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
//   bool get _paymentAvailable =>
//       AppConfig.apiBaseUrl.trim().isNotEmpty &&
//       AppConfig.registrationFeePaise > 0 &&
//       AppConfig.aadhaarVerificationAvailable &&
//       AppConfig.paymentIntegrationAvailable &&
//       !AppConfig.useStaticData;
//
//   Future<void> _pay() async {
//     if (!AppConfig.aadhaarVerificationAvailable) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(context.tr('aadhaar_integration_unavailable'))),
//       );
//       return;
//     }
//     if (!_paymentAvailable) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(context.tr('payment_integration_unavailable'))),
//       );
//       return;
//     }
//     setState(() => _loading = true);
//     try {
//       final payment = await context
//           .read<RegistrationRepository>()
//           .createPayment(
//             amount: AppConfig.registrationFeePaise,
//             currency: 'INR',
//           );
//       if (payment['status']?.toString().toLowerCase() != 'paid') {
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text(context.tr('payment_not_confirmed'))),
//           );
//         }
//         return;
//       }
//       if (mounted) context.go('/payment-success', extra: true);
//     } catch (_) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(context.tr('payment_not_confirmed'))),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _loading = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final scheme = Theme.of(context).colorScheme;
//
//     return Scaffold(
//       appBar: AppBar(title: Text(context.tr('payment'))),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             children: [
//               // Fee card
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(22),
//                 decoration: BoxDecoration(
//                   color: scheme.surface,
//                   borderRadius: BorderRadius.circular(28),
//                   boxShadow: [
//                     BoxShadow(
//                       color: scheme.primary.withValues(alpha: .10),
//                       blurRadius: 28,
//                       offset: const Offset(0, 12),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(14),
//                       decoration: BoxDecoration(
//                         color: scheme.primaryContainer,
//                         borderRadius: BorderRadius.circular(16),
//                       ),
//                       child: Icon(
//                         Icons.account_balance_wallet_outlined,
//                         size: 32,
//                         color: scheme.primary,
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     Text(
//                       context.tr('registration_fee'),
//                       style: TextStyle(
//                         color: scheme.onSurface,
//                         fontWeight: FontWeight.w800,
//                         fontSize: 18,
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       context.tr('payment_integration_unavailable'),
//                       style: TextStyle(
//                         color: scheme.onSurfaceVariant,
//                         fontSize: 14,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 28),
//
//               // Info rows
//               _infoRow(
//                 context,
//                 Icons.lock_outline_rounded,
//                 context.tr('payment_integration_unavailable'),
//               ),
//               const SizedBox(height: 12),
//               _infoRow(
//                 context,
//                 Icons.verified_user_outlined,
//                 context.tr('aadhaar_integration_unavailable'),
//               ),
//
//               const Spacer(),
//
//               AppButton(
//                 label: context.tr('pay_now'),
//                 loading: _loading,
//                 onPressed: _paymentAvailable ? _pay : null,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _infoRow(BuildContext context, IconData icon, String text) {
//     final scheme = Theme.of(context).colorScheme;
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//       decoration: BoxDecoration(
//         color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
//         borderRadius: BorderRadius.circular(14),
//       ),
//       child: Row(
//         children: [
//           Icon(icon, color: scheme.primary, size: 22),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               text,
//               style: const TextStyle(fontWeight: FontWeight.w600),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // ─────────────────────────────────────────────────────────────
// // Payment Success
// // ─────────────────────────────────────────────────────────────
// class PaymentSuccessScreen extends StatelessWidget {
//   const PaymentSuccessScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final scheme = Theme.of(context).colorScheme;
//
//     return Scaffold(
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(28),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 width: 72,
//                 height: 72,
//                 decoration: BoxDecoration(
//                   color: scheme.primaryContainer.withValues(alpha: 0.5),
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(
//                   Icons.check_rounded,
//                   size: 38,
//                   color: scheme.primary,
//                 ),
//               ),
//               const SizedBox(height: 28),
//               Text(
//                 context.tr('payment_successful'),
//                 textAlign: TextAlign.center,
//                 style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//                   fontWeight: FontWeight.w900,
//                 ),
//               ),
//               const SizedBox(height: 12),
//               Text(
//                 context.tr('payment_success_text'),
//                 textAlign: TextAlign.center,
//                 style: TextStyle(color: scheme.onSurfaceVariant, height: 1.45),
//               ),
//               const SizedBox(height: 12),
//               Text(
//                 context.tr('payment_confirmed_profile_pending'),
//                 textAlign: TextAlign.center,
//                 style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4),
//               ),
//               const SizedBox(height: 36),
//               AppButton(
//                 label: context.tr('go_to_app'),
//                 onPressed: () => context.go('/home'),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// // Kept as a route target for compatibility with older navigation links.
// // Registration success is shown only after a confirmed backend response.
// class SuccessfulProfileScreen extends StatelessWidget {
//   const SuccessfulProfileScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) => Scaffold(
//     appBar: AppBar(title: Text(context.tr('registration_status'))),
//     body: Padding(
//       padding: const EdgeInsets.all(24),
//       child: Column(
//         children: [
//           Expanded(
//             child: Center(
//               child: Text(
//                 context.tr('registration_status_pending'),
//                 textAlign: TextAlign.center,
//                 style: Theme.of(context).textTheme.bodyLarge,
//               ),
//             ),
//           ),
//           AppButton(
//             label: context.tr('back_to_profile'),
//             onPressed: () => context.go('/registration'),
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

import '../../../app/config/app_config.dart';
import '../../../app/localization/localization_extension.dart';
import '../../../core/constants/family_categories.dart';
import '../../../core/widgets/app_button.dart';
import '../data/registration_repository.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({
    super.key,
    this.requireAadhaar = true,
    this.categoryConfiguration = FamilyCategories.unconfigured,
  });

  final bool requireAadhaar;
  final FamilyCategoryConfiguration categoryConfiguration;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  String? _category;

  final List<({String key, IconData icon})> _categories = FamilyCategories.all
      .map(
        (code) => (
    key: code,
    icon: code == FamilyCategories.e
        ? Icons.accessible_rounded
        : code == FamilyCategories.a
        ? Icons.workspace_premium_rounded
        : Icons.family_restroom_rounded,
    ),
  )
      .toList();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: colors.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          context.tr('choose_category'),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 28),
                children: [
                  // Editorial Header
                  Text(
                    context.tr('category_title'),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.8,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr('category_text'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Tactile Category Selection Cards
                  ..._categories.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    final key = item.key;
                    final selected = _category == key;

                    return TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: Duration(milliseconds: 320 + (index * 70)),
                      curve: Curves.easeOutCubic,
                      builder: (context, t, child) {
                        return Opacity(
                          opacity: t,
                          child: Transform.translate(
                            offset: Offset(0, 14 * (1 - t)),
                            child: child,
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _CategoryTileCard(
                          code: key,
                          label: FamilyCategories.labels[key] ?? key,
                          criteria:
                          widget.categoryConfiguration.criteriaFor(key) ??
                              context.tr('category_criteria_unconfigured'),
                          icon: item.icon,
                          selected: selected,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _category = key);
                          },
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 16),

                  // Identity Verification Status Callout
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: colors.tertiaryContainer.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: colors.tertiary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: colors.tertiary.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            Icons.verified_user_outlined,
                            color: colors.tertiary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.tr('aadhaar_verification'),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                context.tr('aadhaar_integration_unavailable'),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  height: 1.4,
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
            ),

            // Frosted Bottom Action Dock
            ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 14),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLowest.withValues(alpha: 0.92),
                    border: Border(
                      top: BorderSide(
                        color: colors.outlineVariant.withValues(alpha: 0.4),
                        width: 0.6,
                      ),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.tr('registration_setup_pending'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      AppButton(
                        label: context.tr('continue_to_payment'),
                        onPressed: null,
                      ),
                      const SizedBox(height: 4),
                      TextButton.icon(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          context.go('/registration');
                        },
                        icon: const Icon(Icons.edit_outlined, size: 17),
                        label: Text(
                          context.tr('return_to_registration'),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTileCard extends StatefulWidget {
  const _CategoryTileCard({
    required this.code,
    required this.label,
    required this.criteria,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final String label;
  final String criteria;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_CategoryTileCard> createState() => _CategoryTileCardState();
}

class _CategoryTileCardState extends State<_CategoryTileCard> {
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
        scale: _pressed ? 0.975 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.selected
                ? colors.primaryContainer.withValues(alpha: 0.65)
                : colors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: widget.selected
                  ? colors.primary
                  : colors.outlineVariant.withValues(alpha: 0.55),
              width: widget.selected ? 1.6 : 1.0,
            ),
            boxShadow: widget.selected
                ? [
              BoxShadow(
                color: colors.primary.withValues(alpha: 0.12),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ]
                : null,
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: widget.selected
                      ? colors.primary
                      : colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  widget.icon,
                  size: 22,
                  color: widget.selected
                      ? colors.onPrimary
                      : colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: widget.selected
                                ? colors.primary.withValues(alpha: 0.16)
                                : colors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            widget.code,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: widget.selected
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: widget.selected
                                  ? colors.onPrimaryContainer
                                  : colors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      widget.criteria,
                      style: theme.textTheme.bodySmall?.copyWith(
                        height: 1.38,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                widget.selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 22,
                color: widget.selected
                    ? colors.primary
                    : colors.outlineVariant,
              ),
            ],
          ),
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

  bool get _paymentAvailable =>
      AppConfig.apiBaseUrl.trim().isNotEmpty &&
          AppConfig.registrationFeePaise > 0 &&
          AppConfig.aadhaarVerificationAvailable &&
          AppConfig.paymentIntegrationAvailable &&
          !AppConfig.useStaticData;

  Future<void> _pay() async {
    if (!AppConfig.aadhaarVerificationAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('aadhaar_integration_unavailable'))),
      );
      return;
    }
    if (!_paymentAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('payment_integration_unavailable'))),
      );
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() => _loading = true);
    try {
      final payment = await context
          .read<RegistrationRepository>()
          .createPayment(
        amount: AppConfig.registrationFeePaise,
        currency: 'INR',
      );
      if (payment['status']?.toString().toLowerCase() != 'paid') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.tr('payment_not_confirmed'))),
          );
        }
        return;
      }
      if (mounted) context.go('/payment-success', extra: true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('payment_not_confirmed'))),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: colors.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          context.tr('payment'),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
          child: Column(
            children: [
              // Editorial Fee Summary Stage
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colors.primary,
                      Color.lerp(colors.primary, colors.tertiary, 0.28) ??
                          colors.primary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withValues(alpha: 0.24),
                      blurRadius: 26,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: colors.onPrimary.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 28,
                        color: colors.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.tr('registration_fee'),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colors.onPrimary,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr('payment_integration_unavailable'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onPrimary.withValues(alpha: 0.85),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Security & Verification Status Rows
              _statusRow(
                context,
                Icons.lock_outline_rounded,
                context.tr('payment_integration_unavailable'),
              ),
              const SizedBox(height: 12),
              _statusRow(
                context,
                Icons.verified_user_outlined,
                context.tr('aadhaar_integration_unavailable'),
              ),

              const Spacer(),

              AppButton(
                label: context.tr('pay_now'),
                loading: _loading,
                onPressed: _paymentAvailable ? _pay : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusRow(BuildContext context, IconData icon, String text) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: colors.primary, size: 19),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.6, end: 1.0),
                duration: const Duration(milliseconds: 550),
                curve: Curves.easeOutBack,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.primary.withValues(alpha: 0.35),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 42,
                    color: colors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                context.tr('payment_successful'),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                context.tr('payment_success_text'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                context.tr('payment_confirmed_profile_pending'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 36),
              AppButton(
                label: context.tr('go_to_app'),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  context.go('/home');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Kept as a route target for compatibility with older navigation links.
// Registration success is shown only after a confirmed backend response.
class SuccessfulProfileScreen extends StatelessWidget {
  const SuccessfulProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: colors.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          context.tr('registration_status'),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer.withValues(alpha: 0.6),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.hourglass_top_rounded,
                          size: 32,
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        context.tr('registration_status_pending'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AppButton(
                label: context.tr('back_to_profile'),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  context.go('/registration');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}