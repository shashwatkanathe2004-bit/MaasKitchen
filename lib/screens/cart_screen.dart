
import 'package:flutter/material.dart';
import '../services/local_storage.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  static const routeName = '/cart';
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  Map<String, int> cart = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    cart = await CartService.loadCart();
    setState(() {});
  }

  double _priceById(String id) {
    const prices = {
      "itm_paneer_butter_masala": 180,
      "itm_dal_tadka": 140,
      "itm_veg_biryani": 160,
      "itm_chicken_biryani": 220,
      "itm_burger": 120,
      "itm_pizza_margherita": 250,
      "itm_pasta_white": 200,
      "itm_dosa_masala": 110,
      "itm_idli": 80,
      "itm_poha": 50,
    };
    return (prices[id] ?? 100).toDouble();
  }

  void _inc(String id) async {
    cart[id] = (cart[id] ?? 0) + 1;
    await CartService.saveCart(cart);
    setState(() {});
  }

  void _dec(String id) async {
    final q = (cart[id] ?? 0) - 1;
    if (q <= 0) {
      cart.remove(id);
    } else {
      cart[id] = q;
    }
    await CartService.saveCart(cart);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final total = cart.entries.fold<double>(0, (sum, e) => sum + _priceById(e.key) * e.value);
    return Scaffold(
      appBar: AppBar(title: const Text('Your Cart')),
      body: cart.isEmpty
          ? const Center(child: Text('Your cart is empty'))
          : ListView(
              children: cart.entries.map((e) {
                final id = e.key;
                final qty = e.value;
                final price = _priceById(id);
                String title = id.replaceAll("itm_", "").replaceAll("_", " ");
                title = title.split(' ').map((w)=> w.isEmpty ? w : w[0].toUpperCase() + w.substring(1)).join(' ');
                return ListTile(
                  title: Text(title),
                  subtitle: Text('₹${price.toStringAsFixed(0)}'),
                  trailing: SizedBox(
                    width: 150,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () => _dec(id),
                        ),
                        Text(qty.toString()),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () => _inc(id),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      CheckoutScreen.routeName,
                      arguments: total,
                    );
                  },
                  child: Text('Proceed to Checkout • ₹${total.toStringAsFixed(0)}'),
                ),
              ),
            ),
    );
  }
}
