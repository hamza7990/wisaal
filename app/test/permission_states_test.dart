import 'package:flutter_test/flutter_test.dart';
import 'package:wisaal/data/models.dart';
import 'package:wisaal/screens/conversation_screen.dart';

import 'helpers.dart';

void main() {
  testWidgets('microphone denied shows the denied card with Try again', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ConversationScreen(initialMicrophone: MediaAccess.denied),
    );

    await tester.tap(byLabel('Modality Text'));
    await tester.pump();
    await tester.tap(find.text('Speech'));
    await tester.pump();

    expect(find.text('Permission was denied'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('camera denied shows the sign camera fallback', (tester) async {
    await pumpScreen(
      tester,
      const ConversationScreen(initialCamera: MediaAccess.denied),
    );

    await tester.tap(byLabel('Modality Text'));
    await tester.pump();
    await tester.tap(find.text('Sign'));
    await tester.pump();

    expect(find.text('Camera access'), findsOneWidget);
    expect(find.text('Permission was denied'), findsOneWidget);
  });

  testWidgets('allowing the microphone switches to the live voice controls', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      ConversationScreen(
        initialMicrophone: MediaAccess.idle,
        requestMicrophone: () async => MediaAccess.granted,
      ),
    );

    await tester.tap(byLabel('Modality Text'));
    await tester.pump();
    await tester.tap(find.text('Speech'));
    await tester.pump();
    await tester.tap(find.text('Allow'));
    await tester.pump();

    expect(byLabel('Pause voice input'), findsOneWidget);
    expect(byLabel('Release microphone access'), findsOneWidget);
  });
}
