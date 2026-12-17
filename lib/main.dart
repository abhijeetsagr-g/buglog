import 'package:buglog/core/di/injection.dart';
import 'package:buglog/feature/auth/bloc/auth_bloc.dart';
import 'package:buglog/feature/auth/service/auth_service.dart';
import 'package:buglog/feature/auth/view/auth_page.dart';
import 'package:buglog/feature/home/view/home_page.dart';
import 'package:buglog/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await BugLogInjection.init();
  runApp(DemoApp(authBloc: AuthBloc(auth: sl<AuthService>())));
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key, required this.authBloc});

  final AuthBloc authBloc;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: authBloc,
      child: MaterialApp(
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) => state is AuthAuthenticated
              ? HomePage(auth: state)
              : const AuthPage(),
        ),
      ),
    );
  }
}
