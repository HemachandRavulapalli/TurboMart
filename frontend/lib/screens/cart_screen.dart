import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartScreen extends StatefulWidget {
  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  Map<String, dynamic>? cart;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  _loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('token');
    if (userId == null) return;

    final api = ApiService();
    try {
      final data = await api.getCart(userId);
      setState(() {
        cart = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  _placeOrder() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('token');
    if (userId == null) return;

    final api = ApiService();
    try {
      await api.createOrder(userId);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order Placed!')));
      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to place order')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return Scaffold(appBar: AppBar(title: Text('Cart')), body: Center(child: CircularProgressIndicator()));
    if (cart == null || cart!['items'].isEmpty) return Scaffold(appBar: AppBar(title: Text('Cart')), body: Center(child: Text('Cart is empty')));

    return Scaffold(
      appBar: AppBar(title: Text('Cart')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: cart!['items'].length,
              itemBuilder: (ctx, i) {
                final item = cart!['items'][i];
                return ListTile(
                  title: Text('Product ID: ${item['product_id']}'), // Ideally fetch product name
                  subtitle: Text('Quantity: ${item['quantity']}'),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(onPressed: _placeOrder, child: Text('Place Order')),
            ),
          ),
        ],
      ),
    );
  }
}
