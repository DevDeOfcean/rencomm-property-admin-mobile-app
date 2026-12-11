import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../presentation/blocs/auth/auth_bloc.dart';
import '../../presentation/blocs/auth/auth_state.dart';

class PermissionHelper {
  static bool hasAllPermissions(
    BuildContext context,
    List<String> permissions,
  ) =>
      permissions.every((permission) => hasPermission(context, permission));

  static bool hasPermission(BuildContext context, String permission) {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final role = authState.user.role.toLowerCase();
      if (role == 'admin' || role == 'superadmin' || role == 'super_admin') {
        return true;
      }

      final permissions = authState.user.permissions;
      if (permissions.contains(permission)) return true;

      final impliedPermissions = switch (permission) {
        'view_roles' ||
        'add_roles' ||
        'edit_roles' ||
        'delete_roles' =>
          const ['manage_roles'],
        'view_departments' => const ['manage_departments'],
        'view_expenses' => const ['manage_expenses'],
        'view_enquiries' => const ['manage_enquiries'],
        _ => const <String>[],
      };
      return impliedPermissions.any(permissions.contains);
    }
    return false;
  }

  static bool isAdmin(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final role = authState.user.role.toLowerCase();
      return role == 'admin' || role == 'superadmin' || role == 'super_admin';
    }
    return false;
  }
}
