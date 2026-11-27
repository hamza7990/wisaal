import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wisaal/screens/conversation_screen.dart';

import 'helpers.dart';

void main() {
  testWidgets(
    'conversation home shows the mock turns and sending adds a bubble',
    (tester) async {
      await pumpScreen(tester, const ConversationScreen());

      expect(find.text('One Device'), findsOneWidget);
      expect(find.text('Hi, how can I help you today?'), findsOneWidget);
      expect(find.text('Type a message…'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Hello there');
      await tester.tap(byLabel('Send message and change turn'));
      await tester.pumpAndSettle();

      expect(find.text('Hello there'), findsOneWidget);
      expect(byLabel('Turn: They'), findsOneWidget);
    },
  );
}
