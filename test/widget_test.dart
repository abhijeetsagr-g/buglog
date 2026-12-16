import 'package:buglog/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the app root', (tester) async {
    await tester.pumpWidget(const DemoApp());
    expect(find.byType(DemoApp), findsOneWidget);
  });
}
