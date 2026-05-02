import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/menu_item.dart';
import '../providers/menu_provider.dart';
import '../theme/app_colors.dart';
import '../utils/currency.dart';
import '../widgets/menu_item_image.dart';
import 'admin_item_form_screen.dart';

class AdminCategoryScreen extends StatelessWidget {
  final CategorySlug slug;
  const AdminCategoryScreen({super.key, required this.slug});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Consumer<MenuProvider>(
          builder: (context, menu, _) {
            final items = menu.getItemsByCategory(slug);
            return CustomScrollView(
              slivers: [
                // ── Collapsing category header (same as user CategoryScreen) ─
                SliverAppBar(
                  expandedHeight: 180,
                  pinned: true,
                  backgroundColor: AppColors.textPrimary,
                  foregroundColor: Colors.white,
                  surfaceTintColor: Colors.transparent,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  title: Text(slug.displayName,
                      style: const TextStyle(
                        fontFamily: 'PlayfairDisplay',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      )),
                  flexibleSpace: FlexibleSpaceBar(
                    collapseMode: CollapseMode.pin,
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(slug.imagePath,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                Container(color: slug.color)),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.15),
                                Colors.black.withValues(alpha: 0.65),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(slug.displayName,
                                  style: const TextStyle(
                                    fontFamily: 'PlayfairDisplay',
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  )),
                              const SizedBox(height: 3),
                              Text(
                                '${items.length} item${items.length == 1 ? '' : 's'}',
                                style: TextStyle(
                                  fontFamily: 'Lato',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w300,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Items ───────────────────────────────────────────────────
                if (items.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(children: [
                        Text(slug.emoji,
                            style: const TextStyle(fontSize: 52)),
                        const SizedBox(height: 12),
                        const Text('No items yet',
                            style: TextStyle(
                                fontFamily: 'PlayfairDisplay',
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 6),
                        const Text('Tap "Add New Item" below to get started.',
                            style: TextStyle(
                                fontSize: 14, color: AppColors.textMuted),
                            textAlign: TextAlign.center),
                      ]),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.only(top: 8),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => _AdminItemTile(item: items[i]),
                        childCount: items.length,
                      ),
                    ),
                  ),

                // ── Add item button ─────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AdminItemFormScreen(initialCategory: slug),
                        ),
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text('Add New Item to ${slug.displayName}'),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ── Item tile ────────────────────────────────────────────────────────────────

class _AdminItemTile extends StatelessWidget {
  final MenuItem item;
  const _AdminItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final menu = context.read<MenuProvider>();

    return Opacity(
      opacity: item.isAvailable ? 1.0 : 0.55,
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => AdminItemFormScreen(item: item)),
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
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
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            // Thumbnail
            Stack(clipBehavior: Clip.none, children: [
              MenuItemImage(
                item: item,
                size: 70,
                borderRadius: BorderRadius.circular(13),
                backgroundColor: AppColors.divider,
              ),
              if (!item.isAvailable)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    alignment: Alignment.center,
                    child: const Text('OFF',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textMuted,
                            letterSpacing: 1)),
                  ),
                ),
            ]),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text(item.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                      if (item.popular)
                        Container(
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.popularBadge
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('⭐',
                              style: TextStyle(fontSize: 10)),
                        ),
                    ]),
                    const SizedBox(height: 3),
                    Text(item.description,
                        style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                            height: 1.3),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 7),
                    Row(children: [
                      Text(formatPrice(item.priceInCents),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.priceAccent,
                          )),
                      const Spacer(),
                      if (!item.isAvailable)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color:
                                AppColors.danger.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('Unavailable',
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.dangerText)),
                        ),
                    ]),
                  ]),
            ),

            // Controls
            const SizedBox(width: 8),
            Column(mainAxisSize: MainAxisSize.min, children: [
              Switch.adaptive(
                value: item.isAvailable,
                onChanged: (_) => menu.toggleAvailability(item.id),
                activeThumbColor: AppColors.cta,
              ),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => AdminItemFormScreen(item: item)),
                ),
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWarm,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(Icons.edit_outlined,
                      size: 16, color: AppColors.textSecondary),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
