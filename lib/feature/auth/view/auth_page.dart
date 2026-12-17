import 'package:buglog/feature/auth/bloc/auth_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BugLog')),
      body: Center(
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            final loading = state is AuthLoading;
            final error = state is AuthFailed ? state.message : null;

            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Sign in to BugLog'),
                  const SizedBox(height: 16),
                  if (error != null) ...[
                    Text(
                      error,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (loading)
                    const CircularProgressIndicator()
                  else
                    FilledButton(
                      onPressed: () =>
                          context.read<AuthBloc>().add(AuthSignInEvent()),
                      child: const Text('Sign in with Google'),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
