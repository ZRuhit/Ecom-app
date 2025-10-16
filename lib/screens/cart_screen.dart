import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../models/cart_item.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _svc = SupabaseService();
  List<CartItem> items = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    final raw = await _svc.fetchCartItems();
    items = raw.map((m) => CartItem.fromMap(m)).toList();
    setState(() => loading = false);
  }

  double get total => items.fold(0.0, (s, it) => s + it.total);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? const Center(child: Text('Your cart is empty'))
              : Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (ctx, i) {
                          final it = items[i];
                          return ListTile(
                            leading: it.image != null ? Image.network(it.image!, width: 56, height: 56, fit: BoxFit.cover) : null,
                            title: Text(it.title),
                            subtitle: Text('\$${it.price.toStringAsFixed(2)} x ${it.quantity}'),
                            trailing: Text('\$${it.total.toStringAsFixed(2)}'),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          Expanded(child: Text('Total: \$${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18))),
                          ElevatedButton(
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutScreen(items: items))),
                            child: const Text('Checkout'),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}
