import 'package:planck/constants/code_error_constant.dart';
import 'package:planck/src/models/quote_model.dart';

class BuyMarketResponse {
  BuyMarketResponse(
      {this.isCreated = false,
      this.codeError = CodeError.none,
      this.quote,
      List<int>? productIds})
      : productIds = productIds ?? [];

  // The order is created when the server answers 2xx; its body is not parsed
  // because the server removes fields that OrderModel requires.
  bool isCreated;
  int codeError;

  // New breakdown when the price changed (6003).
  QuoteModel? quote;

  // Products that cannot be sold (6004).
  List<int> productIds;
}
