import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/l10n/gen/app_localizations.dart';
import 'package:vip_app/screens/login_screen.dart';

void main() {
  testWidgets('an error goes away when typing or changing the language', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 868);
    addTearDown(tester.view.reset);

    Future<void> show(Locale locale) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: AppLocale.supported,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const LoginScreen(),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }

    await show(AppLocale.ar);
    final ar = await AppLocalizations.delegate.load(AppLocale.ar);
    Future<void> submit() async {
      await tester.tap(find.text(ar.loginButton));
      await tester.pump(const Duration(seconds: 1));
    }

    await submit();
    expect(find.text(ar.loginErrUsername), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'guest');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(ar.loginErrUsername), findsNothing);

    await submit();
    expect(find.text(ar.loginErrPassword), findsOneWidget);
    await show(const Locale('en'));
    expect(find.text(ar.loginErrPassword), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
