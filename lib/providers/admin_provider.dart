import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminProvider extends ChangeNotifier {
  static const _keyPrefix = 'admin_img_';

  final Map<String, String> _customPaths = {};
  final ImagePicker _picker = ImagePicker();

  Map<String, String> get customPaths => Map.unmodifiable(_customPaths);

  String? customPath(String itemId) => _customPaths[itemId];

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith(_keyPrefix));
    for (final key in keys) {
      final itemId = key.substring(_keyPrefix.length);
      final path = prefs.getString(key);
      if (path != null && File(path).existsSync()) {
        _customPaths[itemId] = path;
      }
    }
    notifyListeners();
  }

  /// Pick an image from gallery or camera, copy it to app documents, persist.
  /// Returns true if an image was picked and saved.
  Future<bool> pickAndSaveImage(String itemId, ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1200,
    );
    if (picked == null) return false;

    final dir = await getApplicationDocumentsDirectory();
    final dest = File('${dir.path}/custom_img_$itemId.jpg');
    await File(picked.path).copy(dest.path);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_keyPrefix$itemId', dest.path);

    _customPaths[itemId] = dest.path;
    notifyListeners();
    return true;
  }

  Future<void> clearCustomImage(String itemId) async {
    final path = _customPaths.remove(itemId);
    if (path != null) {
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_keyPrefix$itemId');
    notifyListeners();
  }
}
