import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/user_role.dart';
import '../providers/auth_provider.dart';
import '../providers/menu_provider.dart';
import '../theme/app_colors.dart';
import '../utils/page_transitions.dart';
import '../widgets/chillville_logo.dart';
import 'admin_category_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_users_screen.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const ChillvilleLogo(variant: LogoVariant.compact),
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(28),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Consumer<AuthProvider>(
                builder: (context, auth, _) => Text(
                  (auth.currentUser?.role ?? UserRole.user).canManageMenu
                      ? 'Tap a category to manage its items.'
                      : 'Manage orders as they come in.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined),
            tooltip: 'Orders',
            onPressed: () => Navigator.push(
              context,
              instantRoute((_) => const AdminOrdersScreen()),
            ),
          ),
          Consumer<AuthProvider>(
            builder: (context, auth, _) =>
                (auth.currentUser?.role ?? UserRole.user).isSuperUser
                    ? IconButton(
                        icon: const Icon(Icons.analytics_outlined),
                        tooltip: 'Dashboard',
                        onPressed: () => Navigator.push(
                          context,
                          instantRoute((_) => const AdminDashboardScreen()),
                        ),
                      )
                    : const SizedBox.shrink(),
          ),
          Consumer<AuthProvider>(
            builder: (context, auth, _) => auth.canAssignRoles
                ? IconButton(
                    icon: const Icon(Icons.manage_accounts_outlined),
                    tooltip: 'Manage Roles',
                    onPressed: () => Navigator.push(
                      context,
                      instantRoute((_) => const AdminUsersScreen()),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          Consumer<AuthProvider>(
            builder: (context, auth, _) => Container(
              margin: const EdgeInsets.only(right: 16),
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.cta,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                auth.currentUser?.role.label ?? 'Admin',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final role = auth.currentUser?.role ?? UserRole.user;
          if (!role.canManageMenu) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.receipt_long_outlined,
                        size: 40, color: AppColors.textMuted),
                    const SizedBox(height: 12),
                    const Text('Orders access',
                        style: TextStyle(
                          fontFamily: 'PlayfairDisplay',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        )),
                    const SizedBox(height: 6),
                    const Text(
                      'Tap the receipt icon above to view and manage orders.',
                      style:
                          TextStyle(fontSize: 13, color: AppColors.textMuted),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }
          return Consumer<MenuProvider>(
            builder: (context, menu, _) => GridView.builder(
              padding: EdgeInsets.fromLTRB(
                12, 12, 12,
                kBottomNavigationBarHeight +
                    MediaQuery.of(context).padding.bottom +
                    12,
              ),
              physics: const AlwaysScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.88,
              ),
              itemCount: categoryOrder.length,
              itemBuilder: (context, index) {
                final slug = categoryOrder[index];
                final items = menu.getItemsByCategory(slug);
                final unavailableCount =
                    items.where((i) => !i.isAvailable).length;
                return _AdminCategoryCard(
                  slug: slug,
                  itemCount: items.length,
                  unavailableCount: unavailableCount,
                  onTap: () => Navigator.push(
                    context,
                    instantRoute((_) => AdminCategoryScreen(slug: slug)),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ── Admin category card ───────────────────────────────────────────────────────

class _AdminCategoryCard extends StatelessWidget {
  final CategorySlug slug;
  final int itemCount;
  final int unavailableCount;
  final VoidCallback onTap;

  const _AdminCategoryCard({
    required this.slug,
    required this.itemCount,
    required this.unavailableCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: slug.color,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.45),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(slug.emoji,
                      style: const TextStyle(fontSize: 28)),
                ),
                const Spacer(),
                Text(
                  slug.displayName,
                  style: const TextStyle(
                    fontFamily: 'PlayfairDisplay',
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Row(children: [
                  _Chip(label: '$itemCount item${itemCount == 1 ? '' : 's'}'),
                  if (unavailableCount > 0) ...[
                    const SizedBox(width: 5),
                    _Chip(
                      label: '$unavailableCount off',
                      color: AppColors.dangerText.withValues(alpha: 0.12),
                      textColor: AppColors.dangerText,
                    ),
                  ],
                ]),
              ],
            ),
          ),
          Positioned(
            top: 14,
            right: 14,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('→',
                    style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color? color;
  final Color? textColor;
  const _Chip({required this.label, this.color, this.textColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color ?? Colors.white.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: textColor ?? AppColors.textPrimary)),
    );
  }
}
