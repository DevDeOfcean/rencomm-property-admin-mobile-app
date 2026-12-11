import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthRegisterRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final String? phone;
  final String companyName;
  final bool isEditingPending;

  const AuthRegisterRequested({
    required this.name,
    required this.email,
    required this.password,
    this.phone,
    this.companyName = '',
    this.isEditingPending = false,
  });

  @override
  List<Object?> get props => [
    name,
    email,
    password,
    phone,
    companyName,
    isEditingPending,
  ];
}

class AuthUpdatePendingRegistration extends AuthEvent {
  final String name;
  final String email;
  final String phone;
  final String companyName;
  final String password;

  const AuthUpdatePendingRegistration({
    required this.name,
    required this.email,
    required this.phone,
    required this.companyName,
    required this.password,
  });

  @override
  List<Object?> get props => [name, email, phone, companyName, password];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthGetCurrentUser extends AuthEvent {
  const AuthGetCurrentUser();
}

