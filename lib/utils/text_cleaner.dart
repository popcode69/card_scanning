class TextCleaner {
  /// Fix common OCR mistakes in numeric strings (like card numbers)
  static String fixNumericOcr(String input) {
    if (input.isEmpty) return input;
    return input
        .replaceAll('O', '0')
        .replaceAll('o', '0')
        .replaceAll('I', '1')
        .replaceAll('l', '1')
        .replaceAll('i', '1')
        .replaceAll('S', '5')
        .replaceAll('s', '5')
        .replaceAll('B', '8')
        .replaceAll('b', '8')
        .replaceAll('Z', '2')
        .replaceAll('z', '2');
  }

  /// Strip all non-digit characters from a string
  static String extractDigits(String input) {
    return input.replaceAll(RegExp(r'\D'), '');
  }
}
