import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:planck/src/provider/purchase_key_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Clock of the tests: it only moves when a test moves it.
DateTime _clock = DateTime(2026, 11, 29, 10, 0);

void _wait(Duration time) => _clock = _clock.add(time);

// Gives keys k1, k2, k3... so the tests can tell them apart.
PurchaseKeyStore _store() {
  int next = 0;
  return PurchaseKeyStore(newKey: () => 'k${++next}', now: () => _clock);
}

String _purchase(
        {int userId = 8,
        int storeId = 20,
        int payment = 5001,
        Map<int, int> products = const {26: 1, 27: 2},
        String address = 'Zona 10, 5a avenida 3-20',
        double latitude = 14.64,
        double longitude = -90.51}) =>
    PurchaseKeyStore.purchaseOf(userId, storeId, payment, products.entries,
        address: address, latitude: latitude, longitude: longitude);

// What a relaunched app finds on the phone: only what was written to the
// preferences survives; everything in memory is lost.
Future<void> _closeAndReopenApp() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final Map<String, Object> onDisk = {
    for (final key in prefs.getKeys()) key: prefs.get(key)!
  };
  SharedPreferences.setMockInitialValues(onDisk);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _clock = DateTime(2026, 11, 29, 10, 0);
  });

  test('the same purchase keeps its key', () async {
    final store = _store();
    expect(await store.keyFor(_purchase()), 'k1');
    expect(await store.keyFor(_purchase()), 'k1');
  });

  test('the order of the products does not change the purchase', () async {
    final store = _store();
    final first = await store.keyFor(_purchase(products: {26: 1, 27: 2}));
    final second = await store.keyFor(_purchase(products: {27: 2, 26: 1}));
    expect(second, first);
  });

  test('a different purchase gets a new key and replaces the saved one',
      () async {
    final store = _store();
    expect(await store.keyFor(_purchase()), 'k1');
    expect(await store.keyFor(_purchase(storeId: 19)), 'k2');
    expect(await store.keyFor(_purchase(payment: 6002)), 'k3');
    expect(await store.keyFor(_purchase(products: {26: 2, 27: 2})), 'k4');
    expect(await store.keyFor(_purchase(products: {26: 1})), 'k5');
    expect(await store.keyFor(_purchase(userId: 10)), 'k6');
    // The first purchase was replaced: it does not get k1 back.
    expect(await store.keyFor(_purchase()), 'k7');
  });

  group('delivery address', () {
    test(
        'changing the address and paying again gets a new key '
        '(not the order sent to the old address)', () async {
      final store = _store();
      expect(await store.keyFor(_purchase()), 'k1');
      expect(await store.keyFor(_purchase(address: 'Zona 1, 6a calle')), 'k2');
    });

    test('changing only the location of the address gets a new key',
        () async {
      final store = _store();
      expect(await store.keyFor(_purchase()), 'k1');
      expect(await store.keyFor(_purchase(latitude: 14.60)), 'k2');
      expect(await store.keyFor(_purchase(latitude: 14.60, longitude: -90.5)),
          'k3');
    });

    test('spaces around the address text do not change the purchase',
        () async {
      final store = _store();
      expect(await store.keyFor(_purchase()), 'k1');
      expect(await store.keyFor(_purchase(address: ' Zona 10, 5a avenida 3-20 ')),
          'k1');
    });
  });

  group('lifetime of the key', () {
    test('the lifetime is 15 minutes', () {
      expect(kPurchaseKeyLifetime, const Duration(minutes: 15));
    });

    test(
        'the same cart the next day gets a new key '
        '(not the order of a purchase that got no answer but was created)',
        () async {
      final store = _store();
      expect(await store.keyFor(_purchase()), 'k1');
      _wait(const Duration(days: 1));
      expect(await store.keyFor(_purchase()), 'k2');
    });

    test('within 15 minutes of its last use the key is reused', () async {
      final store = _store();
      expect(await store.keyFor(_purchase()), 'k1');
      _wait(const Duration(minutes: 15));
      expect(await store.keyFor(_purchase()), 'k1');
    });

    test('more than 15 minutes after its last use, a new key', () async {
      final store = _store();
      expect(await store.keyFor(_purchase()), 'k1');
      _wait(const Duration(minutes: 15, seconds: 1));
      expect(await store.keyFor(_purchase()), 'k2');
    });

    test('each use renews the 15 minutes: retries in a row keep the key',
        () async {
      final store = _store();
      expect(await store.keyFor(_purchase()), 'k1'); // 10:00
      _wait(const Duration(minutes: 10));
      expect(await store.keyFor(_purchase()), 'k1'); // 10:10
      _wait(const Duration(minutes: 10));
      expect(await store.keyFor(_purchase()), 'k1'); // 10:20
      _wait(const Duration(minutes: 16));
      expect(await store.keyFor(_purchase()), 'k2'); // 10:36
    });

    test('a clock moved back more than 15 minutes also gets a new key',
        () async {
      final store = _store();
      expect(await store.keyFor(_purchase()), 'k1');
      _wait(const Duration(hours: -1));
      expect(await store.keyFor(_purchase()), 'k2');
    });

    test('a key saved without the time of its use is not reused', () async {
      SharedPreferences.setMockInitialValues({
        'pendingPurchaseKey': jsonEncode({'purchase': _purchase(), 'key': 'old'})
      });
      expect(await _store().keyFor(_purchase()), 'k1');
    });
  });

  test('after the order is created (or 6006) the next purchase gets a new key',
      () async {
    final store = _store();
    expect(await store.keyFor(_purchase()), 'k1');
    await store.clear();
    expect(await store.keyFor(_purchase()), 'k2');
  });

  test(
      'survives closing the app after sending a purchase without answer: '
      'paying again the same purchase sends the same key', () async {
    final String sent = await _store().keyFor(_purchase());

    await _closeAndReopenApp();
    _wait(const Duration(minutes: 2));

    // A new store, as after relaunching the app.
    final String again = await _store().keyFor(_purchase());
    expect(again, sent);
  });

  test('a phone with nothing saved gets a new key (the relaunch is real)',
      () async {
    await _store().keyFor(_purchase());
    SharedPreferences.setMockInitialValues({});
    final store = PurchaseKeyStore(newKey: () => 'other', now: () => _clock);
    expect(await store.keyFor(_purchase()), 'other');
  });

  test('without a key generator, the key is a UUID', () async {
    final key = await PurchaseKeyStore().keyFor(_purchase());
    expect(
        RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')
            .hasMatch(key),
        isTrue);
  });

  test('a damaged saved value is ignored', () async {
    SharedPreferences.setMockInitialValues({'pendingPurchaseKey': 'not json'});
    expect(await _store().keyFor(_purchase()), 'k1');
  });
}
