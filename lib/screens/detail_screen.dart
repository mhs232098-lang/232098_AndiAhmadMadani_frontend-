import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_akhir/blocs/vault/vault_bloc.dart';
import 'package:flutter_application_akhir/blocs/vault/vault_event.dart';
import 'package:flutter_application_akhir/blocs/vault/vault_state.dart';
import 'package:flutter_application_akhir/services/api_service.dart';

class DetailScreen extends StatefulWidget {
  final int categoryId;
  final String categoryName;

  const DetailScreen({super.key, required this.categoryId, required this.categoryName});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<VaultBloc>().add(FetchItemDetail(categoryId: widget.categoryId));
  }

  void _showAddAccountDialog(BuildContext context) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Tambah Akun Baru"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: emailController, decoration: const InputDecoration(labelText: "Email/Username")),
              TextField(controller: passwordController, decoration: const InputDecoration(labelText: "Password"), obscureText: true),
              TextField(controller: descController, decoration: const InputDecoration(labelText: "Keterangan (Opsional)")),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () async {
              if (emailController.text.isNotEmpty && passwordController.text.isNotEmpty) {
                Navigator.pop(dialogContext);
                
                final res = await ApiService.addMoreAccount(
                  categoryId: widget.categoryId,
                  email: emailController.text.trim(),
                  password: passwordController.text.trim(),
                  description: descController.text.trim(),
                );

                if (!mounted) return;
                if (res['status'] != 'error') {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Akun berhasil ditambahkan!"), backgroundColor: Colors.green),
                  );
                  context.read<VaultBloc>().add(FetchItemDetail(categoryId: widget.categoryId));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(res['message'] ?? "Gagal menambah akun"), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text("Simpan"),
          )
        ],
      ),
    );
  }

  void _showEditAccountDialog(BuildContext context, Map<String, dynamic> account) {
    final emailController = TextEditingController(text: account['email']);
    final passwordController = TextEditingController(text: account['password']);
    final descController = TextEditingController(text: account['description'] ?? '');

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Edit Data Akun"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: emailController, decoration: const InputDecoration(labelText: "Email/Username")),
              TextField(controller: passwordController, decoration: const InputDecoration(labelText: "Password")),
              TextField(controller: descController, decoration: const InputDecoration(labelText: "Keterangan")),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () async {
              if (emailController.text.isNotEmpty && passwordController.text.isNotEmpty) {
                Navigator.pop(dialogContext);
                
                final res = await ApiService.updateAccount(
                  id: account['id'],
                  email: emailController.text.trim(),
                  password: passwordController.text.trim(),
                  description: descController.text.trim(),
                );

                if (!mounted) return;
                if (res['status'] != 'error') {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Akun berhasil diperbarui!"), backgroundColor: Colors.green),
                  );
                  context.read<VaultBloc>().add(FetchItemDetail(categoryId: widget.categoryId));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(res['message'] ?? "Gagal memperbarui akun"), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text("Simpan"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F9),
      appBar: AppBar(
        title: Text(widget.categoryName),
        backgroundColor: const Color(0xFFF3F6F9),
        elevation: 0,
        foregroundColor: Colors.black,
        actions: const [], // TOMBOL ATAS DIHAPUS TOTAL BIAR TIDAK DOBEL
      ),
      body: BlocConsumer<VaultBloc, VaultState>(
        listener: (context, state) {
          if (state is VaultActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.green),
            );
          }
        },
        builder: (context, state) {
          if (state is VaultLoading && !context.read<VaultBloc>().isClosed) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is VaultFailure) {
            return Center(
              child: Text(state.error, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            );
          }

          if (state is VaultDetailLoaded || state is VaultActionSuccess) {
            final accounts = (state is VaultDetailLoaded) ? state.accounts : [];

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Expanded(
                    child: accounts.isEmpty
                        ? const Center(child: Text("Belum ada akun terdaftar untuk aplikasi ini."))
                        : ListView.builder(
                            itemCount: accounts.length,
                            itemBuilder: (context, index) {
                              final acc = accounts[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                child: ListTile(
                                  leading: const Icon(Icons.vpn_key, color: Colors.blue),
                                  title: Text(acc['email'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text("Password: ${acc['password']}\nKet: ${acc['description'] ?? '-'}"),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined, color: Colors.orange),
                                        onPressed: () => _showEditAccountDialog(context, acc),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                                        onPressed: () {
                                          context.read<VaultBloc>().add(
                                                DeleteAccountRequested(
                                                  accountId: acc['id'],
                                                  categoryId: widget.categoryId,
                                                ),
                                              );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD1E4FF),
                        foregroundColor: Colors.black87,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text("Tambah Akun Baru", style: TextStyle(fontWeight: FontWeight.bold)),
                      onPressed: () => _showAddAccountDialog(context),
                    ),
                  ),
                ],
              ),
            );
          }

          return const Center(child: Text("Tidak ada data."));
        },
      ),
    );
  }
}