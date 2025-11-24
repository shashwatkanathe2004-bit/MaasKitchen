
class Env {
  // Feature flags
  static const bool enableFirebase = true; // set true after flutterfire configure
  static const bool enableMaps = true;
  static const bool enableRazorpay = false; // set true only when passing a valid key

  // Compile-time key: pass with --dart-define=RAZORPAY_KEY=rzp_test_xxx
  static const String razorpayKey = String.fromEnvironment('RAZORPAY_KEY', defaultValue: '');

  // Default map center (Indore)
  static const double defaultLat = 22.7196;
  static const double defaultLng = 75.8577;
}
