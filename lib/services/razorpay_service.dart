import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class RazorpayService {
  late Razorpay _razorpay;

  void init() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void dispose() {
    _razorpay.clear();
  }

  void openCheckout({
    required String key,
    required double amount,
    required String name,
    String description = '',
    String currency = 'INR',
  }) {
    var options = {
      'key': key, // Put your Razorpay key here
      'amount': (amount * 100).toInt(), // in paise
      'name': name,
      'description': description,
      'prefill': {'contact': '', 'email': ''},
      'currency': currency,
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    debugPrint('Payment Successful: ${response.paymentId}');
    // You can show a success dialog or navigate to order confirmation page
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    debugPrint(
        'Payment Failed: ${response.code} - ${response.message}');
    // Show error dialog
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint('External Wallet Selected: ${response.walletName}');
  }
}
