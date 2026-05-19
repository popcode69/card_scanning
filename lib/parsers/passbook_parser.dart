import '../models/bank_details.dart';
import '../utils/text_cleaner.dart';

class PassbookParser {
  static BankDetails parsePassbook(String rawText) {
    if (rawText.isEmpty) {
      return const BankDetails();
    }

    final lines = rawText.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    
    String? ifscCode;
    String? accountNumber;
    String? accountHolderName;

    // Parse IFSC Code
    // Pattern: 4 uppercase letters + "0" + 6 alphanumeric chars
    final ifscRegex = RegExp(r'[A-Za-z]{4}0[A-Za-z0-9]{6}');
    for (final line in lines) {
      final upperLine = line.toUpperCase();
      final match = ifscRegex.firstMatch(upperLine);
      if (match != null) {
        ifscCode = match.group(0);
        break;
      }
    }

    // Parse Account Number
    // Look for hints: "A/C", "ACC", "ACCOUNT", "ACCT", "A/C NO", "AC NO"
    final accHintRegex = RegExp(r'(A/C NO|AC NO|A/C|ACC|ACCOUNT|ACCT)');
    final digitsRegex = RegExp(r'\d+');
    
    for (int i = 0; i < lines.length; i++) {
      final upperLine = lines[i].toUpperCase();
      final match = accHintRegex.firstMatch(upperLine);
      if (match != null) {
        // Try on the same line after hint
        final afterHint = upperLine.substring(match.end);
        final nums = digitsRegex.allMatches(afterHint).map((e) => e.group(0)!).toList();
        accountNumber = _findBestAccountNumber(nums, ifscCode, skipPhoneCheck: true);
        
        // Try next line if not found
        if (accountNumber == null && i + 1 < lines.length) {
          final nextNums = digitsRegex.allMatches(lines[i + 1]).map((e) => e.group(0)!).toList();
          accountNumber = _findBestAccountNumber(nextNums, ifscCode, skipPhoneCheck: true);
        }
        
        if (accountNumber != null) break;
      }
    }

    // Fallback account number if no hints matched
    if (accountNumber == null) {
      for (final line in lines) {
        final nums = digitsRegex.allMatches(line).map((e) => e.group(0)!).toList();
        accountNumber = _findBestAccountNumber(nums, ifscCode);
        if (accountNumber != null) break;
      }
    }

    // Parse Account Holder Name
    // Look for hints: "NAME", "A/C HOLDER", "ACCOUNT HOLDER", "CUSTOMER NAME"
    final nameHintRegex = RegExp(r'(CUSTOMER NAME|ACCOUNT HOLDER|A/C HOLDER|NAME)\s*:?');
    for (int i = 0; i < lines.length; i++) {
      final upperLine = lines[i].toUpperCase();
      final match = nameHintRegex.firstMatch(upperLine);
      if (match != null) {
        // Extract after hint
        final afterHint = upperLine.substring(match.end).trim();
        if (_isValidName(afterHint)) {
          accountHolderName = _toTitleCase(afterHint);
          break;
        }
        
        // Try next line
        if (i + 1 < lines.length) {
          final nextLine = lines[i + 1].trim();
          if (_isValidName(nextLine)) {
            accountHolderName = _toTitleCase(nextLine);
            break;
          }
        }
      }
    }

    return BankDetails(
      accountHolderName: accountHolderName,
      accountNumber: accountNumber,
      ifscCode: ifscCode,
    );
  }

  static String? _findBestAccountNumber(List<String> numbers, String? ifscCode, {bool skipPhoneCheck = false}) {
    for (final numStr in numbers) {
      // 9-18 digits
      if (numStr.length >= 9 && numStr.length <= 18) {
        // Exclude phone numbers (10 digits starting with 6-9)
        if (!skipPhoneCheck && numStr.length == 10 && RegExp(r'^[6-9]').hasMatch(numStr)) {
          continue;
        }
        // Exclude if it looks like part of IFSC
        if (ifscCode != null && ifscCode.contains(numStr)) {
          continue;
        }
        return numStr;
      }
    }
    return null;
  }

  static bool _isValidName(String text) {
    if (text.length < 2) return false;
    // alphabetic with spaces only
    return RegExp(r'^[A-Za-z\s]+$').hasMatch(text);
  }

  static String _toTitleCase(String text) {
    if (text.isEmpty) return text;
    return text.toLowerCase().split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');
  }
}
