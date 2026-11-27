import 'package:flutter_test/flutter_test.dart';
import 'package:wisaal/screens/conversation_screen.dart';

import 'helpers.dart';

void main() {
  testWidgets('modality picker opens and switches the composer to Speech', (
    tester,
  ) async {
    await pumpScreen(tester, const ConversationScreen());

    await tester.tap(byLabel('Modality Text'));
    await tester.pump();
    expect(find.text('Modality'), findsOneWidget);
    expect(find.text('Speech'), findsOneWidget);

    await tester.tap(find.text('Speech'));
    await tester.pump();
    expect(find.text('Modality'), findsNothing);
    expect(find.text('Microphone access'), findsOneWidget);
    expect(byLabel('Modality Speech'), findsOneWidget);
  });
}
