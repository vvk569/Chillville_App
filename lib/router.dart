import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/home_screen.dart';
import 'screens/menu_screen.dart';
import 'screens/category_screen.dart';
import 'screens/item_detail_screen.dart';
import 'screens/subcategory_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/confirmation_screen.dart';
import 'screens/admin_screen.dart';
import 'screens/profile_screen.dart';
import 'widgets/app_bottom_nav_bar.dart';

/// Every route lands instantly, no animation — used app-wide.
Page<T> _instantPage<T>(LocalKey key, Widget child) =>
    NoTransitionPage<T>(key: key, child: child);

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
          pageBuilder: (context, state) =>
              _instantPage(state.pageKey, const HomeScreen()),
        ),
        GoRoute(
          path: '/menu',
          pageBuilder: (context, state) =>
              _instantPage(state.pageKey, const MenuScreen()),
          routes: [
            // Declared before ':category' — go_router matches routes in
            // declaration order, and ':category'/':subcategory' are fully
            // dynamic segments that would otherwise swallow 'item/:id' too
            // (matching category='item', subcategory=<id>) before this
            // more specific literal route ever gets a chance to match.
            GoRoute(
              path: 'item/:id',
              parentNavigatorKey: _rootNavigatorKey,
              pageBuilder: (context, state) => _instantPage(
                state.pageKey,
                ItemDetailScreen(itemId: state.pathParameters['id']!),
              ),
            ),
            GoRoute(
              path: ':category',
              parentNavigatorKey: _rootNavigatorKey,
              pageBuilder: (context, state) => _instantPage(
                state.pageKey,
                CategoryScreen(categorySlug: state.pathParameters['category']!),
              ),
              routes: [
                GoRoute(
                  path: ':subcategory',
                  parentNavigatorKey: _rootNavigatorKey,
                  pageBuilder: (context, state) => _instantPage(
                    state.pageKey,
                    SubcategoryScreen(
                      categorySlug: state.pathParameters['category']!,
                      subcategorySlugParam:
                          state.pathParameters['subcategory']!,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/cart',
          pageBuilder: (context, state) =>
              _instantPage(state.pageKey, const CartScreen()),
        ),
        GoRoute(
          path: '/admin',
          pageBuilder: (context, state) =>
              _instantPage(state.pageKey, const AdminScreen()),
        ),
      ],
    ),

    // ── Full-screen routes (no nav bar) ──────────────────────────────────
    GoRoute(
      path: '/profile',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) =>
          _instantPage(state.pageKey, const ProfileScreen()),
    ),
    GoRoute(
      path: '/checkout',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) =>
          _instantPage(state.pageKey, const CheckoutScreen()),
    ),
    GoRoute(
      path: '/checkout/confirmation',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return _instantPage(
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
      bottomNavigationBar: AppBottomNavBar(currentIndex: currentIndex),
    );
  }

  int _locationToIndex(String location, bool isAdmin) {
    if (location.startsWith('/menu')) return 1;
    if (location.startsWith('/cart')) return 2;
    if (isAdmin && location.startsWith('/admin')) return 3;
    return 0;
  }
}
