import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vip_app/api/api_client.dart';
import 'package:vip_app/api/api_config.dart';
import 'package:vip_app/api/notifications.dart';
import 'package:vip_app/api/push.dart';
import 'package:vip_app/api/saved_session.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/api/travel.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/app/theme.dart';
import 'package:vip_app/app/widgets.dart';
import 'package:vip_app/screens/companion_screen.dart';
import 'package:vip_app/screens/login_screen.dart';
import 'package:vip_app/screens/my_trip_screen.dart';
import 'package:vip_app/screens/nav_bar.dart';
import 'package:vip_app/screens/notification_bell.dart';
import 'package:vip_app/screens/notifications_screen.dart';
import 'package:vip_app/screens/shell.dart';
import 'package:vip_app/screens/signed_in_home.dart';

/// `--dart-define=SHOTS=<folder>` saves the screens there as pictures.
const _shots = String.fromEnvironment('SHOTS');

Map<String, dynamic> _leg(
  int sequence,
  String number,
  (int, String, String) from,
  (int, String, String) to,
  String departs,
  String arrives, {
  String direction = 'Arrival',
}) => {
  'direction': direction,
  'sequence': sequence,
  'flightNumber': number,
  'airlineId': 1,
  'departureAirportId': from.$1,
  'departureAirportCode': from.$2,
  'departureAirportName': from.$3,
  'departureAtUtc': departs,
  'departureLocal': departs,
  'arrivalAirportId': to.$1,
  'arrivalAirportCode': to.$2,
  'arrivalAirportName': to.$3,
  'arrivalAtUtc': arrives,
  'arrivalLocal': arrives,
};

const _cai = (1, 'CAI', 'مطار القاهرة الدولي');
const _ist = (8, 'IST', 'مطار إسطنبول');
const _dxb = (4, 'DXB', 'مطار دبي الدولي');

final _to = _leg(
  1,
  'MS 911',
  _dxb,
  _cai,
  '2099-01-25T15:00:00',
  '2099-01-25T17:30:00',
);
final _back = _leg(
  1,
  'MS 910',
  _cai,
  _dxb,
  '2099-01-28T10:00:00',
  '2099-01-28T15:30:00',
  direction: 'Departure',
);

/// The guest's trip with [CompanionJourneyDto]s inside each direction.
Map<String, dynamic> _travel() {
  Map<String, dynamic> c(
    int id,
    String name, {
    bool travels = true,
    bool incomplete = false,
    List<Object> legs = const [],
  }) => {
    'companionId': id,
    'fullName': name,
    'travelsInDirection': travels,
    'travelIncomplete': incomplete,
    'legs': legs,
  };
  return {
    'pnr': 'ABC123',
    'legs': [_to, _back],
    'outbound': {
      'companions': [
        c(
          3,
          'سارة المنصوري',
          legs: [
            {..._to, 'flightNumber': 'ms911'},
          ],
        ),
        c(
          4,
          'John Smith',
          legs: [
            _leg(
              2,
              'TK 690',
              _ist,
              _cai,
              '2099-01-25T22:30:00',
              '2099-01-26T00:40:00',
            ),
            _leg(
              1,
              'TK 759',
              _dxb,
              _ist,
              '2099-01-25T15:00:00',
              '2099-01-25T19:00:00',
            ),
          ],
        ),
        c(5, 'ليلى أحمد', travels: false),
        c(6, 'عمر أحمد', travels: false, incomplete: true),
      ],
    },
    'return': {
      'companions': [
        c(3, 'سارة المنصوري', travels: false),
        c(4, 'John Smith', legs: [_back]),
      ],
    },
  };
}

/// CompanionProfileDto.
Map<String, dynamic> _profile() => {
  'hostGuestName': 'سالم المنصوري',
  'companion': {
    'id': 4,
    'guestId': 9,
    'fullName': 'John Smith',
    'relationshipTitle': 'مرافق شخصي',
    'phoneNumber': '+201000000020',
    'passportNumber': 'P7654321',
    'notes': 'ملاحظة داخلية',
    'operationalStatusCode': 'CheckedIn',
    'operationalStatusName': 'متواجد بالفندق',
  },
  'outbound': {
    'status': 'Complete',
    'ticketAttachmentId': 12,
    'legs': [
      _leg(
        2,
        'TK 690',
        _ist,
        _cai,
        '2099-01-25T22:30:00',
        '2099-01-26T00:40:00',
      ),
      _leg(
        1,
        'TK 759',
        _dxb,
        _ist,
        '2099-01-25T15:00:00',
        '2099-01-25T19:00:00',
      ),
    ],
  },
  'return': {'status': 'Complete', 'legs': <Object>[]},
  'visa': {
    'visaType': 'VisaOnArrival',
    'visaStatus': 'Issued',
    'visaNumber': 'V99',
    'attachmentFileName': 'V99.pdf',
    'notes': 'ملاحظة التأشيرة',
  },
  'stay': {
    'hotelName': 'فندق الماسة',
    'roomNumber': '1204',
    'checkInDate': '2027-01-25T00:00:00',
    'checkOutDate': '2027-01-28T00:00:00',
    'externalPlaceName': 'شقة بمدينة نصر',
    'externalContactPhone': '+201000000030',
  },
  'receptionOfficers': [
    {
      'id': 1,
      'fullName': 'أحمد علي',
      'level': 'ResidentAirportAdmin',
      'title': 'إداري مقيم',
      'phoneNumber': '+201000000010',
    },
  ],
};

void main() {
  tearDown(() {
    TravelService.instance = ApiTravelService();
    TravelService.clear();
    AppLocale.notifier.value = AppLocale.ar;
    AppTheme.notifier.value = ThemeMode.system;
    Session.clear();
    NotificationService.instance = ApiNotificationService();
    NotificationService.unread.value = 0;
    Push.use(null);
    Push.openedTopic.value = null;
  });

  group('reading', () {
    test('joins both directions, and tells away from not entered', () {
      final travel = GuestTravel.fromJson(_travel());
      expect([for (final c in travel.companions) c.id], [3, 4, 5, 6]);
      final [sara, john, laila, omar] = travel.companions;

      // However the flight number is spaced.
      expect(sara.arrival!.way!.isSameAs(travel.arrival!), isTrue);
      expect(sara.departure!.isAway, isTrue);
      expect(john.arrival!.way!.isSameAs(travel.arrival!), isFalse);
      expect(
        [for (final l in john.arrival!.way!.legs) l.number],
        ['TK 759', 'TK 690'],
      );
      expect(john.departure!.way!.toCairo, isFalse);
      expect(laila.arrival!.isAway, isTrue);
      expect(omar.arrival!.isAway, isFalse);
      expect(omar.arrival!.way, isNull);
    });

    test('a server without companions still gives the trip', () {
      final j = _travel()
        ..remove('outbound')
        ..['return'] = null;
      final travel = GuestTravel.fromJson(j);
      expect(travel.arrival, isNotNull);
      expect(travel.companions, isEmpty);
    });

    test('a flight not entered is not "away"', () {
      final j = _profile()
        ..['return'] = {'status': 'Incomplete', 'legs': <Object>[]}
        ..['stay'] = {'companionId': 4, 'notes': 'x'};
      final p = CompanionProfile.fromJson(j);
      expect(p.departure.isAway, isFalse);
      expect(CompanionProfile.fromJson(_profile()).departure.isAway, isTrue);
      expect(p.stay, isNull);
      expect(p.arrival.hasTicket, isTrue);
      expect(p.departure.hasTicket, isFalse);
    });
  });

  group('the list of its own', () {
    late HttpServer server;
    late Map<String, Object?> answers;
    final calls = <String>[];

    setUp(() async {
      HttpOverrides.global = null;
      calls.clear();
      // CompanionDetailsDto.
      final listed = [
        for (final (id, name, relation) in [
          (4, 'John Smith', 'مرافق شخصي'),
          (7, 'منى علي', null),
        ])
          {
            'id': id,
            'fullName': name,
            'relationshipTitle': relation,
            'passportNumber': 'P1',
          },
      ];
      answers = {
        '/api/guest-travel/me': _travel(),
        '/api/guests/me/companions': listed,
        '/api/vip-guests/me/companions': listed,
      };
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((r) async {
        calls.add(r.uri.path);
        final data = answers[r.uri.path];
        r.response
          ..statusCode = data == null ? 404 : 200
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode({
              'status': data == null ? 'error' : 'success',
              'message': 'x',
              'data': data,
              'errors': <Object>[],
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

    test('says who they are; the trip says how they travel', () async {
      Session.roles = const [Session.vipRole];
      await TravelService.refresh();
      expect(calls, contains('/api/vip-guests/me/companions'));
      expect(calls, isNot(contains('/api/guests/me/companions')));
      final [john, mona] = TravelService.current.value!.companions;
      expect((john.id, john.relationship), (4, 'مرافق شخصي'));
      expect(john.arrival!.way, isNotNull);
      expect((mona.id, mona.relationship), (7, ''));
      expect(mona.arrival, isNull);
    });

    test('shows before the guest has a flight', () async {
      answers.remove('/api/guest-travel/me');
      await TravelService.refresh();
      expect(calls, contains('/api/guests/me/companions'));
      final trip = TravelService.current.value!;
      expect(trip.travel, isNull);
      expect([for (final c in trip.companions) c.id], [4, 7]);
    });

    test('an older server still gives those of the trip', () async {
      answers.remove('/api/guests/me/companions');
      await TravelService.refresh();
      final trip = TravelService.current.value!;
      expect([for (final c in trip.companions) c.id], [3, 4, 5, 6]);
    });
  });

  test('asks the server for the companion and the right ticket', () async {
    HttpOverrides.global = null;
    final calls = <String>[];
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() async {
      ApiConfig.baseUrl = ApiConfig.defaultBaseUrl;
      await server.close(force: true);
    });
    server.listen((r) async {
      calls.add('${r.uri}');
      final data = switch (r.uri.path) {
        '/api/companions/4' => _profile(),
        '/api/airports' => [
          {'id': 1, 'nameEn': 'Cairo International'},
        ],
        _ => null,
      };
      if (r.uri.path.endsWith('/ticket')) {
        r.response.add([1, 2, 3]);
      } else {
        r.response
          ..statusCode = data == null ? 404 : 200
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode({
              'status': data == null ? 'error' : 'success',
              'message': 'x',
              'data': data,
              'errors': <Object>[],
            }),
          );
      }
      await r.response.close();
    });
    ApiConfig.baseUrl = 'http://127.0.0.1:${server.port}';
    Session.accessToken = 'a';

    final p = await TravelService.instance.companion(4);
    expect(p.name, 'John Smith');
    expect(p.arrival.way!.last.to.nameEn, 'Cairo International');
    await TravelService.instance.companionTicket(4, toCairo: true);
    await TravelService.instance.companionTicket(4, toCairo: false);
    expect(calls.where((c) => c.contains('ticket')), [
      '/api/companions/4/ticket?direction=Arrival',
      '/api/companions/4/ticket?direction=Departure',
    ]);
    // This one does not check who asks (reported to the backend).
    expect(calls.where((c) => c.contains('/stay')), isEmpty);
    await expectLater(
      TravelService.instance.companion(5),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'code', 404)),
    );
  });

  group('screens', () {
    late _Fake service;
    late _Inbox inbox;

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
      TravelService.instance = service = _Fake();
      NotificationService.instance = inbox = _Inbox();
      Session.profile = GuestProfile.fromJson(const {
        'fullName': 'John Smith',
        'email': 'john@example.com',
        'phoneNumber': '+201000000020',
      });
    });

    Future<AppLocalizations> pump(
      WidgetTester tester,
      Widget home, {
      double width = 390,
      double height = 1500,
    }) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, height);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepaintBoundary(
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildVipTheme(AppTheme.palette),
            locale: AppLocale.notifier.value,
            supportedLocales: AppLocale.supported,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: home,
          ),
        ),
      );
      await _run(tester);
      return AppLocalizations.of(tester.element(find.byType(Scaffold).last));
    }

    const john = TripCompanion(id: 4, name: 'John Smith');

    testWidgets('the trip lists them for the way that shows', (tester) async {
      final l = await pump(tester, const MyTripScreen());
      expect(find.text(l.compTitle), findsOneWidget);
      expect(find.text(l.compSameFlight), findsOneWidget);
      expect(
        find.text(l.compOtherFlight('\u2066TK 759 + TK 690\u2069')),
        findsOneWidget,
      );
      expect(find.text(l.compAway), findsOneWidget);
      expect(find.text(l.compFlightNotSet), findsOneWidget);

      await tester.tap(find.text(l.tripReturnFlight));
      await _run(tester);
      // Sara stays behind; John flies back with the guest.
      expect(find.text(l.compAway), findsOneWidget);
      expect(find.text(l.compSameFlight), findsOneWidget);

      await tester.tap(find.text('John Smith'));
      await _run(tester);
      expect(find.byType(CompanionScreen), findsOneWidget);
      expect(service.asked, [4]);
      await _leave(tester);
    });

    testWidgets('lists them before the guest has a flight', (tester) async {
      service.trip = const GuestTrip(
        listed: [
          TripCompanion(id: 4, name: 'John Smith', relationship: 'مرافق شخصي'),
        ],
      );
      final l = await pump(tester, const MyTripScreen());
      expect(find.text(l.tripNoneTitle), findsOneWidget);
      expect(find.text('\u2068مرافق شخصي\u2069'), findsOneWidget);
      // Nothing says how they travel, so nothing is claimed.
      expect(find.text(l.compFlightNotSet), findsNothing);
      await tester.tap(find.text('John Smith'));
      await _run(tester);
      expect(service.asked, [4]);
      await _leave(tester);
    });

    testWidgets('no companions, no section', (tester) async {
      service.trip = GuestTrip(
        travel: GuestTravel.fromJson(
          _travel()
            ..remove('outbound')
            ..remove('return'),
        ),
      );
      final l = await pump(tester, const MyTripScreen());
      expect(find.text(l.compTitle), findsNothing);
      await _leave(tester);
    });

    testWidgets('shows flights, stay and officer, and nothing private', (
      tester,
    ) async {
      final l = await pump(tester, const CompanionScreen(companion: john));
      expect(find.text('مرافق شخصي'), findsOneWidget);
      expect(find.text(l.calStatusHotel), findsOneWidget);
      expect(find.textContaining('TK 759'), findsOneWidget);
      expect(find.textContaining('TK 690'), findsOneWidget);
      expect(find.textContaining('(+١ يوم)'), findsOneWidget);
      expect(find.text(l.compAway), findsOneWidget);
      expect(find.text(l.compArrivalTicket), findsOneWidget);
      expect(find.text(l.compReturnTicket), findsNothing);
      expect(find.text('فندق الماسة'), findsOneWidget);
      expect(
        find.text('${l.compRoom('١٢٠٤')} · ٢٥ يناير – ٢٨ يناير'),
        findsOneWidget,
      );
      expect(find.text('شقة بمدينة نصر'), findsOneWidget);
      expect(find.text('أحمد علي'), findsOneWidget);
      // The visa is for the companion alone.
      expect(find.text(l.compVisa), findsNothing);
      expect(find.text(l.compVisaIssued), findsNothing);
      for (final private in ['P7654321', 'V99', 'ملاحظة']) {
        expect(find.textContaining(private), findsNothing);
      }

      await tester.runAsync(() async {
        await tester.tap(find.text(l.compArrivalTicket));
        await Future<void>.delayed(const Duration(milliseconds: 400));
      });
      await _run(tester);
      expect(service.tickets, [(4, true)]);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      await _leave(tester);
    });

    testWidgets('offline, it can be tried again; removed, it says so', (
      tester,
    ) async {
      service.error = const SocketException('offline');
      final l = await pump(tester, const CompanionScreen(companion: john));
      expect(find.text(l.compLoadFailed), findsOneWidget);
      service.error = null;
      await tester.tap(find.text(l.myReqRetry));
      await _run(tester);
      expect(find.text('John Smith'), findsOneWidget);
      await _leave(tester);

      service.error = ApiException('x', statusCode: 404);
      await pump(tester, const CompanionScreen(companion: john));
      expect(find.text(l.compGone), findsOneWidget);
      expect(find.text(l.myReqRetry), findsNothing);
      await _leave(tester);
    });

    testWidgets('a companion who signed in sees their own trip', (
      tester,
    ) async {
      Session.roles = const [Session.guestRole, Session.companionRole];
      expect(signedInHome(), isA<VipShell>());
      Session.roles = const [Session.companionRole];
      expect(signedInHome(), isA<CompanionScreen>());
      final l = await pump(tester, signedInHome());
      expect(service.mine, 1);
      expect(service.asked, isEmpty);
      // The page's title and its tab.
      expect(find.text(l.compMineTitle), findsNWidgets(2));
      expect(find.text(l.compTitle), findsNothing);
      expect(find.text(l.compMineReception), findsOneWidget);
      expect(find.text(l.compVisa), findsOneWidget);
      expect(find.text(l.compVisaIssued), findsOneWidget);
      expect(find.text(l.compVisaOnArrival), findsOneWidget);
      expect(
        find.text(l.compMineHost('\u2068سالم المنصوري\u2069')),
        findsOneWidget,
      );
      expect(find.text('فندق الماسة'), findsNothing);
      await tester.tap(_tab('hotel'));
      await _run(tester);
      expect(find.text('فندق الماسة'), findsOneWidget);
      expect(find.text(l.compArrivalTicket), findsNothing);
      for (final private in ['P7654321', 'V99', 'ملاحظة']) {
        expect(find.textContaining(private, skipOffstage: false), findsNothing);
      }
      await tester.tap(_tab('plane'));
      await _run(tester);
      // One load serves every tab.
      expect(service.mine, 1);
      await tester.runAsync(() async {
        await tester.tap(find.text(l.compArrivalTicket));
        await Future<void>.delayed(const Duration(milliseconds: 400));
      });
      await _run(tester);
      expect(service.tickets, [(4, true)]);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      await _leave(tester);
    });

    testWidgets('a companion sees where their visa stands', (tester) async {
      Session.roles = const [Session.companionRole];
      final l = lookupAppLocalizations(AppLocale.ar);
      for (final (visa, text, type) in [
        (null, l.compVisaNotSet, null),
        // What staff saved before the arrival.
        (
          {'visaType': 'PriorVisa', 'visaStatus': 'InProgress'},
          l.compVisaNotSet,
          null,
        ),
        (
          {'visaType': 'PriorVisa', 'visaStatus': 'Issued'},
          l.compVisaIssued,
          l.compVisaPrior,
        ),
        (
          {'visaType': 'NotRequired', 'visaStatus': 'NotRequired'},
          l.compVisaNotRequired,
          null,
        ),
        (
          {'visaType': 'VisaOnArrival', 'visaStatus': 'RejectedOrStuck'},
          l.compVisaStuck,
          l.compVisaOnArrival,
        ),
      ]) {
        service.visa = visa;
        await pump(tester, signedInHome());
        expect(find.text(text), findsOneWidget, reason: '$visa');
        for (final t in [l.compVisaPrior, l.compVisaOnArrival]) {
          expect(find.text(t), t == type ? findsOneWidget : findsNothing);
        }
        await _leave(tester);
      }
    });

    testWidgets('a companion has an inbox, which opens their tabs', (
      tester,
    ) async {
      Session.roles = const [Session.companionRole];
      final l = await pump(tester, signedInHome(), height: 844);
      final bell = find.byType(NotificationBell).hitTestable();
      expect(
        tester.widget<RoundIcon>(find.byType(RoundIcon).first).badge,
        true,
      );
      await tester.tap(bell);
      await _run(tester);
      await _shot(tester, 'inbox');
      await tester.tap(find.byKey(const ValueKey('notification-2')));
      await _run(tester);
      expect(inbox.read, [2]);
      expect(find.byType(NotificationsScreen), findsNothing);
      expect(find.byType(MyTripScreen), findsNothing);
      expect(find.text('فندق الماسة').hitTestable(), findsOneWidget);

      await tester.tap(bell);
      await _run(tester);
      await tester.tap(find.byKey(const ValueKey('notification-1')));
      await _run(tester);
      expect(find.text(l.compMineReception).hitTestable(), findsOneWidget);

      inbox.items = const [];
      await tester.tap(bell);
      await _run(tester);
      expect(find.text(l.compNotifEmptyText), findsOneWidget);
      await _leave(tester);
      expect(NotificationService.unread.value, 0);
    });

    testWidgets('a tapped notification closes what is over their tab', (
      tester,
    ) async {
      Session.roles = const [Session.companionRole];
      // It started the app, before the sign-in.
      Push.openedTopic.value = NoticeTopic.stay;
      await pump(tester, signedInHome(), height: 844);
      expect(find.text('فندق الماسة').hitTestable(), findsOneWidget);
      expect(Push.openedTopic.value, isNull);

      await tester.tap(find.byType(NotificationBell).hitTestable());
      await _run(tester);
      final loads = service.mine;
      Push.openedTopic.value = NoticeTopic.trip;
      await _run(tester);
      expect(find.byType(NotificationsScreen), findsNothing);
      expect(find.text('فندق الماسة').hitTestable(), findsNothing);
      expect(service.mine, loads + 1);
      await _leave(tester);
    });

    testWidgets('the phone of a companion registers for notifications', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      Session.roles = const [Session.companionRole];
      Session.accessToken = 'a';
      final source = _Source();
      Push.use(source);
      await pump(tester, signedInHome(), height: 844);
      // The phone's answer about a fingerprint comes outside the test's clock.
      for (var i = 0; i < 20 && source.asked == 0; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      expect(source.asked, 1);
      await _leave(tester);
    });

    testWidgets('a companion can sign out when nothing loads', (tester) async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      SavedSession.reset();
      Session.roles = const [Session.companionRole];
      service.error = ApiException('x', statusCode: 404);
      final l = await pump(tester, const CompanionScreen.mine());
      expect(find.text(l.compMineGone), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      service.error = const SocketException('offline');
      await pump(tester, const CompanionScreen.mine());
      expect(find.text(l.compMineLoadFailed), findsOneWidget);
      await tester.tap(_tab('nav_user'));
      await _run(tester);
      await tester.tap(find.text(l.accountSignOut));
      await _run(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(Session.roles, isEmpty);
      await _leave(tester);
    });

    testWidgets('a companion on a phone', (tester) async {
      Session.roles = const [Session.companionRole];
      await pump(tester, signedInHome(), height: 844);
      await _shot(tester, 'phone_0');
      for (final (i, icon) in ['hotel', 'nav_user'].indexed) {
        await tester.tap(_tab(icon));
        await _run(tester);
        await _shot(tester, 'phone_${i + 1}');
      }
      await _leave(tester);
    });

    testWidgets('fits a small phone in both languages and themes', (
      tester,
    ) async {
      for (final locale in [AppLocale.ar, AppLocale.en]) {
        for (final mode in [ThemeMode.light, ThemeMode.dark]) {
          AppLocale.notifier.value = locale;
          AppTheme.notifier.value = mode;
          final tag = '${locale.languageCode}_${mode.name}';
          await pump(tester, const MyTripScreen(), width: 340);
          expect(tester.takeException(), isNull, reason: tag);
          await _shot(tester, 'trip_$tag');
          await tester.pumpWidget(const SizedBox());
          await pump(
            tester,
            const CompanionScreen(companion: john),
            width: 340,
          );
          expect(tester.takeException(), isNull, reason: tag);
          await _shot(tester, 'companion_$tag');
          await tester.pumpWidget(const SizedBox());
          await pump(tester, const CompanionScreen.mine(), width: 340);
          expect(tester.takeException(), isNull, reason: tag);
          await _shot(tester, 'mine_$tag');
          for (final icon in ['hotel', 'nav_user']) {
            await tester.tap(_tab(icon));
            await _run(tester);
            expect(tester.takeException(), isNull, reason: '$tag $icon');
            await _shot(tester, 'mine_${icon}_$tag');
          }
          await tester.pumpWidget(const SizedBox());
        }
      }
      await _leave(tester);
    });
  });
}

Finder _tab(String icon) => find.descendant(
  of: find.byType(VipNavBar),
  matching: find.byWidgetPredicate((w) => w is VipIcon && w.name == icon),
);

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

Future<void> _shot(WidgetTester tester, String name) async {
  if (_shots.isEmpty) return;
  // Icons load outside the test's clock.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
  await tester.pump();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byType(RepaintBoundary).first,
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_shots/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

class _Fake implements TravelService {
  Object? error;
  final asked = <int>[];
  int mine = 0;
  Object? visa = _profile()['visa'];
  final tickets = <(int, bool)>[];
  GuestTrip trip = GuestTrip(travel: GuestTravel.fromJson(_travel()));

  @override
  Future<GuestTrip> load() async => trip;

  @override
  Future<CompanionProfile> companion(int id) async {
    asked.add(id);
    if (error != null) throw error!;
    return CompanionProfile.fromJson(_profile());
  }

  @override
  Future<CompanionProfile> me() async {
    mine++;
    if (error != null) throw error!;
    return CompanionProfile.fromJson({..._profile(), 'visa': visa});
  }

  /// A 1×1 PNG.
  @override
  Future<Uint8List> companionTicket(int id, {required bool toCairo}) async {
    tickets.add((id, toCairo));
    return base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
    );
  }

  @override
  Future<Uint8List> ticket({bool? toCairo}) => throw UnimplementedError();
}

class _Inbox implements NotificationService {
  final read = <int>[];
  List<InboxNotification> items = [
    for (final (id, type, title) in [
      (2, 'CompanionStayChanged', 'تحديث إقامتك'),
      (1, 'CompanionTicketChanged', 'تحديث تذكرتك'),
    ])
      InboxNotification(
        id: id,
        title: title,
        body: 'تم تحديث بياناتك.',
        type: type,
        entityName: 'Companion',
        entityId: 4,
        isRead: false,
        createdAt: DateTime(2026, 12, 24, 13, id),
      ),
  ];

  @override
  Future<NotificationPage> page(int number) async =>
      (items: items, hasMore: false);

  @override
  Future<void> loadUnread() async =>
      NotificationService.unread.value = items.length;

  @override
  Future<void> markRead(int id) async => read.add(id);

  @override
  Future<void> markAllRead() async {}
}

/// Not allowed, so nothing goes to the network.
class _Source implements PushSource {
  int asked = 0;

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();

  @override
  Future<bool> requestPermission() async {
    asked++;
    return false;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
