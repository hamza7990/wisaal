import 'package:flutter_test/flutter_test.dart';
import 'package:wisaal/screens/conversation_screen.dart';

import 'helpers.dart';

void main() {
  testWidgets(
    'AI suggestions open and the context selector lists saved contexts',
    (tester) async {
      await pumpScreen(tester, const ConversationScreen());

      await tester.tap(byLabel('AI generated statements'));
      await tester.pump();
      expect(find.text('AI suggestions'), findsOneWidget);
      expect(find.text('I have a slight fever'), findsOneWidget);

      await tester.tap(byLabel('Active AI context'));
      await tester.pump();
      expect(find.text('None'), findsOneWidget);
      expect(find.text('Pharmacy'), findsOneWidget);
      expect(find.text('Urgent care'), findsOneWidget);

      await tester.tap(find.text('Pharmacy'));
      await tester.pump();
      expect(find.text('None'), findsNothing);
      expect(find.text('Pharmacy'), findsOneWidget);
    },
  );
}
