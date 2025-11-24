
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/restaurant.dart';
import '../models/menu_item.dart';

class MockData {
  static Future<List<String>> getAreas() async {
    return ["Vijay Nagar", "Palasia", "Bhawarkuan", "AB Road"];
  }

  static Future<List<Restaurant>> getRestaurants(String area) async {
    final raw = await rootBundle.loadString('assets/data/restaurants.json');
    final jsonList = jsonDecode(raw) as List;
    final items = jsonList.map((e) => Restaurant.fromJson(e)).toList();
    return items.where((r) => r.areas.contains(area)).toList();
  }

  static Future<List<MenuItemModel>> getMenuForRestaurant(String id) async {
    final raw = await rootBundle.loadString('assets/data/menus.json');
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final list = (map[id] as List<dynamic>? ?? []);
    return list.map((e) => MenuItemModel.fromJson(e)).toList();
  }
}
