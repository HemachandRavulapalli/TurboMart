import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  _loadProducts() async {
    try {
      final api = ApiService();
      final data = await api.getProducts();
      setState(() {
        products = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Quick Commerce'),
        actions: [
          IconButton(icon: Icon(Icons.shopping_cart), onPressed: () => Navigator.of(context).pushNamed('/cart')),
          IconButton(icon: Icon(Icons.history), onPressed: () => Navigator.of(context).pushNamed('/orders')),
        ],
      ),
      body: _isLoading 
          ? Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: EdgeInsets.all(10),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, 
                childAspectRatio: 0.75,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: products.length,
              itemBuilder: (ctx, i) => ProductItem(product: products[i]),
            ),
    );
  }
}

class ProductItem extends StatelessWidget {
  final dynamic product;
  ProductItem({required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (ctx) => ProductDetailScreen(product: product)),
        );
      },
      child: Card(
        child: Column(
          children: [
            Expanded(child: Image.network(product['image_url'], fit: BoxFit.cover, errorBuilder: (c, o, s) => Icon(Icons.image))),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(product['name'], style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            Text('\$${product['price']}'),
          ],
        ),
      ),
    );
  }
}
