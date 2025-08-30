import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/driver_provider.dart';
import '../constants/app_colors.dart';
import '../models/delivery_request.dart';
import '../widgets/custom_button.dart';

class AvailableDeliveriesScreen extends StatefulWidget {
  const AvailableDeliveriesScreen({super.key});

  @override
  State<AvailableDeliveriesScreen> createState() => _AvailableDeliveriesScreenState();
}

class _AvailableDeliveriesScreenState extends State<AvailableDeliveriesScreen> {
  String _selectedCategory = 'all';
  String _selectedUrgency = 'all';
  String _sortBy = 'distance'; // distance, price, time
  List<DeliveryRequest> _filteredDeliveries = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDeliveries();
    });
  }

  Future<void> _loadDeliveries() async {
    final driverProvider = Provider.of<DriverProvider>(context, listen: false);
    await driverProvider.loadAvailableDeliveries();
    _applyFiltersAndSort();
  }

  void _applyFiltersAndSort() {
    final driverProvider = Provider.of<DriverProvider>(context, listen: false);
    List<DeliveryRequest> deliveries = List.from(driverProvider.availableDeliveries);

    // Apply filters
    if (_selectedCategory != 'all') {
      deliveries = deliveries.where((d) => d.category == _selectedCategory).toList();
    }
    
    if (_selectedUrgency != 'all') {
      deliveries = deliveries.where((d) => d.urgencyLevel == _selectedUrgency).toList();
    }

    // Apply sorting
    switch (_sortBy) {
      case 'distance':
        deliveries.sort((a, b) => a.distance.compareTo(b.distance));
        break;
      case 'price':
        deliveries.sort((a, b) => (b.estimatedPrice).compareTo(a.estimatedPrice));
        break;
      case 'time':
        deliveries.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
    }

    setState(() {
      _filteredDeliveries = deliveries;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Deliveries'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: AppColors.textWhite,
        actions: [
          IconButton(
            onPressed: _showFilterDialog,
            icon: const Icon(Icons.filter_list),
          ),
          IconButton(
            onPressed: _loadDeliveries,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Consumer<DriverProvider>(
        builder: (context, driverProvider, child) {
          if (driverProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!driverProvider.isOnline) {
            return _buildOfflineState();
          }

          if (driverProvider.error != null) {
            return _buildErrorState(driverProvider.error!, driverProvider);
          }

          return RefreshIndicator(
            onRefresh: _loadDeliveries,
            child: Column(
              children: [
                _buildStatsHeader(driverProvider),
                _buildFilterChips(),
                Expanded(
                  child: _filteredDeliveries.isEmpty
                      ? _buildEmptyState()
                      : _buildDeliveriesList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatsHeader(DriverProvider driverProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withOpacity(0.1),
        border: Border(
          bottom: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              'Available',
              '${driverProvider.availableDeliveries.length}',
              Icons.local_shipping,
              AppColors.primaryColor,
            ),
          ),
          Expanded(
            child: _buildStatItem(
              'Filtered',
              '${_filteredDeliveries.length}',
              Icons.filter_list,
              Colors.blue,
            ),
          ),
          Expanded(
            child: _buildStatItem(
              'Total Earnings',
              '₱${_calculateTotalEarnings().toStringAsFixed(0)}',
              Icons.attach_money,
              AppColors.successColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildSortChip('Sort: ${_getSortLabel()}', Icons.sort, () => _showSortDialog()),
          const SizedBox(width: 8),
          _buildFilterChip('Category: ${_getCategoryLabel()}', _selectedCategory != 'all'),
          const SizedBox(width: 8),
          _buildFilterChip('Urgency: ${_getUrgencyLabel()}', _selectedUrgency != 'all'),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isActive) {
    return FilterChip(
      label: Text(label),
      selected: isActive,
      onSelected: (_) => _showFilterDialog(),
      selectedColor: AppColors.primaryColor.withOpacity(0.2),
      checkmarkColor: AppColors.primaryColor,
    );
  }

  Widget _buildSortChip(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Chip(
        avatar: Icon(icon, size: 16),
        label: Text(label),
        backgroundColor: Colors.grey[200],
      ),
    );
  }

  Widget _buildDeliveriesList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredDeliveries.length,
      itemBuilder: (context, index) {
        return _buildDeliveryCard(_filteredDeliveries[index]);
      },
    );
  }

  Widget _buildDeliveryCard(DeliveryRequest delivery) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: InkWell(
        onTap: () => _showDeliveryDetails(delivery),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with category and price
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getCategoryColor(delivery.category).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getCategoryIcon(delivery.category),
                          size: 14,
                          color: _getCategoryColor(delivery.category),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          delivery.category.toUpperCase(),
                          style: TextStyle(
                            color: _getCategoryColor(delivery.category),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getUrgencyColor(delivery.urgencyLevel).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      delivery.urgencyLevel.toUpperCase(),
                      style: TextStyle(
                        color: _getUrgencyColor(delivery.urgencyLevel),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '₱${delivery.estimatedPrice.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.successColor,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Item description
              Text(
                delivery.itemDescription,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: 8),
              
              // Addresses
              _buildAddressRow(
                Icons.location_on,
                'Pickup',
                delivery.pickupAddress.fullAddress,
                Colors.blue,
              ),
              const SizedBox(height: 4),
              _buildAddressRow(
                Icons.flag,
                'Drop-off',
                delivery.deliveryAddress.fullAddress,
                AppColors.errorColor,
              ),
              
              const SizedBox(height: 12),
              
              // Delivery stats
              Row(
                children: [
                  _buildStatIcon(Icons.route, '${delivery.distance.toStringAsFixed(1)} km'),
                  const SizedBox(width: 16),
                  _buildStatIcon(Icons.access_time, '${delivery.estimatedDuration} min'),
                  const SizedBox(width: 16),
                  _buildStatIcon(Icons.schedule, _formatTimeAgo(delivery.createdAt)),
                  const Spacer(),
                  if (delivery.requiresSignature)
                    const Icon(Icons.edit, size: 16, color: Colors.orange),
                  if (delivery.requiresId) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.badge, size: 16, color: Colors.red),
                  ],
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showDeliveryDetails(delivery),
                      icon: const Icon(Icons.visibility),
                      label: const Text('View Details'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Consumer<DriverProvider>(
                      builder: (context, driverProvider, child) {
                        return CustomButton(
                          text: 'Accept',
                          onPressed: driverProvider.isLoading
                              ? null
                              : () => _acceptDelivery(delivery),
                          icon: Icons.check,
                          isLoading: driverProvider.isLoading,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddressRow(IconData icon, String label, String address, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w600,
          ),
        ),
        Expanded(
          child: Text(
            address,
            style: TextStyle(fontSize: 12, color: Colors.grey[700]),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildStatIcon(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(color: Colors.grey[600], fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildOfflineState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'You\'re Offline',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Go online to see available delivery requests',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                final driverProvider = Provider.of<DriverProvider>(context, listen: false);
                driverProvider.toggleOnlineStatus();
              },
              icon: const Icon(Icons.power_settings_new),
              label: const Text('Go Online'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No Deliveries Available',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'New delivery requests will appear here when available',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadDeliveries,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String error, DriverProvider driverProvider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.errorColor),
            const SizedBox(height: 16),
            Text(
              'Error Loading Deliveries',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                driverProvider.clearError();
                _loadDeliveries();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Deliveries'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Category:'),
                DropdownButton<String>(
                  value: _selectedCategory,
                  isExpanded: true,
                  onChanged: (value) => setState(() => _selectedCategory = value!),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('All Categories')),
                    DropdownMenuItem(value: 'food', child: Text('Food')),
                    DropdownMenuItem(value: 'documents', child: Text('Documents')),
                    DropdownMenuItem(value: 'packages', child: Text('Packages')),
                    DropdownMenuItem(value: 'groceries', child: Text('Groceries')),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Urgency:'),
                DropdownButton<String>(
                  value: _selectedUrgency,
                  isExpanded: true,
                  onChanged: (value) => setState(() => _selectedUrgency = value!),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('All Urgency Levels')),
                    DropdownMenuItem(value: 'standard', child: Text('Standard')),
                    DropdownMenuItem(value: 'express', child: Text('Express')),
                    DropdownMenuItem(value: 'rush', child: Text('Rush')),
                  ],
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _selectedCategory = 'all';
                _selectedUrgency = 'all';
              });
              _applyFiltersAndSort();
              Navigator.of(context).pop();
            },
            child: const Text('Clear'),
          ),
          ElevatedButton(
            onPressed: () {
              _applyFiltersAndSort();
              Navigator.of(context).pop();
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _showSortDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sort Deliveries'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Distance (Nearest first)'),
              value: 'distance',
              groupValue: _sortBy,
              onChanged: (value) {
                setState(() => _sortBy = value!);
                _applyFiltersAndSort();
                Navigator.of(context).pop();
              },
            ),
            RadioListTile<String>(
              title: const Text('Price (Highest first)'),
              value: 'price',
              groupValue: _sortBy,
              onChanged: (value) {
                setState(() => _sortBy = value!);
                _applyFiltersAndSort();
                Navigator.of(context).pop();
              },
            ),
            RadioListTile<String>(
              title: const Text('Time (Newest first)'),
              value: 'time',
              groupValue: _sortBy,
              onChanged: (value) {
                setState(() => _sortBy = value!);
                _applyFiltersAndSort();
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeliveryDetails(DeliveryRequest delivery) {
    Navigator.of(context).pushNamed(
      '/driver-home/delivery-details/${delivery.id}',
    );
  }

  Future<void> _acceptDelivery(DeliveryRequest delivery) async {
    final driverProvider = Provider.of<DriverProvider>(context, listen: false);
    await driverProvider.acceptDelivery(delivery);
    
    if (driverProvider.error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Delivery accepted: ${delivery.itemDescription}'),
          backgroundColor: AppColors.successColor,
        ),
      );
      Navigator.of(context).pop(); // Go back to dashboard
    }
  }

  // Helper methods
  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Colors.orange;
      case 'documents':
        return Colors.blue;
      case 'packages':
        return Colors.green;
      case 'groceries':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant;
      case 'documents':
        return Icons.description;
      case 'packages':
        return Icons.inventory;
      case 'groceries':
        return Icons.shopping_cart;
      default:
        return Icons.local_shipping;
    }
  }

  Color _getUrgencyColor(String urgency) {
    switch (urgency.toLowerCase()) {
      case 'rush':
        return AppColors.errorColor;
      case 'express':
        return AppColors.warningColor;
      case 'standard':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  double _calculateTotalEarnings() {
    return _filteredDeliveries.fold(0.0, (sum, delivery) => sum + delivery.estimatedPrice);
  }

  String _getSortLabel() {
    switch (_sortBy) {
      case 'distance':
        return 'Distance';
      case 'price':
        return 'Price';
      case 'time':
        return 'Time';
      default:
        return 'Default';
    }
  }

  String _getCategoryLabel() {
    switch (_selectedCategory) {
      case 'all':
        return 'All';
      case 'food':
        return 'Food';
      case 'documents':
        return 'Documents';
      case 'packages':
        return 'Packages';
      case 'groceries':
        return 'Groceries';
      default:
        return 'All';
    }
  }

  String _getUrgencyLabel() {
    switch (_selectedUrgency) {
      case 'all':
        return 'All';
      case 'standard':
        return 'Standard';
      case 'express':
        return 'Express';
      case 'rush':
        return 'Rush';
      default:
        return 'All';
    }
  }

  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}