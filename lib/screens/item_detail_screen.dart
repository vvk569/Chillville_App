import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/toppings_data.dart';
import '../models/category.dart';
import '../models/topping.dart';
import '../providers/cart_provider.dart';
import '../providers/menu_provider.dart';
import '../theme/app_colors.dart';
import '../utils/currency.dart';
import '../widgets/menu_item_image.dart';
import '../widgets/quantity_selector.dart';

class ItemDetailScreen extends StatefulWidget {
  final String itemId;

  const ItemDetailScreen({super.key, required this.itemId});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  int _quantity = 1;
  bool _added = false;
  final Set<String> _selectedToppingIds = {};

  List<Topping> get _selectedToppings =>
      toppings.where((t) => _selectedToppingIds.contains(t.id)).toList();

  int get _toppingsCostInCents =>
      _selectedToppings.fold(0, (sum, t) => sum + t.priceInCents);

  @override
  Widget build(BuildContext context) {
    final item = context.watch<MenuProvider>().getItemById(widget.itemId);
    if (item == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Item not found',
                  style: TextStyle(
                      fontSize: 18, color: AppColors.textMuted)),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('← Go back'),
              ),
            ],
          ),
        ),
      );
    }

    final categoryColor = item.categorySlug.color;
    final categoryMeta = item.categorySlug;

    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Hero ────────────────────────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 260,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: MenuItemImage(
                              item: item,
                              size: 260,
                              backgroundColor: categoryColor,
                              fit: BoxFit.cover,
                            ),
                          ),
                          // Gradient overlay for polish
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.25),
                                  ],
                                  stops: const [0.55, 1.0],
                                ),
                              ),
                            ),
                          ),
                          if (item.popular)
                            Positioned(
                              top: 16,
                              right: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.12),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Text(
                                  '⭐ Popular Item',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // ── Info ────────────────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category tag
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: categoryColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${categoryMeta.emoji} ${categoryMeta.displayName}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Name
                          Text(
                            item.name,
                            style: const TextStyle(
                              fontFamily: 'PlayfairDisplay',
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Description
                          Text(
                            item.description,
                            style: const TextStyle(
                              fontFamily: 'Lato',
                              fontSize: 15,
                              fontWeight: FontWeight.w300,
                              color: AppColors.textSecondary,
                              height: 1.65,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Price
                          Row(
                            children: [
                              Text(
                                formatPrice(item.priceInCents),
                                style: const TextStyle(
                                  fontFamily: 'Lato',
                                  fontSize: 30,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.priceAccent,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'per item',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Toppings (Boba only)
                          if (item.categorySlug == CategorySlug.boba) ...[
                            const Text(
                              'Customize your drink',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Optional add-ons',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 12),
                            for (final group in toppingGroupOrder)
                              if (toppings.any((t) => t.group == group))
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        group,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: toppings
                                            .where((t) => t.group == group)
                                            .map((t) {
                                          final selected =
                                              _selectedToppingIds
                                                  .contains(t.id);
                                          return FilterChip(
                                            label: Text(
                                                '${t.name}  +${formatPrice(t.priceInCents)}'),
                                            selected: selected,
                                            showCheckmark: false,
                                            onSelected: (v) => setState(() {
                                              if (v) {
                                                _selectedToppingIds.add(t.id);
                                              } else {
                                                _selectedToppingIds
                                                    .remove(t.id);
                                              }
                                            }),
                                            backgroundColor:
                                                AppColors.surfaceWarm,
                                            selectedColor: AppColors.cta
                                                .withValues(alpha: 0.18),
                                            labelStyle: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: selected
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              color: selected
                                                  ? AppColors.ctaDeep
                                                  : AppColors.textSecondary,
                                            ),
                                            shape: StadiumBorder(
                                              side: BorderSide(
                                                color: selected
                                                    ? AppColors.ctaDeep
                                                    : AppColors.border,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                ),
                            const SizedBox(height: 4),
                          ],

                          // Quantity
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceWarm,
                              borderRadius: BorderRadius.circular(18),
                              border:
                                  Border.all(color: AppColors.border, width: 1),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Quantity',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                QuantitySelector(
                                  value: _quantity,
                                  min: 1,
                                  max: 20,
                                  onIncrement: () =>
                                      setState(() => _quantity++),
                                  onDecrement: () => setState(
                                      () => _quantity =
                                          (_quantity - 1).clamp(1, 20)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Total
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppColors.cta.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(18),
                              border:
                                  Border.all(color: AppColors.border, width: 1),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  formatPrice((item.priceInCents +
                                          _toppingsCostInCents) *
                                      _quantity),
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.priceAccent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Add to Cart Footer ─────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: const Border(
                    top: BorderSide(color: AppColors.border, width: 1)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Consumer<CartProvider>(
                    builder: (context, cart, _) => SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          cart.addItem(item,
                              toppings: _selectedToppings,
                              quantity: _quantity);
                          HapticFeedback.mediumImpact();
                          setState(() => _added = true);
                          Future.delayed(const Duration(seconds: 2),
                              () => setState(() => _added = false));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              _added ? AppColors.sageDeep : AppColors.cta,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          _added
                              ? '✓ Added to Cart!'
                              : 'Add $_quantity to Cart  ·  ${formatPrice((item.priceInCents + _toppingsCostInCents) * _quantity)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => context.go('/cart'),
                    child: const Text(
                      'View Cart',
                      style: TextStyle(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
