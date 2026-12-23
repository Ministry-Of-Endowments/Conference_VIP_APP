import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'api/api_config.dart';
import 'api/push.dart';
import 'api/session.dart';
import 'app/glass.dart';
import 'app/locale.dart';

import 'app/theme.dart';
import 'app/widgets.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiConfig.load();
  await AppLocale.load();
  await AppTheme.load();
  await AppGlass.load();
  await Push.init();
  runApp(const VipApp());
}

class VipApp extends StatefulWidget {
  const VipApp({super.key});

  @override
  State<VipApp> createState() => _VipAppState();
}

class _VipAppState extends State<VipApp> {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    Session.ended.addListener(_sessionEnded);
  }

  @override
  void dispose() {
    Session.ended.removeListener(_sessionEnded);
    super.dispose();
  }

  /// The server ended the session (account disabled, guest apologised,
  /// password reset): back to sign-in, whatever screen is open, with a note.
  void _sessionEnded() {
    final nav = _navigator.currentState;
    if (nav == null) return;
    nav.pushAndRemoveUntil(
      vipRoute(
        LoginScreen(
          notice: lookupAppLocalizations(AppLocale.notifier.value).sessionEnded,
        ),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Arabic is right to left and English left to right: MaterialApp sets
    // the text direction from the locale.
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocale.notifier,
      builder: (context, locale, _) => MaterialApp(
        navigatorKey: _navigator,
        onGenerateTitle: (context) => context.l10n.appTitle,
        debugShowCheckedModeBanner: false,
        builder: (context, child) => VipThemeScope(child: child!),
        locale: locale,
        supportedLocales: AppLocale.supported,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const _Splash(),
      ),
    );
  }
}

/// Logo reveal: a gold ring draws in while the two logos fade up, then the shell appears.
class _Splash extends StatefulWidget {
  const _Splash();

  @override
  State<_Splash> createState() => _SplashState();
}

class _SplashState extends State<_Splash> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..forward();

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 500),
            pageBuilder: (_, _, _) => const LoginScreen(askBiometric: true),
            transitionsBuilder: (_, a, __, child) =>
                FadeTransition(opacity: a, child: child),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = Curves.easeOutCubic.transform(_c.value);
            return Stack(
              alignment: Alignment.center,
              children: [
                Opacity(
                  opacity: t,
                  child: const LatticeBackground(size: 420, opacity: 0.9),
                ),
                SizedBox(
                  width: 170,
                  height: 170,
                  child: CustomPaint(
                    painter: RingPainter(
                      progress: math.min(1, _c.value * 1.4),
                      color: VipColors.gold,
                      track: VipColors.borderStrong,
                    ),
                  ),
                ),
                Opacity(
                  opacity: math.max(0, math.min(1, (_c.value - 0.3) / 0.5)),
                  child: Transform.translate(
                    offset: Offset(0, 12 * (1 - t)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset('assets/images/logo_awqaf.png', height: 64),
                        const SizedBox(height: 14),
                        Text(
                          context.l10n.splashVip,
                          style: display(size: 22, color: VipColors.goldText),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
