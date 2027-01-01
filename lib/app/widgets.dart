import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../api/session.dart';
import 'glass.dart';
import 'locale.dart';
import 'theme.dart';

/// Icon exported from the Figma file (assets/icons/<name>.svg).
/// Colors are baked into the SVG as the dark-mode values and swapped for the
/// ones of the mode in use; pass [color] only to re-tint it (e.g. nav states).
class VipIcon extends StatelessWidget {
  const VipIcon(
    this.name, {
    super.key,
    this.size = 20,
    this.width,
    this.height,
    this.color,
    this.palette,
  });

  final String name;
  final double size;
  final double? width;
  final double? height;
  final Color? color;

  /// Set only inside parts that stay dark in light mode.
  final VipPalette? palette;

  /// Icons drawn for right-to-left (back, chevrons, send). They are mirrored
  /// when the app is left to right.
  static const _directional = {'back', 'b_chev', 'c_chev', 'b_next', 'send'};

  @override
  Widget build(BuildContext context) {
    final svg = SvgPicture(
      SvgAssetLoader(
        'assets/icons/$name.svg',
        colorMapper: (palette ?? AppTheme.palette).isLight
            ? const _LightIconColors()
            : null,
      ),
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

/// Still lattice motif. Dark mode draws it as exported; on the light
/// background Figma fades it to [lightOpacity].
class LatticeMotif extends StatelessWidget {
  const LatticeMotif({
    super.key,
    required this.size,
    required this.lightOpacity,
    this.darkOpacity = 1,
  });

  final double size;
  final double lightOpacity;
  final double darkOpacity;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Opacity(
      opacity: AppTheme.isLight ? lightOpacity : darkOpacity,
      child: VipIcon('lattice', size: size),
    ),
  );
}

/// The back chevron: gold in dark mode, ink in light mode. [accent] keeps it
/// gold in both (ticket and map).
class BackIcon extends StatelessWidget {
  const BackIcon({super.key, this.accent = false});

  final bool accent;

  @override
  Widget build(BuildContext context) => VipIcon(
    'back',
    size: 22,
    color: AppTheme.isLight && !accent ? VipColors.textPrimary : null,
  );
}

/// Swaps the dark-mode colours baked into the icons for the light ones.
class _LightIconColors extends ColorMapper {
  const _LightIconColors();

  static const _light = VipPalette.light;
  static final _swaps = {
    VipPalette.dark.goldAccent: _light.goldAccent,
    VipPalette.dark.textPrimary: _light.textPrimary,
    VipPalette.dark.textSecondary: _light.textSecondary,
    VipPalette.dark.textTertiary: _light.textTertiary,
    VipPalette.dark.textMuted: _light.textMuted,
    VipPalette.dark.danger: _light.danger,
    VipPalette.dark.onAction: _light.onAction,
  };

  @override
  Color substitute(String? id, String element, String attribute, Color color) =>
      _swaps[color.withValues(alpha: 1)]?.withValues(alpha: color.a) ?? color;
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

/// The two logos as one row, as placed in the Figma brand: awqaf 104 and
/// council 112 wide, 100 tall, 20 apart. Shared by the splash and the sign-in
/// screen, so they can glide from one to the other.
class BrandLogos extends StatelessWidget {
  const BrandLogos({super.key, this.entrance = false, this.onCouncilLongPress});

  static const double width = 236;
  static const double height = 100;
  static const heroTag = 'brand-logos';

  /// Fades the logos in when they first show.
  final bool entrance;
  final VoidCallback? onCouncilLongPress;

  Widget _enter(int delay, Widget child) => entrance
      ? FadeSlideIn(
          delay: Duration(milliseconds: delay),
          child: child,
        )
      : child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: Row(
      children: [
        _enter(
          120,
          Image.asset(awqafLogo, width: 104, height: 100, fit: BoxFit.contain),
        ),
        const SizedBox(width: 20),
        _enter(
          60,
          GestureDetector(
            onLongPress: onCouncilLongPress,
            child: Image.asset(
              councilLogo,
              width: 112,
              height: 100,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ],
    ),
  );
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

/// Egyptian number plate: green band with "Egypt" in both scripts, the plate
/// number below. Drawn at 160×44 and scaled as a whole to [width], so it looks
/// the same wherever it shows. A long number shrinks to stay inside.
class CarPlate extends StatelessWidget {
  const CarPlate(this.text, {super.key, this.width = 160});

  final String text;
  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: width * 44 / 160,
    child: FittedBox(
      child: Container(
        width: 160,
        height: 44,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: VipColors.plateBg,
          borderRadius: BorderRadius.circular(8),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: VipColors.borderStrong),
        ),
        child: Column(
          children: [
            Container(
              height: 12,
              color: VipColors.success,
              alignment: Alignment.center,
              child: Text(
                context.l10n.myCarPlateBand,
                style: body(
                  size: 7,
                  weight: FontWeight.w800,
                  color: Colors.white,
                  height: 1,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    text,
                    maxLines: 1,
                    style: body(
                      size: 20,
                      weight: FontWeight.w800,
                      color: VipColors.ink,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A [CarPlate] that flies to the plate on the next screen, lifting off the
/// page and tilting a little on the way. Use it once per screen.
class CarPlateHero extends StatelessWidget {
  const CarPlateHero(this.text, {super.key, this.width = 160});

  static const tag = 'car-plate';

  final String text;
  final double width;

  @override
  Widget build(BuildContext context) => Hero(
    tag: tag,
    flightShuttleBuilder: (context, animation, _, _, _) => AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final lift = MediaQuery.disableAnimationsOf(context)
            ? 0.0
            : math.sin(animation.value * math.pi);
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.002)
            ..rotateX(-0.45 * lift)
            ..rotateZ(-0.05 * lift)
            ..scaleByDouble(1 + 0.14 * lift, 1 + 0.14 * lift, 1, 1),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: VipColors.ink.withValues(alpha: 0.28 * lift),
                  blurRadius: 28 * lift,
                  offset: Offset(0, 16 * lift),
                ),
              ],
            ),
            child: child,
          ),
        );
      },
      child: Material(
        type: MaterialType.transparency,
        child: CarPlate(text, width: width),
      ),
    ),
    child: CarPlate(text, width: width),
  );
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
            color: widget.solid ? VipColors.gold : VipColors.goldFill(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            widthFactor: 1,
            child: ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (rect) => LinearGradient(
                begin: Alignment(x - 0.4, 0),
                end: Alignment(x + 0.4, 0),
                // White would vanish on the pale chip of light mode.
                colors: [
                  fg,
                  AppTheme.isLight ? VipColors.gold : Colors.white,
                  fg,
                ],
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
        color: color ?? VipColors.goldFill(0.16),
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

/// Primary action button with press feedback: gold in dark mode, navy in light.
class GoldButton extends StatelessWidget {
  const GoldButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.palette,
  });

  final String label;
  final String? icon;
  final VoidCallback? onTap;

  /// Set only inside parts that stay dark in light mode.
  final VipPalette? palette;

  @override
  Widget build(BuildContext context) {
    final p = palette ?? AppTheme.palette;
    return PressScale(
      onTap: onTap,
      child: Container(
        height: 54,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: p.action,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: p.action.withValues(alpha: 0.18),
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
              style: body(size: 16, weight: FontWeight.w800, color: p.onAction),
            ),
            if (icon != null) ...[
              const SizedBox(width: 8),
              VipIcon(icon!, size: 18, palette: p),
            ],
          ],
        ),
      ),
    );
  }
}

/// Card with a subtle gold-tinted border, matching the Figma cards.
class VipCard extends StatelessWidget {
  const VipCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.color,
    this.borderColor,
    this.radius = 22,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    if (AppGlass.enabled) {
      return GlassSurface(
        borderRadius: BorderRadius.circular(radius),
        tint: color,
        border: borderColor == null ? null : Border.all(color: borderColor!),
        padding: padding,
        shadow: true,
        child: child,
      );
    }
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? VipColors.surfaceCard,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? VipColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: VipColors.shadow,
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Figma "header band", in light mode only (in dark mode it has the colour of
/// the page): fills the top [height] behind [child] and reaches up under the
/// status bar. Takes the place of the SafeArea of a page.
class VipHeaderBand extends StatelessWidget {
  const VipHeaderBand({super.key, required this.child, this.height = 62});

  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (AppTheme.isLight)
          Positioned(top: 0, left: 0, right: 0, child: _band(context)),
        SafeArea(key: const ValueKey('page'), child: child),
      ],
    );
  }

  Widget _band(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: VipColors.bgHeader,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light, // iOS
        systemNavigationBarColor: VipColors.bgBase,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Container(
        height: MediaQuery.paddingOf(context).top + height,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: VipColors.bgHeader,
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(32),
          ),
        ),
        // Figma pattern: 276 across, starting at (-78, -108).
        child: const Stack(
          clipBehavior: Clip.none,
          children: [
            PositionedDirectional(
              end: -78,
              top: -108,
              child: Opacity(
                opacity: 0.35,
                child: VipIcon('bg_icon', size: 276),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Figma top bar: 62 tall with its row centred at y 34; back chevron 19 from
/// the start edge, optional title centred on the screen, trailing 16 from the end.
class VipTopBar extends StatelessWidget {
  const VipTopBar({
    super.key,
    this.title,
    this.trailing,
    this.accentBack = false,
    this.showBack = true,
  });

  final String? title;
  final Widget? trailing;

  /// Keeps the back chevron gold in light mode.
  final bool accentBack;

  /// Off on the tabs of the shell.
  final bool showBack;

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
            if (showBack)
              PositionedDirectional(
                // In glass mode the chevron sits in a 40 round glass button,
                // centred where the bare 22 chevron was.
                start: AppGlass.enabled ? 10 : 19,
                child: PressScale(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: AppGlass.enabled
                      ? GlassSurface(
                          borderRadius: BorderRadius.circular(20),
                          child: SizedBox.square(
                            dimension: 40,
                            child: Center(child: BackIcon(accent: accentBack)),
                          ),
                        )
                      : BackIcon(accent: accentBack),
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

/// Route that fades + slides in from the start edge (RTL-aware). [showsPlate]
/// gives a [CarPlateHero] more time to fly.
Route<T> vipRoute<T>(Widget page, {bool showsPlate = false}) {
  return PageRouteBuilder<T>(
    transitionDuration: Duration(milliseconds: showsPlate ? 640 : 420),
    reverseTransitionDuration: Duration(milliseconds: showsPlate ? 480 : 320),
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
/// A long message, such as the server's reason, wraps: the card grows upwards
/// and stays longer.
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
    duration: Duration(
      milliseconds: 2600 + ((widget.message.length - 30) * 60).clamp(0, 5400),
    ),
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
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsetsDirectional.fromSTEB(12, 11, 16, 11),
          decoration: BoxDecoration(
            color: VipColors.surfaceHighlight,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: VipColors.goldA(0.35)),
            boxShadow: [
              BoxShadow(
                color: VipColors.shadow,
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
                  color: VipColors.goldFill(0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: VipIcon(widget.icon, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.message,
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

/// The signed-in guest's photo (VIP protocol photo, else account photo),
/// filling its parent; shows [fallback] until a photo is loaded or when
/// there is none.
class GuestPhoto extends StatelessWidget {
  const GuestPhoto({super.key, required this.fallback});

  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Uint8List?>(
      valueListenable: Session.photo,
      builder: (context, bytes, _) => bytes == null
          ? fallback
          : Image.memory(
              bytes,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}
