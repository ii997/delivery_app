class User {
  final String id;
  final String email;
  final String? fullName;
  final String? phone;
  final String role; // customer, driver, admin
  final String? profileImageUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isActive;
  final bool isVerified;
  
  // Driver specific fields
  final String? licenseNumber;
  final String? vehicleType;
  final String? vehiclePlate;
  final bool? isOnline;
  final double? rating;
  final int? totalDeliveries;
  
  const User({
    required this.id,
    required this.email,
    this.fullName,
    this.phone,
    required this.role,
    this.profileImageUrl,
    this.createdAt,
    this.updatedAt,
    this.isActive = true,
    this.isVerified = false,
    this.licenseNumber,
    this.vehicleType,
    this.vehiclePlate,
    this.isOnline,
    this.rating,
    this.totalDeliveries,
  });
  
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String?,
      phone: json['phone'] as String?,
      role: json['role'] as String,
      profileImageUrl: json['profile_image_url'] as String?,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : null,
      isActive: json['is_active'] as bool? ?? true,
      isVerified: json['is_verified'] as bool? ?? false,
      licenseNumber: json['license_number'] as String?,
      vehicleType: json['vehicle_type'] as String?,
      vehiclePlate: json['vehicle_plate'] as String?,
      isOnline: json['is_online'] as bool?,
      rating: json['rating']?.toDouble(),
      totalDeliveries: json['total_deliveries'] as int?,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'phone': phone,
      'role': role,
      'profile_image_url': profileImageUrl,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_active': isActive,
      'is_verified': isVerified,
      'license_number': licenseNumber,
      'vehicle_type': vehicleType,
      'vehicle_plate': vehiclePlate,
      'is_online': isOnline,
      'rating': rating,
      'total_deliveries': totalDeliveries,
    };
  }
  
  User copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phone,
    String? role,
    String? profileImageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    bool? isVerified,
    String? licenseNumber,
    String? vehicleType,
    String? vehiclePlate,
    bool? isOnline,
    double? rating,
    int? totalDeliveries,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      isVerified: isVerified ?? this.isVerified,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      isOnline: isOnline ?? this.isOnline,
      rating: rating ?? this.rating,
      totalDeliveries: totalDeliveries ?? this.totalDeliveries,
    );
  }
  
  bool get isCustomer => role == 'customer';
  bool get isDriver => role == 'driver';
  bool get isAdmin => role == 'admin';
  
  @override
  String toString() {
    return 'User{id: $id, email: $email, fullName: $fullName, role: $role}';
  }
}