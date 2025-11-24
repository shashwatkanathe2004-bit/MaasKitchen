
import 'package:cloud_firestore/cloud_firestore.dart';
import '../env.dart';
import '../models/restaurant.dart';
import '../models/menu_item.dart';
import '../data/mock_data.dart' as mock;

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  Future<List<String>> getAreas() async {
    if (!Env.enableFirebase) return mock.MockData.getAreas();
    try {
      final snap = await _db.collection('areas').get();
      if (snap.size == 0) return mock.MockData.getAreas();
      return snap.docs.map((d) => d.get('name') as String).toList();
    } catch (_) {
      return mock.MockData.getAreas();
    }
  }

  Future<List<Restaurant>> getRestaurants(String area) async {
    if (!Env.enableFirebase) return mock.MockData.getRestaurants(area);
    try {
      final snap = await _db.collection('restaurants').where('areas', arrayContains: area).get();
      if (snap.size == 0) return mock.MockData.getRestaurants(area);
      return snap.docs.map((d) => Restaurant.fromJson({...d.data(), 'id': d.id})).toList();
    } catch (_) {
      return mock.MockData.getRestaurants(area);
    }
  }

  Future<List<MenuItemModel>> getMenuForRestaurant(String id) async {
    if (!Env.enableFirebase) return mock.MockData.getMenuForRestaurant(id);
    try {
      final snap = await _db.collection('restaurants').doc(id).collection('menus').get();
      if (snap.size == 0) return mock.MockData.getMenuForRestaurant(id);
      return snap.docs.map((d) => MenuItemModel.fromJson({...d.data(), 'id': d.id, 'restaurantId': id})).toList();
    } catch (_) {
      return mock.MockData.getMenuForRestaurant(id);
    }
  }

  Future<void> createRestaurant(Restaurant r) async {
    if (!Env.enableFirebase) return;
    await _db.collection('restaurants').add({
      'name': r.name,
      'rating': r.rating,
      'cuisines': r.cuisines,
      'areas': r.areas,
      'etaMin': r.etaMin,
      'location': {'lat': 0.0, 'lng': 0.0},
    });
  }

  Future<void> addMenuItem(String restaurantId, MenuItemModel m) async {
    if (!Env.enableFirebase) return;
    await _db.collection('restaurants').doc(restaurantId).collection('menus').add({
      'name': m.name,
      'description': m.description,
      'price': m.price,
      'veg': m.veg,
      'restaurantId': restaurantId,
    });
  }

  Future<void> createOrder(Map<String, dynamic> order) async {
    if (!Env.enableFirebase) return;
    await _db.collection('orders').add(order);
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamOrders() {
    if (!Env.enableFirebase) {
      return const Stream.empty();
    }
    return _db.collection('orders').orderBy('createdAt', descending: true).snapshots();
  }
}
