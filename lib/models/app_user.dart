import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String id;
  final String name;
  final String email;
  final bool isAdmin;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.isAdmin = false,
  });

  AppUser copyWith({String? name, bool? isAdmin}) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'name': name,
        'email': email,
        'isAdmin': isAdmin,
      };

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUser(
      id: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      isAdmin: data['isAdmin'] as bool? ?? false,
    );
  }
}
