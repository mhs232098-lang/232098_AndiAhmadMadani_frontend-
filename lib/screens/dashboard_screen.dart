import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_akhir/blocs/vault/vault_bloc.dart';
import 'package:flutter_application_akhir/blocs/vault/vault_event.dart';
import 'package:flutter_application_akhir/blocs/vault/vault_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic>? _cachedCategories;

  @override
  void initState() {
    super.initState();
    context.read<VaultBloc>().add(FetchDashboardData());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _deleteCategory(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final url = Uri.parse("http://10.0.2.2:8000/api/items/$id");

    try {
      final response = await http.delete(url, headers: {
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      });
      if (!mounted) return;
      final res = jsonDecode(response.body);
      if (response.statusCode == 200 || res['status'] != 'error') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Aplikasi berhasil dihapus!"), backgroundColor: Colors.green),
        );
        context.read<VaultBloc>().add(FetchDashboardData());
      }
    } catch (e) {
      // Handle error silang
    }
  }

  Future<void> _updateCategory(int id, String newName) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final url = Uri.parse("http://10.0.2.2:8000/api/items/$id");

    try {
      final response = await http.put(
        url,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({"name": newName}),
      );
      if (!mounted) return;
      final res = jsonDecode(response.body);
      if (response.statusCode == 200 || res['status'] != 'error') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Nama aplikasi berhasil diubah!"), backgroundColor: Colors.green),
        );
        context.read<VaultBloc>().add(FetchDashboardData());
      }
    } catch (e) {
      // Handle error silang
    }
  }

  void _showOptionsDialog(BuildContext context, Map<String, dynamic> aplikasi) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Kelola: ${aplikasi['name']}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.orange),
              title: const Text("Edit Nama Aplikasi"),
              onTap: () {
                Navigator.pop(context);
                _showEditDialog(aplikasi);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text("Hapus Aplikasi"),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmDialog(aplikasi);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(Map<String, dynamic> aplikasi) {
    final nameController = TextEditingController(text: aplikasi['name']);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Nama Aplikasi"),
        content: TextField(controller: nameController, decoration: const InputDecoration(labelText: "Nama Baru")),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                Navigator.pop(context);
                _updateCategory(aplikasi['id'], nameController.text.trim());
              }
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmDialog(Map<String, dynamic> aplikasi) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Aplikasi"),
        content: Text("Yakin ingin menghapus '${aplikasi['name']}'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(context);
              _deleteCategory(aplikasi['id']);
            },
            child: const Text("Hapus"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F9),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              const Text("Vault Password", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1A1C1E))),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(color: const Color(0xFFE1E7ED), borderRadius: BorderRadius.circular(28)),
                child: TextField(
                  controller: _searchController,
                  onChanged: (text) => context.read<VaultBloc>().add(FetchDashboardData(search: text)),
                  decoration: const InputDecoration(
                    hintText: "Cari aplikasi...",
                    prefixIcon: Icon(Icons.menu),
                    suffixIcon: Icon(Icons.search),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text("Daftar Aplikasi", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500)),
              const SizedBox(height: 16),
              Expanded(
                child: BlocBuilder<VaultBloc, VaultState>(
                  // 🔑 KUNCI ANTI-HITAM: Abaikan rekonstruksi layar jika statusnya cuma ActionSuccess
                  buildWhen: (previous, current) => current is! VaultActionSuccess,
                  builder: (context, state) {
                    if (state is VaultDashboardLoaded) {
                      _cachedCategories = state.categories;
                    }

                    if (_cachedCategories == null && state is VaultLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (_cachedCategories == null && state is VaultFailure) {
                      return Center(child: Text("Error: ${state.error}"));
                    }

                    if (_cachedCategories != null) {
                      if (_cachedCategories!.isEmpty) {
                        return const Center(child: Text("Belum ada aplikasi."));
                      }

                      return GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.85,
                        ),
                        itemCount: _cachedCategories!.length,
                        itemBuilder: (context, index) {
                          final aplikasi = _cachedCategories![index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DetailScreen(categoryId: aplikasi['id'], categoryName: aplikasi['name']),
                                ),
                              ).then((_) {
                                if (!mounted) return;
                                context.read<VaultBloc>().add(FetchDashboardData());
                              });
                            },
                            onLongPress: () => _showOptionsDialog(context, aplikasi),
                            child: Column(
                              children: [
                                Expanded(
                                  child: Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(color: const Color(0xFFD3DCDE), borderRadius: BorderRadius.circular(20)),
                                    child: const Center(child: Icon(Icons.apps, size: 36, color: Colors.black45)),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(aplikasi['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          );
                        },
                      );
                    }
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}