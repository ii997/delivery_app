import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../constants/app_constants.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/common/splash_screen.dart';
import '../screens/customer/customer_home_screen.dart';
import '../screens/customer/create_delivery_screen.dart';
import '../screens/customer/order_tracking_screen.dart';
import '../screens/driver/driver_home_screen.dart';
import '../screens/driver/delivery_details_screen.dart';
import '../screens/common/profile_screen.dart';
import '../screens/common/settings_screen.dart';
import '../screens/driver_registration_simplified.dart';
import '../screens/vehicle_information_screen.dart';
import '../screens/driver_application_status_screen.dart';
import '../screens/admin_driver_approval_screen.dart';
import '../screens/available_deliveries_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    redirect: _handleRedirect,
    routes: [
      // Splash Screen
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Authentication Routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // Customer Routes
      GoRoute(
        path: '/customer-home',
        name: 'customer-home',
        builder: (context, state) => const CustomerHomeScreen(),
        routes: [
          GoRoute(
            path: 'create-delivery',
            name: 'create-delivery',
            builder: (context, state) => const CreateDeliveryScreen(),
          ),
          GoRoute(
            path: 'track-order/:orderId',
            name: 'track-order',
            builder: (context, state) {
              final orderId = state.pathParameters['orderId']!;
              return OrderTrackingScreen(orderId: orderId);
            },
          ),
        ],
      ),

      // Driver Routes
      GoRoute(
        path: '/driver-home',
        name: 'driver-home',
        builder: (context, state) => const DriverHomeScreen(),
        routes: [
          GoRoute(
            path: 'delivery-details/:deliveryId',
            name: 'delivery-details',
            builder: (context, state) {
              final deliveryId = state.pathParameters['deliveryId']!;
              return DeliveryDetailsScreen(deliveryId: deliveryId);
            },
          ),
        ],
      ),

      // Driver Registration & Approval Routes
      GoRoute(
        path: '/driver-registration',
        name: 'driver-registration',
        builder: (context, state) => const DriverRegistrationScreen(),
      ),
      GoRoute(
        path: '/vehicle-information',
        name: 'vehicle-information',
        builder: (context, state) => const VehicleInformationScreen(),
      ),
      GoRoute(
        path: '/application-status',
        name: 'application-status',
        builder: (context, state) {
          final applicationId = state.uri.queryParameters['applicationId'];
          return DriverApplicationStatusScreen(applicationId: applicationId);
        },
      ),
      GoRoute(
        path: '/admin/driver-approvals',
        name: 'admin-driver-approvals',
        builder: (context, state) => const AdminDriverApprovalScreen(),
      ),

      GoRoute(
        path: '/available-deliveries',
        name: 'available-deliveries',
        builder: (context, state) => const AvailableDeliveriesScreen(),
      ),

      // Common Routes (accessible by both customers and drivers)
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),

      // Error/404 Route
      GoRoute(
        path: '/error',
        name: 'error',
        builder: (context, state) => const ErrorScreen(),
      ),
    ],
    errorBuilder: (context, state) => const ErrorScreen(),
  );

  /// Handle redirects based on authentication state and user roles
  static String? _handleRedirect(BuildContext context, GoRouterState state) {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentLocation = state.matchedLocation;

      // If we're on splash screen, let it handle the navigation
      if (currentLocation == '/splash') {
        return null;
      }

      // If authentication status is still unknown, stay on current route
      if (authProvider.authStatus == AuthStatus.unknown) {
        return null;
      }

      // If user is not authenticated and trying to access protected routes
      if (!authProvider.isAuthenticated) {
        if (currentLocation != '/login' && currentLocation != '/register') {
          return '/login';
        }
        return null;
      }

      // If user is authenticated
      if (authProvider.isAuthenticated) {
        final user = authProvider.currentUser;
        
        // Redirect from auth screens to appropriate home
        if (currentLocation == '/login' || currentLocation == '/register') {
          return _getHomeRouteForUser(user?.role);
        }

        // Role-based access control
        if (user?.role == AppConstants.customerRole) {
          // Customer trying to access driver routes
          if (currentLocation.startsWith('/driver')) {
            return '/customer-home';
          }
        } else if (user?.role == AppConstants.driverRole) {
          // Driver trying to access customer routes
          if (currentLocation.startsWith('/customer')) {
            return '/driver-home';
          }
        }
      }

      return null;
    } catch (e) {
      // If there's any error during redirect, return null to stay on current route
      debugPrint('Redirect error: $e');
      return null;
    }
  }

  /// Get home route based on user role
  static String _getHomeRouteForUser(String? role) {
    switch (role) {
      case AppConstants.customerRole:
        return '/customer-home';
      case AppConstants.driverRole:
        return '/driver-home';
      case AppConstants.adminRole:
        return '/admin-home'; // TODO: Implement admin routes
      default:
        return '/login';
    }
  }
}

// Navigation helper methods
class AppNavigation {
  static final GoRouter _router = AppRouter.router;

  // Authentication navigation
  static void goToLogin(BuildContext context) {
    context.go('/login');
  }

  static void goToRegister(BuildContext context) {
    context.go('/register');
  }

  // Customer navigation
  static void goToCustomerHome(BuildContext context) {
    context.go('/customer-home');
  }

  static void goToCreateDelivery(BuildContext context) {
    context.go('/customer-home/create-delivery');
  }

  static void goToTrackOrder(BuildContext context, String orderId) {
    context.go('/customer-home/track-order/$orderId');
  }

  // Driver navigation
  static void goToDriverHome(BuildContext context) {
    context.go('/driver-home');
  }

  static void goToDeliveryDetails(BuildContext context, String deliveryId) {
    context.go('/driver-home/delivery-details/$deliveryId');
  }

  // Driver Registration & Approval navigation
  static void goToDriverRegistration(BuildContext context) {
    context.go('/driver-registration');
  }

  static void goToVehicleInformation(BuildContext context) {
    context.go('/vehicle-information');
  }

  static void goToApplicationStatus(BuildContext context, {String? applicationId}) {
    final uri = applicationId != null 
        ? '/application-status?applicationId=$applicationId'
        : '/application-status';
    context.go(uri);
  }

  static void goToAvailableDeliveries(BuildContext context) {
    context.go('/available-deliveries');
  }

  // Admin navigation
  static void goToAdminDriverApprovals(BuildContext context) {
    context.go('/admin/driver-approvals');
  }

  // Common navigation
  static void goToProfile(BuildContext context) {
    context.go('/profile');
  }

  static void goToSettings(BuildContext context) {
    context.go('/settings');
  }

  // Utility methods
  static void pop(BuildContext context) {
    context.pop();
  }

  static bool canPop(BuildContext context) {
    return context.canPop();
  }

  // Get current route name
  static String? getCurrentRoute(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    return location;
  }
}

// Error screen for 404 and navigation errors
class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            SizedBox(height: 16),
            Text(
              'Page Not Found',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'The page you are looking for does not exist.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 24),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/login'),
        label: const Text('Go Home'),
        icon: const Icon(Icons.home),
      ),
    );
  }
}

// Route names constants for better maintenance
class RouteNames {
  static const String splash = 'splash';
  static const String login = 'login';
  static const String register = 'register';
  static const String customerHome = 'customer-home';
  static const String createDelivery = 'create-delivery';
  static const String trackOrder = 'track-order';
  static const String driverHome = 'driver-home';
  static const String deliveryDetails = 'delivery-details';
  static const String profile = 'profile';
  static const String settings = 'settings';
  static const String error = 'error';
}