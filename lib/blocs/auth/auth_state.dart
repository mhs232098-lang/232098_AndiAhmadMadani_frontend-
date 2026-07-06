// PATH: lib/blocs/auth/auth_state.dart

import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Status awal ketika aplikasi baru dibuka (Form kosong)
class AuthInitial extends AuthState {}

/// Status ketika aplikasi sedang menunggu respons API dari Laravel (Loading spinner muncul)
class AuthLoading extends AuthState {}

/// Status ketika login berhasil dan token JWT sukses didapatkan
class AuthSuccess extends AuthState {
  final String token;
  AuthSuccess({required this.token});

  @override
  List<Object?> get props => [token];
}

/// Status ketika login gagal (Contoh: Email salah, password tidak cocok, atau server mati)
class AuthFailure extends AuthState {
  final String error;
  AuthFailure({required this.error});

  @override
  List<Object?> get props => [error];
}