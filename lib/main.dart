import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'providers/cart_provider.dart';
import 'providers/admin_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/menu_provider.dart';
import 'router.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(const ChillvilleApp());
}

class ChillvilleApp extends StatelessWidget {
  const ChillvilleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()..init()),
        ChangeNotifierProvider(create: (_) => AuthProvider()..init()),
        ChangeNotifierProvider(create: (_) => MenuProvider()..init()),
      ],
      child: MaterialApp.router(
        title: 'Chillville',
        theme: buildAppTheme(),
        routerConfig: appRouter,
        debugShowCheckedModeBanner: false,
        // Full-app gradient background: 70% soft peach → 30% sage
        builder: (context, child) => Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFF4EC), // soft peach (top-left)
                Color(0xFFFFF0E8), // soft peach (mid)
                Color(0xFFEFF5EE), // light sage (bottom-right)
              ],
              stops: [0.0, 0.70, 1.0],
            ),
          ),
          child: child!,
        ),
      ),
    );
  }
}
