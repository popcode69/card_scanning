import '../utils/text_cleaner.dart';

class LuhnValidator {
  static bool isValidCard(String cardNumber) {
    if (cardNumber.isEmpty) return false;
    
    // Strip all non-digits
    final digitsOnly = TextCleaner.extractDigits(cardNumber);
    if (digitsOnly.isEmpty) return false;

    int sum = 0;
    bool alternate = false;

    // From right, double every second digit
    for (int i = digitsOnly.length - 1; i >= 0; i--) {
      int digit = int.parse(digitsOnly[i]);

      if (alternate) {
        digit *= 2;
        if (digit > 9) {
          digit -= 9;
        }
      }

      sum += digit;
      alternate = !alternate;
    }

    // Valid if sum % 10 == 0
    return sum % 10 == 0;
  }
}
