import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

/// A card folded like paper at [folds] (distances from its top). As
/// [animation] goes from 0 to 1 it opens downwards one panel at a time, and
/// takes up more height as it does. Fully open it is just [child].
///
/// While it moves, each panel shows its own slice of [child], so [child]
/// should keep its state above this widget.
class FoldingCard extends AnimatedWidget {
  const FoldingCard({
    super.key,
    required Animation<double> animation,
    required this.height,
    required this.folds,
    required this.child,
    required this.back,
  }) : super(listenable: animation);

  final double height;
  final (double, double) folds;
  final Widget child;

  /// Behind the middle panel: what shows while the card is folded.
  final Widget back;

  static const _first = Interval(0, .62, curve: Curves.easeInOutCubic);
  static const _second = Interval(.5, 1, curve: Curves.easeOutCubic);

  Widget _slice(double from, double to) => SizedBox(
    height: to - from,
    child: ClipRect(
      child: OverflowBox(
        alignment: Alignment.topCenter,
        minHeight: height,
        maxHeight: height,
        child: Transform.translate(offset: Offset(0, -from), child: child),
      ),
    ),
  );

  /// A panel hinged at its top edge, [angle] short of lying open.
  Widget _hinged(double angle, Widget child) => Transform(
    alignment: Alignment.topCenter,
    transform: Matrix4.identity()
      ..setEntry(3, 2, 0.0011)
      ..rotateX(-angle),
    child: child,
  );

  /// Darker as it turns from the light. Only on the paper itself: nothing
  /// around it, nor past its round corners.
  Widget _shaded(double angle, Widget child) => ColorFiltered(
    colorFilter: ColorFilter.mode(
      VipColors.ink.withValues(alpha: .22 * math.sin(angle)),
      BlendMode.srcATop,
    ),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<double>).value;
    if (t >= 1) return SizedBox(height: height, child: child);
    final (a, b) = folds;
    final mid = math.pi * (1 - _first.transform(t));
    final low = math.pi * (1 - _second.transform(t));
    final midOpen = mid < math.pi / 2;
    final lowOpen = low < math.pi / 2;
    final lowHeight = lowOpen ? (height - b) * math.cos(low) : 0.0;
    final shown = midOpen ? a + (b - a + lowHeight) * math.cos(mid) : a;
    Widget backOf(double h, Widget? child) => SizedBox(
      height: h,
      child: Transform.flip(
        flipY: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Color.alphaBlend(
              VipColors.goldA(AppTheme.isLight ? .22 : .07),
              VipColors.surfaceHighlight,
            ),
            border: Border.all(color: VipColors.goldA(.45)),
          ),
          child: SizedBox.expand(child: child),
        ),
      ),
    );
    return SizedBox(
      height: shown,
      child: OverflowBox(
        alignment: Alignment.topCenter,
        minHeight: height,
        maxHeight: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(top: 0, left: 0, right: 0, child: _slice(0, a)),
            Positioned(
              top: a,
              left: 0,
              right: 0,
              child: _hinged(
                mid,
                !midOpen
                    ? _shaded(mid, backOf(b - a, back))
                    : SizedBox(
                        height: height - a,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: _shaded(mid, _slice(a, b)),
                            ),
                            Positioned(
                              top: b - a,
                              left: 0,
                              right: 0,
                              child: _hinged(
                                low,
                                _shaded(
                                  low,
                                  lowOpen
                                      ? _slice(b, height)
                                      : backOf(height - b, null),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Turns a card over in space, from [back] at 0 to [front] at 1.
class FlipCard extends AnimatedWidget {
  const FlipCard({
    super.key,
    required Animation<double> animation,
    required this.front,
    required this.back,
  }) : super(listenable: animation);

  final Widget front;
  final Widget back;

  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<double>).value;
    final angle = math.pi * (1 - t);
    final showFront = t > .5;
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0012)
        ..rotateY(angle)
        ..scaleByDouble(
          1 - .06 * math.sin(angle),
          1 - .06 * math.sin(angle),
          1,
          1,
        ),
      child: showFront
          ? KeyedSubtree(key: const ValueKey('front'), child: front)
          : Transform.flip(
              key: const ValueKey('back'),
              flipX: true,
              child: back,
            ),
    );
  }
}
