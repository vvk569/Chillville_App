import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_user.dart';

class AuthProvider extends ChangeNotifier {
  static const primaryAdminEmail = 'admin@chillvilletreats.com';
  static const _defaultAdminPassword = '@dm!n@';
  static const _usersKey = 'auth_users_v1';
  static const _sessionKey = 'auth_session_v1';

  AppUser? _currentUser;
  List<AppUser> _users = [];

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isPrimaryAdmin =>
      _currentUser?.email.toLowerCase() == primaryAdminEmail;

  static String _hash(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  // ── Initialise ─────────────────────────────────────────────────────────────

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    // Load persisted users
    final raw = prefs.getString(_usersKey);
    if (raw != null) {
      final list = jsonDecode(raw) as List<dynamic>;
      _users = list
          .map((e) => AppUser.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    // Always ensure primary admin exists with the correct password and isAdmin = true
    final idx =
        _users.indexWhere((u) => u.email.toLowerCase() == primaryAdminEmail);
    final adminHash = _hash(_defaultAdminPassword);
    if (idx == -1) {
      _users.add(AppUser(
        id: 'admin_primary',
        name: 'Admin',
        email: primaryAdminEmail,
        passwordHash: adminHash,
        isAdmin: true,
      ));
      await _persist(prefs);
    } else {
      // Re-sync password and admin flag in case either changed
      final existing = _users[idx];
      if (existing.passwordHash != adminHash || !existing.isAdmin) {
        _users[idx] = existing.copyWith(
          passwordHash: adminHash,
          isAdmin: true,
        );
        await _persist(prefs);
      }
    }

    // Restore session
    final session = prefs.getString(_sessionKey);
    if (session != null) {
      try {
        final email = (jsonDecode(session) as Map)['email'] as String;
        _currentUser = _users.firstWhere(
          (u) => u.email.toLowerCase() == email.toLowerCase(),
        );
      } catch (_) {
        await prefs.remove(_sessionKey);
      }
    }

    notifyListeners();
  }

  // ── Login ──────────────────────────────────────────────────────────────────

  /// Returns an error message, or null on success.
  Future<String?> login(String email, String password) async {
    final e = email.trim().toLowerCase();
    final h = _hash(password);
    final idx = _users.indexWhere((u) => u.email.toLowerCase() == e);
    if (idx == -1) return 'No account found with that email.';
    if (_users[idx].passwordHash != h) return 'Incorrect password.';

    _currentUser = _users[idx];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, jsonEncode({'email': _currentUser!.email}));
    notifyListeners();
    return null;
  }

  // ── Sign-up ────────────────────────────────────────────────────────────────

  /// Returns an error message, or null on success.
  Future<String?> signUp(String name, String email, String password) async {
    final e = email.trim().toLowerCase();
    if (name.trim().isEmpty) return 'Name is required.';
    if (!e.contains('@') || !e.contains('.')) return 'Enter a valid email address.';
    if (password.length < 6) return 'Password must be at least 6 characters.';
    if (e == primaryAdminEmail) return 'This email address is reserved.';
    if (_users.any((u) => u.email.toLowerCase() == e)) {
      return 'An account with this email already exists.';
    }

    final user = AppUser(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: e,
      passwordHash: _hash(password),
    );
    _users.add(user);
    _currentUser = user;

    final prefs = await SharedPreferences.getInstance();
    await _persist(prefs);
    await prefs.setString(_sessionKey, jsonEncode({'email': user.email}));
    notifyListeners();
    return null;
  }

  // ── Logout ─────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    notifyListeners();
  }

  // ── Admin user management (primary admin only) ─────────────────────────────

  /// Returns an error message, or null on success.
  Future<String?> setAdminAccess(String email, {required bool grant}) async {
    if (!isPrimaryAdmin) return 'Only the primary admin can manage access.';
    final e = email.trim().toLowerCase();
    if (e == primaryAdminEmail) return 'Cannot modify the primary admin account.';
    final idx = _users.indexWhere((u) => u.email.toLowerCase() == e);
    if (idx == -1) return 'No account found with that email.';

    _users[idx] = _users[idx].copyWith(isAdmin: grant);
    await _persist(await SharedPreferences.getInstance());
    notifyListeners();
    return null;
  }

  List<AppUser> getAllUsers() => List.unmodifiable(_users);

  // ── Persistence ────────────────────────────────────────────────────────────

  Future<void> _persist(SharedPreferences prefs) async {
    await prefs.setString(
        _usersKey, jsonEncode(_users.map((u) => u.toJson()).toList()));
  }
}
