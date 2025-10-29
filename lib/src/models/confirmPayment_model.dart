import 'dart:convert';
import 'package:flutter_credit_card/credit_card_model.dart';

class ConfirmPaymentModel {
  ConfirmPaymentModel({
    required this.creditCardModel,
    required this.amountTrans,
  });

  CreditCardModel creditCardModel; // Recibe el modelo de tarjeta de crédito
  double amountTrans; // Recibe AmountTrans

  // Método para convertir a formato JSON para enviar en la solicitud HTTP
  Object toHttpBodyBuy(CreditCardModel creditCardModel, double amountTrans) =>
      jsonEncode({
        "cardNumber": creditCardModel.cardNumber,
        "expiryDate": creditCardModel.expiryDate,
        "cvvCode": creditCardModel.cvvCode,
        "cardHolderName": creditCardModel.cardHolderName,
        "isCvvFocused": creditCardModel.isCvvFocused,
        "AmountTrans": amountTrans, // Añade AmountTrans
      });
}

class ConfirmPaymentResponse {
  bool? success = false;
  String? message = '';
  int? traceId = 0;
  String? retrievalRefNo = '';
  String? authIdResponse = '';
  String? systemsTraceNo = '';

  // Constructor con parámetros opcionales
  ConfirmPaymentResponse(
      {this.success,
      this.message,
      this.traceId,
      this.retrievalRefNo,
      this.authIdResponse,
      this.systemsTraceNo});

  // Método para mapear desde JSON
  factory ConfirmPaymentResponse.fromJson(Map<String, dynamic> json) {
    return ConfirmPaymentResponse(
        success: json['success'] as bool?,
        message: json['message'] as String?,
        traceId: json['traceId'] != null ? json['traceId'] as int : null,
        retrievalRefNo: json['retrievalRefNo'] as String?,
        authIdResponse: json['authIdResponse'] as String?,
        systemsTraceNo: json['systemsTraceNo'] as String?);
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'traceId': traceId,
      'retrievalRefNo': retrievalRefNo,
      'authIdResponse': authIdResponse,
      'systemsTraceNo': systemsTraceNo
    };
  }

  bool? isPaymentSuccessful() {
    return success ?? false;
  }
}
