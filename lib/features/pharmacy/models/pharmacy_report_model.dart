import 'package:cloud_firestore/cloud_firestore.dart';

class PharmacyReportModel {
  final String id;
  final String pharmacyId;
  final String reportedBy;
  final String type;
  final String description;
  final DateTime createdAt;

  PharmacyReportModel({
    required this.id,
    required this.pharmacyId,
    required this.reportedBy,
    required this.type,
    required this.description,
    required this.createdAt,
  });

  factory PharmacyReportModel.fromMap(Map<String, dynamic> map, String id) {
    return PharmacyReportModel(
      id: id,
      pharmacyId: map['pharmacyId'] ?? '',
      reportedBy: map['reportedBy'] ?? '',
      type: map['type'] ?? '',
      description: map['description'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pharmacyId': pharmacyId,
      'reportedBy': reportedBy,
      'type': type,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
