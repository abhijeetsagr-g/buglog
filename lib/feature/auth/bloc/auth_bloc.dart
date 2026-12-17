import 'dart:async';

import 'package:buglog/feature/auth/service/auth_service.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _auth;
  late final StreamSubscription<User?> _sub;

  AuthBloc({required this._auth}) : super(AuthInitial()) {
    on<AuthSignInEvent>(_onSignIn);
    on<AuthSignOutEvent>(_onSignOut);
    on<_AuthUserChangeEvent>((event, emit) => emit(_stateFor(event.user)));

    _sub = _auth.authStateChanges.listen(
      (user) => add(_AuthUserChangeEvent(user)),
    );
  }

  // Check if Signned
  AuthState _stateFor(User? user) => user == null
      ? AuthUnauthenticated()
      : AuthAuthenticated(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
        );

  Future<void> _onSignIn(AuthSignInEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      emit(_stateFor(await _auth.signInWithGoogle()));
    } catch (_) {
      emit(const AuthFailed("Sign-in failed. Please try again."));
    }
  }

  Future<void> _onSignOut(
    AuthSignOutEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _auth.signOut();
    } catch (_) {
      emit(const AuthFailed("Sign-out failed. Please try again."));
    }
  }

  @override
  Future<void> close() async {
    await _sub.cancel();
    return super.close();
  }
}
