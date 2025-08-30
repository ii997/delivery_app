import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/delivery_request.dart';
import '../providers/delivery_provider.dart';
import '../providers/auth_provider.dart';
import '../constants/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class DeliveryContactDetailsScreen extends StatefulWidget {
  const DeliveryContactDetailsScreen({super.key});

  @override
  State<DeliveryContactDetailsScreen> createState() => _DeliveryContactDetailsScreenState();
}

class _DeliveryContactDetailsScreenState extends State<DeliveryContactDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Pickup contact controllers
  final _pickupNameController = TextEditingController();
  final _pickupPhoneController = TextEditingController();
  final _pickupInstructionsController = TextEditingController();
  
  // Delivery contact controllers
  final _deliveryNameController = TextEditingController();
  final _deliveryPhoneController = TextEditingController();
  final _deliveryInstructionsController = TextEditingController();
  
  bool _isLoading = false;
  bool _useMyDetailsForPickup = true;
  bool _useMyDetailsForDelivery = false;
  bool _requiresSignature = false;
  bool _requiresId = false;
  
  @override
  void initState() {
    super.initState();
    _loadDraftData();
    _loadUserDetails();
  }

  @override
  void dispose() {
    _pickupNameController.dispose();
    _pickupPhoneController.dispose();
    _pickupInstructionsController.dispose();
    _deliveryNameController.dispose();
    _deliveryPhoneController.dispose();
    _deliveryInstructionsController.dispose();
    super.dispose();
  }

  void _loadDraftData() {
    final deliveryProvider = Provider.of<DeliveryProvider>(context, listen: false);
    if (deliveryProvider.draftRequest != null) {
      final draft = deliveryProvider.draftRequest!;
      _pickupNameController.text = draft.pickupContactName;
      _pickupPhoneController.text = draft.pickupContactPhone;
      _pickupInstructionsController.text = draft.pickupInstructions;
      _deliveryNameController.text = draft.deliveryContactName;
      _deliveryPhoneController.text = draft.deliveryContactPhone;
      _deliveryInstructionsController.text = draft.deliveryInstructions;
      _requiresSignature = draft.requiresSignature;
      _requiresId = draft.requiresId;
    }
  }

  void _loadUserDetails() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.currentUser != null && _useMyDetailsForPickup) {
      _pickupNameController.text = authProvider.currentUser!.fullName ?? '';
      _pickupPhoneController.text = authProvider.currentUser!.phone ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Details'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: AppColors.textWhite,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Progress indicator
                    _buildProgressIndicator(),
                    
                    const SizedBox(height: 24),
                    
                    // Pickup contact section
                    _buildSectionTitle('Pickup Contact Details'),
                    Text(
                      'Who should the driver contact for pickup?',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    _buildMyDetailsToggle(
                      'Use my details for pickup',
                      _useMyDetailsForPickup,
                      (value) {
                        setState(() {
                          _useMyDetailsForPickup = value;
                          if (value) {
                            _loadUserDetails();
                          } else {
                            _pickupNameController.clear();
                            _pickupPhoneController.clear();
                          }
                        });
                      },
                    ),
                    
                    const SizedBox(height: 16),
                    
                    _buildContactForm(
                      nameController: _pickupNameController,
                      phoneController: _pickupPhoneController,
                      instructionsController: _pickupInstructionsController,
                      nameLabel: 'Pickup Contact Name',
                      phoneLabel: 'Pickup Contact Phone',
                      instructionsLabel: 'Pickup Instructions',
                      instructionsHint: 'e.g., Ring doorbell, Call when arrived, Ask for security, etc.',
                      enabled: !_useMyDetailsForPickup,
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Delivery contact section
                    _buildSectionTitle('Delivery Contact Details'),
                    Text(
                      'Who should receive the delivery?',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    _buildMyDetailsToggle(
                      'Use my details for delivery',
                      _useMyDetailsForDelivery,
                      (value) {
                        setState(() {
                          _useMyDetailsForDelivery = value;
                          if (value) {
                            final authProvider = Provider.of<AuthProvider>(context, listen: false);
                            if (authProvider.currentUser != null) {
                              _deliveryNameController.text = authProvider.currentUser!.fullName ?? '';
                              _deliveryPhoneController.text = authProvider.currentUser!.phone ?? '';
                            }
                          } else {
                            _deliveryNameController.clear();
                            _deliveryPhoneController.clear();
                          }
                        });
                      },
                    ),
                    
                    const SizedBox(height: 16),
                    
                    _buildContactForm(
                      nameController: _deliveryNameController,
                      phoneController: _deliveryPhoneController,
                      instructionsController: _deliveryInstructionsController,
                      nameLabel: 'Delivery Contact Name',
                      phoneLabel: 'Delivery Contact Phone',
                      instructionsLabel: 'Delivery Instructions',
                      instructionsHint: 'e.g., Leave at door, Hand to person only, Call before delivery, etc.',
                      enabled: !_useMyDetailsForDelivery,
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Delivery requirements
                    _buildSectionTitle('Delivery Requirements'),
                    const SizedBox(height: 16),
                    
                    _buildRequirementOption(
                      'Signature Required',
                      'Recipient must sign to confirm delivery',
                      Icons.edit,
                      _requiresSignature,
                      (value) {
                        setState(() {
                          _requiresSignature = value;
                        });
                      },
                    ),
                    
                    const SizedBox(height: 12),
                    
                    _buildRequirementOption(
                      'ID Verification Required',
                      'Recipient must show valid ID',
                      Icons.badge,
                      _requiresId,
                      (value) {
                        setState(() {
                          _requiresId = value;
                        });
                      },
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Safety reminder
                    _buildSafetyReminder(),
                    
                    const SizedBox(height: 32),
                    
                    // Continue button
                    SizedBox(
                      width: double.infinity,
                      child: CustomButton(
                        text: 'Continue to Summary',
                        onPressed: _canContinue() ? _proceedToSummary : null,
                        backgroundColor: _canContinue() ? AppColors.primaryColor : Colors.grey[400],
                        textColor: AppColors.textWhite,
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Save draft button
                    SizedBox(
                      width: double.infinity,
                      child: SecondaryButton(
                        text: 'Save as Draft',
                        onPressed: _saveDraft,
                        icon: Icons.save,
                      ),
                    ),
                  ],
                ),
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
          Expanded(child: Container(height: 2, color: Colors.grey[300])),
          _buildProgressStep(4, 'Summary', false),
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
            child: Text(
              step.toString(),
              style: TextStyle(
                color: isActive ? Colors.white : Colors.grey[600],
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
            color: isActive ? AppColors.primaryColor : Colors.grey[600],
            fontWeight: isActive ? FontWeight.w500 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildMyDetailsToggle(String title, bool value, ValueChanged<bool> onChanged) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Row(
        children: [
          Icon(
            Icons.person,
            color: AppColors.primaryColor,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: AppColors.primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildContactForm({
    required TextEditingController nameController,
    required TextEditingController phoneController,
    required TextEditingController instructionsController,
    required String nameLabel,
    required String phoneLabel,
    required String instructionsLabel,
    required String instructionsHint,
    required bool enabled,
  }) {
    return Column(
      children: [
        CustomTextField(
          controller: nameController,
          labelText: nameLabel,
          hintText: 'Enter full name',
          enabled: enabled,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter contact name';
            }
            if (value.trim().length < 2) {
              return 'Name must be at least 2 characters';
            }
            return null;
          },
        ),
        
        const SizedBox(height: 16),
        
        CustomTextField(
          controller: phoneController,
          labelText: phoneLabel,
          hintText: '+63 9XX XXX XXXX',
          keyboardType: TextInputType.phone,
          enabled: enabled,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s\(\)]')),
          ],
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter contact phone number';
            }
            if (value.trim().length < 10) {
              return 'Please enter a valid phone number';
            }
            return null;
          },
        ),
        
        const SizedBox(height: 16),
        
        CustomTextField(
          controller: instructionsController,
          labelText: instructionsLabel,
          hintText: instructionsHint,
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _buildRequirementOption(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: value ? Colors.orange[50] : Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: value ? Colors.orange[200]! : Colors.grey[300]!,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: value ? Colors.orange[700] : Colors.grey[600],
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: value ? Colors.orange[700] : Colors.grey[800],
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: value ? Colors.orange[600] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.orange[700],
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyReminder() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.security,
            color: Colors.green[700],
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Safety Reminder',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green[700],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Please ensure all contact details are accurate. Our drivers will use this information to coordinate pickup and delivery safely.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _canContinue() {
    return _formKey.currentState?.validate() ?? false;
  }

  void _saveDraft() {
    final deliveryProvider = Provider.of<DeliveryProvider>(context, listen: false);
    if (deliveryProvider.draftRequest != null) {
      final updatedDraft = deliveryProvider.draftRequest!.copyWith(
        pickupContactName: _pickupNameController.text.trim(),
        pickupContactPhone: _pickupPhoneController.text.trim(),
        pickupInstructions: _pickupInstructionsController.text.trim(),
        deliveryContactName: _deliveryNameController.text.trim(),
        deliveryContactPhone: _deliveryPhoneController.text.trim(),
        deliveryInstructions: _deliveryInstructionsController.text.trim(),
        requiresSignature: _requiresSignature,
        requiresId: _requiresId,
      );
      
      deliveryProvider.updateDraftRequest(updatedDraft);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Draft saved successfully'),
          backgroundColor: AppColors.successColor,
        ),
      );
    }
  }

  void _proceedToSummary() {
    if (!_formKey.currentState!.validate()) return;

    _saveDraft(); // Save current progress
    
    // Navigate to summary screen
    // Navigator.pushNamed(context, '/delivery-summary');
    
    // For now, show a snackbar since the next screen isn't created yet
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Ready to proceed to delivery summary screen'),
        backgroundColor: AppColors.successColor,
      ),
    );
  }
}