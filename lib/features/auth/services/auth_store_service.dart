import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../../../core/constants/app_constants.dart';

class AuthStoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Create or update user profile
  Future<void> saveUser(UserModel user) async {
    await _db
        .collection(AppConstants.usersCollection)
        .doc(user.uid)
        .set(user.toMap(), SetOptions(merge: true));
  }

  // Fetch user profile
  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection(AppConstants.usersCollection).doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  // Update specific fields
  Future<void> updateProfile(String uid, Map<String, dynamic> data) async {
    await _db.collection(AppConstants.usersCollection).doc(uid).update(data);
  }

  // Check if user is verified
  Future<bool> isUserVerified(String uid) async {
    final user = await getUser(uid);
    return user?.isVerified ?? false;
  }
}
