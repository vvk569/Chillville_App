import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/order.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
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

  // Contact
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  // Payment
  final _cardHolderCtrl = TextEditingController();
  final _cardNumberCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();

  _OrderType _orderType = _OrderType.pickup;
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _cardHolderCtrl.dispose();
    _cardNumberCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    super.dispose();
  }

  String _detectCardType(String number) {
    final n = number.replaceAll(' ', '');
    if (n.startsWith('4')) return 'VISA';
    if (n.startsWith('5') || n.startsWith('2')) return 'MC';
    if (n.startsWith('37') || n.startsWith('34')) return 'AMEX';
    return '';
  }

  Future<void> _placeOrder(CartProvider cart) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final orderProvider = context.read<OrderProvider>();
      final orderId = await orderProvider.placeOrder(
        customerName: _nameCtrl.text.trim(),
        customerPhone: _phoneCtrl.text.trim(),
        deliveryAddress: _orderType == _OrderType.delivery
            ? _addressCtrl.text.trim()
            : null,
        orderType: _orderType == _OrderType.pickup
            ? OrderType.pickup
            : OrderType.delivery,
        cartItems: cart.items,
        subtotalInCents: cart.subtotalInCents,
      );

      final tax = calculateTax(cart.subtotalInCents);
      final total = cart.subtotalInCents + tax;
      final count = cart.items.fold(0, (s, i) => s + i.quantity);

      cart.clearCart();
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
    } catch (e, st) {
      debugPrint('❌ placeOrder error: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 6),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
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
                // ── Order Type ────────────────────────────────────────────
                _Section(
                  title: 'Order Type',
                  child: Row(
                    children: [
                      Expanded(
                        child: _ToggleOption(
                          label: '🏪  Pickup',
                          selected: _orderType == _OrderType.pickup,
                          onTap: () =>
                              setState(() => _orderType = _OrderType.pickup),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ToggleOption(
                          label: '🛵  Delivery',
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
                        '📍  Pick up at: 123 Chill Street, Suite A',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),

                // ── Contact Info ──────────────────────────────────────────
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
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Name is required'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      _FieldLabel('Phone Number'),
                      TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration:
                            const InputDecoration(hintText: '(555) 000-0000'),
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
                          validator: (v) =>
                              (_orderType == _OrderType.delivery &&
                                      (v == null || v.trim().isEmpty))
                                  ? 'Delivery address is required'
                                  : null,
                        ),
                      ],
                    ],
                  ),
                ),

                // ── Payment ───────────────────────────────────────────────
                _Section(
                  title: 'Payment',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Card number
                      _FieldLabel('Card Number'),
                      ValueListenableBuilder(
                        valueListenable: _cardNumberCtrl,
                        builder: (context, value, _) {
                          final cardType =
                              _detectCardType(value.text);
                          return TextFormField(
                            controller: _cardNumberCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              _CardNumberFormatter(),
                            ],
                            decoration: InputDecoration(
                              hintText: '1234  5678  9012  3456',
                              suffixIcon: cardType.isNotEmpty
                                  ? Padding(
                                      padding: const EdgeInsets.only(right: 12),
                                      child: _CardTypeBadge(type: cardType),
                                    )
                                  : const Icon(Icons.credit_card_outlined,
                                      color: AppColors.textMuted),
                              suffixIconConstraints:
                                  const BoxConstraints(minWidth: 0),
                            ),
                            validator: (v) {
                              final digits =
                                  (v ?? '').replaceAll(' ', '');
                              if (digits.length < 13 || digits.length > 19) {
                                return 'Enter a valid card number';
                              }
                              return null;
                            },
                          );
                        },
                      ),

                      const SizedBox(height: 14),
                      _FieldLabel('Cardholder Name'),
                      TextFormField(
                        controller: _cardHolderCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration:
                            const InputDecoration(hintText: 'Name on card'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Cardholder name is required'
                            : null,
                      ),

                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _FieldLabel('Expiry'),
                                TextFormField(
                                  controller: _expiryCtrl,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    _ExpiryFormatter(),
                                  ],
                                  decoration: const InputDecoration(
                                      hintText: 'MM / YY'),
                                  validator: (v) {
                                    final clean =
                                        (v ?? '').replaceAll(' ', '');
                                    if (!RegExp(r'^\d{2}/\d{2}$')
                                        .hasMatch(clean)) {
                                      return 'Invalid expiry';
                                    }
                                    final parts = clean.split('/');
                                    final month = int.tryParse(parts[0]) ?? 0;
                                    if (month < 1 || month > 12) {
                                      return 'Invalid month';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _FieldLabel('CVV'),
                                TextFormField(
                                  controller: _cvvCtrl,
                                  keyboardType: TextInputType.number,
                                  obscureText: true,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(4),
                                  ],
                                  decoration: const InputDecoration(
                                    hintText: '•••',
                                    suffixIcon: Icon(
                                      Icons.lock_outline,
                                      size: 18,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  validator: (v) {
                                    final len = (v ?? '').trim().length;
                                    if (len < 3 || len > 4) {
                                      return 'Invalid CVV';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.lock_outline,
                              size: 13, color: AppColors.textMuted),
                          const SizedBox(width: 5),
                          Text(
                            'Your payment info is encrypted & secure.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ── Order Summary ─────────────────────────────────────────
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
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(item.menuItem.emoji,
                                            style: const TextStyle(
                                                fontSize: 16)),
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
                                    if (item.toppings.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                            left: 24, top: 2),
                                        child: Text(
                                          '+ ${item.toppings.map((t) => t.name).join(', ')}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textMuted,
                                            fontStyle: FontStyle.italic,
                                          ),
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
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.lock_outline,
                                    size: 16, color: Colors.white),
                                SizedBox(width: 8),
                                Text('Pay & Place Order'),
                              ],
                            ),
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

// ── Input formatters ──────────────────────────────────────────────────────────

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(' ', '');
    if (digits.length > 19) return oldValue;
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write('  ');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll('/', '').replaceAll(' ', '');
    if (digits.length > 4) return oldValue;
    String formatted = digits;
    if (digits.length >= 3) {
      formatted = '${digits.substring(0, 2)} / ${digits.substring(2)}';
    } else if (digits.length == 2 &&
        oldValue.text.length < newValue.text.length) {
      formatted = '${digits.substring(0, 2)} / ';
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

// ── Card type badge ───────────────────────────────────────────────────────────

class _CardTypeBadge extends StatelessWidget {
  final String type;
  const _CardTypeBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        type,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: AppColors.cta,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

// ── Reusable layout widgets ───────────────────────────────────────────────────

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
