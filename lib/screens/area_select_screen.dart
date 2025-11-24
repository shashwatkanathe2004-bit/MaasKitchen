
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firestore_service.dart';
import 'restaurant_list_screen.dart';
import 'map_screen.dart';
import 'admin_dashboard_screen.dart';

class AreaSelectScreen extends StatefulWidget {
  static const routeName = '/areas';
  const AreaSelectScreen({super.key});

  @override
  State<AreaSelectScreen> createState() => _AreaSelectScreenState();
}

class _AreaSelectScreenState extends State<AreaSelectScreen> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final fs = context.read<FirestoreService>();
    return Scaffold(
      appBar: AppBar(
        title: const Text("Maa's Kitchen Pro"),
        actions: [
          IconButton(
            onPressed: () { Navigator.pushNamed(context, AdminDashboardScreen.routeName); },
            icon: const Icon(Icons.admin_panel_settings_outlined),
            tooltip: 'Admin',
          )
        ],
      ),
      body: FutureBuilder<List<String>>(
        future: fs.getAreas(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final areas = snap.data!;
          return Column(
            children: [
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: "Area",
                    border: OutlineInputBorder(),
                  ),
                  initialValue: _selected,
                  items: areas
                      .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                      .toList(),
                  onChanged: (v) => setState(() => _selected = v),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: _selected == null
                        ? null
                        : () {
                            Navigator.pushNamed(
                              context,
                              RestaurantListScreen.routeName,
                              arguments: _selected,
                            );
                          },
                    icon: const Icon(Icons.search),
                    label: const Text("Find Restaurants"),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () { Navigator.pushNamed(context, MapScreen.routeName); },
                    icon: const Icon(Icons.map_outlined),
                    label: const Text("Map View"),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
