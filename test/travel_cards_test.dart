import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/api/stay.dart';
import 'package:vip_app/api/travel.dart';
import 'package:vip_app/app/fold.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/app/tilt.dart';
import 'package:vip_app/screens/my_trip_screen.dart';
import 'package:vip_app/screens/stay_screen.dart';
import 'package:vip_app/screens/ticket_screen.dart';

void main() {
  late StreamController<Offset> gravity;
  final sensor = Tilt.gravity;

  setUpAll(() async {
    for (final (family, files) in [
      ('Almarai', ['Almarai-Regular', 'Almarai-Bold', 'Almarai-ExtraBold']),
      ('ElMessiri', ['ElMessiri']),
      ('PlayfairDisplay', ['PlayfairDisplay']),
    ]) {
      final loader = FontLoader(family);
      for (final f in files) {
        loader.addFont(rootBundle.load('assets/fonts/$f.ttf'));
      }
      await loader.load();
    }
  });

  setUp(() {
    gravity = StreamController<Offset>.broadcast();
    Tilt.gravity = () => gravity.stream;
    TravelService.instance = _Trip();
    StayService.instance = _Stay();
  });

  tearDown(() {
    Tilt.gravity = sensor;
    TravelService.instance = ApiTravelService();
    TravelService.clear();
    StayService.instance = ApiStayService();
    StayService.clear();
    AppLocale.notifier.value = AppLocale.ar;
    Session.clear();
  });

  Future<AppLocalizations> pump(
    WidgetTester tester,
    Widget home, {
    bool still = false,
    Locale? locale,
    double width = 390,
  }) async {
    AppLocale.notifier.value = locale ?? AppLocale.ar;
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, 868);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: AppLocale.notifier.value,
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
        home: home,
      ),
    );
    await tester.pump();
    return AppLocalizations.of(tester.element(find.byType(Scaffold).last));
  }

  Future<void> run(WidgetTester tester, int ms) async {
    for (var i = 0; i < ms; i += 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> leave(WidgetTester tester) async {
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  }

  Offset tilt(WidgetTester tester) =>
      (tester.widget<TiltTransform>(find.byType(TiltTransform)).listenable
              as Animation<Offset>)
          .value;

  group('ticket', () {
    testWidgets('follows the phone, and rests however it is held', (
      tester,
    ) async {
      await pump(tester, const TicketScreen());
      gravity.add(const Offset(0, 7));
      await run(tester, 1000);
      expect(tilt(tester), Offset.zero);

      gravity.add(const Offset(3, 7));
      await run(tester, 600);
      expect(tilt(tester).dx, greaterThan(0.6));

      // Held that way, it becomes the new rest.
      for (var i = 0; i < 300; i++) {
        gravity.add(const Offset(3, 7));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(tilt(tester).dx.abs(), lessThan(0.05));
      await leave(tester);
    });

    testWidgets('works without a sensor, and stays put on request', (
      tester,
    ) async {
      await pump(tester, const TicketScreen());
      gravity.addError(PlatformException(code: 'NO_SENSOR'));
      await run(tester, 200);
      await leave(tester);

      await pump(tester, const TicketScreen(), still: true);
      expect(gravity.hasListener, isFalse);
      await leave(tester);
    });

    testWidgets('lets the sensor go while another screen covers it', (
      tester,
    ) async {
      await pump(tester, const TicketScreen());
      expect(gravity.hasListener, isTrue);
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
      await run(tester, 1000);
      expect(gravity.hasListener, isFalse);
      nav.pop();
      await run(tester, 1000);
      expect(gravity.hasListener, isTrue);
      await leave(tester);
    });
  });

  group('boarding pass', () {
    double height(WidgetTester tester) =>
        tester.getSize(find.byType(FoldingCard)).height;

    testWidgets('opens by itself; a tap folds it and opens it', (tester) async {
      await pump(tester, const MyTripScreen());
      await run(tester, 300);
      expect(height(tester), 130);
      await run(tester, 2600);
      expect(height(tester), 300);
      // One copy of the pass once it is open.
      expect(find.text('CMN'), findsOneWidget);

      await tester.tap(find.byType(FoldingCard));
      await run(tester, 1300);
      expect(height(tester), 130);
      await tester.tap(find.byType(FoldingCard));
      await run(tester, 1900);
      expect(height(tester), 300);
      await leave(tester);
    });

    testWidgets('is open from the start with reduced motion', (tester) async {
      await pump(tester, const MyTripScreen(), still: true);
      expect(height(tester), 300);
      await leave(tester);
    });
  });

  group('room key', () {
    testWidgets('turns over to the room, and back on a tap', (tester) async {
      final l = await pump(tester, const StayScreen());
      await run(tester, 300);
      expect(find.text(l.stayYourRoom), findsNothing);
      await run(tester, 3000);
      expect(find.text(l.stayYourRoom), findsOneWidget);
      expect(find.text('٤'), findsOneWidget);

      await tester.tap(find.byType(FlipCard));
      await run(tester, 1200);
      expect(find.text(l.stayYourRoom), findsNothing);
      await leave(tester);
    });

    testWidgets('shows the room at once with reduced motion', (tester) async {
      final l = await pump(tester, const StayScreen(), still: true);
      expect(find.text(l.stayYourRoom), findsOneWidget);
      await leave(tester);
    });
  });

  testWidgets('all three fit a small phone in both languages', (tester) async {
    for (final locale in [AppLocale.ar, AppLocale.en]) {
      for (final page in const [TicketScreen(), MyTripScreen(), StayScreen()]) {
        await pump(tester, page, locale: locale, width: 340);
        await run(tester, 3200);
        expect(tester.takeException(), isNull, reason: '$locale $page');
        await tester.pumpWidget(const SizedBox());
      }
    }
    await leave(tester);
  });

  testWidgets('a landing days later reads in days', (tester) async {
    TravelService.instance = _Trip(landsLater: 273);
    await pump(tester, const MyTripScreen(), still: true);
    await run(tester, 3200);
    expect(find.text('٢٧٣ يومًا ٤ س ٥٠ د'), findsOneWidget);
    expect(find.text('٢:٣٠ م (+٢٧٣ يومًا)'), findsOneWidget);
    await leave(tester);
  });
}

/// One direct flight to Cairo.
class _Trip implements TravelService {
  _Trip({this.landsLater = 0});

  /// Days the landing is moved by.
  final int landsLater;

  @override
  Future<GuestTrip> load() async => GuestTrip(
    travel: GuestTravel(
      arrival: FlightWay([
        FlightLeg(
          number: 'MS 848',
          airlineAr: 'مصر للطيران',
          from: const Airport(code: 'CMN', nameAr: 'الدار البيضاء'),
          to: const Airport(code: 'CAI', nameAr: 'القاهرة'),
          departs: DateTime(2099, 1, 25, 8, 40),
          arrives: DateTime(2099, 1, 25 + landsLater, 14, 30),
          departsUtc: DateTime.utc(2099, 1, 25, 7, 40),
          arrivesUtc: DateTime.utc(2099, 1, 25 + landsLater, 12, 30),
        ),
      ], toCairo: true),
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Stay implements StayService {
  @override
  Future<HotelStay?> load() async => HotelStay(
    hotel: 'فندق الماسة',
    room: '1204',
    roomTypeAr: 'جناح',
    roomTypeEn: 'Suite',
    checkIn: DateTime(2027, 1, 25),
    checkOut: DateTime(2027, 1, 28),
    nights: 3,
  );
}
