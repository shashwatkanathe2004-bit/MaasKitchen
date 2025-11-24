
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firestore_service.dart';
import '../models/menu_item.dart';
import '../models/restaurant.dart';
import '../services/local_storage.dart';
import 'cart_screen.dart';

class RestaurantDetailScreen extends StatefulWidget {
  static const routeName = '/restaurant';
  const RestaurantDetailScreen({super.key});

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen> {
  Map<String, int> cart = {};
  List<MenuItemModel> menu = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    cart = await CartService.loadCart();
    setState(() {});
  }

  void _inc(String id) {
    cart[id] = (cart[id] ?? 0) + 1;
    CartService.saveCart(cart);
    setState(() {});
  }

  void _dec(String id) {
    final q = (cart[id] ?? 0) - 1;
    if (q <= 0) {
      cart.remove(id);
    } else {
      cart[id] = q;
    }
    CartService.saveCart(cart);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final restaurant = ModalRoute.of(context)!.settings.arguments as Restaurant;
    final fs = context.read<FirestoreService>();
    return Scaffold(
      appBar: AppBar(
        title: Text(restaurant.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => Navigator.pushNamed(context, CartScreen.routeName),
          )
        ],
      ),
      body: FutureBuilder<List<MenuItemModel>>(
        future: fs.getMenuForRestaurant(restaurant.id),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          menu = snap.data ?? [];
          if (menu.isEmpty) {
            return const Center(child: Text('No menu items.'));
          }
          return ListView.builder(
            itemCount: menu.length,
            itemBuilder: (context, i) {
              final m = menu[i];
              final qty = cart[m.id] ?? 0;
              return ListTile(
                title: Text(m.name),
                subtitle: Text(m.description),
                leading: Icon(m.veg ? Icons.eco : Icons.set_meal),
                trailing: SizedBox(
                  width: 150,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('₹${m.price.toStringAsFixed(0)}  '),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: qty > 0 ? () => _dec(m.id) : null,
                      ),
                      Text(qty.toString()),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => _inc(m.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, CartScreen.routeName);
            },
            icon: const Icon(Icons.shopping_cart),
            label: const Text('Go to Cart'),
          ),
        ),
      ),
    );
  }
}
