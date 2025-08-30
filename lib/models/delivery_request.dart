class DeliveryRequest {
  final String id;
  final String customerId;
  final String? driverId;
  final String status;
  final String category;
  final String urgencyLevel;
  final String itemDescription;
  final List<String> itemPhotos;
  final String specialInstructions;
  
  // Pickup details
  final DeliveryAddress pickupAddress;
  final String pickupContactName;
  final String pickupContactPhone;
  final DateTime? pickupTime;
  final String pickupInstructions;
  
  // Delivery details
  final DeliveryAddress deliveryAddress;
  final String deliveryContactName;
  final String deliveryContactPhone;
  final DateTime? deliveryTime;
  final String deliveryInstructions;
  final bool requiresSignature;
  final bool requiresId;
  
  // Pricing
  final double estimatedPrice;
  final double? finalPrice;
  final double distance;
  final int estimatedDuration; // in minutes
  
  // Timestamps
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? pickedUpAt;
  final DateTime? deliveredAt;
  final DateTime? cancelledAt;
  
  // Delivery proof
  final String? deliveryPhotoUrl;
  final String? signatureUrl;
  final String? deliveryOtp;
  
  const DeliveryRequest({
    required this.id,
    required this.customerId,
    this.driverId,
    required this.status,
    required this.category,
    required this.urgencyLevel,
    required this.itemDescription,
    required this.itemPhotos,
    required this.specialInstructions,
    required this.pickupAddress,
    required this.pickupContactName,
    required this.pickupContactPhone,
    this.pickupTime,
    required this.pickupInstructions,
    required this.deliveryAddress,
    required this.deliveryContactName,
    required this.deliveryContactPhone,
    this.deliveryTime,
    required this.deliveryInstructions,
    required this.requiresSignature,
    required this.requiresId,
    required this.estimatedPrice,
    this.finalPrice,
    required this.distance,
    required this.estimatedDuration,
    required this.createdAt,
    this.acceptedAt,
    this.pickedUpAt,
    this.deliveredAt,
    this.cancelledAt,
    this.deliveryPhotoUrl,
    this.signatureUrl,
    this.deliveryOtp,
  });
  
  factory DeliveryRequest.fromJson(Map<String, dynamic> json) {
    return DeliveryRequest(
      id: json['id'] as String,
      customerId: json['customer_id'] as String,
      driverId: json['driver_id'] as String?,
      status: json['status'] as String,
      category: json['category'] as String,
      urgencyLevel: json['urgency_level'] as String,
      itemDescription: json['item_description'] as String,
      itemPhotos: List<String>.from(json['item_photos'] ?? []),
      specialInstructions: json['special_instructions'] as String? ?? '',
      pickupAddress: DeliveryAddress.fromJson(json['pickup_address']),
      pickupContactName: json['pickup_contact_name'] as String,
      pickupContactPhone: json['pickup_contact_phone'] as String,
      pickupTime: json['pickup_time'] != null 
          ? DateTime.parse(json['pickup_time']) 
          : null,
      pickupInstructions: json['pickup_instructions'] as String? ?? '',
      deliveryAddress: DeliveryAddress.fromJson(json['delivery_address']),
      deliveryContactName: json['delivery_contact_name'] as String,
      deliveryContactPhone: json['delivery_contact_phone'] as String,
      deliveryTime: json['delivery_time'] != null 
          ? DateTime.parse(json['delivery_time']) 
          : null,
      deliveryInstructions: json['delivery_instructions'] as String? ?? '',
      requiresSignature: json['requires_signature'] as bool? ?? false,
      requiresId: json['requires_id'] as bool? ?? false,
      estimatedPrice: json['estimated_price']?.toDouble() ?? 0.0,
      finalPrice: json['final_price']?.toDouble(),
      distance: json['distance']?.toDouble() ?? 0.0,
      estimatedDuration: json['estimated_duration'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      acceptedAt: json['accepted_at'] != null 
          ? DateTime.parse(json['accepted_at']) 
          : null,
      pickedUpAt: json['picked_up_at'] != null 
          ? DateTime.parse(json['picked_up_at']) 
          : null,
      deliveredAt: json['delivered_at'] != null 
          ? DateTime.parse(json['delivered_at']) 
          : null,
      cancelledAt: json['cancelled_at'] != null 
          ? DateTime.parse(json['cancelled_at']) 
          : null,
      deliveryPhotoUrl: json['delivery_photo_url'] as String?,
      signatureUrl: json['signature_url'] as String?,
      deliveryOtp: json['delivery_otp'] as String?,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'driver_id': driverId,
      'status': status,
      'category': category,
      'urgency_level': urgencyLevel,
      'item_description': itemDescription,
      'item_photos': itemPhotos,
      'special_instructions': specialInstructions,
      'pickup_address': pickupAddress.toJson(),
      'pickup_contact_name': pickupContactName,
      'pickup_contact_phone': pickupContactPhone,
      'pickup_time': pickupTime?.toIso8601String(),
      'pickup_instructions': pickupInstructions,
      'delivery_address': deliveryAddress.toJson(),
      'delivery_contact_name': deliveryContactName,
      'delivery_contact_phone': deliveryContactPhone,
      'delivery_time': deliveryTime?.toIso8601String(),
      'delivery_instructions': deliveryInstructions,
      'requires_signature': requiresSignature,
      'requires_id': requiresId,
      'estimated_price': estimatedPrice,
      'final_price': finalPrice,
      'distance': distance,
      'estimated_duration': estimatedDuration,
      'created_at': createdAt.toIso8601String(),
      'accepted_at': acceptedAt?.toIso8601String(),
      'picked_up_at': pickedUpAt?.toIso8601String(),
      'delivered_at': deliveredAt?.toIso8601String(),
      'cancelled_at': cancelledAt?.toIso8601String(),
      'delivery_photo_url': deliveryPhotoUrl,
      'signature_url': signatureUrl,
      'delivery_otp': deliveryOtp,
    };
  }
  
  DeliveryRequest copyWith({
    String? id,
    String? customerId,
    String? driverId,
    String? status,
    String? category,
    String? urgencyLevel,
    String? itemDescription,
    List<String>? itemPhotos,
    String? specialInstructions,
    DeliveryAddress? pickupAddress,
    String? pickupContactName,
    String? pickupContactPhone,
    DateTime? pickupTime,
    String? pickupInstructions,
    DeliveryAddress? deliveryAddress,
    String? deliveryContactName,
    String? deliveryContactPhone,
    DateTime? deliveryTime,
    String? deliveryInstructions,
    bool? requiresSignature,
    bool? requiresId,
    double? estimatedPrice,
    double? finalPrice,
    double? distance,
    int? estimatedDuration,
    DateTime? createdAt,
    DateTime? acceptedAt,
    DateTime? pickedUpAt,
    DateTime? deliveredAt,
    DateTime? cancelledAt,
    String? deliveryPhotoUrl,
    String? signatureUrl,
    String? deliveryOtp,
  }) {
    return DeliveryRequest(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      driverId: driverId ?? this.driverId,
      status: status ?? this.status,
      category: category ?? this.category,
      urgencyLevel: urgencyLevel ?? this.urgencyLevel,
      itemDescription: itemDescription ?? this.itemDescription,
      itemPhotos: itemPhotos ?? this.itemPhotos,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      pickupContactName: pickupContactName ?? this.pickupContactName,
      pickupContactPhone: pickupContactPhone ?? this.pickupContactPhone,
      pickupTime: pickupTime ?? this.pickupTime,
      pickupInstructions: pickupInstructions ?? this.pickupInstructions,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      deliveryContactName: deliveryContactName ?? this.deliveryContactName,
      deliveryContactPhone: deliveryContactPhone ?? this.deliveryContactPhone,
      deliveryTime: deliveryTime ?? this.deliveryTime,
      deliveryInstructions: deliveryInstructions ?? this.deliveryInstructions,
      requiresSignature: requiresSignature ?? this.requiresSignature,
      requiresId: requiresId ?? this.requiresId,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      finalPrice: finalPrice ?? this.finalPrice,
      distance: distance ?? this.distance,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      createdAt: createdAt ?? this.createdAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      pickedUpAt: pickedUpAt ?? this.pickedUpAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      deliveryPhotoUrl: deliveryPhotoUrl ?? this.deliveryPhotoUrl,
      signatureUrl: signatureUrl ?? this.signatureUrl,
      deliveryOtp: deliveryOtp ?? this.deliveryOtp,
    );
  }
  
  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isPickedUp => status == 'picked_up';
  bool get isInTransit => status == 'in_transit';
  bool get isDelivered => status == 'delivered';
  bool get isCancelled => status == 'cancelled';
  
  @override
  String toString() {
    return 'DeliveryRequest{id: $id, status: $status, category: $category}';
  }
}

class DeliveryAddress {
  final String fullAddress;
  final double latitude;
  final double longitude;
  final String? buildingName;
  final String? floor;
  final String? unit;
  final String? landmark;
  
  const DeliveryAddress({
    required this.fullAddress,
    required this.latitude,
    required this.longitude,
    this.buildingName,
    this.floor,
    this.unit,
    this.landmark,
  });
  
  factory DeliveryAddress.fromJson(Map<String, dynamic> json) {
    return DeliveryAddress(
      fullAddress: json['full_address'] as String,
      latitude: json['latitude']?.toDouble() ?? 0.0,
      longitude: json['longitude']?.toDouble() ?? 0.0,
      buildingName: json['building_name'] as String?,
      floor: json['floor'] as String?,
      unit: json['unit'] as String?,
      landmark: json['landmark'] as String?,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'full_address': fullAddress,
      'latitude': latitude,
      'longitude': longitude,
      'building_name': buildingName,
      'floor': floor,
      'unit': unit,
      'landmark': landmark,
    };
  }
}