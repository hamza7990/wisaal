import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../data/models.dart';
import '../../theme/colors.dart';
import '../tappable.dart';

/// Icon for each modality, as in the design's `modalityMeta`.
IconData modalityIcon(Modality modality) => switch (modality) {
  Modality.text => Symbols.keyboard,
  Modality.speech => Symbols.mic,
  Modality.sign => Symbols.sign_language,
};

/// The row above the message field: the You/They turn pill, the modality
/// trigger and, in Text mode on your turn, the suggestions button.
class DeckControls extends StatelessWidget {
  const DeckControls({
    super.key,
    required this.turn,
    required this.modality,
    required this.modalityLink,
    required this.onModalityTap,
    required this.showSuggestions,
    required this.aiOpen,
    required this.onAiTap,
    required this.contextLink,
    required this.activeContext,
    required this.contextMenuOpen,
    required this.onContextTap,
  });

  final Turn turn;
  final Modality modality;
  final LayerLink modalityLink;
  final VoidCallback onModalityTap;
  final bool showSuggestions;
  final bool aiOpen;
  final VoidCallback onAiTap;
  final LayerLink contextLink;
  final String? activeContext;
  final bool contextMenuOpen;
  final VoidCallback onContextTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                TurnPill(turn: turn),
                const SizedBox(width: 8),
                Expanded(
                  child: CompositedTransformTarget(
                    link: modalityLink,
                    child: _ModalityTrigger(
                      modality: modality,
                      onTap: onModalityTap,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (showSuggestions) ...[
            const SizedBox(width: 12),
            if (aiOpen)
              _AiContextSelector(
                link: contextLink,
                label: activeContext ?? 'Context',
                menuOpen: contextMenuOpen,
                onTap: onContextTap,
              )
            else
              SizedBox(
                width: 50,
                height: 50,
                child: Tappable(
                  label: 'AI generated statements',
                  color: WisaalColors.inkDeep,
                  radius: BorderRadius.circular(14),
                  onTap: onAiTap,
                  child: const Center(
                    child: Icon(
                      Symbols.auto_awesome,
                      size: 20,
                      fill: 1,
                      color: WisaalColors.white,
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// The dark "You" or "They" pill with the person icon and its badge number.
class TurnPill extends StatelessWidget {
  const TurnPill({super.key, required this.turn});

  final Turn turn;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: 'Turn: ${turn.label}',
      child: Container(
        width: 92,
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: WisaalColors.ink,
          borderRadius: BorderRadius.circular(13),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 22,
                height: 22,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Center(
                      child: Icon(
                        Symbols.person,
                        size: 20,
                        fill: 1,
                        color: WisaalColors.white,
                      ),
                    ),
                    Positioned(
                      top: -3,
                      right: -3,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 12),
                        height: 12,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: WisaalColors.white,
                          borderRadius: BorderRadius.all(Radius.circular(999)),
                        ),
                        child: Text(
                          turn == Turn.you ? '1' : '2',
                          style: const TextStyle(
                            color: WisaalColors.ink,
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(
                turn.label,
                style: const TextStyle(
                  color: WisaalColors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModalityTrigger extends StatelessWidget {
  const _ModalityTrigger({required this.modality, required this.onTap});

  final Modality modality;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Tappable(
        label: 'Modality ${modality.label}',
        color: WisaalColors.surface,
        radius: BorderRadius.circular(13),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(
                modalityIcon(modality),
                size: 20,
                fill: 1,
                color: WisaalColors.inkText,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  modality.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: WisaalColors.inkText,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Symbols.keyboard_arrow_down,
                size: 20,
                color: WisaalColors.inkText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The context pill that replaces the suggestions button while suggestions are open.
/// Its connector bridges the open suggestions panel above it.
class _AiContextSelector extends StatelessWidget {
  const _AiContextSelector({
    required this.link,
    required this.label,
    required this.menuOpen,
    required this.onTap,
  });

  final LayerLink link;
  final String label;
  final bool menuOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 122,
      height: 50,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: 0,
            bottom: 48,
            width: 122,
            height: 16,
            child: const ColoredBox(color: WisaalColors.inkDeep),
          ),
          Positioned.fill(
            child: CompositedTransformTarget(
              link: link,
              child: Tappable(
                label: 'Active AI context',
                color: WisaalColors.inkDeep,
                radius: const BorderRadius.only(
                  bottomLeft: Radius.circular(13),
                  bottomRight: Radius.circular(13),
                ),
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: WisaalColors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Icon(
                        Symbols.keyboard_arrow_down,
                        size: 16,
                        color: WisaalColors.white,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The dark panel of suggestions that opens above the composer.
class AiSuggestionsMenu extends StatelessWidget {
  const AiSuggestionsMenu({
    super.key,
    required this.suggestions,
    required this.onClose,
    required this.onPick,
  });

  final List<String> suggestions;
  final VoidCallback onClose;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: const BoxDecoration(
        color: WisaalColors.inkDeep,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x3D111713),
            blurRadius: 38,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Symbols.auto_awesome,
                size: 22,
                fill: 1,
                color: WisaalColors.white,
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'AI suggestions',
                  style: TextStyle(
                    color: WisaalColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              SizedBox(
                width: 40,
                height: 40,
                child: Tappable(
                  label: 'Close AI suggestions',
                  color: const Color(0x1AFFFFFF),
                  radius: BorderRadius.circular(11),
                  onTap: onClose,
                  child: const Center(
                    child: Icon(
                      Symbols.close,
                      size: 20,
                      color: WisaalColors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.only(left: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final suggestion in suggestions) ...[
                  Tappable(
                    label: suggestion,
                    color: WisaalColors.greenChip,
                    radius: const BorderRadius.only(
                      topLeft: Radius.circular(13),
                      topRight: Radius.circular(13),
                      bottomLeft: Radius.circular(13),
                      bottomRight: Radius.circular(4),
                    ),
                    onTap: () => onPick(suggestion),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Text(
                        suggestion,
                        style: const TextStyle(
                          color: WisaalColors.inkSheetItem,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  if (suggestion != suggestions.last) const SizedBox(height: 7),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
