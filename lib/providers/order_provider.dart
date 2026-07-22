import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter/foundation.dart';
import '../models/order.dart';
import '../models/cart_item.dart';
import '../services/notification_service.dart';
import '../utils/order_utils.dart';

class OrderProvider extends ChangeNotifier {
  static const _collection = 'orders';

  final _db = FirebaseFirestore.instance;
  StreamSubscription<QuerySnapshot>? _sub;

  List<Order> _orders = [];
  List<Order> get orders => _orders;

  List<Order> get activeOrders => _orders
      .where((o) =>
          o.status != OrderStatus.completed &&
          o.status != OrderStatus.cancelled)
      .toList();

  void startListening() {
    _sub?.cancel();
    _sub = _db
        .collection(_collection)
        .orderBy('placedAt', descending: true)
        .snapshots()
        .listen((snap) {
      _orders = snap.docs.map(Order.fromFirestore).toList();
      notifyListeners();
    });
  }

  void stopListening() {
    _sub?.cancel();
    _sub = null;
  }

  Future<String> placeOrder({
    required String customerName,
    required String customerPhone,
    required String? deliveryAddress,
    required OrderType orderType,
    required List<CartItem> cartItems,
    required int subtotalInCents,
  }) async {
    final tax = calculateTax(subtotalInCents);
    final total = subtotalInCents + tax;
    final orderId = generateOrderNumber();
    final estimatedMinutes = orderType == OrderType.pickup ? 15 : 30;
    final fcmToken = await NotificationService.getToken();

    final order = Order(
      id: orderId,
      customerName: customerName,
      customerPhone: customerPhone,
      deliveryAddress: deliveryAddress,
      fcmToken: fcmToken,
      orderType: orderType,
      status: OrderStatus.pending,
      items: cartItems.map(OrderLineItem.fromCartItem).toList(),
      subtotalInCents: subtotalInCents,
      taxInCents: tax,
      totalInCents: total,
      estimatedMinutes: estimatedMinutes,
      placedAt: DateTime.now(),
    );

    await _db.collection(_collection).doc(orderId).set(order.toFirestore());
    return orderId;
  }

  Future<void> updateStatus(String orderId, OrderStatus newStatus) async {
    await _db
        .collection(_collection)
        .doc(orderId)
        .update({'status': newStatus.name});
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
