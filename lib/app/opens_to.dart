import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'theme.dart';
import 'widgets.dart';

/// A card that grows into the screen it opens, and shrinks back into its
/// place when the guest returns. A plain fade with reduced motion.
class OpensTo extends StatefulWidget {
  const OpensTo({
    super.key,
    required this.page,
    required this.child,
    this.radius = 22,
    this.color,
    this.showsPlate = false,
  });

  final Widget Function() page;
  final Widget child;

  /// The card's own corners and fill, so the growing shape starts as the card.
  final double radius;
  final Color? color;

  /// The card has a [CarPlateHero] that flies to the page by itself.
  final bool showsPlate;

  @override
  State<OpensTo> createState() => _OpensToState();
}

class _OpensToState extends State<OpensTo> {
  final _card = GlobalKey();

  /// The card is away while its screen is up: it is the screen.
  bool _away = false;
  bool _opened = false;

  Rect? _place(RenderObject? within) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero, ancestor: within) & box.size;
  }

  void _open() {
    if (_opened) return;
    final navigator = Navigator.of(context);
    final within = navigator.context.findRenderObject();
    final from = _place(within);
    if (from == null || MediaQuery.disableAnimationsOf(context)) {
      navigator.push(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 200),
          reverseTransitionDuration: const Duration(milliseconds: 200),
          pageBuilder: (_, _, _) => widget.page(),
          transitionsBuilder: (_, a, _, child) =>
              FadeTransition(opacity: a, child: child),
        ),
      );
      return;
    }
    final picture = _picture();
    final page = widget.page;
    final radius = widget.radius;
    final color = widget.color;
    final route = PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 620),
      reverseTransitionDuration: const Duration(milliseconds: 480),
      pageBuilder: (_, _, _) => page(),
      transitionsBuilder: (_, animation, _, child) => _Opening(
        animation: animation,
        from: from,
        // The card may have moved while its screen was up.
        place: () => mounted ? _place(within) : null,
        picture: picture,
        radius: radius,
        color: color ?? VipColors.surfaceCard,
        child: child,
      ),
    );
    void back() {
      _opened = false;
      if (mounted && _away) setState(() => _away = false);
    }

    _opened = true;
    navigator.push(route);
    final animation = route.animation!;
    // The route shows from its second frame on; until then the card stays.
    void started() {
      if (animation.value == 0) return;
      animation.removeListener(started);
      if (mounted) setState(() => _away = true);
    }

    animation
      ..addListener(started)
      ..addStatusListener((s) {
        if (s == AnimationStatus.dismissed) back();
      });
    // Also when the screen is removed without closing.
    route.completed.whenComplete(() {
      back();
      picture?.dispose();
    });
  }

  /// The card as it looks now, so nothing in it runs twice.
  ui.Image? _picture() {
    final card = _card.currentContext?.findRenderObject();
    if (card is! RenderRepaintBoundary) return null;
    var fresh = true;
    assert(() {
      fresh = !card.debugNeedsPaint;
      return true;
    }());
    if (!fresh) return null;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final whole = card.toImageSync(pixelRatio: ratio);
    if (!widget.showsPlate) return whole;

    // The plate leaves the card, so it is cut out of the picture.
    final holes = <Rect>[];
    void find(Element e) {
      if (e.widget is Hero) {
        final box = e.findRenderObject();
        if (box is RenderBox && box.hasSize) {
          holes.add(box.localToGlobal(Offset.zero, ancestor: card) & box.size);
        }
      } else {
        e.visitChildren(find);
      }
    }

    (_card.currentContext! as Element).visitChildren(find);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..drawImage(whole, Offset.zero, Paint());
    canvas.scale(ratio);
    for (final hole in holes) {
      canvas.drawRect(hole, Paint()..blendMode = BlendMode.clear);
    }
    final drawn = recorder.endRecording();
    final cut = drawn.toImageSync(whole.width, whole.height);
    drawn.dispose();
    whole.dispose();
    return cut;
  }

  @override
  Widget build(BuildContext context) => PressScale(
    onTap: _open,
    child: Opacity(
      opacity: _away ? 0 : 1,
      child: RepaintBoundary(key: _card, child: widget.child),
    ),
  );
}

/// The growing shape: the card's picture fades out as the page, at the same
/// width, fades in. The page keeps its place in the tree all the way.
class _Opening extends StatefulWidget {
  const _Opening({
    required this.animation,
    required this.from,
    required this.place,
    required this.picture,
    required this.radius,
    required this.color,
    required this.child,
  });

  final Animation<double> animation;
  final Rect from;
  final Rect? Function() place;
  final ui.Image? picture;
  final double radius;
  final Color color;
  final Widget child;

  @override
  State<_Opening> createState() => _OpeningState();
}

class _OpeningState extends State<_Opening> {
  late Rect _from = widget.from;
  late final CurvedAnimation _grow = CurvedAnimation(
    parent: widget.animation,
    curve: const Cubic(.35, 0, .1, 1),
    reverseCurve: const Cubic(.5, 0, .25, 1).flipped,
  );

  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_status);
  }

  void _status(AnimationStatus s) {
    if (s == AnimationStatus.reverse) _from = widget.place() ?? _from;
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_status);
    _grow.dispose();
    super.dispose();
  }

  static double _part(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => AnimatedBuilder(
      animation: _grow,
      builder: (context, page) {
        final t = _grow.value.clamp(0.0, 1.0);
        final done = t == 1;
        final screen = Offset.zero & box.biggest;
        final rect = Rect.lerp(_from, screen, t)!;
        final shape = RRect.fromRectAndRadius(
          rect,
          Radius.circular(widget.radius * (1 - _part(t, .8, 1))),
        );
        final scale = rect.width / screen.width;
        final picture = widget.picture;
        final gone = _part(t, 0, .24);
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: done ? null : _ShapePainter(shape: shape, t: t),
            ),
            ClipRRect(
              clipper: _ShapeClipper(shape),
              clipBehavior: done ? Clip.none : Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: Color.lerp(
                      widget.color,
                      VipColors.bgBase,
                      _part(t, .1, .6),
                    )!,
                  ),
                  Opacity(
                    opacity: _part(t, .2, .55),
                    child: Transform(
                      transform: Matrix4.translationValues(
                        rect.left,
                        rect.top,
                        0,
                      )..scaleByDouble(scale, scale, 1, 1),
                      child: page,
                    ),
                  ),
                  if (picture != null && gone < 1)
                    Positioned(
                      left: rect.left,
                      top: rect.top,
                      width: rect.width,
                      height: rect.width * picture.height / picture.width,
                      child: IgnorePointer(
                        child: RawImage(
                          image: picture,
                          fit: BoxFit.fill,
                          filterQuality: FilterQuality.medium,
                          opacity: AlwaysStoppedAnimation(1 - gone),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
      child: widget.child,
    ),
  );
}

class _ShapeClipper extends CustomClipper<RRect> {
  const _ShapeClipper(this.shape);

  final RRect shape;

  @override
  RRect getClip(Size size) => shape;

  @override
  bool shouldReclip(_ShapeClipper old) => old.shape != shape;
}

/// Dims what is behind and lifts the shape off it, with a thin gold edge.
class _ShapePainter extends CustomPainter {
  const _ShapePainter({required this.shape, required this.t});

  final RRect shape;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final lift = (4 * t * (1 - t)).clamp(0.0, 1.0);
    canvas
      ..drawRect(
        Offset.zero & size,
        Paint()..color = VipColors.ink.withValues(alpha: .3 * t),
      )
      ..drawRRect(
        shape.shift(const Offset(0, 10)),
        Paint()
          ..color = VipColors.ink.withValues(alpha: .3 * lift)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      )
      ..drawRRect(
        shape.inflate(1),
        Paint()..color = VipColors.gold.withValues(alpha: .7 * lift),
      );
  }

  @override
  bool shouldRepaint(_ShapePainter old) => old.shape != shape || old.t != t;
}
