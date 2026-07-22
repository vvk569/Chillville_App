import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/menu_item.dart';
import '../models/category.dart';
import '../data/menu_data.dart' as seed;

class MenuProvider extends ChangeNotifier {
  static const _collection = 'menuItems';

  final _db = FirebaseFirestore.instance;
  List<MenuItem> _items = List<MenuItem>.from(seed.menuItems);
  StreamSubscription<QuerySnapshot>? _sub;
  StreamSubscription<User?>? _authSub;
  bool _firestoreLoaded = false;

  List<MenuItem> get allItems => List.unmodifiable(_items);

  List<MenuItem> getItemsByCategory(CategorySlug slug) =>
      _items.where((i) => i.categorySlug == slug).toList();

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

  Future<void> init() async {
    // Try seeding immediately (succeeds if already logged in)
    await _trySeed();

    // Retry seeding when a user logs in (handles first-launch case)
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (user != null) await _trySeed();
    });

    _sub = _db.collection(_collection).snapshots().listen(
      (snap) {
        if (snap.docs.isNotEmpty || _firestoreLoaded) {
          _firestoreLoaded = true;
          _items = snap.docs.map((d) => MenuItem.fromFirestore(d)).toList();
          notifyListeners();
        }
      },
      onError: (_) {
        // Stream error — keep showing local seed data
      },
    );
  }

  Future<void> _trySeed() async {
    try {
      final snap = await _db.collection(_collection).limit(1).get();
      if (snap.docs.isEmpty) await _seed();
    } catch (_) {}
  }

  Future<void> _seed() async {
    final batch = _db.batch();
    for (final item in seed.menuItems) {
      batch.set(_db.collection(_collection).doc(item.id), item.toFirestore());
    }
    await batch.commit();
  }

  Future<void> addItem(MenuItem item) async {
    await _db.collection(_collection).doc(item.id).set(item.toFirestore());
  }

  Future<void> updateItem(MenuItem item) async {
    await _db.collection(_collection).doc(item.id).update(item.toFirestore());
  }

  Future<void> deleteItem(String id) async {
    await _db.collection(_collection).doc(id).delete();
  }

  Future<void> toggleAvailability(String id) async {
    final item = getItemById(id);
    if (item == null) return;
    await _db
        .collection(_collection)
        .doc(id)
        .update({'isAvailable': !item.isAvailable});
  }

  @override
  void dispose() {
    _sub?.cancel();
    _authSub?.cancel();
    super.dispose();
  }
}
