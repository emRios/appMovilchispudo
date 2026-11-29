import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

// Key of the new purchase (POST client/market/checkout), saved on the phone
// so that it survives the app being closed after sending a purchase that got
// no answer. Sending the same key again returns the order already created
// instead of creating another one or taking the credit twice.
//
// The key is kept together with what the server compares to tell whether it
// is the same purchase: the store, the payment type and each product with its
// quantity (plus the user, because the key is unique per client). The
// delivery address is part of it too: the server does not compare it, so
// without it a purchase repeated with another address would get back the
// order sent to the old one. When any of them changes, the saved key is
// replaced by a new one.
//
// The key is only reused for a short time after its last use: an old key
// would get back an order created long ago (for example, the same cart the
// next day after a purchase that got no answer but was created).
const Duration kPurchaseKeyLifetime = Duration(minutes: 15);

class PurchaseKeyStore {
  PurchaseKeyStore({String Function()? newKey, DateTime Function()? now})
      : _newKey = newKey ?? (() => const Uuid().v4()),
        _now = now ?? DateTime.now;

  static const String _prefsKey = 'pendingPurchaseKey';

  final String Function() _newKey;
  final DateTime Function() _now;

  // Same purchase as the saved one: products compared without order, as the
  // server does; the address by its text and its location.
  static String purchaseOf(int userId, int storeId, int payment,
      Iterable<MapEntry<int, int>> productQuantities,
      {required String address,
      required double latitude,
      required double longitude}) {
    final List<String> lines = productQuantities
        .map((line) => '${line.key}x${line.value}')
        .toList()
      ..sort();
    return jsonEncode([
      userId,
      storeId,
      payment,
      lines.join(','),
      address.trim(),
      latitude,
      longitude
    ]);
  }

  // The key of this purchase: the saved one when the purchase is the same and
  // it was last used less than kPurchaseKeyLifetime ago; otherwise a new one.
  // It is saved, with the time of this use, before it is sent.
  Future<String> keyFor(String purchase) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final DateTime now = _now();
    final String key =
        _savedKey(prefs.getString(_prefsKey), purchase, now) ?? _newKey();
    await prefs.setString(
        _prefsKey,
        jsonEncode({
          'purchase': purchase,
          'key': key,
          'usedAt': now.millisecondsSinceEpoch
        }));
    return key;
  }

  // The order was created, or the server said the key belongs to another
  // purchase (6006): the next purchase needs a new key.
  Future<void> clear() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
  }

  static String? _savedKey(String? raw, String purchase, DateTime now) {
    if (raw == null) return null;
    try {
      final saved = jsonDecode(raw);
      if (saved is Map &&
          saved['purchase'] == purchase &&
          saved['key'] is String &&
          saved['usedAt'] is int) {
        final Duration sinceLastUse = now.difference(
            DateTime.fromMillisecondsSinceEpoch(saved['usedAt']));
        // A clock moved back counts the same as one moved forward.
        if (sinceLastUse.abs() <= kPurchaseKeyLifetime) return saved['key'];
      }
    } catch (_) {}
    return null;
  }
}
