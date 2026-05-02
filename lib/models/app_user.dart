class AppUser {
  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final bool isAdmin;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    this.isAdmin = false,
  });

  AppUser copyWith({String? name, String? passwordHash, bool? isAdmin}) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email,
      passwordHash: passwordHash ?? this.passwordHash,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
        'isAdmin': isAdmin,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        passwordHash: json['passwordHash'] as String,
        isAdmin: json['isAdmin'] as bool? ?? false,
      );
}
