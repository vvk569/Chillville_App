String formatPrice(int cents) {
  return '\$${(cents / 100).toStringAsFixed(2)}';
}
