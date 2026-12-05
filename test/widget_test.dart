import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ourbudget/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});

    await Supabase.initialize(
      url: 'http://localhost:54321',
      publishableKey: 'test-key',
      authOptions: const FlutterAuthClientOptions(
        localStorage: EmptyLocalStorage(),
      ),
    );
  });

  testWidgets('OurBudget запускается без ошибок', (WidgetTester tester) async {
    await tester.pumpWidget(const OurBudgetApp());
    await tester.pump();

    expect(find.text('OurBudget'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
