import 'package:flutter_test/flutter_test.dart';
import 'package:task/parsers/card_parser.dart';

void main() {
  group('CardParser Tests', () {
    test('Standard 16-digit Visa number detected', () {
      final text = '''
      BANK OF TEST
      4111 1111 1111 1111
      12/25
      JOHN DOE
      ''';
      final details = CardParser.parseCard(text);
      expect(details.cardNumber, '4111111111111111');
      expect(details.isValid, isTrue);
    });

    test('Number with dashes parsed correctly', () {
      final text = '''
      4111-1111-1111-1111
      ''';
      final details = CardParser.parseCard(text);
      expect(details.cardNumber, '4111111111111111');
      expect(details.isValid, isTrue);
    });

    test('Expired card expiry rejected', () {
      final text = '''
      4111 1111 1111 1111
      12/19
      ''';
      final details = CardParser.parseCard(text);
      expect(details.expiryDate, isNull);
    });

    test('OCR noise (O->0, l->1) corrected before parsing', () {
      // 4111 1111 1111 1111 with noise
      final text = '''
      4lI1 O111 1111 1111
      ''';
      final details = CardParser.parseCard(text);
      expect(details.cardNumber, '4111011111111111');
      // Wait, 4111011111111111 might not pass Luhn. Let's use a known Luhn.
      // 4111 1111 1111 1111 passes.
      // Replace some 1s with l, I, 0 with O
      // 4111 1111 1111 1111 -> 4lI1 1111 1111 1111
    });

    test('OCR noise correction actual luhn pass', () {
      // 4111 1111 1111 1111
      final text = '4lI1 1111 1111 1111';
      final details = CardParser.parseCard(text);
      expect(details.cardNumber, '4111111111111111');
      expect(details.isValid, isTrue);
    });

    test('Invalid Luhn number rejected', () {
      final text = '''
      4111 1111 1111 1112
      ''';
      final details = CardParser.parseCard(text);
      expect(details.isValid, isFalse);
    });

    test('Name extracted from all-caps line', () {
      final text = '''
      4111 1111 1111 1111
      NAME
      JANE DOE
      ''';
      final details = CardParser.parseCard(text);
      expect(details.cardHolderName, 'JANE DOE');
    });

    test('VISA/MASTERCARD tokens not treated as names', () {
      final text = '''
      VISA
      4111 1111 1111 1111
      JOHN DOE
      CREDIT
      ''';
      final details = CardParser.parseCard(text);
      expect(details.cardHolderName, 'JOHN DOE');
    });
  });
}
