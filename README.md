# Maa's Kitchen Pro 🍴

Production-style Flutter app featuring:
- Firebase Authentication (email/password) — optional, disabled by default
- Firestore backend (restaurants, menus, orders) with **offline JSON fallback**
- Google Maps + Geolocator for user location and map pins
- Razorpay test-mode checkout with Cash-on-Delivery fallback
- Persistent cart + clean checkout
- Admin Dashboard to add restaurants and menu items

## Quick Start (Local Demo Mode – no keys)
```bash
flutter pub get
flutter run
```
- Select an area → pick a restaurant → add items → checkout (COD).
- Map view shows mock pins.

## Enable Firebase (optional)
1) Install FlutterFire CLI and run:
```bash
dart pub global activate flutterfire_cli
flutterfire configure
```
2) Toggle in `lib/env.dart`:
```dart
static const bool enableFirebase = true;
```
3) Firestore collections:
- `areas` docs: `{ name: "Vijay Nagar" }`
- `restaurants` docs: `{ name, rating, cuisines[], areas[], etaMin, location:{lat,lng} }`
- `restaurants/{id}/menus` docs: `{ name, description, price, veg }`
- `orders` docs created by app

## Google Maps
- Add your Maps API key to Android/iOS per `google_maps_flutter` docs.
- No key is committed; set it locally. Toggle is already on: `Env.enableMaps = true`.

## Razorpay (Test)
- Add a test key with `--dart-define RAZORPAY_KEY=rzp_test_...`.
- In `lib/env.dart`: `enableRazorpay = true` for online payment; otherwise COD flow is used.

## Platform Folders
If your `android/` and `ios/` folders are missing (fresh repo on new machine):
```bash
flutter create .
```
Then run as usual.

## Talking Points (Interview)
- Offline-first fallback for reliability
- Clean separation: models → services → screens
- Admin CRUD + Firestore streams (orders)
- Payment handled client-side only in test; production requires server verification
