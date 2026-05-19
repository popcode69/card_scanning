import '../models/card_details.dart';
import '../utils/text_cleaner.dart';
import 'luhn_validator.dart';

class CardParser {
  static final List<String> _excludedNames = [
    'VISA', 'MASTERCARD', 'RUPAY', 'PLATINUM', 'CREDIT', 'DEBIT',
    'BANK', 'VALID', 'THRU', 'MEMBER', 'SINCE', 'EXPIRES', 'EXP'
  ];

  static CardDetails parseCard(String rawText) {
    if (rawText.isEmpty) {
      return const CardDetails();
    }

    final lines = rawText.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    
    String? cardNumber;
    String? maskedNumber;
    bool isValid = false;
    String? expiryDate;
    String? cardHolderName;

    // Parse Card Number
    // Look for 13-19 digits, possibly with spaces or dashes
    // e.g. 4111 1111 1111 1111, 4111-1111-1111-1111, 4111111111111111
    final cardNumRegex = RegExp(r'(?:[A-Za-z0-9]\s*-?\s*){13,19}');
    for (final line in lines) {
      final matches = cardNumRegex.allMatches(line);
      for (final match in matches) {
        final rawMatch = match.group(0)!;
        final fixedOcr = TextCleaner.fixNumericOcr(rawMatch);
        final digitsOnly = TextCleaner.extractDigits(fixedOcr);
        
        if (digitsOnly.length >= 13 && digitsOnly.length <= 19) {
          cardNumber = digitsOnly;
          isValid = LuhnValidator.isValidCard(digitsOnly);
          maskedNumber = _maskCardNumber(cardNumber);
          if (isValid) break; // Keep looking if invalid, maybe another one is valid
        }
      }
      if (isValid) break;
    }

    // Parse Expiry Date
    // Formats: MM/YY, MM/YYYY, MM-YY, MM-YYYY, MMYY (4 digits)
    final expiryRegex = RegExp(r'\b(0[1-9]|1[0-2])[\/\-]?([0-9]{2}|[0-9]{4})\b');
    for (final line in lines) {
      final matches = expiryRegex.allMatches(line);
      for (final match in matches) {
        final monthStr = match.group(1)!;
        final yearStr = match.group(2)!;
        
        int month = int.parse(monthStr);
        int year = int.parse(yearStr);
        
        if (yearStr.length == 2) {
          year += 2000;
        }

        if (_isValidExpiry(month, year)) {
          // Normalize to MM/YY
          expiryDate = '${month.toString().padLeft(2, '0')}/${(year % 100).toString().padLeft(2, '0')}';
          break; // Prefer first valid date found
        }
      }
      if (expiryDate != null) break;
    }

    // Parse Cardholder Name
    cardHolderName = _parseCardHolderName(lines);

    return CardDetails(
      cardNumber: cardNumber,
      maskedNumber: maskedNumber,
      expiryDate: expiryDate,
      cardHolderName: cardHolderName,
      isValid: isValid,
    );
  }

  static String _maskCardNumber(String number) {
    if (number.length < 4) return number;
    final last4 = number.substring(number.length - 4);
    String masked = '';
    for (int i = 0; i < number.length - 4; i++) {
      if (i > 0 && i % 4 == 0) masked += ' ';
      masked += 'X';
    }
    // ensure spacing before last 4 if aligned
    if ((number.length - 4) % 4 == 0) masked += ' ';
    return '$masked$last4'.trim();
  }

  static bool _isValidExpiry(int month, int year) {
    final now = DateTime.now();
    final currentYear = now.year;
    final currentMonth = now.month;

    if (year < currentYear) return false;
    if (year == currentYear && month < currentMonth) return false;
    return true;
  }

  static String? _parseCardHolderName(List<String> lines) {
    String? longestName;
    
    // Look for hints first
    final hintRegex = RegExp(r'(CARD HOLDER|NAME)');
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (hintRegex.hasMatch(line.toUpperCase())) {
        // Try on the same line after hint
        final afterHint = line.toUpperCase().split(hintRegex).last.trim();
        if (_isLikelyName(afterHint)) {
          return afterHint;
        }
        // Try next line
        if (i + 1 < lines.length && _isLikelyName(lines[i + 1])) {
          return lines[i + 1].toUpperCase();
        }
      }
    }

    // Fallback: Longest all-caps alphabetic line with 2-4 words
    for (final line in lines) {
      final upperLine = line.toUpperCase();
      if (_isLikelyName(upperLine)) {
        if (longestName == null || upperLine.length > longestName.length) {
          longestName = upperLine;
        }
      }
    }

    return longestName;
  }

  static bool _isLikelyName(String text) {
    if (text.isEmpty) return false;
    
    // Must be ALL CAPS, but we already converted it to check, so just check characters
    // Alphabetic only with spaces
    if (!RegExp(r'^[A-Z\s]+$').hasMatch(text)) return false;

    // Check excluded words
    final words = text.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (words.length < 2 || words.length > 4) return false;

    for (final word in words) {
      if (_excludedNames.contains(word)) return false;
    }

    return true;
  }
}
