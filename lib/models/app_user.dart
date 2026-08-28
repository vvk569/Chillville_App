import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_role.dart';

class AppUser {
  final String id;
  final String name;
  final String email;
  final String? phone;
  /// Stored as an ISO date string, e.g. '1990-01-15'.
  final String? dob;
  final UserRole role;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.dob,
    this.role = UserRole.user,
  });

  bool get isAdmin => role.hasAdminAccess;

  AppUser copyWith({String? name, String? phone, String? dob, UserRole? role}) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      dob: dob ?? this.dob,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'dob': dob,
        'role': role.name,
        // Kept alongside 'role' for any external/legacy readers.
        'isAdmin': role.hasAdminAccess,
      };

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final roleKey = data['role'] as String?;
    final legacyIsAdmin = data['isAdmin'] as bool? ?? false;
    final role = roleKey != null
        ? userRoleFromKey(roleKey)
        : (legacyIsAdmin ? UserRole.admin : UserRole.user);
    return AppUser(
      id: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String?,
      dob: data['dob'] as String?,
      role: role,
    );
  }
}
