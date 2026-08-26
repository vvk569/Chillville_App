import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../models/menu_item.dart';
import '../providers/cart_provider.dart';
import '../providers/menu_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/app_bottom_nav_bar.dart';
import '../widgets/menu_item_card.dart';

/// Shows the items within one subcategory of a category, e.g. Bakery > Cookies.
/// Reached by tapping a subcategory tile on [CategoryScreen] for categories
/// in [drillDownSubcategoryCategories].
class SubcategoryScreen extends StatelessWidget {
  final String categorySlug;
  final String subcategorySlugParam;

  const SubcategoryScreen({
    super.key,
    required this.categorySlug,
    required this.subcategorySlugParam,
  });

  CategorySlug? _parseSlug() {
    try {
      return CategorySlug.values.firstWhere((s) => s.slug == categorySlug);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final slug = _parseSlug();
    if (slug == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Not Found')),
        body: const Center(child: Text('Category not found')),
      );
    }

    final categoryItems =
        context.watch<MenuProvider>().getAvailableByCategory(slug);
    final matchingNames = categoryItems
        .map((i) => i.subcategory)
        .whereType<String>()
        .toSet()
        .where((s) => subcategorySlug(s) == subcategorySlugParam);
    final subcategoryName =
        matchingNames.isEmpty ? null : matchingNames.first;

    if (subcategoryName == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Not Found')),
        body: const Center(child: Text('Subcategory not found')),
      );
    }

    final items =
        categoryItems.where((i) => i.subcategory == subcategoryName).toList();
    final hasSubSections = items.any((i) => i.subSection != null);

    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: Material(
            color: AppColors.primary,
            shape: const CircleBorder(),
            elevation: 2,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => context.pop(),
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.arrow_back,
                    color: AppColors.textPrimary, size: 20),
              ),
            ),
          ),
        ),
        title: Text(
          subcategoryName,
          style: const TextStyle(
            fontFamily: 'PlayfairDisplay',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.only(
          top: 8,
          bottom: kBottomNavigationBarHeight +
              MediaQuery.of(context).padding.bottom +
              8,
        ),
        children: hasSubSections
            ? [
                for (final section in items
                    .map((i) => i.subSection)
                    .whereType<String>()
                    .toSet()) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                    child: Text(
                      section,
                      style: const TextStyle(
                        fontFamily: 'PlayfairDisplay',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  for (final item
                      in items.where((i) => i.subSection == section))
                    _buildItemCard(context, item),
                ],
                for (final item in items.where((i) => i.subSection == null))
                  _buildItemCard(context, item),
              ]
            : [for (final item in items) _buildItemCard(context, item)],
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, MenuItem item) {
    return Consumer<CartProvider>(
      builder: (context, cart, _) => MenuItemCard(
        item: item,
        onTap: () => context.push('/menu/item/${item.id}'),
        onAddToCart: () {
          cart.addItem(item);
          HapticFeedback.lightImpact();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${item.name} added to cart'),
              duration: const Duration(seconds: 1),
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppColors.cta,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        },
      ),
    );
  }
}
