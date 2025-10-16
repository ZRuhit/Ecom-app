import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';

final _client = Supabase.instance.client;

class SupabaseService {
  // Fetch products
  Future<List<Product>> fetchProducts() async {
    final res = await _client.from('products').select().order('created_at', ascending: false);
    final list = (res as List).cast<Map<String, dynamic>>();
    return list.map((m) => Product.fromMap(m)).toList();
  }

  // Fetch single product
  Future<Product?> fetchProduct(int id) async {
    final res = await _client.from('products').select().eq('id', id).maybeSingle();
    if (res == null) return null;
    return Product.fromMap(res as Map<String, dynamic>);
  }

  // Create cart if not exists and return cart id
  Future<int?> getOrCreateCartForUser(String userId) async {
    final carts = await _client.from('carts').select().eq('user_id', userId).limit(1).maybeSingle();
    if (carts != null) return (carts['id'] as num).toInt();
    final inserted = await _client.from('carts').insert({'user_id': userId}).select().single();
    return (inserted['id'] as num).toInt();
  }

  // Add item to cart (creates cart lazily)
  Future<void> addToCart(int productId, int qty) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Not logged in');
    final cartId = await getOrCreateCartForUser(user.id);
    // Upsert: increment quantity if exists
    final existing = await _client.from('cart_items').select().eq('cart_id', cartId as Object).eq('product_id', productId).maybeSingle();
    if (existing != null) {
      await _client.from('cart_items').update({'quantity': (existing['quantity'] as int) + qty}).eq('id', existing['id']);
    } else {
      await _client.from('cart_items').insert({'cart_id': cartId, 'product_id': productId, 'quantity': qty});
    }
  }

  Future<List<Map<String, dynamic>>> fetchCartItems() async {
    final user = _client.auth.currentUser;
    if (user == null) return [];
    final cart = await _client.from('carts').select().eq('user_id', user.id).maybeSingle();
    if (cart == null) return [];
    final cartId = cart['id'];
    final items = await _client
        .from('cart_items')
        .select('id,product_id,quantity, price:products.price, title:products.title, image:products.image')
        .eq('cart_id', cartId);
    return (items as List).cast<Map<String, dynamic>>();
  }

  Future<void> removeCartItem(int cartItemId) async {
    await _client.from('cart_items').delete().eq('id', cartItemId);
  }

  Future<int?> createOrder(Map<String, dynamic> shippingAddress) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Not logged in');

    final cart = await _client.from('carts').select().eq('user_id', user.id).maybeSingle();
    if (cart == null) throw Exception('Cart empty');
    final cartId = cart['id'];

    // Fetch items with product price
    final items = await _client.from('cart_items').select('product_id, quantity, price:products.price').eq('cart_id', cartId);
    double total = 0;
    final itemList = <Map<String, dynamic>>[];
    for (final i in (items as List)) {
      final price = (i['price'] as num).toDouble();
      final qty = (i['quantity'] as num).toInt();
      total += price * qty;
      itemList.add({'product_id': i['product_id'], 'quantity': qty, 'price': price});
    }

    final order = await _client.from('orders').insert({
      'user_id': user.id,
      'total': total,
      'status': 'pending',
      'shipping_address': shippingAddress
    }).select().single();

    final orderId = order['id'] as int;
    // insert order items
    await _client.from('order_items').insert(itemList.map((it) => {...it, 'order_id': orderId}).toList());

    // clear cart
    await _client.from('cart_items').delete().eq('cart_id', cartId);

    return orderId;
  }
}
