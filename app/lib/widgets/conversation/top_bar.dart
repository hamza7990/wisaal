import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../theme/colors.dart';
import '../tappable.dart';

/// The conversation header: the "One Device" badge with the QR button on the
/// left, and the settings and setup-menu buttons on the right.
class ConversationTopBar extends StatelessWidget {
  const ConversationTopBar({
    super.key,
    required this.onQrTap,
    required this.onSettingsTap,
    required this.menuOpen,
    required this.onMenuTap,
    required this.menuLink,
  });

  final VoidCallback onQrTap;
  final VoidCallback onSettingsTap;
  final bool menuOpen;
  final VoidCallback onMenuTap;

  /// Anchor for the setup menu popover.
  final LayerLink menuLink;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _OneDeviceBadge(),
                  const SizedBox(width: 10),
                  WisaalIconButton(
                    icon: Symbols.qr_code_2,
                    iconSize: 26,
                    label: 'Show conversation QR code',
                    onTap: onQrTap,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              WisaalIconButton(
                icon: Symbols.settings,
                label: 'Settings',
                onTap: onSettingsTap,
              ),
              const SizedBox(width: 6),
              CompositedTransformTarget(
                link: menuLink,
                child: WisaalIconButton(
                  icon: Symbols.menu,
                  label: 'Open setup menu',
                  active: menuOpen,
                  onTap: onMenuTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OneDeviceBadge extends StatelessWidget {
  const _OneDeviceBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: WisaalColors.ink,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Symbols.smartphone,
            size: 20,
            fill: 1,
            color: WisaalColors.white,
          ),
          SizedBox(width: 8),
          Text(
            'One Device',
            style: TextStyle(
              color: WisaalColors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
