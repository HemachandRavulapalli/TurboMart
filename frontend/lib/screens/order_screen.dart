import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrderScreen extends StatefulWidget {
  @override
  _OrderScreenState createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  List<dynamic> orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  _loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('token');
    if (userId == null) return;

    final api = ApiService();
    try {
      final data = await api.getOrders(userId);
      setState(() {
        orders = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }
  
  void _checkStatus(String orderId) async {
      final api = ApiService();
      try {
          final status = await api.getOrderStatus(orderId);
          showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                  title: Text('Order Status'),
                  content: Text('Status: ${status['status']}\nLast Updated: ${status['updated_at']}'),
                  actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text('Close'))],
              )
          );
      } catch (e) {
          //
      }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('My Orders')),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: orders.length,
              itemBuilder: (ctx, i) {
                final order = orders[i];
                return ListTile(
                  title: Text('Order #${order['_id']}'),
                  subtitle: Text('Total: \$${order['total_amount']} - Status: ${order['status']}'),
                  trailing: IconButton(icon: Icon(Icons.info), onPressed: () => _checkStatus(order['_id'])),
                );
              },
            ),
    );
  }
}
