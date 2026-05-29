import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import '../models/prescription_model.dart';
import '../../../core/constants/app_constants.dart';

class PrescriptionService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Upload image to Firebase Storage
  Future<String> uploadPrescriptionImage(XFile file, String userId) async {
    final fileName = 'prescription_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref().child('prescriptions/$userId/$fileName');
    
    // Use putData for Web compatibility
    final bytes = await file.readAsBytes();
    await ref.putData(bytes);
    
    return await ref.getDownloadURL();
  }

  // Submit a new prescription
  Future<String> submitPrescription(PrescriptionModel prescription) async {
    final data = prescription.toMap();
    // Ensure imageUrl is handled as optional in the map
    final docRef = await _db
        .collection(AppConstants.prescriptionsCollection)
        .add(data);
    return docRef.id;
  }

  // Get real-time stream of prescriptions for a patient
  Stream<List<PrescriptionModel>> getPatientPrescriptionsStream(String patientId) {
    return _db
        .collection(AppConstants.prescriptionsCollection)
        .where('patientId', isEqualTo: patientId)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => PrescriptionModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Get real-time stream for a pharmacy
  Stream<List<PrescriptionModel>> getPharmacyPrescriptionsStream(String pharmacyId) {
    return _db
        .collection(AppConstants.prescriptionsCollection)
        .where('pharmacyId', isEqualTo: pharmacyId)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => PrescriptionModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Update prescription status
  Future<void> updateStatus(String prescriptionId, PrescriptionStatus status) async {
    await _db
        .collection(AppConstants.prescriptionsCollection)
        .doc(prescriptionId)
        .update({'status': status.toString().split('.').last});
  }
}
