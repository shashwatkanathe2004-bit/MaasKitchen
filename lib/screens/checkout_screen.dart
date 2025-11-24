
import 'package:flutter/material.dart';
import '../services/local_storage.dart';
import '../services/firestore_service.dart';
import '../services/razorpay_service.dart';
import '../env.dart';
import 'order_confirmation_screen.dart';

class CheckoutScreen extends StatefulWidget {
  static const routeName = '/checkout';
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  String _name = '';
  String _address = '';
  String _phone = '';
  final _rz = RazorpayService();

  @override
  void initState() {
    super.initState();
    _rz.init();
  }

  @override
  void dispose() {
    _rz.dispose();
    super.dispose();
  }
Future<void> _placeOrder({required bool paid, String? paymentId}) async {
    final total = (ModalRoute.of(context)!.settings.arguments as double?) ?? 0;
    final order = {
      'name': _name,
      'address': _address,
      'phone': _phone,
      'total': total,
      'paid': paid,
      'paymentId': paymentId,
      'createdAt': DateTime.now().toIso8601String(),
    };
    await CartService.clear();
    if (Env.enableFirebase) {
      await FirestoreService().createOrder(order);
    }
    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      OrderConfirmationScreen.routeName,
      arguments: {'name': _name, 'total': total},
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = (ModalRoute.of(context)!.settings.arguments as double?) ?? 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: ListView(
            children: [
              Text('Order Total: ₹${total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                onSaved: (v) => _name = v!.trim(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Delivery Address', border: OutlineInputBorder()),
                maxLines: 2,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                onSaved: (v) => _address = v!.trim(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Phone', border: OutlineInputBorder()),
                keyboardType: TextInputType.phone,
                validator: (v) => (v == null || v.trim().length < 10) ? 'Invalid phone' : null,
                onSaved: (v) => _phone = v!.trim(),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (_form.currentState!.validate()) {
                    _form.currentState!.save();
                    if (Env.enableRazorpay && Env.razorpayKey.isNotEmpty) {
                      _rz.openCheckout(
                        key: '',
                        amount: total ,
                        name: "Maa's Kitchen",
                        description: "Food Order",
                        
                      );
                    } else {
                      await _placeOrder(paid: false);
                    }
                  }
                },
                child: const Text('pay now'),
                    
              ),
            ],
          ),
        ),
      ),
    );
  }
}

  