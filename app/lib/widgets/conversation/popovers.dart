import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../data/models.dart';
import '../../theme/colors.dart';
import '../tappable.dart';
import 'deck.dart';

/// A full-screen tap target that dismisses the menu above it.
class ScrimLayer extends StatelessWidget {
  const ScrimLayer({
    super.key,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: ColoredBox(color: color),
        ),
      ),
    );
  }
}

/// Shell of the white popover menu used by the modality and context pickers.
class _PopoverCard extends StatelessWidget {
  const _PopoverCard({required this.child, required this.width});

  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: WisaalColors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 0,
      child: Container(
        width: width,
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: WisaalColors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x24142318),
              blurRadius: 16,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

class _PopoverHeading extends StatelessWidget {
  const _PopoverHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(9, 6, 9, 7),
      child: Text(
        text,
        style: const TextStyle(
          color: WisaalColors.textModality,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

/// The modality picker popover, covering the trigger it opens from.
class ModalityMenu extends StatelessWidget {
  const ModalityMenu({
    super.key,
    required this.width,
    required this.selected,
    required this.onSelect,
  });

  final double width;
  final Modality selected;
  final ValueChanged<Modality> onSelect;

  @override
  Widget build(BuildContext context) {
    return _PopoverCard(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _PopoverHeading('Modality'),
          for (final (index, modality) in Modality.values.indexed) ...[
            if (index > 0) const SizedBox(height: 4),
            _ModalityRow(
              modality: modality,
              selected: modality == selected,
              onTap: () => onSelect(modality),
            ),
          ],
        ],
      ),
    );
  }
}

class _ModalityRow extends StatelessWidget {
  const _ModalityRow({
    required this.modality,
    required this.selected,
    required this.onTap,
  });

  final Modality modality;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      label: modality.label,
      color: selected ? WisaalColors.greenSelected : null,
      radius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
        child: Row(
          children: [
            SizedBox(
              width: 38,
              child: Center(
                child: Icon(
                  modalityIcon(modality),
                  size: 19,
                  fill: 1,
                  color: WisaalColors.inkText,
                ),
              ),
            ),
            Expanded(
              child: Text(
                modality.label,
                style: const TextStyle(
                  color: WisaalColors.inkText,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(
              width: 20,
              child: selected
                  ? const Icon(
                      Symbols.check,
                      size: 20,
                      color: WisaalColors.inkText,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// The context picker, anchored to the context pill.
class ContextMenu extends StatelessWidget {
  const ContextMenu({
    super.key,
    required this.width,
    required this.options,
    required this.active,
    required this.onPick,
  });

  final double width;
  final List<String> options;
  final String? active;
  final ValueChanged<String?> onPick;

  @override
  Widget build(BuildContext context) {
    final maxHeight = math.min(340.0, MediaQuery.sizeOf(context).height - 180);
    return _PopoverCard(
      width: width,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _PopoverHeading('Context'),
              for (final (index, option) in <String?>[
                null,
                ...options,
              ].indexed) ...[
                if (index > 0) const SizedBox(height: 4),
                _ContextRow(
                  label: option ?? 'None',
                  selected: option == active,
                  onTap: () => onPick(option),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ContextRow extends StatelessWidget {
  const _ContextRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      label: label,
      color: selected ? WisaalColors.greenSelected : null,
      radius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 57),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: WisaalColors.surfaceMuted,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Symbols.view_cozy,
                size: 20,
                fill: 1,
                color: WisaalColors.inkText,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: WisaalColors.inkText,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(
              width: 20,
              child: selected
                  ? const Icon(
                      Symbols.check,
                      size: 20,
                      color: WisaalColors.inkText,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// The setup menu under the header's menu button.
class SetupMenu extends StatelessWidget {
  const SetupMenu({
    super.key,
    required this.width,
    required this.quickEnabled,
    required this.suggestionsEnabled,
    required this.onQuickStatements,
    required this.onContexts,
  });

  final double width;
  final bool quickEnabled;
  final bool suggestionsEnabled;
  final VoidCallback onQuickStatements;
  final VoidCallback onContexts;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: WisaalColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2E19271D),
            blurRadius: 30,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(8, 2, 8, 7),
            child: Text(
              'SETUP',
              style: TextStyle(
                color: WisaalColors.textModality,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ),
          _SetupItem(
            icon: Symbols.bolt,
            title: 'Quick statements',
            subtitle: quickEnabled
                ? 'Manage Quick Statements'
                : 'Turned off in Settings',
            enabled: quickEnabled,
            onTap: onQuickStatements,
          ),
          _SetupItem(
            icon: Symbols.view_cozy,
            title: 'Contexts',
            subtitle: suggestionsEnabled
                ? 'Manage Contexts'
                : 'All suggestions are off',
            enabled: suggestionsEnabled,
            onTap: onContexts,
          ),
        ],
      ),
    );
  }
}

class _SetupItem extends StatelessWidget {
  const _SetupItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ink = enabled ? WisaalColors.inkText : WisaalColors.textDisabled;
    return Tappable(
      label: title,
      enabled: enabled,
      radius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 62),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: WisaalColors.surfaceMuted,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, fill: 1, color: ink),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: enabled
                          ? WisaalColors.textModality
                          : WisaalColors.textDisabled,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (!enabled)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: WisaalColors.offBadge,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Off',
                  style: TextStyle(color: WisaalColors.textOff, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
