import 'package:planck/constants/code_error_constant.dart';

class BuyMarketResponse {
  BuyMarketResponse({this.isCreated = false, this.codeError = CodeError.none});

  // The order is created when the server answers 2xx; its body is not parsed
  // because the server removes fields that OrderModel requires.
  bool isCreated;
  int codeError;
}
