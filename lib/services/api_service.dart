
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://localhost:3000/api/v1';

  // =====================================
  // TOKEN JWT DAN DATA USER
  // =====================================

  static String? token;
  static Map<String, dynamic>? user;

  // =====================================
  // CEK HAK AKSES ADMIN
  // =====================================

  static bool get isAdmin =>
      token != null &&
      token!.isNotEmpty &&
      user?['role'] == 'admin';

  // =====================================
  // HEADER JWT
  // =====================================

  static Map<String, String> get authHeaders => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  // =====================================
  // REGISTER
  // =====================================

  static Future<Map<String, dynamic>> register(
    String username,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
      }),
    );

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // =====================================
  // LOGIN
  // =====================================

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final result =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200 &&
        result['success'] == true) {
      final data = result['data'];

      final receivedToken = data?['token'] ?? result['token'];

      if (receivedToken is! String || receivedToken.isEmpty) {
        return {
          'success': false,
          'message': 'Token login tidak ditemukan',
        };
      }

      token = receivedToken;

      final userData = data?['user'] ?? result['user'];

      if (userData is Map) {
        user = Map<String, dynamic>.from(userData);
      }
    }

    return result;
  }

  // =====================================
  // GET PRODUCTS
  // =====================================

  static Future<List<dynamic>> getProducts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/products'),
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      return result['data'] as List<dynamic>;
    }

    throw Exception('Gagal mengambil data produk');
  }

  // =====================================
  // GET PRODUCT BY ID
  // =====================================

  static Future<Map<String, dynamic>> getProductById(
    int productId,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/products/$productId'),
    );

    final result =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200 &&
        result['success'] == true) {
      return Map<String, dynamic>.from(result['data']);
    }

    throw Exception(
      result['message'] ?? 'Gagal mengambil detail produk',
    );
  }

  // =====================================
  // GET CATEGORIES
  // =====================================

  static Future<List<dynamic>> getCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/categories'),
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      return result['data'] as List<dynamic>;
    }

    throw Exception('Gagal mengambil data kategori');
  }

  // =====================================
  // ADMIN : EDIT PRODUCT
  // =====================================

  static Future<Map<String, dynamic>> updateProduct({
    required int productId,
    required int categoryId,
    required String name,
    required String description,
    required int price,
    required int stock,
  }) async {
    if (token == null || token!.isEmpty) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final response = await http.put(
      Uri.parse('$baseUrl/products/$productId'),
      headers: authHeaders,
      body: jsonEncode({
        'categoryId': categoryId,
        'name': name,
        'description': description,
        'price': price,
        'stock': stock,
      }),
    );

    final result =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200 &&
        result['success'] == true) {
      return result;
    }

    throw Exception(
      result['message'] ?? 'Gagal mengedit produk',
    );
  }

  // =====================================
  // CREATE ORDER
  // =====================================

  static Future<Map<String, dynamic>> createOrder(
    int productId,
    int quantity,
  ) async {
    if (token == null || token!.isEmpty) {
      return {
        'success': false,
        'message': 'Silakan login terlebih dahulu',
      };
    }

    final response = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: authHeaders,
      body: jsonEncode({
        'productId': productId,
        'quantity': quantity,
      }),
    );

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // =====================================
  // GET RIWAYAT TRANSAKSI
  // =====================================

  static Future<List<dynamic>> getOrders() async {
    if (token == null || token!.isEmpty) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/orders'),
      headers: authHeaders,
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        result['success'] == true) {
      return result['data'] as List<dynamic>;
    }

    throw Exception(
      result['message'] ?? 'Gagal mengambil riwayat transaksi',
    );
  }

  // =====================================
  // GET NOTIFICATIONS
  // =====================================

  static Future<List<dynamic>> getNotifications() async {
    if (token == null || token!.isEmpty) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/notifications'),
      headers: authHeaders,
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        result['success'] == true) {
      return result['data'] as List<dynamic>;
    }

    throw Exception(
      result['message'] ?? 'Gagal mengambil notifikasi',
    );
  }

  // =====================================
  // MARK NOTIFICATION AS READ
  // =====================================

  static Future<Map<String, dynamic>> markNotificationAsRead(
    int id,
  ) async {
    if (token == null || token!.isEmpty) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final response = await http.patch(
      Uri.parse('$baseUrl/notifications/$id/read'),
      headers: authHeaders,
    );

    final result =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200 &&
        result['success'] == true) {
      return result;
    }

    throw Exception(
      result['message'] ?? 'Gagal memperbarui notifikasi',
    );
  }

  // =====================================
  // DELETE NOTIFICATION
  // =====================================

  static Future<Map<String, dynamic>> deleteNotification(
    int id,
  ) async {
    if (token == null || token!.isEmpty) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final response = await http.delete(
      Uri.parse('$baseUrl/notifications/$id'),
      headers: authHeaders,
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        result['success'] == true) {
      return result;
    }

    throw Exception(
      result['message'] ?? 'Gagal menghapus notifikasi',
    );
  }

  // =====================================
  // GET JUMLAH NOTIFIKASI BELUM DIBACA
  // =====================================

  static Future<int> getUnreadCount() async {
    if (token == null || token!.isEmpty) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/notifications/unread-count'),
      headers: authHeaders,
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        result['success'] == true) {
      return result['data']['unreadCount'] as int;
    }

    throw Exception(
      result['message'] ??
          'Gagal mengambil jumlah notifikasi',
    );
  }

  // =====================================
  // LOGOUT
  // =====================================

  static void logout() {
    token = null;
    user = null;
  }
}
