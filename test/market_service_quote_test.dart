import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:planck/constants/code_error_constant.dart';
import 'package:planck/src/models/address_model.dart';
import 'package:planck/src/models/cart_summary_model.dart';
import 'package:planck/src/models/fee_model.dart';
import 'package:planck/src/models/product_model.dart';
import 'package:planck/src/models/quote_model.dart';
import 'package:planck/src/services/market_service.dart';

// Answers of the server from the contract of step 7
// (../appServerchispudo/docs/Chispudo_Contrato_Precio_Servidor_Paso7.md).
const Map<String, dynamic> _quoteJson = {
  "storeId": 19,
  "products": [
    {
      "id": 5,
      "name": "Pizza",
      "description": "Grande",
      "image": "pizza.png",
      "price": 133.8,
      "number": 2,
      "total": 267.6,
      "note": "sin cebolla"
    }
  ],
  "subtotal": 267.6,
  "deliveryFee": 12.35,
  "total": 279.95
};

ProductModel _product({int id = 5, double price = 100, int number = 2}) =>
    ProductModel(
        id: id,
        companyId: 7,
        companyName: 'Pizzería',
        name: 'Pizza',
        description: 'Grande',
        type: 1,
        price: price,
        image: 'pizza.png',
        number: number,
        note: 'sin cebolla');

FeeModel _fee({int storeId = 19, double deliveryfee = 10}) => FeeModel(
    name: 'Pizzería centro',
    marker: '',
    image: '',
    storeId: storeId,
    companyId: 7,
    deliveryfee: deliveryfee);

final AddressModel _address = AddressModel(
    id: 1,
    alias: 'Casa',
    address: 'Zona 1',
    location: Location(x: 14.63, y: -90.5));

CartSummaryModel _summary() =>
    CartSummaryModel(products: [_product()], fee: _fee());

MarketService _service(int status, Object body, {List<http.Request>? sent}) =>
    MarketService(
        newClient: () => MockClient((request) async {
              sent?.add(request);
              return http.Response(jsonEncode(body), status,
                  headers: {'content-type': 'application/json; charset=utf-8'});
            }));

void main() {
  group('quote', () {
    test('201: reads the breakdown of the server', () async {
      final List<http.Request> sent = [];
      final response = await _service(201, _quoteJson, sent: sent)
          .quote(_summary(), _address);

      expect(response.isOk, isTrue);
      expect(response.quote!.storeId, 19);
      expect(response.quote!.products.single.total, 267.6);
      expect(response.quote!.subtotal, 267.6);
      expect(response.quote!.deliveryFee, 12.35);
      expect(response.quote!.total, 279.95);
      expect(sent.single.url.path, endsWith('client/market/quote'));
    });

    test('sends the store, the products without prices and the location',
        () async {
      final List<http.Request> sent = [];
      await _service(201, _quoteJson, sent: sent).quote(_summary(), _address);

      expect(jsonDecode(sent.single.body), {
        "store": {"id": 19},
        "products": [
          {"id": 5, "number": 2, "note": "sin cebolla"}
        ],
        "location": {"x": 14.63, "y": -90.5},
      });
    });

    test('6002: store closed', () async {
      final response = await _service(
              400, {"codeError": 6002, "message": "The store is closed"})
          .quote(_summary(), _address);

      expect(response.isOk, isFalse);
      expect(response.codeError, CodeError.storeClosed);
    });

    test('6004: reads the products that cannot be sold', () async {
      final response = await _service(400, {
        "codeError": 6004,
        "message": "Some products are not available",
        "productIds": [5]
      }).quote(_summary(), _address);

      expect(response.isOk, isFalse);
      expect(response.codeError, CodeError.productsUnavailable);
      expect(response.productIds, [5]);
    });

    test('malformed body (400 without code): unknown error', () async {
      final response = await _service(400, {
        "message": ["products must be an array"],
        "error": "Bad Request",
        "statusCode": 400
      }).quote(_summary(), _address);

      expect(response.isOk, isFalse);
      expect(response.codeError, CodeError.unknown);
    });
  });

  group('buy', () {
    test('6003: reads the new breakdown', () async {
      final response = await _service(400, {
        "codeError": 6003,
        "message": "The price of the order changed",
        "quote": _quoteJson
      }).buy(_summary(), _address, 6002, 1);

      expect(response.isCreated, isFalse);
      expect(response.codeError, CodeError.priceChanged);
      expect(response.quote!.total, 279.95);
    });

    test('6004: reads the products that cannot be sold', () async {
      final response = await _service(400, {
        "codeError": 6004,
        "message": "Some products are not available",
        "productIds": [5, 8]
      }).buy(_summary(), _address, 6002, 1);

      expect(response.isCreated, isFalse);
      expect(response.codeError, CodeError.productsUnavailable);
      expect(response.productIds, [5, 8]);
    });

    test('201: order created', () async {
      final response = await _service(201, {"order": {}})
          .buy(_summary(), _address, 6002, 1);

      expect(response.isCreated, isTrue);
    });

    test('sends the total and the delivery fee of the quote', () async {
      final List<http.Request> sent = [];
      final summary = _summary()..quote = QuoteModel.fromJson(_quoteJson);
      await _service(201, {"order": {}}, sent: sent)
          .buy(summary, _address, 5001, 3);

      final body = jsonDecode(sent.single.body);
      expect(body["total"], 279.95);
      expect(body["deliveryFee"], 12.35);
      expect(body["store"], {"id": 19});
      expect(body["traceId"], 3);
    });
  });

  group('store of the order', () {
    test('keeps the store with the lowest fee', () {
      final fee = FeeModel.cheapest([
        _fee(storeId: 1, deliveryfee: 8.5),
        _fee(storeId: 2, deliveryfee: 3.25),
        _fee(storeId: 3, deliveryfee: 6),
      ]);
      expect(fee!.storeId, 2);
    });

    test('with a tie, the first one returned', () {
      final fee = FeeModel.cheapest([
        _fee(storeId: 4, deliveryfee: 3.25),
        _fee(storeId: 5, deliveryfee: 3.25),
      ]);
      expect(fee!.storeId, 4);
    });

    test('no open store: none', () {
      expect(FeeModel.cheapest([]), isNull);
    });
  });
}
