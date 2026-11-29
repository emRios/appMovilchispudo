import 'package:flutter_test/flutter_test.dart';
import 'package:planck/constants/code_error_constant.dart';
import 'package:planck/constants/types_constant.dart';
import 'package:planck/src/models/checkout_model.dart';
import 'package:planck/src/provider/purchase_key_store.dart';
import 'package:planck/src/screens/cart_summary/checkout_attempt.dart';
import 'package:shared_preferences/shared_preferences.dart';

const int cash = TypesPayment.cash;
const int card = TypesPayment.money;

CheckoutResponse _created() => CheckoutResponse(
    orderId: 41, paymentSplit: PaymentSplit(credit: 26.25, card: 0, cash: 0));
CheckoutResponse _noAnswer() =>
    CheckoutResponse(codeError: CodeError.unknown, noAnswer: true);
CheckoutResponse _code(int code) => CheckoutResponse(codeError: code);

// Answers the requests in order and records the key of each one.
class _Server {
  _Server(this.answers);
  final List<CheckoutResponse> answers;
  final List<String> keys = [];

  Future<CheckoutResponse> send(String key) async {
    keys.add(key);
    return answers.removeAt(0);
  }
}

PurchaseKeyStore _store() {
  int next = 0;
  return PurchaseKeyStore(newKey: () => 'k${++next}');
}

final String _purchase = PurchaseKeyStore.purchaseOf(8, 20, card, {26: 1}.entries,
    address: 'Zona 10, 5a avenida 3-20', latitude: 14.64, longitude: -90.51);

void main() {
  group('credit and what is left to pay', () {
    double credit(int type, bool on, double money, double total) =>
        creditToUseFor(
            typePayment: type, useCredit: on, credit: money, total: total);
    double left(int type, bool on, double money, double total) =>
        remainingToPayFor(
            typePayment: type, useCredit: on, credit: money, total: total);
    bool route(int type, bool on, double money, double total) =>
        usesCheckoutFor(
            typePayment: type, useCredit: on, credit: money, total: total);

    test('cash never uses the credit: the deliveryman collects the total', () {
      expect(credit(cash, true, 100, 26.25), 0);
      expect(left(cash, true, 100, 26.25), 26.25);
      expect(route(cash, true, 100, 26.25), isTrue);
      expect(route(cash, false, 0, 26.25), isTrue);
    });

    test('card, switch on, credit covers: all with credit, new route', () {
      expect(credit(card, true, 30, 26.25), 26.25);
      expect(left(card, true, 30, 26.25), 0);
      expect(route(card, true, 30, 26.25), isTrue);
    });

    test('credit exactly equal to the total covers it', () {
      expect(credit(card, true, 26.25, 26.25), 26.25);
      expect(left(card, true, 26.25, 26.25), 0);
      expect(route(card, true, 26.25, 26.25), isTrue);
    });

    test('card, switch on, credit does not cover: old card flow', () {
      expect(credit(card, true, 10, 26.25), 10);
      expect(left(card, true, 10, 26.25), 16.25);
      expect(route(card, true, 10, 26.25), isFalse);
      expect(route(card, true, 26.24, 26.25), isFalse);
    });

    test('card, switch off: no credit and not the new route', () {
      expect(credit(card, false, 100, 26.25), 0);
      expect(left(card, false, 100, 26.25), 26.25);
      expect(route(card, false, 100, 26.25), isFalse);
    });

    test('without credit: nothing used, old card flow', () {
      expect(credit(card, true, 0, 26.25), 0);
      expect(left(card, true, 0, 26.25), 26.25);
      expect(route(card, true, 0, 26.25), isFalse);
    });

    test('binary decimals do not break the comparison', () {
      // 0.1 + 0.2 is 0.30000000000000004 in binary.
      expect(route(card, true, 0.1 + 0.2, 0.3), isTrue);
      expect(left(card, true, 0.1 + 0.2, 0.3), 0);
    });

    test('no payment type selected: never the new route', () {
      expect(route(TypesPayment.none, true, 100, 26.25), isFalse);
    });
  });

  group('sending the purchase', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('created at the first attempt: one request, key cleared', () async {
      final store = _store();
      final server = _Server([_created()]);
      final response = await sendCheckout(store, _purchase, server.send);

      expect(response.isCreated, isTrue);
      expect(server.keys, ['k1']);
      // The next purchase gets a new key.
      expect(await store.keyFor(_purchase), 'k2');
    });

    test('no answer: repeated once with the same key', () async {
      final server = _Server([_noAnswer(), _created()]);
      final response = await sendCheckout(_store(), _purchase, server.send);

      expect(response.isCreated, isTrue);
      expect(server.keys, ['k1', 'k1']);
    });

    test('no answer twice: stops and keeps the key for the next attempt',
        () async {
      final store = _store();
      final server = _Server([_noAnswer(), _noAnswer()]);
      final response = await sendCheckout(store, _purchase, server.send);

      expect(response.noAnswer, isTrue);
      expect(server.keys, ['k1', 'k1']);

      // The next "Pay" sends the same key: the server returns the order if it
      // was created.
      final next = _Server([_created()]);
      await sendCheckout(store, _purchase, next.send);
      expect(next.keys, ['k1']);
    });

    test('6006: a new key and one more request', () async {
      final store = _store();
      final server = _Server([_code(CodeError.purchaseKeyUsed), _created()]);
      final response = await sendCheckout(store, _purchase, server.send);

      expect(response.isCreated, isTrue);
      expect(server.keys, ['k1', 'k2']);
      expect(await store.keyFor(_purchase), 'k3');
    });

    test('6006 twice: gives up and clears the key', () async {
      final store = _store();
      final server = _Server([
        _code(CodeError.purchaseKeyUsed),
        _code(CodeError.purchaseKeyUsed)
      ]);
      final response = await sendCheckout(store, _purchase, server.send);

      expect(response.codeError, CodeError.purchaseKeyUsed);
      expect(server.keys, ['k1', 'k2']);
      expect(await store.keyFor(_purchase), 'k3');
    });

    for (final code in [
      CodeError.storeClosed,
      CodeError.priceChanged,
      CodeError.productsUnavailable,
      CodeError.cardRequired,
      CodeError.unknown,
    ]) {
      test('$code: one request and the key is kept (nothing was saved)',
          () async {
        final store = _store();
        final server = _Server([_code(code)]);
        final response = await sendCheckout(store, _purchase, server.send);

        expect(response.codeError, code);
        expect(server.keys, ['k1']);
        expect(await store.keyFor(_purchase), 'k1');
      });
    }

    test('6003 accepted: the purchase is repeated with the same key', () async {
      final store = _store();
      await sendCheckout(
          store, _purchase, _Server([_code(CodeError.priceChanged)]).send);
      final again = _Server([_created()]);
      await sendCheckout(store, _purchase, again.send);
      expect(again.keys, ['k1']);
    });
  });
}
