import 'dart:async';
import 'dart:convert';
import 'dart:io';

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

// Answers of the server from the contract of step 11
// (../appServerchispudo/docs/Chispudo_Contrato_Compra_Nueva_Paso11.md).
const Map<String, dynamic> _quoteJson = {
  "storeId": 20,
  "products": [
    {
      "id": 26,
      "name": "Producto",
      "description": "",
      "image": "",
      "price": 25,
      "number": 1,
      "total": 25,
      "note": "sin cebolla"
    }
  ],
  "subtotal": 25,
  "deliveryFee": 1.25,
  "total": 26.25
};

const Map<String, dynamic> _createdJson = {
  "order": {
    "id": 41,
    "status": 1,
    "payment": 6002,
    "note": "Casa",
    "address": "Zona 10, 5a avenida 3-20",
    "orderedAt": "2026-11-28",
    "createdAt": "2026-11-29T03:50:12.345Z",
    "availableAt": "2026-11-29T03:50:12.345Z",
    "products": [
      {
        "id": 26,
        "name": "Producto",
        "description": "",
        "image": "",
        "price": 25,
        "number": 1,
        "total": 25,
        "note": "sin cebolla"
      }
    ],
    "deliveryFee": 1.25,
    "total": 26.25,
    "store": {"id": 20}
  },
  "quote": _quoteJson,
  "paymentSplit": {"credit": 26.25, "card": 0, "cash": 0}
};

const String _key = '6f1c2b7e-4d1a-4c3e-9a51-2b0f7c9d8e10';

CartSummaryModel _summary() => CartSummaryModel(
    products: [
      ProductModel(
          id: 26,
          companyId: 24,
          companyName: 'Tienda',
          name: 'Producto',
          description: '',
          type: 1,
          price: 25,
          image: '',
          number: 1,
          note: 'sin cebolla')
    ],
    fee: FeeModel(
        name: 'Tienda',
        marker: '',
        image: '',
        storeId: 20,
        companyId: 24,
        deliveryfee: 1.25),
    quote: QuoteModel.fromJson(_quoteJson));

final AddressModel _address = AddressModel(
    id: 1,
    alias: ' Casa ',
    address: ' Zona 10, 5a avenida 3-20 ',
    location: Location(x: 14.64, y: -90.51));

MarketService _service(int status, Object body, {List<http.Request>? sent}) =>
    MarketService(
        newClient: () => MockClient((request) async {
              sent?.add(request);
              return http.Response(
                  body is String ? body : jsonEncode(body), status,
                  headers: {'content-type': 'application/json; charset=utf-8'});
            }));

Future<dynamic> _sentBody(int payment, bool useCredit) async {
  final List<http.Request> sent = [];
  await _service(201, _createdJson, sent: sent)
      .checkout(_summary(), _address, payment, useCredit, _key);
  expect(sent.single.url.path, endsWith('client/market/checkout'));
  expect(sent.single.method, 'POST');
  return jsonDecode(sent.single.body);
}

void main() {
  group('checkout: body', () {
    test('sends the fields of the contract, without prices, fee or trace',
        () async {
      final body = await _sentBody(6002, true);
      final today = DateTime.now().toString().split(' ')[0];

      expect(body, {
        "store": {"id": 20},
        "products": [
          {"id": 26, "number": 1, "note": "sin cebolla"}
        ],
        "location": {"x": 14.64, "y": -90.51},
        "address": "Zona 10, 5a avenida 3-20",
        "note": "Casa",
        "orderedAt": today,
        "payment": 6002,
        "useCredit": true,
        "total": 26.25,
        "purchaseKey": _key,
      });
    });

    test('credit switched off: useCredit false', () async {
      final body = await _sentBody(6002, false);
      expect(body["useCredit"], isFalse);
    });

    test('cash never uses the credit', () async {
      final body = await _sentBody(5001, true);
      expect(body["payment"], 5001);
      expect(body["useCredit"], isFalse);
    });
  });

  group('checkout: answers', () {
    test('201: reads the order and how it is paid', () async {
      final response = await _service(201, _createdJson)
          .checkout(_summary(), _address, 6002, true, _key);

      expect(response.isCreated, isTrue);
      expect(response.noAnswer, isFalse);
      expect(response.orderId, 41);
      expect(response.paymentSplit!.credit, 26.25);
      expect(response.paymentSplit!.card, 0);
      expect(response.paymentSplit!.cash, 0);
      expect(response.quote!.total, 26.25);
    });

    test('201 in cash: the deliveryman collects the total', () async {
      final cash = jsonDecode(jsonEncode(_createdJson));
      cash["order"]["payment"] = 5001;
      cash["paymentSplit"] = {"credit": 0, "card": 0, "cash": 26.25};
      final response = await _service(201, cash)
          .checkout(_summary(), _address, 5001, false, _key);

      expect(response.isCreated, isTrue);
      expect(response.paymentSplit!.cash, 26.25);
      expect(response.paymentSplit!.credit, 0);
    });

    test('6002: store closed', () async {
      final response = await _service(
              400, {"codeError": 6002, "message": "The store is closed"})
          .checkout(_summary(), _address, 5001, false, _key);

      expect(response.isCreated, isFalse);
      expect(response.noAnswer, isFalse);
      expect(response.codeError, CodeError.storeClosed);
    });

    test('6003: reads the new breakdown', () async {
      final response = await _service(400, {
        "codeError": 6003,
        "message": "The price of the order changed",
        "quote": {..._quoteJson, "total": 31.25, "subtotal": 30}
      }).checkout(_summary(), _address, 6002, true, _key);

      expect(response.isCreated, isFalse);
      expect(response.codeError, CodeError.priceChanged);
      expect(response.quote!.total, 31.25);
    });

    test('6004: reads the products that cannot be sold', () async {
      final response = await _service(400, {
        "codeError": 6004,
        "message": "Some products are not available",
        "productIds": [26]
      }).checkout(_summary(), _address, 5001, false, _key);

      expect(response.codeError, CodeError.productsUnavailable);
      expect(response.productIds, [26]);
    });

    test('6005: the credit does not cover the order', () async {
      final response = await _service(400, {
        "codeError": 6005,
        "message": "The client money does not cover the order: the card is needed"
      }).checkout(_summary(), _address, 6002, true, _key);

      expect(response.isCreated, isFalse);
      expect(response.codeError, CodeError.cardRequired);
    });

    test('6006: the purchase key was used for another purchase', () async {
      final response = await _service(400, {
        "codeError": 6006,
        "message": "The purchase key was already used for a different purchase"
      }).checkout(_summary(), _address, 6002, true, _key);

      expect(response.isCreated, isFalse);
      expect(response.codeError, CodeError.purchaseKeyUsed);
    });

    test('malformed body (400 without code): unknown error, with answer',
        () async {
      final response = await _service(400, {
        "message": ["property deliveryFee should not exist"],
        "error": "Bad Request",
        "statusCode": 400
      }).checkout(_summary(), _address, 5001, false, _key);

      expect(response.isCreated, isFalse);
      expect(response.noAnswer, isFalse);
      expect(response.codeError, CodeError.unknown);
    });

    test('500 that is not JSON: unknown error, with answer', () async {
      final response = await _service(500, '<html>Bad gateway</html>')
          .checkout(_summary(), _address, 5001, false, _key);

      expect(response.noAnswer, isFalse);
      expect(response.codeError, CodeError.unknown);
    });
  });

  group('checkout: no answer', () {
    test('no network: noAnswer', () async {
      final service = MarketService(
          newClient: () => MockClient(
              (request) async => throw const SocketException('no network')));
      final response =
          await service.checkout(_summary(), _address, 5001, false, _key);

      expect(response.isCreated, isFalse);
      expect(response.noAnswer, isTrue);
    });

    test('the server does not answer in time: noAnswer', () async {
      final service = MarketService(
          checkoutTimeout: const Duration(milliseconds: 50),
          newClient: () => MockClient((request) =>
              Completer<http.Response>().future));
      final response =
          await service.checkout(_summary(), _address, 5001, false, _key);

      expect(response.noAnswer, isTrue);
    });

    test('201 whose order cannot be read: noAnswer (repeat with the same key)',
        () async {
      final response = await _service(201, {"order": {}})
          .checkout(_summary(), _address, 5001, false, _key);

      expect(response.isCreated, isFalse);
      expect(response.noAnswer, isTrue);
    });

    test('the time limit of the purchase is 30 seconds', () {
      expect(kCheckoutTimeout, const Duration(seconds: 30));
      expect(MarketService().checkoutTimeout, kCheckoutTimeout);
    });
  });
}
