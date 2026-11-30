import 'package:planck/constants/code_error_constant.dart';
import 'package:planck/constants/constants.dart';
import 'package:planck/constants/types_constant.dart';
import 'package:planck/src/models/checkout_model.dart';
import 'package:planck/src/provider/card_attempt_store.dart';
import 'package:planck/src/provider/purchase_key_store.dart';

int _cents(double amount) => (amount * 100).round();

// Credit that the purchase will use: none in cash (cash and credit are not
// combined) or with the switch off; otherwise the credit, up to the total.
double creditToUseFor(
    {required int typePayment,
    required bool useCredit,
    required double credit,
    required double total}) {
  if (typePayment != TypesPayment.money || !useCredit || credit <= 0) return 0;
  return _cents(credit) >= _cents(total) ? total : credit;
}

// What is left to pay after the credit.
double remainingToPayFor(
        {required int typePayment,
        required bool useCredit,
        required double credit,
        required double total}) =>
    (_cents(total) -
            _cents(creditToUseFor(
                typePayment: typePayment,
                useCredit: useCredit,
                credit: credit,
                total: total))) /
        100;

// Whether the purchase goes by the new route (POST client/market/checkout):
// since step 14 both payment types do (cash; "pay by card" with the credit,
// the card or both). The old card flow is no longer used by the purchase.
bool usesCheckoutFor(
        {required int typePayment,
        required bool useCredit,
        required double credit,
        required double total}) =>
    typePayment == TypesPayment.cash || typePayment == TypesPayment.money;

// What the card is charged: with "pay by card", what the credit does not
// cover (with the switch off, the whole total); in cash, nothing.
double cardPartFor(
        {required int typePayment,
        required bool useCredit,
        required double credit,
        required double total}) =>
    typePayment == TypesPayment.money
        ? remainingToPayFor(
            typePayment: typePayment,
            useCredit: useCredit,
            credit: credit,
            total: total)
        : 0;

// The part of the card is above 0 and below the minimum (1 quetzal, decided
// on 2026-11-29): the server would reject it (6007), so it is not sent.
bool cardBelowMinimumFor(
    {required int typePayment,
    required bool useCredit,
    required double credit,
    required double total}) {
  final int cents = _cents(cardPartFor(
      typePayment: typePayment,
      useCredit: useCredit,
      credit: credit,
      total: total));
  return cents > 0 && cents < _cents(kMinPurchaseAmountCard.toDouble());
}

// Time between repetitions while the server answers "purchase in progress"
// (6011), and how long they go on. The server answers "payment in doubt"
// (6010) when a payment has been "in progress" for 5 minutes, so 6 minutes
// normally end with a final answer.
const Duration kInProgressDelay = Duration(seconds: 5);
const Duration kInProgressMaxWait = Duration(minutes: 6);

Future<void> _delayed(Duration duration) => Future<void>.delayed(duration);

// How the app waits while the purchase is in progress (the tests make it
// short).
class InProgressPolicy {
  const InProgressPolicy(
      {this.delay = kInProgressDelay,
      this.maxWait = kInProgressMaxWait,
      this.wait = _delayed});

  final Duration delay;
  final Duration maxWait;
  final Future<void> Function(Duration) wait;
}

// "Purchase in progress" (6011): the first request with this key is still
// charging the card. Wait and repeat with the same key until another answer
// arrives. If it goes on for longer than the policy allows, or a repetition
// gets no answer, the purchase is left without an answer (noAnswer): it is
// not known whether the card was charged.
Future<CheckoutResponse> repeatWhileInProgress(CheckoutResponse response,
    Future<CheckoutResponse> Function() repeat, InProgressPolicy policy) async {
  Duration waited = Duration.zero;
  while (!response.noAnswer &&
      response.codeError == CodeError.purchaseInProgress) {
    if (waited >= policy.maxWait) {
      response.noAnswer = true;
      return response;
    }
    await policy.wait(policy.delay);
    waited += policy.delay;
    response = await repeat();
  }
  return response;
}

// Answers that spend the purchase key (contracts of steps 11 and 12 of the
// server): the order was created, the key belongs to another purchase
// (6006), or the server saved the order with this key and the card was
// rejected (6008), not charged (6009) or is in doubt (6010). A spent key
// always gets the same answer, so the next attempt needs a new one. The
// other rejections save nothing and keep the key (same purchase, same key).
bool spendsPurchaseKey(CheckoutResponse response) =>
    response.isCreated ||
    (!response.noAnswer &&
        const [
          CodeError.purchaseKeyUsed,
          CodeError.cardRejected,
          CodeError.cardNotCharged,
          CodeError.paymentInDoubt,
        ].contains(response.codeError));

// Sends the new purchase with the key saved on the phone for it:
// - without an answer, it is repeated once with the same key: the server
//   returns the result of the first request and never charges twice; if it
//   still gets no answer, the key stays saved for the next attempt;
// - "purchase in progress" (6011): see repeatWhileInProgress;
// - 6006 (the key belongs to another purchase) is a mistake of the app: the
//   key is replaced by a new one and the purchase is sent once more;
// - a spent key (spendsPurchaseKey) is cleared.
Future<CheckoutResponse> sendCheckout(PurchaseKeyStore keys, String purchase,
    Future<CheckoutResponse> Function(String purchaseKey) send,
    {InProgressPolicy policy = const InProgressPolicy()}) async {
  String key = await keys.keyFor(purchase);
  CheckoutResponse response = await _sendWithKey(key, send, policy);

  if (response.codeError == CodeError.purchaseKeyUsed && !response.noAnswer) {
    await keys.clear();
    key = await keys.keyFor(purchase);
    response = await _sendWithKey(key, send, policy);
  }

  if (spendsPurchaseKey(response)) await keys.clear();
  return response;
}

Future<CheckoutResponse> _sendWithKey(
    String key,
    Future<CheckoutResponse> Function(String purchaseKey) send,
    InProgressPolicy policy) async {
  CheckoutResponse response = await send(key);
  if (response.noAnswer) response = await send(key);
  return repeatWhileInProgress(response, () => send(key), policy);
}

// Whether the answer to a purchase with a card is final, so its record on
// the phone (CardAttemptStore) can be cleared: the order was created, or the
// server rejected it with its code (nothing saved, or the card was rejected
// or not charged). A payment in doubt (6010) keeps the record: the card stays
// blocked while the server answers it. Without an answer, with a server
// error or with an unknown answer the result is not known: it is kept.
bool settlesCardAttempt(CheckoutResponse response) =>
    response.isCreated ||
    (!response.noAnswer &&
        const [
          CodeError.storeClosed,
          CodeError.priceChanged,
          CodeError.productsUnavailable,
          CodeError.cardRequired,
          CodeError.purchaseKeyUsed,
          CodeError.cardBelowMinimum,
          CodeError.cardRejected,
          CodeError.cardNotCharged,
        ].contains(response.codeError));

enum CardAttemptState {
  // No purchase with a card is waiting for its result: pay as usual.
  none,
  // The saved purchase was created (and charged, if it had a card part): it
  // is shown and nothing is charged again.
  created,
  // The saved purchase is in doubt (6010): the card stays blocked.
  inDoubt,
  // Its result is still unknown (no answer, server error, or in progress for
  // too long): no new payment is sent.
  unresolved,
}

class CardAttemptCheck {
  const CardAttemptCheck(this.state, [this.response]);

  final CardAttemptState state;

  // The answer of the server to the saved purchase, when it was asked.
  final CheckoutResponse? response;
}

// Before a new payment, asks the server for the result of the purchase with
// a card saved on the phone, by sending it again with its key, without the
// card and with the credit off, so it can never create an order that the
// customer did not ask for:
// - created (with or without receipt): its record is cleared; it is shown;
// - card rejected (6008) or not charged (6009): cleared; pay as usual;
// - store closed (6002), price changed (6003), product not available (6004)
//   or card required (6005): the server did not know the key, so the first
//   request never arrived and nothing was saved; cleared; pay as usual;
// - payment in doubt (6010): kept; the card stays blocked;
// - purchase in progress (6011): wait and repeat (repeatWhileInProgress);
// - no answer, server error or any other answer: kept; nothing is sent.
Future<CardAttemptCheck> checkCardAttempt(
    CardAttemptStore attempts,
    int userId,
    Future<CheckoutResponse> Function(Map<String, dynamic> purchase) repeat,
    {InProgressPolicy policy = const InProgressPolicy()}) async {
  final CardAttempt? attempt = await attempts.load(userId);
  if (attempt == null) return const CardAttemptCheck(CardAttemptState.none);

  final Map<String, dynamic> query = Map.of(attempt.purchase)
    ..remove('card')
    ..['useCredit'] = false
    ..['purchaseKey'] = attempt.purchaseKey;
  CheckoutResponse response = await repeat(query);
  response =
      await repeatWhileInProgress(response, () => repeat(query), policy);

  if (response.isCreated) {
    await attempts.clear(userId);
    return CardAttemptCheck(CardAttemptState.created, response);
  }
  if (response.noAnswer) {
    return CardAttemptCheck(CardAttemptState.unresolved, response);
  }
  switch (response.codeError) {
    case CodeError.cardRejected:
    case CodeError.cardNotCharged:
    case CodeError.storeClosed:
    case CodeError.priceChanged:
    case CodeError.productsUnavailable:
    case CodeError.cardRequired:
      await attempts.clear(userId);
      return CardAttemptCheck(CardAttemptState.none, response);
    case CodeError.paymentInDoubt:
      return CardAttemptCheck(CardAttemptState.inDoubt, response);
    default:
      return CardAttemptCheck(CardAttemptState.unresolved, response);
  }
}
