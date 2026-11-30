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

// Card that pays what the credit does not cover, sent in the "card" block of
// POST client/market/checkout (contract of step 12 of the server,
// ../appServerchispudo/docs/Chispudo_Contrato_Tarjeta_Compra_Nueva_Paso12.md).
// It only lives in memory during one purchase attempt: it is never saved on
// the phone nor written to the logs.
class CheckoutCard {
  const CheckoutCard(
      {required this.cardNumber,
      required this.expiryDate,
      required this.cvvCode,
      required this.cardHolderName});

  final String cardNumber;
  final String expiryDate;
  final String cvvCode;
  final String cardHolderName;

  Map<String, dynamic> toJson() => {
        "cardNumber": cardNumber,
        "expiryDate": expiryDate,
        "cvvCode": cvvCode,
        "cardHolderName": cardHolderName,
      };

  // Printing it by mistake shows only the last four digits.
  @override
  String toString() {
    final String digits = cardNumber.replaceAll(RegExp(r'\D'), '');
    final String last4 =
        digits.length > 4 ? digits.substring(digits.length - 4) : digits;
    return 'CheckoutCard(****$last4)';
  }
}

// Receipt of the card charge, all of it from the server (201 with something
// charged to the card).
class CardReceipt {
  CardReceipt(
      {required this.traceNumber,
      required this.referenceNumber,
      required this.authorizationCode,
      required this.amount,
      required this.cardLast4,
      required this.chargedAt,
      required this.affiliation,
      required this.terminal});

  // Audit number of the sale, six digits. Not the internal number of the
  // payment trace.
  String traceNumber;
  String referenceNumber;
  String authorizationCode;

  // Charged to the card, in quetzales (the same as paymentSplit.card).
  double amount;
  String cardLast4;

  // When the card was charged, in universal time: shown in local time.
  DateTime chargedAt;
  String affiliation;
  String terminal;

  // Null when the value is not a well formed receipt.
  static CardReceipt? tryParse(dynamic json) {
    if (json is! Map<String, dynamic>) return null;
    try {
      final DateTime? chargedAt = DateTime.tryParse(json["chargedAt"]);
      if (chargedAt == null) return null;
      return CardReceipt(
          traceNumber: json["traceNumber"] as String,
          referenceNumber: json["referenceNumber"] as String,
          authorizationCode: json["authorizationCode"] as String,
          amount: _toDouble(json["amount"]),
          cardLast4: json["cardLast4"] as String,
          chargedAt: chargedAt,
          affiliation: json["affiliation"] as String,
          terminal: json["terminal"] as String);
    } catch (_) {
      return null;
    }
  }
}

// Answer of POST client/market/checkout (contracts of steps 11 and 12 of the
// server, ../appServerchispudo/docs/Chispudo_Contrato_Compra_Nueva_Paso11.md
// and Chispudo_Contrato_Tarjeta_Compra_Nueva_Paso12.md).
class CheckoutResponse {
  CheckoutResponse(
      {this.orderId,
      this.paymentSplit,
      this.quote,
      this.receipt,
      this.codeError = CodeError.none,
      this.noAnswer = false,
      this.minimum,
      this.responseCode,
      List<int>? productIds})
      : productIds = productIds ?? [];

  // Id of the order created (201), or of the order whose card payment is in
  // doubt (6010) or still being charged (6011).
  int? orderId;

  // How the order is paid (201).
  PaymentSplit? paymentSplit;

  // Receipt of the card charge (201 with something charged to the card). An
  // order created whose receipt cannot be read is still created.
  CardReceipt? receipt;

  // Minimum that can be charged to the card, in quetzales (6007).
  double? minimum;

  // Answer code of the bank that rejected the card (6008).
  String? responseCode;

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
          quote: QuoteModel.tryParse(json["quote"]),
          receipt: CardReceipt.tryParse(json["receipt"]));
    } catch (_) {
      return null;
    }
  }

  // A rejection with its code (400), with what each code brings.
  static CheckoutResponse rejected(Map json) => CheckoutResponse(
      codeError: json['codeError'],
      quote: QuoteModel.tryParse(json['quote']),
      productIds: readProductIds(json['productIds']),
      orderId: json['orderId'] is int ? json['orderId'] : null,
      minimum: json['minimum'] is num ? _toDouble(json['minimum']) : null,
      responseCode:
          json['responseCode'] is String ? json['responseCode'] : null);
}
