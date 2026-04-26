import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
class DriverMapPage extends StatelessWidget {
  final double lat;
  final double lng;
  DriverMapPage({required this.lat, required this.lng});
  @override
  Widget build(BuildContext context) {
    LatLng position = LatLng(lat, lng);
    return Scaffold(
      appBar: AppBar(
        title: Text("Driver Location"),
        backgroundColor: Colors.purple,
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: position,
          zoom: 16,
        ),
        markers: {
          Marker(
            markerId: MarkerId("bus"),
            position: position,
            infoWindow: InfoWindow(title: "Bus Location"),
          ),
        },
        myLocationEnabled: true,
      ),
    );
  }
}