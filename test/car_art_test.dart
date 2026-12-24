import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/app/persona.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/app/car_art.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/app/widgets.dart';
import 'package:vip_app/screens/home_screen.dart';
import 'package:vip_app/screens/my_car_screen.dart';

Map<String, dynamic> _car({
  String colorAr = '',
  String colorEn = '',
  String typeAr = '',
  String typeEn = '',
}) => {
  'id': 1,
  'colorName': colorAr,
  'colorNameEn': colorEn,
  'vehicleTypeName': typeAr,
  'vehicleTypeNameEn': typeEn,
  'plateLetters': 'أ ب ج',
  'plateNumbers': '1234',
};

void main() {
  AssignedCar car({
    String colorAr = '',
    String colorEn = '',
    String typeAr = '',
    String typeEn = '',
  }) => AssignedCar.fromJson(
    _car(colorAr: colorAr, colorEn: colorEn, typeAr: typeAr, typeEn: typeEn),
  );

  test('finds the paint from the Arabic or the English name', () {
    expect(carPaint(car(colorAr: 'أسود')), isNotNull);
    expect(carPaint(car(colorAr: 'أسود')), carPaint(car(colorEn: 'Black')));
    expect(carPaint(car(colorAr: 'كحلي')), carPaint(car(colorEn: 'Navy Blue')));
    expect(
      carPaint(car(colorEn: 'Navy Blue')),
      isNot(carPaint(car(colorEn: 'Blue'))),
    );
    expect(carPaint(car(colorEn: 'Layered')), isNull);
    expect(carPaint(car()), isNull);
  });

  test('draws SUVs and vans tall, sedans low', () {
    expect(isTallCar(car(typeEn: 'SUV')), isTrue);
    expect(isTallCar(car(typeAr: 'دفع رباعي')), isTrue);
    expect(isTallCar(car(typeAr: 'ميكروباص')), isTrue);
    expect(isTallCar(car(typeEn: 'Business Sedan')), isFalse);
    expect(isTallCar(car(typeAr: 'سيدان')), isFalse);
  });

  group('screens', () {
    // The default test font is wider than the app's and overflows Home.
    setUpAll(() async {
      for (final (family, files) in [
        ('Almarai', ['Almarai-Regular', 'Almarai-Bold', 'Almarai-ExtraBold']),
        ('ElMessiri', ['ElMessiri']),
      ]) {
        final loader = FontLoader(family);
        for (final f in files) {
          loader.addFont(rootBundle.load('assets/fonts/$f.ttf'));
        }
        await loader.load();
      }
    });

    tearDown(Session.clear);

    Future<void> pump(
      WidgetTester tester,
      Widget home, {
      bool hasCar = true,
      bool still = false,
    }) async {
      Session.roles = const [Session.vipRole];
      Session.profile = GuestProfile.fromJson({
        'id': 1,
        'fullName': 'ضيف',
        'assignedCar': hasCar
            ? {..._car(colorEn: 'Black'), 'driverPhoneNumber': '+201000000003'}
            : null,
      });
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(400, 868);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          locale: AppLocale.ar,
          supportedLocales: AppLocale.supported,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: still),
            child: child!,
          ),
          home: Scaffold(body: home),
        ),
      );
    }

    Future<void> leave(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    }

    testWidgets('the car drives in and stops', (tester) async {
      await pump(tester, const MyCarScreen());
      final far = tester.getCenter(find.byType(CarArt)).dx;
      await tester.pump(const Duration(milliseconds: 2700));
      expect(tester.getCenter(find.byType(CarArt)).dx, closeTo(200, 1));
      expect(far, greaterThan(400));
      await leave(tester);
    });

    testWidgets('with reduced motion the car is already there', (tester) async {
      await pump(tester, const MyCarScreen(), still: true);
      expect(tester.getCenter(find.byType(CarArt)).dx, closeTo(200, 1));
      await leave(tester);
    });

    testWidgets('no car is drawn before one is assigned', (tester) async {
      await pump(tester, const MyCarScreen(), hasCar: false);
      expect(find.byType(CarArt), findsNothing);
      await leave(tester);
    });

    testWidgets('Home names the driver and calls them (SRS 4.6)', (
      tester,
    ) async {
      final calls = <String>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      const channel = MethodChannel('plugins.flutter.io/url_launcher');
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add('${call.arguments['url']}');
        return true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      await pump(tester, const HomeScreen());
      await tester.pump(const Duration(seconds: 2));
      expect(find.text(Persona.driver), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('home-call-driver')));
      await tester.pump(const Duration(milliseconds: 500));
      expect(calls, ['tel:${Session.profile!.assignedCar!.driverPhone}']);
      expect(find.byType(MyCarScreen), findsNothing);
      await tester.pump(const Duration(seconds: 5));
      await leave(tester);

      await pump(tester, const HomeScreen(), hasCar: false);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text(Persona.carModel), findsOneWidget);
      expect(find.byKey(const ValueKey('home-call-driver')), findsNothing);
      expect(find.byType(CarPlate), findsNothing);
      await leave(tester);
    });

    testWidgets('the plate flies from Home to My car', (tester) async {
      await pump(tester, const HomeScreen());
      await tester.pump(const Duration(seconds: 2));
      final from = tester.getRect(find.byType(CarPlate));
      await tester.tap(find.byType(CarPlateHero));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 320));
      final way = tester.getRect(find.byType(CarPlate).last);
      expect(way.top, lessThan(from.top));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(find.byType(MyCarScreen), findsOneWidget);
      expect(tester.getSize(find.byType(CarPlate).last).width, 160);
      expect(tester.takeException(), isNull);
      await leave(tester);
    });
  });
}
