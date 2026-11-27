import 'package:flutter/material.dart';

/// Colour tokens taken from the design's index.css and management.css.
/// Names describe where the colour is used, not its hue.
abstract final class WisaalColors {
  // Brand greens and the dark ink used for the turn pill and plan card.
  static const Color green = Color(0xFF315B3C);
  static const Color ink = Color(0xFF1C251F);
  static const Color inkDeep = Color(0xFF111713);
  static const Color inkBadgeIcon = Color(0xFF23352A);
  static const Color inkText = Color(0xFF18251D);
  static const Color inkPrimary = Color(0xFF1D2B22);
  static const Color inkTitle = Color(0xFF19261E);
  static const Color inkSheetItem = Color(0xFF203027);
  static const Color inkSheetIcon = Color(0xFF1F3025);
  static const Color inkCamera = Color(0xFF1D3023);

  // Neutral surfaces.
  static const Color white = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF0F2EF);
  static const Color surfaceMuted = Color(0xFFEDF0EC);
  static const Color surfaceFlat = Color(0xFFF4F5F3);
  static const Color surfaceDark = Color(0xFF29312C);
  static const Color cameraBackground = Color(0xFF26342B);
  static const Color toggleOff = Color(0xFFBFC6C0);
  static const Color disabledBadge = Color(0xFFDFE3DF);
  static const Color offBadge = Color(0xFFE5E8E5);
  static const Color handle = Color(0xFFCDD3CE);
  static const Color handleDark = Color(0xFF536058);

  // Green tints for selected rows, chips and icon tiles.
  static const Color greenSelected = Color(0xFFE3EFD9);
  static const Color greenHover = Color(0xFFDFE8D9);
  static const Color greenChip = Color(0xFFE6F0DF);
  static const Color greenLight = Color(0xFFC8E1AD);
  static const Color greenIconTile = Color(0xFFCBE3AE);
  static const Color greenPale = Color(0xFFE5EFDE);
  static const Color greenPermission = Color(0xFFC9DFB6);
  static const Color greenEditor = Color(0xFFE8F1DF);
  static const Color greenGuest = Color(0xFFDFE9D9);
  static const Color greenSoftText = Color(0xFF294B32);
  static const Color greenBorder = Color(0xFF96B77B);
  static const Color greenLive = Color(0xFFA8CC7B);
  static const Color greenPressed = Color(0xFFCFE3C1);

  // Text greys.
  static const Color textBubble = Color(0xFF26322A);
  static const Color textBubbleLabel = Color(0xFF657168);
  static const Color textSecondary = Color(0xFF69766D);
  static const Color textMuted = Color(0xFF687269);
  static const Color textHint = Color(0xFF6D796F);
  static const Color textSmall = Color(0xFF738077);
  static const Color textHeader = Color(0xFF718076);
  static const Color textLabel = Color(0xFF5F6B63);
  static const Color textSection = Color(0xFF647068);
  static const Color textGroupSmall = Color(0xFF727E75);
  static const Color textLight = Color(0xFFB7C5BA);
  static const Color textPlanBody = Color(0xFFD5DDD6);
  static const Color textDisabled = Color(0xFF949B96);
  static const Color textModality = Color(0xFF758078);
  static const Color textCount = Color(0xFF8A958D);
  static const Color textIcon = Color(0xFF556159);
  static const Color textIconMuted = Color(0xFF6C786F);
  static const Color textBreadcrumb = Color(0xFF5E6B62);
  static const Color textQuote = Color(0xFF354139);
  static const Color textBadge = Color(0xFF626E65);
  static const Color textOff = Color(0xFF5E6861);
  static const Color textCardMuted = Color(0xFF6B776E);
  static const Color textSearch = Color(0xFF56625A);
  static const Color textAppearance = Color(0xFF536058);
  static const Color textEditorCount = Color(0xFF758178);
  static const Color textFieldHint = Color(0xFF8B948D);
  static const Color textBody = Color(0xFF1C2B22);
  static const Color textHeading = Color(0xFF1C271F);
  static const Color textDialogBody = Color(0xFF47534B);
  static const Color textSheetSmall = Color(0xFF68756C);
  static const Color textSettingsMuted = Color(0xFF6E776F);
  static const Color textSubtitle = Color(0xFF718076);

  // Danger.
  static const Color danger = Color(0xFF9B3C37);
  static const Color dangerSoft = Color(0xFFF5E4E2);
  static const Color dangerDiscard = Color(0xFF753C39);

  // Scrims.
  static const Color scrimLight = Color(0x3B121C15); // rgba(18,28,21,0.23)
  static const Color scrimModality = Color(0x47121C15); // rgba(18,28,21,0.28)
  static const Color scrimSheet = Color(0x6B111C14); // rgba(17,28,20,0.42)

  // Splash.
  static const Color splash = Color(0xFFC5DDAE);
}
