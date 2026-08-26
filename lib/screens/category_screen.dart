import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../models/menu_item.dart';
import '../providers/cart_provider.dart';
import '../providers/menu_provider.dart';
import '../theme/app_colors.dart';
import '../utils/image_helpers.dart';
import '../widgets/app_bottom_nav_bar.dart';
import '../widgets/menu_item_card.dart';

class CategoryScreen extends StatelessWidget {
  final String categorySlug;

  const CategoryScreen({super.key, required this.categorySlug});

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

    final items = context.watch<MenuProvider>().getAvailableByCategory(slug);

    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            forceElevated: innerBoxIsScrolled,
            backgroundColor: AppColors.textPrimary,
            foregroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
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
              slug.displayName,
              style: const TextStyle(
                fontFamily: 'PlayfairDisplay',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    slug.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, st) =>
                        Container(color: slug.color),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.15),
                          Colors.black.withValues(alpha: 0.6),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          slug.displayName,
                          style: const TextStyle(
                            fontFamily: 'PlayfairDisplay',
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          slug.description,
                          style: TextStyle(
                            fontFamily: 'Lato',
                            fontSize: 13,
                            fontWeight: FontWeight.w300,
                            color: Colors.white.withValues(alpha: 0.85),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        body: ListView(
          padding: EdgeInsets.only(
            top: 8,
            bottom: kBottomNavigationBarHeight +
                MediaQuery.of(context).padding.bottom +
                8,
          ),
          children: _buildItemList(context, slug, items),
        ),
      ),
    );
  }

  List<Widget> _buildItemList(
      BuildContext context, CategorySlug slug, List<MenuItem> items) {
    // Categories with a fixed subcategory structure always show their
    // section headers, even before any items exist in that section.
    final definedOrder = switch (slug) {
      CategorySlug.boba => bobaSubcategoryOrder,
      CategorySlug.bakery => bakerySubcategoryOrder,
      _ => null,
    };

    if (definedOrder != null &&
        drillDownSubcategoryCategories.contains(slug)) {
      return [
        for (final group in definedOrder)
          _buildSubcategoryTile(context, slug, group,
              items.where((i) => i.subcategory == group).length),
      ];
    }

    if (definedOrder == null) {
      final hasSubcategories = items.any((i) => i.subcategory != null);
      if (!hasSubcategories) {
        return items.isEmpty
            ? [_buildEmptyMessage(context)]
            : [for (final item in items) _buildItemCard(context, item)];
      }
      final groupOrder = items
          .where((i) => i.subcategory != null)
          .map((i) => i.subcategory!)
          .toSet()
          .toList();
      return [
        for (final group in groupOrder) ...[
          _buildSectionHeader(group),
          for (final item in items.where((i) => i.subcategory == group))
            _buildItemCard(context, item),
        ],
        for (final item in items.where((i) => i.subcategory == null))
          _buildItemCard(context, item),
      ];
    }

    return [
      for (final group in definedOrder) ...[
        _buildSectionHeader(group),
        if (items.any((i) => i.subcategory == group))
          for (final item in items.where((i) => i.subcategory == group))
            _buildItemCard(context, item)
        else
          _buildEmptyMessage(context),
      ],
      for (final item in items.where((i) => i.subcategory == null))
        _buildItemCard(context, item),
    ];
  }

  Widget _buildSectionHeader(String group) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Text(
          group,
          style: const TextStyle(
            fontFamily: 'PlayfairDisplay',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      );

  Widget _buildSubcategoryTile(BuildContext context, CategorySlug slug,
      String group, int itemCount) {
    final imagePath = subcategoryImagePath(group);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: GestureDetector(
        onTap: () =>
            context.push('/menu/${slug.slug}/${subcategorySlug(group)}'),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              if (imagePath != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    imagePath,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    cacheWidth: cacheDimension(context, 64),
                    cacheHeight: cacheDimension(context, 64),
                  ),
                ),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group,
                      style: const TextStyle(
                        fontFamily: 'PlayfairDisplay',
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      itemCount == 0
                          ? 'Coming soon'
                          : '$itemCount item${itemCount == 1 ? '' : 's'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_forward_rounded,
                    size: 16, color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyMessage(BuildContext context) => const Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Text(
          'No items yet — check back soon!',
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textMuted,
            fontStyle: FontStyle.italic,
          ),
        ),
      );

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
