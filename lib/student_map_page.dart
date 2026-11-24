import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class StudentMapPage extends StatefulWidget {
  const StudentMapPage({super.key});

  @override
  State<StudentMapPage> createState() => _StudentMapPageState();
}

class _StudentMapPageState extends State<StudentMapPage> {
  final String apiKey = "tg2orw6zALTjsR18nmIh";
  final MapController mapController = MapController();

  static const Color darkRed = Color(0xFF900C27);
  static const Color lightGreyBg = Color(0xFFF4F6F9);

  LatLng busLocation = const LatLng(24.0958, 90.2215);
  LatLng destination = const LatLng(23.8915, 90.4023);

  List<LatLng> route = [];
  List<dynamic> stops = [];
  String activeBusTitle = "Searching Active Bus...";
  String activeRouteName = "Waiting for driver...";
  String estimatedTime = "Calculating...";
  bool isBusLive = false;
  Timer? pollingTimer;

  @override
  void initState() {
    super.initState();
    _fetchLiveBusData();
    pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _fetchLiveBusData();
    });
  }

  Future<void> _fetchLiveBusData() async {
    final res = await ApiService.getLiveBusesLocation();
    if (res['success'] == true && mounted) {
      final List buses = res['buses'] ?? [];
      if (buses.isNotEmpty) {
        final bus = buses.first;
        final double? lat = bus['current_lat'] != null ? (bus['current_lat'] as num).toDouble() : null;
        final double? lng = bus['current_lng'] != null ? (bus['current_lng'] as num).toDouble() : null;
        final List busStops = bus['stops'] ?? [];

        setState(() {
          activeBusTitle = "${bus['bus_number']} (${bus['plate_number']})";
          activeRouteName = bus['route_name'] ?? "Active Route";
          stops = busStops;

          if (lat != null && lng != null) {
            busLocation = LatLng(lat, lng);
            isBusLive = true;
            mapController.move(busLocation, mapController.camera.zoom);
          } else if (busStops.isNotEmpty) {
            busLocation = LatLng((busStops.first['lat'] as num).toDouble(), (busStops.first['lng'] as num).toDouble());
            isBusLive = true;
          }

          if (busStops.isNotEmpty) {
            destination = LatLng((busStops.last['lat'] as num).toDouble(), (busStops.last['lng'] as num).toDouble());
          }
        });

        await _loadRoutePolyline();
      } else {
        setState(() {
          isBusLive = false;
          activeBusTitle = "No Bus On Trip";
          activeRouteName = "No driver has started a trip yet";
          estimatedTime = "Offline";
        });
      }
    }
  }

  Future<void> _loadRoutePolyline() async {
    try {
      String waypoints = "${busLocation.longitude},${busLocation.latitude}";
      for (var stop in stops) {
        waypoints += ";${stop['lng']},${stop['lat']}";
      }
      if (stops.isEmpty) {
        waypoints += ";${destination.longitude},${destination.latitude}";
      }

      final url = "https://api.maptiler.com/routing/v1/driving/$waypoints?key=$apiKey";
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) return;

      final data = jsonDecode(response.body);
      final routeData = data["routes"][0];

      final double distanceMeters = (routeData["summary"]["distance"] ?? 0.0).toDouble();
      final double durationSeconds = (routeData["summary"]["duration"] ?? 0.0).toDouble();

      double km = distanceMeters / 1000;
      int minutes = (durationSeconds / 60).round();

      final coordinates = routeData["geometry"]["coordinates"];
      if (mounted) {
        setState(() {
          estimatedTime = "$minutes mins (${km.toStringAsFixed(1)} km)";
          route = coordinates.map<LatLng>((e) => LatLng(e[1], e[0])).toList();
        });
      }
    } catch (e) {
      debugPrint("Student Map Route Error: $e");
    }
  }

  @override
  void dispose() {
    pollingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGreyBg,
      appBar: AppBar(
        title: const Text("Live Bus Tracking", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        backgroundColor: darkRed,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: isBusLive ? Colors.green : Colors.orange,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.circle, size: 8, color: Colors.white),
                const SizedBox(width: 4),
                Text(
                  isBusLive ? "LIVE" : "OFFLINE",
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
            options: MapOptions(initialCenter: busLocation, initialZoom: 15.0),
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
                    point: busLocation,
                    width: 50,
                    height: 50,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: darkRed.withOpacity(0.45), blurRadius: 10, spreadRadius: 3)],
                      ),
                      child: const Icon(Icons.directions_bus, color: darkRed, size: 28),
                    ),
                  ),

                  ...stops.asMap().entries.map((entry) {
                    int idx = entry.key;
                    var stop = entry.value;
                    bool isLast = idx == stops.length - 1;
                    return Marker(
                      point: LatLng((stop['lat'] as num).toDouble(), (stop['lng'] as num).toDouble()),
                      width: 110,
                      height: 65,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(6)),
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
                          activeRouteName,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Est. Arrival: $estimatedTime",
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
                          child: const Icon(Icons.directions_bus_filled, color: darkRed, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(activeBusTitle, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: darkRed)),
                              const SizedBox(height: 2),
                              Text(
                                isBusLive ? "Live GPS Updating..." : "Waiting for trip start",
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
                  onPressed: () => mapController.move(busLocation, 16.0),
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