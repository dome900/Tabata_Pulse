import 'package:flutter_test/flutter_test.dart';
import 'package:tabata_pulse/app/app.dart';

void main() {
  testWidgets('Renders main app title', (WidgetTester tester) async {
    await tester.pumpWidget(const App());

    expect(find.text('Tabata Pulse'), findsOneWidget);
  });
}
