import 'package:buglog/feature/auth/service/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignInImpl implements AuthService {
  static const serverClientId =
      "259505353434-4pd0dabsneef0p48a5c4o7mla0vn45ff.apps.googleusercontent.com";

  final FirebaseAuth _auth;
  final GoogleSignIn _signIn;

  GoogleSignInImpl({required this._auth, required this._signIn});

  @override
  Future<void> init() => _signIn.initialize(serverClientId: serverClientId);

  @override
  Future<User?> signInWithGoogle() async {
    try {
      // google sign in procedure
      final account = await _signIn.authenticate();
      final credential = GoogleAuthProvider.credential(
        idToken: account.authentication.idToken,
      );
      final result = await _auth.signInWithCredential(credential);
      return result.user;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    await _signIn.signOut();
    await _auth.signOut();
  }

  @override
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  @override
  User? get currentUser => _auth.currentUser;
}
