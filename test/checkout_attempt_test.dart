import 'package:flutter_test/flutter_test.dart';
import 'package:planck/constants/code_error_constant.dart';
import 'package:planck/constants/types_constant.dart';
import 'package:planck/src/models/checkout_model.dart';
import 'package:planck/src/provider/card_attempt_store.dart';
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

    test('card, switch on, credit does not cover: new route, card the rest',
        () {
      expect(credit(card, true, 10, 26.25), 10);
      expect(left(card, true, 10, 26.25), 16.25);
      expect(route(card, true, 10, 26.25), isTrue);
      expect(route(card, true, 26.24, 26.25), isTrue);
    });

    test('card, switch off: no credit, new route, the card pays the total', () {
      expect(credit(card, false, 100, 26.25), 0);
      expect(left(card, false, 100, 26.25), 26.25);
      expect(route(card, false, 100, 26.25), isTrue);
    });

    test('without credit: nothing used, new route', () {
      expect(credit(card, true, 0, 26.25), 0);
      expect(left(card, true, 0, 26.25), 26.25);
      expect(route(card, true, 0, 26.25), isTrue);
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

  group('part of the card and its minimum (1 quetzal)', () {
    double part(int type, bool on, double money, double total) => cardPartFor(
        typePayment: type, useCredit: on, credit: money, total: total);
    bool below(int type, bool on, double money, double total) =>
        cardBelowMinimumFor(
            typePayment: type, useCredit: on, credit: money, total: total);

    test('switch off: the card pays the total, whatever the credit', () {
      expect(part(card, false, 100, 26.25), 26.25);
      expect(below(card, false, 100, 26.25), isFalse);
    });

    test('switch on: the card pays what the credit does not cover', () {
      expect(part(card, true, 10, 26.25), 16.25);
      expect(below(card, true, 10, 26.25), isFalse);
    });

    test('credit covers all: nothing to the card, not below the minimum', () {
      expect(part(card, true, 30, 26.25), 0);
      expect(below(card, true, 30, 26.25), isFalse);
    });

    test('above 0 and below 1: below the minimum', () {
      expect(part(card, true, 25.75, 26.25), 0.5);
      expect(below(card, true, 25.75, 26.25), isTrue);
      expect(below(card, true, 25.26, 26.25), isTrue);
    });

    test('exactly 1 quetzal: allowed', () {
      expect(below(card, true, 25.25, 26.25), isFalse);
    });

    test('in cash the card is never charged', () {
      expect(part(cash, true, 25.75, 26.25), 0);
      expect(below(cash, true, 25.75, 26.25), isFalse);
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

  // Contract of step 12 of the server, "Reglas de la clave".
  group('sending the purchase with a card: the key', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('6007 (below the minimum): the key is kept, nothing was saved',
        () async {
      final store = _store();
      final server = _Server([_code(CodeError.cardBelowMinimum)]);
      await sendCheckout(store, _purchase, server.send, policy: _policy());

      expect(server.keys, ['k1']);
      expect(await store.keyFor(_purchase), 'k1');
    });

    for (final code in [
      CodeError.cardRejected,
      CodeError.cardNotCharged,
      CodeError.paymentInDoubt,
    ]) {
      test('$code: the key is spent, the next attempt gets a new one',
          () async {
        final store = _store();
        final server = _Server([_code(code)]);
        final response =
            await sendCheckout(store, _purchase, server.send, policy: _policy());

        expect(response.codeError, code);
        expect(server.keys, ['k1']);
        expect(await store.keyFor(_purchase), 'k2');
      });
    }
  });

  group('purchase in progress (6011)', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('waits and repeats with the same key until the result', () async {
      final List<Duration> waits = [];
      final server = _Server([
        _code(CodeError.purchaseInProgress),
        _code(CodeError.purchaseInProgress),
        _created()
      ]);
      final response = await sendCheckout(_store(), _purchase, server.send,
          policy: _policy(waits));

      expect(response.isCreated, isTrue);
      expect(server.keys, ['k1', 'k1', 'k1']);
      expect(waits, [_delay, _delay]);
    });

    test('no answer, then in progress, then the result: same key', () async {
      final server = _Server([
        _noAnswer(),
        _code(CodeError.purchaseInProgress),
        _code(CodeError.paymentInDoubt)
      ]);
      final response = await sendCheckout(_store(), _purchase, server.send,
          policy: _policy());

      expect(response.codeError, CodeError.paymentInDoubt);
      expect(server.keys, ['k1', 'k1', 'k1']);
    });

    test('in progress for too long: no answer, and the key is kept', () async {
      final store = _store();
      final List<Duration> waits = [];
      final server = _Server(List.generate(
          10, (_) => _code(CodeError.purchaseInProgress)));
      final response = await sendCheckout(store, _purchase, server.send,
          policy: _policy(waits));

      expect(response.noAnswer, isTrue);
      expect(response.isCreated, isFalse);
      // 15 seconds at most, every 5: the first request and three repetitions.
      expect(server.keys, ['k1', 'k1', 'k1', 'k1']);
      expect(waits.length, 3);
      expect(await store.keyFor(_purchase), 'k1');
    });

    test('a repetition without answer stops the wait', () async {
      final server =
          _Server([_code(CodeError.purchaseInProgress), _noAnswer()]);
      final response = await sendCheckout(_store(), _purchase, server.send,
          policy: _policy());

      expect(response.noAnswer, isTrue);
      expect(server.keys, ['k1', 'k1']);
    });

    test('the app waits 5 seconds between repetitions, 6 minutes at most', () {
      expect(kInProgressDelay, const Duration(seconds: 5));
      expect(kInProgressMaxWait, const Duration(minutes: 6));
      expect(const InProgressPolicy().delay, kInProgressDelay);
      expect(const InProgressPolicy().maxWait, kInProgressMaxWait);
    });
  });

  group('which answers settle the purchase with a card', () {
    test('final: created, and the rejections with their code', () {
      expect(settlesCardAttempt(_created()), isTrue);
      for (final code in [
        CodeError.storeClosed,
        CodeError.priceChanged,
        CodeError.productsUnavailable,
        CodeError.cardRequired,
        CodeError.purchaseKeyUsed,
        CodeError.cardBelowMinimum,
        CodeError.cardRejected,
        CodeError.cardNotCharged,
      ]) {
        expect(settlesCardAttempt(_code(code)), isTrue, reason: '$code');
      }
    });

    test('not final: in doubt, in progress, no answer, unknown answer', () {
      expect(settlesCardAttempt(_code(CodeError.paymentInDoubt)), isFalse);
      expect(settlesCardAttempt(_code(CodeError.purchaseInProgress)), isFalse);
      expect(settlesCardAttempt(_noAnswer()), isFalse);
      expect(settlesCardAttempt(_code(CodeError.unknown)), isFalse);
    });
  });

  group('record of the purchase with a card on the phone', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('saved and read for its user, never with the card', () async {
      final attempts = CardAttemptStore();
      await attempts.save(8, 'k1', {..._savedPurchase, 'card': _cardJson});

      final attempt = await attempts.load(8);
      expect(attempt!.purchaseKey, 'k1');
      expect(attempt.purchase, _savedPurchase);
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      for (final key in prefs.getKeys()) {
        final String saved = '${prefs.get(key)}';
        expect(saved, isNot(contains('4000')));
        expect(saved, isNot(contains('cvvCode')));
        expect(saved, isNot(contains('Nombre del titular')));
      }
    });

    test('another user of the same phone does not inherit it', () async {
      final attempts = CardAttemptStore();
      await attempts.save(8, 'k1', _savedPurchase);

      expect(await attempts.load(2), isNull);
      // Clearing the record of another user leaves this one.
      await attempts.clear(2);
      expect((await attempts.load(8))!.purchaseKey, 'k1');
      // Each user keeps their own.
      await attempts.save(2, 'k9', _savedPurchase);
      expect((await attempts.load(8))!.purchaseKey, 'k1');
      expect((await attempts.load(2))!.purchaseKey, 'k9');
    });

    test('cleared: nothing left for its user', () async {
      final attempts = CardAttemptStore();
      await attempts.save(8, 'k1', _savedPurchase);
      await attempts.clear(8);
      expect(await attempts.load(8), isNull);
    });

    test('a damaged record is ignored', () async {
      SharedPreferences.setMockInitialValues(
          {'pendingCardAttempts': 'not json'});
      expect(await CardAttemptStore().load(8), isNull);
    });
  });

  group('asking for the result of the saved purchase with a card', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    Future<CardAttemptStore> saved() async {
      final attempts = CardAttemptStore();
      await attempts.save(8, 'k1', _savedPurchase);
      return attempts;
    }

    test('nothing saved: pay as usual, without asking the server', () async {
      final server = _Repeat([]);
      final check =
          await checkCardAttempt(CardAttemptStore(), 8, server.repeat);

      expect(check.state, CardAttemptState.none);
      expect(server.sent, isEmpty);
    });

    test('the question carries the saved key, no card and the credit off',
        () async {
      final server = _Repeat([_created()]);
      await checkCardAttempt(await saved(), 8, server.repeat);

      expect(server.sent.single, {
        ..._savedPurchase,
        'useCredit': false,
        'purchaseKey': 'k1',
      });
      expect(server.sent.single.containsKey('card'), isFalse);
    });

    test('created: shown, and the record is cleared', () async {
      final attempts = await saved();
      final check =
          await checkCardAttempt(attempts, 8, _Repeat([_created()]).repeat);

      expect(check.state, CardAttemptState.created);
      expect(check.response!.orderId, 41);
      expect(await attempts.load(8), isNull);
    });

    for (final code in [
      CodeError.cardRejected,
      CodeError.cardNotCharged,
      CodeError.storeClosed,
      CodeError.priceChanged,
      CodeError.productsUnavailable,
      CodeError.cardRequired,
    ]) {
      test('$code: the record is cleared and the new payment goes on',
          () async {
        final attempts = await saved();
        final check =
            await checkCardAttempt(attempts, 8, _Repeat([_code(code)]).repeat);

        expect(check.state, CardAttemptState.none);
        expect(await attempts.load(8), isNull);
      });
    }

    test('6010: in doubt, the record is kept', () async {
      final attempts = await saved();
      final check = await checkCardAttempt(attempts, 8,
          _Repeat([CheckoutResponse(codeError: CodeError.paymentInDoubt, orderId: 41)])
              .repeat);

      expect(check.state, CardAttemptState.inDoubt);
      expect(check.response!.orderId, 41);
      expect(await attempts.load(8), isNotNull);
    });

    test('6011: waits and asks again until the result', () async {
      final List<Duration> waits = [];
      final server = _Repeat([
        _code(CodeError.purchaseInProgress),
        _code(CodeError.paymentInDoubt)
      ]);
      final check = await checkCardAttempt(await saved(), 8, server.repeat,
          policy: _policy(waits));

      expect(check.state, CardAttemptState.inDoubt);
      expect(server.sent.length, 2);
      expect(waits, [_delay]);
    });

    for (final entry in {
      'no answer': _noAnswer(),
      'server error': _code(CodeError.unknown),
      'key of another purchase (6006)': _code(CodeError.purchaseKeyUsed),
      'below the minimum (6007)': _code(CodeError.cardBelowMinimum),
    }.entries) {
      test('${entry.key}: unresolved, the record is kept', () async {
        final attempts = await saved();
        final check =
            await checkCardAttempt(attempts, 8, _Repeat([entry.value]).repeat);

        expect(check.state, CardAttemptState.unresolved);
        expect(await attempts.load(8), isNotNull);
      });
    }

    test('in progress for too long: unresolved, the record is kept', () async {
      final attempts = await saved();
      final check = await checkCardAttempt(
          attempts,
          8,
          _Repeat(List.generate(10, (_) => _code(CodeError.purchaseInProgress)))
              .repeat,
          policy: _policy());

      expect(check.state, CardAttemptState.unresolved);
      expect(await attempts.load(8), isNotNull);
    });
  });
}

const Duration _delay = Duration(seconds: 5);

// Waits of 5 seconds, 15 at most, without really waiting.
InProgressPolicy _policy([List<Duration>? waits]) => InProgressPolicy(
    delay: _delay,
    maxWait: const Duration(seconds: 15),
    wait: (duration) async => waits?.add(duration));

const Map<String, dynamic> _savedPurchase = {
  'store': {'id': 20},
  'products': [
    {'id': 26, 'number': 1, 'note': ''}
  ],
  'location': {'x': 14.64, 'y': -90.51},
  'address': 'Zona 10, 5a avenida 3-20',
  'note': 'Casa',
  'orderedAt': '2026-11-29',
  'payment': 6002,
  'useCredit': true,
  'total': 26.25,
  'purchaseKey': 'k1',
};

const Map<String, dynamic> _cardJson = {
  'cardNumber': '4000 0000 0000 0002',
  'expiryDate': '12/30',
  'cvvCode': '123',
  'cardHolderName': 'Nombre del titular',
};

// Answers the questions about the saved purchase in order and records them.
class _Repeat {
  _Repeat(this.answers);
  final List<CheckoutResponse> answers;
  final List<Map<String, dynamic>> sent = [];

  Future<CheckoutResponse> repeat(Map<String, dynamic> purchase) async {
    sent.add(purchase);
    return answers.removeAt(0);
  }
}
