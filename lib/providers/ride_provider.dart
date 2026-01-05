import 'package:flutter/material.dart';
import '../models/ride.dart';
import '../services/api_service.dart';

class RideProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  Ride? _currentRide;
  List<Ride> _rideHistory = [];
  bool _isLoading = false;

  Ride? get currentRide => _currentRide;
  List<Ride> get rideHistory => _rideHistory;
  bool get isLoading => _isLoading;

  Future<bool> requestRide({
    required String userId,
    required String pickupLocation,
    required String dropoffLocation,
    required double pickupLat,
    required double pickupLng,
    required double dropoffLat,
    required double dropoffLng,
  }) async {
    _isLoading = true;
    notifyListeners();

    final ride = await _apiService.createRide(
      userId: userId,
      pickupLocation: pickupLocation,
      dropoffLocation: dropoffLocation,
      pickupLat: pickupLat,
      pickupLng: pickupLng,
      dropoffLat: dropoffLat,
      dropoffLng: dropoffLng,
    );

    if (ride != null) {
      _currentRide = ride;
      _isLoading = false;
      notifyListeners();
      return true;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> loadRideHistory(String userId) async {
    _isLoading = true;
    notifyListeners();

    _rideHistory = await _apiService.getUserRides(userId);
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> refreshCurrentRide() async {
    if (_currentRide == null) return;

    final updatedRide = await _apiService.getRide(_currentRide!.id);
    if (updatedRide != null) {
      _currentRide = updatedRide;
      notifyListeners();
    }
  }

  Future<bool> cancelCurrentRide() async {
    if (_currentRide == null) return false;

    final success = await _apiService.cancelRide(_currentRide!.id);
    if (success) {
      _currentRide = null;
      notifyListeners();
      return true;
    }
    return false;
  }

  void clearCurrentRide() {
    _currentRide = null;
    notifyListeners();
  }
}
