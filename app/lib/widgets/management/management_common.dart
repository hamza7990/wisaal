import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../theme/colors.dart';
import '../tappable.dart';

/// Page header used by Settings and the managers: a back button, a small
/// label, the title, and an optional trailing action.
class ManagementHeader extends StatelessWidget {
  const ManagementHeader({
    super.key,
    required this.title,
    required this.onBack,
    this.trailing,
  });

  final String title;
  final VoidCallback onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: Tappable(
              label: 'Back',
              color: WisaalColors.surfaceMuted,
              radius: BorderRadius.circular(14),
              onTap: onBack,
              child: const Center(
                child: Icon(
                  Symbols.arrow_back,
                  size: 20,
                  color: WisaalColors.textBody,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'WESAL',
                  style: TextStyle(
                    color: WisaalColors.textHeader,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// The "Arrange" / "Done" pill in the header.
class ArrangeButton extends StatelessWidget {
  const ArrangeButton({
    super.key,
    required this.arranging,
    required this.onTap,
  });

  final bool arranging;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      label: arranging ? 'Done' : 'Arrange',
      color: WisaalColors.surfaceMuted,
      radius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 70, minHeight: 42),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          arranging ? 'Done' : 'Arrange',
          style: const TextStyle(
            color: WisaalColors.green,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// Small uppercase section title, as in the design's management pages.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 9),
      child: Text.rich(
        TextSpan(
          text: text.toUpperCase(),
          children: [
            if (trailing != null)
              TextSpan(
                text: ' $trailing',
                style: const TextStyle(
                  color: WisaalColors.textCount,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
        style: const TextStyle(
          color: WisaalColors.textSettingsMuted,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.84,
        ),
      ),
    );
  }
}

/// The rounded grey card that holds a list of rows.
class RowCard extends StatelessWidget {
  const RowCard({
    super.key,
    required this.children,
    this.color = WisaalColors.surface,
  });

  final List<Widget> children;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: ColoredBox(
        color: color,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

/// A row with a green icon tile, a title and subtitle, and a trailing chevron.
class RowButton extends StatelessWidget {
  const RowButton({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      label: title,
      radius: BorderRadius.zero,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: WisaalColors.greenLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 20,
                fill: 1,
                color: WisaalColors.inkPrimary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: WisaalColors.inkPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        color: WisaalColors.textSmall,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(
              Symbols.chevron_right,
              size: 20,
              color: WisaalColors.inkPrimary,
            ),
          ],
        ),
      ),
    );
  }
}

/// A row separator: the 1px white line the design draws between rows.
class RowDivider extends StatelessWidget {
  const RowDivider({super.key});

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, thickness: 1, color: WisaalColors.white);
}

/// The on/off switch: 52 by 30, green when on.
class SettingsToggle extends StatelessWidget {
  const SettingsToggle({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
    this.width = 52,
  });

  final bool value;
  final String label;
  final VoidCallback? onChanged;
  final double width;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    return Semantics(
      toggled: value,
      enabled: enabled,
      button: true,
      label: label,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onChanged,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: width,
            height: 30,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: value ? WisaalColors.green : WisaalColors.toggleOff,
              borderRadius: BorderRadius.circular(999),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 160),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: WisaalColors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x2E142218),
                      blurRadius: 3,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
