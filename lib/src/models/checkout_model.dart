import 'package:planck/constants/code_error_constant.dart';
import 'package:planck/src/models/quote_model.dart';

double _toDouble(dynamic value) =>
    value is num ? value.toDouble() : double.parse(value.toString());

// How the total of an order created by POST client/market/checkout is paid:
// with the client credit, charged to the card, or collected in cash by the
// deliveryman.
class PaymentSplit {
  PaymentSplit({required this.credit, required this.card, required this.cash});

  double credit;
  double card;
  double cash;

  factory PaymentSplit.fromJson(Map<String, dynamic> json) => PaymentSplit(
        credit: _toDouble(json["credit"]),
        card: _toDouble(json["card"]),
        cash: _toDouble(json["cash"]),
      );
}

// Answer of POST client/market/checkout (contract of step 11 of the server,
// ../appServerchispudo/docs/Chispudo_Contrato_Compra_Nueva_Paso11.md).
class CheckoutResponse {
  CheckoutResponse(
      {this.orderId,
      this.paymentSplit,
      this.quote,
      this.codeError = CodeError.none,
      this.noAnswer = false,
      List<int>? productIds})
      : productIds = productIds ?? [];

  // Id of the order created (201).
  int? orderId;

  // How the order is paid (201).
  PaymentSplit? paymentSplit;

  // Breakdown of the order (201), or the new one when the price changed
  // (6003).
  QuoteModel? quote;

  int codeError;

  // The request got no readable answer (time out, no network, or a body that
  // cannot be read): the order may or may not have been created. Repeating it
  // with the same purchase key returns the same order and takes nothing twice.
  bool noAnswer;

  // Products that cannot be sold (6004).
  List<int> productIds;

  bool get isCreated => orderId != null && paymentSplit != null;

  // Null when the value is not a well formed 201 answer.
  static CheckoutResponse? tryParseCreated(dynamic json) {
    if (json is! Map<String, dynamic>) return null;
    try {
      final order = json["order"];
      final split = json["paymentSplit"];
      if (order is! Map<String, dynamic> || order["id"] is! int) return null;
      if (split is! Map<String, dynamic>) return null;
      return CheckoutResponse(
          orderId: order["id"],
          paymentSplit: PaymentSplit.fromJson(split),
          quote: QuoteModel.tryParse(json["quote"]));
    } catch (_) {
      return null;
    }
  }
}
