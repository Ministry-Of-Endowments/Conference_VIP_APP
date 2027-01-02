import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/api/api_config.dart';
import 'package:vip_app/api/notifications.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/api/travel.dart';
import 'package:vip_app/app/fold.dart';
import 'package:vip_app/app/formats.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/screens/my_trip_screen.dart';

/// Legs as FlightModuleService.MapLeg sends them: times without a zone.
Map<String, dynamic> _leg(
  String direction,
  int sequence,
  String number,
  (int, String, String) from,
  (int, String, String) to,
  String departs,
  String departsUtc,
  String arrives,
  String arrivesUtc, {
  String? fromTerminal,
  String? toTerminal,
}) => {
  'id': sequence,
  'direction': direction,
  'sequence': sequence,
  'flightNumber': number,
  'airlineId': 1,
  'airlineName': 'مصر للطيران',
  'departureAirportId': from.$1,
  'departureAirportCode': from.$2,
  'departureAirportName': from.$3,
  'departureAtUtc': departsUtc,
  'departureLocal': departs,
  'arrivalAirportId': to.$1,
  'arrivalAirportCode': to.$2,
  'arrivalAirportName': to.$3,
  'arrivalAtUtc': arrivesUtc,
  'arrivalLocal': arrives,
  'arrivalCairo': arrives,
  'departureTerminalName': fromTerminal,
  'arrivalTerminalName': toTerminal,
  'isTransit': sequence > 1,
};

const _cai = (1, 'CAI', 'مطار القاهرة الدولي');
const _ist = (8, 'IST', 'مطار إسطنبول');
const _dxb = (4, 'DXB', 'مطار دبي الدولي');

Map<String, dynamic> _travel() => {
  'id': 5,
  'guestId': 9,
  'bookingType': 'RoundTrip',
  'pnr': 'ABC123',
  'status': 'Active',
  'notes': 'ملاحظة داخلية',
  'ticketAttachmentId': 77,
  'ticketFileName': 'ticket.pdf',
  'legs': [
    // Out of order, as nothing promises one.
    _leg(
      'Arrival',
      2,
      'MS 736',
      _ist,
      _cai,
      '2099-01-25T23:30:00',
      '2099-01-25T20:30:00',
      '2099-01-26T01:00:00',
      '2099-01-25T23:00:00',
      toTerminal: 'صالة 2',
    ),
    _leg(
      'Arrival',
      1,
      'MS 100',
      _dxb,
      _ist,
      '2099-01-25T15:00:00',
      '2099-01-25T11:00:00',
      '2099-01-25T19:00:00',
      '2099-01-25T16:00:00',
    ),
    _leg(
      'Departure',
      1,
      'MS 910',
      _cai,
      _dxb,
      '2099-01-28T10:00:00',
      '2099-01-28T08:00:00',
      '2099-01-28T15:30:00',
      '2099-01-28T11:30:00',
      fromTerminal: 'صالة 3',
    ),
  ],
};

/// As a server with a ticket for each way sends it.
Map<String, dynamic> _twoTickets() => _travel()
  ..['outbound'] = {'pnr': null, 'ticketAttachmentId': 77}
  ..['return'] = {'pnr': 'XYZ789', 'ticketAttachmentId': 78};

void main() {
  tearDown(() {
    TravelService.instance = ApiTravelService();
    TravelService.clear();
    AppLocale.notifier.value = AppLocale.ar;
    Session.clear();
  });

  group('API', () {
    late HttpServer server;
    late Map<String, (int, Object?)> answers;
    late List<String> calls;

    setUp(() async {
      HttpOverrides.global = null;
      calls = [];
      answers = {
        '/api/guest-travel/me': (200, _travel()),
        '/api/guest-travel/me/reception-officers': (
          200,
          [
            {
              'id': 2,
              'fullName': 'د. منى',
              'level': 'AccompanyingLeadership',
              'title': 'وكيل الوزارة',
              'phoneNumber': null,
              'photoDownloadUrl': null,
            },
            {
              'id': 1,
              'fullName': 'أحمد علي',
              'level': 'ResidentAirportAdmin',
              'title': 'إداري مقيم',
              'phoneNumber': '+201000000010',
              'photoDownloadUrl': '/api/reception-officers/1/photo',
            },
          ],
        ),
        '/api/airports': (
          200,
          [
            {'id': 1, 'name': 'x', 'nameEn': 'Cairo International'},
            {'id': 4, 'name': 'x', 'nameEn': 'Dubai International'},
          ],
        ),
        '/api/airlines': (
          200,
          {
            'items': [
              {'id': 1, 'name': 'x', 'nameEn': 'EgyptAir'},
            ],
          },
        ),
      };
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((r) async {
        calls.add('${r.uri}');
        final (code, data) = answers[r.uri.path] ?? (404, null);
        r.response
          ..statusCode = code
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

    test('reads both ways, their stops and the English names', () async {
      await TravelService.refresh();
      final travel = TravelService.current.value!.travel!;
      // A server that says nothing of each way: the trip's own, for both.
      for (final toCairo in [true, false]) {
        final booking = travel.bookingFor(toCairo: toCairo);
        expect(booking.pnr, 'ABC123');
        expect(booking.ticketId, 77);
      }
      expect(travel.hasTwoTickets, isFalse);

      final to = travel.arrival!;
      expect([for (final l in to.legs) l.number], ['MS 100', 'MS 736']);
      expect(to.first.departs, DateTime(2099, 1, 25, 15));
      expect(to.last.arrives, DateTime(2099, 1, 26, 1));
      expect(to.duration, const Duration(hours: 12));
      expect([for (final a in to.stops) a.code], ['IST']);
      expect(to.daysLater, 1);
      expect(to.terminal, 'صالة 2');
      expect(travel.departure!.terminal, 'صالة 3');

      expect(formatFlight(to.first), 'مصر للطيران · MS 100');
      AppLocale.notifier.value = AppLocale.en;
      expect(formatFlight(to.first), 'EgyptAir · MS 100');
      expect(formatAirport(to.last.to), 'Cairo International');
      expect(formatTerminal(to.terminal), 'Terminal 2');
      // No English name for this one: the Arabic stays.
      expect(formatAirport(to.first.to), 'مطار إسطنبول');
    });

    test('each way has its own booking and ticket', () async {
      answers['/api/guest-travel/me'] = (200, _twoTickets());
      await TravelService.refresh();
      final travel = TravelService.current.value!.travel!;
      expect(travel.bookingFor(toCairo: true).ticketId, 77);
      expect(travel.bookingFor(toCairo: false).ticketId, 78);
      // No reference of its own: the trip's.
      expect(travel.bookingFor(toCairo: true).pnr, 'ABC123');
      expect(travel.bookingFor(toCairo: false).pnr, 'XYZ789');
      expect(travel.hasTwoTickets, isTrue);

      calls.clear();
      for (final way in [true, false, null]) {
        await TravelService.instance
            .ticket(toCairo: way)
            .then((_) {}, onError: (_) {});
      }
      expect(calls, [
        '/api/guest-travel/me/ticket?direction=Arrival',
        '/api/guest-travel/me/ticket?direction=Departure',
        '/api/guest-travel/me/ticket',
      ]);
    });

    test('the officer based at the airport comes first', () async {
      await TravelService.refresh();
      final officers = TravelService.current.value!.officers;
      expect([for (final o in officers) o.name], ['أحمد علي', 'د. منى']);
      expect(officers.first.phone, '+201000000010');
      expect(officers.first.photoUrl, '/api/reception-officers/1/photo');
    });

    test('no flight yet is not a failure', () async {
      answers['/api/guest-travel/me'] = (404, null);
      await TravelService.refresh();
      expect(TravelService.current.value!.travel, isNull);
      expect(TravelService.current.value!.officers, hasLength(2));

      answers['/api/guest-travel/me'] = (500, null);
      TravelService.clear();
      await expectLater(TravelService.refresh(), throwsA(anything));
      expect(TravelService.current.value, isNull);
    });

    test('the flight shows without the officers or the names', () async {
      answers['/api/guest-travel/me/reception-officers'] = (500, null);
      answers['/api/airports'] = (500, null);
      await TravelService.refresh();
      expect(TravelService.current.value!.travel, isNotNull);
      expect(TravelService.current.value!.officers, isEmpty);
    });

    test('the names load once', () async {
      TravelService.instance = ApiTravelService();
      await TravelService.refresh();
      await TravelService.refresh();
      expect(calls.where((c) => c == '/api/airports'), hasLength(1));
      expect(calls.where((c) => c == '/api/guest-travel/me'), hasLength(2));
    });

    test('an answer after sign-out is dropped', () async {
      final loading = TravelService.refresh();
      TravelService.clear();
      await loading;
      expect(TravelService.current.value, isNull);
    });
  });

  test('the way back matters once the guest has landed', () {
    final travel = GuestTravel.fromJson(_travel());
    expect(travel.next(DateTime.utc(2099, 1, 25))!.toCairo, isTrue);
    expect(travel.next(DateTime.utc(2099, 1, 26))!.toCairo, isFalse);
    expect(const GuestTravel().next(DateTime.utc(2099)), isNull);
  });

  test('a day or more reads in days', () {
    String f(int h, [int m = 0]) =>
        formatDuration(Duration(hours: h, minutes: m));
    AppLocale.notifier.value = AppLocale.ar;
    expect(f(0), '٠ د');
    expect(f(2, 45), '٢ س ٤٥ د');
    expect(f(23, 59), '٢٣ س ٥٩ د');
    expect(f(24), '١ يوم');
    expect(f(27, 30), '١ يوم ٣ س ٣٠ د');
    expect(f(72), '٣ أيام');
    expect(f(6554, 45), '٢٧٣ يومًا ٢ س ٤٥ د');
    AppLocale.notifier.value = AppLocale.en;
    expect(f(27, 30), '1d 3h 30m');
    AppLocale.notifier.value = AppLocale.ar;
  });

  test('flight notifications open the trip', () {
    InboxNotification n(String type, String entity) =>
        InboxNotification.fromJson({
          'id': 1,
          'title': 'x',
          'body': 'x',
          'type': type,
          'entityName': entity,
          'entityId': 1,
        });
    expect(
      n('FlightTravelChanged', 'GuestTravelRecord').topic,
      NoticeTopic.trip,
    );
    expect(n('ReceptionOfficerAssigned', 'Guest').topic, NoticeTopic.trip);
    expect(
      n('AccommodationCancelled', 'GuestAccommodation').topic,
      NoticeTopic.stay,
    );
    expect(n('SeatAssigned', 'Seat').topic, NoticeTopic.seat);
    expect(n('CompanionStayChanged', 'Companion').topic, NoticeTopic.stay);
    for (final type in [
      'CompanionAccountCreated',
      'CompanionDetailsChanged',
      'CompanionTravelChanged',
      'CompanionTicketChanged',
      'CompanionReceptionAssigned',
    ]) {
      expect(n(type, 'Companion').topic, NoticeTopic.trip, reason: type);
    }
    expect(n('CarAssigned', 'Car').topic, isNull);
    expect(n('GuestExcused', 'Guest').topic, isNull);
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

    setUp(() => TravelService.instance = service = _Fake());

    Future<AppLocalizations> pump(
      WidgetTester tester, {
      double width = 390,
    }) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, 1400);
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
          home: const MyTripScreen(),
        ),
      );
      await _run(tester);
      return AppLocalizations.of(tester.element(find.byType(Scaffold)));
    }

    testWidgets('shows the way to Cairo, then the way back on a tap', (
      tester,
    ) async {
      final l = await pump(tester);
      expect(find.text('DXB'), findsOneWidget);
      expect(find.text('ABC123'), findsOneWidget);
      expect(find.text('IST'), findsOneWidget);
      expect(find.text('١:٠٠ ص (+١ يوم)'), findsOneWidget);
      expect(find.text(l.tripLegs), findsOneWidget);
      expect(find.text('أحمد علي'), findsOneWidget);
      expect(find.text('مسؤول المطار · إداري مقيم'), findsOneWidget);
      expect(find.text('\u200e+201000000010'), findsOneWidget);
      // The leg that lands in Cairo names its terminal.
      expect(find.text('مصر للطيران · MS 736 · صالة ٢'), findsOneWidget);
      // The office's own note is not for the guest.
      expect(find.textContaining('ملاحظة'), findsNothing);

      await tester.tap(find.text(l.tripReturnFlight));
      await _run(tester);
      expect(find.text('مصر للطيران · MS 910'), findsOneWidget);
      expect(find.text(l.tripDirect), findsOneWidget);
      expect(find.text(l.tripOnArrival), findsNothing);
      await _leave(tester);
    });

    testWidgets('each way opens its own ticket', (tester) async {
      service.trip = GuestTrip(travel: GuestTravel.fromJson(_twoTickets()));
      final l = await pump(tester);
      Future<void> open(String label) async {
        await tester.runAsync(() async {
          await tester.tap(find.text(label));
          await Future<void>.delayed(const Duration(milliseconds: 400));
        });
        await _run(tester);
        tester.state<NavigatorState>(find.byType(Navigator)).pop();
        await _run(tester);
      }

      expect(find.text(l.tripTicket), findsNothing);
      await open(l.compArrivalTicket);
      await tester.tap(find.text(l.tripReturnFlight));
      await _run(tester);
      expect(find.text('XYZ789'), findsOneWidget);
      expect(find.text('ABC123'), findsNothing);
      await open(l.compReturnTicket);
      expect(service.tickets, [true, false]);
      await _leave(tester);
    });

    testWidgets('the route runs from left to right in both languages', (
      tester,
    ) async {
      final before = AppLocale.notifier.value;
      addTearDown(() => AppLocale.notifier.value = before);
      for (final locale in [AppLocale.ar, AppLocale.en]) {
        AppLocale.notifier.value = locale;
        final l = await pump(tester);
        double x(String text) => tester.getCenter(find.text(text).first).dx;
        expect(x('DXB'), lessThan(150), reason: '$locale');
        expect(x('CAI'), greaterThan(240), reason: '$locale');
        // The times follow their airports.
        expect(x(l.tripDeparture), lessThan(150), reason: '$locale');
        expect(
          tester.getCenter(find.textContaining('(+')).dx,
          greaterThan(240),
          reason: '$locale',
        );
        await _leave(tester);
      }
    });

    testWidgets('a way that is not entered keeps its tab, and says so', (
      tester,
    ) async {
      final full = service.trip;
      // The server repeats the only ticket there is on the way back.
      final both = full.travel!;
      service.trip = GuestTrip(
        travel: GuestTravel(booking: both.booking, arrival: both.arrival),
        officers: full.officers,
      );
      var l = await pump(tester);
      expect(find.text('DXB'), findsOneWidget);
      expect(find.text(l.tripTicket), findsOneWidget);
      await tester.tap(find.text(l.tripReturnFlight));
      await _run(tester);
      expect(find.text(l.tripWayNoneTitle), findsOneWidget);
      expect(find.text(l.tripNoneTitle), findsNothing);
      // Nothing of the other way is left.
      expect(find.byType(FoldingCard), findsNothing);
      expect(find.text('DXB'), findsNothing);
      expect(find.text(l.tripTicket), findsNothing);
      expect(find.text(l.tripOnArrival), findsNothing);
      expect(find.text('أحمد علي'), findsNothing);
      await tester.tap(find.text(l.tripArrivalFlight).first);
      await _run(tester);
      expect(find.text('DXB'), findsOneWidget);
      await _leave(tester);

      // Only the way back: it shows first.
      service.trip = GuestTrip(travel: GuestTravel(departure: both.departure));
      l = await pump(tester);
      expect(find.byType(FoldingCard), findsOneWidget);
      await tester.tap(find.text(l.tripArrivalFlight));
      await _run(tester);
      expect(find.text(l.tripWayNoneTitle), findsOneWidget);
      await _leave(tester);
    });

    testWidgets('says when there is no flight yet, and offers no ticket', (
      tester,
    ) async {
      service.trip = const GuestTrip();
      final l = await pump(tester);
      expect(find.text(l.tripNoneTitle), findsOneWidget);
      expect(find.byType(FoldingCard), findsNothing);
      expect(find.text(l.tripTicket), findsNothing);
      await _leave(tester);
    });

    testWidgets('offline, it can be tried again', (tester) async {
      service.offline = true;
      final l = await pump(tester);
      expect(find.text(l.tripLoadFailed), findsOneWidget);
      service.offline = false;
      await tester.tap(find.text(l.myReqRetry));
      await _run(tester);
      expect(find.text('DXB'), findsOneWidget);
      await _leave(tester);
    });

    testWidgets('a picture ticket opens in the app', (tester) async {
      final l = await pump(tester);
      // The phone's viewer is not there in a test, so the app shows it itself.
      await tester.runAsync(() async {
        await tester.tap(find.text(l.tripTicket));
        await Future<void>.delayed(const Duration(milliseconds: 400));
      });
      await _run(tester);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      await _leave(tester);
    });

    testWidgets('fits a small phone in both languages', (tester) async {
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

class _Fake implements TravelService {
  bool offline = false;
  final tickets = <bool?>[];
  GuestTrip trip = GuestTrip(
    travel: GuestTravel.fromJson(
      _travel(),
      airports: const {1: 'Cairo International', 4: 'Dubai International'},
      airlines: const {1: 'EgyptAir'},
    ),
    officers: const [
      ReceptionOfficer(
        id: 1,
        name: 'أحمد علي',
        title: 'إداري مقيم',
        phone: '+201000000010',
      ),
    ],
  );

  @override
  Future<GuestTrip> load() async =>
      offline ? throw const SocketException('offline') : trip;

  /// A 1×1 PNG.
  @override
  Future<Uint8List> ticket({bool? toCairo}) async {
    tickets.add(toCairo);
    return base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
    );
  }

  @override
  Future<CompanionProfile> me() => throw UnimplementedError();

  @override
  Future<CompanionProfile> companion(int id) => throw UnimplementedError();

  @override
  Future<Uint8List> companionTicket(int id, {required bool toCairo}) =>
      throw UnimplementedError();
}
