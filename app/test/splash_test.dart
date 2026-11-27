import 'package:flutter_test/flutter_test.dart';
import 'package:wisaal/data/app_store.dart';
import 'package:wisaal/main.dart';

import 'helpers.dart';

void main() {
  testWidgets('splash shows the logo, then opens the conversation', (
    tester,
  ) async {
    usePhoneView(tester);
    await tester.pumpWidget(WisaalApp(store: AppStore()));
    expect(byLabel('Wisaal is loading'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 4400));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('One Device'), findsOneWidget);
  });
}
