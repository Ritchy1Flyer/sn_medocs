// ignore_for_file: deprecated_member_use

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../core/constants/app_colors.dart';

class ItineraryScreen extends StatefulWidget {
  final double pharmacyLat;
  final double pharmacyLng;
  final String pharmacyName;

  const ItineraryScreen({
    super.key,
    required this.pharmacyLat,
    required this.pharmacyLng,
    required this.pharmacyName,
  });

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  final MapController _mapController = MapController();

  LatLng _userPos = const LatLng(0, 0);
  late LatLng _pharmacyPos;

  List<LatLng> _route = [];

  bool _loading = true;

  String _mode = "walking";

  double _distance = 0;
  int _duration = 0;

  @override
  void initState() {
    super.initState();
    _pharmacyPos = LatLng(widget.pharmacyLat, widget.pharmacyLng);
    _init();
  }

  Future<void> _init() async {
    final pos = await Geolocator.getCurrentPosition();

    setState(() {
      _userPos = LatLng(pos.latitude, pos.longitude);
      _loading = false;
    });

    _getRoute();
  }

  Future<void> _getRoute() async {
    final url =
        "https://router.project-osrm.org/route/v1/$_mode/"
        "${_userPos.longitude},${_userPos.latitude};"
        "${_pharmacyPos.longitude},${_pharmacyPos.latitude}"
        "?overview=full&geometries=geojson";

    final res = await http.get(Uri.parse(url));

    if (res.statusCode == 200) {
      final data = json.decode(res.body);

      final coords = data["routes"][0]["geometry"]["coordinates"];

      setState(() {
        _route = coords.map<LatLng>((e) => LatLng(e[1], e[0])).toList();
        _distance = data["routes"][0]["distance"] / 1000;
        _duration = (data["routes"][0]["duration"] / 60).round();
      });

      _fitRoute();
    }
  }

  void _fitRoute() {
    if (_route.isEmpty) return;

    double minLat = _route.first.latitude;
    double maxLat = _route.first.latitude;
    double minLng = _route.first.longitude;
    double maxLng = _route.first.longitude;

    for (final p in _route) {
      minLat = p.latitude < minLat ? p.latitude : minLat;
      maxLat = p.latitude > maxLat ? p.latitude : maxLat;
      minLng = p.longitude < minLng ? p.longitude : minLng;
      maxLng = p.longitude > maxLng ? p.longitude : maxLng;
    }

    final center = LatLng(
      (minLat + maxLat) / 2,
      (minLng + maxLng) / 2,
    );

    _mapController.move(center, 13);
  }

  double _w(double v, BuildContext c) =>
      MediaQuery.of(c).size.width * v;

  double _h(double v, BuildContext c) =>
      MediaQuery.of(c).size.height * v;

  Widget _glassBox({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _modeBtn(String mode, IconData icon) {
    final selected = _mode == mode;

    return GestureDetector(
      onTap: () {
        setState(() => _mode = mode);
        _getRoute();
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
            )
          ],
        ),
        child: Icon(
          icon,
          color: selected ? Colors.white : AppColors.primary,
          size: 22,
        ),
      ),
    );
  }

  Widget _zoomBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
            )
          ],
        ),
        child: Icon(icon, color: AppColors.primary),
      ),
    );
  }

  Widget _infoPanel(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(_w(0.04, context)),
      child: _glassBox(
        child: Padding(
          padding: const EdgeInsets.symmetric(
              vertical: 14, horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _infoItem(Icons.social_distance,
                  "${_distance.toStringAsFixed(1)} km"),
              _infoItem(Icons.timer, "$_duration min"),
              _infoItem(Icons.local_pharmacy, widget.pharmacyName),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoItem(IconData icon, String text) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary),
        const SizedBox(height: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 12),
        )
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Itinéraire"),
        backgroundColor: AppColors.primary,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _userPos,
                    initialZoom: 14,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                    ),
                    if (_route.isNotEmpty)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: _route,
                            strokeWidth: 4,
                            color: AppColors.primary,
                          )
                        ],
                      ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _userPos,
                          width: 40,
                          height: 40,
                          child: const Icon(Icons.my_location,
                              color: AppColors.primary),
                        ),
                        Marker(
                          point: _pharmacyPos,
                          width: 40,
                          height: 40,
                          child: const Icon(Icons.local_pharmacy,
                              color: Colors.red),
                        ),
                      ],
                    )
                  ],
                ),

                // MODE TRANSPORT (style search screen)
                Positioned(
                  right: _w(0.03, context),
                  top: h * 0.15,
                  child: _glassBox(
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Column(
                        children: [
                          _modeBtn("walking", Icons.directions_walk),
                          _modeBtn("cycling", Icons.directions_bike),
                          _modeBtn("driving", Icons.directions_car),
                        ],
                      ),
                    ),
                  ),
                ),

                // ZOOM CONTROLS
                Positioned(
                  right: _w(0.03, context),
                  bottom: h * 0.15,
                  child: Column(
                    children: [
                      _zoomBtn(Icons.add, () {
                        final z = _mapController.camera.zoom;
                        _mapController.move(
                            _mapController.camera.center, z + 1);
                      }),
                      _zoomBtn(Icons.remove, () {
                        final z = _mapController.camera.zoom;
                        _mapController.move(
                            _mapController.camera.center, z - 1);
                      }),
                      _zoomBtn(Icons.my_location, () {
                        _mapController.move(_userPos, 15);
                      }),
                      _zoomBtn(Icons.local_pharmacy, () {
                        _mapController.move(_pharmacyPos, 15);
                      }),
                    ],
                  ),
                ),

                // BOTTOM INFO (responsive like search screen)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _infoPanel(context),
                ),
              ],
            ),
    );
  }
}