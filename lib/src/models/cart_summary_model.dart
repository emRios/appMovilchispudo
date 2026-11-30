import 'dart:convert';

import 'package:planck/constants/constants.dart';
import 'package:planck/constants/types_constant.dart';
import 'package:planck/src/models/address_model.dart';
import 'package:planck/src/models/checkout_model.dart';
import 'package:planck/src/models/fee_model.dart';
import 'package:planck/src/models/product_model.dart';
import 'package:planck/src/models/quote_model.dart';

class CartSummaryModel {
  CartSummaryModel({
    required this.products,
    required this.fee,
    this.quote,
  });

  List<ProductModel> products;
  FeeModel fee;

  // Breakdown calculated by the server. The amounts that are shown, charged
  // and sent in the purchase are the ones of the quote, never added up here.
  QuoteModel? quote;

  double get total => quote?.total ?? 0;

  double get deliveryFee => quote?.deliveryFee ?? 0;

  // Body of POST client/market/quote: no prices, the server calculates them.
  Object toHttpBodyQuote(AddressModel address) => jsonEncode({
        "store": {"id": fee.storeId},
        "products": List<dynamic>.from(products.map(
            (x) => {"id": x.id, "number": x.number, "note": x.note})),
        "location": address.location.toJson(),
      });

  // Body of POST client/market/checkout: no prices, delivery fee or payment
  // trace (the server rejects unknown fields). Cash never uses the credit.
  // With a card (step 14), the "card" block goes only in the request: it is
  // never part of what is saved on the phone (checkoutJson).
  Object toHttpBodyCheckout(AddressModel address, int payment, bool useCredit,
          String purchaseKey,
          {CheckoutCard? card}) =>
      jsonEncode({
        ...checkoutJson(address, payment, useCredit, purchaseKey),
        if (card != null) "card": card.toJson(),
      });

  // The purchase without the card.
  Map<String, dynamic> checkoutJson(AddressModel address, int payment,
          bool useCredit, String purchaseKey) =>
      {
        "store": {"id": fee.storeId},
        "products": List<dynamic>.from(products.map(
            (x) => {"id": x.id, "number": x.number, "note": x.note})),
        "location": address.location.toJson(),
        "address": address.address.trim(),
        "note": address.alias.trim(),
        //Date in the client's time zone.
        "orderedAt": DateTime.now().toString().split(' ')[0],
        "payment": payment,
        "useCredit": payment == TypesPayment.cash ? false : useCredit,
        "total": double.parse(total.toStringAsFixed(kCoinDecimals)),
        "purchaseKey": purchaseKey,
      };

  // The server ignores the prices of the products and the delivery fee, and
  // compares "total" with its own (6003 when they differ).
  Object toHttpBodyPaymentBuy(AddressModel address, int payment, int traceId) =>
      jsonEncode({
        "store": {"id": fee.storeId},
        "note": address.alias.trim(),
        "address": address.address.trim(),
        "products": List<dynamic>.from(products.map((x) => x.toJson())),
        "location": address.location.toJson(),
        "total": double.parse(total.toStringAsFixed(kCoinDecimals)),
        "deliveryFee": double.parse(deliveryFee.toStringAsFixed(kCoinDecimals)),
        //Date in the client's time zone.
        "orderedAt": DateTime.now().toString().split(' ')[0],
        "payment": payment,
        "traceId": traceId
      });
}
