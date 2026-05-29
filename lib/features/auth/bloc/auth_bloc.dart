import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_store_service.dart';
import '../models/user_model.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final AuthStoreService _authStoreService = AuthStoreService();
  StreamSubscription<User?>? _userSubscription;

  AuthBloc() : super(const AuthState.loading()) {
    on<AuthUserChanged>(_onUserChanged);
    on<AuthLogoutRequested>(_onLogoutRequested);

    _userSubscription = _auth.authStateChanges().listen((firebaseUser) async {
      if (firebaseUser == null) {
        add(const AuthUserChanged(null));
      } else {
        UserModel? userModel = await _authStoreService.getUser(firebaseUser.uid);
        final email = firebaseUser.email ?? '';
        
        // AUTO-FIX: Create default profile if missing in Firestore OR Force Admin role
        if (userModel == null) {
          userModel = UserModel(
            uid: firebaseUser.uid,
            firstName: firebaseUser.displayName ?? 'Utilisateur',
            lastName: '',
            email: email,
            phone: firebaseUser.phoneNumber ?? '',
            role: email == 'admin@allopharm.tn' ? UserRole.admin : UserRole.patient,
            createdAt: DateTime.now(),
          );
          await _authStoreService.saveUser(userModel);
        } else if (email == 'admin@allopharm.tn' && userModel.role != UserRole.admin) {
          // Force existing user to admin if email matches
          userModel = userModel.copyWith(role: UserRole.admin);
          await _authStoreService.saveUser(userModel);
        }
        
        add(AuthUserChanged(userModel));
      }
    });
  }

  void _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    if (event.user != null) {
      emit(AuthState.authenticated(event.user!));
    } else {
      emit(const AuthState.unauthenticated());
    }
  }

  Future<void> _onLogoutRequested(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    await _auth.signOut();
  }

  @override
  Future<void> close() {
    _userSubscription?.cancel();
    return super.close();
  }
}
