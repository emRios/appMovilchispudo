import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

// A purchase with a card that was sent and has no final result yet: its key
// and the purchase without the card (step 14 of the payment cycle, WI-031).
class CardAttempt {
  const CardAttempt({required this.purchaseKey, required this.purchase});

  final String purchaseKey;

  // Body of POST client/market/checkout without the card.
  final Map<String, dynamic> purchase;
}

// Record of the purchase with a card, saved on the phone before it is sent
// and kept until a final result arrives (a payment in doubt is not final).
// While it is kept, a new payment first asks the server for its result by
// sending it again with its key, without the card and with the credit off:
// the server never charges a repeated key. This avoids charging twice when
// the answer was lost, the app was closed during the wait, the cart changed
// or the key expired.
//
// Each user has their own record: another user of the same phone does not
// inherit it, and it comes back when its user logs in again. The card is
// never part of it.
class CardAttemptStore {
  static const String _prefsKey = 'pendingCardAttempts';

  Future<void> save(int userId, String purchaseKey,
      Map<String, dynamic> purchase) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> all = _read(prefs);
    final Map<String, dynamic> withoutCard = Map.of(purchase)..remove('card');
    all['$userId'] = {'purchaseKey': purchaseKey, 'purchase': withoutCard};
    await prefs.setString(_prefsKey, jsonEncode(all));
  }

  Future<CardAttempt?> load(int userId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final dynamic saved = _read(prefs)['$userId'];
    if (saved is Map &&
        saved['purchaseKey'] is String &&
        saved['purchase'] is Map<String, dynamic>) {
      return CardAttempt(
          purchaseKey: saved['purchaseKey'], purchase: saved['purchase']);
    }
    return null;
  }

  Future<void> clear(int userId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> all = _read(prefs)..remove('$userId');
    if (all.isEmpty) {
      await prefs.remove(_prefsKey);
    } else {
      await prefs.setString(_prefsKey, jsonEncode(all));
    }
  }

  static Map<String, dynamic> _read(SharedPreferences prefs) {
    final String? raw = prefs.getString(_prefsKey);
    if (raw == null) return {};
    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return {};
  }
}
