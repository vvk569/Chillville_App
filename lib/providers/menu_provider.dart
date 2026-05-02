import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/menu_item.dart';
import '../models/category.dart';
import '../data/menu_data.dart' as seed;

class MenuProvider extends ChangeNotifier {
  static const _key = 'menu_items_v2';

  // Start with seed so screens never flash empty on cold start.
  List<MenuItem> _items = List<MenuItem>.from(seed.menuItems);

  List<MenuItem> get allItems => List.unmodifiable(_items);

  // ── Public queries ──────────────────────────────────────────────────────────

  /// All items in a category (admin view — includes unavailable).
  List<MenuItem> getItemsByCategory(CategorySlug slug) =>
      _items.where((i) => i.categorySlug == slug).toList();

  /// Available items only (user-facing views).
  List<MenuItem> getAvailableByCategory(CategorySlug slug) =>
      _items.where((i) => i.categorySlug == slug && i.isAvailable).toList();

  List<MenuItem> getPopularItems() =>
      _items.where((i) => i.popular && i.isAvailable).toList();

  MenuItem? getItemById(String id) {
    try {
      return _items.firstWhere((i) => i.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── Init ────────────────────────────────────────────────────────────────────

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        final list = (jsonDecode(raw) as List)
            .map((e) => MenuItem.fromJson(e as Map<String, dynamic>))
            .toList();
        _items = list;
        notifyListeners();
      } catch (_) {
        // Corrupt data — fall back to seed (already set).
      }
    }
  }

  // ── CRUD ────────────────────────────────────────────────────────────────────

  Future<void> addItem(MenuItem item) async {
    _items.add(item);
    notifyListeners();
    await _persist();
  }

  Future<void> updateItem(MenuItem item) async {
    final idx = _items.indexWhere((i) => i.id == item.id);
    if (idx == -1) return;
    _items[idx] = item;
    notifyListeners();
    await _persist();
  }

  Future<void> deleteItem(String id) async {
    _items.removeWhere((i) => i.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> toggleAvailability(String id) async {
    final idx = _items.indexWhere((i) => i.id == id);
    if (idx == -1) return;
    _items[idx] = _items[idx].copyWith(isAvailable: !_items[idx].isAvailable);
    notifyListeners();
    await _persist();
  }

  // ── Persistence ─────────────────────────────────────────────────────────────

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(_items.map((i) => i.toJson()).toList()));
  }
}
