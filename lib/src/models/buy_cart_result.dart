import 'package:planck/constants/code_error_constant.dart';

class BuyCartResult {
  int created = 0;
  final List<int> failedCodeErrors = [];

  int get failed => failedCodeErrors.length;

  bool get isStoreClosed =>
      failed > 0 &&
      failedCodeErrors.every((codeError) => codeError == CodeError.storeClosed);
}
