import 'package:flutter/material.dart';
import '../models/driver_application.dart';
import '../services/driver_approval_service.dart';
import '../constants/app_colors.dart';
import '../widgets/custom_button.dart';

class AdminDriverApprovalScreen extends StatefulWidget {
  const AdminDriverApprovalScreen({super.key});

  @override
  State<AdminDriverApprovalScreen> createState() => _AdminDriverApprovalScreenState();
}

class _AdminDriverApprovalScreenState extends State<AdminDriverApprovalScreen> 
    with TickerProviderStateMixin {
  late TabController _tabController;
  List<DriverApplication> _pendingApplications = [];
  List<DriverApplication> _reviewedApplications = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadApplications();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadApplications() async {
    try {
      setState(() => _isLoading = true);
      
      final pending = await DriverApprovalService.getPendingApplications();
      
      setState(() {
        _pendingApplications = pending
            .where((app) => app.status == DriverApplicationStatus.pending ||
                          app.status == DriverApplicationStatus.underReview)
            .toList();
        _reviewedApplications = pending
            .where((app) => app.status == DriverApplicationStatus.approved ||
                          app.status == DriverApplicationStatus.rejected)
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Applications'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: AppColors.textWhite,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.textWhite,
          labelColor: AppColors.textWhite,
          unselectedLabelColor: AppColors.textWhite.withOpacity(0.7),
          tabs: [
            Tab(
              text: 'Pending (${_pendingApplications.length})',
              icon: const Icon(Icons.hourglass_empty),
            ),
            Tab(
              text: 'Reviewed (${_reviewedApplications.length})',
              icon: const Icon(Icons.check_circle_outline),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _loadApplications,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildErrorState()
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildPendingTab(),
                    _buildReviewedTab(),
                  ],
                ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.errorColor),
            const SizedBox(height: 16),
            Text(
              'Error Loading Applications',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Retry',
              onPressed: _loadApplications,
              icon: Icons.refresh,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingTab() {
    if (_pendingApplications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No Pending Applications',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'All applications have been reviewed.',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _pendingApplications.length,
      itemBuilder: (context, index) {
        return _buildApplicationCard(_pendingApplications[index], isPending: true);
      },
    );
  }

  Widget _buildReviewedTab() {
    if (_reviewedApplications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No Reviewed Applications',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Applications will appear here after review.',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _reviewedApplications.length,
      itemBuilder: (context, index) {
        return _buildApplicationCard(_reviewedApplications[index], isPending: false);
      },
    );
  }

  Widget _buildApplicationCard(DriverApplication application, {required bool isPending}) {
    final statusColor = _getStatusColor(application.status);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        application.fullName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'ID: ${application.id}',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    _getStatusText(application.status),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Application details
            _buildDetailRow('Phone', application.phoneNumber),
            _buildDetailRow('Email', application.email),
            _buildDetailRow('License', application.licenseNumber),
            _buildDetailRow('Submitted', _formatDate(application.submittedAt)),
            
            if (application.approvalScore != null)
              _buildDetailRow(
                'Score',
                '${(application.approvalScore! * 100).toInt()}%',
              ),
            
            const SizedBox(height: 12),
            
            // Document status
            Row(
              children: [
                Icon(Icons.description, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'Documents: ${application.approvedDocuments}/${application.documents.length} approved',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                if (application.missingDocumentTypes.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.warning, size: 16, color: AppColors.warningColor),
                  const SizedBox(width: 4),
                  Text(
                    '${application.missingDocumentTypes.length} missing',
                    style: TextStyle(
                      color: AppColors.warningColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
            
            if (application.rejectionReason != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.errorColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: AppColors.errorColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        application.rejectionReason!,
                        style: TextStyle(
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
            
            // Action buttons
            if (isPending) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showApplicationDetails(application),
                      icon: const Icon(Icons.visibility),
                      label: const Text('View Details'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showApprovalDialog(application),
                      icon: const Icon(Icons.check),
                      label: const Text('Review'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        foregroundColor: AppColors.textWhite,
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showApplicationDetails(application),
                  icon: const Icon(Icons.visibility),
                  label: const Text('View Details'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  void _showApplicationDetails(DriverApplication application) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => DriverApplicationDetailScreen(application: application),
      ),
    );
  }

  void _showApprovalDialog(DriverApplication application) {
    showDialog(
      context: context,
      builder: (context) => DriverApprovalDialog(
        application: application,
        onStatusChanged: () {
          _loadApplications();
        },
      ),
    );
  }

  // Helper methods
  Color _getStatusColor(DriverApplicationStatus status) {
    switch (status) {
      case DriverApplicationStatus.pending:
        return AppColors.warningColor;
      case DriverApplicationStatus.underReview:
        return Colors.blue;
      case DriverApplicationStatus.documentsRequired:
        return AppColors.warningColor;
      case DriverApplicationStatus.approved:
        return AppColors.successColor;
      case DriverApplicationStatus.rejected:
        return AppColors.errorColor;
    }
  }

  String _getStatusText(DriverApplicationStatus status) {
    switch (status) {
      case DriverApplicationStatus.pending:
        return 'Pending';
      case DriverApplicationStatus.underReview:
        return 'Under Review';
      case DriverApplicationStatus.documentsRequired:
        return 'Docs Required';
      case DriverApplicationStatus.approved:
        return 'Approved';
      case DriverApplicationStatus.rejected:
        return 'Rejected';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

// Placeholder screens for detailed view and approval dialog
class DriverApplicationDetailScreen extends StatelessWidget {
  final DriverApplication application;
  
  const DriverApplicationDetailScreen({super.key, required this.application});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Application Details'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: AppColors.textWhite,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Driver: ${application.fullName}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Text('Application ID: ${application.id}'),
            Text('Phone: ${application.phoneNumber}'),
            Text('Email: ${application.email}'),
            Text('License: ${application.licenseNumber}'),
            Text('Status: ${application.status}'),
            Text('Submitted: ${application.submittedAt}'),
            // Add more detailed information here
          ],
        ),
      ),
    );
  }
}

class DriverApprovalDialog extends StatefulWidget {
  final DriverApplication application;
  final VoidCallback onStatusChanged;
  
  const DriverApprovalDialog({
    super.key,
    required this.application,
    required this.onStatusChanged,
  });

  @override
  State<DriverApprovalDialog> createState() => _DriverApprovalDialogState();
}

class _DriverApprovalDialogState extends State<DriverApprovalDialog> {
  final _rejectionReasonController = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Review Application'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Driver: ${widget.application.fullName}'),
          const SizedBox(height: 16),
          TextField(
            controller: _rejectionReasonController,
            decoration: const InputDecoration(
              labelText: 'Rejection Reason (optional)',
              hintText: 'Enter reason if rejecting...',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _isLoading ? null : () => _updateStatus(DriverApplicationStatus.rejected),
          child: const Text('Reject'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : () => _updateStatus(DriverApplicationStatus.approved),
          child: _isLoading
              ? const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Approve'),
        ),
      ],
    );
  }

  Future<void> _updateStatus(DriverApplicationStatus status) async {
    setState(() => _isLoading = true);
    
    try {
      await DriverApprovalService.updateApplicationStatus(
        applicationId: widget.application.id,
        status: status,
        rejectionReason: status == DriverApplicationStatus.rejected
            ? _rejectionReasonController.text.trim()
            : null,
        reviewedBy: 'admin_user', // In real app, get from auth
      );
      
      Navigator.of(context).pop();
      widget.onStatusChanged();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Application ${status.toString().split('.').last}'),
          backgroundColor: status == DriverApplicationStatus.approved
              ? AppColors.successColor
              : AppColors.errorColor,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppColors.errorColor,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _rejectionReasonController.dispose();
    super.dispose();
  }
}