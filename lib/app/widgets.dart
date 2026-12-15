import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'theme.dart';

/// Icon exported from the Figma file (assets/icons/<name>.svg).
/// Colors are baked into the SVG; pass [color] only to re-tint it (e.g. nav states).
class VipIcon extends StatelessWidget {
  const VipIcon(
    this.name, {
    super.key,
    this.size = 20,
    this.width,
    this.height,
    this.color,
  });

  final String name;
  final double size;
  final double? width;
  final double? height;
  final Color? color;

  /// Icons drawn for right-to-left (back, chevrons, send). They are mirrored
  /// when the app is left to right.
  static const _directional = {'back', 'b_chev', 'c_chev', 'b_next', 'send'};

  @override
  Widget build(BuildContext context) {
    final svg = SvgPicture.asset(
      'assets/icons/$name.svg',
      width: width ?? size,
      height: height ?? size,
      fit: BoxFit.contain,
      colorFilter: color == null
          ? null
          : ColorFilter.mode(color!, BlendMode.srcIn),
    );
    if (_directional.contains(name) &&
        Directionality.of(context) == TextDirection.ltr) {
      return Transform.flip(flipX: true, child: svg);
    }
    return svg;
  }
}

/// Fades and slides its child in after [delay]. Used for staggered entrances.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 0.08),
    this.duration = const Duration(milliseconds: 550),
  });

  final Widget child;
  final Duration delay;
  final Offset offset;
  final Duration duration;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn> {
  bool _shown = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, () {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _shown ? 1 : 0,
      duration: widget.duration,
      curve: Curves.easeOutCubic,
      child: AnimatedSlide(
        offset: _shown ? Offset.zero : widget.offset,
        duration: widget.duration,
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Scales down slightly while pressed, gives tactile feedback on taps.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.96,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Slow drifting dome lattice used as background glow (Motif/Lattice).
class LatticeBackground extends StatefulWidget {
  const LatticeBackground({super.key, this.size = 380, this.opacity = 0.5});

  final double size;
  final double opacity;

  @override
  State<LatticeBackground> createState() => _LatticeBackgroundState();
}

class _LatticeBackgroundState extends State<LatticeBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: ShaderMask(
          shaderCallback: (rect) => const RadialGradient(
            colors: [Colors.white, Colors.transparent],
            stops: [0.3, 1],
          ).createShader(rect),
          blendMode: BlendMode.dstIn,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => CustomPaint(
              painter: _LatticePainter(
                t: _c.value,
                color: VipColors.gold.withValues(alpha: widget.opacity * 0.35),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LatticePainter extends CustomPainter {
  _LatticePainter({required this.t, required this.color});

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const step = 36.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final shift = t * step;
    // Two families of diagonals form the diamond lattice.
    for (double k = -size.height; k < size.width + size.height; k += step) {
      canvas.drawLine(
        Offset(k + shift, 0),
        Offset(k + shift + size.height, size.height),
        paint,
      );
      canvas.drawLine(
        Offset(k - shift + size.height, 0),
        Offset(k - shift, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_LatticePainter old) => old.t != t || old.color != color;
}

/// Gold VIP chip with a light sweep that loops across it.
class VipChip extends StatefulWidget {
  const VipChip({
    super.key,
    required this.label,
    this.solid = false,
    this.height = 24,
    this.hPad = 10,
    this.textSize = 11,
  });

  final String label;
  final bool solid;
  final double height;
  final double hPad;
  final double textSize;

  @override
  State<VipChip> createState() => _VipChipState();
}

class _VipChipState extends State<VipChip> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fg = widget.solid ? VipColors.ink : VipColors.goldAccent;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final x = -1.5 + _c.value * 3;
        return Container(
          height: widget.height,
          padding: EdgeInsets.symmetric(horizontal: widget.hPad),
          decoration: BoxDecoration(
            color: widget.solid ? VipColors.gold : VipColors.goldA(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            widthFactor: 1,
            child: ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (rect) => LinearGradient(
                begin: Alignment(x - 0.4, 0),
                end: Alignment(x + 0.4, 0),
                colors: [fg, Colors.white, fg],
              ).createShader(rect),
              child: Text(
                widget.label,
                style: body(
                  size: widget.textSize,
                  weight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Plain pill chip (gold tint) without the shimmer.
class GoldChip extends StatelessWidget {
  const GoldChip({super.key, required this.label, this.color, this.textColor});

  final String label;
  final Color? color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: color ?? VipColors.goldA(0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          label,
          style: body(
            size: 11,
            weight: FontWeight.w800,
            color: textColor ?? VipColors.goldAccent,
          ),
        ),
      ),
    );
  }
}

/// Primary gold action button with press feedback.
class GoldButton extends StatelessWidget {
  const GoldButton({super.key, required this.label, this.icon, this.onTap});

  final String label;
  final String? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        height: 54,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: VipColors.gold,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: VipColors.gold.withValues(alpha: 0.18),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: body(
                size: 16,
                weight: FontWeight.w800,
                color: VipColors.ink,
              ),
            ),
            if (icon != null) ...[
              const SizedBox(width: 8),
              VipIcon(icon!, size: 18),
            ],
          ],
        ),
      ),
    );
  }
}

/// Dark card with subtle gold-tinted border, matching the Figma cards.
class VipCard extends StatelessWidget {
  const VipCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.color = VipColors.surfaceCard,
    this.borderColor = VipColors.borderSubtle,
    this.radius = 22,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Figma top bar: 62 tall with its row centred at y 34; back chevron 19 from
/// the start edge, optional title centred on the screen, trailing 16 from the end.
class VipTopBar extends StatelessWidget {
  const VipTopBar({super.key, this.title, this.trailing});

  final String? title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 62,
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Full-width box so the Stack spans the screen, not just the title.
            const SizedBox(width: double.infinity),
            if (title != null)
              Text(title!, style: body(size: 14, weight: FontWeight.w800)),
            PositionedDirectional(
              start: 19,
              child: PressScale(
                onTap: () => Navigator.of(context).maybePop(),
                child: const VipIcon('back', size: 22),
              ),
            ),
            if (trailing != null)
              PositionedDirectional(end: 16, child: trailing!),
          ],
        ),
      ),
    );
  }
}

/// Route that fades + slides in from the start edge (RTL-aware).
Route<T> vipRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 420),
    reverseTransitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (context, anim, __, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          // Slides in from the end side: the left in Arabic, the right in English.
          position: Tween<Offset>(
            begin: Offset(
              Directionality.of(context) == TextDirection.rtl ? -0.06 : 0.06,
              0,
            ),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Simple sweeping arc used by the countdown ring and splash.
class RingPainter extends CustomPainter {
  RingPainter({
    required this.progress,
    required this.color,
    required this.track,
  });

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.06;
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    canvas.drawArc(
      r,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    canvas.drawArc(
      r,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}

/// Figma "O · Toast": 60-tall highlight card 16 from the edges and 92 above
/// the bottom, gold check badge on the right. Slides up, holds, fades out.
void showVipToast(
  BuildContext context,
  String message, {
  String icon = 'check',
}) {
  final overlay = Overlay.of(context);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => Positioned(
      left: 16,
      right: 16,
      bottom: 92 + MediaQuery.of(context).padding.bottom,
      child: _VipToast(
        message: message,
        icon: icon,
        onDone: () => entry.remove(),
      ),
    ),
  );
  overlay.insert(entry);
}

class _VipToast extends StatefulWidget {
  const _VipToast({
    required this.message,
    required this.icon,
    required this.onDone,
  });

  final String message;
  final String icon;
  final VoidCallback onDone;

  @override
  State<_VipToast> createState() => _VipToastState();
}

class _VipToastState extends State<_VipToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value;
        final inT = Curves.easeOutCubic.transform((t / 0.12).clamp(0, 1));
        final out = ((t - 0.85) / 0.15).clamp(0.0, 1.0);
        return Opacity(
          opacity: inT * (1 - out),
          child: Transform.translate(
            offset: Offset(0, 24 * (1 - inT)),
            child: child,
          ),
        );
      },
      child: Material(
        color: Colors.transparent,
        child: Container(
          height: 60,
          padding: const EdgeInsetsDirectional.only(start: 12, end: 16),
          decoration: BoxDecoration(
            color: VipColors.surfaceHighlight,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: VipColors.goldA(0.35)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 24,
                spreadRadius: -6,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: VipColors.goldA(0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: VipIcon(widget.icon, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.message,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(size: 14, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
