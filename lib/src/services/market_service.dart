import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:planck/constants/code_error_constant.dart';
import 'package:planck/constants/constants.dart';
import 'package:planck/src/models/address_model.dart';
import 'package:planck/src/models/buy_market_response.dart';
import 'package:planck/src/models/cart_summary_model.dart';
import 'package:planck/src/models/category_model.dart';
import 'package:planck/src/models/checkout_model.dart';
import 'package:planck/src/models/company_model.dart';
import 'package:planck/src/models/delivery_cost_response.dart';
import 'package:planck/src/models/fee_model.dart';
import 'package:planck/src/models/market_companies_response.dart';
import 'package:planck/src/models/order_model.dart';
import 'package:planck/src/models/product_model.dart';
import 'package:planck/src/models/quote_model.dart';
import 'package:planck/src/provider/preferences_provider.dart';

const _urlCompanies = 'client/market/companies';
const _urlCategories = 'client/market/categories';
const _urlProducts = 'client/market/products/company';
const _urlOrders = 'client/market/orders';
const _urlOrder = 'client/market/order/';
const _urlDeliveryCost = 'client/market/delivery-cost/companies';
const _urlBuy = 'client/market/buy';
const _urlQuote = 'client/market/quote';
const _urlQualify = 'client/market/qualify';
const _urlCheckout = 'client/market/checkout';

// Time the new purchase waits for the answer of the server in cash or with
// the credit covering the order: they answer at once.
const Duration kCheckoutTimeout = Duration(seconds: 30);

// Time the new purchase waits when it carries a card (step 14 of the payment
// cycle). A sale without answer takes 60 seconds plus a reversal that may
// wait 60 more, and in rare cases a void: about 3 minutes. The contract of
// step 12 asks for at least 2 minutes and recommends 200 seconds.
const Duration kCardCheckoutTimeout = Duration(seconds: 200);

class MarketService {
  // newClient lets the tests answer the requests (quote, purchase and
  // delivery cost) without a server.
  MarketService(
      {http.Client Function()? newClient,
      this.checkoutTimeout = kCheckoutTimeout,
      this.cardCheckoutTimeout = kCardCheckoutTimeout})
      : _newClient = newClient ?? http.Client.new;

  final http.Client Function() _newClient;

  final Duration checkoutTimeout;

  final Duration cardCheckoutTimeout;

  final prefs = PreferencesProvider();

  Future<List<OrderModel>> getOrders() async {
    List<OrderModel> orders = [];
    var client = http.Client();
    try {
      final resp = await client.get(
        Uri.parse('$kDomain$_urlOrders'),
        headers: {
          'Authorization': 'Bearer ${prefs.token}',
        },
      );
      if (resp.statusCode != 200) return orders;
      Map<String, dynamic> decodedResp = json.decode(resp.body);
      for (var item in decodedResp['orders']) {
        orders.add(OrderModel.fromJson(item));
      }
    } catch (err) {
      if (kDebugMode) {
        print('MarketService getOrders: $err');
      }
    } finally {
      client.close();
    }
    return orders;
  }

  Future<OrderModel> getOrder(OrderModel order) async {
    var client = http.Client();
    try {
      final resp = await client.get(
        Uri.parse('$kDomain$_urlOrder${order.id}'),
        headers: {'Authorization': 'Bearer ${prefs.token}'},
      );
      if (resp.statusCode != 200) return order;
      Map<String, dynamic> decodedResp = json.decode(resp.body);
      return OrderModel.fromJson(decodedResp['order']);
    } catch (err) {
      if (kDebugMode) {
        print('MarketService getOrders: $err');
      }
    } finally {
      client.close();
    }
    return order;
  }

  // companyIds example 1,2,3
  Future<List<FeeModel>> deliveryCost(
      String companyIds, double lt, double lg) async {
    DeliveryCostResponse response =
        await deliveryCostResponse(companyIds, lt, lg);
    return response.fees;
  }

  Future<DeliveryCostResponse> deliveryCostResponse(
      String companyIds, double lt, double lg) async {
    DeliveryCostResponse response =
        DeliveryCostResponse(codeError: CodeError.unknown);
    var client = _newClient();
    try {
      final resp = await client.get(
        Uri.parse(
            '$kDomain$_urlDeliveryCost/$companyIds?longitude=$lg&latitude=$lt'),
        headers: {'Authorization': 'Bearer ${prefs.token}'},
      );
      final decodedResp = json.decode(resp.body);
      if (resp.statusCode != 200) {
        if (decodedResp is Map && decodedResp['codeError'] is int) {
          response.codeError = decodedResp['codeError'];
        }
        return response;
      }
      List<FeeModel> fees = [];
      for (var item in decodedResp['fees']) {
        fees.add(FeeModel.fromJson(item));
      }
      response = DeliveryCostResponse(fees: fees);
    } catch (err) {
      if (kDebugMode) {
        print('MarketService deliveryCost: $err');
      }
    } finally {
      client.close();
    }
    return response;
  }

  Future<MarketCompaniesResponse> getCompanies(
      CategoryModel selectedCategory, double lt, double lg) async {
    List<ProductModel> products = [];
    List<CompanyModel> companies = [];

    final String param =
        selectedCategory.id > 0 ? '&categoryId=${selectedCategory.id}' : '';
    var client = http.Client();
    try {
      final resp = await client.get(
        Uri.parse('$kDomain$_urlCompanies?longitude=$lg&latitude=$lt$param'),
      );
      if (resp.statusCode != 200) {
        return MarketCompaniesResponse(
            companies: companies, products: products);
      }
      Map<String, dynamic> decodedResp = json.decode(resp.body);

      for (var item in decodedResp['companies']) {
        companies.add(CompanyModel.fromJson(item));
      }

      for (var item in decodedResp['products']) {
        products.add(ProductModel.fromJson(item));
      }

      return MarketCompaniesResponse(companies: companies, products: products);
    } catch (err) {
      if (kDebugMode) {
        print('MarketService getCompanies: $err');
      }
    } finally {
      client.close();
    }
    return MarketCompaniesResponse(companies: companies, products: products);
  }

  Future<List<CategoryModel>> getCategories(double lt, double lg) async {
    List<CategoryModel> categories = [];
    var client = http.Client();
    try {
      final resp = await client.get(
        Uri.parse('$kDomain$_urlCategories?longitude=$lg&latitude=$lt'),
      );
      if (resp.statusCode != 200) return categories;
      Map<String, dynamic> decodedResp = json.decode(resp.body);
      for (var item in decodedResp['categories']) {
        categories.add(CategoryModel.fromJson(item));
      }
    } catch (err) {
      if (kDebugMode) {
        print('MarketService getCategories: $err');
      }
    } finally {
      client.close();
    }
    return categories;
  }

  Future<List<ProductModel>> getProducts(int companyId) async {
    List<ProductModel> products = [];
    var client = http.Client();
    try {
      final resp = await client.get(
        Uri.parse('$kDomain$_urlProducts/$companyId'),
      );
      if (resp.statusCode != 200) return products;
      Map<String, dynamic> decodedResp = json.decode(resp.body);

      for (var item in decodedResp['products']) {
        products.add(ProductModel.fromJson(item));
      }
    } catch (err) {
      if (kDebugMode) {
        print('MarketService getProducts: $err');
      }
    } finally {
      client.close();
    }
    return products;
  }

  Future<BuyMarketResponse> buy(CartSummaryModel cartSummary,
      AddressModel address, int payment, int traceId) async {
    BuyMarketResponse buyResponse =
        BuyMarketResponse(codeError: CodeError.unknown);
    var client = _newClient();
    try {
      final resp = await client.post(Uri.parse('$kDomain$_urlBuy'),
          headers: {
            'Authorization': 'Bearer ${prefs.token}',
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: cartSummary.toHttpBodyPaymentBuy(address, payment, traceId));
      if (resp.statusCode == 200 || resp.statusCode == 201) {
        return BuyMarketResponse(isCreated: true);
      }
      final decodedResp = json.decode(resp.body);
      if (decodedResp is Map && decodedResp['codeError'] is int) {
        buyResponse = BuyMarketResponse(
            codeError: decodedResp['codeError'],
            quote: QuoteModel.tryParse(decodedResp['quote']),
            productIds: readProductIds(decodedResp['productIds']));
      }
    } catch (err) {
      if (kDebugMode) {
        print('MarketService buy: $err');
      }
    } finally {
      client.close();
    }
    return buyResponse;
  }

  // New purchase in a single request: cash, paid with the client credit when
  // it covers the whole order, or with a card for what the credit does not
  // cover (then it waits cardCheckoutTimeout). Without a readable answer,
  // noAnswer is true: the order may have been created, and repeating the
  // request with the same purchase key returns its result without creating
  // another order or charging twice. The card is never logged.
  Future<CheckoutResponse> checkout(CartSummaryModel cartSummary,
          AddressModel address, int payment, bool useCredit, String purchaseKey,
          {CheckoutCard? card}) =>
      _postCheckout(
          cartSummary.toHttpBodyCheckout(
              address, payment, useCredit, purchaseKey,
              card: card),
          card == null ? checkoutTimeout : cardCheckoutTimeout);

  // Sends again a purchase saved on the phone (without the card), to learn
  // the result of its key (checkCardAttempt). It carries no card, so it never
  // charges: a known key returns its result, an unknown one a rejection.
  Future<CheckoutResponse> repeatCheckout(Map<String, dynamic> purchase) =>
      _postCheckout(jsonEncode(purchase), checkoutTimeout);

  Future<CheckoutResponse> _postCheckout(Object body, Duration timeout) async {
    var client = _newClient();
    try {
      final resp = await client
          .post(Uri.parse('$kDomain$_urlCheckout'),
              headers: {
                'Authorization': 'Bearer ${prefs.token}',
                'Content-Type': 'application/json; charset=UTF-8',
              },
              body: body)
          .timeout(timeout);
      dynamic decodedResp;
      try {
        decodedResp = json.decode(resp.body);
      } catch (_) {
        decodedResp = null;
      }
      if (resp.statusCode == 200 || resp.statusCode == 201) {
        // Created, but the order cannot be read: repeating it with the same
        // key returns the same order.
        return CheckoutResponse.tryParseCreated(decodedResp) ??
            CheckoutResponse(codeError: CodeError.unknown, noAnswer: true);
      }
      if (decodedResp is Map && decodedResp['codeError'] is int) {
        return CheckoutResponse.rejected(decodedResp);
      }
      return CheckoutResponse(codeError: CodeError.unknown);
    } catch (err) {
      // Time out or no network: the order may have been created. Only the
      // kind of error is printed, never the request.
      if (kDebugMode) {
        print('MarketService checkout: ${err.runtimeType}');
      }
      return CheckoutResponse(codeError: CodeError.unknown, noAnswer: true);
    } finally {
      client.close();
    }
  }

  // Asks the server for the price of the order. It neither writes nor
  // charges anything.
  Future<QuoteResponse> quote(
      CartSummaryModel cartSummary, AddressModel address) async {
    QuoteResponse quoteResponse = QuoteResponse(codeError: CodeError.unknown);
    var client = _newClient();
    try {
      final resp = await client.post(Uri.parse('$kDomain$_urlQuote'),
          headers: {
            'Authorization': 'Bearer ${prefs.token}',
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: cartSummary.toHttpBodyQuote(address));
      final decodedResp = json.decode(resp.body);
      if (resp.statusCode == 200 || resp.statusCode == 201) {
        QuoteModel? quote = QuoteModel.tryParse(decodedResp);
        if (quote != null) return QuoteResponse(quote: quote);
        return quoteResponse;
      }
      if (decodedResp is Map && decodedResp['codeError'] is int) {
        quoteResponse = QuoteResponse(
            codeError: decodedResp['codeError'],
            productIds: readProductIds(decodedResp['productIds']));
      }
    } catch (err) {
      if (kDebugMode) {
        print('MarketService quote: $err');
      }
    } finally {
      client.close();
    }
    return quoteResponse;
  }

  Future<bool> qualify(OrderModel order) async {
    var client = http.Client();
    try {
      final resp =
          await client.patch(Uri.parse('$kDomain$_urlQualify/${order.id}'),
              headers: {
                'Authorization': 'Bearer ${prefs.token}',
                'Content-Type': 'application/json; charset=UTF-8',
              },
              body: jsonEncode({"scoreClient": order.scoreClient}));
      if (resp.statusCode == 200) return true;
    } catch (err) {
      if (kDebugMode) {
        print('MarketService deliveryCost: $err');
      }
    } finally {
      client.close();
    }
    return false;
  }
}
