import 'dart:math';
import '../models/driver_application.dart';
import '../services/supabase_service.dart';

class DriverApprovalService {
  static const String _tableName = 'driver_applications';
  static const String _documentsTableName = 'driver_documents';

  /// Submit a new driver application
  static Future<String> submitApplication({
    required String userId,
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String email,
    required String licenseNumber,
    required Map<String, dynamic> vehicleInfo,
    required List<DriverDocument> documents,
  }) async {
    try {
      final applicationId = _generateApplicationId();
      
      final application = DriverApplication(
        id: applicationId,
        userId: userId,
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
        email: email,
        licenseNumber: licenseNumber,
        status: DriverApplicationStatus.pending,
        documents: documents,
        submittedAt: DateTime.now(),
        vehicleInfo: vehicleInfo,
      );

      // In a real app, this would save to Supabase
      // await SupabaseService.insert(_tableName, application.toJson());
      
      // For development, store in memory/local storage
      await _saveApplicationLocally(application);
      
      // Auto-assign to review queue
      await _assignToReviewQueue(applicationId);
      
      return applicationId;
    } catch (e) {
      throw DriverApprovalException('Failed to submit application: $e');
    }
  }

  /// Get application by ID
  static Future<DriverApplication?> getApplication(String applicationId) async {
    try {
      // In a real app, this would fetch from Supabase
      // final data = await SupabaseService.getById(_tableName, applicationId);
      // if (data != null) {
      //   return DriverApplication.fromJson(data);
      // }
      
      // For development, get from local storage
      return await _getApplicationLocally(applicationId);
    } catch (e) {
      throw DriverApprovalException('Failed to get application: $e');
    }
  }

  /// Get applications by user ID
  static Future<List<DriverApplication>> getUserApplications(String userId) async {
    try {
      // In a real app, this would fetch from Supabase
      // final data = await SupabaseService.query(
      //   _tableName,
      //   where: {'user_id': userId},
      // );
      // return data.map((json) => DriverApplication.fromJson(json)).toList();
      
      // For development, return mock data
      return await _getUserApplicationsLocally(userId);
    } catch (e) {
      throw DriverApprovalException('Failed to get user applications: $e');
    }
  }

  /// Update application status
  static Future<void> updateApplicationStatus({
    required String applicationId,
    required DriverApplicationStatus status,
    String? rejectionReason,
    String? reviewedBy,
    double? approvalScore,
    Map<String, String>? notes,
  }) async {
    try {
      final updateData = {
        'status': status.toString().split('.').last,
        'reviewed_at': DateTime.now().toIso8601String(),
        'reviewed_by': reviewedBy,
        'rejection_reason': rejectionReason,
        'approval_score': approvalScore,
        'notes': notes,
      };

      // In a real app, this would update Supabase
      // await SupabaseService.update(_tableName, applicationId, updateData);
      
      // For development, update local storage
      await _updateApplicationLocally(applicationId, updateData);
      
      // Send notification to driver
      await _notifyDriverOfStatusChange(applicationId, status);
    } catch (e) {
      throw DriverApprovalException('Failed to update application status: $e');
    }
  }

  /// Update document verification status
  static Future<void> updateDocumentStatus({
    required String documentId,
    required DocumentVerificationStatus status,
    String? rejectionReason,
    String? verifiedBy,
  }) async {
    try {
      final updateData = {
        'status': status.toString().split('.').last,
        'verified_at': DateTime.now().toIso8601String(),
        'verified_by': verifiedBy,
        'rejection_reason': rejectionReason,
      };

      // In a real app, this would update Supabase
      // await SupabaseService.update(_documentsTableName, documentId, updateData);
      
      // For development, update local storage
      await _updateDocumentLocally(documentId, updateData);
    } catch (e) {
      throw DriverApprovalException('Failed to update document status: $e');
    }
  }

  /// Get pending applications for review
  static Future<List<DriverApplication>> getPendingApplications() async {
    try {
      // In a real app, this would fetch from Supabase
      // final data = await SupabaseService.query(
      //   _tableName,
      //   where: {'status': 'pending'},
      //   orderBy: 'submitted_at',
      // );
      // return data.map((json) => DriverApplication.fromJson(json)).toList();
      
      // For development, return mock pending applications
      return await _getMockPendingApplications();
    } catch (e) {
      throw DriverApprovalException('Failed to get pending applications: $e');
    }
  }

  /// Auto-approve application based on criteria
  static Future<bool> attemptAutoApproval(String applicationId) async {
    try {
      final application = await getApplication(applicationId);
      if (application == null) return false;

      // Auto-approval criteria
      final autoApprovalScore = _calculateAutoApprovalScore(application);
      
      if (autoApprovalScore >= 0.85) {
        await updateApplicationStatus(
          applicationId: applicationId,
          status: DriverApplicationStatus.approved,
          approvalScore: autoApprovalScore,
          reviewedBy: 'AUTO_SYSTEM',
          notes: {'auto_approval': 'Automatically approved based on criteria'},
        );
        return true;
      } else if (autoApprovalScore < 0.3) {
        await updateApplicationStatus(
          applicationId: applicationId,
          status: DriverApplicationStatus.rejected,
          approvalScore: autoApprovalScore,
          reviewedBy: 'AUTO_SYSTEM',
          rejectionReason: 'Application does not meet minimum requirements',
          notes: {'auto_rejection': 'Automatically rejected based on criteria'},
        );
        return true;
      }

      // Move to manual review
      await updateApplicationStatus(
        applicationId: applicationId,
        status: DriverApplicationStatus.underReview,
        approvalScore: autoApprovalScore,
      );
      
      return false;
    } catch (e) {
      throw DriverApprovalException('Failed to attempt auto-approval: $e');
    }
  }

  /// Calculate approval score based on various criteria
  static double _calculateAutoApprovalScore(DriverApplication application) {
    double score = 0.0;
    
    // Document completeness (40% of score)
    score += application.documentCompletionPercentage * 0.4;
    
    // Required documents check (30% of score)
    if (application.hasAllRequiredDocuments) {
      score += 0.3;
    }
    
    // Vehicle information completeness (20% of score)
    if (application.vehicleInfo != null && 
        application.vehicleInfo!.containsKey('plate_number') &&
        application.vehicleInfo!.containsKey('vehicle_type')) {
      score += 0.2;
    }
    
    // Contact information completeness (10% of score)
    if (application.phoneNumber.isNotEmpty && 
        application.email.isNotEmpty &&
        application.licenseNumber.isNotEmpty) {
      score += 0.1;
    }
    
    return score.clamp(0.0, 1.0);
  }

  // Mock/Development methods
  static String _generateApplicationId() {
    return 'APP_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(999)}';
  }

  static Future<void> _saveApplicationLocally(DriverApplication application) async {
    // In development, this would save to local storage or in-memory cache
    print('Saving application locally: ${application.id}');
  }

  static Future<DriverApplication?> _getApplicationLocally(String applicationId) async {
    // Return mock application for development
    return DriverApplication(
      id: applicationId,
      userId: 'user_123',
      firstName: 'John',
      lastName: 'Doe',
      phoneNumber: '+639123456789',
      email: 'john.doe@email.com',
      licenseNumber: 'LIC123456789',
      status: DriverApplicationStatus.pending,
      documents: [],
      submittedAt: DateTime.now().subtract(const Duration(hours: 2)),
    );
  }

  static Future<List<DriverApplication>> _getUserApplicationsLocally(String userId) async {
    // Return mock applications for development
    return [
      DriverApplication(
        id: 'APP_001',
        userId: userId,
        firstName: 'John',
        lastName: 'Doe',
        phoneNumber: '+639123456789',
        email: 'john.doe@email.com',
        licenseNumber: 'LIC123456789',
        status: DriverApplicationStatus.pending,
        documents: [],
        submittedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
  }

  static Future<void> _updateApplicationLocally(String applicationId, Map<String, dynamic> updateData) async {
    print('Updating application locally: $applicationId with $updateData');
  }

  static Future<void> _updateDocumentLocally(String documentId, Map<String, dynamic> updateData) async {
    print('Updating document locally: $documentId with $updateData');
  }

  static Future<List<DriverApplication>> _getMockPendingApplications() async {
    return [
      DriverApplication(
        id: 'APP_PENDING_001',
        userId: 'user_456',
        firstName: 'Jane',
        lastName: 'Smith',
        phoneNumber: '+639987654321',
        email: 'jane.smith@email.com',
        licenseNumber: 'LIC987654321',
        status: DriverApplicationStatus.pending,
        documents: [],
        submittedAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      DriverApplication(
        id: 'APP_PENDING_002',
        userId: 'user_789',
        firstName: 'Mike',
        lastName: 'Johnson',
        phoneNumber: '+639555123456',
        email: 'mike.johnson@email.com',
        licenseNumber: 'LIC555123456',
        status: DriverApplicationStatus.underReview,
        documents: [],
        submittedAt: DateTime.now().subtract(const Duration(days: 2)),
        reviewedAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ];
  }

  static Future<void> _assignToReviewQueue(String applicationId) async {
    print('Assigning application $applicationId to review queue');
  }

  static Future<void> _notifyDriverOfStatusChange(String applicationId, DriverApplicationStatus status) async {
    print('Notifying driver of status change: $applicationId -> $status');
    // In a real app, this would send push notification or email
  }
}

/// Exception for driver approval service errors
class DriverApprovalException implements Exception {
  final String message;
  
  const DriverApprovalException(this.message);
  
  @override
  String toString() => 'DriverApprovalException: $message';
}