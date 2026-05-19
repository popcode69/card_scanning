import 'package:flutter_test/flutter_test.dart';
import 'package:task/parsers/luhn_validator.dart';

void main() {
  group('LuhnValidator Tests', () {
    test('Standard 16-digit Visa test number -> true', () {
      expect(LuhnValidator.isValidCard('4111111111111111'), isTrue);
    });

    test('Invalid 16-digit Visa test number -> false', () {
      expect(LuhnValidator.isValidCard('4111111111111112'), isFalse);
    });

    test('Amex test number -> true', () {
      expect(LuhnValidator.isValidCard('378282246310005'), isTrue);
    });

    test('Generic invalid number -> false', () {
      expect(LuhnValidator.isValidCard('1234567890123456'), isFalse);
    });

    test('Input with spaces/dashes still works', () {
      expect(LuhnValidator.isValidCard('4111-1111-1111-1111'), isTrue);
      expect(LuhnValidator.isValidCard('4111 1111 1111 1111'), isTrue);
    });

    test('Empty string -> false', () {
      expect(LuhnValidator.isValidCard(''), isFalse);
    });

    test('Non-numeric string -> false', () {
      expect(LuhnValidator.isValidCard('ABCDEFGH'), isFalse);
    });
  });
}
