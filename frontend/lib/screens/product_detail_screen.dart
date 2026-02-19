import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProductDetailScreen extends StatefulWidget {
  final dynamic product;
  const ProductDetailScreen({Key? key, required this.product}) : super(key: key);

  @override
  _ProductDetailScreenState createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int quantity = 1;

  void _addToCart() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('token'); // Simplification: using token as user_id
    if (userId == null) return;

    final api = ApiService();
    try {
      await api.addToCart(userId, widget.product['_id'], quantity);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added to cart')));
      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to add to cart')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.product['name'])),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(height: 200, child: Image.network(widget.product['image_url'], errorBuilder: (c, o, s) => Icon(Icons.image, size: 100))),
            SizedBox(height: 20),
            Text(widget.product['description'] ?? '', style: TextStyle(fontSize: 16)),
            SizedBox(height: 20),
            Text('\$${widget.product['price']}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(icon: Icon(Icons.remove), onPressed: () => setState(() => quantity = quantity > 1 ? quantity - 1 : 1)),
                Text('$quantity', style: TextStyle(fontSize: 20)),
                IconButton(icon: Icon(Icons.add), onPressed: () => setState(() => quantity = quantity + 1)),
              ],
            ),
            Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _addToCart,
                child: Text('Add to Cart'),
                style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
