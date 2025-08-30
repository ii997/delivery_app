import 'package:flutter/foundation.dart';
import '../models/delivery_request.dart';
import '../models/user.dart';
import '../services/supabase_service.dart';
import '../constants/app_constants.dart';

class DeliveryProvider extends ChangeNotifier {
  List<DeliveryRequest> _deliveryRequests = [];
  List<DeliveryRequest> _customerOrders = [];
  List<DeliveryRequest> _driverDeliveries = [];
  DeliveryRequest? _currentDelivery;
  DeliveryRequest? _draftRequest;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<DeliveryRequest> get deliveryRequests => _deliveryRequests;
  List<DeliveryRequest> get customerOrders => _customerOrders;
  List<DeliveryRequest> get driverDeliveries => _driverDeliveries;
  DeliveryRequest? get currentDelivery => _currentDelivery;
  DeliveryRequest? get draftRequest => _draftRequest;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Get available deliveries for drivers
  List<DeliveryRequest> get availableDeliveries => 
      _deliveryRequests.where((request) => request.status == AppConstants.statusPending).toList();

  // Get active delivery for customer/driver
  DeliveryRequest? get activeDelivery {
    if (_currentDelivery != null) return _currentDelivery;
    
    return _deliveryRequests.firstWhere(
      (request) => [
        AppConstants.statusAccepted,
        AppConstants.statusPickedUp,
        AppConstants.statusInTransit,
      ].contains(request.status),
      orElse: () => null as DeliveryRequest,
    );
  }

  // Set draft request (for multi-step creation)
  void setDraftRequest(DeliveryRequest request) {
    _draftRequest = request;
    notifyListeners();
  }

  // Update draft request
  void updateDraftRequest(DeliveryRequest request) {
    _draftRequest = request;
    notifyListeners();
  }

  // Clear draft request
  void clearDraftRequest() {
    _draftRequest = null;
    notifyListeners();
  }

  // Create new delivery request
  Future<bool> createDeliveryRequest(DeliveryRequest request) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final response = await SupabaseService.client
          .from('delivery_requests')
          .insert(request.toJson())
          .select()
          .single();

      final newRequest = DeliveryRequest.fromJson(response);
      _deliveryRequests.add(newRequest);
      _customerOrders.add(newRequest);
      
      return true;
    } catch (e) {
      _errorMessage = 'Failed to create delivery request: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch delivery requests (for customers)
  Future<void> fetchCustomerOrders(String customerId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final response = await SupabaseService.client
          .from('delivery_requests')
          .select()
          .eq('customer_id', customerId)
          .order('created_at', ascending: false);

      _customerOrders = response.map<DeliveryRequest>((json) => 
          DeliveryRequest.fromJson(json)).toList();
      
    } catch (e) {
      _errorMessage = 'Failed to fetch orders: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch available deliveries (for drivers)
  Future<void> fetchAvailableDeliveries() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final response = await SupabaseService.client
          .from('delivery_requests')
          .select()
          .eq('status', AppConstants.statusPending)
          .order('created_at', ascending: false);

      _deliveryRequests = response.map<DeliveryRequest>((json) => 
          DeliveryRequest.fromJson(json)).toList();
      
    } catch (e) {
      _errorMessage = 'Failed to fetch available deliveries: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch driver deliveries
  Future<void> fetchDriverDeliveries(String driverId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final response = await SupabaseService.client
          .from('delivery_requests')
          .select()
          .eq('driver_id', driverId)
          .order('created_at', ascending: false);

      _driverDeliveries = response.map<DeliveryRequest>((json) => 
          DeliveryRequest.fromJson(json)).toList();
      
    } catch (e) {
      _errorMessage = 'Failed to fetch driver deliveries: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Accept delivery request (driver)
  Future<bool> acceptDeliveryRequest(String requestId, String driverId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await SupabaseService.client
          .from('delivery_requests')
          .update({
            'driver_id': driverId,
            'status': AppConstants.statusAccepted,
            'accepted_at': DateTime.now().toIso8601String(),
          })
          .eq('id', requestId);

      // Update local state
      final requestIndex = _deliveryRequests.indexWhere((r) => r.id == requestId);
      if (requestIndex != -1) {
        _deliveryRequests[requestIndex] = _deliveryRequests[requestIndex].copyWith(
          driverId: driverId,
          status: AppConstants.statusAccepted,
          acceptedAt: DateTime.now(),
        );
        _currentDelivery = _deliveryRequests[requestIndex];
      }

      return true;
    } catch (e) {
      _errorMessage = 'Failed to accept delivery: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update delivery status
  Future<bool> updateDeliveryStatus(String requestId, String newStatus, {
    DateTime? pickedUpAt,
    DateTime? deliveredAt,
    String? deliveryPhotoUrl,
    String? signatureUrl,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final updateData = <String, dynamic>{
        'status': newStatus,
      };

      if (pickedUpAt != null) {
        updateData['picked_up_at'] = pickedUpAt.toIso8601String();
      }
      if (deliveredAt != null) {
        updateData['delivered_at'] = deliveredAt.toIso8601String();
      }
      if (deliveryPhotoUrl != null) {
        updateData['delivery_photo_url'] = deliveryPhotoUrl;
      }
      if (signatureUrl != null) {
        updateData['signature_url'] = signatureUrl;
      }

      await SupabaseService.client
          .from('delivery_requests')
          .update(updateData)
          .eq('id', requestId);

      // Update local state
      _updateLocalDeliveryStatus(requestId, newStatus, updateData);

      return true;
    } catch (e) {
      _errorMessage = 'Failed to update delivery status: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cancel delivery request
  Future<bool> cancelDeliveryRequest(String requestId, String reason) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await SupabaseService.client
          .from('delivery_requests')
          .update({
            'status': AppConstants.statusCancelled,
            'cancelled_at': DateTime.now().toIso8601String(),
            'cancellation_reason': reason,
          })
          .eq('id', requestId);

      // Update local state
      _updateLocalDeliveryStatus(requestId, AppConstants.statusCancelled, {
        'cancelled_at': DateTime.now().toIso8601String(),
      });

      return true;
    } catch (e) {
      _errorMessage = 'Failed to cancel delivery: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Calculate delivery price
  double calculateDeliveryPrice({
    required double distance,
    required String urgencyLevel,
    required String category,
  }) {
    double basePrice = AppConstants.baseFare;
    double distancePrice = distance * AppConstants.pricePerKm;
    
    // Apply urgency multiplier
    double urgencyMultiplier = 1.0;
    switch (urgencyLevel) {
      case AppConstants.urgencyExpress:
        urgencyMultiplier = AppConstants.urgencyMultiplierExpress;
        break;
      case AppConstants.urgencyRush:
        urgencyMultiplier = AppConstants.urgencyMultiplierRush;
        break;
    }

    // Apply category-specific pricing if needed
    double categoryMultiplier = 1.0;
    switch (category) {
      case AppConstants.categoryMedication:
        categoryMultiplier = 1.2; // 20% premium for medication
        break;
      case AppConstants.categoryFood:
        categoryMultiplier = 1.1; // 10% premium for food
        break;
    }

    return (basePrice + distancePrice) * urgencyMultiplier * categoryMultiplier;
  }

  // Helper method to update local delivery status
  void _updateLocalDeliveryStatus(String requestId, String newStatus, Map<String, dynamic> updateData) {
    // Update in all relevant lists
    for (var list in [_deliveryRequests, _customerOrders, _driverDeliveries]) {
      final index = list.indexWhere((r) => r.id == requestId);
      if (index != -1) {
        list[index] = list[index].copyWith(
          status: newStatus,
          pickedUpAt: updateData['picked_up_at'] != null 
              ? DateTime.parse(updateData['picked_up_at']) 
              : list[index].pickedUpAt,
          deliveredAt: updateData['delivered_at'] != null 
              ? DateTime.parse(updateData['delivered_at']) 
              : list[index].deliveredAt,
          cancelledAt: updateData['cancelled_at'] != null 
              ? DateTime.parse(updateData['cancelled_at']) 
              : list[index].cancelledAt,
          deliveryPhotoUrl: updateData['delivery_photo_url'] ?? list[index].deliveryPhotoUrl,
          signatureUrl: updateData['signature_url'] ?? list[index].signatureUrl,
        );
      }
    }

    // Update current delivery if it matches
    if (_currentDelivery?.id == requestId) {
      _currentDelivery = _currentDelivery!.copyWith(status: newStatus);
      if (newStatus == AppConstants.statusDelivered || newStatus == AppConstants.statusCancelled) {
        _currentDelivery = null;
      }
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Clear all data (for logout)
  void clearData() {
    _deliveryRequests.clear();
    _customerOrders.clear();
    _driverDeliveries.clear();
    _currentDelivery = null;
    _errorMessage = null;
    notifyListeners();
  }
}