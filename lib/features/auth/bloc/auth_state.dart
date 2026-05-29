import 'package:equatable/equatable.dart';
import '../models/user_model.dart';

enum AuthStatus { authenticated, unauthenticated, loading }

class AuthState extends Equatable {
  final AuthStatus status;
  final UserModel? user;

  const AuthState._({
    this.status = AuthStatus.loading,
    this.user,
  });

  const AuthState.loading() : this._(status: AuthStatus.loading);

  const AuthState.authenticated(UserModel user)
      : this._(status: AuthStatus.authenticated, user: user);

  const AuthState.unauthenticated()
      : this._(status: AuthStatus.unauthenticated);

  @override
  List<Object?> get props => [status, user];
}
