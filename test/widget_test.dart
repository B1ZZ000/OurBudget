import 'package:flutter_test/flutter_test.dart';
import 'package:ourbudget/main.dart';

void main() {
  testWidgets('OurBudget запускается без ошибок', (WidgetTester tester) async {
    await tester.pumpWidget(const OurBudgetApp());
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}