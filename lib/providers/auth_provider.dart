import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/app_user.dart';

class AuthProvider extends ChangeNotifier {
  static const primaryAdminEmails = {
    'admin@chillvilletreats.com',
    'admin@urbanindulge.com',
  };

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  AppUser? _currentUser;
  List<AppUser> _allUsers = [];

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isPrimaryAdmin =>
      primaryAdminEmails.contains(_currentUser?.email.toLowerCase());

  Future<void> init() async {
    _auth.authStateChanges().listen((firebaseUser) async {
      if (firebaseUser == null) {
        _currentUser = null;
        _allUsers = [];
        notifyListeners();
        return;
      }
      await _loadCurrentUser(firebaseUser);
    });
  }

  Future<void> _loadCurrentUser(User firebaseUser) async {
    try {
      final doc =
          await _db.collection('users').doc(firebaseUser.uid).get();
      if (doc.exists) {
        _currentUser = AppUser.fromFirestore(doc);
      } else {
        _currentUser = AppUser(
          id: firebaseUser.uid,
          name: firebaseUser.displayName ?? '',
          email: firebaseUser.email ?? '',
          isAdmin: primaryAdminEmails.contains(firebaseUser.email?.toLowerCase()),
        );
      }
    } catch (_) {
      _currentUser = null;
    }
    notifyListeners();
    if (isPrimaryAdmin) await _loadAllUsers();
  }

  Future<void> _loadAllUsers() async {
    final snap = await _db.collection('users').get();
    _allUsers = snap.docs.map((d) => AppUser.fromFirestore(d)).toList();
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return _errorMessage(e);
    }
  }

  Future<String?> signUp(String name, String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user!.uid;
      final isAdmin = primaryAdminEmails.contains(email.trim().toLowerCase());
      await _db.collection('users').doc(uid).set({
        'id': uid,
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'isAdmin': isAdmin,
      });
      return null;
    } on FirebaseAuthException catch (e) {
      return _errorMessage(e);
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<String?> updateProfile({String? name, String? phone}) async {
    final firebaseUser = _auth.currentUser;
    final current = _currentUser;
    if (firebaseUser == null || current == null) return 'Not signed in.';
    try {
      final newName = name?.trim() ?? current.name;
      final newPhone = phone == null
          ? current.phone
          : (phone.trim().isEmpty ? null : phone.trim());

      await _db.collection('users').doc(firebaseUser.uid).update({
        'name': newName,
        'phone': newPhone,
      });
      if (name != null) await firebaseUser.updateDisplayName(newName);

      _currentUser = AppUser(
        id: current.id,
        name: newName,
        email: current.email,
        phone: newPhone,
        isAdmin: current.isAdmin,
      );
      notifyListeners();
      return null;
    } catch (_) {
      return 'Could not update profile. Please try again.';
    }
  }

  Future<String?> changePassword(
      String currentPassword, String newPassword) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) return 'Not signed in.';
    try {
      final cred = EmailAuthProvider.credential(
          email: user.email!, password: currentPassword);
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(newPassword);
      return null;
    } on FirebaseAuthException catch (e) {
      return _errorMessage(e);
    }
  }

  /// Deletes the signed-in user's login and profile record. Their past
  /// orders are kept in the store's records.
  Future<String?> deleteAccount(String currentPassword) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) return 'Not signed in.';
    try {
      final cred = EmailAuthProvider.credential(
          email: user.email!, password: currentPassword);
      await user.reauthenticateWithCredential(cred);
      await _db.collection('users').doc(user.uid).delete();
      await user.delete();
      return null;
    } on FirebaseAuthException catch (e) {
      return _errorMessage(e);
    } catch (_) {
      return 'Could not delete account. Please try again.';
    }
  }

  Future<String?> setAdminAccess(String email, {required bool grant}) async {
    if (!isPrimaryAdmin) return 'Only the primary admin can manage access.';
    final e = email.trim().toLowerCase();
    if (primaryAdminEmails.contains(e)) return 'Cannot modify the primary admin account.';

    final query = await _db
        .collection('users')
        .where('email', isEqualTo: e)
        .limit(1)
        .get();

    if (query.docs.isEmpty) return 'No account found with that email.';

    await query.docs.first.reference.update({'isAdmin': grant});

    final idx = _allUsers.indexWhere((u) => u.email.toLowerCase() == e);
    if (idx != -1) {
      _allUsers[idx] = _allUsers[idx].copyWith(isAdmin: grant);
      notifyListeners();
    }
    return null;
  }

  List<AppUser> getAllUsers() => List.unmodifiable(_allUsers);

  String _errorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'requires-recent-login':
        return 'Please sign out and back in, then try again.';
      default:
        return e.message ?? 'An error occurred. Please try again.';
    }
  }
}
