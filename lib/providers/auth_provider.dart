import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../models/user_role.dart';

class AuthProvider extends ChangeNotifier {
  static const primaryAdminEmails = {
    'admin@chillvilletreats.com',
    'admin@urbanindulge.com',
  };

  /// The only account allowed to assign roles to other users.
  static const _roleAssignerEmail = 'admin@urbanindulge.com';

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  AppUser? _currentUser;
  List<AppUser> _allUsers = [];

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isPrimaryAdmin =>
      primaryAdminEmails.contains(_currentUser?.email.toLowerCase());
  bool get canAssignRoles =>
      _currentUser?.email.toLowerCase() == _roleAssignerEmail;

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
        // One-time migration: accounts created before roles existed only
        // had 'isAdmin', so primary admins land here as generic 'Admin'.
        // Bump them to Super User and persist it.
        final isPrimary =
            primaryAdminEmails.contains(_currentUser!.email.toLowerCase());
        if (isPrimary &&
            doc.data() != null &&
            !(doc.data() as Map<String, dynamic>).containsKey('role')) {
          _currentUser = _currentUser!.copyWith(role: UserRole.superUser);
          await doc.reference.update({
            'role': UserRole.superUser.name,
            'isAdmin': true,
          });
        }
      } else {
        final isPrimary =
            primaryAdminEmails.contains(firebaseUser.email?.toLowerCase());
        _currentUser = AppUser(
          id: firebaseUser.uid,
          name: firebaseUser.displayName ?? '',
          email: firebaseUser.email ?? '',
          role: isPrimary ? UserRole.superUser : UserRole.user,
        );
      }
    } catch (_) {
      _currentUser = null;
    }
    notifyListeners();
    if (canAssignRoles) await _loadAllUsers();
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
      final isPrimary =
          primaryAdminEmails.contains(email.trim().toLowerCase());
      final role = isPrimary ? UserRole.superUser : UserRole.user;
      await _db.collection('users').doc(uid).set({
        'id': uid,
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'role': role.name,
        'isAdmin': role.hasAdminAccess,
      });
      return null;
    } on FirebaseAuthException catch (e) {
      return _errorMessage(e);
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<String?> updateProfile({String? name, String? phone, String? dob}) async {
    final firebaseUser = _auth.currentUser;
    final current = _currentUser;
    if (firebaseUser == null || current == null) return 'Not signed in.';
    try {
      final newName = name?.trim() ?? current.name;
      final newPhone = phone == null
          ? current.phone
          : (phone.trim().isEmpty ? null : phone.trim());
      final newDob = dob == null
          ? current.dob
          : (dob.trim().isEmpty ? null : dob.trim());

      final updated = AppUser(
        id: current.id,
        name: newName,
        email: current.email,
        phone: newPhone,
        dob: newDob,
        role: current.role,
      );

      // set(..., merge: true) instead of update() — some accounts (e.g.
      // primary admins created directly in Firebase) never got a Firestore
      // 'users' doc from the normal sign-up flow, and update() throws on a
      // missing document. This creates it with the full field set if
      // missing, or merges into it if it already exists.
      await _db
          .collection('users')
          .doc(firebaseUser.uid)
          .set(updated.toFirestore(), SetOptions(merge: true));
      if (name != null) await firebaseUser.updateDisplayName(newName);

      _currentUser = updated;
      notifyListeners();
      return null;
    } catch (e) {
      debugPrint('updateProfile failed: $e');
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

  /// Assigns [role] to the user with [email]. Only [canAssignRoles] accounts
  /// may do this, and primary admin accounts can't be modified.
  Future<String?> setUserRole(String email, UserRole role) async {
    if (!canAssignRoles) {
      return 'Only the designated account can assign roles.';
    }
    final e = email.trim().toLowerCase();
    if (primaryAdminEmails.contains(e)) {
      return 'Cannot modify a primary admin account.';
    }

    final query = await _db
        .collection('users')
        .where('email', isEqualTo: e)
        .limit(1)
        .get();

    if (query.docs.isEmpty) return 'No account found with that email.';

    await query.docs.first.reference
        .update({'role': role.name, 'isAdmin': role.hasAdminAccess});

    final idx = _allUsers.indexWhere((u) => u.email.toLowerCase() == e);
    if (idx != -1) {
      _allUsers[idx] = _allUsers[idx].copyWith(role: role);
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
