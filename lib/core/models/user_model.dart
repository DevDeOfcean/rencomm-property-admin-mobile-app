import 'package:equatable/equatable.dart';
import 'dart:convert';

class UserModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final String role;
  final List<String> permissions;
  final String? employeeId;
  final String? department;
  final List<String> departments;
  final bool isActive;
  final String phone;
  final String? roleId;
  final String? roleName;
  final String? password;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.permissions,
    this.employeeId,
    this.department,
    this.departments = const [],
    this.isActive = true,
    required this.phone,
    this.roleId,
    this.roleName,
    this.password,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final departments = _parseDepartments(
      json['departments'] ?? json['department'],
    );
    return UserModel(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      permissions: List<String>.from(json['permissions'] ?? []),
      employeeId: json['employeeId']?.toString(),
      department: departments.join(', '),
      departments: departments,
      isActive: json['isActive'] ?? true,
      phone: json['phone']?.toString() ?? '',
      roleId: json['appRoleId']?.toString() ?? json['roleId']?.toString(),
      roleName: json['roleName'],
      password: json['password'],
    );
  }

  static List<String> _parseDepartments(dynamic value) {
    final values = value is List ? value : [value];
    final departments = <String>[];
    for (final item in values) {
      if (item is! String || item.trim().isEmpty) continue;
      final trimmed = item.trim();
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is List) {
          departments.addAll(
            decoded.whereType<String>().map((department) => department.trim()),
          );
          continue;
        }
      } on FormatException {
        // Existing records contain a single department name as plain text.
      }
      departments.add(trimmed);
    }
    return departments.toSet().toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'permissions': permissions,
      'employeeId': employeeId,
      'department': department,
      'departments': departments,
      'isActive': isActive,
      'phone': phone,
      'roleId': roleId,
      'roleName': roleName,
      'password': password,
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        role,
        permissions,
        employeeId,
        department,
        departments,
        isActive,
        phone,
        roleId,
        roleName,
      ];
}
