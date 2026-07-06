// PATH: lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Import BLoC dengan nama package proyek Anda
import 'package:flutter_application_akhir/blocs/auth/auth_bloc.dart';
import 'package:flutter_application_akhir/blocs/vault/vault_bloc.dart';

// Import Screens
import 'package:flutter_application_akhir/screens/login_screen.dart';
import 'package:flutter_application_akhir/screens/dashboard_screen.dart';
// 🔴 1. TAMBAHKAN IMPORT INI BIAR BISA MANGGIL NAVIGASI UTAMA
import 'package:flutter_application_akhir/screens/main_navigation_screen.dart';

void main() async {
  // Memastikan semua komponen internal Flutter siap sebelum membaca SharedPreferences
  WidgetsFlutterBinding.ensureInitialized();
  
  // Cek apakah token JWT sudah ada di penyimpanan lokal HP
  final prefs = await SharedPreferences.getInstance();
  final String? token = prefs.getString('token');
  
  // Jika token ada dan tidak kosong, tandai sebagai sudah login
  final bool isLoggedIn = token != null && token.isNotEmpty;

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      // Mendaftarkan BLoC secara global agar siap digunakan di semua Screen
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc(),
        ),
        BlocProvider<VaultBloc>(
          create: (context) => VaultBloc(),
        ),
      ],
      child: MaterialApp(
        title: 'Vault Password App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          primaryColor: const Color(0xFFD1E4FF),
          scaffoldBackgroundColor: const Color(0xFFF3F6F9),
        ),
        // 🔴 2. UBAH DI SINI: Ganti DashboardScreen() menjadi MainNavigationScreen()
        home: isLoggedIn ? const MainNavigationScreen() : const LoginScreen(),
      ),
    );
  }
}