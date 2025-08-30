enum DriverApplicationStatus {
  pending,
  underReview,
  documentsRequired,
  approved,
  rejected,
}

enum DocumentType {
  profilePhoto,
  driverLicense,
  nbiClearance,
  vehicleRegistration,
  vehiclePhoto,
  insurance,
}

enum DocumentVerificationStatus {
  pending,
  approved,
  rejected,
  resubmissionRequired,
}

class DriverDocument {
  final String id;
  final DocumentType type;
  final String fileName;
  final String fileUrl;
  final DocumentVerificationStatus status;
  final String? rejectionReason;
  final DateTime uploadedAt;
  final DateTime? verifiedAt;
  final String? verifiedBy;

  const DriverDocument({
    required this.id,
    required this.type,
    required this.fileName,
    required this.fileUrl,
    required this.status,
    this.rejectionReason,
    required this.uploadedAt,
    this.verifiedAt,
    this.verifiedBy,
  });

  factory DriverDocument.fromJson(Map<String, dynamic> json) {
    return DriverDocument(
      id: json['id'],
      type: DocumentType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
      ),
      fileName: json['file_name'],
      fileUrl: json['file_url'],
      status: DocumentVerificationStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
      ),
      rejectionReason: json['rejection_reason'],
      uploadedAt: DateTime.parse(json['uploaded_at']),
      verifiedAt: json['verified_at'] != null
          ? DateTime.parse(json['verified_at'])
          : null,
      verifiedBy: json['verified_by'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toString().split('.').last,
      'file_name': fileName,
      'file_url': fileUrl,
      'status': status.toString().split('.').last,
      'rejection_reason': rejectionReason,
      'uploaded_at': uploadedAt.toIso8601String(),
      'verified_at': verifiedAt?.toIso8601String(),
      'verified_by': verifiedBy,
    };
  }

  DriverDocument copyWith({
    String? id,
    DocumentType? type,
    String? fileName,
    String? fileUrl,
    DocumentVerificationStatus? status,
    String? rejectionReason,
    DateTime? uploadedAt,
    DateTime? verifiedAt,
    String? verifiedBy,
  }) {
    return DriverDocument(
      id: id ?? this.id,
      type: type ?? this.type,
      fileName: fileName ?? this.fileName,
      fileUrl: fileUrl ?? this.fileUrl,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      verifiedBy: verifiedBy ?? this.verifiedBy,
    );
  }
}

class DriverApplication {
  final String id;
  final String userId;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String email;
  final String licenseNumber;
  final DriverApplicationStatus status;
  final List<DriverDocument> documents;
  final String? rejectionReason;
  final DateTime submittedAt;
  final DateTime? reviewedAt;
  final String? reviewedBy;
  final Map<String, dynamic>? vehicleInfo;
  final double? approvalScore;
  final Map<String, String>? notes;

  const DriverApplication({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.email,
    required this.licenseNumber,
    required this.status,
    required this.documents,
    this.rejectionReason,
    required this.submittedAt,
    this.reviewedAt,
    this.reviewedBy,
    this.vehicleInfo,
    this.approvalScore,
    this.notes,
  });

  factory DriverApplication.fromJson(Map<String, dynamic> json) {
    return DriverApplication(
      id: json['id'],
      userId: json['user_id'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      phoneNumber: json['phone_number'],
      email: json['email'],
      licenseNumber: json['license_number'],
      status: DriverApplicationStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
      ),
      documents: (json['documents'] as List?)
          ?.map((doc) => DriverDocument.fromJson(doc))
          .toList() ?? [],
      rejectionReason: json['rejection_reason'],
      submittedAt: DateTime.parse(json['submitted_at']),
      reviewedAt: json['reviewed_at'] != null
          ? DateTime.parse(json['reviewed_at'])
          : null,
      reviewedBy: json['reviewed_by'],
      vehicleInfo: json['vehicle_info'] != null
          ? Map<String, dynamic>.from(json['vehicle_info'])
          : null,
      approvalScore: json['approval_score']?.toDouble(),
      notes: json['notes'] != null
          ? Map<String, String>.from(json['notes'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'first_name': firstName,
      'last_name': lastName,
      'phone_number': phoneNumber,
      'email': email,
      'license_number': licenseNumber,
      'status': status.toString().split('.').last,
      'documents': documents.map((doc) => doc.toJson()).toList(),
      'rejection_reason': rejectionReason,
      'submitted_at': submittedAt.toIso8601String(),
      'reviewed_at': reviewedAt?.toIso8601String(),
      'reviewed_by': reviewedBy,
      'vehicle_info': vehicleInfo,
      'approval_score': approvalScore,
      'notes': notes,
    };
  }

  String get fullName => '$firstName $lastName';

  bool get isApproved => status == DriverApplicationStatus.approved;
  bool get isRejected => status == DriverApplicationStatus.rejected;
  bool get isPending => status == DriverApplicationStatus.pending;
  bool get isUnderReview => status == DriverApplicationStatus.underReview;

  int get approvedDocuments => documents
      .where((doc) => doc.status == DocumentVerificationStatus.approved)
      .length;

  int get rejectedDocuments => documents
      .where((doc) => doc.status == DocumentVerificationStatus.rejected)
      .length;

  int get pendingDocuments => documents
      .where((doc) => doc.status == DocumentVerificationStatus.pending)
      .length;

  double get documentCompletionPercentage {
    if (documents.isEmpty) return 0.0;
    return approvedDocuments / documents.length;
  }

  List<DocumentType> get missingDocumentTypes {
    final submittedTypes = documents.map((doc) => doc.type).toSet();
    return DocumentType.values
        .where((type) => !submittedTypes.contains(type))
        .toList();
  }

  bool get hasAllRequiredDocuments {
    final requiredTypes = [
      DocumentType.profilePhoto,
      DocumentType.driverLicense,
      DocumentType.nbiClearance,
      DocumentType.vehicleRegistration,
      DocumentType.vehiclePhoto,
    ];
    
    final submittedTypes = documents.map((doc) => doc.type).toSet();
    return requiredTypes.every((type) => submittedTypes.contains(type));
  }

  DriverApplication copyWith({
    String? id,
    String? userId,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? email,
    String? licenseNumber,
    DriverApplicationStatus? status,
    List<DriverDocument>? documents,
    String? rejectionReason,
    DateTime? submittedAt,
    DateTime? reviewedAt,
    String? reviewedBy,
    Map<String, dynamic>? vehicleInfo,
    double? approvalScore,
    Map<String, String>? notes,
  }) {
    return DriverApplication(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      status: status ?? this.status,
      documents: documents ?? this.documents,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      submittedAt: submittedAt ?? this.submittedAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      vehicleInfo: vehicleInfo ?? this.vehicleInfo,
      approvalScore: approvalScore ?? this.approvalScore,
      notes: notes ?? this.notes,
    );
  }
}