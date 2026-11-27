import 'package:flutter/material.dart';

import 'colors.dart';

/// Material theme for the app. The design names "Google Sans" in index.css,
/// but that family is not in the google_fonts catalogue, so the platform
/// sans-serif font is used instead. See the README.
ThemeData buildWisaalTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: WisaalColors.green,
      primary: WisaalColors.green,
      surface: WisaalColors.white,
    ),
    scaffoldBackgroundColor: WisaalColors.white,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: WisaalColors.inkText,
      displayColor: WisaalColors.inkText,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: WisaalColors.green,
      selectionColor: WisaalColors.greenLight,
    ),
  );
}
