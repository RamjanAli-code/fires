import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'driver_map_page.dart';
class DriverHome extends StatelessWidget {
  Future<void> startLocation(BuildContext context) async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return;
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Location permission permanently denied")),
      );
      return;
    }
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DriverMapPage(
          lat: position.latitude,
          lng: position.longitude,
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text("Driver Dashboard"),
        centerTitle: true,
        backgroundColor: Colors.purple,
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.purple,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Icon(Icons.directions_bus, size: 60, color: Colors.white),
                  SizedBox(height: 10),
                  Text(
                    "Driver",
                    style: TextStyle(
                      fontSize: 22,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 30),
            buildButton(
              context,
              title: "Start Location",
              icon: Icons.my_location,
              onTap: () => startLocation(context),
            ),
            SizedBox(height: 15),
            buildButton(
              context,
              title: "View My Routes",
              icon: Icons.route,
              onTap: () {
                startLocation(context);
              },
            ),
          ],
        ),
      ),
    );
  }
  Widget buildButton(BuildContext context,
      {required String title,
        required IconData icon,
        required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 18, horizontal: 15),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.purple,
                child: Icon(icon, color: Colors.white),
              ),
              SizedBox(width: 15),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}