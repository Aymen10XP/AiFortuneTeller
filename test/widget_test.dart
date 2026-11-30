import 'package:flutter_test/flutter_test.dart';

import 'package:ai_fortune_teller/main.dart';

void main() {
  testWidgets('fortune teller shows title and language selector', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FortuneTellerApp());

    expect(find.text('AI Fortune Teller'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Français'), findsOneWidget);
    expect(find.text('Español'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
    expect(find.text('Predict My Future'), findsOneWidget);
  });
}
