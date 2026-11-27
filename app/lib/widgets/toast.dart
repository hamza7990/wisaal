import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// The design's short dark toast, shown for 1.8 seconds.
void showWisaalToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: WisaalColors.white, fontSize: 13),
        ),
        backgroundColor: WisaalColors.ink,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
}
