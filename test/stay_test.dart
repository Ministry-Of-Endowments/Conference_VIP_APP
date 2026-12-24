import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/api/api_config.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/api/stay.dart';
import 'package:vip_app/app/fold.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/app/persona.dart';
import 'package:vip_app/screens/stay_screen.dart';

/// The answer in MOBILE_HOTEL_ACCOMMODATION_INTEGRATION.md, 4.1.
Map<String, dynamic> _sample() => {
  'hotel': {
    'id': 4,
    'name': 'فندق الماسة',
    'address': 'مدينة نصر، القاهرة',
    'latitude': 30.0444,
    'longitude': 31.2357,
    'phoneNumber': '+20222222222',
  },
  'accommodation': {
    'id': 1,
    'roomNumber': '701',
    'roomTypeName': 'غرفة مزدوجة',
    'roomTypeNameEn': 'Double room',
    'checkInDate': '2027-01-20T00:00:00',
    'checkOutDate': '2027-01-23T00:00:00',
    'numberOfNights': 3,
    'actualCheckInAt': '2027-01-20T22:15:00+02:00',
    'actualCheckOutAt': null,
    'operationalStatus': 'CheckedIn',
    'operationalStatusName': 'متواجد بالفندق / تم التسكين',
    'operationalStatusNameEn': 'Checked in at hotel',
  },
  'supervisor': {'fullName': 'محمد حسن', 'phoneNumber': '+201000000000'},
};

void main() {
  tearDown(() {
    StayService.instance = ApiStayService();
    StayService.clear();
    AppLocale.notifier.value = AppLocale.ar;
    Session.clear();
  });

  group('API', () {
    late HttpServer server;
    late int code;
    late Object? data;

    setUp(() async {
      HttpOverrides.global = null;
      code = 200;
      data = _sample();
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((r) async {
        final known = r.uri.path == '/api/accommodations/me';
        r.response
          ..statusCode = known ? code : 404
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode({
              'status': code == 200 ? 'success' : 'error',
              'message': 'x',
              'data': data,
              'errors': [],
            }),
          );
        await r.response.close();
      });
      ApiConfig.baseUrl = 'http://127.0.0.1:${server.port}';
      Session.accessToken = 'a';
    });

    tearDown(() async {
      ApiConfig.baseUrl = ApiConfig.defaultBaseUrl;
      await server.close(force: true);
    });

    test('reads the stay: plain dates, and Cairo time for arrival', () async {
      await StayService.refresh();
      final stay = StayService.current.value!.stay!;
      expect(stay.room, '701');
      expect(stay.checkIn, DateTime(2027, 1, 20));
      expect(stay.checkOut, DateTime(2027, 1, 23));
      expect(stay.nights, 3);
      expect(stay.arrivedAt, DateTime(2027, 1, 20, 22, 15));
      expect(stay.leftAt, isNull);
      expect(stay.status, StayStatus.checkedIn);
      expect(stay.supervisorPhone, '+201000000000');
      expect(
        '${stay.mapUri}',
        'https://www.google.com/maps/search/?api=1&query=30.0444%2C31.2357',
      );
      expect(Persona.hotel, 'فندق الماسة');
    });

    test('no hotel is an answer, a failure is not', () async {
      data = null;
      await StayService.refresh();
      expect(StayService.current.value, isNotNull);
      expect(StayService.current.value!.stay, isNull);
      expect(Persona.hotel, isEmpty);

      data = _sample();
      await StayService.refresh();
      code = 500;
      await expectLater(StayService.refresh(), throwsA(anything));
      // What was known still shows.
      expect(StayService.current.value!.stay, isNotNull);
    });

    test('an answer after sign-out is dropped', () async {
      final loading = StayService.refresh();
      StayService.clear();
      await loading;
      expect(StayService.current.value, isNull);
    });
  });

  group('screen', () {
    late _Fake service;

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

    setUp(() => StayService.instance = service = _Fake());

    Future<AppLocalizations> pump(
      WidgetTester tester, {
      double width = 390,
    }) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, 900);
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
          home: const StayScreen(),
        ),
      );
      await _run(tester);
      return AppLocalizations.of(tester.element(find.byType(Scaffold)));
    }

    testWidgets('shows the hotel, the room and who looks after it', (
      tester,
    ) async {
      final l = await pump(tester);
      expect(find.text('فندق الماسة'), findsOneWidget);
      expect(find.text('غرفة مزدوجة'), findsOneWidget);
      expect(find.text(l.stayInHotel), findsOneWidget);
      expect(find.textContaining('١٠:١٥ م'), findsOneWidget);
      expect(find.text('محمد حسن'), findsOneWidget);
      expect(find.text('\u200e+201000000000'), findsOneWidget);
      expect(find.text(l.stayCallHotel), findsOneWidget);
      expect(find.text(l.stayMapButton), findsOneWidget);
      await _leave(tester);
    });

    testWidgets('leaves out what the server does not have', (tester) async {
      final j = jsonDecode(jsonEncode(_sample())) as Map<String, dynamic>;
      (j['hotel'] as Map)['phoneNumber'] = null;
      (j['supervisor'] as Map)['phoneNumber'] = null;
      (j['accommodation'] as Map)
        ..['roomNumber'] = null
        ..['actualCheckInAt'] = null
        ..['operationalStatus'] = null;
      service.stay = HotelStay.fromJson(j);
      final l = await pump(tester);
      expect(find.text(l.stayRoomLater), findsOneWidget);
      expect(find.text(l.stayAwaiting), findsOneWidget);
      expect(find.text(l.stayCallHotel), findsNothing);
      expect(find.text('محمد حسن'), findsOneWidget);
      await _leave(tester);
    });

    testWidgets('says when there is no hotel yet', (tester) async {
      service.stay = null;
      final l = await pump(tester);
      expect(find.text(l.stayNoneTitle), findsOneWidget);
      expect(find.byType(FlipCard), findsNothing);
      await _leave(tester);
    });

    testWidgets('offline, it can be tried again and keeps what it has', (
      tester,
    ) async {
      service.offline = true;
      final l = await pump(tester);
      expect(find.text(l.stayLoadFailed), findsOneWidget);
      service.offline = false;
      await tester.tap(find.text(l.myReqRetry));
      await _run(tester);
      expect(find.text(l.stayLoadFailed), findsNothing);
      expect(find.byType(FlipCard), findsOneWidget);
      await tester.pumpWidget(const SizedBox());

      service.offline = true;
      await pump(tester);
      expect(find.text(l.stayLoadFailed), findsOneWidget);
      expect(find.byType(FlipCard), findsOneWidget);
      await _leave(tester);
    });

    testWidgets('fits a small phone in both languages', (tester) async {
      final j = _sample();
      (j['hotel'] as Map)['name'] = 'فندق الماسة كابيتال العاصمة الإدارية';
      (j['accommodation'] as Map)['roomNumber'] = 'A-1204';
      service.stay = HotelStay.fromJson(j);
      for (final locale in [AppLocale.ar, AppLocale.en]) {
        AppLocale.notifier.value = locale;
        await pump(tester, width: 340);
        expect(tester.takeException(), isNull, reason: '$locale');
        await tester.pumpWidget(const SizedBox());
      }
      await _leave(tester);
    });
  });
}

Future<void> _run(WidgetTester tester) async {
  for (var i = 0; i < 70; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _leave(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

class _Fake implements StayService {
  bool offline = false;
  HotelStay? stay = HotelStay.fromJson(_sample());

  @override
  Future<HotelStay?> load() async =>
      offline ? throw const SocketException('offline') : stay;
}
