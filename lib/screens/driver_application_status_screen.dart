import 'package:flutter/material.dart';
import '../models/driver_application.dart';
import '../services/driver_approval_service.dart';
import '../constants/app_colors.dart';
import '../widgets/custom_button.dart';

class DriverApplicationStatusScreen extends StatefulWidget {
  final String? applicationId;
  
  const DriverApplicationStatusScreen({
    super.key,
    this.applicationId,
  });

  @override
  State<DriverApplicationStatusScreen> createState() => _DriverApplicationStatusScreenState();
}

class _DriverApplicationStatusScreenState extends State<DriverApplicationStatusScreen> {
  DriverApplication? _application;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadApplication();
  }

  Future<void> _loadApplication() async {
    try {
      setState(() => _isLoading = true);
      
      if (widget.applicationId != null) {
        final application = await DriverApprovalService.getApplication(widget.applicationId!);
        setState(() {
          _application = application;
          _isLoading = false;
        });
      } else {
        // Get user's latest application
        // In a real app, get current user ID from auth provider
        final applications = await DriverApprovalService.getUserApplications('user_123');
        setState(() {
          _application = applications.isNotEmpty ? applications.first : null;
          _isLoading = false;
        });
      }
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
        title: const Text('Application Status'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: AppColors.textWhite,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildErrorState()
              : _application == null
                  ? _buildNoApplicationState()
                  : _buildApplicationContent(),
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
              'Error Loading Application',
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
              onPressed: _loadApplication,
              icon: Icons.refresh,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoApplicationState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.description_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No Application Found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'You haven\'t submitted a driver application yet.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Apply to be a Driver',
              onPressed: () {
                Navigator.of(context).pushNamed('/driver-registration');
              },
              icon: Icons.add,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApplicationContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatusHeader(),
          const SizedBox(height: 24),
          _buildProgressIndicator(),
          const SizedBox(height: 24),
          _buildApplicationDetails(),
          const SizedBox(height: 24),
          _buildDocumentStatus(),
          const SizedBox(height: 24),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildStatusHeader() {
    final statusColor = _getStatusColor(_application!.status);
    final statusText = _getStatusText(_application!.status);
    final statusIcon = _getStatusIcon(_application!.status);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor),
      ),
      child: Row(
        children: [
          Icon(statusIcon, color: statusColor, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusText,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Application ID: ${_application!.id}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                Text(
                  'Submitted: ${_formatDate(_application!.submittedAt)}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    final progress = _calculateProgress();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Application Progress',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
        ),
      ],
    );
  }

  Widget _buildApplicationDetails() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Application Details',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Name', _application!.fullName),
            _buildDetailRow('Phone', _application!.phoneNumber),
            _buildDetailRow('Email', _application!.email),
            _buildDetailRow('License Number', _application!.licenseNumber),
            if (_application!.approvalScore != null)
              _buildDetailRow(
                'Approval Score',
                '${(_application!.approvalScore! * 100).toInt()}%',
              ),
            if (_application!.rejectionReason != null) ...[
              const Divider(),
              Text(
                'Rejection Reason:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.errorColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _application!.rejectionReason!,
                style: TextStyle(color: AppColors.errorColor),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentStatus() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Documents Status',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (_application!.documents.isEmpty)
              Text(
                'No documents uploaded yet',
                style: TextStyle(color: Colors.grey[600]),
              )
            else
              ..._application!.documents.map(_buildDocumentItem),
            if (_application!.missingDocumentTypes.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
              Text(
                'Missing Documents:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.warningColor,
                ),
              ),
              const SizedBox(height: 8),
              ..._application!.missingDocumentTypes.map(
                (type) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Icon(Icons.warning, color: AppColors.warningColor, size: 16),
                      const SizedBox(width: 8),
                      Text(_formatDocumentType(type)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentItem(DriverDocument document) {
    final statusColor = _getDocumentStatusColor(document.status);
    final statusIcon = _getDocumentStatusIcon(document.status);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(statusIcon, color: statusColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatDocumentType(document.type),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  document.fileName,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                if (document.rejectionReason != null)
                  Text(
                    document.rejectionReason!,
                    style: TextStyle(
                      color: AppColors.errorColor,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            _formatDocumentStatus(document.status),
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        if (_application!.status == DriverApplicationStatus.documentsRequired ||
            _application!.rejectedDocuments > 0)
          SizedBox(
            width: double.infinity,
            child: CustomButton(
              text: 'Resubmit Documents',
              onPressed: () {
                // Navigate to document upload screen
                Navigator.of(context).pushNamed('/document-upload');
              },
              icon: Icons.upload_file,
            ),
          ),
        
        if (_application!.status == DriverApplicationStatus.pending ||
            _application!.status == DriverApplicationStatus.underReview) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _loadApplication,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh Status'),
            ),
          ),
        ],
        
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              // Navigate to support/contact screen
              Navigator.of(context).pushNamed('/support');
            },
            icon: const Icon(Icons.help_outline),
            label: const Text('Contact Support'),
          ),
        ),
      ],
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
        return 'Application Pending';
      case DriverApplicationStatus.underReview:
        return 'Under Review';
      case DriverApplicationStatus.documentsRequired:
        return 'Documents Required';
      case DriverApplicationStatus.approved:
        return 'Application Approved';
      case DriverApplicationStatus.rejected:
        return 'Application Rejected';
    }
  }

  IconData _getStatusIcon(DriverApplicationStatus status) {
    switch (status) {
      case DriverApplicationStatus.pending:
        return Icons.hourglass_empty;
      case DriverApplicationStatus.underReview:
        return Icons.search;
      case DriverApplicationStatus.documentsRequired:
        return Icons.description;
      case DriverApplicationStatus.approved:
        return Icons.check_circle;
      case DriverApplicationStatus.rejected:
        return Icons.cancel;
    }
  }

  Color _getDocumentStatusColor(DocumentVerificationStatus status) {
    switch (status) {
      case DocumentVerificationStatus.pending:
        return AppColors.warningColor;
      case DocumentVerificationStatus.approved:
        return AppColors.successColor;
      case DocumentVerificationStatus.rejected:
        return AppColors.errorColor;
      case DocumentVerificationStatus.resubmissionRequired:
        return AppColors.warningColor;
    }
  }

  IconData _getDocumentStatusIcon(DocumentVerificationStatus status) {
    switch (status) {
      case DocumentVerificationStatus.pending:
        return Icons.hourglass_empty;
      case DocumentVerificationStatus.approved:
        return Icons.check_circle;
      case DocumentVerificationStatus.rejected:
        return Icons.cancel;
      case DocumentVerificationStatus.resubmissionRequired:
        return Icons.refresh;
    }
  }

  String _formatDocumentStatus(DocumentVerificationStatus status) {
    switch (status) {
      case DocumentVerificationStatus.pending:
        return 'Pending';
      case DocumentVerificationStatus.approved:
        return 'Approved';
      case DocumentVerificationStatus.rejected:
        return 'Rejected';
      case DocumentVerificationStatus.resubmissionRequired:
        return 'Resubmit';
    }
  }

  String _formatDocumentType(DocumentType type) {
    switch (type) {
      case DocumentType.profilePhoto:
        return 'Profile Photo';
      case DocumentType.driverLicense:
        return 'Driver License';
      case DocumentType.nbiClearance:
        return 'NBI Clearance';
      case DocumentType.vehicleRegistration:
        return 'Vehicle Registration';
      case DocumentType.vehiclePhoto:
        return 'Vehicle Photo';
      case DocumentType.insurance:
        return 'Insurance';
    }
  }

  double _calculateProgress() {
    if (_application!.status == DriverApplicationStatus.approved) {
      return 1.0;
    } else if (_application!.status == DriverApplicationStatus.rejected) {
      return 0.3;
    } else if (_application!.status == DriverApplicationStatus.underReview) {
      return 0.7;
    } else if (_application!.status == DriverApplicationStatus.documentsRequired) {
      return 0.4;
    } else {
      return 0.2; // pending
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}