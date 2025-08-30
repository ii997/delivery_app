class AppConstants {
  // App Information
  static const String appName = 'DeliveryApp';
  static const String appVersion = '1.0.0';
  
  // Supabase Configuration (replace with your actual values)
  static const String supabaseUrl = 'https://tuqyplsmsbcojgtgfhit.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InR1cXlwbHNtc2Jjb2pndGdmaGl0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTY1NTcyODUsImV4cCI6MjA3MjEzMzI4NX0.mO_fRtLYiG4RClhh69e7zIIW7piM1NQ6axcTHBnMMUQ';
  
  // API Endpoints
  static const String baseUrl = 'YOUR_API_BASE_URL';
  
  // User Roles
  static const String customerRole = 'customer';
  static const String driverRole = 'driver';
  static const String adminRole = 'admin';
  
  // Delivery Status
  static const String statusPending = 'pending';
  static const String statusAccepted = 'accepted';
  static const String statusPickedUp = 'picked_up';
  static const String statusInTransit = 'in_transit';
  static const String statusDelivered = 'delivered';
  static const String statusCancelled = 'cancelled';
  
  // Delivery Categories
  static const String categoryFood = 'food';
  static const String categoryDocuments = 'documents';
  static const String categoryPackages = 'packages';
  static const String categoryGroceries = 'groceries';
  static const String categoryMedication = 'medication';
  static const String categoryOther = 'other';
  
  // Urgency Levels
  static const String urgencyStandard = 'standard';
  static const String urgencyExpress = 'express';
  static const String urgencyRush = 'rush';
  
  // Pricing Configuration
  static const double baseFare = 5.0;
  static const double pricePerKm = 1.5;
  static const double urgencyMultiplierExpress = 1.5;
  static const double urgencyMultiplierRush = 2.0;
  
  // Map Configuration
  static const double defaultLatitude = 14.5995;  // Manila, Philippines
  static const double defaultLongitude = 120.9842;
  static const double defaultZoom = 15.0;
  
  // Shared Preferences Keys
  static const String userTokenKey = 'user_token';
  static const String userRoleKey = 'user_role';
  static const String userIdKey = 'user_id';
  static const String isFirstLaunchKey = 'is_first_launch';
}