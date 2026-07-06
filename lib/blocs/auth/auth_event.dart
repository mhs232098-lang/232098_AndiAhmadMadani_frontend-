// PATH: lib/blocs/auth/auth_event.dart

import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Event yang dipicu saat pengguna menekan tombol "Sign In"
class LoginRequested extends AuthEvent {
  final String email;
  final String password;
  final String token;

  LoginRequested({required this.email, required this.password, required this.token});

  @override
  List<Object?> get props => [email, password, token];
}