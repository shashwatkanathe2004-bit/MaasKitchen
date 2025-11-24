
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firestore_service.dart';
import '../models/restaurant.dart';
import 'restaurant_detail_screen.dart';
import 'cart_screen.dart';

class RestaurantListScreen extends StatelessWidget {
  static const routeName = '/restaurants';
  const RestaurantListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final area = ModalRoute.of(context)!.settings.arguments as String? ?? "Vijay Nagar";
    final fs = context.read<FirestoreService>();
    return Scaffold(
      appBar: AppBar(
        title: Text('Restaurants in $area'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => Navigator.pushNamed(context, CartScreen.routeName),
          )
        ],
      ),
      body: FutureBuilder<List<Restaurant>>(
        future: fs.getRestaurants(area),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return const Center(child: Text('No restaurants found.'));
          }
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 0),
            itemBuilder: (context, i) {
              final r = list[i];
              return ListTile(
                title: Text(r.name),
                subtitle: Text('${r.cuisines.join(", ")} • ⭐ ${r.rating} • ETA ${r.etaMin}m'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    RestaurantDetailScreen.routeName,
                    arguments: r,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
