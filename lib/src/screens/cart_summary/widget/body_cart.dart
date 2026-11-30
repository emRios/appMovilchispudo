import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_credit_card/credit_card_model.dart';
import 'package:planck/constants/code_error_constant.dart';
import 'package:planck/constants/constants.dart';
import 'package:planck/constants/types_constant.dart';
import 'package:planck/generated/l10n.dart';
import 'package:planck/src/models/address_model.dart';
import 'package:planck/src/models/buy_market_response.dart';
import 'package:planck/src/models/checkout_model.dart';
import 'package:planck/src/provider/db_provider.dart';
import 'package:planck/src/screens/cart_summary/cart_summary_controller.dart';
import 'package:planck/src/screens/cart_summary/checkout_attempt.dart';
import 'package:planck/src/screens/cart_summary/widget/payment_in_doubt_dialog.dart';
import 'package:planck/src/widgets/credit_card/CreditCardWidget.dart';
import 'package:planck/src/screens/cart_summary/widget/company_products.dart';
import 'package:planck/src/screens/cart_summary/widget/credit_switch.dart';
import 'package:planck/src/screens/cart_summary/widget/payment_breakdown.dart';
import 'package:planck/src/screens/cart_summary/widget/payment_split_dialog.dart';
import 'package:planck/src/screens/main/tab1_controller.dart';
import 'package:planck/src/screens/main/tab2_controller.dart';
import 'package:planck/src/screens/main/tab_main_controller.dart';
import 'package:planck/src/widgets/address_dropdown/address_dropdown.dart';
import 'package:planck/src/widgets/address_dropdown/address_dropdown_controller.dart';
import 'package:planck/src/widgets/icon_cart/icon_cart_controller.dart';
import 'package:planck/src/widgets/payment_dropdown/payment_dropdown.dart';
import 'package:planck/src/widgets/payment_dropdown/payment_dropdown_controller.dart';
import 'package:planck/src/widgets/primary_button.dart';
import 'package:provider/provider.dart';
import 'package:planck/src/services/pdfGenerator.dart';
//'.. ../../services/pdfGenerator.dart';

import '../../../models/confirmPayment_model.dart';

class BodyCart extends StatelessWidget {
  const BodyCart({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final paymentController = Provider.of<PaymentDropdownController>(context);
    final cartSummaryController = Provider.of<CartSummaryController>(context);
    final double width = MediaQuery.of(context).size.width;
    final s = S.of(context);
    final int deliveryCodeError = cartSummaryController.deliveryCodeError;

    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: AddressDropdown(isScreenMain: false)),
        const SliverToBoxAdapter(child: PaymentDropdown()),
        if (cartSummaryController.money > 0)
          SliverToBoxAdapter(
              child: CreditSwitch(
                  credit: cartSummaryController.money,
                  useCredit: cartSummaryController.useCredit,
                  typePayment: paymentController.payment.type,
                  onChanged: (value) =>
                      cartSummaryController.useCredit = value)),
        if (deliveryCodeError != CodeError.none)
          SliverToBoxAdapter(
              child: _notice(
                  deliveryCodeError == CodeError.noStoresAvailable
                      ? s.errNoStoresAvailable
                      : s.errUnknown)),
        if (cartSummaryController.hasSeveralCompanies)
          SliverToBoxAdapter(child: _notice(s.mSeveralCompanies)),
        if (cartSummaryController.productsRemoved)
          SliverToBoxAdapter(child: _notice(s.mProductsUnavailable)),
        SliverToBoxAdapter(
            child: CompanyProducts(
                cartSummaryController: cartSummaryController, width: width)),
        if (cartSummaryController.canPay &&
            paymentController.payment.type != TypesPayment.none)
          SliverToBoxAdapter(
              child: PaymentBreakdown(
                  cartSummaryController: cartSummaryController,
                  typePayment: paymentController.payment.type)),
        if (cartSummaryController.canPay &&
            cartSummaryController
                .cardBelowMinimum(paymentController.payment.type))
          SliverToBoxAdapter(
              child: _notice(_cardBelowMinimumMessage(s, cartSummaryController,
                  paymentController.payment.type))),
        // The "Pay" button is not here: it is fixed at the bottom (PayBar).
      ],
    );
  }

  Widget _notice(String message) {
    return Container(
      margin: const EdgeInsets.all(kDefaultPadding * .5),
      padding: const EdgeInsets.all(kDefaultPadding * .75),
      decoration: BoxDecoration(
        color: kErrorColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(message, style: const TextStyle(color: Colors.white)),
    );
  }

  Widget _paymentMethodButton(
      BuildContext context,
      PaymentDropdownController paymentController,
      CartSummaryController cartSummaryController) {
    final int typePayment = paymentController.payment.type;
    // The total of the order, from the quote of the server; what goes to the
    // credit and to the card is in the breakdown.
    final double total = cartSummaryController.total;
    // Without the quote there is nothing that can be paid, nor with a part
    // of the card below the minimum. The button is outside the loading
    // overlay, so it is disabled while loading and while a payment goes on.
    final bool canPay = cartSummaryController.canPay &&
        !cartSummaryController.cardBelowMinimum(typePayment) &&
        !cartSummaryController.inAsyncCall &&
        !cartSummaryController.paying;

    switch (paymentController.payment.type) {
      case TypesPayment.money:
        return PrimaryButton(
          color: Theme.of(context).colorScheme.primary,
          text:
              "${S.of(context).bPay} ${total.toStringAsFixed(kCoinDecimals)} $kCoin",
          icon: Icons.credit_score_outlined,
          onPressed: canPay
              ? () {
                  _onPressedBuy(
                      context, paymentController, cartSummaryController);
                }
              : null,
        );

      case TypesPayment.cash:
        return PrimaryButton(
          color: Theme.of(context).colorScheme.primary,
          text:
              "${S.of(context).bPay} ${total.toStringAsFixed(kCoinDecimals)} $kCoin",
          icon: Icons.payments_outlined,
          onPressed: canPay
              ? () {
                  _onPressedBuy(
                      context, paymentController, cartSummaryController);
                }
              : null,
        );
      default:
        return PrimaryButton(
          color: Theme.of(context).colorScheme.primary,
          text:
              "${S.of(context).bPay} ${total.toStringAsFixed(kCoinDecimals)} $kCoin",
          onPressed: canPay
              ? () {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    backgroundColor: kErrorColor,
                    content: Text(S.of(context).lselectPayment),
                  ));
                }
              : null,
        );
    }
  }

// void _onPressedBuy(
// 		BuildContext context,
// 		PaymentDropdownController paymentController,
// 		CartSummaryController cartSummaryController,
// 		double total) async {

// 	  // Validación inicial de productos
// 	  if (!_validateProducts(cartSummaryController) ||
// 		    !_validatePayment(paymentController, cartSummaryController, total)) {
// 		return;
// 	  }

// 	  // Cargar controladores necesarios
// 	  final controllers = _loadControllers(context);

// 	  // Validación de dirección
// 	  AddressModel? address = await DBProvider.db.loadAddress();

//     if (!context.mounted) return; // Verificación de montaje antes de usar el contexto

//     if (!_validateAddress(address, controllers['addressDropdownController'], context)) {
//         return;
//     }

// 	  ConfirmPaymentResponse confirmPaymentResponse;
// 	  // Procesar el pago si corresponde
// 	  if (paymentController.payment.type == TypesPayment.money && total >= kMinPurchaseAmountCard) {
// 		confirmPaymentResponse = await _processPayment(context, cartSummaryController, total);
// 		if (!confirmPaymentResponse.isPaymentSuccessful()) {
// 		  _showSnackbar(context, S.of(context).errUnknown);
// 		  return;
// 		}
// 	  }

// 	  // Confirmar compra
// 	  bool response = await cartSummaryController.buy(paymentController.payment.type, confirmPaymentResponse.traceId);
// 	  if (!response) {
// 		_showSnackbar(context, S.of(context).errUnknown);
// 		return;
// 	  }

// 	  // Actualizar estado y navegación
// 	  _finalizePurchase(context, controllers);
// 	}

//   bool _validateProducts(CartSummaryController cartSummaryController) {
// 	  return cartSummaryController.products.isNotEmpty;
// 	}

//   // Función para validar el tipo de pago y las condiciones
// 	bool _validatePayment(PaymentDropdownController paymentController, CartSummaryController cartSummaryController, double total) {
// 	  if (paymentController.payment.type == TypesPayment.cash && total <= 0) return false;
// 	  if (paymentController.payment.type == TypesPayment.money && (cartSummaryController.money <= 0 || total < kMinPurchaseAmountCard)) {
// 		return false;
// 	  }
// 	  return true;
// 	}

//   // Función para cargar controladores necesarios desde el contexto
// 	Map<String, dynamic> _loadControllers(BuildContext context) {
// 	  return {
// 		'iconCartController': Provider.of<IconCartController>(context, listen: false),
// 		'tabManController': Provider.of<TabManController>(context, listen: false),
// 		'tab1Controller': Provider.of<Tab1Controller>(context, listen: false),
// 		'tab2Controller': Provider.of<Tab2Controller>(context, listen: false),
// 		'addressDropdownController': Provider.of<AddressDropdownController>(context, listen: false)
// 	  };
// 	}

//   // Función para validar la dirección
// 	bool _validateAddress(AddressModel? address, AddressDropdownController addressDropdownController, BuildContext context) {
// 	  final scaffoldMessenger = ScaffoldMessenger.of(context);
// 	  final s = S.of(context);

// 	  if (address == null || address.id <= 0 || address.id != int.parse(addressDropdownController.dropdown.value.toString())) {
// 		_showSnackbar(context, s.bSelectAddress);
// 		return false;
// 	  }
// 	  return true;
// 	}

//   // Función para procesar el pago
// 	Future<ConfirmPaymentResponse> _processPayment(
// 		BuildContext context,
// 		CartSummaryController cartSummaryController,
// 		double total) async {

// 	  ConfirmPaymentResponse paymentResponse = await cartSummaryController.makePayment(context: context, money: total, currency: kCoin);
// 	  return paymentResponse;
// 	}

//   // Función para mostrar un mensaje en SnackBar
// 	void _showSnackbar(BuildContext context, String message) {
// 	  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
// 		backgroundColor: kErrorColor,
// 		content: Text(message),
// 	  ));
// 	}

// // Función para finalizar la compra, actualizar estado y navegación
// 	void _finalizePurchase(BuildContext context, Map<String, dynamic> controllers) {
// 	  final navigator = Navigator.of(context);
// 	  controllers['tabManController'].currentScreen = 1;
// 	  controllers['tab1Controller'].load();
// 	  controllers['tab2Controller'].loadOrders();
// 	  controllers['iconCartController'].count();
// 	  navigator.popUntil((route) => route.isFirst);
// 	}

  // Times the customer is asked to accept a new price returned by the
  // purchase (6003) before giving up.
  static const int _maxPriceChanges = 3;

  // "Pay" cannot start twice: the second press is ignored until the first
  // payment ends (even before the loading starts).
  _onPressedBuy(
      BuildContext context,
      PaymentDropdownController paymentController,
      CartSummaryController cartSummaryController) async {
    if (!cartSummaryController.startPaying()) return;
    try {
      await _buy(context, paymentController, cartSummaryController);
    } finally {
      cartSummaryController.endPaying();
    }
  }

  // The part of the card is below the minimum: with the credit in use, pay
  // in cash or switch it off to pay everything by card; otherwise, the
  // minimum of the card.
  String _cardBelowMinimumMessage(
      S s, CartSummaryController cartSummaryController, int typePayment) {
    if (cartSummaryController.creditToUse(typePayment) > 0) {
      return s.mCardBelowMinimum(
          '${cartSummaryController.cardPart(typePayment).toStringAsFixed(kCoinDecimals)} $kCoin',
          '$kMinPurchaseAmountCard $kCoin');
    }
    return s.errMinPurchaseAmountCard(kMinPurchaseAmountCard, kCoin);
  }

  _buy(
      BuildContext context,
      PaymentDropdownController paymentController,
      CartSummaryController cartSummaryController) async {
    ConfirmPaymentResponse confirmPaymentResponse = ConfirmPaymentResponse();
    final int typePayment = paymentController.payment.type;

    final String? purchaseError =
        _purchaseError(S.of(context), cartSummaryController, typePayment);
    if (purchaseError != null) {
      _showSnackBar(ScaffoldMessenger.of(context), purchaseError);
      return;
    }

    paymentController.isPaymentSelected = false;

    final iconCartController =
        Provider.of<IconCartController>(context, listen: false);
    final tabManController =
        Provider.of<TabManController>(context, listen: false);
    final tab1Controller = Provider.of<Tab1Controller>(context, listen: false);
    final tab2Controller = Provider.of<Tab2Controller>(context, listen: false);
    final addressDropdownController =
        Provider.of<AddressDropdownController>(context, listen: false);
    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final s = S.of(context);

    bool validAddres =
        await _validateAddress(addressDropdownController, context);

    if (!validAddres) {
      _showSnackBar(scaffoldMessenger, s.bSelectAddress);
      return;
    }

    // To the orders, with the cart and the lists up to date.
    void goToOrders() {
      navigator.popUntil((route) => route.isFirst);
      tabManController.currentScreen = 1;
      tab1Controller.load();
      tab2Controller.loadOrders();
      iconCartController.count();
      paymentController.isPaymentSelected = false;
    }

    // A purchase with a card sent before has no final result yet: its result
    // comes first, so that nothing is charged twice (WI-031). It is asked
    // also before paying in cash, so as not to repeat an order that was
    // created.
    final CardAttemptCheck previous =
        await cartSummaryController.checkPendingCardAttempt();
    switch (previous.state) {
      case CardAttemptState.none:
        break;
      case CardAttemptState.created:
        // It was paid: shown, and nothing is charged again.
        _showSnackBar(scaffoldMessenger,
            s.mPreviousCardPaymentDone(previous.response!.orderId!));
        if (navigator.mounted) {
          await showCheckoutCreatedDialog(
              navigator.context, previous.response!);
        }
        goToOrders();
        return;
      case CardAttemptState.inDoubt:
        // Only the card is blocked; cash goes on (decided 2026-11-29).
        if (typePayment == TypesPayment.money) {
          if (navigator.mounted) {
            await showPaymentInDoubtDialog(
                navigator.context, previous.response?.orderId);
          }
          return;
        }
        break;
      case CardAttemptState.unresolved:
        _showSnackBar(scaffoldMessenger, s.mPreviousCardPaymentUnknown);
        return;
    }

    // Quote again right before charging: the store may have closed, a product
    // may no longer be sold or the price may have changed since the summary
    // loaded. Nothing is charged until the customer accepts a new price.
    switch (await cartSummaryController.requote()) {
      case QuoteCheck.storeClosed:
        _showSnackBar(scaffoldMessenger, s.mStoreClosedNoCharge);
        return;
      case QuoteCheck.productsRemoved:
        // The summary already shows the notice of the removed products.
        iconCartController.count();
        return;
      case QuoteCheck.failed:
        _showSnackBar(scaffoldMessenger, s.errUnknown);
        return;
      case QuoteCheck.priceChanged:
        bool accepted = false;
        if (context.mounted) {
          accepted =
              await _confirmNewPrice(context, cartSummaryController.total);
        }
        cartSummaryController.markPriceSeen();
        if (!accepted) return;
        break;
      case QuoteCheck.samePrice:
        break;
    }

    // The new purchase in a single request: cash; "pay by card" with the
    // credit covering the order; or with a card for the rest (step 14). The
    // old card flow below is no longer reached (removed in step 20).
    if (cartSummaryController.usesCheckout(typePayment)) {
      // The quote may have changed what goes to the card.
      if (cartSummaryController.cardBelowMinimum(typePayment)) {
        _showSnackBar(scaffoldMessenger,
            _cardBelowMinimumMessage(s, cartSummaryController, typePayment));
        return;
      }
      CheckoutCard? card;
      if (cartSummaryController.cardPart(typePayment) > 0) {
        card = await _askCard(navigator);
        // The form was closed: nothing is sent.
        if (card == null) return;
      }
      bool created = false;
      if (context.mounted) {
        created =
            await _checkout(context, cartSummaryController, typePayment, card);
      }
      if (created) goToOrders();
      return;
    }

    // The quote may have changed the amount.
    final double amount = cartSummaryController.amountToCharge(typePayment);
    final String? amountError =
        _purchaseError(s, cartSummaryController, typePayment);
    if (amountError != null) {
      _showSnackBar(scaffoldMessenger, amountError);
      return;
    }

    // if (paymentController.payment.type == TypesPayment.money && total >= kMinPurchaseAmountCard)
    // {
    if (context.mounted) {
      confirmPaymentResponse = await cartSummaryController.makePayment(
          context: context, money: amount, currency: kCoin);
    }

    if (!confirmPaymentResponse.success! ||
        !confirmPaymentResponse.isPaymentSuccessful()!) {
      scaffoldMessenger.showSnackBar(
          SnackBar(backgroundColor: kErrorColor, content: Text(s.errUnknown)));
      return;
    }
    // }

    int traceId = confirmPaymentResponse.traceId!;
    // Whether the card was charged: then a failed purchase leaves the amount
    // in the balance (it is not voided until step 12 of the payment cycle).
    bool charged = amount > 0;

    BuyMarketResponse response =
        await cartSummaryController.buy(typePayment, traceId);

    // 6003: the price changed between the quote and the purchase. The summary
    // shows the new one and nothing is bought until the customer accepts it.
    for (int attempt = 0;
        attempt < _maxPriceChanges &&
            response.codeError == CodeError.priceChanged &&
            response.quote != null;
        attempt++) {
      // The charge is now in the balance.
      await cartSummaryController.loadBalance();
      bool accepted = false;
      if (context.mounted) {
        accepted = await _confirmNewPrice(context, response.quote!.total);
      }
      cartSummaryController.markPriceSeen();
      if (!accepted) {
        if (charged) _showSnackBar(scaffoldMessenger, s.mChargeInBalance);
        return;
      }

      // "Pay by card": the balance, which already has the charge, may cover
      // the new total; otherwise the card is charged only the difference.
      if (typePayment == TypesPayment.money) {
        final double due = cartSummaryController.amountToCharge(typePayment);
        if (due > 0) {
          if (due < kMinPurchaseAmountCard) {
            _showSnackBar(
                scaffoldMessenger,
                _withChargeInBalance(
                    s,
                    s.errMinPurchaseAmountCard(kMinPurchaseAmountCard, kCoin),
                    charged));
            return;
          }
          ConfirmPaymentResponse difference = ConfirmPaymentResponse();
          if (context.mounted) {
            difference = await cartSummaryController.makePayment(
                context: context, money: due, currency: kCoin);
          }
          if (difference.success != true ||
              difference.isPaymentSuccessful() != true) {
            _showSnackBar(scaffoldMessenger,
                _withChargeInBalance(s, s.errUnknown, charged));
            return;
          }
          traceId = difference.traceId!;
          charged = true;
        }
      }

      response = await cartSummaryController.buy(typePayment, traceId);
    }

    if (!response.isCreated) {
      // The cart is kept (6004 already removed the unavailable products).
      if (response.codeError == CodeError.storeClosed) {
        // With 6002 the server did not touch the balance: the charge is voided
        // as decided for the rejected purchase.
        bool voided = await cartSummaryController.cancelPayment();
        _showSnackBar(scaffoldMessenger,
            '${s.errStoreClosedOrder} ${voided ? s.mChargeVoided : s.mChargeNotVoided}');
      } else if (response.codeError == CodeError.productsUnavailable) {
        iconCartController.count();
        _showSnackBar(scaffoldMessenger,
            _withChargeInBalance(s, s.mProductsUnavailable, charged));
      } else if (response.codeError == CodeError.priceChanged) {
        _showSnackBar(
            scaffoldMessenger, _withChargeInBalance(s, s.errUnknown, charged));
      } else {
        _showSnackBar(scaffoldMessenger, s.errUnknown);
      }
      await cartSummaryController.loadBalance();
      return;
    }

    navigator.popUntil((route) => route.isFirst);

    tabManController.currentScreen = 1;

    tab1Controller.load();
    tab2Controller.loadOrders();
    iconCartController.count();

    paymentController.isPaymentSelected = false;
  }

  String _withChargeInBalance(S s, String message, bool charged) =>
      charged ? '$message ${s.mChargeInBalance}' : message;

  // New purchase (cash; the credit covering the order; or a card for the
  // rest), with the codes of the contracts of steps 11 and 12 of the server.
  // True when the order was created; then the customer has been shown how
  // it is paid (and the receipt of the card).
  Future<bool> _checkout(
      BuildContext context,
      CartSummaryController cartSummaryController,
      int typePayment,
      CheckoutCard? card) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final iconCartController =
        Provider.of<IconCartController>(context, listen: false);
    final s = S.of(context);

    CheckoutResponse response =
        await cartSummaryController.checkout(typePayment, card: card);

    // 6003: nothing was saved. The summary shows the new price and the
    // purchase is sent again (same key) only after the customer accepts it.
    // The card kept in memory only saves typing it again.
    for (int attempt = 0;
        attempt < _maxPriceChanges &&
            response.codeError == CodeError.priceChanged &&
            response.quote != null;
        attempt++) {
      // With the context of the navigator: the summary may no longer be
      // mounted after other dialogs (see showPaymentSplitDialog).
      bool accepted = false;
      if (navigator.mounted) {
        accepted =
            await _confirmNewPrice(navigator.context, response.quote!.total);
      }
      cartSummaryController.markPriceSeen();
      if (!accepted) return false;
      // The new total may change what goes to the card.
      if (cartSummaryController.cardBelowMinimum(typePayment)) {
        _showSnackBar(scaffoldMessenger,
            _cardBelowMinimumMessage(s, cartSummaryController, typePayment));
        return false;
      }
      if (cartSummaryController.cardPart(typePayment) <= 0) {
        // The credit covers the new total: no card.
        card = null;
      } else if (card == null) {
        // The credit no longer covers it: the card is asked for now.
        card = await _askCard(navigator);
        if (card == null) return false;
      }
      response = await cartSummaryController.checkout(typePayment, card: card);
    }

    if (response.isCreated) {
      if (navigator.mounted) {
        await showCheckoutCreatedDialog(navigator.context, response);
      }
      return true;
    }

    if (response.codeError == CodeError.paymentInDoubt && !response.noAnswer) {
      // The order stays on the server waiting for an administrator, and the
      // controller emptied the cart: back to the main screen, so that it is
      // not paid again (decided 2026-11-29).
      if (navigator.mounted) {
        await showPaymentInDoubtDialog(navigator.context, response.orderId);
      }
      iconCartController.count();
      navigator.popUntil((route) => route.isFirst);
      return false;
    }

    if (response.noAnswer) {
      // With a card it is not known whether it was charged: the record of the
      // purchase stays, and the next "Pay" asks for its result first. In cash
      // the key stays saved: paying again the same purchase returns the order
      // if it was created.
      _showSnackBar(scaffoldMessenger,
          card != null ? s.mCardPaymentNoAnswer : s.mCheckoutNoAnswer);
    } else if (response.codeError == CodeError.cardRejected) {
      _showSnackBar(
          scaffoldMessenger,
          response.responseCode == null || response.responseCode!.isEmpty
              ? s.mCardRejected
              : s.mCardRejectedWithCode(response.responseCode!));
    } else if (response.codeError == CodeError.cardNotCharged) {
      _showSnackBar(scaffoldMessenger, s.mCardNotCharged);
    } else if (response.codeError == CodeError.cardBelowMinimum) {
      // The credit was read again: the summary shows the notice too.
      _showSnackBar(scaffoldMessenger,
          _cardBelowMinimumMessage(s, cartSummaryController, typePayment));
    } else if (response.codeError == CodeError.storeClosed) {
      _showSnackBar(scaffoldMessenger, s.mStoreClosedNoCharge);
      navigator.pop();
    } else if (response.codeError == CodeError.productsUnavailable) {
      // The summary already shows the notice of the removed products.
      iconCartController.count();
    } else if (response.codeError == CodeError.cardRequired) {
      // The credit was read again: the summary shows what is left to pay.
      _showSnackBar(scaffoldMessenger, s.mCreditNotEnough);
    } else {
      _showSnackBar(scaffoldMessenger, s.errUnknown);
    }
    return false;
  }

  // Opens the card form. The card lives only in memory during this purchase
  // attempt: it is never saved nor written to the logs. Null when the form
  // is closed without a card.
  Future<CheckoutCard?> _askCard(NavigatorState navigator) async {
    final Completer<CreditCardModel?> completer = Completer<CreditCardModel?>();
    await navigator.push(MaterialPageRoute(
        builder: (context) => CreditCard(completer: completer)));
    // Closed with the back button of the phone: the form did not answer.
    if (!completer.isCompleted) return null;
    try {
      final CreditCardModel? model = await completer.future;
      if (model == null) return null;
      return CheckoutCard(
          cardNumber: model.cardNumber,
          expiryDate: model.expiryDate,
          cvvCode: model.cvvCode,
          cardHolderName: model.cardHolderName);
    } catch (_) {
      return null;
    }
  }

  // Shows the new total of the order; true when the customer accepts it.
  Future<bool> _confirmNewPrice(BuildContext context, double total) async {
    final s = S.of(context);
    final bool? accepted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Text(
            s.mPriceChanged('${total.toStringAsFixed(kCoinDecimals)} $kCoin')),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(s.bCancel)),
          TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(s.bAccept)),
        ],
      ),
    );
    return accepted == true;
  }

  // Returns why the purchase cannot be made, or null when it can.
  String? _purchaseError(
      S s, CartSummaryController cartSummaryController, int typePayment) {
    if (cartSummaryController.products.isEmpty ||
        cartSummaryController.summaries.isEmpty ||
        cartSummaryController.total <= 0) {
      return s.mNothingToPay;
    }

    if (cartSummaryController.cardBelowMinimum(typePayment)) {
      return _cardBelowMinimumMessage(s, cartSummaryController, typePayment);
    }

    return null;
  }

  // Future<AddressModel?> _getAddress() async {
  //   return await DBProvider.db.loadAddress();
  // }

  void _showSnackBar(ScaffoldMessengerState scaffoldMessenger, String message) {
    scaffoldMessenger.showSnackBar(SnackBar(
      backgroundColor: kErrorColor,
      content: Text(message),
      duration: const Duration(seconds: 12),
    ));
  }

  Future<bool> _validateAddress(
      AddressDropdownController addressDropdownController,
      BuildContext context) async {
    AddressModel? address = await DBProvider.db.loadAddress();
    if (address == null ||
        address.id <= 0 ||
        address.id !=
            int.parse(addressDropdownController.dropdown.value.toString())) {
      return false;
    }
    return true;
  }
}

// "Pay" button fixed at the bottom of the summary, outside the part that
// scrolls: notices in the summary do not push it out of sight, and the
// Scaffold shows the messages (SnackBar) above it instead of over it. Hidden
// when the cart has no products left (nothing to pay).
class PayBar extends StatelessWidget {
  const PayBar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final paymentController = Provider.of<PaymentDropdownController>(context);
    final cartSummaryController = Provider.of<CartSummaryController>(context);
    if (cartSummaryController.products.isEmpty) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: const BodyCart()._paymentMethodButton(
          context, paymentController, cartSummaryController),
    );
  }
}

// _onPressedBuy(
//       BuildContext context,
//       PaymentDropdownController paymentController,
//       CartSummaryController cartSummaryController,
//       double total) async
//   {
//     ConfirmPaymentResponse confirmPaymentResponse = ConfirmPaymentResponse();

//     if (cartSummaryController.products.isEmpty) {
//       return;
//     }

//     if (paymentController.payment.type == TypesPayment.cash && total <= 0) {
//       return;
//     }

//     if (paymentController.payment.type == TypesPayment.money) {
//       if (cartSummaryController.money <= 0 && total <= 0) {
//         return;
//       }

//       if (total > 0 && total < kMinPurchaseAmountCard) {
//         ScaffoldMessenger.of(context).showSnackBar(SnackBar(
//           backgroundColor: kErrorColor,
//           duration: const Duration(seconds: 12),
//           content: Text(S
//               .of(context)
//               .errMinPurchaseAmountCard(kMinPurchaseAmountCard, kCoin)),
//         ));
//         return;
//       }
//     }

//     paymentController.isPaymentSelected = false;

//     final iconCartController = Provider.of<IconCartController>(context, listen: false);
//     final tabManController = Provider.of<TabManController>(context, listen: false);
//     final tab1Controller = Provider.of<Tab1Controller>(context, listen: false);
//     final tab2Controller = Provider.of<Tab2Controller>(context, listen: false);
//     final addressDropdownController = Provider.of<AddressDropdownController>(context, listen: false);
//     final navigator = Navigator.of(context);
//     final scaffoldMessenger = ScaffoldMessenger.of(context);
//     final s = S.of(context);

//     AddressModel? address = await DBProvider.db.loadAddress();

//     if (address == null || address.id <= 0) {
//       scaffoldMessenger.showSnackBar(SnackBar(
//           backgroundColor: kErrorColor, content: Text(s.bSelectAddress)));
//       return;
//     }

//     if (address.id !=
//         int.parse(addressDropdownController.dropdown.value.toString())) {
//       scaffoldMessenger.showSnackBar(SnackBar(backgroundColor: kErrorColor, content: Text(s.bSelectAddress)));
//       if (kDebugMode) {
//         print('Serious error. Address does not correspond');
//       }
//       return;
//     }

//     if (paymentController.payment.type == TypesPayment.money &&
//         total >= kMinPurchaseAmountCard) {
//       if (context.mounted) {
//         confirmPaymentResponse = await cartSummaryController.makePayment(
//             context: context, money: total, currency: kCoin);
//       }

//       if (!confirmPaymentResponse.success! ||
//           !confirmPaymentResponse.isPaymentSuccessful()!) {
//         scaffoldMessenger.showSnackBar(SnackBar(
//             backgroundColor: kErrorColor, content: Text(s.errUnknown)));
//         return;
//       }
//     }

//     bool response = await cartSummaryController.buy(
//         paymentController.payment.type, confirmPaymentResponse.traceId);

//     if (!response) {
//       scaffoldMessenger.showSnackBar(
//           SnackBar(backgroundColor: kErrorColor, content: Text(s.errUnknown)));
//       return;
//     }

//     navigator.popUntil((route) => route.isFirst);

//     tabManController.currentScreen = 1;

//     tab1Controller.load();
//     tab2Controller.loadOrders();
//     iconCartController.count();

//     paymentController.isPaymentSelected = false;
//   }
