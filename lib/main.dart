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
import 'screens/splash_screen.dart';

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
        home: const SplashScreen(),
      ),
    );
  }
}
