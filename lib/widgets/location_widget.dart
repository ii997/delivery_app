import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../providers/location_provider.dart';
import '../services/location_service.dart';
import '../constants/app_colors.dart';
import 'custom_button.dart';

class LocationWidget extends StatefulWidget {
  final bool showPermissionButton;
  final bool showCurrentLocation;
  final VoidCallback? onLocationObtained;

  const LocationWidget({
    super.key,
    this.showPermissionButton = true,
    this.showCurrentLocation = true,
    this.onLocationObtained,
  });

  @override
  State<LocationWidget> createState() => _LocationWidgetState();
}

class _LocationWidgetState extends State<LocationWidget> {
  bool _isGettingLocation = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Defer initialization to prevent setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeLocation();
    });
  }

  Future<void> _initializeLocation() async {
    if (!mounted) return;
    
    try {
      final locationProvider = Provider.of<LocationProvider>(context, listen: false);
      await locationProvider.initializeLocation();
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to initialize location: $e';
        });
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    if (_isGettingLocation) return;

    setState(() {
      _isGettingLocation = true;
      _errorMessage = null;
    });

    try {
      final locationProvider = Provider.of<LocationProvider>(context, listen: false);
      await locationProvider.getCurrentLocation();
      
      if (widget.onLocationObtained != null) {
        widget.onLocationObtained!();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location obtained successfully!'),
            backgroundColor: AppColors.successColor,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isGettingLocation = false;
        });
      }
    }
  }

  Future<void> _openLocationSettings() async {
    await LocationService.openLocationSettings();
  }

  Future<void> _openAppSettings() async {
    await LocationService.openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LocationProvider>(
      builder: (context, locationProvider, child) {
        return Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      locationProvider.hasLocationPermission 
                          ? Icons.location_on 
                          : Icons.location_off,
                      color: locationProvider.hasLocationPermission 
                          ? AppColors.successColor 
                          : AppColors.errorColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Location Services',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (locationProvider.isLoading || _isGettingLocation)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                // Permission Status
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: locationProvider.hasLocationPermission 
                        ? AppColors.successColor.withOpacity(0.1)
                        : AppColors.errorColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    locationProvider.hasLocationPermission 
                        ? 'Location permission granted'
                        : 'Location permission required',
                    style: TextStyle(
                      color: locationProvider.hasLocationPermission 
                          ? AppColors.successColor 
                          : AppColors.errorColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                
                if (widget.showCurrentLocation && locationProvider.currentPosition != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Current Location:',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          LocationService.formatCoordinates(locationProvider.currentLatLng),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Accuracy: ${locationProvider.currentPosition!.accuracy.toStringAsFixed(1)}m',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                
                if (_errorMessage != null || locationProvider.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.errorColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: AppColors.errorColor,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage ?? locationProvider.errorMessage ?? '',
                            style: const TextStyle(
                              color: AppColors.errorColor,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                
                const SizedBox(height: 16),
                
                // Action Buttons
                if (!locationProvider.hasLocationPermission) ...[
                  if (widget.showPermissionButton)
                    Column(
                      children: [
                        CustomButton(
                          text: 'Enable Location',
                          onPressed: _getCurrentLocation,
                          isLoading: _isGettingLocation || locationProvider.isLoading,
                          icon: Icons.location_on,
                          height: 40,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: CustomButton(
                                text: 'Settings',
                                onPressed: _openAppSettings,
                                backgroundColor: AppColors.warningColor,
                                height: 36,
                                icon: Icons.settings,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: CustomButton(
                                text: 'Location Settings',
                                onPressed: _openLocationSettings,
                                backgroundColor: AppColors.infoColor,
                                height: 36,
                                icon: Icons.location_searching,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'Get Current Location',
                          onPressed: _getCurrentLocation,
                          isLoading: _isGettingLocation || locationProvider.isLoading,
                          icon: Icons.my_location,
                          height: 40,
                        ),
                      ),
                      if (locationProvider.currentPosition != null) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () {
                            locationProvider.clearError();
                            setState(() {
                              _errorMessage = null;
                            });
                          },
                          icon: const Icon(Icons.refresh),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.primaryColor,
                            foregroundColor: AppColors.textWhite,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

// Simple location status indicator widget
class LocationStatusIndicator extends StatelessWidget {
  final bool showDetails;
  
  const LocationStatusIndicator({
    super.key,
    this.showDetails = false,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LocationProvider>(
      builder: (context, locationProvider, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: locationProvider.hasLocationPermission 
                ? AppColors.successColor.withOpacity(0.1)
                : AppColors.errorColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                locationProvider.hasLocationPermission 
                    ? Icons.location_on 
                    : Icons.location_off,
                color: locationProvider.hasLocationPermission 
                    ? AppColors.successColor 
                    : AppColors.errorColor,
                size: 16,
              ),
              if (showDetails) ...[
                const SizedBox(width: 4),
                Text(
                  locationProvider.hasLocationPermission 
                      ? 'Location ON' 
                      : 'Location OFF',
                  style: TextStyle(
                    color: locationProvider.hasLocationPermission 
                        ? AppColors.successColor 
                        : AppColors.errorColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}