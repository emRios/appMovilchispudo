class CreditCardValidator {
  static String? validateCardNumWithLuhnAlgorithm(String input) {
    if (input.isEmpty) {
      return "This field is required"; // Mensaje de campo requerido
    }

    input = _getCleanedNumber(input);

    if (input.length < 8) {
      return "Card number is invalid"; // Mensaje de número de tarjeta inválido
    }

    int sum = 0;
    int length = input.length;
    for (var i = 0; i < length; i++) {
      int digit = int.parse(input[length - i - 1]);

      if (i % 2 == 1) {
        digit *= 2;
      }
      sum += digit > 9 ? (digit - 9) : digit;
    }

    if (sum % 10 == 0) {
      return null; // La tarjeta es válida
    }

    return "Card number is invalid"; // La tarjeta es inválida
  }

  static String _getCleanedNumber(String input) {
    return input.replaceAll(
        RegExp(r'\D'), ''); // Elimina todo lo que no sea un dígito
  }

  static String? validateExpiryDate(String expiryDate) {
    if (expiryDate.isEmpty) {
      return 'The expiration date is required';
    }

    // Verifica que el formato sea MM/YY
    RegExp regExp = RegExp(r'^\d{2}/\d{2}$');
    if (!regExp.hasMatch(expiryDate)) {
      return 'Invalid expiration date format';
    }

    // Separa el mes y el año
    List<String> parts = expiryDate.split('/');
    int month = int.parse(parts[0]);
    int year = int.parse(parts[1]);

    // Verifica que el mes esté en el rango correcto
    if (month < 1 || month > 12) {
      return 'Invalid expiration month';
    }

    // Convierte el año a un formato de cuatro dígitos (por ejemplo, '22' -> '2022')
    int currentYear = DateTime.now().year;
    year += 2000;
    if (year < currentYear ||
        (year == currentYear && month < DateTime.now().month)) {
      return 'The card is expired';
    }

    // Si todo es válido, retorna null
    return null;
  }
}
