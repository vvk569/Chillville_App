import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../theme/app_colors.dart';

/// The app's bottom tab bar (Home/Menu/Cart/Admin). Shared between the
/// bottom-nav shell and screens pushed on top of it (e.g. CategoryScreen)
/// that still need the tab bar visible.
class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  const AppBottomNavBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFAF6),
        border: const Border(top: BorderSide(color: AppColors.border, width: 0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: currentIndex,
        onTap: (index) => _onTap(context, index, isAdmin),
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_outlined),
            activeIcon: Icon(Icons.restaurant),
            label: 'Menu',
          ),
          BottomNavigationBarItem(
            icon: AppCartIcon(active: false),
            activeIcon: AppCartIcon(active: true),
            label: 'Cart',
          ),
          if (isAdmin)
            const BottomNavigationBarItem(
              icon: Icon(Icons.admin_panel_settings_outlined),
              activeIcon: Icon(Icons.admin_panel_settings),
              label: 'Admin',
            ),
        ],
      ),
    );
  }

  void _onTap(BuildContext context, int index, bool isAdmin) {
    switch (index) {
      case 0:
        context.go('/');
      case 1:
        context.go('/menu');
      case 2:
        context.go('/cart');
      case 3:
        if (isAdmin) context.go('/admin');
    }
  }
}

class AppCartIcon extends StatelessWidget {
  final bool active;
  const AppCartIcon({super.key, required this.active});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CartProvider>().itemCount;
    final icon = Icon(
      active ? Icons.shopping_bag : Icons.shopping_bag_outlined,
      color: active ? AppColors.tabActive : AppColors.tabInactive,
    );
    if (count == 0) return icon;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        Positioned(
          top: -4,
          right: -6,
          child: Container(
            padding: const EdgeInsets.all(3),
            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
            decoration: const BoxDecoration(
              color: AppColors.cta,
              shape: BoxShape.circle,
            ),
            child: Text(
              count > 99 ? '99+' : '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}
