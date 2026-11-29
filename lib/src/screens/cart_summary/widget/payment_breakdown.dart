import 'package:flutter/material.dart';
import 'package:planck/constants/constants.dart';
import 'package:planck/constants/types_constant.dart';
import 'package:planck/generated/l10n.dart';
import 'package:planck/src/screens/cart_summary/cart_summary_controller.dart';

// Under the breakdown of the quote: the credit that the purchase will use and
// what is left to pay, and how (in cash to the deliveryman, or by card).
class PaymentBreakdown extends StatelessWidget {
  const PaymentBreakdown({
    Key? key,
    required this.cartSummaryController,
    required this.typePayment,
  }) : super(key: key);

  final CartSummaryController cartSummaryController;
  final int typePayment;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final double credit = cartSummaryController.creditToUse(typePayment);
    final double remaining = cartSummaryController.remainingToPay(typePayment);
    final String? how = typePayment == TypesPayment.cash
        ? s.lCashToDeliveryman
        : remaining > 0
            ? s.lWithCard
            : null;

    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: kDefaultPadding * 1.25, vertical: kDefaultPadding * 0.5),
      child: Column(
        children: [
          _row(s.lCreditToUse, credit),
          const SizedBox(height: kDefaultPadding * 0.25),
          _row(s.lRemainingToPay, remaining, bold: true),
          if (how != null)
            Align(
              alignment: Alignment.centerRight,
              // The normal text color of the theme: a fixed grey could not be
              // read with the dark theme.
              child: Text(how,
                  style: const TextStyle(fontStyle: FontStyle.italic)),
            ),
        ],
      ),
    );
  }

  Widget _row(String label, double amount, {bool bold = false}) {
    final TextStyle? style =
        bold ? const TextStyle(fontWeight: FontWeight.bold) : null;
    return Row(
      children: [
        // The label wraps instead of overflowing with a large system font.
        Expanded(child: Text(label, style: style)),
        const SizedBox(width: kDefaultPadding * 0.5),
        Text('${amount.toStringAsFixed(kCoinDecimals)} $kCoin', style: style),
      ],
    );
  }
}
