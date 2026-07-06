// PATH: lib/blocs/auth/auth_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_event.dart';  // Menggunakan relative import
import 'auth_state.dart';  // Menggunakan relative import
import 'package:flutter_application_akhir/services/api_service.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    
    on<LoginRequested>((event, emit) async {
  emit(AuthLoading());
  try {
    final result = await ApiService.login(event.email, event.password, event.token);
    if (result['token'] != null) {
      emit(AuthSuccess(token: result['token']));
    } else {
      emit(AuthFailure(error: result['message'] ?? 'Login gagal.'));
    }
  } catch (e) {
    emit(AuthFailure(error: 'Gagal terhubung ke server: $e'));
  }
});
  }
}