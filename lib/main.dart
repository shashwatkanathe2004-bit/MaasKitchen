import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'env.dart';
import 'screens/area_select_screen.dart';
import 'screens/auth_login.dart';
import 'screens/restaurant_list_screen.dart';
import 'screens/restaurant_detail_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/order_confirmation_screen.dart';
import 'screens/map_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // ✅ Initialize Firebase once
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()..init()),
        Provider(create: (_) => FirestoreService()),
      ],
      child: MaterialApp(
        title: "Maa's Kitchen Pro",
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
          useMaterial3: true,
        ),
        debugShowCheckedModeBanner: false,
        home: const _Root(), // ✅ Original root logic
        routes: {
          AreaSelectScreen.routeName: (_) => const AreaSelectScreen(),
          RestaurantListScreen.routeName: (_) => const RestaurantListScreen(),
          RestaurantDetailScreen.routeName: (_) =>
              const RestaurantDetailScreen(),
          CartScreen.routeName: (_) => const CartScreen(),
          CheckoutScreen.routeName: (_) => const CheckoutScreen(),
          OrderConfirmationScreen.routeName: (_) =>
              const OrderConfirmationScreen(),
          MapScreen.routeName: (_) => const MapScreen(),
          AdminDashboardScreen.routeName: (_) => const AdminDashboardScreen(),
        },
      ),
    );
  }
}

// ✅ Original _Root widget
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();

    if (!auth.initialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // If Firebase is enabled & no user is logged in → go to Login
    if (Env.enableFirebase && auth.user == null) {
      return const LoginScreen();
    }

    // Otherwise, show Area selection
    return const AreaSelectScreen();
  }
}
