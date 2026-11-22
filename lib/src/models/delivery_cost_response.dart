import 'package:planck/constants/code_error_constant.dart';
import 'package:planck/src/models/fee_model.dart';

class DeliveryCostResponse {
  DeliveryCostResponse({List<FeeModel>? fees, this.codeError = CodeError.none})
      : fees = fees ?? [];

  List<FeeModel> fees;
  int codeError;
}
