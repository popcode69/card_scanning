import 'package:flutter_test/flutter_test.dart';
import 'package:task/parsers/passbook_parser.dart';

void main() {
  group('PassbookParser Tests', () {
    test('IFSC code extracted from noisy text', () {
      final text = '''
      BRANCH: NEW DELHI
      IFSC CODE: SBIN0001234
      ''';
      final details = PassbookParser.parsePassbook(text);
      expect(details.ifscCode, 'SBIN0001234');
    });

    test('Account number picked from labeled line', () {
      final text = '''
      A/C NO: 9876543210
      PHONE: 9876543211
      ''';
      final details = PassbookParser.parsePassbook(text);
      expect(details.accountNumber, '9876543210');
    });

    test('Account holder name extracted after "NAME:" label', () {
      final text = '''
      NAME: JOHN DOE
      A/C NO: 1234567890
      ''';
      final details = PassbookParser.parsePassbook(text);
      expect(details.accountHolderName, 'John Doe');
    });

    test('Phone number NOT mistaken for account number', () {
      final text = '''
      PHONE: 9876543210
      A/C NO: 123456789012
      ''';
      final details = PassbookParser.parsePassbook(text);
      expect(details.accountNumber, '123456789012');
    });

    test('Missing fields return null gracefully', () {
      final details = PassbookParser.parsePassbook('RANDOM TEXT\nNO DETAILS');
      expect(details.ifscCode, isNull);
      expect(details.accountNumber, isNull);
      expect(details.accountHolderName, isNull);
    });
  });
}
