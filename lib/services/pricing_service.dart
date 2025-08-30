import 'dart:math';
import '../models/delivery_category.dart';

class PricingTier {
  final String name;
  final double basePrice;
  final double pricePerKm;
  final double minimumPrice;
  final double maximumPrice;

  const PricingTier({
    required this.name,
    required this.basePrice,
    required this.pricePerKm,
    required this.minimumPrice,
    required this.maximumPrice,
  });
}

class DeliveryPricingService {
  // Pricing configuration
  static const List<PricingTier> _pricingTiers = [
    PricingTier(
      name: 'Local',
      basePrice: 50.0,
      pricePerKm: 12.0,
      minimumPrice: 50.0,
      maximumPrice: 200.0,
    ),
    PricingTier(
      name: 'City',
      basePrice: 75.0,
      pricePerKm: 15.0,
      minimumPrice: 75.0,
      maximumPrice: 400.0,
    ),
    PricingTier(
      name: 'Metro',
      basePrice: 100.0,
      pricePerKm: 20.0,
      minimumPrice: 100.0,
      maximumPrice: 800.0,
    ),
  ];

  // Time-based pricing multipliers
  static const Map<String, double> _timeMultipliers = {
    'peak_hours': 1.3,     // 7-9 AM, 5-7 PM
    'night_hours': 1.5,    // 10 PM - 6 AM
    'weekend': 1.2,        // Saturday & Sunday
    'holiday': 1.4,        // Public holidays
    'normal': 1.0,         // Regular hours
  };

  // Weather condition multipliers
  static const Map<String, double> _weatherMultipliers = {
    'heavy_rain': 1.4,
    'typhoon': 2.0,
    'flood': 1.8,
    'normal': 1.0,
  };

  // Weight-based pricing
  static const List<Map<String, dynamic>> _weightTiers = [
    {'max_weight': 5, 'multiplier': 1.0},    // 0-5kg
    {'max_weight': 15, 'multiplier': 1.1},   // 5-15kg
    {'max_weight': 30, 'multiplier': 1.2},   // 15-30kg
    {'max_weight': 50, 'multiplier': 1.4},   // 30-50kg
  ];

  /// Calculate comprehensive delivery pricing
  static DeliveryPricing calculateDeliveryPrice({
    required double distance,
    required String categoryId,
    required String urgencyId,
    double itemWeight = 1.0,
    DateTime? scheduledTime,
    String weatherCondition = 'normal',
    bool isBusinessAccount = false,
    int customerTotalOrders = 0,
  }) {
    // Get base pricing tier based on distance
    final pricingTier = _getPricingTier(distance);
    
    // Calculate base price
    double basePrice = pricingTier.basePrice + (distance * pricingTier.pricePerKm);
    
    // Apply category multiplier
    final categoryMultiplier = DeliveryCategoriesService.getCategoryById(categoryId)?.priceMultiplier ?? 1.0;
    
    // Apply urgency multiplier
    final urgencyMultiplier = DeliveryCategoriesService.getUrgencyLevelById(urgencyId)?.priceMultiplier ?? 1.0;
    
    // Apply weight multiplier
    final weightMultiplier = _getWeightMultiplier(itemWeight);
    
    // Apply time-based multiplier
    final timeMultiplier = _getTimeMultiplier(scheduledTime ?? DateTime.now());
    
    // Apply weather multiplier
    final weatherMultiplier = _weatherMultipliers[weatherCondition] ?? 1.0;
    
    // Calculate subtotal
    double subtotal = basePrice * categoryMultiplier * urgencyMultiplier * weightMultiplier * timeMultiplier * weatherMultiplier;
    
    // Apply business account discount
    if (isBusinessAccount) {
      subtotal *= 0.9; // 10% discount for business accounts
    }
    
    // Apply loyalty discount based on customer history
    final loyaltyDiscount = _getLoyaltyDiscount(customerTotalOrders);
    subtotal *= (1.0 - loyaltyDiscount);
    
    // Ensure price is within tier limits
    subtotal = subtotal.clamp(pricingTier.minimumPrice, pricingTier.maximumPrice);
    
    // Calculate additional fees
    final platformFee = subtotal * 0.05; // 5% platform fee
    final tax = subtotal * 0.12; // 12% VAT
    
    final totalPrice = subtotal + platformFee + tax;
    
    return DeliveryPricing(
      basePrice: basePrice,
      subtotal: subtotal,
      platformFee: platformFee,
      tax: tax,
      totalPrice: totalPrice,
      pricingTier: pricingTier.name,
      categoryMultiplier: categoryMultiplier,
      urgencyMultiplier: urgencyMultiplier,
      weightMultiplier: weightMultiplier,
      timeMultiplier: timeMultiplier,
      weatherMultiplier: weatherMultiplier,
      loyaltyDiscount: loyaltyDiscount,
      businessDiscount: isBusinessAccount ? 0.1 : 0.0,
    );
  }

  /// Calculate estimated delivery duration
  static Duration calculateEstimatedDuration({
    required double distance,
    required String urgencyId,
    String weatherCondition = 'normal',
    DateTime? scheduledTime,
  }) {
    // Base duration calculation (assuming 30 km/h average speed in city)
    final baseDurationMinutes = (distance / 30.0 * 60).round();
    
    // Get urgency level constraints
    final urgencyLevel = DeliveryCategoriesService.getUrgencyLevelById(urgencyId);
    final maxMinutes = urgencyLevel?.maxDeliveryMinutes ?? baseDurationMinutes;
    
    // Apply weather delays
    double weatherDelay = 1.0;
    switch (weatherCondition) {
      case 'heavy_rain':
        weatherDelay = 1.3;
        break;
      case 'typhoon':
        weatherDelay = 1.8;
        break;
      case 'flood':
        weatherDelay = 1.5;
        break;
    }
    
    // Apply traffic delays based on time
    final timeDelay = _getTrafficDelay(scheduledTime ?? DateTime.now());
    
    final adjustedDuration = (baseDurationMinutes * weatherDelay * timeDelay).round();
    
    // Ensure duration doesn't exceed urgency level maximum
    final finalDuration = min(adjustedDuration, maxMinutes);
    
    return Duration(minutes: finalDuration);
  }

  /// Get dynamic pricing based on current demand
  static double getDynamicPricingMultiplier({
    required double distance,
    required DateTime requestTime,
    int activeDriversInArea = 10,
    int pendingRequestsInArea = 5,
  }) {
    // Calculate supply-demand ratio
    final supplyDemandRatio = activeDriversInArea / max(pendingRequestsInArea, 1);
    
    double demandMultiplier = 1.0;
    if (supplyDemandRatio < 0.5) {
      demandMultiplier = 1.5; // High demand, low supply
    } else if (supplyDemandRatio < 1.0) {
      demandMultiplier = 1.2; // Moderate demand
    }
    
    // Apply time-based surge pricing
    final hour = requestTime.hour;
    double surgeMultiplier = 1.0;
    
    // Peak hours surge
    if ((hour >= 7 && hour <= 9) || (hour >= 17 && hour <= 19)) {
      surgeMultiplier = 1.3;
    }
    
    // Late night surge
    if (hour >= 22 || hour <= 6) {
      surgeMultiplier = 1.4;
    }
    
    return demandMultiplier * surgeMultiplier;
  }

  // Private helper methods
  static PricingTier _getPricingTier(double distance) {
    if (distance <= 10) return _pricingTiers[0]; // Local
    if (distance <= 25) return _pricingTiers[1]; // City
    return _pricingTiers[2]; // Metro
  }

  static double _getWeightMultiplier(double weight) {
    for (final tier in _weightTiers) {
      if (weight <= tier['max_weight']) {
        return tier['multiplier'];
      }
    }
    return 1.5; // For items over 50kg
  }

  static double _getTimeMultiplier(DateTime dateTime) {
    final hour = dateTime.hour;
    final dayOfWeek = dateTime.weekday;
    
    // Check for holiday (simplified - in real app, use a holiday calendar)
    final isHoliday = _isHoliday(dateTime);
    if (isHoliday) return _timeMultipliers['holiday']!;
    
    // Weekend
    if (dayOfWeek >= 6) return _timeMultipliers['weekend']!;
    
    // Peak hours
    if ((hour >= 7 && hour <= 9) || (hour >= 17 && hour <= 19)) {
      return _timeMultipliers['peak_hours']!;
    }
    
    // Night hours
    if (hour >= 22 || hour <= 6) {
      return _timeMultipliers['night_hours']!;
    }
    
    return _timeMultipliers['normal']!;
  }

  static double _getTrafficDelay(DateTime dateTime) {
    final hour = dateTime.hour;
    
    // Heavy traffic hours
    if ((hour >= 7 && hour <= 10) || (hour >= 16 && hour <= 20)) {
      return 1.4; // 40% longer due to traffic
    }
    
    // Moderate traffic
    if ((hour >= 11 && hour <= 15) || (hour >= 21 && hour <= 23)) {
      return 1.2; // 20% longer
    }
    
    return 1.0; // No traffic delay
  }

  static double _getLoyaltyDiscount(int totalOrders) {
    if (totalOrders >= 100) return 0.15; // 15% discount for VIP customers
    if (totalOrders >= 50) return 0.10;  // 10% discount for gold customers
    if (totalOrders >= 20) return 0.05;  // 5% discount for silver customers
    return 0.0; // No discount for new customers
  }

  static bool _isHoliday(DateTime date) {
    // Simplified holiday check - in real app, use a proper holiday calendar
    // Common Philippine holidays
    final holidays = [
      DateTime(date.year, 1, 1),   // New Year
      DateTime(date.year, 12, 25), // Christmas
      DateTime(date.year, 12, 30), // Rizal Day
      DateTime(date.year, 6, 12),  // Independence Day
    ];
    
    return holidays.any((holiday) => 
        holiday.year == date.year && 
        holiday.month == date.month && 
        holiday.day == date.day);
  }
}

class DeliveryPricing {
  final double basePrice;
  final double subtotal;
  final double platformFee;
  final double tax;
  final double totalPrice;
  final String pricingTier;
  final double categoryMultiplier;
  final double urgencyMultiplier;
  final double weightMultiplier;
  final double timeMultiplier;
  final double weatherMultiplier;
  final double loyaltyDiscount;
  final double businessDiscount;

  const DeliveryPricing({
    required this.basePrice,
    required this.subtotal,
    required this.platformFee,
    required this.tax,
    required this.totalPrice,
    required this.pricingTier,
    required this.categoryMultiplier,
    required this.urgencyMultiplier,
    required this.weightMultiplier,
    required this.timeMultiplier,
    required this.weatherMultiplier,
    required this.loyaltyDiscount,
    required this.businessDiscount,
  });

  Map<String, dynamic> toJson() {
    return {
      'base_price': basePrice,
      'subtotal': subtotal,
      'platform_fee': platformFee,
      'tax': tax,
      'total_price': totalPrice,
      'pricing_tier': pricingTier,
      'category_multiplier': categoryMultiplier,
      'urgency_multiplier': urgencyMultiplier,
      'weight_multiplier': weightMultiplier,
      'time_multiplier': timeMultiplier,
      'weather_multiplier': weatherMultiplier,
      'loyalty_discount': loyaltyDiscount,
      'business_discount': businessDiscount,
    };
  }

  @override
  String toString() {
    return 'DeliveryPricing(totalPrice: ₱${totalPrice.toStringAsFixed(2)}, tier: $pricingTier)';
  }
}