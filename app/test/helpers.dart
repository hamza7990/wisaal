import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wisaal/data/app_store.dart';
import 'package:wisaal/theme/app_theme.dart';
import 'package:wisaal/widgets/app_scope.dart';

/// Sets a phone-sized view (390 by 844 logical pixels).
void usePhoneView(WidgetTester tester) {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Finds the widget whose semantics label is exactly [label], the way the
/// design's aria-label is found in the web version.
Finder byLabel(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
  description: 'semantics label "$label"',
);

/// Pumps [screen] inside the app's store scope and theme.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  AppStore? store,
}) async {
  usePhoneView(tester);
  await tester.pumpWidget(
    AppScope(
      store: store ?? AppStore(),
      child: MaterialApp(theme: buildWisaalTheme(), home: screen),
    ),
  );
  await tester.pump();
}
