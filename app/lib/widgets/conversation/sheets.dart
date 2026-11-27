import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../data/app_store.dart';
import '../../theme/colors.dart';
import '../tappable.dart';

/// The grab handle at the top of every bottom sheet.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key, this.color = WisaalColors.handle});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 45,
      height: 4,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}

/// Quick statements drawer: groups at the top level, then the statements in a
/// group. Tapping a statement fills the field; tapping a group goes deeper.
class QuickStatementsSheet extends StatelessWidget {
  const QuickStatementsSheet({
    super.key,
    required this.tree,
    required this.path,
    required this.onOpenGroup,
    required this.onBack,
    required this.onClose,
    required this.onPickStatement,
  });

  final StatementTree tree;
  final List<String> path;
  final ValueChanged<String> onOpenGroup;
  final VoidCallback onBack;
  final VoidCallback onClose;
  final ValueChanged<String> onPickStatement;

  @override
  Widget build(BuildContext context) {
    final current = path.isEmpty ? null : path.last;
    final groups = current == null
        ? tree.roots
        : (tree.nested[current] ?? const <String>[]);
    final statements = current == null
        ? tree.allEntries
        : (tree.groups[current] ?? const []);
    final empty = groups.isEmpty && statements.isEmpty;
    final height = MediaQuery.sizeOf(context).height * 0.68;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
            child: const ColoredBox(color: WisaalColors.scrimSheet),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            height: height > 600 ? 600 : height,
            padding: EdgeInsets.fromLTRB(
              18,
              10,
              18,
              22 + MediaQuery.paddingOf(context).bottom,
            ),
            decoration: const BoxDecoration(
              color: WisaalColors.inkDeep,
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: SheetHandle(color: WisaalColors.handleDark),
                ),
                Row(
                  children: [
                    if (current != null)
                      _SquareButton(
                        label: 'Back to previous group',
                        icon: Symbols.arrow_back,
                        onTap: onBack,
                      ),
                    if (current != null) const SizedBox(width: 8),
                    if (current == null) ...[
                      const Icon(
                        Symbols.bolt,
                        size: 20,
                        fill: 1,
                        color: WisaalColors.white,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Text(
                        current ?? 'Quick statements',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: WisaalColors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _SquareButton(
                      label: 'Close quick statements',
                      icon: Symbols.close,
                      onTap: onClose,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: empty
                      ? const _EmptyDrawer()
                      : ListView(
                          children: [
                            for (final group in groups)
                              _DrawerItem(
                                key: ValueKey('group-$group'),
                                label: group,
                                detail: _itemCount(
                                  (tree.groups[group]?.length ?? 0) +
                                      (tree.nested[group]?.length ?? 0),
                                ),
                                onTap: () => onOpenGroup(group),
                                showChevron: true,
                              ),
                            for (final entry in statements)
                              _DrawerItem(
                                key: ValueKey(
                                  'statement-${current ?? 'root'}-${entry.id}',
                                ),
                                label: entry.text,
                                onTap: () => onPickStatement(entry.text),
                              ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _itemCount(int count) =>
      '$count ${count == 1 ? 'item' : 'items'}';
}

class _SquareButton extends StatelessWidget {
  const _SquareButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 42,
      height: 42,
      child: Tappable(
        label: label,
        color: WisaalColors.surfaceDark,
        radius: BorderRadius.circular(13),
        onTap: onTap,
        child: Center(child: Icon(icon, size: 20, color: WisaalColors.white)),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    super.key,
    required this.label,
    required this.onTap,
    this.detail,
    this.showChevron = false,
  });

  final String label;
  final String? detail;
  final VoidCallback onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Tappable(
        label: label,
        color: WisaalColors.greenChip,
        radius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: WisaalColors.inkSheetItem,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                    if (detail != null)
                      Text(
                        detail!,
                        style: const TextStyle(
                          color: WisaalColors.textSheetSmall,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
              if (showChevron)
                const Icon(
                  Symbols.keyboard_arrow_down,
                  size: 20,
                  color: WisaalColors.inkSheetItem,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyDrawer extends StatelessWidget {
  const _EmptyDrawer();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Nothing here yet',
            style: TextStyle(
              color: WisaalColors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Add groups or statements from Quick Statements setup.',
            textAlign: TextAlign.center,
            style: TextStyle(color: WisaalColors.textLight, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// Confirmation before the conversation is cleared.
class EndConversationSheet extends StatelessWidget {
  const EndConversationSheet({
    super.key,
    required this.onCancel,
    required this.onEnd,
  });

  final VoidCallback onCancel;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onCancel,
            child: const ColoredBox(color: WisaalColors.scrimSheet),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Semantics(
            scopesRoute: true,
            explicitChildNodes: true,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                20,
                10,
                20,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              decoration: const BoxDecoration(
                color: WisaalColors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SheetHandle(),
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    margin: const EdgeInsets.only(bottom: 13),
                    decoration: BoxDecoration(
                      color: WisaalColors.dangerSoft,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Symbols.close,
                      size: 20,
                      color: WisaalColors.danger,
                    ),
                  ),
                  const Text(
                    'End conversation?',
                    style: TextStyle(
                      color: WisaalColors.textBody,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'This removes all messages and starts a new conversation with your turn.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: WisaalColors.textSecondary,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _SheetButton(
                          label: 'Cancel',
                          color: WisaalColors.surfaceMuted,
                          textColor: WisaalColors.textBubble,
                          onTap: onCancel,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: _SheetButton(
                          label: 'End conversation',
                          color: WisaalColors.danger,
                          textColor: WisaalColors.white,
                          onTap: onEnd,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Tappable(
        label: label,
        color: color,
        radius: BorderRadius.circular(13),
        onTap: onTap,
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

/// The "Connect a Second Device" sheet with the conversation QR code.
class QrSheet extends StatelessWidget {
  const QrSheet({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
            child: const ColoredBox(color: WisaalColors.scrimSheet),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: EdgeInsets.fromLTRB(
              24,
              10,
              24,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            decoration: const BoxDecoration(
              color: WisaalColors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(26),
                topRight: Radius.circular(26),
                bottomLeft: Radius.circular(34),
                bottomRight: Radius.circular(34),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: SheetHandle()),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Connect a Second Device',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 34,
                      height: 34,
                      child: Tappable(
                        label: 'Close invitation',
                        color: WisaalColors.surfaceMuted,
                        radius: BorderRadius.circular(14),
                        onTap: onClose,
                        child: const Center(
                          child: Icon(
                            Symbols.close,
                            size: 20,
                            color: WisaalColors.inkText,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(0, 10, 0, 12),
                  child: Text(
                    'Ask the other person to scan this with their phone camera. '
                    'It opens in their browser, no app needed.',
                    style: TextStyle(
                      color: Color(0xFF667168),
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                ),
                AspectRatio(
                  aspectRatio: 1,
                  child: Semantics(
                    label: 'QR code for the conversation',
                    image: true,
                    child: Image.asset(
                      'assets/brand/conversation-qr.png',
                      fit: BoxFit.contain,
                      semanticLabel: 'Scan to connect a second device',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
