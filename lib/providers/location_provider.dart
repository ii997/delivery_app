import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/delivery_request.dart';
import '../constants/app_constants.dart';

class LocationProvider extends ChangeNotifier {
  Position? _currentPosition;
  bool _isLocationEnabled = false;
  bool _hasLocationPermission = false;
  bool _isLoading = false;
  String? _errorMessage;
  GoogleMapController? _mapController;
  bool _isInitialized = false;
  
  // For driver tracking
  bool _isTrackingEnabled = false;
  List<LatLng> _routePoints = [];
  
  // For address search and selection
  DeliveryAddress? _selectedPickupAddress;
  DeliveryAddress? _selectedDeliveryAddress;
  List<DeliveryAddress> _searchResults = [];

  // Getters
  Position? get currentPosition => _currentPosition;
  bool get isLocationEnabled => _isLocationEnabled;
  bool get hasLocationPermission => _hasLocationPermission;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  GoogleMapController? get mapController => _mapController;
  bool get isTrackingEnabled => _isTrackingEnabled;
  List<LatLng> get routePoints => _routePoints;
  DeliveryAddress? get selectedPickupAddress => _selectedPickupAddress;
  DeliveryAddress? get selectedDeliveryAddress => _selectedDeliveryAddress;
  List<DeliveryAddress> get searchResults => _searchResults;
  bool get isInitialized => _isInitialized;

  // Current location as LatLng
  LatLng get currentLatLng {
    if (_currentPosition != null) {
      return LatLng(_currentPosition!.latitude, _currentPosition!.longitude);
    }
    return const LatLng(AppConstants.defaultLatitude, AppConstants.defaultLongitude);
  }

  // Initialize location services
  Future<void> initializeLocation() async {
    if (_isInitialized) return;
    
    // Defer initialization to prevent setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _performInitialization();
    });
  }
  
  // Perform the actual initialization
  Future<void> _performInitialization() async {
    if (_isInitialized) return;
    
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      // Check if location services are enabled
      _isLocationEnabled = await Geolocator.isLocationServiceEnabled();
      if (!_isLocationEnabled) {
        _errorMessage = 'Location services are disabled. Please enable location services.';
        return;
      }

      // Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _errorMessage = 'Location permissions are denied.';
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _errorMessage = 'Location permissions are permanently denied. Please enable them in settings.';
        return;
      }

      _hasLocationPermission = true;
      _isInitialized = true;
      await getCurrentLocation();
      
    } catch (e) {
      _errorMessage = 'Failed to initialize location services: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get current location
  Future<void> getCurrentLocation() async {
    try {
      _isLoading = true;
      // Use addPostFrameCallback if not yet initialized to prevent setState during build
      if (!_isInitialized) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notifyListeners();
        });
      } else {
        notifyListeners();
      }

      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      
    } catch (e) {
      _errorMessage = 'Failed to get current location: $e';
    } finally {
      _isLoading = false;
      // Use addPostFrameCallback if not yet initialized to prevent setState during build
      if (!_isInitialized) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notifyListeners();
        });
      } else {
        notifyListeners();
      }
    }
  }

  // Start location tracking (for drivers)
  Future<void> startLocationTracking() async {
    if (!_hasLocationPermission) {
      await initializeLocation();
      if (!_hasLocationPermission) return;
    }

    try {
      _isTrackingEnabled = true;
      _routePoints.clear();
      notifyListeners();

      // Listen to position changes
      Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10, // Update every 10 meters
        ),
      ).listen(
        (Position position) {
          _currentPosition = position;
          _routePoints.add(LatLng(position.latitude, position.longitude));
          
          // Limit route points to prevent memory issues
          if (_routePoints.length > 1000) {
            _routePoints.removeRange(0, 500);
          }
          
          notifyListeners();
        },
        onError: (error) {
          _errorMessage = 'Location tracking error: $error';
          notifyListeners();
        },
      );
    } catch (e) {
      _errorMessage = 'Failed to start location tracking: $e';
      _isTrackingEnabled = false;
      notifyListeners();
    }
  }

  // Stop location tracking
  void stopLocationTracking() {
    _isTrackingEnabled = false;
    _routePoints.clear();
    notifyListeners();
  }

  // Set map controller
  void setMapController(GoogleMapController controller) {
    _mapController = controller;
    notifyListeners();
  }

  // Move camera to location
  Future<void> moveCameraToLocation(LatLng location, {double zoom = 15.0}) async {
    if (_mapController != null) {
      await _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: location,
            zoom: zoom,
          ),
        ),
      );
    }
  }

  // Move camera to current location
  Future<void> moveCameraToCurrentLocation() async {
    if (_currentPosition != null) {
      await moveCameraToLocation(currentLatLng);
    } else {
      await getCurrentLocation();
      if (_currentPosition != null) {
        await moveCameraToLocation(currentLatLng);
      }
    }
  }

  // Calculate distance between two points
  double calculateDistance(LatLng from, LatLng to) {
    return Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    ) / 1000; // Convert to kilometers
  }

  // Calculate distance from current location to destination
  double? calculateDistanceFromCurrent(LatLng destination) {
    if (_currentPosition == null) return null;
    
    return calculateDistance(currentLatLng, destination);
  }

  // Set selected pickup address
  void setSelectedPickupAddress(DeliveryAddress address) {
    _selectedPickupAddress = address;
    notifyListeners();
  }

  // Set selected delivery address
  void setSelectedDeliveryAddress(DeliveryAddress address) {
    _selectedDeliveryAddress = address;
    notifyListeners();
  }

  // Mock address search (TODO: Implement with Google Places API)
  Future<void> searchAddresses(String query) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Simulate API delay
      await Future.delayed(const Duration(milliseconds: 500));

      // Mock search results - replace with actual Google Places API
      _searchResults = [
        DeliveryAddress(
          fullAddress: '$query - Sample Address 1',
          latitude: AppConstants.defaultLatitude + 0.001,
          longitude: AppConstants.defaultLongitude + 0.001,
          landmark: 'Near Mall',
        ),
        DeliveryAddress(
          fullAddress: '$query - Sample Address 2',
          latitude: AppConstants.defaultLatitude + 0.002,
          longitude: AppConstants.defaultLongitude + 0.002,
          landmark: 'Near School',
        ),
        DeliveryAddress(
          fullAddress: '$query - Sample Address 3',
          latitude: AppConstants.defaultLatitude + 0.003,
          longitude: AppConstants.defaultLongitude + 0.003,
          landmark: 'Near Hospital',
        ),
      ];

    } catch (e) {
      _errorMessage = 'Failed to search addresses: $e';
      _searchResults.clear();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create address from coordinates (reverse geocoding)
  Future<DeliveryAddress?> getAddressFromCoordinates(LatLng coordinates) async {
    try {
      _isLoading = true;
      notifyListeners();

      // TODO: Implement reverse geocoding with Google Places API
      // For now, return a mock address
      await Future.delayed(const Duration(milliseconds: 300));

      return DeliveryAddress(
        fullAddress: 'Address at ${coordinates.latitude.toStringAsFixed(4)}, ${coordinates.longitude.toStringAsFixed(4)}',
        latitude: coordinates.latitude,
        longitude: coordinates.longitude,
        landmark: 'Selected location',
      );

    } catch (e) {
      _errorMessage = 'Failed to get address from coordinates: $e';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Estimate travel time (mock implementation)
  int estimateTravelTime(LatLng from, LatLng to) {
    final distance = calculateDistance(from, to);
    // Assume average speed of 30 km/h in city traffic
    final timeInHours = distance / 30;
    return (timeInHours * 60).round(); // Return minutes
  }

  // Get directions between two points (mock implementation)
  Future<List<LatLng>> getDirections(LatLng from, LatLng to) async {
    try {
      _isLoading = true;
      notifyListeners();

      // TODO: Implement with Google Directions API
      // For now, return a simple straight line
      await Future.delayed(const Duration(milliseconds: 500));

      return [from, to];

    } catch (e) {
      _errorMessage = 'Failed to get directions: $e';
      return [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear search results
  void clearSearchResults() {
    _searchResults.clear();
    notifyListeners();
  }

  // Clear selected addresses
  void clearSelectedAddresses() {
    _selectedPickupAddress = null;
    _selectedDeliveryAddress = null;
    notifyListeners();
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Clear all data
  void clearData() {
    _currentPosition = null;
    _isLocationEnabled = false;
    _hasLocationPermission = false;
    _isTrackingEnabled = false;
    _isInitialized = false;
    _routePoints.clear();
    _selectedPickupAddress = null;
    _selectedDeliveryAddress = null;
    _searchResults.clear();
    _errorMessage = null;
    notifyListeners();
  }
}