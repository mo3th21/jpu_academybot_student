import 'dart:async';

import 'package:flutter/material.dart';

class AnimatedDot extends StatefulWidget {
  final int delay;
  const AnimatedDot({required this.delay, super.key});

  @override
  State<AnimatedDot> createState() => _AnimatedDotState();
}

class _AnimatedDotState extends State<AnimatedDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  Timer? _startTimer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Start repeating after an initial delay. Use a Timer so we can cancel
    // it in dispose and avoid calling the controller after it's disposed.
    _startTimer = Timer(Duration(milliseconds: widget.delay), () {
      if (!mounted) return;
      _ctrl.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2 + (_ctrl.value * 0.6)),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
