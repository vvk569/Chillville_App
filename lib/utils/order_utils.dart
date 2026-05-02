import 'dart:math';

const double taxRate = 0.0875;

int calculateTax(int subtotalInCents) {
  return (subtotalInCents * taxRate).round();
}

String generateOrderNumber() {
  final timestamp = DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase();
  final random = Random().nextInt(999).toString().padLeft(3, '0');
  return 'CV-$timestamp-$random';
}
