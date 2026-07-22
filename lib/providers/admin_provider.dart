import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

class AdminProvider extends ChangeNotifier {
  static const _collection = 'menuItems';

  final _storage = FirebaseStorage.instance;
  final _db = FirebaseFirestore.instance;
  final _picker = ImagePicker();

  Future<void> init() async {}

  Future<bool> pickAndSaveImage(String itemId, ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1200,
    );
    if (picked == null) return false;

    try {
      final ref = _storage.ref('item_images/$itemId.jpg');
      await ref.putFile(File(picked.path));
      final url = await ref.getDownloadURL();
      await _db.collection(_collection).doc(itemId).update({'imagePath': url});
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> clearCustomImage(String itemId) async {
    try {
      await _storage.ref('item_images/$itemId.jpg').delete();
    } catch (_) {}
    await _db
        .collection(_collection)
        .doc(itemId)
        .update({'imagePath': FieldValue.delete()});
  }
}
