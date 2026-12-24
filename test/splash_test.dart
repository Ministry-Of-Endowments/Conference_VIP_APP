import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vip_app/app/widgets.dart';
import 'package:vip_app/main.dart';
import 'package:vip_app/screens/login_screen.dart';
import 'package:vip_app/screens/splash_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  // The sign-in screen has a looping background, so pumpAndSettle never ends.
  Future<void> finishTransition(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('shows both logos, then opens the sign-in screen', (
    tester,
  ) async {
    await tester.pumpWidget(const VipApp());
    await tester.pump(const Duration(milliseconds: 3000));
    expect(find.byType(LoginScreen), findsNothing);
    expect(
      find.descendant(
        of: find.byType(BrandLogos),
        matching: find.byType(Image),
      ),
      findsNWidgets(2),
    );

    await tester.pump(const Duration(milliseconds: 300));
    await finishTransition(tester);
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(BrandLogos), findsOneWidget);
  });

  testWidgets('a tap skips to the sign-in screen', (tester) async {
    await tester.pumpWidget(const VipApp());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byType(SplashScreen));
    await finishTransition(tester);
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('reduced motion shows the finished picture', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const VipApp());
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.byType(LoginScreen), findsNothing);
    await tester.pump(const Duration(milliseconds: 500));
    await finishTransition(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
