import 'package:flutter/material.dart';
class BusSchedulePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Bus Schedule"),
        backgroundColor: Colors.purple,
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          buildBusCard("UFTB BUS-1", "08:00 AM", "Tongi College Gate → Campus"),
          buildBusCard("UFTB BUS-2", "09:30 AM", "Tongi College Gate → Campus"),
          buildBusCard("UFTB BUS-1", "02:00 PM", "Campus → Tongi College Gate"),
          buildBusCard("UFTB BUS-2", "04:30 PM", "Campus → Tongi College Gate"),
        ],
      ),
    );
  }
  Widget buildBusCard(String busName, String time, String route) {
    return Card(
      elevation: 5,
      margin: EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: Colors.purple,
              child: Icon(Icons.directions_bus, color: Colors.white),
            ),
            SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    busName,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    route,
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                  SizedBox(height: 5),
                  Text(
                    time,
                    style: TextStyle(
                      color: Colors.purple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }
}