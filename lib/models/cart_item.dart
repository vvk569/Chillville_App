import 'menu_item.dart';

class CartItem {
  final MenuItem menuItem;
  int quantity;

  CartItem({required this.menuItem, this.quantity = 1});

  int get subtotalInCents => menuItem.priceInCents * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(menuItem: menuItem, quantity: quantity ?? this.quantity);
  }

  Map<String, dynamic> toJson() => {
        'id': menuItem.id,
        'quantity': quantity,
      };
}
