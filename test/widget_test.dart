import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cycling_assistant/app.dart';

void main() {
  testWidgets('App renders dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: CyclingAssistantApp()),
    );

    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Sensors'), findsOneWidget);
  });
}
