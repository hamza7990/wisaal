import 'package:flutter_test/flutter_test.dart';
import 'package:wisaal/screens/contexts_screen.dart';

import 'helpers.dart';

void main() {
  testWidgets('contexts manager lists groups and opens a nested subgroup', (
    tester,
  ) async {
    await pumpScreen(tester, const ContextsScreen());

    expect(find.text('Contexts'), findsOneWidget);
    expect(find.text('Health'), findsOneWidget);
    expect(find.text('Travel'), findsOneWidget);

    await tester.tap(find.text('Health'));
    await tester.pump();
    expect(find.text('Health services'), findsOneWidget);
    expect(find.text('Dentist'), findsOneWidget);
  });
}
