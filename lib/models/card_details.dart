class CardDetails {
  final String? cardNumber;
  final String? maskedNumber;
  final String? expiryDate;
  final String? cardHolderName;
  final bool isValid;

  const CardDetails({
    this.cardNumber,
    this.maskedNumber,
    this.expiryDate,
    this.cardHolderName,
    this.isValid = false,
  });

  @override
  String toString() {
    return 'CardDetails(cardNumber: $cardNumber, maskedNumber: $maskedNumber, expiryDate: $expiryDate, cardHolderName: $cardHolderName, isValid: $isValid)';
  }
}
