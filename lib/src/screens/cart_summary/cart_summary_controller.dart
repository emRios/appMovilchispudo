import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_credit_card/credit_card_model.dart';
//import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:planck/constants/code_error_constant.dart';
import 'package:planck/constants/constants.dart';
import 'package:planck/constants/types_constant.dart';
import 'package:planck/src/models/address_model.dart';
import 'package:planck/src/models/balance_model.dart';
import 'package:planck/src/models/buy_market_response.dart';
import 'package:planck/src/models/cart_summary_model.dart';
import 'package:planck/src/models/checkout_model.dart';
import 'package:planck/src/models/delivery_cost_response.dart';
import 'package:planck/src/models/fee_model.dart';
import 'package:planck/src/models/product_model.dart';
import 'package:planck/src/models/quote_model.dart';
import 'package:planck/src/provider/card_attempt_store.dart';
import 'package:planck/src/provider/db_provider.dart';
import 'package:planck/src/provider/preferences_provider.dart';
import 'package:planck/src/provider/purchase_key_store.dart';
import 'package:planck/src/screens/cart_summary/checkout_attempt.dart';
import 'package:planck/src/services/balance_service.dart';
import 'package:planck/src/services/market_service.dart';
import 'package:planck/src/services/payment_service.dart';
import 'package:planck/src/widgets/credit_card/CreditCardWidget.dart';

import '../../models/confirmPayment_model.dart';
import '../../services/pdfGenerator.dart';
//import 'package:planck/src/widgets/credit_card/credit_card_model.dart';

// Result of quoting again right before charging.
enum QuoteCheck { samePrice, priceChanged, productsRemoved, storeClosed, failed }

// What a long wait of the summary is for (step 14): charging the card, or
// asking for the result of the previous purchase with a card.
enum CardWait { none, charging, checking }

// Times the quote is asked again after removing unavailable products.
const int _maxQuoteAttempts = 3;

class CartSummaryController extends ChangeNotifier {
  final MarketService marketService = MarketService();

  // The cart has the products of a single company: at most one summary, with
  // the store that takes the order and the quote of the server.
  final List<CartSummaryModel> _summaries = [];
  double _money = 0.0;
  double get money => _money;

  set money(double money) {
    _money = money;
    notifyListeners();
  }

  bool _inAsyncCall = false;

  CartSummaryController() {
    load();
  }

  List<CartSummaryModel> get summaries => _summaries;

  CartSummaryModel? get summary => _summaries.isEmpty ? null : _summaries.first;

  bool get inAsyncCall => _inAsyncCall;

  set inAsyncCall(bool asyncCall) {
    _inAsyncCall = asyncCall;
    notifyListeners();
  }

  load() async {
    inAsyncCall = true;
    await loadDeliveryFee();
    await loadBalance();
    inAsyncCall = false;
  }

  List<ProductModel> _products = [];

  List<ProductModel> get products => _products;

  List<int> _companyIds() {
    List<int> companyIds = [];
    for (var product in products) {
      if (!companyIds.contains(product.companyId)) {
        companyIds.add(product.companyId);
      }
    }
    return companyIds;
  }

  int _deliveryCodeError = CodeError.none;

  // CodeError.none when the summary has its quote; otherwise the reason
  // (CodeError.noStoresAvailable when the store of the cart is closed).
  int get deliveryCodeError => _deliveryCodeError;

  bool _hasSeveralCompanies = false;

  // Carts saved before the cart of a single company: nothing can be paid
  // until only the products of one company are left.
  bool get hasSeveralCompanies => _hasSeveralCompanies;

  bool _productsRemoved = false;

  // Some products could no longer be sold and left the cart (6004).
  bool get productsRemoved => _productsRemoved;

  // Total of the quote that the customer saw in the summary.
  double? _shownTotal;

  // Nothing is charged without the quote of the server.
  bool get canPay =>
      _deliveryCodeError == CodeError.none &&
      !_hasSeveralCompanies &&
      summary?.quote != null;

  loadDeliveryFee() async {
    _productsRemoved = false;
    await _loadSummary();
  }

  // Loads the cart, keeps the store with the lowest fee and asks for the
  // quote. Unavailable products leave the cart and the quote is asked again.
  Future<void> _loadSummary() async {
    for (int attempt = 0; attempt < _maxQuoteAttempts; attempt++) {
      _products = await DBProvider.db.loadProducts();
      _address = await DBProvider.db.loadAddress();
      _deliveryCodeError = CodeError.none;
      _summaries.clear();
      _shownTotal = null;
      _hasSeveralCompanies = _companyIds().length > 1;
      if (_address == null || _products.isEmpty || _hasSeveralCompanies) {
        return;
      }

      DeliveryCostResponse response = await marketService.deliveryCostResponse(
          _companyIds().join(','), _address!.location.x, _address!.location.y);
      FeeModel? fee = FeeModel.cheapest(response.fees);
      if (fee == null) {
        _deliveryCodeError = response.codeError == CodeError.none
            ? CodeError.noStoresAvailable
            : response.codeError;
        return;
      }

      CartSummaryModel cartSummary =
          CartSummaryModel(fee: fee, products: _products);
      QuoteResponse quote = await marketService.quote(cartSummary, _address!);
      if (quote.isOk) {
        cartSummary.quote = quote.quote;
        _summaries.add(cartSummary);
        _shownTotal = quote.quote!.total;
        return;
      }
      if (quote.codeError == CodeError.productsUnavailable &&
          await _removeProducts(quote.productIds)) {
        _productsRemoved = true;
        continue;
      }
      _deliveryCodeError = quote.codeError == CodeError.storeClosed
          ? CodeError.noStoresAvailable
          : CodeError.unknown;
      return;
    }
    _deliveryCodeError = CodeError.unknown;
  }

  // Removes from the cart the products that cannot be sold. False when none
  // of them was in the cart (asking again would give the same answer).
  Future<bool> _removeProducts(List<int> productIds) async {
    bool removed = false;
    for (var product in _products) {
      if (productIds.contains(product.id)) {
        await DBProvider.db.deleteProduct(product);
        removed = true;
      }
    }
    return removed;
  }

  AddressModel? _address;

  static int _cents(double? amount) => ((amount ?? 0) * 100).round();

  // Quotes again right before charging (the price, the store or the products
  // may have changed since the summary loaded). With a new price, the summary
  // shows it and nothing is charged until the customer accepts it.
  Future<QuoteCheck> requote() async {
    final CartSummaryModel? current = summary;
    if (_address == null || current == null) return QuoteCheck.failed;
    inAsyncCall = true;
    QuoteCheck check;
    QuoteResponse response = await marketService.quote(current, _address!);
    if (response.isOk) {
      current.quote = response.quote;
      check = _cents(response.quote!.total) == _cents(_shownTotal)
          ? QuoteCheck.samePrice
          : QuoteCheck.priceChanged;
    } else if (response.codeError == CodeError.productsUnavailable &&
        await _removeProducts(response.productIds)) {
      await _loadSummary();
      _productsRemoved = true;
      check = QuoteCheck.productsRemoved;
    } else if (response.codeError == CodeError.storeClosed) {
      check = QuoteCheck.storeClosed;
    } else {
      check = QuoteCheck.failed;
    }
    inAsyncCall = false;
    return check;
  }

  // The customer was shown the new price (accepted or not): it becomes the
  // price they saw.
  void markPriceSeen() {
    _shownTotal = summary?.quote?.total;
    notifyListeners();
  }

  // Only the products of an order that was created leave the cart. With 6003
  // the summary takes the new quote (it is bought again only after the
  // customer accepts it); with 6004 the products leave the cart.
  Future<BuyMarketResponse> buy(int typePayment, int traceId) async {
    final CartSummaryModel? current = summary;
    if (_address == null || current == null || current.quote == null) {
      return BuyMarketResponse(codeError: CodeError.unknown);
    }
    inAsyncCall = true;
    BuyMarketResponse response =
        await marketService.buy(current, _address!, typePayment, traceId);
    if (response.isCreated) {
      await DBProvider.db.deleteProductByCompany(current.fee.companyId);
    } else if (response.codeError == CodeError.priceChanged &&
        response.quote != null) {
      current.quote = response.quote;
    } else if (response.codeError == CodeError.productsUnavailable &&
        await _removeProducts(response.productIds)) {
      await _loadSummary();
      _productsRemoved = true;
    }
    inAsyncCall = false;
    return response;
  }

  final PurchaseKeyStore _purchaseKeys = PurchaseKeyStore();
  final CardAttemptStore _cardAttempts = CardAttemptStore();

  // New purchase in a single request (POST client/market/checkout): cash,
  // "pay by card" with the credit covering the whole order, or with a card
  // for what the credit does not cover (step 14). Like buy(): only an order
  // that was created empties the cart; with 6003 the summary takes the new
  // quote, with 6004 the products leave the cart, and with 6005, 6007, 6008
  // and 6009 the credit is read again (it may have changed, or the server
  // gave it back).
  //
  // With a card, the purchase (without the card) is saved on the phone with
  // its key before each request, and cleared only with a final answer
  // (settlesCardAttempt): see checkCardAttempt.
  Future<CheckoutResponse> checkout(int typePayment,
      {CheckoutCard? card}) async {
    final CartSummaryModel? current = summary;
    if (_address == null || current == null || current.quote == null) {
      return CheckoutResponse(codeError: CodeError.unknown);
    }
    if (card != null) _cardWait = CardWait.charging;
    inAsyncCall = true;
    final int userId = PreferencesProvider().user.id;
    final bool credit = typePayment != TypesPayment.cash && _useCredit;
    final String purchase = PurchaseKeyStore.purchaseOf(
        userId,
        current.fee.storeId,
        typePayment,
        current.products.map((p) => MapEntry(p.id, p.number)),
        address: _address!.address,
        latitude: _address!.location.x,
        longitude: _address!.location.y);
    CheckoutResponse response =
        await sendCheckout(_purchaseKeys, purchase, (purchaseKey) async {
      if (card != null) {
        await _cardAttempts.save(userId, purchaseKey,
            current.checkoutJson(_address!, typePayment, credit, purchaseKey));
      }
      return marketService.checkout(
          current, _address!, typePayment, credit, purchaseKey,
          card: card);
    });
    if (card != null && settlesCardAttempt(response)) {
      await _cardAttempts.clear(userId);
    }
    final bool inDoubt =
        response.codeError == CodeError.paymentInDoubt && !response.noAnswer;
    if (response.isCreated || inDoubt) {
      // In doubt, the order stays on the server waiting for an
      // administrator: the cart is emptied so it is not paid again (decided
      // 2026-11-29).
      await DBProvider.db.deleteProductByCompany(current.fee.companyId);
    } else if (response.codeError == CodeError.priceChanged &&
        response.quote != null) {
      current.quote = response.quote;
    } else if (response.codeError == CodeError.productsUnavailable &&
        await _removeProducts(response.productIds)) {
      await _loadSummary();
      _productsRemoved = true;
    } else if (const [
      CodeError.cardRequired,
      CodeError.cardBelowMinimum,
      CodeError.cardRejected,
      CodeError.cardNotCharged,
    ].contains(response.codeError)) {
      await loadBalance();
    }
    _cardWait = CardWait.none;
    inAsyncCall = false;
    return response;
  }

  CardWait _cardWait = CardWait.none;

  // What the loading is waiting for, so the summary can say it: charging
  // the card, or asking for the result of the previous purchase with a card
  // (both can take minutes).
  CardWait get cardWait => _cardWait;

  // Before a new payment: the result of the purchase with a card that was
  // saved on the phone without a final answer (checkCardAttempt). When it
  // was created, the products of its company leave the cart if they are
  // still there.
  Future<CardAttemptCheck> checkPendingCardAttempt() async {
    _cardWait = CardWait.checking;
    inAsyncCall = true;
    final CardAttemptCheck check = await checkCardAttempt(_cardAttempts,
        PreferencesProvider().user.id, marketService.repeatCheckout);
    if (check.state == CardAttemptState.created && summary != null) {
      final int? storeId = check.response?.quote?.storeId;
      if (storeId == summary!.fee.storeId) {
        await DBProvider.db.deleteProductByCompany(summary!.fee.companyId);
      }
    }
    _cardWait = CardWait.none;
    inAsyncCall = false;
    return check;
  }

  bool _paying = false;

  // A payment is going on (from "Pay" until its last answer): "Pay" cannot
  // be pressed again, not even before the loading starts.
  bool get paying => _paying;

  // False when a payment is already going on.
  bool startPaying() {
    if (_paying) return false;
    _paying = true;
    notifyListeners();
    return true;
  }

  void endPaying() {
    _paying = false;
    notifyListeners();
  }

  bool _useCredit = true;

  // Credit switch, on by default each time the summary opens. Cash never uses
  // the credit, whatever the switch says.
  bool get useCredit => _useCredit;

  set useCredit(bool useCredit) {
    _useCredit = useCredit;
    notifyListeners();
  }

  // Credit that the purchase will use: none in cash or with the switch off;
  // otherwise the credit, up to the total.
  double creditToUse(int typePayment) => creditToUseFor(
      typePayment: typePayment,
      useCredit: _useCredit,
      credit: money,
      total: total);

  // What is left to pay after the credit: in cash, the whole total to the
  // deliveryman; with "pay by card", what the card is charged.
  double remainingToPay(int typePayment) => remainingToPayFor(
      typePayment: typePayment,
      useCredit: _useCredit,
      credit: money,
      total: total);

  // Whether the purchase goes by the new route: since step 14, always (cash
  // and "pay by card").
  bool usesCheckout(int typePayment) => usesCheckoutFor(
      typePayment: typePayment,
      useCredit: _useCredit,
      credit: money,
      total: total);

  // What the card is charged: with the switch off, the whole total; with it
  // on, what the credit does not cover.
  double cardPart(int typePayment) => cardPartFor(
      typePayment: typePayment,
      useCredit: _useCredit,
      credit: money,
      total: total);

  // The part of the card is above 0 and below 1 quetzal: it is not sent.
  bool cardBelowMinimum(int typePayment) => cardBelowMinimumFor(
      typePayment: typePayment,
      useCredit: _useCredit,
      credit: money,
      total: total);

  // Total of the server quote.
  double get total => summary?.total ?? 0;

  // What the card is charged: with "pay by card", the part of the total that
  // the balance does not cover; otherwise the whole total.
  double amountToCharge(int typePayment) {
    double amount = double.parse(total.toStringAsFixed(kCoinDecimals));
    if (typePayment == TypesPayment.money) {
      amount = amount - money;
      if (amount < 0) amount = 0;
      amount = double.parse(amount.toStringAsFixed(kCoinDecimals));
    }
    return amount;
  }

  final BalanceService balanceService = BalanceService();

  loadBalance() async {
    BalanceModel? balance = await balanceService.getBalance();
    if (balance == null) return;
    // Without credit the switch is not shown: it goes back to on.
    if (balance.money <= 0) _useCredit = true;
    money = balance.money;
  }

  final PaymentService paymentService = PaymentService();

  int? _paymentId;

  Future<bool> cancelPayment() async {
    if (_paymentId == null) return false;
    return await paymentService.cancel(_paymentId!);
  }

  Future<ConfirmPaymentResponse> makePayment(
      {required BuildContext context,
      required double money,
      required String currency}) async {
    ConfirmPaymentResponse paymentResponse = ConfirmPaymentResponse();
    _paymentId = null;
    try {
      inAsyncCall = true;
      // final navigator = Navigator.of(context);

      Map<String, dynamic>? paymentIntentData =
          await paymentService.payment(products, money, currency);

      if (paymentIntentData != null &&
          paymentIntentData.containsKey('response') &&
          context.mounted &&
          paymentIntentData.containsKey('id')) {
        _paymentId = paymentIntentData['id'];
        paymentResponse =
            await displayPaymentSheet(context, paymentIntentData['id'], money);

        if (!paymentResponse.isPaymentSuccessful()!) {
          paymentResponse.success = false;
          paymentResponse.traceId = null;
        }

        return paymentResponse;
      } else {
        inAsyncCall = false;
      }
    } catch (error) {
      inAsyncCall = false;
      if (kDebugMode) {
        print("CartSummaryController makePayment :$error");
      }
    }

    paymentResponse.success = false;
    paymentResponse.traceId = null;
    return paymentResponse;
  }

  Future<ConfirmPaymentResponse> displayPaymentSheet(
      BuildContext context, int paymentId, double money) async {
    Completer<CreditCardModel?> completer = Completer<CreditCardModel?>();
    ConfirmPaymentResponse confirmPaymentResponse = ConfirmPaymentResponse();

    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              CreditCard(completer: completer), // Llamada al widget CreditCard
        ),
      );

      final creditCardModel = await completer.future;

      if (creditCardModel != null) {
        confirmPaymentResponse =
            await paymentService.confirm(paymentId, creditCardModel, money);

        if (!confirmPaymentResponse.isPaymentSuccessful()!) {
          confirmPaymentResponse.success = false;
          confirmPaymentResponse.traceId = null;
        } else {
          if (context.mounted) {
            generateReceiptInBackground(
                money,
                creditCardModel.cardHolderName,
                creditCardModel.cardNumber,
                confirmPaymentResponse.retrievalRefNo!,
                confirmPaymentResponse.authIdResponse!,
                confirmPaymentResponse.traceId!,
                context);
          }
        }

        return confirmPaymentResponse;
      }
    } on Exception catch (error) {
      if (kDebugMode) {
        print(
            "CartSummaryController displayPaymentSheet error Unforeseen :$error");
      }
    } catch (error) {
      if (kDebugMode) {
        print("CartSummaryController displayPaymentSheet error :$error");
      }
    } finally {
      inAsyncCall = false;
    }

    paymentService.cancel(paymentId);

    confirmPaymentResponse.success = false;
    confirmPaymentResponse.traceId = null;
    return confirmPaymentResponse;
  }

  void generateReceiptInBackground(
      double amount, // Monto de
      String cardHolderName, // N
      String cardNumber, //enmasc
      String retrievalRefNo, // N
      String authIdResponse, // N
      int systemsTraceNo, // N
      BuildContext context) async {
    final pdfGenerator = PdfGenerator();

    // Lanza el proceso asíncrono sin bloquear el flujo
    await Future.microtask(() async {
      await pdfGenerator.askToDownloadPdf(
          'NeoNet',
          amount,
          cardHolderName, // Pasa el nombre real del cliente
          cardNumber,
          retrievalRefNo,
          authIdResponse,
          '20240528',
          systemsTraceNo,
          context);
    });
  }
}
