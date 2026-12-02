import 'package:flutter/material.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/widgets/app_state_widgets.dart';
import '../../../core/widgets/premium_ui.dart';

class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('payment_history'))),
      body: PremiumPage(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EditorialHeader(
              eyebrow: context.tr('billing'),
              title: context.tr('payment_history'),
              subtitle: context.tr('payment_history_subtitle'),
            ),
            Expanded(
              child: AppEmptyState(
                icon: Icons.receipt_long_outlined,
                title: context.tr('payment_history_pending_title'),
                message: context.tr('payment_history_pending_body'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
