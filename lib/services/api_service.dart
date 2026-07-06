// PATH: lib/services/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  /// ALAMAT SERVER (BASE URL)
  static const String baseUrl = "http://10.0.2.2:8000/api";

  // Helper untuk mengambil token JWT yang tersimpan di memori HP
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Helper untuk membuat header standar HTTP
  // Helper untuk membuat header standar HTTP
  static Future<Map<String, String>> _getHeaders({bool withAuth = true}) async {
    final headers = {
      "Accept": "application/json",
      "Content-Type": "application/json",
    };
    if (withAuth) {
      final token = await _getToken();
      if (token != null) {
        final cleanToken = token.trim().replaceAll('\n', '').replaceAll('\r', '').replaceAll(' ', '');
        headers["Authorization"] = "Bearer $cleanToken";
      }
    }
    return headers;
  }

  // =========================================================================
  // 1. AUTHENTICATION ENDPOINTS (PUBLIC)
  // =========================================================================

  /// REGISTER - Mendaftarkan User Baru
  /// REGISTER - Mendaftarkan User Baru
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final url = Uri.parse("$baseUrl/register");
    
    try {
      final response = await http.post(
        url,
        headers: await _getHeaders(withAuth: false),
        body: jsonEncode({
          "name": name,
          "email": email,
          "password": password,
          "password_confirmation": passwordConfirmation,
        }),
      );
      
      final responseData = jsonDecode(response.body);
      
      // JIKA BERHASIL, LANGSUNG AMBIL TOKEN & USER AGAR TIDAK UNAUTHENTICATED
      if (response.statusCode == 201 && responseData['token'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', responseData['token']);
        if (responseData['user'] != null) {
          await prefs.setString('user_name', responseData['user']['name'] ?? '');
          await prefs.setString('user_email', responseData['user']['email'] ?? '');
        }
      }
      
      return responseData;
    } catch (e) {
      return {"status": "error", "message": "Koneksi gagal: $e"};
    }
  }

  /// LOGIN - Mendapatkan & Menyimpan Token JWT[cite: 12]
  static Future<Map<String, dynamic>> login(String email, String password, String token) async {
  final url = Uri.parse("$baseUrl/login-check");
  final cleanToken = token.trim().replaceAll('\n', '').replaceAll('\r', '').replaceAll(' ', '');
  
  try {
    final response = await http.post(
      url,
      headers: await _getHeaders(withAuth: false),
      body: jsonEncode({
        "email": email,
        "password": password,
        "token": cleanToken,
      }),
    );
    final responseData = jsonDecode(response.body);
    if (response.statusCode == 200 && responseData['token'] != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', responseData['token']);
      // TAMBAH INI — simpan nama & email untuk halaman Profile
      if (responseData['user'] != null) {
        await prefs.setString('user_name', responseData['user']['name'] ?? '');
        await prefs.setString('user_email', responseData['user']['email'] ?? '');
      }
    }
    return responseData;
  } catch (e) {
    return {"status": "error", "message": "Koneksi gagal: $e"};
  }
}

  /// LOGOUT - Menghapus Token dari Penyimpanan Lokal HP
  static Future<void> logout() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('token');
  await prefs.remove('user_name');  // TAMBAH
  await prefs.remove('user_email'); // TAMBAH
}

  // =========================================================================
  // 2. VAULT CRUD ENDPOINTS (PROTECTED VIA JWT BEARER)[cite: 12]
  // =========================================================================

  /// READ DASHBOARD - Mengambil Data Dashboard Grid 3 Kolom (+ Fitur Search)[cite: 12]
  static Future<Map<String, dynamic>> getDashboard({String? search}) async {
    String urlString = "$baseUrl/dashboard";
    if (search != null && search.isNotEmpty) {
      urlString += "?search=${Uri.encodeComponent(search)}"; 
    }

    try {
      final response = await http.get(
        Uri.parse(urlString),
        headers: await _getHeaders(withAuth: true),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"status": "error", "message": "Gagal memuat dashboard: $e"};
    }
  }

  /// UPDATE DASHBOARD - Mengubah / Mengedit Nama Aplikasi Kategori dari Dashboard[cite: 12]
  static Future<Map<String, dynamic>> updateCategory({
    required int categoryId,
    required String name,
  }) async {
    final url = Uri.parse("$baseUrl/items/$categoryId"); // Route: PUT /items/{id}
    try {
      final response = await http.put(
        url,
        headers: await _getHeaders(withAuth: true),
        body: jsonEncode({
          "name": name,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"status": "error", "message": "Gagal memperbarui aplikasi: $e"};
    }
  }

  /// DELETE DASHBOARD - Menghapus Aplikasi Beserta Seluruh Isinya dari Dashboard[cite: 12]
  static Future<Map<String, dynamic>> deleteCategory(int categoryId) async {
    final url = Uri.parse("$baseUrl/items/$categoryId"); // Route: DELETE /items/{id}
    try {
      final response = await http.delete(
        url,
        headers: await _getHeaders(withAuth: true),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"status": "error", "message": "Gagal menghapus aplikasi: $e"};
    }
  }

  /// CREATE - Menyimpan Aplikasi & Banyak Akun Sekaligus (Multipart Request)[cite: 12]
  /// CREATE - Menyimpan Aplikasi & Banyak Akun Sekaligus (Multipart Request)
  static Future<Map<String, dynamic>> storeItem({
    required String name,
    String? imagePath, 
    required List<Map<String, String>> accounts, 
  }) async {
    final url = Uri.parse("$baseUrl/items");
    final token = await _getToken();

    try {
      final request = http.MultipartRequest("POST", url);
      request.headers["Accept"] = "application/json";
      
      // FIX DISINI: Pastikan token di-trim agar bersih dari karakter baris baru (\n atau \r)
      if (token != null) {
        final cleanToken = token.trim().replaceAll('\n', '').replaceAll('\r', '').replaceAll(' ', '');
        request.headers["Authorization"] = "Bearer $cleanToken";
      }

      request.fields["name"] = name;
      request.fields["accounts"] = jsonEncode(accounts); 

      if (imagePath != null && imagePath.isNotEmpty) {
        request.files.add(await http.MultipartFile.fromPath('image', imagePath));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      return jsonDecode(response.body);
    } catch (e) {
      return {"status": "error", "message": "Gagal menyimpan data: $e"};
    }
  }

  /// READ DETAIL - Mengambil List Akun di Dalam Aplikasi Tertentu[cite: 12]
  static Future<Map<String, dynamic>> getItemDetail(int id, {String? search}) async {
    String urlString = "$baseUrl/items/$id";
    if (search != null && search.isNotEmpty) {
      urlString += "?search=${Uri.encodeComponent(search)}";
    }

    try {
      final response = await http.get(
        Uri.parse(urlString),
        headers: await _getHeaders(withAuth: true),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"status": "error", "message": "Gagal memuat detail: $e"};
    }
  }

  /// CREATE DETAIL - Menambah 1 Akun Baru di Dalam Laman Detail ("Tambah Akun Lagi")[cite: 12]
  static Future<Map<String, dynamic>> addMoreAccount({
    required int categoryId,
    required String email,
    required String password,
    String? description,
  }) async {
    final url = Uri.parse("$baseUrl/items/$categoryId/add-account");
    try {
      final response = await http.post(
        url,
        headers: await _getHeaders(withAuth: true),
        body: jsonEncode({
          "email": email,
          "password": password,
          "description": description ?? "",
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"status": "error", "message": "Gagal menambah akun: $e"};
    }
  }

  /// UPDATE DETAIL - Mengubah / Mengedit 1 data Akun spesifik[cite: 12]
  static Future<Map<String, dynamic>> updateAccount({
    required int id,
    required String email,
    required String password,
    required String description,
  }) async {
    final url = Uri.parse("$baseUrl/accounts/$id"); 
    try {
      final response = await http.put(
        url,
        headers: await _getHeaders(withAuth: true),
        body: jsonEncode({
          "email": email,
          "password": password,
          "description": description,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"status": "error", "message": "Gagal memperbarui akun: $e"};
    }
  }

  /// DELETE DETAIL - Menghapus 1 Box Akun via Laman Detail[cite: 12]
  static Future<Map<String, dynamic>> deleteAccount(int accountId) async {
    final url = Uri.parse("$baseUrl/accounts/$accountId");
    try {
      final response = await http.delete(
        url,
        headers: await _getHeaders(withAuth: true),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"status": "error", "message": "Gagal menghapus akun: $e"};
    }
  }
}