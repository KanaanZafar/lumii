import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../core/theme.dart';

/// Animated three-dot typing indicator shown while Gemini streams.
class TypingIndicator extends StatelessWidget {
  const TypingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 18,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _Dot(delayMs: 0),
          const SizedBox(width: 5),
          _Dot(delayMs: 160),
          const SizedBox(width: 5),
          _Dot(delayMs: 320),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final int delayMs;
  const _Dot({required this.delayMs});

  @override
  Widget build(BuildContext context) {
    return Container(
      width:  7,
      height: 7,
      decoration: const BoxDecoration(
        color: AppTheme.textSecondary,
        shape: BoxShape.circle,
      ),
    )
        .animate(onPlay: (ctrl) => ctrl.repeat())
        .scale(
          delay:    Duration(milliseconds: delayMs),
          duration: 550.ms,
          begin:    const Offset(0.7, 0.7),
          end:      const Offset(1.2, 1.2),
          curve:    Curves.easeInOut,
        )
        .then()
        .scale(
          duration: 550.ms,
          begin:    const Offset(1.2, 1.2),
          end:      const Offset(0.7, 0.7),
          curve:    Curves.easeInOut,
        );
  }
}
