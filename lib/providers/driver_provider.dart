import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../models/delivery_request.dart';
import '../services/supabase_service.dart';
import '../services/location_service.dart';

enum DriverStatus {
  offline,
  online,
  busy,
  onBreak,
}

enum DriverShiftStatus {
  notStarted,
  active,
  paused,
  ended,
}

class DriverProvider extends ChangeNotifier {
  DriverStatus _status = DriverStatus.offline;
  DriverShiftStatus _shiftStatus = DriverShiftStatus.notStarted;
  Position? _currentPosition;
  bool _isLocationTracking = false;
  List<DeliveryRequest> _availableDeliveries = [];
  DeliveryRequest? _activeDelivery;
  List<DeliveryRequest> _completedDeliveries = [];
  
  // Earnings tracking
  double _todayEarnings = 0.0;
  double _weekEarnings = 0.0;
  double _monthEarnings = 0.0;
  int _totalDeliveries = 0;
  double _averageRating = 0.0;
  
  // Shift tracking
  DateTime? _shiftStartTime;
  Duration _shiftDuration = Duration.zero;
  
  bool _isLoading = false;
  String? _error;

  // Getters
  DriverStatus get status => _status;
  DriverShiftStatus get shiftStatus => _shiftStatus;
  Position? get currentPosition => _currentPosition;
  bool get isLocationTracking => _isLocationTracking;
  List<DeliveryRequest> get availableDeliveries => _availableDeliveries;
  DeliveryRequest? get activeDelivery => _activeDelivery;
  List<DeliveryRequest> get completedDeliveries => _completedDeliveries;
  
  double get todayEarnings => _todayEarnings;
  double get weekEarnings => _weekEarnings;
  double get monthEarnings => _monthEarnings;
  int get totalDeliveries => _totalDeliveries;
  double get averageRating => _averageRating;
  
  DateTime? get shiftStartTime => _shiftStartTime;
  Duration get shiftDuration => _shiftDuration;
  
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  bool get isOnline => _status == DriverStatus.online;
  bool get isBusy => _status == DriverStatus.busy;
  bool get isOnBreak => _status == DriverStatus.onBreak;
  bool get isOffline => _status == DriverStatus.offline;
  
  bool get isShiftActive => _shiftStatus == DriverShiftStatus.active;
  bool get hasActiveDelivery => _activeDelivery != null;

  /// Toggle driver online/offline status
  Future<void> toggleOnlineStatus() async {
    try {
      _setLoading(true);
      
      if (_status == DriverStatus.offline) {
        await _goOnline();
      } else {
        await _goOffline();
      }
    } catch (e) {
      _setError('Failed to toggle status: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Start driver shift
  Future<void> startShift() async {
    try {
      _setLoading(true);
      
      if (_shiftStatus != DriverShiftStatus.notStarted) {
        throw Exception('Shift already started');
      }
      
      // Start location tracking
      await _startLocationTracking();
      
      _shiftStartTime = DateTime.now();
      _shiftStatus = DriverShiftStatus.active;
      _status = DriverStatus.online;
      
      // Reset daily earnings at start of new shift
      final now = DateTime.now();
      final lastShift = await _getLastShiftDate();
      if (lastShift == null || !_isSameDay(now, lastShift)) {
        _todayEarnings = 0.0;
      }
      
      await _saveShiftStatus();
      notifyListeners();
    } catch (e) {
      _setError('Failed to start shift: $e');
      _setLoading(false);
    } finally {
      _setLoading(false);
    }
  }

  /// End driver shift
  Future<void> endShift() async {
    try {
      _setLoading(true);
      
      if (hasActiveDelivery) {
        throw Exception('Cannot end shift with active delivery');
      }
      
      _shiftStatus = DriverShiftStatus.ended;
      _status = DriverStatus.offline;
      
      // Stop location tracking
      await _stopLocationTracking();
      
      // Calculate shift duration
      if (_shiftStartTime != null) {
        _shiftDuration = DateTime.now().difference(_shiftStartTime!);
      }
      
      await _saveShiftStatus();
      notifyListeners();
    } catch (e) {
      _setError('Failed to end shift: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Pause/Resume shift
  Future<void> toggleShiftPause() async {
    try {
      _setLoading(true);
      
      if (_shiftStatus == DriverShiftStatus.active) {
        _shiftStatus = DriverShiftStatus.paused;
        _status = DriverStatus.onBreak;
      } else if (_shiftStatus == DriverShiftStatus.paused) {
        _shiftStatus = DriverShiftStatus.active;
        _status = DriverStatus.online;
      }
      
      await _saveShiftStatus();
      notifyListeners();
    } catch (e) {
      _setError('Failed to toggle shift pause: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Load available delivery requests
  Future<void> loadAvailableDeliveries() async {
    try {
      _setLoading(true);
      
      // In a real app, this would fetch from Supabase
      // final deliveries = await SupabaseService.getAvailableDeliveries(_currentPosition);
      
      // Mock data for development
      _availableDeliveries = _getMockAvailableDeliveries();
      
      notifyListeners();
    } catch (e) {
      _setError('Failed to load deliveries: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Accept a delivery request
  Future<void> acceptDelivery(DeliveryRequest delivery) async {
    try {
      _setLoading(true);
      
      if (_status != DriverStatus.online) {
        throw Exception('Must be online to accept deliveries');
      }
      
      _activeDelivery = delivery;
      _status = DriverStatus.busy;
      
      // Remove from available list
      _availableDeliveries.removeWhere((d) => d.id == delivery.id);
      
      // In a real app, update Supabase
      // await SupabaseService.acceptDelivery(delivery.id, _currentDriverId);
      
      notifyListeners();
    } catch (e) {
      _setError('Failed to accept delivery: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Complete active delivery
  Future<void> completeDelivery({
    required String completionNotes,
    String? customerSignature,
    String? deliveryPhoto,
  }) async {
    try {
      _setLoading(true);
      
      if (_activeDelivery == null) {
        throw Exception('No active delivery to complete');
      }
      
      final completedDelivery = _activeDelivery!.copyWith(
        status: 'delivered',
      );
      
      _completedDeliveries.add(completedDelivery);
      
      // Calculate earnings
      final deliveryEarnings = _calculateDeliveryEarnings(completedDelivery);
      _todayEarnings += deliveryEarnings;
      _weekEarnings += deliveryEarnings;
      _monthEarnings += deliveryEarnings;
      _totalDeliveries++;
      
      _activeDelivery = null;
      _status = DriverStatus.online;
      
      // In a real app, update Supabase
      // await SupabaseService.completeDelivery(completedDelivery);
      
      notifyListeners();
    } catch (e) {
      _setError('Failed to complete delivery: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Load driver statistics
  Future<void> loadDriverStats() async {
    try {
      // In a real app, fetch from Supabase
      // final stats = await SupabaseService.getDriverStats(_currentDriverId);
      
      // Mock data for development
      _todayEarnings = 1250.50;
      _weekEarnings = 8750.25;
      _monthEarnings = 35000.75;
      _totalDeliveries = 142;
      _averageRating = 4.7;
      
      notifyListeners();
    } catch (e) {
      _setError('Failed to load stats: $e');
    }
  }

  // Private methods
  Future<void> _goOnline() async {
    // Start location tracking
    await _startLocationTracking();
    
    _status = DriverStatus.online;
    
    // Load available deliveries
    await loadAvailableDeliveries();
    
    notifyListeners();
  }

  Future<void> _goOffline() async {
    if (hasActiveDelivery) {
      throw Exception('Cannot go offline with active delivery');
    }
    
    _status = DriverStatus.offline;
    
    // Stop location tracking
    await _stopLocationTracking();
    
    // Clear available deliveries
    _availableDeliveries.clear();
    
    notifyListeners();
  }

  Future<void> _startLocationTracking() async {
    if (_isLocationTracking) return;
    
    try {
      // Get current position
      _currentPosition = await LocationService.getCurrentPosition();
      _isLocationTracking = true;
      
      // In a real app, start periodic location updates
      // Timer.periodic(Duration(seconds: 30), _updateLocation);
    } catch (e) {
      throw Exception('Failed to start location tracking: $e');
    }
  }

  Future<void> _stopLocationTracking() async {
    _isLocationTracking = false;
    // In a real app, stop location updates timer
  }

  double _calculateDeliveryEarnings(DeliveryRequest delivery) {
    // Base delivery fee
    double earnings = 80.0;
    
    // Distance bonus
    final distance = delivery.distance ?? 0.0;
    earnings += distance * 5.0; // ₱5 per km
    
    // Time bonus for quick deliveries - simplified for now
    // In a real app, track actual pickup and delivery times
    earnings += 50.0; // Default quick delivery bonus
    
    // Urgency multiplier
    if (delivery.urgencyLevel == 'express') {
      earnings *= 1.2;
    } else if (delivery.urgencyLevel == 'rush') {
      earnings *= 1.5;
    }
    
    return earnings;
  }

  List<DeliveryRequest> _getMockAvailableDeliveries() {
    return [
      DeliveryRequest(
        id: 'DEL001',
        customerId: 'CUST001',
        pickupAddress: DeliveryAddress(
          fullAddress: 'SM Mall of Asia, Pasay City',
          latitude: 14.5352,
          longitude: 120.9856,
        ),
        deliveryAddress: DeliveryAddress(
          fullAddress: 'BGC Central Plaza, Taguig City',
          latitude: 14.5547,
          longitude: 121.0244,
        ),
        itemDescription: 'Jollibee Family Meal',
        itemPhotos: [],
        category: 'food',
        urgencyLevel: 'standard',
        estimatedPrice: 150.0,
        distance: 12.5,
        status: 'pending',
        specialInstructions: 'Handle with care',
        pickupContactName: 'Store Manager',
        pickupContactPhone: '+639123456789',
        pickupInstructions: 'Ask for delivery counter',
        deliveryContactName: 'John Doe',
        deliveryContactPhone: '+639987654321',
        deliveryInstructions: 'Ring doorbell twice',
        requiresSignature: false,
        requiresId: false,
        estimatedDuration: 30,
        createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
      DeliveryRequest(
        id: 'DEL002',
        customerId: 'CUST002',
        pickupAddress: DeliveryAddress(
          fullAddress: 'Ayala Museum, Makati City',
          latitude: 14.5564,
          longitude: 121.0222,
        ),
        deliveryAddress: DeliveryAddress(
          fullAddress: 'University of the Philippines Diliman',
          latitude: 14.6537,
          longitude: 121.0692,
        ),
        itemDescription: 'Important Documents',
        itemPhotos: [],
        category: 'documents',
        urgencyLevel: 'express',
        estimatedPrice: 200.0,
        distance: 8.2,
        status: 'pending',
        specialInstructions: 'Keep documents dry and secure',
        pickupContactName: 'Reception Desk',
        pickupContactPhone: '+632555123456',
        pickupInstructions: 'Present ID at front desk',
        deliveryContactName: 'Maria Santos',
        deliveryContactPhone: '+639888777666',
        deliveryInstructions: 'Deliver to Room 301',
        requiresSignature: true,
        requiresId: true,
        estimatedDuration: 25,
        createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
      DeliveryRequest(
        id: 'DEL003',
        customerId: 'CUST003',
        pickupAddress: DeliveryAddress(
          fullAddress: 'Robinsons Galleria, Quezon City',
          latitude: 14.6289,
          longitude: 121.0554,
        ),
        deliveryAddress: DeliveryAddress(
          fullAddress: 'Ortigas Center, Pasig City',
          latitude: 14.5866,
          longitude: 121.0614,
        ),
        itemDescription: 'Electronics Package (Laptop)',
        itemPhotos: [],
        category: 'packages',
        urgencyLevel: 'rush',
        estimatedPrice: 350.0,
        distance: 6.8,
        status: 'pending',
        specialInstructions: 'Fragile - Handle with extreme care',
        pickupContactName: 'Electronics Store',
        pickupContactPhone: '+632444555666',
        pickupInstructions: 'Get receipt from cashier',
        deliveryContactName: 'Carlos Rivera',
        deliveryContactPhone: '+639777888999',
        deliveryInstructions: 'Call upon arrival',
        requiresSignature: true,
        requiresId: false,
        estimatedDuration: 20,
        createdAt: DateTime.now().subtract(const Duration(minutes: 3)),
      ),
      DeliveryRequest(
        id: 'DEL004',
        customerId: 'CUST004',
        pickupAddress: DeliveryAddress(
          fullAddress: 'S&R Membership Shopping, Fort Bonifacio',
          latitude: 14.5547,
          longitude: 121.0489,
        ),
        deliveryAddress: DeliveryAddress(
          fullAddress: 'Alabang Town Center, Muntinlupa',
          latitude: 14.4198,
          longitude: 121.0317,
        ),
        itemDescription: 'Grocery Items (Bulk)',
        itemPhotos: [],
        category: 'groceries',
        urgencyLevel: 'standard',
        estimatedPrice: 180.0,
        distance: 15.2,
        status: 'pending',
        specialInstructions: 'Multiple bags - may need assistance',
        pickupContactName: 'Customer Service',
        pickupContactPhone: '+632333444555',
        pickupInstructions: 'Present order number at customer service',
        deliveryContactName: 'Ana Delgado',
        deliveryContactPhone: '+639666777888',
        deliveryInstructions: 'Apartment 15B, building entrance',
        requiresSignature: false,
        requiresId: false,
        estimatedDuration: 45,
        createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
      ),
      DeliveryRequest(
        id: 'DEL005',
        customerId: 'CUST005',
        pickupAddress: DeliveryAddress(
          fullAddress: 'McDonald\'s EDSA Cubao, Quezon City',
          latitude: 14.6211,
          longitude: 121.0456,
        ),
        deliveryAddress: DeliveryAddress(
          fullAddress: 'Marikina Sports Center, Marikina',
          latitude: 14.6507,
          longitude: 121.1029,
        ),
        itemDescription: 'McDonald\'s Party Package',
        itemPhotos: [],
        category: 'food',
        urgencyLevel: 'express',
        estimatedPrice: 120.0,
        distance: 9.7,
        status: 'pending',
        specialInstructions: 'Keep drinks upright',
        pickupContactName: 'Store Manager',
        pickupContactPhone: '+632111222333',
        pickupInstructions: 'Order #12345 - counter pickup',
        deliveryContactName: 'Birthday Party Organizer',
        deliveryContactPhone: '+639555444333',
        deliveryInstructions: 'Basketball court area',
        requiresSignature: false,
        requiresId: false,
        estimatedDuration: 25,
        createdAt: DateTime.now().subtract(const Duration(minutes: 8)),
      ),
      DeliveryRequest(
        id: 'DEL006',
        customerId: 'CUST006',
        pickupAddress: DeliveryAddress(
          fullAddress: 'BDO Corporate Center, Makati',
          latitude: 14.5547,
          longitude: 121.0244,
        ),
        deliveryAddress: DeliveryAddress(
          fullAddress: 'BPI Building, Ayala Avenue, Makati',
          latitude: 14.5535,
          longitude: 121.0170,
        ),
        itemDescription: 'Confidential Legal Documents',
        itemPhotos: [],
        category: 'documents',
        urgencyLevel: 'rush',
        estimatedPrice: 250.0,
        distance: 2.1,
        status: 'pending',
        specialInstructions: 'Sealed envelope - do not open',
        pickupContactName: 'Legal Department',
        pickupContactPhone: '+632888999000',
        pickupInstructions: 'Security clearance required',
        deliveryContactName: 'Attorney Johnson',
        deliveryContactPhone: '+639444333222',
        deliveryInstructions: '28th floor, receptionist desk',
        requiresSignature: true,
        requiresId: true,
        estimatedDuration: 15,
        createdAt: DateTime.now().subtract(const Duration(minutes: 2)),
      ),
    ];
  }

  Future<DateTime?> _getLastShiftDate() async {
    // In a real app, get from local storage or Supabase
    return null;
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }

  Future<void> _saveShiftStatus() async {
    // In a real app, save to Supabase or local storage
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    if (loading) _error = null;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    _isLoading = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _stopLocationTracking();
    super.dispose();
  }
}