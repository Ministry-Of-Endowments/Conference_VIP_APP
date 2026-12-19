import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme.dart';

/// Glass mode: frosted, see-through surfaces. On by default; the guest can
/// turn it off in My Account. The choice is saved on the device.
class AppGlass {
  AppGlass._();

  static const _key = 'app_glass';

  static final notifier = ValueNotifier<bool>(true);

  static bool get enabled => notifier.value;

  static Future<void> load() async {
    notifier.value =
        (await SharedPreferences.getInstance()).getBool(_key) ?? true;
  }

  static Future<void> set(bool on) async {
    notifier.value = on;
    await (await SharedPreferences.getInstance()).setBool(_key, on);
  }

  static Future<void> toggle() => set(!enabled);

  /// The real iOS Liquid Glass is only drawn by native views, so it is used
  /// where a native view can sit behind Flutter: the bottom tab bar.
  static bool get nativeGlass =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
}

/// Frosted glass drawn by Flutter: blurs what is behind it, with a
/// see-through tint, a soft sheen from the top and a light edge.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    required this.borderRadius,
    this.tint,
    this.border,
    this.padding = EdgeInsets.zero,
    this.shadow = false,
    this.dark,
    this.opacity,
    this.blur = 24,
  });

  final Widget child;
  final BorderRadius borderRadius;

  /// Colour seen through the glass. Defaults to the card colour of the mode.
  final Color? tint;

  /// Replaces the light edge.
  final BoxBorder? border;
  final EdgeInsetsGeometry padding;

  /// Soft drop shadow, drawn only outside the shape so the glass stays clear.
  final bool shadow;

  /// Forces dark glass (for parts that stay dark in light mode).
  final bool? dark;

  /// How solid the tint is, 0 to 1. Raise it where text must stay readable
  /// over a background of the other mode.
  final double? opacity;

  /// Blur of what is behind, as a Gaussian sigma. 0 skips the blur, which is
  /// costly on large areas that move.
  final double blur;

  @override
  Widget build(BuildContext context) {
    final isDark = dark ?? !AppTheme.isLight;
    final base = tint ?? VipColors.surfaceCard;
    final alpha = opacity ?? (isDark ? 0.62 : 0.6);
    // A white edge vanishes on the near-white light page; the design's grey
    // border keeps light glass apart from it.
    final edge = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : VipColors.borderDefault;
    final surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        border: border ?? Border.all(color: edge),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.alphaBlend(
              Colors.white.withValues(alpha: isDark ? 0.07 : 0.3),
              base.withValues(alpha: alpha),
            ),
            base.withValues(alpha: alpha * 0.8),
          ],
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
    final glass = blur == 0
        ? surface
        : ClipRRect(
            borderRadius: borderRadius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
              child: surface,
            ),
          );
    if (!shadow) return glass;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: VipColors.shadow,
            blurRadius: 18,
            offset: const Offset(0, 8),
            blurStyle: BlurStyle.outer,
          ),
        ],
      ),
      child: glass,
    );
  }
}

/// Apple's Liquid Glass, drawn by a native iOS view behind Flutter content.
/// Use only where [AppGlass.nativeGlass] is true.
class NativeLiquidGlass extends StatelessWidget {
  const NativeLiquidGlass({super.key, required this.radius});

  final double radius;

  @override
  Widget build(BuildContext context) {
    final dark = !AppTheme.isLight;
    return IgnorePointer(
      child: UiKitView(
        // A new native view when the mode changes, so it renders for it.
        key: ValueKey(dark),
        viewType: 'vip/liquid_glass',
        creationParams: {'radius': radius, 'dark': dark},
        creationParamsCodec: const StandardMessageCodec(),
      ),
    );
  }
}
