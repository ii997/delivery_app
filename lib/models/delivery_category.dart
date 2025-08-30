import 'package:flutter/material.dart';

class DeliveryCategory {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final double priceMultiplier;
  final List<String> restrictions;
  final int maxWeight; // in kg
  final List<String> requiredHandling;
  final bool isActive;

  const DeliveryCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    this.priceMultiplier = 1.0,
    this.restrictions = const [],
    this.maxWeight = 50,
    this.requiredHandling = const [],
    this.isActive = true,
  });

  factory DeliveryCategory.fromJson(Map<String, dynamic> json) {
    return DeliveryCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      icon: _iconFromString(json['icon_name'] as String),
      color: Color(json['color'] as int),
      priceMultiplier: (json['price_multiplier'] ?? 1.0).toDouble(),
      restrictions: List<String>.from(json['restrictions'] ?? []),
      maxWeight: json['max_weight'] as int? ?? 50,
      requiredHandling: List<String>.from(json['required_handling'] ?? []),
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon_name': _iconToString(icon),
      'color': color.value,
      'price_multiplier': priceMultiplier,
      'restrictions': restrictions,
      'max_weight': maxWeight,
      'required_handling': requiredHandling,
      'is_active': isActive,
    };
  }

  static IconData _iconFromString(String iconName) {
    switch (iconName) {
      case 'description':
        return Icons.description;
      case 'restaurant':
        return Icons.restaurant;
      case 'inbox':
        return Icons.inbox;
      case 'local_florist':
        return Icons.local_florist;
      case 'devices':
        return Icons.devices;
      case 'checkroom':
        return Icons.checkroom;
      case 'local_pharmacy':
        return Icons.local_pharmacy;
      case 'build':
        return Icons.build;
      case 'pets':
        return Icons.pets;
      case 'category':
      default:
        return Icons.category;
    }
  }

  static String _iconToString(IconData icon) {
    if (icon == Icons.description) return 'description';
    if (icon == Icons.restaurant) return 'restaurant';
    if (icon == Icons.inbox) return 'inbox';
    if (icon == Icons.local_florist) return 'local_florist';
    if (icon == Icons.devices) return 'devices';
    if (icon == Icons.checkroom) return 'checkroom';
    if (icon == Icons.local_pharmacy) return 'local_pharmacy';
    if (icon == Icons.build) return 'build';
    if (icon == Icons.pets) return 'pets';
    return 'category';
  }

  @override
  String toString() {
    return 'DeliveryCategory(id: $id, name: $name, priceMultiplier: $priceMultiplier)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is DeliveryCategory &&
      other.id == id &&
      other.name == name &&
      other.priceMultiplier == priceMultiplier;
  }

  @override
  int get hashCode {
    return id.hashCode ^ name.hashCode ^ priceMultiplier.hashCode;
  }
}

class UrgencyLevel {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final double priceMultiplier;
  final int maxDeliveryMinutes;
  final int priority; // Higher number = higher priority
  final bool isActive;

  const UrgencyLevel({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.priceMultiplier,
    required this.maxDeliveryMinutes,
    required this.priority,
    this.isActive = true,
  });

  factory UrgencyLevel.fromJson(Map<String, dynamic> json) {
    return UrgencyLevel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      icon: _iconFromString(json['icon_name'] as String),
      color: Color(json['color'] as int),
      priceMultiplier: (json['price_multiplier']).toDouble(),
      maxDeliveryMinutes: json['max_delivery_minutes'] as int,
      priority: json['priority'] as int,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon_name': _iconToString(icon),
      'color': color.value,
      'price_multiplier': priceMultiplier,
      'max_delivery_minutes': maxDeliveryMinutes,
      'priority': priority,
      'is_active': isActive,
    };
  }

  static IconData _iconFromString(String iconName) {
    switch (iconName) {
      case 'schedule':
        return Icons.schedule;
      case 'flash_on':
        return Icons.flash_on;
      case 'local_fire_department':
        return Icons.local_fire_department;
      case 'rocket_launch':
        return Icons.rocket_launch;
      default:
        return Icons.schedule;
    }
  }

  static String _iconToString(IconData icon) {
    if (icon == Icons.schedule) return 'schedule';
    if (icon == Icons.flash_on) return 'flash_on';
    if (icon == Icons.local_fire_department) return 'local_fire_department';
    if (icon == Icons.rocket_launch) return 'rocket_launch';
    return 'schedule';
  }

  @override
  String toString() {
    return 'UrgencyLevel(id: $id, name: $name, priceMultiplier: $priceMultiplier)';
  }
}

// Predefined categories service
class DeliveryCategoriesService {
  static List<DeliveryCategory> getDefaultCategories() {
    return [
      const DeliveryCategory(
        id: 'documents',
        name: 'Documents',
        description: 'Papers, contracts, certificates, mail',
        icon: Icons.description,
        color: Colors.blue,
        priceMultiplier: 1.0,
        maxWeight: 5,
        restrictions: ['No liquids', 'Keep dry'],
        requiredHandling: ['Handle with care'],
      ),
      const DeliveryCategory(
        id: 'food',
        name: 'Food & Beverages',
        description: 'Hot food, cold drinks, snacks, groceries',
        icon: Icons.restaurant,
        color: Colors.orange,
        priceMultiplier: 1.1,
        maxWeight: 25,
        restrictions: ['Perishable items', 'Time sensitive'],
        requiredHandling: ['Keep upright', 'Temperature sensitive'],
      ),
      const DeliveryCategory(
        id: 'packages',
        name: 'Packages',
        description: 'General packages, boxes, parcels',
        icon: Icons.inbox,
        color: Colors.green,
        priceMultiplier: 1.0,
        maxWeight: 50,
        restrictions: ['No hazardous materials'],
        requiredHandling: [],
      ),
      const DeliveryCategory(
        id: 'flowers',
        name: 'Flowers & Gifts',
        description: 'Bouquets, gift baskets, special occasions',
        icon: Icons.local_florist,
        color: Colors.pink,
        priceMultiplier: 1.15,
        maxWeight: 10,
        restrictions: ['Fragile', 'Handle with extra care'],
        requiredHandling: ['Keep upright', 'Gentle handling'],
      ),
      const DeliveryCategory(
        id: 'electronics',
        name: 'Electronics',
        description: 'Gadgets, devices, computer parts',
        icon: Icons.devices,
        color: Colors.purple,
        priceMultiplier: 1.2,
        maxWeight: 20,
        restrictions: ['Fragile', 'High value items'],
        requiredHandling: ['Anti-static handling', 'No moisture'],
      ),
      const DeliveryCategory(
        id: 'clothing',
        name: 'Clothing & Accessories',
        description: 'Clothes, shoes, bags, jewelry',
        icon: Icons.checkroom,
        color: Colors.teal,
        priceMultiplier: 1.05,
        maxWeight: 15,
        restrictions: ['Keep clean and dry'],
        requiredHandling: ['Avoid wrinkles'],
      ),
      const DeliveryCategory(
        id: 'medicine',
        name: 'Medicine & Healthcare',
        description: 'Prescription drugs, medical supplies',
        icon: Icons.local_pharmacy,
        color: Colors.red,
        priceMultiplier: 1.3,
        maxWeight: 10,
        restrictions: ['Prescription required', 'Temperature sensitive'],
        requiredHandling: ['Secure transport', 'ID verification'],
      ),
      const DeliveryCategory(
        id: 'automotive',
        name: 'Automotive Parts',
        description: 'Car parts, tools, accessories',
        icon: Icons.build,
        color: Colors.grey,
        priceMultiplier: 1.1,
        maxWeight: 30,
        restrictions: ['No oil/fuel', 'Clean parts only'],
        requiredHandling: ['Heavy item handling'],
      ),
      const DeliveryCategory(
        id: 'pet_supplies',
        name: 'Pet Supplies',
        description: 'Pet food, toys, accessories (no live animals)',
        icon: Icons.pets,
        color: Colors.brown,
        priceMultiplier: 1.05,
        maxWeight: 25,
        restrictions: ['No live animals', 'Sealed containers'],
        requiredHandling: ['Check for leaks'],
      ),
      const DeliveryCategory(
        id: 'other',
        name: 'Other Items',
        description: 'Miscellaneous items not listed above',
        icon: Icons.category,
        color: Colors.grey,
        priceMultiplier: 1.0,
        maxWeight: 30,
        restrictions: ['Must be legal', 'Pre-approval required'],
        requiredHandling: ['Manual review'],
      ),
    ];
  }

  static List<UrgencyLevel> getDefaultUrgencyLevels() {
    return [
      const UrgencyLevel(
        id: 'standard',
        name: 'Standard',
        description: 'Within 2-4 hours',
        icon: Icons.schedule,
        color: Colors.green,
        priceMultiplier: 1.0,
        maxDeliveryMinutes: 240, // 4 hours
        priority: 1,
      ),
      const UrgencyLevel(
        id: 'express',
        name: 'Express',
        description: 'Within 1-2 hours',
        icon: Icons.flash_on,
        color: Colors.orange,
        priceMultiplier: 1.5,
        maxDeliveryMinutes: 120, // 2 hours
        priority: 2,
      ),
      const UrgencyLevel(
        id: 'rush',
        name: 'Rush',
        description: 'Within 30-60 minutes',
        icon: Icons.local_fire_department,
        color: Colors.red,
        priceMultiplier: 2.0,
        maxDeliveryMinutes: 60, // 1 hour
        priority: 3,
      ),
      const UrgencyLevel(
        id: 'emergency',
        name: 'Emergency',
        description: 'Within 15-30 minutes',
        icon: Icons.rocket_launch,
        color: Colors.deepOrange,
        priceMultiplier: 3.0,
        maxDeliveryMinutes: 30, // 30 minutes
        priority: 4,
      ),
    ];
  }

  static DeliveryCategory? getCategoryById(String id) {
    final categories = getDefaultCategories();
    try {
      return categories.firstWhere((category) => category.id == id);
    } catch (e) {
      return null;
    }
  }

  static UrgencyLevel? getUrgencyLevelById(String id) {
    final urgencyLevels = getDefaultUrgencyLevels();
    try {
      return urgencyLevels.firstWhere((level) => level.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<DeliveryCategory> getActiveCategories() {
    return getDefaultCategories().where((category) => category.isActive).toList();
  }

  static List<UrgencyLevel> getActiveUrgencyLevels() {
    return getDefaultUrgencyLevels().where((level) => level.isActive).toList();
  }

  static List<DeliveryCategory> getCategoriesByMaxWeight(int itemWeight) {
    return getDefaultCategories()
        .where((category) => category.maxWeight >= itemWeight)
        .toList();
  }

  static double calculateCategoryPricing(String categoryId, double basePrice) {
    final category = getCategoryById(categoryId);
    if (category == null) return basePrice;
    return basePrice * category.priceMultiplier;
  }

  static double calculateUrgencyPricing(String urgencyId, double basePrice) {
    final urgency = getUrgencyLevelById(urgencyId);
    if (urgency == null) return basePrice;
    return basePrice * urgency.priceMultiplier;
  }

  static int getEstimatedDuration(String urgencyId, int baseDurationMinutes) {
    final urgency = getUrgencyLevelById(urgencyId);
    if (urgency == null) return baseDurationMinutes;
    
    // Return the lesser of the calculated duration or max allowed for urgency
    return baseDurationMinutes < urgency.maxDeliveryMinutes 
        ? baseDurationMinutes 
        : urgency.maxDeliveryMinutes;
  }
}