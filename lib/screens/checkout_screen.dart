import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../services/supabase_service.dart';

class CheckoutScreen extends StatefulWidget {
  final List<CartItem> items;
  const CheckoutScreen({required this.items, super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _svc = SupabaseService();
  final addressController = TextEditingController();
  bool processing = false;

  double get total => widget.items.fold(0.0, (s, it) => s + it.total);

  Future<void> _placeOrder() async {
    if (addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter shipping address')));
      return;
    }
    setState(() => processing = true);
    try {
      final orderId = await _svc.createOrder({'address': addressController.text.trim()});
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order $orderId created')));
      Navigator.popUntil(context, (route) => route.isFirst); // go back to home
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: widget.items.map((it) => ListTile(title: Text(it.title), subtitle: Text('Qty ${it.quantity}'), trailing: Text('\$${it.total.toStringAsFixed(2)}'))).toList(),
              ),
            ),
            TextField(controller: addressController, decoration: const InputDecoration(labelText: 'Shipping address')),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: Text('Total: \$${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18))),
                ElevatedButton(onPressed: processing ? null : _placeOrder, child: processing ? const CircularProgressIndicator() : const Text('Place order')),
              ],
            )
          ],
        ),
      ),
    );
  }
}
