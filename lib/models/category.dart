import 'package:flutter/material.dart';

enum CategorySlug { boba, bakery, donuts, iceCream, shakes, lunch }

extension CategorySlugExtension on CategorySlug {
  String get slug {
    switch (this) {
      case CategorySlug.boba:
        return 'boba';
      case CategorySlug.bakery:
        return 'bakery';
      case CategorySlug.donuts:
        return 'donuts';
      case CategorySlug.iceCream:
        return 'ice-cream';
      case CategorySlug.shakes:
        return 'shakes';
      case CategorySlug.lunch:
        return 'lunch';
    }
  }

  String get displayName {
    switch (this) {
      case CategorySlug.boba:
        return 'Boba';
      case CategorySlug.bakery:
        return 'Bakery';
      case CategorySlug.donuts:
        return 'Donuts';
      case CategorySlug.iceCream:
        return 'Ice Cream';
      case CategorySlug.shakes:
        return 'Ice Cream Shakes';
      case CategorySlug.lunch:
        return 'Lunch';
    }
  }

  String get emoji {
    switch (this) {
      case CategorySlug.boba:
        return '🧋';
      case CategorySlug.bakery:
        return '🥐';
      case CategorySlug.donuts:
        return '🍩';
      case CategorySlug.iceCream:
        return '🍦';
      case CategorySlug.shakes:
        return '🥤';
      case CategorySlug.lunch:
        return '🥗';
    }
  }

  String get description {
    switch (this) {
      case CategorySlug.boba:
        return 'Handcrafted milk teas, fruit teas & more';
      case CategorySlug.bakery:
        return 'Fresh-baked pastries, cookies & treats';
      case CategorySlug.donuts:
        return 'Glazed, filled & sprinkled fresh daily';
      case CategorySlug.iceCream:
        return 'Premium scoops, sundaes & specialties';
      case CategorySlug.shakes:
        return 'Thick & creamy hand-spun milkshakes';
      case CategorySlug.lunch:
        return 'Fresh bowls, sandwiches & light bites';
    }
  }

  String get imagePath {
    switch (this) {
      case CategorySlug.boba:
        return 'assets/images/categories/boba.jpg';
      case CategorySlug.bakery:
        return 'assets/images/categories/bakery.jpg';
      case CategorySlug.donuts:
        return 'assets/images/categories/donuts.jpg';
      case CategorySlug.iceCream:
        return 'assets/images/categories/ice_cream.jpg';
      case CategorySlug.shakes:
        return 'assets/images/categories/shakes.jpg';
      case CategorySlug.lunch:
        return 'assets/images/categories/lunch.jpg';
    }
  }

  Color get color {
    switch (this) {
      case CategorySlug.boba:
        // Dusty rose — peach family
        return const Color(0xFFF4C5D3);
      case CategorySlug.bakery:
        // Light bisque — lighter peach, warm
        return const Color(0xFFFFE4C8);
      case CategorySlug.donuts:
        // Soft rose pink
        return const Color(0xFFF9C8D8);
      case CategorySlug.iceCream:
        // Peach-pink — deeper peach tint
        return const Color(0xFFFFD1BA);
      case CategorySlug.shakes:
        // Soft sage-green — sage family
        return const Color(0xFFC5D4C0);
      case CategorySlug.lunch:
        // Warm sand — bridges peach & sage
        return const Color(0xFFD9CBAD);
    }
  }
}

const List<CategorySlug> categoryOrder = [
  CategorySlug.boba,
  CategorySlug.bakery,
  CategorySlug.donuts,
  CategorySlug.iceCream,
  CategorySlug.shakes,
  CategorySlug.lunch,
];

/// Section order for Boba's subcategory groupings.
const List<String> bobaSubcategoryOrder = [
  'Milk Teas',
  'Fruit Teas',
  'Matcha Mood',
  'Premium Teas',
  'Slushies',
];

/// Section order for Bakery's subcategory groupings.
const List<String> bakerySubcategoryOrder = [
  'Cookies',
  'Muffins',
];

/// Categories whose subcategories are shown as tappable tiles that drill
/// into their own screen, rather than as inline sections on the category
/// screen itself (that's Boba's behavior).
const Set<CategorySlug> drillDownSubcategoryCategories = {
  CategorySlug.bakery,
};

/// URL-safe slug for a subcategory name, e.g. 'Cookies' -> 'cookies'.
String subcategorySlug(String name) => name
    .toLowerCase()
    .replaceAll(RegExp(r"[^a-z0-9]+"), '-')
    .replaceAll(RegExp(r'^-+|-+$'), '');

/// Optional photo for a subcategory tile (e.g. on the Bakery screen).
/// Falls back to a plain text tile when there's no image for it yet.
String? subcategoryImagePath(String name) {
  switch (name) {
    case 'Muffins':
      return 'assets/images/subcategories/muffins.jpg';
    default:
      return null;
  }
}
