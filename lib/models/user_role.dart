enum UserRole { user, manager, admin, superUser }

extension UserRoleX on UserRole {
  String get label {
    switch (this) {
      case UserRole.user:
        return 'User';
      case UserRole.manager:
        return 'Manager';
      case UserRole.admin:
        return 'Admin';
      case UserRole.superUser:
        return 'Super User';
    }
  }

  /// Any role above plain 'User' can reach the Admin section.
  bool get hasAdminAccess => this != UserRole.user;

  /// Manager, Admin, and Super User can view/update orders.
  bool get canManageOrders =>
      this == UserRole.manager ||
      this == UserRole.admin ||
      this == UserRole.superUser;

  /// Only Admin and Super User can manage the menu (categories/items).
  bool get canManageMenu =>
      this == UserRole.admin || this == UserRole.superUser;

  /// Only Super User can view the analytics dashboard.
  bool get isSuperUser => this == UserRole.superUser;
}

UserRole userRoleFromKey(String? key) => UserRole.values.firstWhere(
      (r) => r.name == key,
      orElse: () => UserRole.user,
    );
