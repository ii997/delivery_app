import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../models/delivery_request.dart';
import '../providers/delivery_provider.dart';
import '../constants/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class DeliveryItemDetailsScreen extends StatefulWidget {
  const DeliveryItemDetailsScreen({super.key});

  @override
  State<DeliveryItemDetailsScreen> createState() => _DeliveryItemDetailsScreenState();
}

class _DeliveryItemDetailsScreenState extends State<DeliveryItemDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _itemDescriptionController = TextEditingController();
  final _specialInstructionsController = TextEditingController();
  
  List<XFile> _selectedImages = [];
  final ImagePicker _imagePicker = ImagePicker();
  bool _isLoading = false;
  String _selectedCategory = 'documents';
  String _selectedUrgency = 'standard';
  
  // Item categories
  final List<Map<String, dynamic>> _categories = [
    {'id': 'documents', 'name': 'Documents', 'icon': Icons.description, 'color': Colors.blue},
    {'id': 'food', 'name': 'Food & Beverages', 'icon': Icons.restaurant, 'color': Colors.orange},
    {'id': 'packages', 'name': 'Packages', 'icon': Icons.inbox, 'color': Colors.green},
    {'id': 'flowers', 'name': 'Flowers & Gifts', 'icon': Icons.local_florist, 'color': Colors.pink},
    {'id': 'electronics', 'name': 'Electronics', 'icon': Icons.devices, 'color': Colors.purple},
    {'id': 'clothing', 'name': 'Clothing', 'icon': Icons.checkroom, 'color': Colors.teal},
    {'id': 'medicine', 'name': 'Medicine', 'icon': Icons.local_pharmacy, 'color': Colors.red},
    {'id': 'other', 'name': 'Other', 'icon': Icons.category, 'color': Colors.grey},
  ];
  
  // Urgency levels
  final List<Map<String, dynamic>> _urgencyLevels = [
    {'id': 'standard', 'name': 'Standard', 'description': 'Within 2-4 hours', 'color': Colors.green, 'icon': Icons.schedule},
    {'id': 'express', 'name': 'Express', 'description': 'Within 1-2 hours', 'color': Colors.orange, 'icon': Icons.flash_on},
    {'id': 'rush', 'name': 'Rush', 'description': 'Within 30-60 minutes', 'color': Colors.red, 'icon': Icons.local_fire_department},
  ];

  @override
  void initState() {
    super.initState();
    _loadDraftData();
  }

  @override
  void dispose() {
    _itemDescriptionController.dispose();
    _specialInstructionsController.dispose();
    super.dispose();
  }

  void _loadDraftData() {
    final deliveryProvider = Provider.of<DeliveryProvider>(context, listen: false);
    if (deliveryProvider.draftRequest != null) {
      final draft = deliveryProvider.draftRequest!;
      _itemDescriptionController.text = draft.itemDescription;
      _specialInstructionsController.text = draft.specialInstructions;
      _selectedCategory = draft.category;
      _selectedUrgency = draft.urgencyLevel;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Item Details'),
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
                    
                    // Category selection
                    _buildSectionTitle('What are you sending?'),
                    const SizedBox(height: 12),
                    _buildCategorySelection(),
                    
                    const SizedBox(height: 24),
                    
                    // Item description
                    _buildSectionTitle('Item Description'),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: _itemDescriptionController,
                      labelText: 'Describe your item',
                      hintText: 'e.g., Documents in envelope, Hot coffee with 2 cups, etc.',
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please describe your item';
                        }
                        if (value.trim().length < 10) {
                          return 'Please provide more details (at least 10 characters)';
                        }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Item photos
                    _buildSectionTitle('Item Photos (Optional)'),
                    Text(
                      'Add photos to help the driver identify your item',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildPhotoSection(),
                    
                    const SizedBox(height: 24),
                    
                    // Urgency level
                    _buildSectionTitle('Delivery Urgency'),
                    const SizedBox(height: 12),
                    _buildUrgencySelection(),
                    
                    const SizedBox(height: 24),
                    
                    // Special instructions
                    _buildSectionTitle('Special Instructions (Optional)'),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: _specialInstructionsController,
                      labelText: 'Any special handling instructions?',
                      hintText: 'e.g., Handle with care, Keep upright, Ring doorbell twice, etc.',
                      maxLines: 3,
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Continue button
                    SizedBox(
                      width: double.infinity,
                      child: CustomButton(
                        text: 'Continue to Contact Details',
                        onPressed: _canContinue() ? _proceedToContactDetails : null,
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
          Expanded(child: Container(height: 2, color: Colors.grey[300])),
          _buildProgressStep(3, 'Contacts', false),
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

  Widget _buildCategorySelection() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _categories.length,
      itemBuilder: (context, index) {
        final category = _categories[index];
        final isSelected = _selectedCategory == category['id'];
        
        return InkWell(
          onTap: () {
            setState(() {
              _selectedCategory = category['id'];
            });
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected ? category['color'].withOpacity(0.1) : Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? category['color'] : Colors.grey[300]!,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  category['icon'],
                  color: isSelected ? category['color'] : Colors.grey[600],
                  size: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    category['name'],
                    style: TextStyle(
                      color: isSelected ? category['color'] : Colors.grey[700],
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPhotoSection() {
    return Column(
      children: [
        // Selected images
        if (_selectedImages.isNotEmpty) ...[
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _selectedImages.length,
              itemBuilder: (context, index) {
                return Container(
                  width: 100,
                  height: 100,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(_selectedImages[index].path),
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _selectedImages.removeAt(index);
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
        
        // Add photo buttons
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickImage(ImageSource.camera),
                icon: const Icon(Icons.camera_alt),
                label: const Text('Take Photo'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickImage(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('Choose from Gallery'),
              ),
            ),
          ],
        ),
        
        if (_selectedImages.length >= 5) ...[
          const SizedBox(height: 8),
          Text(
            'Maximum 5 photos allowed',
            style: TextStyle(
              color: Colors.orange[700],
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildUrgencySelection() {
    return Column(
      children: _urgencyLevels.map((urgency) {
        final isSelected = _selectedUrgency == urgency['id'];
        
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: InkWell(
            onTap: () {
              setState(() {
                _selectedUrgency = urgency['id'];
              });
            },
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? urgency['color'].withOpacity(0.1) : Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? urgency['color'] : Colors.grey[300]!,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    urgency['icon'],
                    color: isSelected ? urgency['color'] : Colors.grey[600],
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          urgency['name'],
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isSelected ? urgency['color'] : Colors.grey[800],
                          ),
                        ),
                        Text(
                          urgency['description'],
                          style: TextStyle(
                            fontSize: 12,
                            color: isSelected ? urgency['color'] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    Icon(
                      Icons.check_circle,
                      color: urgency['color'],
                    ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_selectedImages.length >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum 5 photos allowed'),
          backgroundColor: AppColors.warningColor,
        ),
      );
      return;
    }

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _selectedImages.add(image);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking image: $e'),
          backgroundColor: AppColors.errorColor,
        ),
      );
    }
  }

  bool _canContinue() {
    return _formKey.currentState?.validate() ?? false;
  }

  void _saveDraft() {
    final deliveryProvider = Provider.of<DeliveryProvider>(context, listen: false);
    if (deliveryProvider.draftRequest != null) {
      final updatedDraft = deliveryProvider.draftRequest!.copyWith(
        category: _selectedCategory,
        urgencyLevel: _selectedUrgency,
        itemDescription: _itemDescriptionController.text.trim(),
        specialInstructions: _specialInstructionsController.text.trim(),
        itemPhotos: _selectedImages.map((image) => image.path).toList(),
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

  void _proceedToContactDetails() {
    if (!_formKey.currentState!.validate()) return;

    _saveDraft(); // Save current progress
    
    // Navigate to contact details screen
    // Navigator.pushNamed(context, '/delivery-contact-details');
    
    // For now, show a snackbar since the next screen isn't created yet
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Ready to proceed to contact details screen'),
        backgroundColor: AppColors.successColor,
      ),
    );
  }
}