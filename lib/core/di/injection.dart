import 'package:buglog/feature/auth/service/auth_service.dart';
import 'package:buglog/feature/auth/service/google_sign_in_impl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';

final sl = GetIt.instance;

abstract class BugLogInjection {
  static Future<void> init() async {
    sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);

    sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn.instance);

    sl.registerLazySingleton<AuthService>(
      () => GoogleSignInImpl(
        auth: sl<FirebaseAuth>(),
        signIn: sl<GoogleSignIn>(),
      ),
    );

    await sl<AuthService>().init();
  }
}
