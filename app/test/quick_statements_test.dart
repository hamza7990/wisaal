import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wisaal/screens/conversation_screen.dart';

import 'helpers.dart';

void main() {
  testWidgets(
    'quick statements drawer nests: group, then subgroup, then statement',
    (tester) async {
      await pumpScreen(tester, const ConversationScreen());

      await tester.tap(byLabel('Quick statements'));
      await tester.pump();
      expect(find.text('About me'), findsOneWidget);
      expect(find.text('At the pharmacy'), findsOneWidget);

      await tester.tap(find.text('At the pharmacy'));
      await tester.pump();
      expect(find.text('Prescription details'), findsOneWidget);
      expect(byLabel('Back to previous group'), findsOneWidget);

      await tester.tap(find.text('Prescription details'));
      await tester.pump();
      expect(find.text('When should I take this medicine?'), findsOneWidget);

      await tester.tap(find.text('When should I take this medicine?'));
      await tester.pump();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, 'When should I take this medicine?');
      expect(find.text('Connect a Second Device'), findsNothing);
    },
  );
}
