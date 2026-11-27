import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/colors.dart';
import 'conversation_screen.dart';

/// Opening screen: the Wisaal logo on the splash green, then the conversation.
/// The design plays an animated HTML logo here; this version fades the static
/// logo in and then moves on after the same 4.3 seconds.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.duration = const Duration(milliseconds: 4300),
  });

  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duration, _openConversation);
  }

  void _openConversation() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const ConversationScreen()),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    return Scaffold(
      backgroundColor: WisaalColors.splash,
      body: Center(
        child: Semantics(
          label: 'Wisaal is loading',
          child: FadeTransition(
            opacity: curve,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.92, end: 1).animate(curve),
              child: Image.asset(
                'assets/brand/wisaal-logo.png',
                width: 260,
                semanticLabel: 'Wisaal logo',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
