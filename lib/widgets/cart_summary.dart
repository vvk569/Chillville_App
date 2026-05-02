import 'package:flutter/material.dart';
import '../utils/currency.dart';
import '../utils/order_utils.dart';
import '../theme/app_colors.dart';

class CartSummary extends StatelessWidget {
  final int subtotalInCents;

  const CartSummary({super.key, required this.subtotalInCents});

  @override
  Widget build(BuildContext context) {
    final tax = calculateTax(subtotalInCents);
    final total = subtotalInCents + tax;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          _Row(label: 'Subtotal', value: formatPrice(subtotalInCents)),
          const SizedBox(height: 8),
          _Row(label: 'Tax (8.75%)', value: formatPrice(tax)),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(color: AppColors.border),
          ),
          _Row(label: 'Total', value: formatPrice(total), bold: true),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _Row({required this.label, required this.value, this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.priceAccent,
          )
        : const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}
