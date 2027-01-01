import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Uncovers its child in the reading direction, with a soft edge, as a pen
/// would write it.
class Unveil extends StatelessWidget {
  const Unveil({super.key, required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (progress >= 1) return child;
    if (progress <= 0) return Opacity(opacity: 0, child: child);
    const soft = 0.25;
    final edge = progress * (1 + soft);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => LinearGradient(
        begin: rtl ? Alignment.centerRight : Alignment.centerLeft,
        end: rtl ? Alignment.centerLeft : Alignment.centerRight,
        colors: const [Colors.white, Colors.transparent],
        stops: [math.max(0, edge - soft), math.min(1, edge)],
      ).createShader(rect),
      child: child,
    );
  }
}
