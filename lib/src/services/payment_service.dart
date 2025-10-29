import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_credit_card/credit_card_model.dart';
import 'package:http/http.dart' as http;
import 'package:planck/constants/constants.dart';
import 'package:planck/src/models/product_model.dart';
import 'package:planck/src/provider/preferences_provider.dart';
import 'package:planck/src/models/confirmPayment_model.dart';

const _urlPayment = 'client/payments/payment';
const _urlConfirm = 'client/payments/confirm';
const _urlCancel = 'client/payments/cancel';

class PaymentService {
  final prefs = PreferencesProvider();

  get err => null;

  Future<Map<String, dynamic>?> payment(
      List<ProductModel> products, double money, String currency) async {
    var client = http.Client();
    try {
      final resp = await client.post(
        Uri.parse('$kDomain$_urlPayment'),
        headers: {
          'Authorization': 'Bearer ${prefs.token}',
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode({
          "currency": currency,
          "money": money,
          "products": List<dynamic>.from(
            products.map((x) => x.toJson()),
          ),
        }),
      );
      if (resp.statusCode == 201) return json.decode(resp.body);
    } catch (err) {
      if (kDebugMode) {
        print('PaymentService payment: $err');
      }
    } finally {
      client.close();
    }
    return null;
  }

  Future<ConfirmPaymentResponse> confirm(int paymentId,
      CreditCardModel creditCardModel, double amountTrans) async {
    var client = http.Client();
    ConfirmPaymentResponse confirmPaymentResponse = ConfirmPaymentResponse();
    try {
      final confirmPayment = ConfirmPaymentModel(
          creditCardModel: creditCardModel, amountTrans: amountTrans);

      final resp =
          await client.patch(Uri.parse('$kDomain$_urlConfirm/$paymentId'),
              headers: {
                'Authorization': 'Bearer ${prefs.token}',
                'Content-Type': 'application/json; charset=UTF-8',
              },
              body: confirmPayment.toHttpBodyBuy(creditCardModel, amountTrans));
      if (resp.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(resp.body);
        confirmPaymentResponse = ConfirmPaymentResponse.fromJson(responseData);

        return confirmPaymentResponse;
      } else {
        confirmPaymentResponse.message = 'Excepción: $err';
        return confirmPaymentResponse;
      }
    } catch (err) {
      if (kDebugMode) {
        print('PaymentService confirm: $err');
      }
    } finally {
      client.close();
    }
    confirmPaymentResponse.message = 'Excepción: $err';
    return confirmPaymentResponse;
  }

  Future<bool> cancel(int paymentId) async {
    var client = http.Client();
    try {
      final resp = await client
          .patch(Uri.parse('$kDomain$_urlCancel/$paymentId'), headers: {
        'Authorization': 'Bearer ${prefs.token}',
        'Content-Type': 'application/json; charset=UTF-8',
      });
      if (resp.statusCode == 200) return true;
    } catch (err) {
      if (kDebugMode) {
        print('PaymentService cancel: $err');
      }
    } finally {
      client.close();
    }
    return false;
  }
}
