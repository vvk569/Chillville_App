import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../theme/app_colors.dart';
import '../utils/currency.dart';
import '../utils/order_utils.dart';
import '../widgets/cart_summary.dart';

enum _OrderType { pickup, delivery }

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  _OrderType _orderType = _OrderType.pickup;
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder(CartProvider cart) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    await Future.delayed(const Duration(milliseconds: 1200));

    final orderId = generateOrderNumber();
    final tax = calculateTax(cart.subtotalInCents);
    final total = cart.subtotalInCents + tax;
    final count = cart.items.fold(0, (s, i) => s + i.quantity);

    cart.clearCart();
    setState(() => _loading = false);

    if (mounted) {
      context.go(
        '/checkout/confirmation',
        extra: {
          'orderId': orderId,
          'customerName': _nameCtrl.text.trim(),
          'orderType': _orderType == _OrderType.pickup ? 'pickup' : 'delivery',
          'total': total,
          'itemCount': count,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, _) => Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: EdgeInsets.zero,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                // Order Type
                _Section(
                  title: 'Order Type',
                  child: Row(
                    children: [
                      Expanded(
                        child: _ToggleOption(
                          label: '🏪 Pickup',
                          selected: _orderType == _OrderType.pickup,
                          onTap: () =>
                              setState(() => _orderType = _OrderType.pickup),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ToggleOption(
                          label: '🛵 Delivery',
                          selected: _orderType == _OrderType.delivery,
                          onTap: () =>
                              setState(() => _orderType = _OrderType.delivery),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_orderType == _OrderType.pickup)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.sageLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        '📍 Pick up at: 123 Chill Street, Suite A',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),

                // Contact Info
                _Section(
                  title: 'Contact Info',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _FieldLabel('Full Name'),
                      TextFormField(
                        controller: _nameCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration:
                            const InputDecoration(hintText: 'Your name'),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                      ),
                      const SizedBox(height: 14),
                      _FieldLabel('Phone Number'),
                      TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                            hintText: '(555) 000-0000'),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Phone number is required';
                          }
                          if (!RegExp(r'^\+?[\d\s\-()\.\+]{10,}$')
                              .hasMatch(v.trim())) {
                            return 'Enter a valid phone number';
                          }
                          return null;
                        },
                      ),
                      if (_orderType == _OrderType.delivery) ...[
                        const SizedBox(height: 14),
                        _FieldLabel('Delivery Address'),
                        TextFormField(
                          controller: _addressCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            hintText: 'Street address, city, zip',
                          ),
                          validator: (v) => (_orderType == _OrderType.delivery &&
                                  (v == null || v.trim().isEmpty))
                              ? 'Delivery address is required'
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),

                // Order Summary
                _Section(
                  title: 'Order Summary',
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: cart.items
                          .map((item) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  children: [
                                    Text(item.menuItem.emoji,
                                        style: const TextStyle(fontSize: 16)),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${item.menuItem.name} × ${item.quantity}',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      formatPrice(item.subtotalInCents),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ),

                CartSummary(subtotalInCents: cart.subtotalInCents),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : () => _placeOrder(cart),
                      child: _loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Place Order'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _ToggleOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ToggleOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.cta : AppColors.surfaceWarm,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.cta : AppColors.border,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
