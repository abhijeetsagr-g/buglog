import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthService {
  Future<void> init();
  Future<User?> signInWithGoogle();
  Future<void> signOut();

  Stream<User?> get authStateChanges;
  User? get currentUser;
}
