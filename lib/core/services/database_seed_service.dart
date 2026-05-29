import 'package:cloud_firestore/cloud_firestore.dart';
import '../../features/pharmacy/models/pharmacy_model.dart';
import '../constants/app_constants.dart';

class DatabaseSeedService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static Future<void> seedDatabase() async {
    try {
      final pharmaciesSnapshot = await _db.collection(AppConstants.pharmaciesCollection).limit(1).get();
      
      // Only seed if the collection is empty
      if (pharmaciesSnapshot.docs.isEmpty) {
        print('--- SEEDING DATABASE ---');
        
        final List<PharmacyModel> samplePharmacies = [
          PharmacyModel(
            id: 'seed_1',
            name: 'Pharmacie Centrale Tunis',
            ownerId: 'admin_owner',
            phone: '71000000',
            email: 'centrale@allopharm.tn',
            address: 'Ave Habib Bourguiba',
            city: 'Tunis',
            latitude: 36.8002,
            longitude: 10.1857,
            isOpen: true,
            isOnDuty: true,
            openingTime: '08:00',
            closingTime: '20:00',
            validatedByAdmin: true,
            createdAt: DateTime.now(),
          ),
          PharmacyModel(
            id: 'seed_2',
            name: 'Pharmacie de Carthage',
            ownerId: 'pharmacist_user_1',
            phone: '71111111',
            email: 'carthage@allopharm.tn',
            address: 'Route de La Marsa',
            city: 'Carthage',
            latitude: 36.8565,
            longitude: 10.3344,
            isOpen: true,
            isOnDuty: false,
            openingTime: '08:30',
            closingTime: '21:00',
            validatedByAdmin: true,
            createdAt: DateTime.now(),
          ),
          PharmacyModel(
            id: 'seed_3',
            name: 'Pharmacie Ibn Rochd',
            ownerId: 'pharmacist_user_2',
            phone: '71222222',
            email: 'ibnrochd@allopharm.tn',
            address: 'Rue El Menzah',
            city: 'Tunis',
            latitude: 36.8322,
            longitude: 10.1764,
            isOpen: false,
            isOnDuty: false,
            openingTime: '09:00',
            closingTime: '19:00',
            validatedByAdmin: true,
            createdAt: DateTime.now(),
          ),
        ];

        final WriteBatch batch = _db.batch();
        
        for (var pharmacy in samplePharmacies) {
          final docRef = _db.collection(AppConstants.pharmaciesCollection).doc(pharmacy.id);
          batch.set(docRef, pharmacy.toMap());
        }

        // Create a dummy admin user if not exists
        final adminRef = _db.collection(AppConstants.usersCollection).doc('admin_user');
        batch.set(adminRef, {
          'firstName': 'Admin',
          'lastName': 'AlloPharm',
          'email': 'admin@allopharm.tn',
          'phone': '00000000',
          'role': 'admin',
          'createdAt': Timestamp.now(),
        });

        await batch.commit();
        print('--- DATABASE SEEDED SUCCESSFULLY ---');
      }
    } catch (e) {
      print('--- SEEDING FAILED (Permission Denied?) ---');
      print('Please check your Firestore Security Rules in Firebase Console.');
    }
  }
}
