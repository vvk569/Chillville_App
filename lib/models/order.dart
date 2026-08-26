import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item.dart';

enum OrderType { pickup, delivery }

enum OrderStatus { pending, preparing, ready, completed, cancelled }

extension OrderStatusX on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:    return 'Pending';
      case OrderStatus.preparing:  return 'Preparing';
      case OrderStatus.ready:      return 'Ready';
      case OrderStatus.completed:  return 'Completed';
      case OrderStatus.cancelled:  return 'Cancelled';
    }
  }

  String get next {
    switch (this) {
      case OrderStatus.pending:   return 'preparing';
      case OrderStatus.preparing: return 'ready';
      case OrderStatus.ready:     return 'completed';
      default:                    return '';
    }
  }

  String get nextLabel {
    switch (this) {
      case OrderStatus.pending:   return 'Start Preparing';
      case OrderStatus.preparing: return 'Mark Ready';
      case OrderStatus.ready:     return 'Complete Order';
      default:                    return '';
    }
  }
}

class OrderLineItem {
  final String name;
  final String emoji;
  final int quantity;
  final int subtotalInCents;
  final List<String> toppingNames;

  const OrderLineItem({
    required this.name,
    required this.emoji,
    required this.quantity,
    required this.subtotalInCents,
    this.toppingNames = const [],
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'emoji': emoji,
        'quantity': quantity,
        'subtotalInCents': subtotalInCents,
        'toppingNames': toppingNames,
      };

  factory OrderLineItem.fromMap(Map<String, dynamic> m) => OrderLineItem(
        name: m['name'] as String,
        emoji: m['emoji'] as String? ?? '',
        quantity: m['quantity'] as int,
        subtotalInCents: m['subtotalInCents'] as int,
        toppingNames: (m['toppingNames'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList(),
      );

  factory OrderLineItem.fromCartItem(CartItem c) => OrderLineItem(
        name: c.menuItem.name,
        emoji: c.menuItem.emoji,
        quantity: c.quantity,
        subtotalInCents: c.subtotalInCents,
        toppingNames: c.toppings.map((t) => t.name).toList(),
      );
}

class Order {
  final String id;
  final String customerName;
  final String customerPhone;
  final String? deliveryAddress;
  final String? fcmToken;
  final OrderType orderType;
  final OrderStatus status;
  final List<OrderLineItem> items;
  final int subtotalInCents;
  final int taxInCents;
  final int totalInCents;
  final int estimatedMinutes;
  final DateTime placedAt;

  const Order({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    this.deliveryAddress,
    this.fcmToken,
    required this.orderType,
    required this.status,
    required this.items,
    required this.subtotalInCents,
    required this.taxInCents,
    required this.totalInCents,
    required this.estimatedMinutes,
    required this.placedAt,
  });

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'deliveryAddress': deliveryAddress,
        'fcmToken': fcmToken,
        'orderType': orderType == OrderType.pickup ? 'pickup' : 'delivery',
        'status': status.name,
        'items': items.map((i) => i.toMap()).toList(),
        'subtotalInCents': subtotalInCents,
        'taxInCents': taxInCents,
        'totalInCents': totalInCents,
        'estimatedMinutes': estimatedMinutes,
        'placedAt': Timestamp.fromDate(placedAt),
      };

  factory Order.fromFirestore(DocumentSnapshot doc) {
    final m = doc.data() as Map<String, dynamic>;
    return Order(
      id: m['id'] as String? ?? doc.id,
      customerName: m['customerName'] as String? ?? '',
      customerPhone: m['customerPhone'] as String? ?? '',
      deliveryAddress: m['deliveryAddress'] as String?,
      fcmToken: m['fcmToken'] as String?,
      orderType: m['orderType'] == 'delivery'
          ? OrderType.delivery
          : OrderType.pickup,
      status: OrderStatus.values.firstWhere(
        (s) => s.name == m['status'],
        orElse: () => OrderStatus.pending,
      ),
      items: (m['items'] as List<dynamic>? ?? [])
          .map((e) => OrderLineItem.fromMap(e as Map<String, dynamic>))
          .toList(),
      subtotalInCents: m['subtotalInCents'] as int? ?? 0,
      taxInCents: m['taxInCents'] as int? ?? 0,
      totalInCents: m['totalInCents'] as int? ?? 0,
      estimatedMinutes: m['estimatedMinutes'] as int? ?? 15,
      placedAt: (m['placedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Order copyWith({OrderStatus? status}) => Order(
        id: id,
        customerName: customerName,
        customerPhone: customerPhone,
        deliveryAddress: deliveryAddress,
        fcmToken: fcmToken,
        orderType: orderType,
        status: status ?? this.status,
        items: items,
        subtotalInCents: subtotalInCents,
        taxInCents: taxInCents,
        totalInCents: totalInCents,
        estimatedMinutes: estimatedMinutes,
        placedAt: placedAt,
      );
}
