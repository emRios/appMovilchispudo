import 'package:planck/constants/code_error_constant.dart';
import 'package:planck/constants/types_constant.dart';
import 'package:planck/src/models/checkout_model.dart';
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
// cash, or "pay by card" with the switch on and the credit covering the whole
// order. Otherwise the card is charged by the old flow (until step 14).
bool usesCheckoutFor(
    {required int typePayment,
    required bool useCredit,
    required double credit,
    required double total}) {
  if (typePayment == TypesPayment.cash) return true;
  return typePayment == TypesPayment.money &&
      useCredit &&
      _cents(total) > 0 &&
      _cents(credit) >= _cents(total);
}

// Sends the new purchase with the key saved on the phone for it
// (contract of step 11 of the server, "La clave de la compra"):
// - without an answer, it is repeated once with the same key: if the order
//   was created, the server returns the same order and takes nothing twice;
//   if it still gets no answer, the key stays saved for the next attempt;
// - 6006 (the key belongs to another purchase) is a mistake of the app: the
//   key is replaced by a new one and the purchase is sent once more;
// - when the order is created the key is cleared. Other rejections save
//   nothing on the server, so the key is kept (same purchase, same key).
Future<CheckoutResponse> sendCheckout(PurchaseKeyStore keys, String purchase,
    Future<CheckoutResponse> Function(String purchaseKey) send) async {
  String key = await keys.keyFor(purchase);
  CheckoutResponse response = await send(key);
  if (response.noAnswer) response = await send(key);

  if (response.codeError == CodeError.purchaseKeyUsed) {
    await keys.clear();
    key = await keys.keyFor(purchase);
    response = await send(key);
    if (response.noAnswer) response = await send(key);
  }

  if (response.isCreated || response.codeError == CodeError.purchaseKeyUsed) {
    await keys.clear();
  }
  return response;
}
