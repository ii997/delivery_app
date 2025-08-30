class AddressModel {
  final String id;
  final String address;
  final double latitude;
  final double longitude;
  final String city;
  final String state;
  final String postalCode;

  const AddressModel({
    required this.id,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.city,
    required this.state,
    required this.postalCode,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] ?? '',
      address: json['address'] ?? '',
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      postalCode: json['postal_code'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'city': city,
      'state': state,
      'postal_code': postalCode,
    };
  }

  @override
  String toString() {
    return 'AddressModel(id: $id, address: $address, city: $city, state: $state)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is AddressModel &&
      other.id == id &&
      other.address == address &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.city == city &&
      other.state == state &&
      other.postalCode == postalCode;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      address.hashCode ^
      latitude.hashCode ^
      longitude.hashCode ^
      city.hashCode ^
      state.hashCode ^
      postalCode.hashCode;
  }

  /// Create a copy of this address model with updated fields
  AddressModel copyWith({
    String? id,
    String? address,
    double? latitude,
    double? longitude,
    String? city,
    String? state,
    String? postalCode,
  }) {
    return AddressModel(
      id: id ?? this.id,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      city: city ?? this.city,
      state: state ?? this.state,
      postalCode: postalCode ?? this.postalCode,
    );
  }
}