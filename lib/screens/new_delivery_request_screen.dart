import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/address_model.dart';
import '../models/delivery_request.dart';
import '../providers/delivery_provider.dart';
import '../screens/address_selection_screen.dart';
import '../constants/app_colors.dart';
import '../widgets/custom_button.dart';

class NewDeliveryRequestScreen extends StatefulWidget {
  const NewDeliveryRequestScreen({super.key});

  @override
  State<NewDeliveryRequestScreen> createState() => _NewDeliveryRequestScreenState();
}

class _NewDeliveryRequestScreenState extends State<NewDeliveryRequestScreen> {
  AddressModel? _pickupAddress;
  AddressModel? _deliveryAddress;
  bool _isLoading = false;
  
  // Form validation
  bool get _canProceed => _pickupAddress != null && _deliveryAddress != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Delivery Request'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: AppColors.textWhite,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header section
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.local_shipping,
                          color: AppColors.primaryColor,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Schedule a Delivery',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Send packages, documents, or food from one location to another',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Pickup Address Section
                  _buildAddressSection(
                    title: 'Pickup Location',
                    subtitle: 'Where should we pick up your item?',
                    icon: Icons.upload,
                    iconColor: Colors.green,
                    address: _pickupAddress,
                    onTap: () => _selectAddress(isPickup: true),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Distance indicator
                  if (_pickupAddress != null && _deliveryAddress != null)
                    _buildDistanceIndicator(),
                  
                  const SizedBox(height: 16),
                  
                  // Delivery Address Section
                  _buildAddressSection(
                    title: 'Delivery Location',
                    subtitle: 'Where should we deliver your item?',
                    icon: Icons.download,
                    iconColor: Colors.red,
                    address: _deliveryAddress,
                    onTap: () => _selectAddress(isPickup: false),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Quick address suggestions
                  if (_pickupAddress == null || _deliveryAddress == null)
                    _buildQuickAddressSuggestions(),
                  
                  const SizedBox(height: 32),
                  
                  // Continue button
                  SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      text: 'Continue to Item Details',
                      onPressed: _canProceed ? _proceedToItemDetails : null,
                      backgroundColor: _canProceed ? AppColors.primaryColor : Colors.grey[400],
                      textColor: AppColors.textWhite,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Help text
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.grey[600],
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'You\'ll be able to add item details, photos, and special instructions on the next step.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildAddressSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required AddressModel? address,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      icon,
                      color: iconColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    address != null ? Icons.check_circle : Icons.add_circle_outline,
                    color: address != null ? Colors.green : Colors.grey[400],
                  ),
                ],
              ),
              
              if (address != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: Colors.grey[600],
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              address.address,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (address.city.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                '${address.city}, ${address.state}',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDistanceIndicator() {
    final distance = _calculateDistance();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.straighten,
            size: 16,
            color: AppColors.primaryColor,
          ),
          const SizedBox(width: 4),
          Text(
            'Distance: ${distance.toStringAsFixed(1)} km',
            style: TextStyle(
              color: AppColors.primaryColor,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAddressSuggestions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Select',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildQuickAddressChip('Current Location', Icons.my_location),
            _buildQuickAddressChip('Home', Icons.home),
            _buildQuickAddressChip('Work', Icons.work),
            _buildQuickAddressChip('Mall', Icons.shopping_bag),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickAddressChip(String label, IconData icon) {
    return ActionChip(
      avatar: Icon(icon, size: 16),
      label: Text(label),
      onPressed: () {
        // This would set a predefined address or use current location
        _showQuickAddressDialog(label);
      },
    );
  }

  void _showQuickAddressDialog(String type) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Use $type'),
        content: Text('Would you like to use your $type as pickup or delivery location?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _selectAddress(isPickup: true, predefinedType: type);
            },
            child: const Text('Pickup'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _selectAddress(isPickup: false, predefinedType: type);
            },
            child: const Text('Delivery'),
          ),
        ],
      ),
    );
  }

  Future<void> _selectAddress({required bool isPickup, String? predefinedType}) async {
    if (predefinedType != null) {
      // Handle predefined address types
      _setPredefinedAddress(isPickup, predefinedType);
      return;
    }

    final selectedAddress = await Navigator.of(context).push<AddressModel>(
      MaterialPageRoute(
        builder: (context) => AddressSelectionScreen(
          title: isPickup ? 'Select Pickup Location' : 'Select Delivery Location',
          initialAddress: isPickup ? _pickupAddress : _deliveryAddress,
          onAddressSelected: (address) {
            // This will be handled by the pop with result
          },
        ),
      ),
    );

    if (selectedAddress != null) {
      setState(() {
        if (isPickup) {
          _pickupAddress = selectedAddress;
        } else {
          _deliveryAddress = selectedAddress;
        }
      });
    }
  }

  void _setPredefinedAddress(bool isPickup, String type) {
    // This would normally load from saved addresses or use current location
    AddressModel predefinedAddress;
    
    switch (type) {
      case 'Current Location':
        predefinedAddress = const AddressModel(
          id: 'current',
          address: 'Current Location',
          latitude: 14.5995,
          longitude: 120.9842,
          city: 'Manila',
          state: 'Metro Manila',
          postalCode: '1000',
        );
        break;
      case 'Home':
        predefinedAddress = const AddressModel(
          id: 'home',
          address: '123 Home Street, Residential Area',
          latitude: 14.6042,
          longitude: 121.0044,
          city: 'Quezon City',
          state: 'Metro Manila',
          postalCode: '1100',
        );
        break;
      case 'Work':
        predefinedAddress = const AddressModel(
          id: 'work',
          address: '456 Business District, Corporate Center',
          latitude: 14.5547,
          longitude: 121.0244,
          city: 'Makati',
          state: 'Metro Manila',
          postalCode: '1200',
        );
        break;
      default:
        predefinedAddress = const AddressModel(
          id: 'mall',
          address: 'SM Megamall, EDSA',
          latitude: 14.5856,
          longitude: 121.0573,
          city: 'Mandaluyong',
          state: 'Metro Manila',
          postalCode: '1550',
        );
    }

    setState(() {
      if (isPickup) {
        _pickupAddress = predefinedAddress;
      } else {
        _deliveryAddress = predefinedAddress;
      }
    });
  }

  double _calculateDistance() {
    if (_pickupAddress == null || _deliveryAddress == null) return 0.0;
    
    // Simple distance calculation (in a real app, use proper geocoding)
    const double earthRadius = 6371; // km
    
    double lat1Rad = _pickupAddress!.latitude * (pi / 180);
    double lat2Rad = _deliveryAddress!.latitude * (pi / 180);
    double deltaLatRad = (_deliveryAddress!.latitude - _pickupAddress!.latitude) * (pi / 180);
    double deltaLngRad = (_deliveryAddress!.longitude - _pickupAddress!.longitude) * (pi / 180);

    double a = sin(deltaLatRad / 2) * sin(deltaLatRad / 2) +
        cos(lat1Rad) * cos(lat2Rad) *
        sin(deltaLngRad / 2) * sin(deltaLngRad / 2);
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  void _proceedToItemDetails() {
    if (!_canProceed) return;

    // Update delivery provider with selected addresses
    final deliveryProvider = Provider.of<DeliveryProvider>(context, listen: false);
    
    // Create initial delivery request
    final newRequest = DeliveryRequest(
      id: '',
      customerId: '', // Will be set from auth provider
      pickupAddress: DeliveryAddress(
        fullAddress: _pickupAddress!.address,
        latitude: _pickupAddress!.latitude,
        longitude: _pickupAddress!.longitude,
      ),
      deliveryAddress: DeliveryAddress(
        fullAddress: _deliveryAddress!.address,
        latitude: _deliveryAddress!.latitude,
        longitude: _deliveryAddress!.longitude,
      ),
      category: 'general', // Default category, will be set in next step
      urgencyLevel: 'standard', // Default urgency
      itemDescription: '', // Will be set in next step
      itemPhotos: [], // Will be set in next step
      specialInstructions: '', // Will be set in next step
      pickupContactName: '', // Will be set in next step
      pickupContactPhone: '', // Will be set in next step
      pickupInstructions: '', // Will be set in next step
      deliveryContactName: '', // Will be set in next step
      deliveryContactPhone: '', // Will be set in next step
      deliveryInstructions: '', // Will be set in next step
      requiresSignature: false, // Default value
      requiresId: false, // Default value
      estimatedPrice: 0.0, // Will be calculated
      estimatedDuration: 60, // Default estimate (60 minutes)
      status: 'draft', // Use string instead of enum
      createdAt: DateTime.now(),
      distance: _calculateDistance(),
    );

    // Set the draft request in provider
    deliveryProvider.setDraftRequest(newRequest);

    // Navigate to item details screen
    // Navigator.pushNamed(context, '/delivery-item-details');
    
    // For now, show a snackbar since the next screen isn't created yet
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Ready to proceed to item details screen'),
        backgroundColor: AppColors.successColor,
      ),
    );
  }
}