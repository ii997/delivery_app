import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/delivery_request.dart';
import '../models/address_model.dart';
import '../constants/app_constants.dart';

class GooglePlacesService {
  // In a real app, this should be stored securely and configured via build variants
  static const String _apiKey = 'YOUR_GOOGLE_PLACES_API_KEY_HERE';
  static const String _baseUrl = 'https://maps.googleapis.com/maps/api';

  /// Search for places using autocomplete
  static Future<List<PlaceResult>> searchPlaces(String query, {
    LatLng? location,
    int radius = 50000, // 50km radius
    String? sessionToken,
  }) async {
    if (query.isEmpty || _apiKey == 'YOUR_GOOGLE_PLACES_API_KEY_HERE') {
      // Return mock results if API key is not configured
      return _getMockResults(query);
    }

    try {
      final url = Uri.parse('$_baseUrl/place/autocomplete/json');
      final params = {
        'input': query,
        'key': _apiKey,
        'sessiontoken': sessionToken ?? _generateSessionToken(),
        'types': 'address',
      };

      if (location != null) {
        params['location'] = '${location.latitude},${location.longitude}';
        params['radius'] = radius.toString();
      }

      final response = await http.get(url.replace(queryParameters: params));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          return (data['predictions'] as List)
              .map((json) => PlaceResult.fromJson(json))
              .toList();
        } else {
          throw PlacesServiceException('Google Places API error: ${data['status']}');
        }
      } else {
        throw PlacesServiceException('HTTP error: ${response.statusCode}');
      }
    } catch (e) {
      if (e is PlacesServiceException) {
        rethrow;
      }
      throw PlacesServiceException('Failed to search places: $e');
    }
  }

  /// Get place details by place ID
  static Future<PlaceDetails> getPlaceDetails(String placeId, {
    String? sessionToken,
  }) async {
    if (_apiKey == 'YOUR_GOOGLE_PLACES_API_KEY_HERE') {
      // Return mock details if API key is not configured
      return _getMockPlaceDetails(placeId);
    }

    try {
      final url = Uri.parse('$_baseUrl/place/details/json');
      final params = {
        'place_id': placeId,
        'key': _apiKey,
        'sessiontoken': sessionToken ?? _generateSessionToken(),
        'fields': 'formatted_address,geometry,name,address_components',
      };

      final response = await http.get(url.replace(queryParameters: params));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          return PlaceDetails.fromJson(data['result']);
        } else {
          throw PlacesServiceException('Google Places API error: ${data['status']}');
        }
      } else {
        throw PlacesServiceException('HTTP error: ${response.statusCode}');
      }
    } catch (e) {
      if (e is PlacesServiceException) {
        rethrow;
      }
      throw PlacesServiceException('Failed to get place details: $e');
    }
  }

  /// Reverse geocode coordinates to address
  static Future<DeliveryAddress> reverseGeocode(LatLng coordinates) async {
    if (_apiKey == 'YOUR_GOOGLE_PLACES_API_KEY_HERE') {
      // Return mock address if API key is not configured
      return DeliveryAddress(
        fullAddress: 'Sample Address at ${coordinates.latitude.toStringAsFixed(4)}, ${coordinates.longitude.toStringAsFixed(4)}',
        latitude: coordinates.latitude,
        longitude: coordinates.longitude,
        landmark: 'Near sample location',
      );
    }

    try {
      final url = Uri.parse('$_baseUrl/geocode/json');
      final params = {
        'latlng': '${coordinates.latitude},${coordinates.longitude}',
        'key': _apiKey,
      };

      final response = await http.get(url.replace(queryParameters: params));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && data['results'].isNotEmpty) {
          final result = data['results'][0];
          return DeliveryAddress(
            fullAddress: result['formatted_address'],
            latitude: coordinates.latitude,
            longitude: coordinates.longitude,
          );
        } else {
          throw PlacesServiceException('No address found for coordinates');
        }
      } else {
        throw PlacesServiceException('HTTP error: ${response.statusCode}');
      }
    } catch (e) {
      if (e is PlacesServiceException) {
        rethrow;
      }
      throw PlacesServiceException('Failed to reverse geocode: $e');
    }
  }

  /// Get address from coordinates (returns AddressModel for compatibility)
  static Future<AddressModel> getAddressFromCoordinates(LatLng coordinates) async {
    try {
      final deliveryAddress = await reverseGeocode(coordinates);
      
      // Convert DeliveryAddress to AddressModel
      return AddressModel(
        id: '${coordinates.latitude}_${coordinates.longitude}',
        address: deliveryAddress.fullAddress,
        latitude: deliveryAddress.latitude,
        longitude: deliveryAddress.longitude,
        city: _extractCityFromAddress(deliveryAddress.fullAddress),
        state: 'Metro Manila', // Default for Philippines
        postalCode: _extractPostalCodeFromAddress(deliveryAddress.fullAddress),
      );
    } catch (e) {
      // Return basic address model on error
      return AddressModel(
        id: '${coordinates.latitude}_${coordinates.longitude}',
        address: 'Location at ${coordinates.latitude.toStringAsFixed(4)}, ${coordinates.longitude.toStringAsFixed(4)}',
        latitude: coordinates.latitude,
        longitude: coordinates.longitude,
        city: 'Unknown',
        state: 'Unknown',
        postalCode: '',
      );
    }
  }

  /// Generate a session token for billing optimization
  static String _generateSessionToken() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  /// Extract city from formatted address
  static String _extractCityFromAddress(String address) {
    // Simple extraction - in production, use proper address parsing
    final parts = address.split(',');
    if (parts.length >= 2) {
      final cityPart = parts[parts.length - 2].trim();
      return cityPart.isNotEmpty ? cityPart : 'Unknown';
    }
    return 'Unknown';
  }

  /// Extract postal code from formatted address
  static String _extractPostalCodeFromAddress(String address) {
    // Simple regex to find postal codes (Philippine format)
    final postalRegex = RegExp(r'\b\d{4}\b');
    final match = postalRegex.firstMatch(address);
    return match?.group(0) ?? '';
  }

  /// Mock results for development without API key
  static List<PlaceResult> _getMockResults(String query) {
    return [
      PlaceResult(
        placeId: 'mock_1',
        description: '$query - Sample Mall, Manila',
        mainText: '$query - Sample Mall',
        secondaryText: 'Manila, Philippines',
      ),
      PlaceResult(
        placeId: 'mock_2',
        description: '$query - Sample School, Quezon City',
        mainText: '$query - Sample School',
        secondaryText: 'Quezon City, Philippines',
      ),
      PlaceResult(
        placeId: 'mock_3',
        description: '$query - Sample Hospital, Makati',
        mainText: '$query - Sample Hospital',
        secondaryText: 'Makati, Philippines',
      ),
    ];
  }

  /// Mock place details for development
  static PlaceDetails _getMockPlaceDetails(String placeId) {
    return PlaceDetails(
      placeId: placeId,
      formattedAddress: 'Sample Address, Philippines',
      name: 'Sample Location',
      geometry: PlaceGeometry(
        location: const LatLng(
          AppConstants.defaultLatitude,
          AppConstants.defaultLongitude,
        ),
      ),
    );
  }
}

/// Exception for Places service errors
class PlacesServiceException implements Exception {
  final String message;
  
  const PlacesServiceException(this.message);
  
  @override
  String toString() => 'PlacesServiceException: $message';
}

/// Place search result model
class PlaceResult {
  final String placeId;
  final String description;
  final String mainText;
  final String secondaryText;

  const PlaceResult({
    required this.placeId,
    required this.description,
    required this.mainText,
    required this.secondaryText,
  });

  factory PlaceResult.fromJson(Map<String, dynamic> json) {
    return PlaceResult(
      placeId: json['place_id'],
      description: json['description'],
      mainText: json['structured_formatting']['main_text'],
      secondaryText: json['structured_formatting']['secondary_text'] ?? '',
    );
  }
}

/// Place details model
class PlaceDetails {
  final String placeId;
  final String formattedAddress;
  final String name;
  final PlaceGeometry geometry;

  const PlaceDetails({
    required this.placeId,
    required this.formattedAddress,
    required this.name,
    required this.geometry,
  });

  factory PlaceDetails.fromJson(Map<String, dynamic> json) {
    return PlaceDetails(
      placeId: json['place_id'],
      formattedAddress: json['formatted_address'],
      name: json['name'] ?? '',
      geometry: PlaceGeometry.fromJson(json['geometry']),
    );
  }

  /// Convert to DeliveryAddress
  DeliveryAddress toDeliveryAddress() {
    return DeliveryAddress(
      fullAddress: formattedAddress,
      latitude: geometry.location.latitude,
      longitude: geometry.location.longitude,
      landmark: name.isNotEmpty ? name : null,
    );
  }
}

/// Place geometry model
class PlaceGeometry {
  final LatLng location;

  const PlaceGeometry({required this.location});

  factory PlaceGeometry.fromJson(Map<String, dynamic> json) {
    final location = json['location'];
    return PlaceGeometry(
      location: LatLng(
        location['lat'].toDouble(),
        location['lng'].toDouble(),
      ),
    );
  }
}