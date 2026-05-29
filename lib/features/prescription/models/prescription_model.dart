import 'package:cloud_firestore/cloud_firestore.dart';

enum PrescriptionStatus { pending, preparing, ready, cancelled }

class PrescriptionModel {
  final String id;
  final String patientId;
  final String patientName;
  final String? pharmacyId;
  final String? pharmacyName;
  final String? imageUrl;
  final String? note;
  final PrescriptionStatus status;
  final DateTime createdAt;

  PrescriptionModel({
    required this.id,
    required this.patientId,
    required this.patientName,
    this.pharmacyId,
    this.pharmacyName,
    this.imageUrl,
    this.note,
    this.status = PrescriptionStatus.pending,
    required this.createdAt,
  });

  factory PrescriptionModel.fromMap(Map<String, dynamic> map, String id) {
    String statusStr = map['status'] ?? 'pending';
    PrescriptionStatus status = PrescriptionStatus.pending;
    try {
      status = PrescriptionStatus.values.firstWhere(
        (e) => e.toString().split('.').last == statusStr,
        orElse: () => PrescriptionStatus.pending,
      );
    } catch (_) {}

    return PrescriptionModel(
      id: id,
      patientId: map['patientId'] ?? '',
      patientName: map['patientName'] ?? '',
      pharmacyId: map['pharmacyId'],
      pharmacyName: map['pharmacyName'],
      imageUrl: map['imageUrl'],
      note: map['note'],
      status: status,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'patientName': patientName,
      'pharmacyId': pharmacyId,
      'pharmacyName': pharmacyName,
      'imageUrl': imageUrl ?? '',
      'note': note ?? '',
      'status': status.toString().split('.').last,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  PrescriptionModel copyWith({PrescriptionStatus? status, String? note, String? imageUrl}) {
    return PrescriptionModel(
      id: id,
      patientId: patientId,
      patientName: patientName,
      pharmacyId: pharmacyId,
      pharmacyName: pharmacyName,
      imageUrl: imageUrl ?? this.imageUrl,
      note: note ?? this.note,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}
