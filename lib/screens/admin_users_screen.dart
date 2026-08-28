import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_user.dart';
import '../models/user_role.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Manage Roles'),
        backgroundColor: Colors.transparent,
      ),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (!auth.canAssignRoles) {
            return const Center(
              child: Text('Only the designated account can assign roles.',
                  style: TextStyle(color: AppColors.textMuted),
                  textAlign: TextAlign.center),
            );
          }

          final users = auth.getAllUsers();
          final others = users
              .where((u) => !AuthProvider.primaryAdminEmails.contains(u.email.toLowerCase()))
              .toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info banner
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(children: [
                  const Icon(Icons.info_outline,
                      size: 18, color: AppColors.cta),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Tap a role to assign it. Manager: orders only. '
                      'Admin: menu + orders. Super User: everything.',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ),
                ]),
              ),

              const Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Text('Registered Users',
                    style: TextStyle(
                      fontFamily: 'PlayfairDisplay',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    )),
              ),

              if (others.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Column(children: [
                      const Text('👥',
                          style: TextStyle(fontSize: 44)),
                      const SizedBox(height: 12),
                      const Text('No users yet',
                          style: TextStyle(
                            fontFamily: 'PlayfairDisplay',
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          )),
                      const SizedBox(height: 6),
                      const Text(
                          'Users will appear here after they sign up.',
                          style: TextStyle(
                              fontSize: 13, color: AppColors.textMuted),
                          textAlign: TextAlign.center),
                    ]),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 40),
                    itemCount: others.length,
                    itemBuilder: (context, i) =>
                        _UserTile(user: others[i]),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final AppUser user;
  const _UserTile({required this.user});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final initial = user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';

    Future<void> assignRole(UserRole role) async {
      final err = await auth.setUserRole(user.email, role);
      if (err != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(err),
            backgroundColor: AppColors.dangerText,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            // Avatar
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: user.isAdmin
                    ? AppColors.cta.withValues(alpha: 0.15)
                    : AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(initial,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: user.isAdmin ? AppColors.cta : AppColors.textMuted,
                    )),
              ),
            ),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        )),
                    const SizedBox(height: 2),
                    Text(user.email,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textMuted)),
                  ]),
            ),
          ]),
          const SizedBox(height: 12),

          // Role selector
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: UserRole.values.map((role) {
              final selected = user.role == role;
              return GestureDetector(
                onTap: selected ? null : () => assignRole(role),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.cta
                        : AppColors.surfaceWarm,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected ? AppColors.cta : AppColors.border,
                    ),
                  ),
                  child: Text(
                    role.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
