import 'dart:async';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../theme/colors.dart';

/// The green check button. A tap sends the draft and changes the turn.
/// Holding it for 650 ms asks to end the conversation instead, and the tap
/// that follows the hold is ignored, as in the design.
class SendButton extends StatefulWidget {
  const SendButton({
    super.key,
    required this.label,
    required this.onSend,
    required this.onHold,
  });

  final String label;
  final VoidCallback onSend;
  final VoidCallback onHold;

  @override
  State<SendButton> createState() => _SendButtonState();
}

class _SendButtonState extends State<SendButton> {
  static const _holdDuration = Duration(milliseconds: 650);

  Timer? _holdTimer;
  bool _suppressTap = false;

  void _startHold() {
    _suppressTap = false;
    _holdTimer?.cancel();
    _holdTimer = Timer(_holdDuration, () {
      _suppressTap = true;
      _holdTimer = null;
      widget.onHold();
    });
  }

  void _cancelHold() {
    _holdTimer?.cancel();
    _holdTimer = null;
  }

  void _handleTap() {
    if (_suppressTap) {
      _suppressTap = false;
      return;
    }
    widget.onSend();
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.label,
      child: Listener(
        onPointerDown: (_) => _startHold(),
        onPointerUp: (_) => _cancelHold(),
        onPointerCancel: (_) => _cancelHold(),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _handleTap,
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: WisaalColors.green,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Symbols.check,
              size: 20,
              color: WisaalColors.white,
            ),
          ),
        ),
      ),
    );
  }
}
