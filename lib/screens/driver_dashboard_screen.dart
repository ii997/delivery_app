import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/driver_provider.dart';
import '../providers/auth_provider.dart';
import '../constants/app_colors.dart';
import '../widgets/custom_button.dart';
import '../models/delivery_request.dart';

class DriverDashboardScreen extends StatefulWidget {
  const DriverDashboardScreen({super.key});

  @override
  State<DriverDashboardScreen> createState() => _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends State<DriverDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDriverData();
    });
  }

  Future<void> _loadDriverData() async {
    final driverProvider = Provider.of<DriverProvider>(context, listen: false);
    await driverProvider.loadDriverStats();
    if (driverProvider.isOnline) {
      await driverProvider.loadAvailableDeliveries();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Dashboard'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: AppColors.textWhite,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).pushNamed('/profile');
            },
            icon: const Icon(Icons.person),
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).pushNamed('/settings');
            },
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: Consumer<DriverProvider>(
        builder: (context, driverProvider, child) {
          if (driverProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: _loadDriverData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusCard(driverProvider),
                  const SizedBox(height: 16),
                  _buildEarningsCard(driverProvider),
                  const SizedBox(height: 16),
                  _buildShiftCard(driverProvider),
                  const SizedBox(height: 16),
                  if (driverProvider.isOnline) ...[
                    _buildAvailableDeliveriesSection(driverProvider),
                    const SizedBox(height: 16),
                  ],
                  if (driverProvider.hasActiveDelivery) ...[
                    _buildActiveDeliveryCard(driverProvider),
                    const SizedBox(height: 16),
                  ],
                  _buildQuickActionsCard(driverProvider),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusCard(DriverProvider driverProvider) {
    final statusColor = _getStatusColor(driverProvider.status);
    final statusIcon = _getStatusIcon(driverProvider.status);
    final statusText = _getStatusText(driverProvider.status);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(statusIcon, color: statusColor, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        statusText,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                      Text(
                        _getStatusDescription(driverProvider.status),
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: driverProvider.isOnline || driverProvider.isBusy,
                  onChanged: driverProvider.hasActiveDelivery
                      ? null // Disable toggle if there's an active delivery
                      : (value) => driverProvider.toggleOnlineStatus(),
                  activeColor: AppColors.successColor,
                ),
              ],
            ),
            
            if (driverProvider.error != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.errorColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: AppColors.errorColor, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        driverProvider.error!,
                        style: TextStyle(
                          color: AppColors.errorColor,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: driverProvider.clearError,
                      icon: Icon(Icons.close, color: AppColors.errorColor, size: 16),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEarningsCard(DriverProvider driverProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.account_balance_wallet, color: AppColors.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Earnings',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildEarningItem(
                    'Today',
                    '₱${driverProvider.todayEarnings.toStringAsFixed(2)}',
                    Icons.today,
                    AppColors.successColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildEarningItem(
                    'This Week',
                    '₱${driverProvider.weekEarnings.toStringAsFixed(2)}',
                    Icons.date_range,
                    Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildEarningItem(
                    'This Month',
                    '₱${driverProvider.monthEarnings.toStringAsFixed(2)}',
                    Icons.calendar_month,
                    Colors.purple,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildEarningItem(
                    'Total Trips',
                    '${driverProvider.totalDeliveries}',
                    Icons.local_shipping,
                    AppColors.warningColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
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
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShiftCard(DriverProvider driverProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.access_time, color: AppColors.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Shift Status',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (!driverProvider.isShiftActive && driverProvider.shiftStatus == DriverShiftStatus.notStarted) ...[
              Center(
                child: Column(
                  children: [
                    Icon(Icons.play_circle_outline, size: 48, color: Colors.grey[400]),
                    const SizedBox(height: 8),
                    Text(
                      'Ready to start your shift?',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: CustomButton(
                        text: 'Start Shift',
                        onPressed: driverProvider.startShift,
                        icon: Icons.play_arrow,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Started At',
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                        Text(
                          driverProvider.shiftStartTime != null
                              ? _formatTime(driverProvider.shiftStartTime!)
                              : 'Not started',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Duration',
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                        Text(
                          _formatDuration(driverProvider.shiftDuration),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: driverProvider.toggleShiftPause,
                      icon: Icon(driverProvider.shiftStatus == DriverShiftStatus.paused
                          ? Icons.play_arrow
                          : Icons.pause),
                      label: Text(driverProvider.shiftStatus == DriverShiftStatus.paused
                          ? 'Resume'
                          : 'Break'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: driverProvider.hasActiveDelivery
                          ? null
                          : driverProvider.endShift,
                      icon: const Icon(Icons.stop),
                      label: const Text('End Shift'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.errorColor,
                        foregroundColor: AppColors.textWhite,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAvailableDeliveriesSection(DriverProvider driverProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Available Deliveries',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushNamed('/available-deliveries');
                  },
                  icon: const Icon(Icons.visibility),
                  label: const Text('View All'),
                ),
                TextButton.icon(
                  onPressed: driverProvider.loadAvailableDeliveries,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        
        if (driverProvider.availableDeliveries.isEmpty) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.inbox, size: 48, color: Colors.grey[400]),
                    const SizedBox(height: 8),
                    Text(
                      'No deliveries available',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pull to refresh or check back later',
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ] else ...[
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: driverProvider.availableDeliveries.length,
            itemBuilder: (context, index) {
              final delivery = driverProvider.availableDeliveries[index];
              return _buildDeliveryCard(delivery, driverProvider);
            },
          ),
        ],
      ],
    );
  }

  Widget _buildDeliveryCard(DeliveryRequest delivery, DriverProvider driverProvider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(delivery.category).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    delivery.category.toUpperCase(),
                    style: TextStyle(
                      color: _getCategoryColor(delivery.category),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '₱${delivery.estimatedPrice?.toStringAsFixed(2) ?? '0.00'}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.successColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              delivery.itemDescription,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            _buildAddressRow(Icons.location_on, delivery.pickupAddress.fullAddress, Colors.blue),
            const SizedBox(height: 4),
            _buildAddressRow(Icons.flag, delivery.deliveryAddress.fullAddress, AppColors.errorColor),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.route, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  '${delivery.distance?.toStringAsFixed(1)} km',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                const SizedBox(width: 16),
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  _getEstimatedTime(delivery.distance ?? 0),
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                text: 'Accept Delivery',
                onPressed: () => driverProvider.acceptDelivery(delivery),
                icon: Icons.check,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressRow(IconData icon, String address, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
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

  Widget _buildActiveDeliveryCard(DriverProvider driverProvider) {
    final delivery = driverProvider.activeDelivery!;
    
    return Card(
      color: AppColors.primaryColor.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.local_shipping, color: AppColors.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Active Delivery',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              delivery.itemDescription,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            _buildAddressRow(Icons.location_on, delivery.pickupAddress.fullAddress, Colors.blue),
            const SizedBox(height: 4),
            _buildAddressRow(Icons.flag, delivery.deliveryAddress.fullAddress, AppColors.errorColor),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                text: 'View Delivery Details',
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    '/driver-home/delivery-details/${delivery.id}',
                  );
                },
                icon: Icons.visibility,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsCard(DriverProvider driverProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionButton(
                    'Earnings',
                    Icons.analytics,
                    () => _showEarningsDetails(driverProvider),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickActionButton(
                    'Application',
                    Icons.description,
                    () => Navigator.of(context).pushNamed('/application-status'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionButton(
                    'Support',
                    Icons.help_outline,
                    () => _showSupportDialog(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickActionButton(
                    'Vehicle',
                    Icons.directions_car,
                    () => Navigator.of(context).pushNamed('/vehicle-information'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(String label, IconData icon, VoidCallback onPressed) {
    return OutlinedButton(
      onPressed: onPressed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  // Helper methods
  Color _getStatusColor(DriverStatus status) {
    switch (status) {
      case DriverStatus.online:
        return AppColors.successColor;
      case DriverStatus.busy:
        return Colors.orange;
      case DriverStatus.onBreak:
        return Colors.blue;
      case DriverStatus.offline:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(DriverStatus status) {
    switch (status) {
      case DriverStatus.online:
        return Icons.check_circle;
      case DriverStatus.busy:
        return Icons.local_shipping;
      case DriverStatus.onBreak:
        return Icons.pause_circle;
      case DriverStatus.offline:
        return Icons.offline_bolt;
    }
  }

  String _getStatusText(DriverStatus status) {
    switch (status) {
      case DriverStatus.online:
        return 'Online';
      case DriverStatus.busy:
        return 'Busy';
      case DriverStatus.onBreak:
        return 'On Break';
      case DriverStatus.offline:
        return 'Offline';
    }
  }

  String _getStatusDescription(DriverStatus status) {
    switch (status) {
      case DriverStatus.online:
        return 'Ready to accept deliveries';
      case DriverStatus.busy:
        return 'Currently on a delivery';
      case DriverStatus.onBreak:
        return 'Taking a break';
      case DriverStatus.offline:
        return 'Not accepting deliveries';
    }
  }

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

  String _getEstimatedTime(double distance) {
    final minutes = (distance / 0.5).round(); // Assuming 30 km/h average speed
    return '${minutes}min';
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours}h ${minutes}m';
  }

  void _showEarningsDetails(DriverProvider driverProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Earnings Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildEarningDetailRow('Today', driverProvider.todayEarnings),
            _buildEarningDetailRow('This Week', driverProvider.weekEarnings),
            _buildEarningDetailRow('This Month', driverProvider.monthEarnings),
            const Divider(),
            _buildEarningDetailRow('Total Deliveries', driverProvider.totalDeliveries.toDouble(), isCount: true),
            _buildEarningDetailRow('Average Rating', driverProvider.averageRating, isRating: true),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildEarningDetailRow(String label, double value, {bool isCount = false, bool isRating = false}) {
    String valueText;
    if (isCount) {
      valueText = value.toInt().toString();
    } else if (isRating) {
      valueText = '${value.toStringAsFixed(1)} ⭐';
    } else {
      valueText = '₱${value.toStringAsFixed(2)}';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            valueText,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void _showSupportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Support'),
        content: const Text('Contact support for assistance:\n\nPhone: +63 2 8123 4567\nEmail: support@deliveryapp.com'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}