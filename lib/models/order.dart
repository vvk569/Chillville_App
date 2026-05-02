import 'cart_item.dart';

enum OrderType { pickup, delivery }

class Order {
  final String id;
  final List<CartItem> items;
  final int subtotalInCents;
  final int taxInCents;
  final int totalInCents;
  final String customerName;
  final String customerPhone;
  final OrderType orderType;
  final DateTime placedAt;

  const Order({
    required this.id,
    required this.items,
    required this.subtotalInCents,
    required this.taxInCents,
    required this.totalInCents,
    required this.customerName,
    required this.customerPhone,
    required this.orderType,
    required this.placedAt,
  });
}
