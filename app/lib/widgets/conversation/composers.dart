import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../data/models.dart';
import '../../theme/colors.dart';
import '../tappable.dart';
import 'send_button.dart';

/// Shared 50px text field used by all three composers.
InputDecoration _fieldDecoration({
  required String hint,
  double rightPadding = 16,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: WisaalColors.textFieldHint, fontSize: 14),
    filled: true,
    fillColor: WisaalColors.surface,
    isDense: true,
    contentPadding: EdgeInsets.fromLTRB(16, 0, rightPadding, 0),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide.none,
    ),
  );
}

class _FieldBox extends StatelessWidget {
  const _FieldBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(height: 50, child: child);
}

/// Text modality: the keyboard field, the quick statements button inside it,
/// and the send button.
class TextComposer extends StatelessWidget {
  const TextComposer({
    super.key,
    required this.controller,
    required this.showQuickButton,
    required this.quickOpen,
    required this.onQuickTap,
    required this.onSubmit,
    required this.onSend,
    required this.onHold,
  });

  final TextEditingController controller;
  final bool showQuickButton;
  final bool quickOpen;
  final VoidCallback onQuickTap;
  final VoidCallback onSubmit;
  final VoidCallback onSend;
  final VoidCallback onHold;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _FieldBox(
            child: Stack(
              children: [
                TextField(
                  controller: controller,
                  maxLines: 1,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSubmit(),
                  style: const TextStyle(
                    color: WisaalColors.textBubble,
                    fontSize: 14,
                  ),
                  decoration: _fieldDecoration(
                    hint: 'Type a message…',
                    rightPadding: showQuickButton ? 54 : 16,
                  ),
                ),
                if (showQuickButton)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Tappable(
                          label: 'Quick statements',
                          radius: BorderRadius.circular(12),
                          onTap: onQuickTap,
                          child: Center(
                            child: Icon(
                              Symbols.bolt,
                              size: 20,
                              fill: 1,
                              color: quickOpen
                                  ? WisaalColors.green
                                  : WisaalColors.textIcon,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        SendButton(
          label: 'Send message and change turn',
          onSend: onSend,
          onHold: onHold,
        ),
      ],
    );
  }
}

/// Speech modality: the microphone permission card, or the live controls once
/// access is granted, followed by the transcription field.
class VoiceComposer extends StatelessWidget {
  const VoiceComposer({
    super.key,
    required this.access,
    required this.paused,
    required this.controller,
    required this.onRequest,
    required this.onPauseToggle,
    required this.onDiscard,
    required this.onRelease,
    required this.onSend,
    required this.onHold,
  });

  final MediaAccess access;
  final bool paused;
  final TextEditingController controller;
  final VoidCallback onRequest;
  final VoidCallback onPauseToggle;
  final VoidCallback onDiscard;
  final VoidCallback onRelease;
  final VoidCallback onSend;
  final VoidCallback onHold;

  @override
  Widget build(BuildContext context) {
    final granted = access == MediaAccess.granted;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (granted)
          Row(
            children: [
              _ComposerAction(
                label: paused ? 'Resume voice input' : 'Pause voice input',
                icon: paused ? Symbols.play_arrow : Symbols.pause,
                onTap: onPauseToggle,
              ),
              const SizedBox(width: 8),
              _ComposerAction(
                label: 'Discard voice input',
                icon: Symbols.delete,
                color: WisaalColors.dangerDiscard,
                onTap: onDiscard,
              ),
              const SizedBox(width: 8),
              Expanded(child: _VoiceSignal(paused: paused)),
              const SizedBox(width: 8),
              _ComposerAction(
                label: 'Release microphone access',
                icon: Symbols.mic_off,
                color: WisaalColors.dangerDiscard,
                onTap: onRelease,
              ),
            ],
          )
        else
          PermissionCard(
            title: 'Microphone access',
            access: access,
            requiredText: 'Required for voice input',
            onRequest: onRequest,
            icon: Symbols.mic,
          ),
        Row(
          children: [
            Expanded(
              child: _FieldBox(
                child: TextField(
                  controller: controller,
                  maxLines: 1,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  style: const TextStyle(
                    color: WisaalColors.textBubble,
                    fontSize: 14,
                  ),
                  decoration: _fieldDecoration(
                    hint: paused ? 'Voice input paused' : 'Live transcription…',
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SendButton(
              label: 'Send voice transcription and change turn',
              onSend: onSend,
              onHold: onHold,
            ),
          ],
        ),
      ],
    );
  }
}

/// Sign modality: the camera preview (docked, or floating when minimised)
/// and the transcription field. The floating preview itself is drawn by the
/// conversation screen, so this composer only docks the expanded one.
class SignComposer extends StatelessWidget {
  const SignComposer({
    super.key,
    required this.access,
    required this.expanded,
    required this.controller,
    required this.onRequest,
    required this.onRelease,
    required this.onToggleSize,
    required this.onSend,
    required this.onHold,
  });

  final MediaAccess access;
  final bool expanded;
  final TextEditingController controller;
  final VoidCallback onRequest;
  final VoidCallback onRelease;
  final VoidCallback onToggleSize;
  final VoidCallback onSend;
  final VoidCallback onHold;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (expanded)
          CameraPreview(
            access: access,
            expanded: true,
            onRequest: onRequest,
            onRelease: onRelease,
            onToggleSize: onToggleSize,
          ),
        if (expanded) const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _FieldBox(
                child: TextField(
                  controller: controller,
                  maxLines: 1,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  style: const TextStyle(
                    color: WisaalColors.textBubble,
                    fontSize: 14,
                  ),
                  decoration: _fieldDecoration(hint: 'Sign transcription…'),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SendButton(
              label: 'Send sign transcription and change turn',
              onSend: onSend,
              onHold: onHold,
            ),
          ],
        ),
      ],
    );
  }
}

/// The camera preview. With no camera in this UI build the granted state
/// shows a plain dark panel; the fallback shows the permission prompt.
class CameraPreview extends StatelessWidget {
  const CameraPreview({
    super.key,
    required this.access,
    required this.expanded,
    required this.onRequest,
    required this.onRelease,
    required this.onToggleSize,
  });

  final MediaAccess access;
  final bool expanded;
  final VoidCallback onRequest;
  final VoidCallback onRelease;
  final VoidCallback onToggleSize;

  @override
  Widget build(BuildContext context) {
    final granted = access == MediaAccess.granted;
    final body = ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: WisaalColors.ink,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: WisaalColors.ink, width: 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2E121F16),
              blurRadius: 26,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: granted
                  ? const Center(
                      child: Icon(
                        Symbols.videocam,
                        size: 40,
                        color: Color(0xFF3A4A3F),
                      ),
                    )
                  : _CameraFallback(access: access, onRequest: onRequest),
            ),
            if (granted) ...[
              Positioned(
                left: 8,
                top: 8,
                child: _PreviewChip(
                  label: 'Release camera access',
                  icon: Symbols.videocam_off,
                  onTap: onRelease,
                ),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: _PreviewChip(
                  label: expanded
                      ? 'Minimize camera preview'
                      : 'Maximize camera preview',
                  icon: expanded
                      ? Symbols.close_fullscreen
                      : Symbols.open_in_full,
                  onTap: onToggleSize,
                ),
              ),
            ],
          ],
        ),
      ),
    );
    if (expanded) {
      return AspectRatio(aspectRatio: 1, child: body);
    }
    return SizedBox(width: 124, height: 124, child: body);
  }
}

class _CameraFallback extends StatelessWidget {
  const _CameraFallback({required this.access, required this.onRequest});

  final MediaAccess access;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final denied = access == MediaAccess.denied;
    final requesting = access == MediaAccess.requesting;
    return ColoredBox(
      color: WisaalColors.cameraBackground,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Symbols.videocam,
                size: 26,
                fill: 1,
                color: WisaalColors.white,
              ),
              const SizedBox(height: 8),
              const Text(
                'Camera access',
                style: TextStyle(
                  color: WisaalColors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                denied
                    ? 'Permission was denied'
                    : 'Allow camera access for sign input',
                textAlign: TextAlign.center,
                style: const TextStyle(color: WisaalColors.white, fontSize: 12),
              ),
              const SizedBox(height: 8),
              _SmallButton(
                label: requesting
                    ? 'Asking…'
                    : (denied ? 'Try again' : 'Allow camera'),
                onTap: requesting ? null : onRequest,
                fontSize: 13,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The microphone or camera permission card with its Allow / Try again button.
class PermissionCard extends StatelessWidget {
  const PermissionCard({
    super.key,
    required this.title,
    required this.access,
    required this.requiredText,
    required this.onRequest,
    required this.icon,
  });

  final String title;
  final MediaAccess access;
  final String requiredText;
  final VoidCallback onRequest;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final denied = access == MediaAccess.denied;
    final requesting = access == MediaAccess.requesting;
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: WisaalColors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: WisaalColors.greenPermission,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 19, fill: 1, color: WisaalColors.inkText),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  denied ? 'Permission was denied' : requiredText,
                  style: const TextStyle(
                    color: WisaalColors.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          _SmallButton(
            label: requesting ? 'Asking…' : (denied ? 'Try again' : 'Allow'),
            onTap: requesting ? null : onRequest,
          ),
        ],
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({
    required this.label,
    required this.onTap,
    this.fontSize = 13,
  });

  final String label;
  final VoidCallback? onTap;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      enabled: onTap != null,
      child: Opacity(
        opacity: onTap == null ? 0.62 : 1,
        child: Material(
          color: const Color(0xFF315B3C),
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 40, minWidth: 40),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                label,
                style: TextStyle(
                  color: WisaalColors.white,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PreviewChip extends StatelessWidget {
  const _PreviewChip({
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
      width: 44,
      height: 30,
      child: Tappable(
        label: label,
        radius: BorderRadius.circular(8),
        color: const Color(0xB8141D17),
        onTap: onTap,
        child: Center(child: Icon(icon, size: 20, color: WisaalColors.white)),
      ),
    );
  }
}

class _ComposerAction extends StatelessWidget {
  const _ComposerAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.color = WisaalColors.inkBadgeIcon,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 50,
      height: 50,
      child: Tappable(
        label: label,
        color: WisaalColors.surfaceMuted,
        radius: BorderRadius.circular(14),
        onTap: onTap,
        child: Center(child: Icon(icon, size: 20, fill: 1, color: color)),
      ),
    );
  }
}

/// Animated bars for the live voice level. They freeze and dim when paused.
class _VoiceSignal extends StatefulWidget {
  const _VoiceSignal({required this.paused});

  final bool paused;

  @override
  State<_VoiceSignal> createState() => _VoiceSignalState();
}

class _VoiceSignalState extends State<_VoiceSignal>
    with SingleTickerProviderStateMixin {
  static const int _bars = 18;
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.paused) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant _VoiceSignal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.paused) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.paused ? 'Voice input paused' : 'Voice signal',
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: WisaalColors.surfaceMuted,
          borderRadius: BorderRadius.circular(14),
        ),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _bars; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1.5),
                    child: _bar(i),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _bar(int index) {
    if (widget.paused) {
      return Opacity(
        opacity: 0.45,
        child: Container(
          width: 3,
          height: 4,
          decoration: BoxDecoration(
            color: WisaalColors.green,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      );
    }
    final phase = (_controller.value + index * 0.037) % 1.0;
    final triangle = phase < 0.5 ? phase * 2 : (1 - phase) * 2;
    return Container(
      width: 3,
      height: 6 + 28 * triangle,
      decoration: BoxDecoration(
        color: WisaalColors.green,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}
