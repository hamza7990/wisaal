import 'package:flutter_test/flutter_test.dart';
import 'package:wisaal/data/app_store.dart';
import 'package:wisaal/screens/conversation_screen.dart';

import 'helpers.dart';

void main() {
  testWidgets(
    'settings lists the sections and the quick statements switch works',
    (tester) async {
      final store = AppStore();
      await pumpScreen(tester, const ConversationScreen(), store: store);

      await tester.tap(byLabel('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('FEATURES'), findsOneWidget);
      expect(find.text('Quick statements'), findsOneWidget);

      await tester.tap(byLabel('Disable Quick statements'));
      await tester.pump();
      expect(store.quickEnabled, isFalse);
      expect(byLabel('Enable Quick statements'), findsOneWidget);
    },
  );
}
