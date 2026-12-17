import 'package:buglog/feature/auth/bloc/auth_bloc.dart';
import 'package:buglog/feature/auth/data/owner_guard.dart';
import 'package:buglog/feature/auth/service/auth_service.dart';
import 'package:buglog/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthService extends Mock implements AuthService {}

class MockOwnerGuard extends Mock implements OwnerGuard {}

void main() {
  testWidgets('renders the auth page when signed out', (tester) async {
    final auth = MockAuthService();
    when(() => auth.authStateChanges).thenAnswer((_) => const Stream.empty());
    final bloc = AuthBloc(auth: auth);
    addTearDown(bloc.close);

    await tester.pumpWidget(DemoApp(authBloc: bloc));

    expect(find.byType(DemoApp), findsOneWidget);
    expect(find.text('Sign in with Google'), findsOneWidget);
  });
}
