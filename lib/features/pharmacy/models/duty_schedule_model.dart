import 'package:cloud_firestore/cloud_firestore.dart';

class DutyScheduleModel {
  final String id;
  final String pharmacyId;
  final DateTime date;
  final String startTime;
  final String endTime;
  final bool confirmed;

  DutyScheduleModel({
    required this.id,
    required this.pharmacyId,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.confirmed = false,
  });

  factory DutyScheduleModel.fromMap(Map<String, dynamic> map, String id) {
    return DutyScheduleModel(
      id: id,
      pharmacyId: map['pharmacyId'] ?? '',
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      startTime: map['startTime'] ?? '',
      endTime: map['endTime'] ?? '',
      confirmed: map['confirmed'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pharmacyId': pharmacyId,
      'date': Timestamp.fromDate(date),
      'startTime': startTime,
      'endTime': endTime,
      'confirmed': confirmed,
    };
  }
}
