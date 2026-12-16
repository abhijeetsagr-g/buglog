part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {}

final class AuthLoading extends AuthState {}

final class AuthUnauthenticated extends AuthState {}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({
    required this.uid,
    this.email,
    this.displayName,
  });
  final String uid;
  final String? email;
  final String? displayName;

  @override
  List<Object?> get props => [uid, email, displayName];
}

final class AuthFailed extends AuthState {
  const AuthFailed(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
