part of 'auth_bloc.dart';

sealed class AuthEvent {}

final class AuthSignInEvent extends AuthEvent {}

final class AuthSignOutEvent extends AuthEvent {}

final class _AuthUserChangeEvent extends AuthEvent {
  _AuthUserChangeEvent(this.user);
  final User? user;
}
