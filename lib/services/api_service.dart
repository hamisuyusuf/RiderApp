import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/ride.dart';
import 'api_exception.dart';

class ApiService {
  // Change this to your deployed Vercel URL after deployment
  static const String baseUrl = 'http://localhost:3000/api';
  
  // User Authentication
  Future<User> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return User.fromJson(data['user']);
      } else {
        final data = jsonDecode(response.body);
        throw ApiException(data['message'] ?? 'Login failed');
      }
    } catch (e) {
      throw ApiException('An error occurred during login: $e');
    }
  }

  Future<User> register(String name, String email, String phone, String password) async {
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
      } else {
        final data = jsonDecode(response.body);
        throw ApiException(data['message'] ?? 'Registration failed');
      }
    } catch (e) {
      throw ApiException('An error occurred during registration: $e');
    }
  }

  // Ride Management
  Future<Ride> createRide({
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
      } else {
        final data = jsonDecode(response.body);
        throw ApiException(data['message'] ?? 'Failed to create ride');
      }
    } catch (e) {
      throw ApiException('An error occurred while creating the ride: $e');
    }
  }

  Future<Ride> getRide(String rideId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/rides/$rideId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Ride.fromJson(data['ride']);
      } else {
        final data = jsonDecode(response.body);
        throw ApiException(data['message'] ?? 'Failed to get ride');
      }
    } catch (e) {
      throw ApiException('An error occurred while getting the ride: $e');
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
      } else {
        final data = jsonDecode(response.body);
        throw ApiException(data['message'] ?? 'Failed to get user rides');
      }
    } catch (e) {
      throw ApiException('An error occurred while getting user rides: $e');
    }
  }

  Future<void> cancelRide(String rideId) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/rides/$rideId/cancel'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        throw ApiException(data['message'] ?? 'Failed to cancel ride');
      }
    } catch (e) {
      throw ApiException('An error occurred while canceling the ride: $e');
    }
  }
}
