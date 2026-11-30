import 'package:flutter/material.dart';
import 'package:planck/constants/constants.dart';
import 'package:planck/generated/l10n.dart';
import 'package:planck/src/models/checkout_model.dart';
import 'package:planck/src/services/pdfGenerator.dart';

// How the order that was just created is paid, with the amounts of the
// server (paymentSplit). It is shown with the context of the navigator, not
// the one of the summary: after other dialogs (the new price) the summary may
// no longer be mounted while the purchase goes on (phone test of step 13,
// 2026-11-29: the order was created and the app went to the orders, but this
// dialog was skipped).
// The order was created: how it is paid. With a card charged, the receipt
// that the server answered (step 14, WI-031). An order whose receipt could
// not be read shows only how it is paid.
Future<void> showCheckoutCreatedDialog(
    BuildContext navigatorContext, CheckoutResponse response,
    {Future<void> Function(CardReceipt receipt, int? orderId)? saveReceipt}) {
  final CardReceipt? receipt = response.receipt;
  if (receipt == null) {
    return showPaymentSplitDialog(navigatorContext, response.paymentSplit!);
  }
  return showDialog<void>(
    context: navigatorContext,
    barrierDismissible: false,
    builder: (context) => _CardReceiptDialog(
        split: response.paymentSplit!,
        receipt: receipt,
        orderId: response.orderId,
        saveReceipt: saveReceipt ??
            (receipt, orderId) async {
              await PdfGenerator()
                  .generateCardReceiptPdf(receipt, orderId: orderId);
            }),
  );
}

enum _SaveState { none, saving, saved, failed }

class _CardReceiptDialog extends StatefulWidget {
  const _CardReceiptDialog(
      {required this.split,
      required this.receipt,
      required this.orderId,
      required this.saveReceipt});

  final PaymentSplit split;
  final CardReceipt receipt;
  final int? orderId;
  final Future<void> Function(CardReceipt receipt, int? orderId) saveReceipt;

  @override
  State<_CardReceiptDialog> createState() => _CardReceiptDialogState();
}

class _CardReceiptDialogState extends State<_CardReceiptDialog> {
  _SaveState _save = _SaveState.none;

  Future<void> _download() async {
    setState(() => _save = _SaveState.saving);
    try {
      await widget.saveReceipt(widget.receipt, widget.orderId);
      if (mounted) setState(() => _save = _SaveState.saved);
    } catch (_) {
      if (mounted) setState(() => _save = _SaveState.failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final CardReceipt receipt = widget.receipt;
    String amount(double value) =>
        '${value.toStringAsFixed(kCoinDecimals)} $kCoin';
    Widget line(String label, String value) => Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text('$label: $value'),
        );

    return AlertDialog(
      title: Text(s.tPaymentApproved),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.orderId != null)
              line(s.lOrderNumber, '${widget.orderId}'),
            if (widget.split.credit > 0)
              line(s.lPaidWithCredit, amount(widget.split.credit)),
            line(s.lChargedToCard, amount(receipt.amount)),
            const Divider(),
            line(s.lCard, '**** ${receipt.cardLast4}'),
            line(s.lAuthorizationCode, receipt.authorizationCode),
            line(s.lReferenceNumber, receipt.referenceNumber),
            line(s.lAuditNumber, receipt.traceNumber),
            line(s.lChargedAt, formatChargedAt(receipt.chargedAt)),
            line(s.lAffiliation, receipt.affiliation),
            line(s.lTerminal, receipt.terminal),
            if (_save == _SaveState.saved)
              Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(s.mReceiptSaved)),
            if (_save == _SaveState.failed)
              Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(s.mReceiptNotSaved,
                      style: const TextStyle(color: kErrorColor))),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: _save == _SaveState.saving ? null : _download,
            child: Text(s.bDownloadReceipt)),
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.bAccept)),
      ],
    );
  }
}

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
