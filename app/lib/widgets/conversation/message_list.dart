import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../theme/colors.dart';

/// The scrolling conversation. The top and bottom edges fade out, as the
/// design's mask does.
class MessageList extends StatelessWidget {
  const MessageList({
    super.key,
    required this.messages,
    required this.controller,
  });

  final List<Message> messages;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) {
        final fade = rect.height <= 0
            ? 0.0
            : (44 / rect.height).clamp(0.0, 0.5);
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [
            Colors.transparent,
            Colors.black,
            Colors.black,
            Colors.transparent,
          ],
          stops: [0, fade, 1 - fade, 1],
        ).createShader(rect);
      },
      child: ListView.separated(
        controller: controller,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        itemCount: messages.length,
        separatorBuilder: (context, index) => const SizedBox(height: 14),
        itemBuilder: (context, index) =>
            MessageBubble(message: messages[index]),
      ),
    );
  }
}

/// One turn: the speaker label above a full-width bubble. "You" bubbles are
/// dark green and sit on the right; "They" bubbles are light grey.
class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message});

  final Message message;

  @override
  Widget build(BuildContext context) {
    final mine = message.side == Turn.you;
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(15),
      topRight: const Radius.circular(15),
      bottomLeft: Radius.circular(mine ? 15 : 4),
      bottomRight: Radius.circular(mine ? 4 : 15),
    );
    return Column(
      crossAxisAlignment: mine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 5),
          child: Text(
            message.side.label,
            textAlign: mine ? TextAlign.right : TextAlign.left,
            style: const TextStyle(
              color: WisaalColors.textBubbleLabel,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 60),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: mine ? WisaalColors.green : WisaalColors.surface,
            borderRadius: radius,
          ),
          child: Text(
            message.text,
            style: TextStyle(
              color: mine ? WisaalColors.white : WisaalColors.textBubble,
              fontSize: 17,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }
}
