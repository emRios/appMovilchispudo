import 'dart:convert';

import 'package:planck/constants/constants.dart';
import 'package:planck/src/models/address_model.dart';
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
