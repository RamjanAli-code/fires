import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String apiRoot = 'http://127.0.0.1:5000/api';
  static const String baseUrl = '$apiRoot/auth';

  static Future signup({
    required String name,
    required String email,
    required String password,
    required int age,
    required String role,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'age': age,
          'role': role,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection Problem: $e'};
    }
  }

  static Future login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection Problem: $e'};
    }
  }

  static Future getStudentDashboard() async {
    try {
      final response = await http.get(Uri.parse('$apiRoot/student/dashboard'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection Problem: $e'};
    }
  }

  static Future getDriverDashboard(int driverId) async {
    try {
      final response = await http.get(
        Uri.parse('$apiRoot/driver/dashboard/$driverId'),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection Problem: $e'};
    }
  }

  static Future toggleTrip({
    required int busId,
    required int driverId,
    required String action,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$apiRoot/driver/trip/toggle'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'bus_id': busId,
          'driver_id': driverId,
          'action': action,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection Problem: $e'};
    }
  }

  static Future sendAlert({
    required int busId,
    required String message,
    required String type,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$apiRoot/driver/alerts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'bus_id': busId,
          'message': message,
          'type': type,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection Problem: $e'};
    }
  }

  static Future getAdminOverview() async {
    try {
      final response = await http.get(
        Uri.parse('$apiRoot/admin/overview'),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection Problem: $e'};
    }
  }

  static Future createRoute({
    required String routeName,
    required List stops,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$apiRoot/admin/routes'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'route_name': routeName,
          'stops': stops,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection Problem: $e'};
    }
  }

  static Future assignBus({
    required String busNumber,
    required String plateNumber,
    required int driverId,
    required int routeId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$apiRoot/admin/buses'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'bus_number': busNumber,
          'plate_number': plateNumber,
          'driver_id': driverId,
          'route_id': routeId,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection Problem: $e'};
    }
  }
  static Future getCoordinatesFromPlace(String placeName) async {
    try {
      final query = Uri.encodeComponent('$placeName, Bangladesh');
      final url = 'https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=1';
      final response = await http.get(
        Uri.parse(url),
        headers: {'User-Agent': 'UFTSmartBusTracker/1.0'},
      );
      final data = jsonDecode(response.body);
      if (data is List && data.isNotEmpty) {
        return {
          'success': true,
          'lat': double.parse(data[0]['lat']),
          'lng': double.parse(data[0]['lon']),
        };
      }
      return {'success': false, 'message': 'Location not found'};
    } catch (e) {
      return {'success': false, 'message': 'Geocoding error: $e'};
    }
  }

  static Future updateBusLocation({
    required int busId,
    required double lat,
    required double lng,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$apiRoot/driver/location'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'bus_id': busId,
          'lat': lat,
          'lng': lng,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false};
    }
  }

  static Future getLiveBusesLocation() async {
    try {
      final response = await http.get(Uri.parse('$apiRoot/student/live-buses'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'buses': []};
    }
  }

  static Future deleteBus(int busId) async {
    try {
      final response = await http.delete(Uri.parse('$apiRoot/admin/buses/$busId'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false};
    }
  }

  static Future getAllUsers() async {
    try {
      final response = await http.get(Uri.parse('$apiRoot/admin/users'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'users': []};
    }
  }

  static Future deleteUser(int userId) async {
    try {
      final response = await http.delete(Uri.parse('$apiRoot/admin/users/$userId'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Delete failed: $e'};
    }
  }
}