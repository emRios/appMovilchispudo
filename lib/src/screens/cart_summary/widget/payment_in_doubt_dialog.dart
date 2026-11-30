import 'package:flutter/material.dart';
import 'package:planck/generated/l10n.dart';

// Payment in doubt (6010): it is not known whether the card was charged. An
// administrator reviews it; the app never offers to pay it again (decided
// 2026-11-29). Shown with the context of the navigator, like
// showPaymentSplitDialog: the summary may no longer be mounted after the
// wait.
Future<void> showPaymentInDoubtDialog(
    BuildContext navigatorContext, int? orderId) async {
  final s = S.of(navigatorContext);
  await showDialog<void>(
    context: navigatorContext,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text(s.tPaymentInDoubt),
      content: Text(orderId == null
          ? s.mPaymentInDoubtNoOrder
          : s.mPaymentInDoubt(orderId)),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.bAccept)),
      ],
    ),
  );
}
