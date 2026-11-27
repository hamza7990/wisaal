import 'package:flutter_test/flutter_test.dart';
import 'package:wisaal/screens/conversation_screen.dart';

import 'helpers.dart';

void main() {
  testWidgets('QR pairing sheet shows the connect invitation', (tester) async {
    await pumpScreen(tester, const ConversationScreen());

    await tester.tap(byLabel('Show conversation QR code'));
    await tester.pump();
    expect(find.text('Connect a Second Device'), findsOneWidget);
    expect(
      find.textContaining('scan this with their phone camera'),
      findsOneWidget,
    );
    expect(byLabel('Scan to connect a second device'), findsOneWidget);
  });
}
