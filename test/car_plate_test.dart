import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/app/widgets.dart';

void main() {
  Future<void> pump(WidgetTester tester, String plate, double width) =>
      tester.pumpWidget(
        MaterialApp(
          locale: AppLocale.ar,
          supportedLocales: AppLocale.supported,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: Center(child: CarPlate(plate, width: width)),
          ),
        ),
      );

  testWidgets('shows the band and number, scaled to the width', (tester) async {
    await pump(tester, 'أ ب ج ١٢٣٤', 132);
    expect(find.text('مصر EGYPT'), findsOneWidget);
    expect(find.text('أ ب ج ١٢٣٤'), findsOneWidget);
    expect(tester.getSize(find.byType(CarPlate)).width, 132);
    expect(tester.getSize(find.byType(CarPlate)).height, closeTo(36.3, 0.01));
  });

  testWidgets('a long number stays inside the plate', (tester) async {
    const long = 'ABCDEFGHIJKLMNOP ٤٥٦٧٨٩';
    await pump(tester, long, 132);
    final plate = tester.getRect(find.byType(CarPlate));
    final text = tester.getRect(find.text(long));
    expect(text.left, greaterThanOrEqualTo(plate.left));
    expect(text.right, lessThanOrEqualTo(plate.right));
    expect(text.bottom, lessThanOrEqualTo(plate.bottom));
    expect(tester.takeException(), isNull);
  });
}
