import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/ride.dart';

class ApiService {
  // Change this to your deployed Vercel URL after deployment
  static const String baseUrl = 'http://localhost:3000/api';
  
  // User Authentication
  Future<User?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return User.fromJson(data['user']);
      }
      return null;
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  Future<User?> register(String name, String email, String phone, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return User.fromJson(data['user']);
      }
      return null;
    } catch (e) {
      print('Register error: $e');
      return null;
    }
  }

  // Ride Management
  Future<Ride?> createRide({
    required String userId,
    required String pickupLocation,
    required String dropoffLocation,
    required double pickupLat,
    required double pickupLng,
    required double dropoffLat,
    required double dropoffLng,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/rides'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'pickupLocation': pickupLocation,
          'dropoffLocation': dropoffLocation,
          'pickupLat': pickupLat,
          'pickupLng': pickupLng,
          'dropoffLat': dropoffLat,
          'dropoffLng': dropoffLng,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return Ride.fromJson(data['ride']);
      }
      return null;
    } catch (e) {
      print('Create ride error: $e');
      return null;
    }
  }

  Future<Ride?> getRide(String rideId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/rides/$rideId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Ride.fromJson(data['ride']);
      }
      return null;
    } catch (e) {
      print('Get ride error: $e');
      return null;
    }
  }

  Future<List<Ride>> getUserRides(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/rides/user/$userId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> ridesJson = data['rides'];
        return ridesJson.map((json) => Ride.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Get user rides error: $e');
      return [];
    }
  }

  Future<bool> cancelRide(String rideId) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/rides/$rideId/cancel'),
        headers: {'Content-Type': 'application/json'},
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Cancel ride error: $e');
      return false;
    }
  }
}
