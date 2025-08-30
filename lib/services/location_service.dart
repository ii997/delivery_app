import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../constants/app_constants.dart';

class LocationService {
  static Position? _currentPosition;
  static bool _serviceEnabled = false;
  static LocationPermission? _permission;

  // Getters
  static Position? get currentPosition => _currentPosition;
  static bool get serviceEnabled => _serviceEnabled;
  static LocationPermission? get permission => _permission;
  static LatLng get currentLatLng {
    if (_currentPosition != null) {
      return LatLng(_currentPosition!.latitude, _currentPosition!.longitude);
    }
    return const LatLng(AppConstants.defaultLatitude, AppConstants.defaultLongitude);
  }

  /// Initialize location services and check permissions
  static Future<bool> initialize() async {
    try {
      // Check if location services are enabled
      _serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!_serviceEnabled) {
        throw LocationServiceException('Location services are disabled. Please enable location services in your device settings.');
      }

      // Check location permissions
      _permission = await Geolocator.checkPermission();
      if (_permission == LocationPermission.denied) {
        _permission = await Geolocator.requestPermission();
        if (_permission == LocationPermission.denied) {
          throw LocationServiceException('Location permissions are denied. Please enable location permissions for this app.');
        }
      }

      if (_permission == LocationPermission.deniedForever) {
        throw LocationServiceException('Location permissions are permanently denied. Please enable location permissions in your device settings.');
      }

      return true;
    } catch (e) {
      if (e is LocationServiceException) {
        rethrow;
      }
      throw LocationServiceException('Failed to initialize location services: $e');
    }
  }

  /// Get current position with error handling
  static Future<Position> getCurrentPosition({
    LocationAccuracy accuracy = LocationAccuracy.high,
    Duration? timeLimit,
  }) async {
    try {
      // Ensure location services are initialized
      await initialize();

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: accuracy,
        timeLimit: timeLimit ?? const Duration(seconds: 15),
      );

      _currentPosition = position;
      return position;
    } catch (e) {
      if (e is LocationServiceException) {
        rethrow;
      }
      throw LocationServiceException('Failed to get current location: $e');
    }
  }

  /// Get position stream for real-time tracking
  static Stream<Position> getPositionStream({
    LocationAccuracy accuracy = LocationAccuracy.high,
    int distanceFilter = 10,
    Duration interval = const Duration(seconds: 5),
  }) {
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );

    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }

  /// Calculate distance between two points in kilometers
  static double calculateDistance(LatLng from, LatLng to) {
    return Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    ) / 1000; // Convert meters to kilometers
  }

  /// Calculate bearing between two points
  static double calculateBearing(LatLng from, LatLng to) {
    return Geolocator.bearingBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
  }

  /// Check if location is within a certain radius (in meters)
  static bool isWithinRadius(LatLng center, LatLng target, double radiusInMeters) {
    final distance = Geolocator.distanceBetween(
      center.latitude,
      center.longitude,
      target.latitude,
      target.longitude,
    );
    return distance <= radiusInMeters;
  }

  /// Get last known position (cached)
  static Future<Position?> getLastKnownPosition() async {
    try {
      return await Geolocator.getLastKnownPosition();
    } catch (e) {
      return null;
    }
  }

  /// Open location settings
  static Future<bool> openLocationSettings() async {
    return await Geolocator.openLocationSettings();
  }

  /// Open app settings
  static Future<bool> openAppSettings() async {
    return await Geolocator.openAppSettings();
  }

  /// Check if location permissions are granted
  static Future<bool> hasLocationPermission() async {
    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.always || 
           permission == LocationPermission.whileInUse;
  }

  /// Request location permission
  static Future<LocationPermission> requestLocationPermission() async {
    return await Geolocator.requestPermission();
  }

  /// Get location accuracy description
  static String getAccuracyDescription(LocationAccuracy accuracy) {
    switch (accuracy) {
      case LocationAccuracy.lowest:
        return 'Lowest (~500m)';
      case LocationAccuracy.low:
        return 'Low (~500m)';
      case LocationAccuracy.medium:
        return 'Medium (~100-500m)';
      case LocationAccuracy.high:
        return 'High (~0-100m)';
      case LocationAccuracy.best:
        return 'Best (~0-100m)';
      case LocationAccuracy.bestForNavigation:
        return 'Best for Navigation (~0-100m)';
      default:
        return 'Unknown';
    }
  }

  /// Get permission status description
  static String getPermissionDescription(LocationPermission permission) {
    switch (permission) {
      case LocationPermission.denied:
        return 'Permission denied';
      case LocationPermission.deniedForever:
        return 'Permission permanently denied';
      case LocationPermission.whileInUse:
        return 'Permission granted while in use';
      case LocationPermission.always:
        return 'Permission always granted';
      case LocationPermission.unableToDetermine:
        return 'Unable to determine permission';
      default:
        return 'Unknown permission status';
    }
  }

  /// Validate coordinates
  static bool isValidCoordinate(double latitude, double longitude) {
    return latitude >= -90 && 
           latitude <= 90 && 
           longitude >= -180 && 
           longitude <= 180;
  }

  /// Format coordinates for display
  static String formatCoordinates(LatLng coordinates, {int precision = 6}) {
    return '${coordinates.latitude.toStringAsFixed(precision)}, ${coordinates.longitude.toStringAsFixed(precision)}';
  }

  /// Convert LatLng to readable address format (mock implementation)
  static String coordinatesToAddress(LatLng coordinates) {
    // This is a mock implementation. In real app, use geocoding service
    return 'Lat: ${coordinates.latitude.toStringAsFixed(4)}, Lng: ${coordinates.longitude.toStringAsFixed(4)}';
  }

  /// Estimate travel time between two points (mock implementation)
  static Duration estimateTravelTime(LatLng from, LatLng to, {double averageSpeedKmh = 30.0}) {
    final distance = calculateDistance(from, to);
    final timeInHours = distance / averageSpeedKmh;
    return Duration(minutes: (timeInHours * 60).round());
  }

  /// Check if device is moving based on position updates
  static bool isMoving(Position currentPosition, Position previousPosition, {double thresholdMeters = 5.0}) {
    final distance = Geolocator.distanceBetween(
      previousPosition.latitude,
      previousPosition.longitude,
      currentPosition.latitude,
      currentPosition.longitude,
    );
    return distance > thresholdMeters;
  }

  /// Get current speed in km/h
  static double getCurrentSpeedKmh(Position position) {
    if (position.speed < 0) return 0.0;
    return position.speed * 3.6; // Convert m/s to km/h
  }

  /// Clear cached position
  static void clearCache() {
    _currentPosition = null;
  }
}

/// Custom exception for location service errors
class LocationServiceException implements Exception {
  final String message;
  
  const LocationServiceException(this.message);
  
  @override
  String toString() => 'LocationServiceException: $message';
}

/// Location accuracy levels for different use cases
enum DeliveryLocationAccuracy {
  low,      // For general area detection
  medium,   // For delivery zone detection
  high,     // For precise pickup/delivery
  navigation, // For turn-by-turn navigation
}

/// Convert delivery accuracy to geolocator accuracy
extension DeliveryLocationAccuracyExtension on DeliveryLocationAccuracy {
  LocationAccuracy get geolocatorAccuracy {
    switch (this) {
      case DeliveryLocationAccuracy.low:
        return LocationAccuracy.low;
      case DeliveryLocationAccuracy.medium:
        return LocationAccuracy.medium;
      case DeliveryLocationAccuracy.high:
        return LocationAccuracy.high;
      case DeliveryLocationAccuracy.navigation:
        return LocationAccuracy.bestForNavigation;
    }
  }
}