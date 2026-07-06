import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_akhir/blocs/vault/vault_bloc.dart';
import 'package:flutter_application_akhir/blocs/vault/vault_event.dart';
import 'package:flutter_application_akhir/blocs/vault/vault_state.dart';

class AddItemScreen extends StatefulWidget {
  final VoidCallback? onSaved; 
  
  const AddItemScreen({super.key, this.onSaved});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _nameController = TextEditingController();
  final List<Map<String, TextEditingController>> _accountControllers = [];

  @override
  void initState() {
    super.initState();
    _addAccountRow(); 
  }

  @override
  void dispose() {
    _nameController.dispose();
    for (var row in _accountControllers) {
      row['email']?.dispose();
      row['password']?.dispose();
      row['description']?.dispose();
    }
    super.dispose();
  }

  void _addAccountRow() {
    setState(() {
      _accountControllers.add({
        'email': TextEditingController(),
        'password': TextEditingController(),
        'description': TextEditingController(),
      });
    });
  }

  void _removeAccountRow(int index) {
    setState(() {
      _accountControllers.removeAt(index);
    });
  }

  void _simpan() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nama aplikasi tidak boleh kosong!"), backgroundColor: Colors.orange),
      );
      return;
    }

    final accounts = _accountControllers.map((c) {
      return {
        'email': c['email']!.text.trim(),
        'password': c['password']!.text.trim(),
        'description': c['description']!.text.trim(),
      };
    }).toList();

    context.read<VaultBloc>().add(StoreItemRequested(
          name: _nameController.text.trim(),
          accounts: accounts,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VaultBloc, VaultState>(
      listener: (context, state) {
        if (state is VaultActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.green),
          );
          
          // 🛠️ KUNCI FIX BIAR GAK BLANK HITAM:
          // Jika dipanggil dari Tab Navigation, picu onSaved untuk geser ke Home.
          // JANGAN lakukan Navigator.pop jika bertindak sebagai Tab Menu!
          if (widget.onSaved != null) {
            widget.onSaved!(); 
            // Reset form isian biar bersih kembali saat dibuka nanti
            _nameController.clear();
            setState(() {
              _accountControllers.clear();
              _addAccountRow();
            });
          } else if (Navigator.canPop(context)) {
            Navigator.pop(context); 
          }
        } else if (state is VaultFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F6F9), 
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  "Tambah Aplikasi", 
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1A1C1E))
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: "Nama Aplikasi (contoh: Google)",
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 24),
                const Text("Daftar Akun", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                ...List.generate(_accountControllers.length, (i) {
                  final c = _accountControllers[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          TextField(
                            controller: c['email'],
                            decoration: const InputDecoration(labelText: "Email/Username", border: OutlineInputBorder()),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: c['password'],
                            decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder()),
                            obscureText: true,
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: c['description'],
                            decoration: const InputDecoration(labelText: "Keterangan (opsional)", border: OutlineInputBorder()),
                          ),
                          if (_accountControllers.length > 1) ...[
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () => _removeAccountRow(i),
                              icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                              label: const Text("Hapus Form Akun Ini", style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 4),
                OutlinedButton.icon(
                  onPressed: _addAccountRow,
                  icon: const Icon(Icons.add, color: Colors.blueGrey),
                  label: const Text("Tambah Form Akun Lagi", style: TextStyle(color: Colors.blueGrey)),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: Colors.blueGrey),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _simpan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD1E4FF),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text(
                      "Simpan Aplikasi", 
                      style: TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.bold)
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}