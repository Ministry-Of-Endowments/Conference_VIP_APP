import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'glass.dart';
import 'locale.dart';

/// One set of the Figma "Theme" variables. [dark] and [light] are its two modes;
/// every name is the Figma variable it comes from.
class VipPalette {
  const VipPalette._({
    required this.brightness,
    required this.bgBase,
    required this.bgInset,
    required this.bgHeader,
    required this.fieldBg,
    required this.surfaceCard,
    required this.surfaceHighlight,
    required this.borderDefault,
    required this.borderSubtle,
    required this.borderStrong,
    required this.goldAccent,
    required this.goldText,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textMuted,
    required this.action,
    required this.success,
    required this.successTint,
    required this.danger,
    required this.plateBg,
    required this.qrBg,
    required this.shadow,
  });

  static const dark = VipPalette._(
    brightness: Brightness.dark,
    bgBase: Color(0xFF0A1222),
    bgInset: Color(0xFF0A1222),
    bgHeader: Color(0xFF0A1222),
    fieldBg: Color(0xFF0A1222),
    surfaceCard: Color(0xFF13203A),
    surfaceHighlight: Color(0xFF162544),
    borderDefault: Color(0xFF22314F),
    borderSubtle: Color(0xFF1C2B48),
    borderStrong: Color(0xFF2A3A5C),
    goldAccent: Color(0xFFE3CF8F),
    goldText: VipColors.gold,
    textPrimary: Color(0xFFF4EEDF),
    textSecondary: Color(0xFFB8C0CF),
    textTertiary: Color(0xFF9AA3B5),
    textMuted: Color(0xFF8F98AB),
    action: VipColors.gold,
    success: Color(0xFF8FC46A),
    successTint: Color(0x248FC46A),
    danger: Color(0xFFF09A7A),
    plateBg: Color(0xFFF4EEDF),
    qrBg: Color(0xFFF4EEDF),
    shadow: Color(0x40000000),
  );

  static const light = VipPalette._(
    brightness: Brightness.light,
    bgBase: Color(0xFFF7F8FB),
    bgInset: Color(0xFFEEF1F6),
    bgHeader: Color(0xFFFFFFFF),
    fieldBg: Color(0xFFFFFFFF),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceHighlight: Color(0xFFFFFCF3),
    borderDefault: Color(0xFFDDE2EB),
    borderSubtle: Color(0xFFE8EBF1),
    borderStrong: Color(0xFFC8D0DD),
    goldAccent: Color(0xFF7A5C12),
    goldText: Color(0xFF8A6A14),
    textPrimary: Color(0xFF182848),
    textSecondary: Color(0xFF44506A),
    textTertiary: Color(0xFF5A6479),
    textMuted: Color(0xFF5A6479),
    action: VipColors.navy,
    success: Color(0xFF2E7D4F),
    successTint: Color(0x1A2E7D4F),
    danger: Color(0xFFA63A14),
    plateBg: Color(0xFFFFFFFF),
    qrBg: Color(0xFFF4F6FA),
    shadow: Color(0x14182848),
  );

  final Brightness brightness;
  final Color bgBase;

  /// Recessed areas, such as the map.
  final Color bgInset;

  /// The band behind the top bar ([VipHeaderBand]).
  final Color bgHeader;
  final Color fieldBg;
  final Color surfaceCard;
  final Color surfaceHighlight;
  final Color borderDefault;
  final Color borderSubtle;
  final Color borderStrong;

  /// `text/accent`.
  final Color goldAccent;

  /// `text/gold`: gold headings and numbers. Brand gold in dark, a deeper gold
  /// in light so it stays readable on white.
  final Color goldText;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textMuted;

  /// `action/primary`: buttons and selected tabs. Gold in dark, navy in light.
  final Color action;
  final Color success;
  final Color successTint;
  final Color danger;

  /// Paper: documents and number plates.
  final Color plateBg;

  /// Panel behind the ticket QR code.
  final Color qrBg;
  final Color shadow;

  bool get isLight => brightness == Brightness.light;

  /// Text and icons on [action]; on gold use [VipColors.ink]. Figma binds them to `bg/base`.
  Color get onAction => bgBase;
}

/// The colours of the mode in use. They are read when a widget builds, so they
/// are not constants; [AppTheme] rebuilds the app when the mode changes.
class VipColors {
  static VipPalette get _p => AppTheme.palette;

  static Color get bgBase => _p.bgBase;
  static Color get bgInset => _p.bgInset;
  static Color get bgHeader => _p.bgHeader;
  static Color get fieldBg => _p.fieldBg;
  static Color get surfaceCard => _p.surfaceCard;
  static Color get surfaceHighlight => _p.surfaceHighlight;
  static Color get borderDefault => _p.borderDefault;
  static Color get borderSubtle => _p.borderSubtle;
  static Color get borderStrong => _p.borderStrong;
  static Color get goldAccent => _p.goldAccent;
  static Color get goldText => _p.goldText;
  static Color get textPrimary => _p.textPrimary;
  static Color get textSecondary => _p.textSecondary;
  static Color get textTertiary => _p.textTertiary;
  static Color get textMuted => _p.textMuted;
  static Color get action => _p.action;
  static Color get onAction => _p.onAction;
  static Color get success => _p.success;
  static Color get successTint => _p.successTint;
  static Color get danger => _p.danger;
  static Color get plateBg => _p.plateBg;
  static Color get qrBg => _p.qrBg;
  static Color get shadow => _p.shadow;

  // The same in both modes.
  static const gold = Color(0xFFCDB163);
  static const orange = Color(0xFFE85818);
  static const navy = Color(0xFF182848);
  static const cream = Color(0xFFF4EEDF);
  static const ink = Color(0xFF0A1222);

  static Color goldA(double a) => gold.withValues(alpha: a);

  /// Opaque base under a gold tint: white in light, the page in dark.
  static Color get tintBase => _p.isLight ? _p.surfaceCard : _p.bgBase;

  /// Gold tint for filled areas. In light mode it is laid over white, so the
  /// page and shadows do not show through and turn it grey.
  static Color goldFill(double a) =>
      _p.isLight ? Color.alphaBlend(goldA(a), _p.surfaceCard) : goldA(a);
}

/// Light or dark mode. Follows the phone until the guest picks one on Home
/// or the login screen; the choice is saved on the device.
class AppTheme {
  AppTheme._();

  static const _key = 'app_theme';

  static final notifier = ValueNotifier<ThemeMode>(ThemeMode.system);

  static bool get isLight => switch (notifier.value) {
    ThemeMode.light => true,
    ThemeMode.dark => false,
    ThemeMode.system =>
      WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.light,
  };

  static VipPalette get palette => isLight ? VipPalette.light : VipPalette.dark;

  static Future<void> load() async {
    final saved = (await SharedPreferences.getInstance()).getString(_key);
    notifier.value = ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  static Future<void> set(ThemeMode mode) async {
    notifier.value = mode;
    await (await SharedPreferences.getInstance()).setString(_key, mode.name);
  }

  static Future<void> toggle() =>
      set(isLight ? ThemeMode.dark : ThemeMode.light);
}

/// Repaints everything below it when the mode changes, keeping the open
/// screens and their state. Colours come from [VipColors] and not from the
/// context, so widgets do not know by themselves that they must rebuild.
class VipThemeScope extends StatefulWidget {
  const VipThemeScope({super.key, required this.child});

  final Widget child;

  @override
  State<VipThemeScope> createState() => _VipThemeScopeState();
}

class _VipThemeScopeState extends State<VipThemeScope>
    with WidgetsBindingObserver {
  bool _light = AppTheme.isLight;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AppTheme.notifier.addListener(_update);
    AppGlass.notifier.addListener(_refreshAll);
  }

  @override
  void dispose() {
    AppTheme.notifier.removeListener(_update);
    AppGlass.notifier.removeListener(_refreshAll);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() => _update();

  void _update() {
    if (_light == AppTheme.isLight) return;
    _light = AppTheme.isLight;
    _refreshAll();
  }

  /// Rebuilds and repaints every widget below, for a new mode or glass setting.
  void _refreshAll() {
    void refresh(Element e) {
      e.markNeedsBuild();
      // Painters read the colours while painting.
      if (e is RenderObjectElement) e.renderObject.markNeedsPaint();
      e.visitChildren(refresh);
    }

    refresh(context as Element);
  }

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.palette;
    final icons = p.isLight ? Brightness.dark : Brightness.light;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: p.bgBase,
        statusBarIconBrightness: icons,
        statusBarBrightness: p.brightness, // iOS
        systemNavigationBarColor: p.bgBase,
        systemNavigationBarIconBrightness: icons,
      ),
      child: Theme(data: buildVipTheme(p), child: widget.child),
    );
  }
}

/// The ministry logo: gold, the same in both modes.
const awqafLogo = 'assets/images/logo_awqaf.png';

/// The council logo: navy calligraphy on light, cream on dark.
String get councilLogo => AppTheme.isLight
    ? 'assets/images/c_council_navy.png'
    : 'assets/images/logo_council.png';

ThemeData buildVipTheme(VipPalette p) {
  final base = ThemeData(brightness: p.brightness, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: p.bgBase,
    colorScheme: base.colorScheme.copyWith(
      primary: p.action,
      surface: p.surfaceCard,
      onPrimary: p.onAction,
      onSurface: p.textPrimary,
    ),
  );
}

/// Almarai for body text (bundled in assets/fonts, works offline).
TextStyle body({
  double size = 13,
  FontWeight weight = FontWeight.w400,
  Color? color,
  double? height,
}) => TextStyle(
  fontFamily: 'Almarai',
  fontSize: size,
  fontWeight: weight,
  color: color ?? VipColors.textPrimary,
  height: height,
);

/// Display headings: El Messiri in Arabic. In English, Playfair Display, whose
/// Latin is clearer (El Messiri's capital I reads as a lowercase l), with El
/// Messiri kept as the fallback for any Arabic inside the text. Both are
/// bundled variable fonts, weight via the wght axis.
TextStyle display({
  double size = 24,
  FontWeight weight = FontWeight.w700,
  Color? color,
  double? height,
}) => TextStyle(
  fontFamily: AppLocale.isAr ? 'ElMessiri' : 'PlayfairDisplay',
  fontFamilyFallback: const ['ElMessiri'],
  // Playfair's default old-style digits make "1:00" look like "I:00".
  fontFeatures: AppLocale.isAr ? null : const [FontFeature.liningFigures()],
  fontSize: size,
  fontWeight: weight,
  fontVariations: [FontVariation('wght', weight.value.toDouble())],
  color: color ?? VipColors.textPrimary,
  height: height,
);
