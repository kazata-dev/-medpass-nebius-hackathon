import 'package:flutter_test/flutter_test.dart';
import 'package:medpass/main.dart';

void main() {
  testWidgets('MedPass app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MedPassApp());
    expect(find.byType(MedPassApp), findsOneWidget);
  });
}
