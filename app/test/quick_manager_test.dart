import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wisaal/data/app_store.dart';
import 'package:wisaal/data/models.dart';
import 'package:wisaal/screens/quick_statements_screen.dart';

import 'helpers.dart';

void main() {
  testWidgets(
    'quick statements manager shows groups, nests, and adds a statement',
    (tester) async {
      final store = AppStore();
      await pumpScreen(tester, const QuickStatementsScreen(), store: store);

      expect(find.text('Quick statements'), findsWidgets);
      expect(find.text('Tap to send. Hold to edit.'), findsOneWidget);

      await tester.tap(find.text('At the pharmacy'));
      await tester.pump();
      expect(find.text('Prescription details'), findsOneWidget);
      expect(find.text('5 STATEMENTS IN THIS GROUP'), findsOneWidget);

      await tester.tap(byLabel('Add'));
      await tester.pump();
      await tester.tap(find.text('Add statement'));
      await tester.pump();
      await tester.enterText(
        find.byType(TextField),
        'Is it covered by insurance?',
      );
      await tester.pump();
      await tester.tap(byLabel('Save statement'));
      await tester.pump();

      final texts = store.quick.groups['At the pharmacy']!.map((e) => e.text);
      expect(texts, contains('Is it covered by insurance?'));
      expect(store.quick.groups['At the pharmacy'], everyElement(isA<Entry>()));
    },
  );
}
