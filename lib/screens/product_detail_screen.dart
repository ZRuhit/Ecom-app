import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../models/product.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;
  const ProductDetailScreen({required this.productId, super.key});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _svc = SupabaseService();
  Product? product;
  bool loading = true;
  int qty = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    product = await _svc.fetchProduct(widget.productId);
    setState(() => loading = false);
  }

  Future<void> _addToCart() async {
    if (product == null) return;
    await _svc.addToCart(product!.id, qty);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to cart')));
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (product == null) return const Scaffold(body: Center(child: Text('Product not found')));

    return Scaffold(
      appBar: AppBar(title: Text(product!.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (product!.image != null)
              Image.network(product!.image!, height: 220, fit: BoxFit.cover),
            const SizedBox(height: 12),
            Text(product!.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('\$${product!.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, color: Colors.green)),
            const SizedBox(height: 8),
            Text(product!.description ?? '', style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(onPressed: () => setState(() { if (qty > 1) qty--; }), icon: const Icon(Icons.remove)),
                Text('$qty', style: const TextStyle(fontSize: 16)),
                IconButton(onPressed: () => setState(() { qty++; }), icon: const Icon(Icons.add)),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _addToCart, child: const Text('Add to cart')),
          ],
        ),
      ),
    );
  }
}
