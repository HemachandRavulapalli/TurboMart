import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api_config.dart';

class ApiService {
  Future<String?> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.USER_SERVICE}/login'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {'username': email, 'password': password},
    );

    if (response.statusCode == 200) {
      final token = json.decode(response.body)['access_token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      return token;
    }
    throw Exception('Failed to login');
  }

  Future<void> register(String name, String email, String password) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.USER_SERVICE}/register'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'name': name, 'email': email, 'password': password}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to register');
    }
  }

  Future<List<dynamic>> getProducts() async {
    final response = await http.get(Uri.parse('${ApiConfig.PRODUCT_SERVICE}/products'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    throw Exception('Failed to load products');
  }

  Future<Map<String, dynamic>> getProduct(String id) async {
    final response = await http.get(Uri.parse('${ApiConfig.PRODUCT_SERVICE}/products/$id'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    throw Exception('Failed to load product');
  }

  Future<Map<String, dynamic>> getCart(String userId) async {
    final response = await http.get(Uri.parse('${ApiConfig.CART_SERVICE}/cart/$userId'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    throw Exception('Failed to load cart');
  }

  Future<void> addToCart(String userId, String productId, int quantity) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.CART_SERVICE}/cart/add'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'user_id': userId, 'product_id': productId, 'quantity': quantity}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to add to cart');
    }
  }

  Future<void> removeFromCart(String userId, String productId) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.CART_SERVICE}/cart/remove'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'user_id': userId, 'product_id': productId}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to remove from cart');
    }
  }

  Future<Map<String, dynamic>> createOrder(String userId) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.CART_SERVICE}/order/create'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'user_id': userId}),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    throw Exception('Failed to create order');
  }

  Future<List<dynamic>> getOrders(String userId) async {
    final response = await http.get(Uri.parse('${ApiConfig.CART_SERVICE}/orders/$userId'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    throw Exception('Failed to load orders');
  }
  
  Future<Map<String, dynamic>> getOrderStatus(String orderId) async {
    final response = await http.get(Uri.parse('${ApiConfig.DELIVERY_SERVICE}/order/$orderId/status'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    return {'status': 'UNKNOWN'};
  }
}
