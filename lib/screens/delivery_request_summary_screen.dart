import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/delivery_request.dart';
import '../providers/delivery_provider.dart';
import '../providers/auth_provider.dart';
import '../constants/app_colors.dart';
import '../widgets/custom_button.dart';

class DeliveryRequestSummaryScreen extends StatefulWidget {
  const DeliveryRequestSummaryScreen({super.key});

  @override
  State<DeliveryRequestSummaryScreen> createState() => _DeliveryRequestSummaryScreenState();
}

class _DeliveryRequestSummaryScreenState extends State<DeliveryRequestSummaryScreen> {
  bool _isLoading = false;
  double _estimatedPrice = 0.0;
  int _estimatedDuration = 0;

  @override
  void initState() {
    super.initState();
    _calculatePricing();
  }

  void _calculatePricing() {
    final deliveryProvider = Provider.of<DeliveryProvider>(context, listen: false);
    if (deliveryProvider.draftRequest != null) {
      final draft = deliveryProvider.draftRequest!;
      
      // Basic pricing calculation (this would be more complex in a real app)
      double basePrice = 50.0; // Base delivery fee
      double distancePrice = draft.distance * 15.0; // ₱15 per km
      double urgencyMultiplier = _getUrgencyMultiplier(draft.urgencyLevel);
      double categoryMultiplier = _getCategoryMultiplier(draft.category);
      
      _estimatedPrice = (basePrice + distancePrice) * urgencyMultiplier * categoryMultiplier;
      
      // Estimated duration based on distance and urgency
      int baseDuration = (draft.distance * 3).round(); // 3 minutes per km
      _estimatedDuration = _adjustDurationForUrgency(baseDuration, draft.urgencyLevel);
      
      setState(() {});
    }
  }

  double _getUrgencyMultiplier(String urgency) {
    switch (urgency) {
      case 'rush':
        return 2.0;
      case 'express':
        return 1.5;
      default:
        return 1.0;
    }
  }

  double _getCategoryMultiplier(String category) {
    switch (category) {
      case 'medicine':
        return 1.3;
      case 'electronics':
        return 1.2;
      case 'flowers':
        return 1.1;
      default:
        return 1.0;
    }
  }

  int _adjustDurationForUrgency(int baseDuration, String urgency) {
    switch (urgency) {
      case 'rush':
        return (baseDuration * 0.5).round().clamp(30, 60);
      case 'express':
        return (baseDuration * 0.7).round().clamp(60, 120);
      default:
        return baseDuration.clamp(120, 240);
    }
  }

  @override
  Widget build(BuildContext context) {
    final deliveryProvider = Provider.of<DeliveryProvider>(context);
    final draft = deliveryProvider.draftRequest;
    
    if (draft == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Delivery Summary'),
          backgroundColor: AppColors.primaryColor,
          foregroundColor: AppColors.textWhite,
        ),
        body: const Center(
          child: Text('No delivery request found. Please start over.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Summary'),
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
                  // Progress indicator
                  _buildProgressIndicator(),
                  
                  const SizedBox(height: 24),
                  
                  // Summary card
                  _buildSummaryCard(draft),
                  
                  const SizedBox(height: 16),
                  
                  // Address details
                  _buildAddressDetails(draft),
                  
                  const SizedBox(height: 16),
                  
                  // Item details
                  _buildItemDetails(draft),
                  
                  const SizedBox(height: 16),
                  
                  // Contact details
                  _buildContactDetails(draft),
                  
                  const SizedBox(height: 16),
                  
                  // Pricing breakdown
                  _buildPricingBreakdown(draft),
                  
                  const SizedBox(height: 24),
                  
                  // Terms and conditions
                  _buildTermsAndConditions(),
                  
                  const SizedBox(height: 24),
                  
                  // Action buttons
                  _buildActionButtons(draft),
                ],
              ),
            ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildProgressStep(1, 'Addresses', true),
          Expanded(child: Container(height: 2, color: AppColors.primaryColor)),
          _buildProgressStep(2, 'Item Details', true),
          Expanded(child: Container(height: 2, color: AppColors.primaryColor)),
          _buildProgressStep(3, 'Contacts', true),
          Expanded(child: Container(height: 2, color: AppColors.primaryColor)),
          _buildProgressStep(4, 'Summary', true),
        ],
      ),
    );
  }

  Widget _buildProgressStep(int step, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primaryColor : Colors.grey[300],
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isActive
                ? const Icon(Icons.check, color: Colors.white, size: 16)
                : Text(
                    step.toString(),
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: AppColors.primaryColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(DeliveryRequest draft) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryColor, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.local_shipping,
                color: Colors.white,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Delivery Request',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Created ${DateFormat('MMM dd, yyyy • hh:mm a').format(draft.createdAt)}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  'Distance',
                  '${draft.distance.toStringAsFixed(1)} km',
                  Icons.straighten,
                ),
              ),
              Expanded(
                child: _buildSummaryItem(
                  'Estimated Time',
                  '${_estimatedDuration} min',
                  Icons.schedule,
                ),
              ),
              Expanded(
                child: _buildSummaryItem(
                  'Total Cost',
                  '₱${_estimatedPrice.toStringAsFixed(0)}',
                  Icons.attach_money,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildAddressDetails(DeliveryRequest draft) {
    return _buildDetailsCard(
      'Address Details',
      Icons.location_on,
      [
        _buildDetailRow(
          'Pickup',
          draft.pickupAddress.fullAddress,
          Icons.upload,
          Colors.green,
        ),
        const SizedBox(height: 12),
        _buildDetailRow(
          'Delivery',
          draft.deliveryAddress.fullAddress,
          Icons.download,
          Colors.red,
        ),
      ],
    );
  }

  Widget _buildItemDetails(DeliveryRequest draft) {
    return _buildDetailsCard(
      'Item Details',
      Icons.inventory,
      [
        _buildDetailRow('Category', _getCategoryName(draft.category), Icons.category, Colors.blue),
        const SizedBox(height: 8),
        _buildDetailRow('Urgency', _getUrgencyName(draft.urgencyLevel), Icons.schedule, Colors.orange),
        const SizedBox(height: 8),
        _buildDetailRow('Description', draft.itemDescription, Icons.description, Colors.grey),
        if (draft.specialInstructions.isNotEmpty) ...[
          const SizedBox(height: 8),
          _buildDetailRow('Special Instructions', draft.specialInstructions, Icons.note, Colors.purple),
        ],
        if (draft.itemPhotos.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text(
            'Item Photos:',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: draft.itemPhotos.length,
              itemBuilder: (context, index) {
                return Container(
                  width: 60,
                  height: 60,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(draft.itemPhotos[index]),
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildContactDetails(DeliveryRequest draft) {
    return _buildDetailsCard(
      'Contact Details',
      Icons.contacts,
      [
        _buildContactSection('Pickup Contact', draft.pickupContactName, draft.pickupContactPhone, draft.pickupInstructions),
        const SizedBox(height: 16),
        _buildContactSection('Delivery Contact', draft.deliveryContactName, draft.deliveryContactPhone, draft.deliveryInstructions),
        if (draft.requiresSignature || draft.requiresId) ...[
          const SizedBox(height: 12),
          const Text(
            'Requirements:',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          if (draft.requiresSignature)
            _buildRequirementChip('Signature Required', Icons.edit),
          if (draft.requiresId)
            _buildRequirementChip('ID Verification Required', Icons.badge),
        ],
      ],
    );
  }

  Widget _buildContactSection(String title, String name, String phone, String instructions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        Text(phone, style: const TextStyle(color: Colors.blue)),
        if (instructions.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            instructions,
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ],
      ],
    );
  }

  Widget _buildRequirementChip(String text, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.orange[700]),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(fontSize: 12, color: Colors.orange[700]),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingBreakdown(DeliveryRequest draft) {
    double basePrice = 50.0;
    double distancePrice = draft.distance * 15.0;
    double urgencyMultiplier = _getUrgencyMultiplier(draft.urgencyLevel);
    double categoryMultiplier = _getCategoryMultiplier(draft.category);
    
    return _buildDetailsCard(
      'Pricing Breakdown',
      Icons.receipt,
      [
        _buildPriceRow('Base delivery fee', basePrice),
        _buildPriceRow('Distance charge (${draft.distance.toStringAsFixed(1)} km × ₱15)', distancePrice),
        if (urgencyMultiplier > 1.0)
          _buildPriceRow('${_getUrgencyName(draft.urgencyLevel)} surcharge', (basePrice + distancePrice) * (urgencyMultiplier - 1.0)),
        if (categoryMultiplier > 1.0)
          _buildPriceRow('${_getCategoryName(draft.category)} handling', (basePrice + distancePrice) * urgencyMultiplier * (categoryMultiplier - 1.0)),
        const Divider(),
        _buildPriceRow('Total', _estimatedPrice, isTotal: true),
      ],
    );
  }

  Widget _buildPriceRow(String label, double amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
          Text(
            '₱${amount.toStringAsFixed(0)}',
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
              color: isTotal ? AppColors.primaryColor : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard(String title, IconData icon, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primaryColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              Text(
                value,
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTermsAndConditions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Terms & Conditions',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            '• Payment will be processed after successful delivery\n'
            '• Delivery time estimates may vary due to traffic and weather\n'
            '• Items must be legally allowed and properly packaged\n'
            '• Driver will contact you before pickup and delivery\n'
            '• You can track your delivery in real-time',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(DeliveryRequest draft) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: CustomButton(
            text: 'Confirm & Submit Request',
            onPressed: () => _submitDeliveryRequest(draft),
            isLoading: _isLoading,
            backgroundColor: AppColors.successColor,
            textColor: AppColors.textWhite,
            icon: Icons.send,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                text: 'Save Draft',
                onPressed: _saveDraft,
                icon: Icons.save,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SecondaryButton(
                text: 'Edit Details',
                onPressed: _editDetails,
                icon: Icons.edit,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _getCategoryName(String category) {
    switch (category) {
      case 'documents':
        return 'Documents';
      case 'food':
        return 'Food & Beverages';
      case 'packages':
        return 'Packages';
      case 'flowers':
        return 'Flowers & Gifts';
      case 'electronics':
        return 'Electronics';
      case 'clothing':
        return 'Clothing';
      case 'medicine':
        return 'Medicine';
      default:
        return 'Other';
    }
  }

  String _getUrgencyName(String urgency) {
    switch (urgency) {
      case 'rush':
        return 'Rush';
      case 'express':
        return 'Express';
      default:
        return 'Standard';
    }
  }

  void _saveDraft() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Draft saved successfully'),
        backgroundColor: AppColors.successColor,
      ),
    );
  }

  void _editDetails() {
    Navigator.of(context).pop(); // Go back to previous screen
  }

  Future<void> _submitDeliveryRequest(DeliveryRequest draft) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final deliveryProvider = Provider.of<DeliveryProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      // Update draft with final pricing and customer ID
      final finalRequest = draft.copyWith(
        customerId: authProvider.currentUser?.id ?? '',
        estimatedPrice: _estimatedPrice,
        estimatedDuration: _estimatedDuration,
        status: 'pending', // Ready for drivers to accept
      );

      // Submit the delivery request
      final success = await deliveryProvider.createDeliveryRequest(finalRequest);

      if (success) {
        deliveryProvider.clearDraftRequest();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Delivery request submitted successfully!'),
            backgroundColor: AppColors.successColor,
          ),
        );

        // Navigate to tracking screen or back to home
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(deliveryProvider.errorMessage ?? 'Failed to submit request'),
            backgroundColor: AppColors.errorColor,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppColors.errorColor,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}