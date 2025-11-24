
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../env.dart';
import '../services/firestore_service.dart';

class MapScreen extends StatefulWidget {
  static const routeName = '/map';
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  LatLng _center = const LatLng(Env.defaultLat, Env.defaultLng);
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _initLocation();
    _loadMarkers();
  }

  Future<void> _initLocation() async {
    try {
      final permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) return;
      final pos = await Geolocator.getCurrentPosition();
      setState(() {
        _center = LatLng(pos.latitude, pos.longitude);
      });
      final c = await _controller.future;
      c.animateCamera(CameraUpdate.newLatLngZoom(_center, 12));
    } catch (_) {}
  }

  Future<void> _loadMarkers() async {
    final fs = FirestoreService();
    final restaurants = await fs.getRestaurants("Vijay Nagar");
    final markers = <Marker>{};
    double latSeed = Env.defaultLat, lngSeed = Env.defaultLng;
    for (final r in restaurants) {
      latSeed += 0.01;
      lngSeed += 0.01;
      markers.add(Marker(
        markerId: MarkerId(r.id),
        position: LatLng(latSeed, lngSeed),
        infoWindow: InfoWindow(title: r.name, snippet: 'ETA ${r.etaMin}m'),
      ));
    }
    setState(() => _markers = markers);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Restaurants')),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(target: _center, zoom: 12),
        onMapCreated: (controller) => _controller.complete(controller),
        myLocationEnabled: true,
        markers: _markers,
      ),
    );
  }
}
