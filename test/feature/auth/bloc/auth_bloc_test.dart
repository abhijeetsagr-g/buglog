import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:buglog/feature/auth/bloc/auth_bloc.dart';
import 'package:buglog/feature/auth/service/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthService extends Mock implements AuthService {}

class FakeUser extends Fake implements User {
  FakeUser({required this.uid, this.email, this.displayName});

  @override
  final String uid;

  @override
  final String? email;

  @override
  final String? displayName;
}

void main() {
  late MockAuthService auth;
  late StreamController<User?> authStateController;

  setUp(() {
    auth = MockAuthService();
    authStateController = StreamController<User?>();
    when(
      () => auth.authStateChanges,
    ).thenAnswer((_) => authStateController.stream);
  });

  tearDown(() async {
    await authStateController.close();
  });

  group('AuthBloc', () {
    test('initial state is AuthInitial', () async {
      final bloc = AuthBloc(auth: auth);
      addTearDown(bloc.close);

      expect(bloc.state, AuthInitial());
    });

    test('cancels the auth state subscription on close', () async {
      final bloc = AuthBloc(auth: auth);
      expect(authStateController.hasListener, isTrue);

      await bloc.close();

      expect(authStateController.hasListener, isFalse);
    });

    group('AuthSignInEvent', () {
      blocTest<AuthBloc, AuthState>(
        'emits [AuthLoading, AuthAuthenticated] when sign in succeeds',
        build: () {
          when(() => auth.signInWithGoogle()).thenAnswer(
            (_) async => FakeUser(
              uid: 'user-1',
              email: 'user@example.com',
              displayName: 'Zeen',
            ),
          );
          return AuthBloc(auth: auth);
        },
        act: (bloc) => bloc.add(AuthSignInEvent()),
        expect: () => [
          AuthLoading(),
          const AuthAuthenticated(
            uid: 'user-1',
            email: 'user@example.com',
            displayName: 'Zeen',
          ),
        ],
        verify: (_) {
          verify(() => auth.signInWithGoogle()).called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'emits [AuthLoading, AuthUnauthenticated] when sign in is cancelled',
        build: () {
          when(() => auth.signInWithGoogle()).thenAnswer((_) async => null);
          return AuthBloc(auth: auth);
        },
        act: (bloc) => bloc.add(AuthSignInEvent()),
        expect: () => [AuthLoading(), AuthUnauthenticated()],
      );

      blocTest<AuthBloc, AuthState>(
        'emits [AuthLoading, AuthFailed] when sign in throws',
        build: () {
          when(
            () => auth.signInWithGoogle(),
          ).thenThrow(Exception('google error'));
          return AuthBloc(auth: auth);
        },
        act: (bloc) => bloc.add(AuthSignInEvent()),
        expect: () => [
          AuthLoading(),
          const AuthFailed('Sign-in failed. Please try again.'),
        ],
      );
    });

    group('AuthSignOutEvent', () {
      blocTest<AuthBloc, AuthState>(
        'calls signOut and emits AuthUnauthenticated when auth stream clears',
        build: () {
          when(() => auth.signOut()).thenAnswer((_) async {
            authStateController.add(null);
          });
          return AuthBloc(auth: auth);
        },
        act: (bloc) => bloc.add(AuthSignOutEvent()),
        expect: () => [AuthUnauthenticated()],
        verify: (_) {
          verify(() => auth.signOut()).called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'emits [AuthFailed] when sign out throws',
        build: () {
          when(() => auth.signOut()).thenThrow(Exception('sign out error'));
          return AuthBloc(auth: auth);
        },
        act: (bloc) => bloc.add(AuthSignOutEvent()),
        expect: () => [
          const AuthFailed('Sign-out failed. Please try again.'),
        ],
      );
    });

    group('authStateChanges', () {
      blocTest<AuthBloc, AuthState>(
        'emits AuthAuthenticated when a user signs in externally',
        build: () => AuthBloc(auth: auth),
        act: (_) => authStateController.add(
          FakeUser(
            uid: 'user-2',
            email: 'other@example.com',
            displayName: 'Other User',
          ),
        ),
        expect: () => [
          const AuthAuthenticated(
            uid: 'user-2',
            email: 'other@example.com',
            displayName: 'Other User',
          ),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'emits AuthUnauthenticated when the auth stream emits null',
        build: () => AuthBloc(auth: auth),
        act: (_) => authStateController.add(null),
        expect: () => [AuthUnauthenticated()],
      );

      blocTest<AuthBloc, AuthState>(
        'does not emit duplicate AuthUnauthenticated states',
        build: () {
          when(() => auth.signOut()).thenAnswer((_) async {
            authStateController.add(null);
          });
          return AuthBloc(auth: auth);
        },
        act: (bloc) async {
          bloc.add(AuthSignOutEvent());
          await Future<void>.delayed(Duration.zero);
          authStateController.add(null);
        },
        expect: () => [AuthUnauthenticated()],
      );
    });
  });
}
