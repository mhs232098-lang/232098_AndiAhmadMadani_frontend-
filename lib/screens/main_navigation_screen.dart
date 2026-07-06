import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_akhir/blocs/vault/vault_bloc.dart';
import 'package:flutter_application_akhir/blocs/vault/vault_event.dart';  
import 'package:flutter/material.dart';
import 'package:flutter_application_akhir/screens/dashboard_screen.dart';
import 'add_item_screen.dart';
import 'package:flutter_application_akhir/screens/profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  // BUG FIX: dibuat sebagai getter (bukan `final` yang dibangun sekali di awal)
  // supaya AddItemScreen bisa diberi callback `onSaved` yang butuh akses ke
  // `setState` milik State ini (misalnya buat balik ke tab Dashboard).
  List<Widget> get _screens => [
        const DashboardScreen(),
        AddItemScreen(
          onSaved: () {
            setState(() => _currentIndex = 0);
            context.read<VaultBloc>().add(FetchDashboardData());
          },
        ),
        ProfileScreen(),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Tambahkan background color di Scaffold utama agar senada
      backgroundColor: const Color(0xFFF3F6F9), 
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        // 1. Paksa tipenya jadi fixed biar gak geser/sembunyi
        type: BottomNavigationBarType.fixed, 
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white, // 2. Coba ganti putih dulu biar kelihatan kontrasnya
        elevation: 8, // 3. Kasih bayangan sedikit biar kelihatan layernya di atas body
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          if (index == 0) {
        context.read<VaultBloc>().add(FetchDashboardData());
  }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.star_border), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: '( + )'),
          BottomNavigationBarItem(icon: Icon(Icons.account_circle_outlined), label: 'Me'),
        ],
      ),
    );
  }
}