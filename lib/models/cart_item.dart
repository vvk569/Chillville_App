import 'menu_item.dart';
import 'topping.dart';

class CartItem {
  final MenuItem menuItem;
  int quantity;
  final List<Topping> toppings;

  CartItem({
    required this.menuItem,
    this.quantity = 1,
    this.toppings = const [],
  });

  int get unitPriceInCents =>
      menuItem.priceInCents + toppings.fold(0, (sum, t) => sum + t.priceInCents);

  int get subtotalInCents => unitPriceInCents * quantity;

  /// Identifies a cart line by menu item + exact topping selection, so the
  /// same drink with a different topping selection doesn't merge into one line.
  String get lineKey {
    final toppingIds = toppings.map((t) => t.id).toList()..sort();
    return '${menuItem.id}::${toppingIds.join(',')}';
  }

  CartItem copyWith({int? quantity}) {
    return CartItem(
      menuItem: menuItem,
      quantity: quantity ?? this.quantity,
      toppings: toppings,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': menuItem.id,
        'quantity': quantity,
        'toppingIds': toppings.map((t) => t.id).toList(),
      };
}
