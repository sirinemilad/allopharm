import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/pharmacy_model.dart';
import '../models/medicine_report_model.dart';
import '../models/duty_schedule_model.dart';
import '../../../core/constants/app_constants.dart';

class PharmacyService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Search pharmacies by city
  Future<List<PharmacyModel>> getPharmaciesByCity(String city) async {
    final query = await _db
        .collection(AppConstants.pharmaciesCollection)
        .where('city', isEqualTo: city)
        .where('validatedByAdmin', isEqualTo: true)
        .get();
    
    return query.docs.map((doc) => PharmacyModel.fromMap(doc.data(), doc.id)).toList();
  }
    
  // Get on-duty pharmacies
  Future<List<PharmacyModel>> getOnDutyPharmacies() async {
    final query = await _db
        .collection(AppConstants.pharmaciesCollection)
        .where('isOnDuty', isEqualTo: true)
        .get();
    
    return query.docs.map((doc) => PharmacyModel.fromMap(doc.data(), doc.id)).toList();
  }

  // Get real-time stream of all pharmacies (showing all for dev/demo)
  Stream<List<PharmacyModel>> getPharmaciesStream() {
    return _db
        .collection(AppConstants.pharmaciesCollection)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PharmacyModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Update pharmacy details
  Future<void> updatePharmacy(PharmacyModel pharmacy) async {
    await _db
        .collection(AppConstants.pharmaciesCollection)
        .doc(pharmacy.id)
        .set(pharmacy.toMap(), SetOptions(merge: true));
  }

  // Find pharmacy by owner ID
  Future<PharmacyModel?> getPharmacyByOwnerId(String ownerId) async {
    final query = await _db
        .collection(AppConstants.pharmaciesCollection)
        .where('ownerId', isEqualTo: ownerId)
        .limit(1)
        .get();
    
    if (query.docs.isNotEmpty) {
      return PharmacyModel.fromMap(query.docs.first.data(), query.docs.first.id);
    }
    return null;
  }
}
