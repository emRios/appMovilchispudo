import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_credit_card/credit_card_model.dart';
//import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:planck/constants/code_error_constant.dart';
import 'package:planck/src/models/address_model.dart';
import 'package:planck/src/models/balance_model.dart';
import 'package:planck/src/models/buy_cart_result.dart';
import 'package:planck/src/models/buy_market_response.dart';
import 'package:planck/src/models/cart_summary_model.dart';
import 'package:planck/src/models/delivery_cost_response.dart';
import 'package:planck/src/models/fee_model.dart';
import 'package:planck/src/models/product_model.dart';
import 'package:planck/src/provider/db_provider.dart';
import 'package:planck/src/services/balance_service.dart';
import 'package:planck/src/services/market_service.dart';
import 'package:planck/src/services/payment_service.dart';
import 'package:planck/src/widgets/credit_card/CreditCardWidget.dart';

import '../../models/confirmPayment_model.dart';
import '../../services/pdfGenerator.dart';
//import 'package:planck/src/widgets/credit_card/credit_card_model.dart';

class CartSummaryController extends ChangeNotifier {
  final MarketService marketService = MarketService();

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

  // CodeError.none when the delivery cost was obtained; otherwise the reason
  // (CodeError.noStoresAvailable when no store of the cart is open).
  int get deliveryCodeError => _deliveryCodeError;

  // Some stores of the cart are left out of the summary because the server
  // only returns the fees of the stores that can take the order.
  bool get hasOmittedStores =>
      _summaries.isNotEmpty && _summaries.length < _companyIds().length;

  loadDeliveryFee() async {
    _products = await DBProvider.db.loadProducts();
    _address = await DBProvider.db.loadAddress();
    _deliveryCodeError = CodeError.none;
    if (_address == null) {
      _summaries.clear();
      return;
    }
    DeliveryCostResponse response = await marketService.deliveryCostResponse(
        _companyIds().join(','), _address!.location.x, _address!.location.y);
    _deliveryCodeError = response.codeError;
    _summaries.clear();
    for (var fee in response.fees) {
      _summaries.add(CartSummaryModel(
          fee: fee,
          products:
              products.where((pr) => pr.companyId == fee.companyId).toList()));
    }
  }

  AddressModel? _address;

  // Checks again, right before charging, that every store of the summary can
  // still take the order (the store may have closed since the summary loaded).
  Future<bool> areStoresAvailable() async {
    if (_address == null || _summaries.isEmpty) return false;
    List<FeeModel> fees = await marketService.deliveryCost(
        _companyIds().join(','), _address!.location.x, _address!.location.y);
    return _summaries.every(
        (summary) => fees.any((fee) => fee.storeId == summary.fee.storeId));
  }

  // Only the products of the orders that were created leave the cart.
  Future<BuyCartResult> buy(int typePayment, int? traceId) async {
    BuyCartResult result = BuyCartResult();
    if (_address == null) {
      _summaries.clear();
      return result;
    }
    inAsyncCall = true;
    for (var cartSummary in _summaries) {
      BuyMarketResponse response = await marketService.buy(
          cartSummary, _address!, typePayment, traceId!);
      if (response.isCreated) {
        result.created++;
        await DBProvider.db.deleteProductByCompany(cartSummary.fee.companyId);
      } else {
        result.failedCodeErrors.add(response.codeError);
      }
    }
    inAsyncCall = false;
    return result;
  }

  double get total {
    double total = 0.0;
    for (var summary in summaries) {
      total += summary.total;
    }
    return total;
  }

  final BalanceService balanceService = BalanceService();

  loadBalance() async {
    BalanceModel? balance = await balanceService.getBalance();
    if (balance == null) return;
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
