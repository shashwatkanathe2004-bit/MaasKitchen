
import 'package:flutter/material.dart';
import 'restaurant_list_screen.dart';

class OrderConfirmationScreen extends StatelessWidget {
  static const routeName = '/order-confirmation';
  const OrderConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = (ModalRoute.of(context)!.settings.arguments as Map?) ?? {};
    final name = args['name'] ?? 'Customer';
    final total = (args['total'] as double?) ?? 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Order Confirmed')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, size: 80),
            const SizedBox(height: 16),
            Text('Thank you, $name!', style: const TextStyle(fontSize: 20)),
            Text('Your order of ₹${total.toStringAsFixed(0)} has been placed.'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  RestaurantListScreen.routeName,
                  (route) => route.isFirst,
                );
              },
              child: const Text('Back to Restaurants'),
            )
          ],
        ),
      ),
    );
  }
}
