
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firestore_service.dart';
import '../models/restaurant.dart';
import '../models/menu_item.dart';

class AdminDashboardScreen extends StatefulWidget {
  static const routeName = '/admin';
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _rForm = GlobalKey<FormState>();
  String rName = '', rAreas = '', rCuisines = '';
  double rRating = 4.2;
  int rEta = 30;

  final _mForm = GlobalKey<FormState>();
  String mRestId = '', mName = '', mDesc = '';
  double mPrice = 100;
  bool mVeg = true;

  @override
  Widget build(BuildContext context) {
    final fs = context.read<FirestoreService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Add Restaurant', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Form(
            key: _rForm,
            child: Column(
              children: [
                TextFormField(decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()), onSaved: (v)=> rName=v!.trim(), validator: (v)=> v==null||v.isEmpty?'Required':null),
                const SizedBox(height: 8),
                TextFormField(decoration: const InputDecoration(labelText: 'Areas (comma-separated)', border: OutlineInputBorder()), onSaved: (v)=> rAreas=v!.trim(), validator: (v)=> v==null||v.isEmpty?'Required':null),
                const SizedBox(height: 8),
                TextFormField(decoration: const InputDecoration(labelText: 'Cuisines (comma-separated)', border: OutlineInputBorder()), onSaved: (v)=> rCuisines=v!.trim(), validator: (v)=> v==null||v.isEmpty?'Required':null),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: TextFormField(decoration: const InputDecoration(labelText: 'Rating', border: OutlineInputBorder()), keyboardType: TextInputType.number, onSaved: (v)=> rRating=double.tryParse(v??'4.2')??4.2)),
                  const SizedBox(width: 8),
                  Expanded(child: TextFormField(decoration: const InputDecoration(labelText: 'ETA (min)', border: OutlineInputBorder()), keyboardType: TextInputType.number, onSaved: (v)=> rEta=int.tryParse(v??'30')??30)),
                ]),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () async {
                    if (_rForm.currentState!.validate()) {
                      _rForm.currentState!.save();
                      await fs.createRestaurant(Restaurant(
                        id: 'new',
                        name: rName,
                        rating: rRating,
                        cuisines: rCuisines.split(',').map((e)=>e.trim()).toList(),
                        areas: rAreas.split(',').map((e)=>e.trim()).toList(),
                        etaMin: rEta,
                      ));
                      () async {
                      
                      if (!mounted) return;
                      Navigator.of(context).pop();
                      };
                    }
                  },
                  child: const Text('Create Restaurant'),
                ),
              ],
            ),
          ),
          const Divider(height: 32),
          const Text('Add Menu Item', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Form(
            key: _mForm,
            child: Column(
              children: [
                TextFormField(decoration: const InputDecoration(labelText: 'Restaurant ID', border: OutlineInputBorder()), onSaved: (v)=> mRestId=v!.trim(), validator: (v)=> v==null||v.isEmpty?'Required':null),
                const SizedBox(height: 8),
                TextFormField(decoration: const InputDecoration(labelText: 'Item Name', border: OutlineInputBorder()), onSaved: (v)=> mName=v!.trim(), validator: (v)=> v==null||v.isEmpty?'Required':null),
                const SizedBox(height: 8),
                TextFormField(decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()), onSaved: (v)=> mDesc=v!.trim()),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: TextFormField(decoration: const InputDecoration(labelText: 'Price (₹)', border: OutlineInputBorder()), keyboardType: TextInputType.number, onSaved: (v)=> mPrice=double.tryParse(v??'100')??100)),
                  const SizedBox(width: 8),
                  Expanded(child: SwitchListTile(value: mVeg, onChanged: (val)=> setState(()=> mVeg=val), title: const Text('Veg'))),
                ]),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () async {
                    if (_mForm.currentState!.validate()) {
                      _mForm.currentState!.save();
                      await fs.addMenuItem(mRestId, MenuItemModel(
                        id: 'new',
                        restaurantId: mRestId,
                        name: mName,
                        description: mDesc,
                        price: mPrice,
                        veg: mVeg,
                      ));
                      if (!mounted) return;
                      // ignore: use_build_context_synchronously
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Menu item added')));
                    }
                  },
                  child: const Text('Create Menu Item'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  

}
