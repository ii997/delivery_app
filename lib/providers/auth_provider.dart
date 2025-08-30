import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user.dart' as app_user;
import '../services/supabase_service.dart';
import '../constants/app_constants.dart';

class AuthProvider extends ChangeNotifier {
  app_user.User? _currentUser;
  AuthStatus _authStatus = AuthStatus.unknown;
  String? _errorMessage;
  bool _isLoading = false;

  // Getters
  app_user.User? get currentUser => _currentUser;
  AuthStatus get authStatus => _authStatus;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _authStatus == AuthStatus.authenticated;

  AuthProvider() {
    // Defer initialization to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initialize();
    });
  }

  Future<void> _initialize() async {
    // Listen to auth state changes
    SupabaseService.authStateChanges.listen((AuthState state) {
      _handleAuthStateChange(state);
    });

    // Check initial auth state
    final user = SupabaseService.currentUser;
    if (user != null) {
      await _loadUserProfile(user.id);
    } else {
      _authStatus = AuthStatus.unauthenticated;
      notifyListeners();
    }
  }

  void _handleAuthStateChange(AuthState state) async {
    if (state.event == AuthChangeEvent.signedIn && state.session?.user != null) {
      await _loadUserProfile(state.session!.user.id);
    } else if (state.event == AuthChangeEvent.signedOut) {
      _currentUser = null;
      _authStatus = AuthStatus.unauthenticated;
      notifyListeners();
    }
  }

  Future<void> _loadUserProfile(String userId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final userData = await SupabaseService.getUserProfile(userId);
      if (userData != null) {
        _currentUser = app_user.User.fromJson(userData);
        _authStatus = AuthStatus.authenticated;
      }
    } catch (e) {
      _errorMessage = 'Failed to load user profile: $e';
      _authStatus = AuthStatus.unauthenticated;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Sign up with email and password
  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String role,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final response = await SupabaseService.signUp(
        email: email,
        password: password,
        userData: {
          'full_name': fullName,
          'phone': phone,
          'role': role,
        },
      );

      if (response.user != null) {
        // Create user profile
        await SupabaseService.updateUserProfile(
          userId: response.user!.id,
          data: {
            'email': email,
            'full_name': fullName,
            'phone': phone,
            'role': role,
            'is_active': true,
            'is_verified': false,
          },
        );

        return true;
      }

      return false;
    } catch (e) {
      _errorMessage = _getErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Sign in with email and password
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final response = await SupabaseService.signIn(
        email: email,
        password: password,
      );

      return response.user != null;
    } catch (e) {
      _errorMessage = _getErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await SupabaseService.signOut();
    } catch (e) {
      _errorMessage = 'Failed to sign out: $e';
      notifyListeners();
    }
  }

  // Reset password
  Future<bool> resetPassword({required String email}) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await SupabaseService.resetPassword(email: email);
      return true;
    } catch (e) {
      _errorMessage = _getErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update user profile
  Future<bool> updateProfile(Map<String, dynamic> data) async {
    if (_currentUser == null) return false;

    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await SupabaseService.updateUserProfile(
        userId: _currentUser!.id,
        data: data,
      );

      // Reload user profile
      await _loadUserProfile(_currentUser!.id);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update profile: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Helper method to extract error messages
  String _getErrorMessage(dynamic error) {
    if (error is AuthException) {
      return error.message;
    } else if (error is PostgrestException) {
      return error.message;
    } else {
      return error.toString();
    }
  }

  // Get user role based routes
  String getHomeRoute() {
    if (_currentUser == null) return '/login';
    
    switch (_currentUser!.role) {
      case AppConstants.customerRole:
        return '/customer-home';
      case AppConstants.driverRole:
        return '/driver-home';
      case AppConstants.adminRole:
        return '/admin-home';
      default:
        return '/login';
    }
  }
}

enum AuthStatus {
  unknown,
  authenticated,
  unauthenticated,
}