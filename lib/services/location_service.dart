// ignore_for_file: avoid_print, deprecated_member_use

import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import 'api_service.dart';

class LocationService {
  static Stream<Position>? _positionStream;
  static bool _isTracking = false;
  static String? _employeeId;
  static Position? _lastKnownLocation;

  static Position? get lastKnownLocation => _lastKnownLocation;

  static Future<void> startTracking() async {
    if (_isTracking) return;

    final prefs = await SharedPreferences.getInstance();
    _employeeId = prefs.getString(AppConstants.keyEmployeeId);

    if (_employeeId == null) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    _positionStream = Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: AppConstants.locationDistanceFilter,
        timeLimit: Duration(minutes: AppConstants.locationUpdateIntervalMinutes),
      ),
    );

    _isTracking = true;

    _positionStream?.listen((Position position) async {
      _lastKnownLocation = position;
      if (!_isTracking || _employeeId == null) return;

      try {
        await ApiService.updateLocation({
          'employeeId': _employeeId,
          'latitude': position.latitude,
          'longitude': position.longitude,
          'timestamp': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        print('Error updating location: $e');
      }
    });
  }

  static void stopTracking() {
    _isTracking = false;
    _lastKnownLocation = null;
  }

  static Future<Position?> getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high
      );
      _lastKnownLocation = position;
      return position;
    } catch (e) {
      print('Error getting current location: $e');
      return null;
    }
  }
}