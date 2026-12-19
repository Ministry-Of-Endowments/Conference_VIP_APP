import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/app/theme.dart';
import 'package:vip_app/l10n/gen/app_localizations.dart';
import 'package:vip_app/screens/login_screen.dart';

void main() {
  testWidgets('only the logos show while the keyboard is open', (tester) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    AppTheme.notifier.value = ThemeMode.dark;
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 868)
      ..padding = const FakeViewPadding(top: 42, bottom: 44);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        locale: AppLocale.ar,
        supportedLocales: AppLocale.supported,
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: LoginScreen(),
      ),
    );
    // Entrance fades: the first pump starts them, the second ends them.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    final title = AppLocalizations.of(tester.element(find.byType(LoginScreen)))
        .brandTitle;
    // What the guest sees: every fade above the widget, combined.
    double opacityAbove(Finder f) =>
        tester
            .widgetList<FadeTransition>(
              find.ancestor(of: f, matching: find.byType(FadeTransition)),
            )
            .fold<double>(1, (o, w) => o * w.opacity.value) *
        tester
            .widgetList<Opacity>(
              find.ancestor(of: f, matching: find.byType(Opacity)),
            )
            .fold<double>(1, (o, w) => o * w.opacity);
    Future<void> keyboard(double height) async {
      // As on a phone, the keyboard covers the bottom system bar.
      tester.view
        ..viewInsets = FakeViewPadding(bottom: height)
        ..padding = FakeViewPadding(top: 42, bottom: height > 0 ? 0 : 44);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    // One pair of logos, which moves: never a second copy fading in.
    final logos = find.byType(Image);
    expect(logos, findsNWidgets(2));
    expect(opacityAbove(find.text(title)), 1);
    expect(opacityAbove(logos.last), 1);
    final closed = tester.getRect(logos.last);

    await keyboard(374);
    expect(opacityAbove(find.text(title)), 0);
    expect(opacityAbove(logos.last), 1);
    final open = tester.getRect(logos.last);
    expect(open.height, greaterThan(0));
    // Still above the sheet, which now starts above the keyboard.
    final sheetTop = tester
        .getTopLeft(
          find.text(
            AppLocalizations.of(tester.element(find.byType(LoginScreen)))
                .loginTitle,
          ),
        )
        .dy;
    expect(open.bottom, lessThan(sheetTop));
    expect(closed, isNot(open));
    expect(tester.takeException(), isNull);

    // Closing the keyboard brings the text back even if the field keeps focus.
    await keyboard(0);
    expect(opacityAbove(find.text(title)), 1);
    expect(tester.getRect(logos.last), closed);
  });
}
