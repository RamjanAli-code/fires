import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'api_service.dart';

class DriverMapPage extends StatefulWidget {
  final int? busId;
  final String routeName;
  final List<dynamic> stops;

  const DriverMapPage({
    super.key,
    this.busId,
    this.routeName = "Assigned Route",
    this.stops = const [],
  });

  @override
  State<DriverMapPage> createState() => _DriverMapPageState();
}

class _DriverMapPageState extends State<DriverMapPage> {
  final String apiKey = "tg2orw6zALTjsR18nmIh";
  final MapController mapController = MapController();

  static const Color darkRed = Color(0xFF900C27);
  static const Color lightGreyBg = Color(0xFFF4F6F9);

  LatLng current = const LatLng(24.0958, 90.2215);
  late LatLng destination;

  List<LatLng> route = [];
  StreamSubscription<Position>? positionStream;
  Timer? routeTimer;
  bool isLoadingRoute = false;
  bool isTrackingActive = false;
  double totalDistanceKm = 0.0;
  String estimatedTime = "Calculating...";

  @override
  void initState() {
    super.initState();
    if (widget.stops.isNotEmpty) {
      final lastStop = widget.stops.last;
      destination = LatLng(
        (lastStop['lat'] as num).toDouble(),
        (lastStop['lng'] as num).toDouble(),
      );
    } else {
      destination = const LatLng(23.8915, 90.4023);
    }
    startTracking();
  }

  Future<void> startTracking() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      return;
    }

    Position firstPosition = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    if (mounted) {
      setState(() {
        current = LatLng(firstPosition.latitude, firstPosition.longitude);
        isTrackingActive = true;
      });
      mapController.move(current, 15.5);
    }

    _sendLocationToServer(firstPosition.latitude, firstPosition.longitude);
    await loadRoute();

    positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 5,
      ),
    ).listen((Position pos) {
      current = LatLng(pos.latitude, pos.longitude);
      mapController.move(current, mapController.camera.zoom);
      _sendLocationToServer(pos.latitude, pos.longitude);

      routeTimer?.cancel();
      routeTimer = Timer(const Duration(seconds: 5), () {
        loadRoute();
      });

      if (mounted) setState(() {});
    });
  }

  void _sendLocationToServer(double lat, double lng) {
    if (widget.busId != null) {
      ApiService.updateBusLocation(busId: widget.busId!, lat: lat, lng: lng);
    }
  }

  Future<void> loadRoute() async {
    if (isLoadingRoute) return;
    try {
      isLoadingRoute = true;
      String waypoints = "${current.longitude},${current.latitude}";
      for (var stop in widget.stops) {
        waypoints += ";${stop['lng']},${stop['lat']}";
      }
      if (widget.stops.isEmpty) {
        waypoints += ";${destination.longitude},${destination.latitude}";
      }

      final url = "https://api.maptiler.com/routing/v1/driving/$waypoints?key=$apiKey";
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) return;

      final data = jsonDecode(response.body);
      final routeData = data["routes"][0];

      final double distanceMeters = (routeData["summary"]["distance"] ?? 0.0).toDouble();
      final double durationSeconds = (routeData["summary"]["duration"] ?? 0.0).toDouble();

      totalDistanceKm = distanceMeters / 1000;
      int minutes = (durationSeconds / 60).round();
      estimatedTime = "$minutes mins (${totalDistanceKm.toStringAsFixed(1)} km)";

      final coordinates = routeData["geometry"]["coordinates"];
      route = coordinates.map<LatLng>((e) => LatLng(e[1], e[0])).toList();

      if (mounted) setState(() {});
    } catch (e) {
      debugPrint("Route Error: $e");
    } finally {
      isLoadingRoute = false;
    }
  }

  @override
  void dispose() {
    positionStream?.cancel();
    routeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGreyBg,
      appBar: AppBar(
        title: const Text("Driver Live Tracking", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        backgroundColor: darkRed,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: isTrackingActive ? Colors.green : Colors.orange,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.circle, size: 8, color: Colors.white),
                const SizedBox(width: 4),
                Text(
                  isTrackingActive ? "LIVE" : "GPS OFF",
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(initialCenter: current, initialZoom: 15.5),
            children: [
              TileLayer(
                urlTemplate: "https://api.maptiler.com/maps/streets/{z}/{x}/{y}.png?key=$apiKey",
              ),
              if (route.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: route,
                      strokeWidth: 6,
                      color: darkRed,
                      borderColor: Colors.white,
                      borderStrokeWidth: 2,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: current,
                    width: 48,
                    height: 48,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: darkRed.withOpacity(0.4), blurRadius: 10, spreadRadius: 3)],
                      ),
                      child: const Icon(Icons.directions_bus, color: darkRed, size: 28),
                    ),
                  ),
                  ...widget.stops.asMap().entries.map((entry) {
                    int idx = entry.key;
                    var stop = entry.value;
                    bool isLast = idx == widget.stops.length - 1;
                    return Marker(
                      point: LatLng((stop['lat'] as num).toDouble(), (stop['lng'] as num).toDouble()),
                      width: 110,
                      height: 65,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              stop['name'] ?? '',
                              style: const TextStyle(color: Colors.white, fontSize: 10),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            isLast ? Icons.flag_rounded : Icons.location_on,
                            color: isLast ? Colors.green : darkRed,
                            size: 30,
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),

          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
              ),
              child: Row(
                children: [
                  const Icon(Icons.alt_route, color: darkRed),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Route: ${widget.routeName}",
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Remaining: $estimatedTime",
                          style: const TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 24,
            left: 16,
            right: 16,
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, 5))],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: darkRed.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.navigation, color: darkRed, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("GPS Broadcasting", style: TextStyle(fontSize: 11, color: Colors.grey)),
                              const SizedBox(height: 2),
                              Text(
                                widget.busId != null ? "Sharing live to students..." : "Preview Mode",
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FloatingActionButton(
                  backgroundColor: darkRed,
                  foregroundColor: Colors.white,
                  elevation: 4,
                  onPressed: () => mapController.move(current, 16.5),
                  child: const Icon(Icons.my_location),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}