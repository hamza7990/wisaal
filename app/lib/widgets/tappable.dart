import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// A rounded, tappable surface with a semantic label. Replaces the
/// design's <button> elements and keeps their aria-labels as semantics.
class Tappable extends StatelessWidget {
  const Tappable({
    super.key,
    required this.child,
    this.onTap,
    this.label,
    this.color,
    this.radius = const BorderRadius.all(Radius.circular(14)),
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? label;
  final Color? color;
  final BorderRadius radius;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final active = enabled && onTap != null;
    return Semantics(
      button: true,
      enabled: active,
      label: label,
      child: Material(
        color: color ?? Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: active ? onTap : null,
          child: child,
        ),
      ),
    );
  }
}

/// The 50px square icon button used in the conversation header.
class WisaalIconButton extends StatelessWidget {
  const WisaalIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.iconSize = 20,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 50,
      height: 50,
      child: Tappable(
        label: label,
        onTap: onTap,
        color: active ? WisaalColors.greenHover : WisaalColors.surface,
        child: Center(
          child: Icon(icon, size: iconSize, color: WisaalColors.inkBadgeIcon),
        ),
      ),
    );
  }
}
