import 'dart:convert';
import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static String get baseUrl => dotenv.env['BASE_URL'] ?? 'http://192.168.1.24/api_atlanta';

  // ==================== ENDPOINT API ====================
  static const String _register = '/register.php';
  static const String _login = '/login.php';
  static const String _products = '/products.php';
  static const String _getProfile = '/get_profile.php';
  static const String _updateProfile = '/update_profile.php';
  static const String _changePassword = '/change_password.php';
  static const String _checkout = '/checkout.php';
  static const String _orderHistory = '/order_history.php';
  static const String _uploadPayment = '/upload_payment.php';
  static const String _rajaOngkirProvince = '/rajaongkir_province.php';
  static const String _rajaOngkirCity = '/rajaongkir_city.php';
  static const String _rajaOngkirCost = '/rajaongkir_cost.php';
  static const String _checkStock = '/check_stock.php';
  
  // Timeout untuk request (detik)
  static const int _timeout = 30;
  
  // ==================== HELPER METHOD ====================
  
  /// Mendapatkan headers standar untuk request
  static Map<String, String> _getHeaders() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }
  
  /// Handle error response dari server
  static Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      final data = json.decode(response.body);
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return data;
      } else {
        return {'error': data['error'] ?? 'Server error: ${response.statusCode}'};
      }
    } catch (e) {
      return {'error': 'Failed to parse server response: $e'};
    }
  }
  
  /// Handle network error
  static String _handleError(dynamic error) {
    if (error is SocketException) {
      return 'No internet connection. Please check your network.';
    } else if (error is http.ClientException) {
      return 'Cannot connect to server. Please check if backend is running.';
    } else if (error.toString().contains('Timeout')) {
      return 'Connection timeout. Server is not responding.';
    } else {
      return 'Network error: $error';
    }
  }
  
  // ==================== AUTHENTICATION APIs ====================
  
  /// Register user baru
  static Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final url = Uri.parse('$baseUrl$_register');
      final body = json.encode({
        'username': username,
        'email': email,
        'password': password,
        'full_name': fullName,
      });
      
      // Debug: print body yang dikirim
      print('Sending registration data: $body');
      
      final response = await http
          .post(url, headers: _getHeaders(), body: body)
          .timeout(const Duration(seconds: _timeout));
      
      return _handleResponse(response);
    } catch (e) {
      return {'error': _handleError(e)};
    }
  }
  
  /// Login user
  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      final url = Uri.parse('$baseUrl$_login');
      final body = json.encode({
        'username': username,
        'password': password,
      });
      
      final response = await http
          .post(url, headers: _getHeaders(), body: body)
          .timeout(const Duration(seconds: _timeout));
      
      final result = _handleResponse(response);
      
      // Jika login berhasil, simpan data user ke SharedPreferences
      if (result['success'] == true && result['user'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setInt('user_id', result['user']['id']);
        await prefs.setString('username', result['user']['username']);
        await prefs.setString('email', result['user']['email']);
        await prefs.setString('full_name', result['user']['full_name']);
      }
      
      return result;
    } catch (e) {
      return {'error': _handleError(e)};
    }
  }
  
  /// Logout user
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
  
  /// Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }
  
  /// Get current user ID
  static Future<int?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }
  
  /// Get current user data
  static Future<Map<String, dynamic>> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'user_id': prefs.getInt('user_id'),
      'username': prefs.getString('username'),
      'email': prefs.getString('email'),
      'full_name': prefs.getString('full_name'),
    };
  }
  
  // ==================== PROFILE APIs ====================
  
  /// Get user profile by ID
  static Future<Map<String, dynamic>> getProfile({int? userId}) async {
    try {
      // Jika userId tidak disediakan, ambil dari SharedPreferences
      int id = userId ?? (await getCurrentUserId()) ?? 0;
      
      print('DEBUG: getProfile called with userId: $id');
      
      if (id == 0) {
        print('DEBUG: User not logged in');
        return {'error': 'User not logged in'};
      }
      
      final url = Uri.parse('$baseUrl$_getProfile?user_id=$id');
      print('DEBUG: Requesting URL: $url');
      
      final response = await http
          .get(url, headers: _getHeaders())
          .timeout(const Duration(seconds: _timeout));
      
      print('DEBUG: Response status: ${response.statusCode}');
      print('DEBUG: Response body: ${response.body}');
      
      return _handleResponse(response);
    } catch (e) {
      print('DEBUG: Exception in getProfile: $e');
      return {'error': _handleError(e)};
    }
  }
  
  /// Update user profile
  static Future<Map<String, dynamic>> updateProfile({
    int? userId,
    required String fullName,
    required String address,
    required String city,
    required String province,
    required String phone,
    required String postalCode,
  }) async {
    try {
      // Jika userId tidak disediakan, ambil dari SharedPreferences
      int id = userId ?? (await getCurrentUserId()) ?? 0;
      
      if (id == 0) {
        return {'error': 'User not logged in'};
      }
      
      final url = Uri.parse('$baseUrl$_updateProfile');
      final body = json.encode({
        'user_id': id,
        'full_name': fullName,
        'address': address,
        'city': city,
        'province': province,
        'phone': phone,
        'postal_code': postalCode,
      });
      
      final response = await http
          .post(url, headers: _getHeaders(), body: body)
          .timeout(const Duration(seconds: _timeout));
      
      final result = _handleResponse(response);
      
      // Jika update berhasil, update juga nama di SharedPreferences
      if (result['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('full_name', fullName);
      }
      
      return result;
    } catch (e) {
      return {'error': _handleError(e)};
    }
  }
  
  // ==================== PRODUCT APIs ====================
  
  /// Get all products
  static Future<Map<String, dynamic>> getProducts() async {
    try {
      final url = Uri.parse('$baseUrl$_products');
      final response = await http
          .get(url, headers: _getHeaders())
          .timeout(const Duration(seconds: _timeout));
      
      return _handleResponse(response);
    } catch (e) {
      return {'error': _handleError(e)};
    }
  }
  
  /// Get product by ID (untuk detail produk jika diperlukan)
 /// Increment product views
static Future<void> incrementViews(int productId) async {
  try {
    final url = Uri.parse('$baseUrl/increment_views.php');

    final body = json.encode({
      'id': productId,
    });

    final response = await http
        .post(url, headers: _getHeaders(), body: body)
        .timeout(const Duration(seconds: _timeout));

    final result = _handleResponse(response);

    if (result['success'] != true) {
      print('Failed to increment views: ${result['error']}');
    }
  } catch (e) {
    print('Error increment views: ${_handleError(e)}');
  }
}
  // ==================== CHANGE PASSWORD API ====================

  static Future<Map<String, dynamic>> changePassword({
    int? userId,
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      int id = userId ?? (await getCurrentUserId()) ?? 0;
      if (id == 0) return {'error': 'User not logged in'};

      final url = Uri.parse('$baseUrl$_changePassword');
      final body = json.encode({
        'user_id': id,
        'old_password': oldPassword,
        'new_password': newPassword,
      });

      final response = await http
          .post(url, headers: _getHeaders(), body: body)
          .timeout(const Duration(seconds: _timeout));

      return _handleResponse(response);
    } catch (e) {
      return {'error': _handleError(e)};
    }
  }

  // ==================== RAJA ONGKIR APIs ====================

  static Future<Map<String, dynamic>> getProvinces() async {
    try {
      final url = Uri.parse('$baseUrl$_rajaOngkirProvince');
      final response = await http
          .get(url, headers: _getHeaders())
          .timeout(const Duration(seconds: _timeout));
      return _handleResponse(response);
    } catch (e) {
      return {'error': _handleError(e)};
    }
  }

  static Future<Map<String, dynamic>> getCities(String provinceId) async {
    try {
      final url = Uri.parse('$baseUrl$_rajaOngkirCity?province_id=$provinceId');
      final response = await http
          .get(url, headers: _getHeaders())
          .timeout(const Duration(seconds: _timeout));
      return _handleResponse(response);
    } catch (e) {
      return {'error': _handleError(e)};
    }
  }

  static Future<Map<String, dynamic>> getShippingCost({
    required String origin,
    required String destination,
    required int weight,
    required String courier,
  }) async {
    try {
      final url = Uri.parse('$baseUrl$_rajaOngkirCost');
      final body = json.encode({
        'origin': origin,
        'destination': destination,
        'weight': weight,
        'courier': courier,
      });

      final response = await http
          .post(url, headers: _getHeaders(), body: body)
          .timeout(const Duration(seconds: _timeout));
      return _handleResponse(response);
    } catch (e) {
      return {'error': _handleError(e)};
    }
  }

  // ==================== STOCK CHECK API ====================

  static Future<Map<String, dynamic>> checkStock(int productId, int quantity) async {
    try {
      final url = Uri.parse('$baseUrl$_checkStock');
      final body = json.encode({
        'product_id': productId,
        'quantity': quantity,
      });

      final response = await http
          .post(url, headers: _getHeaders(), body: body)
          .timeout(const Duration(seconds: _timeout));
      return _handleResponse(response);
    } catch (e) {
      return {'error': _handleError(e)};
    }
  }

  // ==================== ORDER APIs ====================

  static Future<Map<String, dynamic>> checkout({
    int? userId,
    required String address,
    required String city,
    required String province,
    required String postalCode,
    required String phone,
    required int shippingCost,
    required String paymentMethod,
    required String estimatedTime,
    required String courier,
    required String courierService,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      int id = userId ?? (await getCurrentUserId()) ?? 0;
      if (id == 0) return {'error': 'User not logged in'};

      final url = Uri.parse('$baseUrl$_checkout');
      final body = json.encode({
        'user_id': id,
        'address': address,
        'city': city,
        'province': province,
        'postal_code': postalCode,
        'phone': phone,
        'shipping_cost': shippingCost,
        'payment_method': paymentMethod,
        'estimated_time': estimatedTime,
        'courier': courier,
        'courier_service': courierService,
        'items': items,
      });

      final response = await http
          .post(url, headers: _getHeaders(), body: body)
          .timeout(const Duration(seconds: _timeout));

      return _handleResponse(response);
    } catch (e) {
      return {'error': _handleError(e)};
    }
  }

  static Future<Map<String, dynamic>> getOrderHistory({int? userId}) async {
    try {
      int id = userId ?? (await getCurrentUserId()) ?? 0;
      if (id == 0) return {'error': 'User not logged in'};

      final url = Uri.parse('$baseUrl$_orderHistory?user_id=$id');
      final response = await http
          .get(url, headers: _getHeaders())
          .timeout(const Duration(seconds: _timeout));

      return _handleResponse(response);
    } catch (e) {
      return {'error': _handleError(e)};
    }
  }

  static Future<Map<String, dynamic>> uploadPayment({
    required int orderId,
    required String base64Image,
  }) async {
    try {
      final url = Uri.parse('$baseUrl$_uploadPayment');
      final body = json.encode({
        'order_id': orderId,
        'payment_proof': base64Image,
      });

      final response = await http
          .post(url, headers: _getHeaders(), body: body)
          .timeout(const Duration(seconds: _timeout));

      return _handleResponse(response);
    } catch (e) {
      return {'error': _handleError(e)};
    }
  }

  // ==================== HELPER UTILITIES ====================
  
  /// Format price to Rupiah
  static String formatPrice(dynamic price) {
    int nominal = price is int ? price : int.tryParse(price.toString()) ?? 0;
    return 'Rp ${nominal.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )}';
  }
  
  /// Validate email format
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }
  
  /// Validate phone number (Indonesia format)
  static bool isValidPhone(String phone) {
    final phoneRegex = RegExp(r'^(\+62|62|0)8[1-9][0-9]{6,10}$');
    return phoneRegex.hasMatch(phone);
  }
  
  /// Validate postal code
  static bool isValidPostalCode(String postalCode) {
    final postalRegex = RegExp(r'^[0-9]{5}$');
    return postalRegex.hasMatch(postalCode);
  }
}