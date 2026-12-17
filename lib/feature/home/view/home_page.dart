import 'package:buglog/feature/auth/bloc/auth_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.auth});

  final AuthAuthenticated auth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthBloc>().add(AuthSignOutEvent()),
          ),
        ],
      ),
      body: Center(
        child: Text(
          'Signed in as ${auth.displayName ?? auth.email ?? auth.uid}',
        ),
      ),
    );
  }
}
