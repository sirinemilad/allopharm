import 'package:cloud_firestore/cloud_firestore.dart';

class MedicineStockReportModel {
  final String id;
  final String pharmacyId;
  final String medicineName;
  final bool available;
  final String reportedBy;
  final DateTime createdAt;

  MedicineStockReportModel({
    required this.id,
    required this.pharmacyId,
    required this.medicineName,
    required this.available,
    required this.reportedBy,
    required this.createdAt,
  });

  factory MedicineStockReportModel.fromMap(Map<String, dynamic> map, String id) {
    return MedicineStockReportModel(
      id: id,
      pharmacyId: map['pharmacyId'] ?? '',
      medicineName: map['medicineName'] ?? '',
      available: map['available'] ?? false,
      reportedBy: map['reportedBy'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pharmacyId': pharmacyId,
      'medicineName': medicineName,
      'available': available,
      'reportedBy': reportedBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
