import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'screens/home_screen.dart';
import 'screens/menu_screen.dart';
import 'screens/category_screen.dart';
import 'screens/item_detail_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/confirmation_screen.dart';
import 'screens/admin_screen.dart';
import 'theme/app_colors.dart';

Page<T> _slidePage<T>(LocalKey key, Widget child) => CustomTransitionPage<T>(
      key: key,
      child: child,
      transitionDuration: const Duration(milliseconds: 200),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1.0, 0.0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        )),
        child: child,
      ),
    );

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    // ── Bottom nav shell ─────────────────────────────────────────────────
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => _ScaffoldWithNavBar(child: child),
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/menu',
          builder: (context, state) => const MenuScreen(),
          routes: [
            GoRoute(
              path: ':category',
              pageBuilder: (context, state) => _slidePage(
                state.pageKey,
                CategoryScreen(categorySlug: state.pathParameters['category']!),
              ),
            ),
            GoRoute(
              path: 'item/:id',
              parentNavigatorKey: _rootNavigatorKey,
              pageBuilder: (context, state) => _slidePage(
                state.pageKey,
                ItemDetailScreen(itemId: state.pathParameters['id']!),
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/cart',
          builder: (context, state) => const CartScreen(),
        ),
        GoRoute(
          path: '/admin',
          builder: (context, state) => const AdminScreen(),
        ),
      ],
    ),

    // ── Full-screen routes (no nav bar) ──────────────────────────────────
    GoRoute(
      path: '/checkout',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) =>
          _slidePage(state.pageKey, const CheckoutScreen()),
    ),
    GoRoute(
      path: '/checkout/confirmation',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return _slidePage(
          state.pageKey,
          ConfirmationScreen(
            orderId: extra['orderId'] as String,
            customerName: extra['customerName'] as String,
            orderType: extra['orderType'] as String,
            total: extra['total'] as int,
            itemCount: extra['itemCount'] as int,
          ),
        );
      },
    ),
  ],
);

class _ScaffoldWithNavBar extends StatelessWidget {
  final Widget child;

  const _ScaffoldWithNavBar({required this.child});

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    final location = GoRouterState.of(context).uri.toString();

    // If user is not admin and somehow lands on /admin, bounce to home
    if (!isAdmin && location.startsWith('/admin')) {
      WidgetsBinding.instance.addPostFrameCallback((_) => context.go('/'));
    }

    final currentIndex = _locationToIndex(location, isAdmin);

    return Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFAF6),
          border: const Border(
              top: BorderSide(color: AppColors.border, width: 0.8)),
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
              icon: _CartIcon(active: false),
              activeIcon: _CartIcon(active: true),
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
      ),
    );
  }

  int _locationToIndex(String location, bool isAdmin) {
    if (location.startsWith('/menu')) return 1;
    if (location.startsWith('/cart')) return 2;
    if (isAdmin && location.startsWith('/admin')) return 3;
    return 0;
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

class _CartIcon extends StatelessWidget {
  final bool active;
  const _CartIcon({required this.active});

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
