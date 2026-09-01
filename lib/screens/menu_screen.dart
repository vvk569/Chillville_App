import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/category.dart';
import '../widgets/category_card.dart';
import '../widgets/chillville_logo.dart';
import '../theme/app_colors.dart';
import '../utils/page_transitions.dart';
import 'search_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const ChillvilleLogo(variant: LogoVariant.compact),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search menu',
            onPressed: () => Navigator.push(
              context,
              instantRoute((_) => const SearchScreen()),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(28),
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'What are you craving today?',
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 13,
                  fontWeight: FontWeight.w300,
                  color: AppColors.textMuted,
                  letterSpacing: 0.1,
                ),
              ),
            ),
          ),
        ),
      ),
      body: GridView.builder(
        padding: EdgeInsets.fromLTRB(
          12, 12, 12,
          kBottomNavigationBarHeight + MediaQuery.of(context).padding.bottom + 12,
        ),
        physics: const AlwaysScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.9,
        ),
        itemCount: categoryOrder.length,
        itemBuilder: (context, index) {
          final slug = categoryOrder[index];
          return CategoryCard(
            category: slug,
            onTap: () => context.push('/menu/${slug.slug}'),
          );
        },
      ),
    );
  }
}
