import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/menu_item.dart';
import '../models/cart_item.dart';
import '../models/topping.dart';
import '../data/menu_data.dart';
import '../data/toppings_data.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  static const _storageKey = 'chillville_cart';

  CartProvider() {
    _loadFromStorage();
  }

  List<CartItem> get items => List.unmodifiable(_items);

  int get itemCount => _items.fold(0, (sum, i) => sum + i.quantity);

  int get subtotalInCents =>
      _items.fold(0, (sum, i) => sum + i.subtotalInCents);

  void addItem(MenuItem item, {List<Topping> toppings = const [], int quantity = 1}) {
    final newLineKey = CartItem(menuItem: item, toppings: toppings).lineKey;
    final index = _items.indexWhere((i) => i.lineKey == newLineKey);
    if (index >= 0) {
      _items[index] =
          _items[index].copyWith(quantity: _items[index].quantity + quantity);
    } else {
      _items.add(CartItem(menuItem: item, quantity: quantity, toppings: toppings));
    }
    _saveToStorage();
    notifyListeners();
  }

  void removeItem(String lineKey) {
    _items.removeWhere((i) => i.lineKey == lineKey);
    _saveToStorage();
    notifyListeners();
  }

  void updateQuantity(String lineKey, int quantity) {
    if (quantity <= 0) {
      removeItem(lineKey);
      return;
    }
    final index = _items.indexWhere((i) => i.lineKey == lineKey);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(quantity: quantity);
      _saveToStorage();
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    _saveToStorage();
    notifyListeners();
  }

  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final data = _items.map((i) => i.toJson()).toList();
    await prefs.setString(_storageKey, jsonEncode(data));
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null) {
        final List<dynamic> data = jsonDecode(raw);
        for (final entry in data) {
          final item = getItemById(entry['id'] as String);
          if (item != null) {
            final toppingIds =
                (entry['toppingIds'] as List<dynamic>? ?? []).cast<String>();
            final itemToppings = toppingIds
                .map(toppingById)
                .whereType<Topping>()
                .toList();
            _items.add(CartItem(
              menuItem: item,
              quantity: entry['quantity'] as int,
              toppings: itemToppings,
            ));
          }
        }
        notifyListeners();
      }
    } catch (_) {
      // Ignore storage errors — start with empty cart
    }
  }
}
