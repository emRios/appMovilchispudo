import 'package:flutter/material.dart';
import 'package:planck/constants/constants.dart';
import 'package:planck/generated/l10n.dart';
import 'package:planck/src/models/checkout_model.dart';

// How the order that was just created is paid, with the amounts of the
// server (paymentSplit). It is shown with the context of the navigator, not
// the one of the summary: after other dialogs (the new price) the summary may
// no longer be mounted while the purchase goes on (phone test of step 13,
// 2026-11-29: the order was created and the app went to the orders, but this
// dialog was skipped).
Future<void> showPaymentSplitDialog(
    BuildContext navigatorContext, PaymentSplit split) async {
  final s = S.of(navigatorContext);
  String amount(double value) =>
      '${value.toStringAsFixed(kCoinDecimals)} $kCoin';
  await showDialog<void>(
    context: navigatorContext,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text(s.tOrderCreated),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (split.credit > 0)
            Text('${s.lPaidWithCredit}: ${amount(split.credit)}'),
          if (split.card > 0) Text('${s.lChargedToCard}: ${amount(split.card)}'),
          if (split.cash > 0)
            Text('${s.lPayCashOnDelivery}: ${amount(split.cash)}'),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.bAccept)),
      ],
    ),
  );
}
