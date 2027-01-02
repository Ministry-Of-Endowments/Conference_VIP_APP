import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/api/api_client.dart';
import 'package:vip_app/api/api_config.dart';
import 'package:vip_app/api/car_requests.dart';
import 'package:vip_app/api/guest_calendar.dart';
import 'package:vip_app/api/notifications.dart';
import 'package:vip_app/api/program.dart';
import 'package:vip_app/api/push.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/api/stay.dart';
import 'package:vip_app/api/travel.dart';
import 'package:vip_app/app/agenda.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/screens/calendar_view.dart';
import 'package:vip_app/screens/program_event_screen.dart';
import 'package:vip_app/screens/program_screen.dart';

DateTime at(int day, int h, [int m = 0]) => DateTime(2027, 1, day, h, m);

ProgramEvent event(
  int id,
  DateTime start,
  DateTime end, {
  String? title,
  ProgramType type = ProgramType.scientific,
  String venue = 'القاعة الرئيسية',
  DateTime? departure,
  ProgramPart? mine,
  List<ProgramPart> people = const [],
}) => ProgramEvent(
  id: id,
  title: title ?? 'جلسة $id',
  type: type,
  start: start,
  end: end,
  venue: venue,
  departure: departure,
  mine: mine,
  people: people,
);

const speaker = ProgramPart(id: 70, role: ProgramRole.speaker, paper: 'بحثي');

FlightWay flight({
  required bool toCairo,
  required DateTime departs,
  required DateTime arrives,
  required DateTime departsUtc,
  required DateTime arrivesUtc,
}) {
  const cairo = Airport(code: 'CAI', nameAr: 'القاهرة', nameEn: 'Cairo');
  const london = Airport(code: 'LHR', nameAr: 'لندن', nameEn: 'London');
  return FlightWay([
    FlightLeg(
      number: 'MS 778',
      from: toCairo ? london : cairo,
      to: toCairo ? cairo : london,
      departs: departs,
      arrives: arrives,
      departsUtc: departsUtc,
      arrivesUtc: arrivesUtc,
    ),
  ], toCairo: toCairo);
}

/// Leaves London at night and lands the next morning.
final overnight = flight(
  toCairo: true,
  departs: at(24, 22, 30),
  arrives: at(25, 5),
  departsUtc: DateTime.utc(2027, 1, 24, 22, 30),
  arrivesUtc: DateTime.utc(2027, 1, 25, 3),
);

const _london = Airport(code: 'LHR', nameAr: 'لندن', nameEn: 'London');
const _istanbul = Airport(code: 'IST', nameAr: 'إسطنبول', nameEn: 'Istanbul');
const _cairo = Airport(code: 'CAI', nameAr: 'القاهرة', nameEn: 'Cairo');

/// London to Cairo with a stop in Istanbul from 14:00 to 16:30 there.
final withStop = FlightWay([
  FlightLeg(
    number: 'TK 1',
    from: _london,
    to: _istanbul,
    departs: at(25, 7),
    arrives: at(25, 14),
    departsUtc: DateTime.utc(2027, 1, 25, 7),
    arrivesUtc: DateTime.utc(2027, 1, 25, 11),
  ),
  FlightLeg(
    number: 'TK 2',
    sequence: 2,
    from: _istanbul,
    to: _cairo,
    departs: at(25, 16, 30),
    arrives: at(25, 18),
    departsUtc: DateTime.utc(2027, 1, 25, 13, 30),
    arrivesUtc: DateTime.utc(2027, 1, 25, 16),
  ),
], toCairo: true);

HotelStay stay(int from, int to) => HotelStay(
  hotel: 'فندق الماسة',
  checkIn: DateTime(2027, 1, from),
  checkOut: DateTime(2027, 1, to),
  nights: to - from,
);

CarRequest car(
  int id,
  CarRequestStatus status, {
  DayTime? end,
  AssignedCar? assigned,
}) => CarRequest(
  id: id,
  number: 'CR-$id',
  destination: 'المتحف $id',
  mapsLink: '',
  day: DateTime(2027, 1, 26),
  start: const DayTime(20, 0),
  end: end,
  car: assigned,
  createdAt: at(20, 9),
  status: status,
);

class FakeProgram implements ProgramService {
  List<ProgramEvent> events = [];
  bool fails = false;
  int loads = 0;

  @override
  Future<List<ProgramEvent>> load() async {
    loads++;
    if (fails) throw ApiException('x', statusCode: 500);
    return events;
  }
}

class FakeCalendar implements GuestCalendarService {
  GuestCalendar calendar = const GuestCalendar();
  bool fails = false;

  @override
  Future<GuestCalendar> load() async =>
      fails ? throw ApiException('x', statusCode: 500) : calendar;
}

Appointment meeting({String place = 'فندق الماسة', String about = ''}) =>
    Appointment(
      id: 9,
      title: 'لقاء مع رئيس اللجنة',
      start: at(25, 18),
      end: at(25, 18, 30),
      place: place,
      description: about,
    );

class FakeTravel implements TravelService {
  GuestTravel? travel;
  List<ReceptionOfficer> officers = const [];
  bool fails = false;
  int loads = 0;

  @override
  Future<GuestTrip> load() async {
    loads++;
    if (fails) throw ApiException('x', statusCode: 500);
    return GuestTrip(travel: travel, officers: officers);
  }

  @override
  Future<Uint8List> ticket({bool? toCairo}) => throw UnimplementedError();

  @override
  Future<CompanionProfile> me() => throw UnimplementedError();

  @override
  Future<CompanionProfile> companion(int id) => throw UnimplementedError();

  @override
  Future<Uint8List> companionTicket(int id, {required bool toCairo}) =>
      throw UnimplementedError();
}

class FakeStay implements StayService {
  HotelStay? stay;

  @override
  Future<HotelStay?> load() async => stay;
}

class FakeCars implements CarRequestService {
  List<CarRequest> list = [];

  @override
  Future<List<CarRequest>> myRequests() async => list;
  @override
  Future<CarRequest> submit(CarRequestDraft draft) =>
      throw UnimplementedError();
  @override
  Future<CarRequest> cancel(CarRequest request) => throw UnimplementedError();
}

void main() {
  late FakeProgram program;
  late FakeTravel travel;
  late FakeStay hotel;
  late FakeCars cars;
  late FakeCalendar own;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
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
    ProgramService.instance = program = FakeProgram();
    TravelService.instance = travel = FakeTravel();
    StayService.instance = hotel = FakeStay();
    CarRequestService.instance = cars = FakeCars();
    GuestCalendarService.instance = own = FakeCalendar();
  });

  tearDown(() {
    Agenda.clear();
    ProgramService.instance = ApiProgramService();
    TravelService.instance = ApiTravelService();
    StayService.instance = ApiStayService();
    CarRequestService.instance = ApiCarRequestService();
    GuestCalendarService.instance = ApiGuestCalendarService();
    AppLocale.notifier.value = AppLocale.ar;
    Session.clear();
    Push.openedEvent.value = null;
  });

  group('API', () {
    late HttpServer server;
    final asked = <String>[];
    int? calendarFails;
    Map<String, dynamic> calendar(String day) => {
      'selectedDate': day,
      'participationDays': ['2027-01-25', '2027-01-26', '2027-01-27'],
      'context': {
        'operationalStatus': {
          'statusCode': 'EnRouteToHotel',
          'statusName': 'في الطريق إلى الفندق',
        },
      },
      'events': [
        // Past midnight: the server has it on both days.
        if (day != '2027-01-27')
          {
            'eventId': 'appointment:9:general',
            'category': 'appointment',
            'sourceRecordId': '9',
            'title': ' عشاء ',
            'start': '2027-01-25T23:00:00.0000000+02:00',
            'end': '2027-01-26T00:30:00.0000000+02:00',
            'location': null,
            'details': {'guestIds': '1'},
          },
        if (day == '2027-01-27')
          {
            'eventId': 'program:8:event',
            'category': 'program',
            'sourceRecordId': '8',
            'title': 'الختام',
            'start': '2027-01-27T15:00:00+02:00',
            'details': {
              'programEventId': '8',
              'seatRow': '3',
              'seatNumber': '12',
            },
          },
      ],
    };
    Map<String, dynamic> part(int id, int guest, String role) => {
      'id': id,
      'programEventId': 5,
      'guestId': guest,
      'guestName': 'ضيف $guest',
      'role': role,
      'paperTitle': 'بحث $guest',
    };

    setUp(() async {
      asked.clear();
      calendarFails = null;
      HttpOverrides.global = null;
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((r) async {
        final day = r.uri.queryParameters['date'];
        final own = r.uri.path == '/api/calendar/me';
        if (own) asked.add(day ?? '');
        // Only a later day fails when it is a server error.
        final code = own && (day != null || calendarFails != 500)
            ? calendarFails
            : null;
        final data = switch (r.uri.path) {
          _ when code != null => null,
          '/api/calendar/me' => calendar(day ?? '2027-01-25'),
          '/api/program/events' => [
            {
              'id': 5,
              'eventTypeCode': 'BookFairSeminar',
              'eventTypeName': 'ندوة',
              'title': ' زيارة ',
              'dayTitle': 'اليوم الأول',
              'venueName': null,
              // Without a zone it is still UTC.
              'startsAt': '2027-01-26T14:30:00',
              'endsAt': '2027-01-26T16:15:00Z',
              'departureAt': '2027-01-26T14:00:00',
              'chairName': null,
              'isPublished': true,
              'participations': [
                part(70, 1, 'Speaker'),
                part(71, 2, 'Chair'),
                part(72, 3, 'Participant'),
              ],
            },
            {
              'id': 6,
              'title': 'مسودة',
              'startsAt': '2027-01-26T14:30:00',
              'isPublished': false,
            },
            {'id': 7, 'title': 'بلا موعد'},
          ],
          '/api/program/me/participations' => [part(70, 1, 'Speaker')],
          _ => null,
        };
        r.response
          ..statusCode = code ?? (data == null ? 404 : 200)
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode({
              'status': 'success',
              'message': '',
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

    test('reads the program in Cairo time, with the guest\'s part', () async {
      ProgramService.instance = ApiProgramService();
      await ProgramService.refresh();
      final e = ProgramService.current.value!.single;
      expect(e.type, ProgramType.bookFair);
      expect(e.title, 'زيارة');
      expect(e.venue, isEmpty);
      expect(e.start, at(26, 16, 30));
      expect(e.end, at(26, 18, 15));
      expect(e.departure, at(26, 16));
      expect(e.mine!.role, ProgramRole.speaker);
      expect(e.mine!.paper, 'بحث 1');
      // Not the guest again, nor who only attends.
      expect(e.people.map((p) => p.name), ['ضيف 2']);
    });

    test('reads the guest\'s own calendar, every day of it once', () async {
      GuestCalendarService.instance = ApiGuestCalendarService();
      await GuestCalendarService.refresh();
      final c = GuestCalendarService.current.value!;
      expect(asked, unorderedEquals(['', '2027-01-26', '2027-01-27']));
      final a = c.appointments.single;
      expect((a.id, a.title, a.place), (9, 'عشاء', ''));
      expect((a.start, a.end), (at(25, 23), at(26, 0, 30)));
      expect((c.seats[8]?.row, c.seats[8]?.seat), ('3', '12'));
      expect(c.status?.code, 'EnRouteToHotel');
    });

    test(
      'a server without it, or a guest without one, is not a failure',
      () async {
        GuestCalendarService.instance = ApiGuestCalendarService();
        for (final code in [404, 403]) {
          calendarFails = code;
          GuestCalendarService.clear();
          await GuestCalendarService.refresh();
          expect(GuestCalendarService.current.value?.appointments, isEmpty);
        }
      },
    );

    test('a day that fails keeps what it had, and says so', () async {
      GuestCalendarService.instance = ApiGuestCalendarService();
      await Agenda.refresh(const {AgendaSource.appointments});
      calendarFails = 500;
      await Agenda.refresh(const {AgendaSource.appointments});
      expect(Agenda.failed.value, {AgendaSource.appointments});
      expect(GuestCalendarService.current.value?.appointments, hasLength(1));
    });
  });

  group('days', () {
    test('an overnight flight shows on both days, on each clock', () {
      final items = agendaItems(travel: GuestTravel(arrival: overnight));
      expect(items.map((i) => (i.id, i.start)), [
        ('flight-in-off', at(24, 22, 30)),
        ('flight-in', at(25, 5)),
      ]);
      expect(items.map((i) => i.isAbroad), [true, false]);
    });

    test('an event past midnight stays on the day it starts', () {
      final [a, b] = agendaItems(
        program: [
          event(1, at(26, 22), at(27, 1)),
          event(2, at(26, 23), at(27, 0)),
        ],
      );
      expect(a.day, DateTime(2027, 1, 26));
      expect(a.endsLater, isTrue);
      expect(a.isRunning(at(27, 0, 30)), isTrue);
      expect(a.isPast(at(27, 0, 30)), isFalse);
      expect(a.isPast(at(27, 1)), isTrue);
      // Midnight itself is still the evening.
      expect(b.endsLater, isFalse);
    });

    test('only what concerns the guest can clash', () {
      List<AgendaItem> of(ProgramPart? second) => agendaItems(
        program: [
          event(1, at(26, 9), at(26, 11), mine: speaker),
          event(2, at(26, 10), at(26, 12), mine: second),
          // Starts as the first ends.
          event(3, at(26, 12), at(26, 13), mine: speaker),
        ],
      );
      expect(of(null).every((i) => i.conflicts.isEmpty), isTrue);
      final [a, b, c] = of(speaker);
      expect(a.conflicts, ['جلسة 2']);
      expect(b.conflicts, ['جلسة 1']);
      expect(c.conflicts, isEmpty);
    });

    test('a visit takes the time from when the group leaves', () {
      final [_, visit] = agendaItems(
        program: [
          event(1, at(26, 15), at(26, 16, 10), mine: speaker),
          event(
            2,
            at(26, 16, 30),
            at(26, 18),
            type: ProgramType.visit,
            departure: at(26, 16),
            mine: speaker,
          ),
        ],
      );
      expect(visit.kind, AgendaKind.visit);
      expect(visit.conflicts, ['جلسة 1']);
    });

    test('a flight home clashes with a talk after take-off', () {
      final out = flight(
        toCairo: false,
        departs: at(27, 15),
        arrives: at(27, 18),
        departsUtc: DateTime.utc(2027, 1, 27, 13),
        arrivesUtc: DateTime.utc(2027, 1, 27, 18),
      );
      final items = agendaItems(
        travel: GuestTravel(departure: out),
        program: [event(1, at(27, 16), at(27, 17), mine: speaker)],
      );
      expect(items.first.conflicts, ['جلسة 1']);
      expect(items.last.conflicts, hasLength(1));
    });

    test('a car shows once it is approved; a closed one is over', () {
      final items = agendaItems(
        cars: [
          for (final (i, s) in CarRequestStatus.values.indexed) car(i, s),
          // Closed after the trip, not unanswered.
          car(
            9,
            CarRequestStatus.closed,
            assigned: AssignedCar.fromJson(const {'id': 3}),
          ),
        ],
      );
      expect(items.map((i) => i.id), ['car-2', 'car-9']);
      expect(items.last.isPast(at(26, 8)), isTrue);
      expect(items.first.isPast(at(26, 8)), isFalse);
    });

    test('a car back after midnight ends the next day', () {
      final [i] = agendaItems(
        cars: [car(1, CarRequestStatus.approved, end: const DayTime(1, 0))],
      );
      expect(i.end, at(27, 1));
      expect(i.endsLater, isTrue);
    });

    test('a flight with a stop shows every stage, on each clock', () {
      final items = agendaItems(travel: GuestTravel(arrival: withStop));
      expect(items.map((i) => i.id), [
        'flight-in-off',
        'flight-in-stop-1',
        'flight-in',
      ]);
      final stop = items[1];
      expect(stop.title, 'ترانزيت في إسطنبول');
      expect((stop.start, stop.end), (at(25, 14), at(25, 16, 30)));
      expect(stop.isAbroad, isTrue);
      // 13:30 UTC is 15:30 in Cairo.
      expect(stop.isPast(at(25, 15, 29)), isFalse);
      expect(stop.isPast(at(25, 15, 30)), isTrue);
      // The way as a whole is what clashes, once.
      final busy = agendaItems(
        travel: GuestTravel(arrival: withStop),
        program: [event(1, at(25, 15), at(25, 16), mine: speaker)],
      );
      expect(busy.firstWhere((i) => i.event != null).conflicts, [
        'الوصول إلى القاهرة',
      ]);
    });

    test('each filter keeps its own', () {
      final items = agendaItems(
        program: [
          event(1, at(26, 9), at(26, 10)),
          event(2, at(26, 11), at(26, 12), mine: speaker),
        ],
        travel: GuestTravel(arrival: withStop),
        stay: stay(25, 28),
        cars: [car(1, CarRequestStatus.approved)],
        appointments: [meeting()],
      );
      List<String> ids(AgendaFilter f) => [
        for (final i in items.where(f.shows)) i.id,
      ];
      expect(ids(AgendaFilter.all), hasLength(9));
      expect(ids(AgendaFilter.transport), [
        'flight-in-off',
        'flight-in-stop-1',
        'flight-in',
        'car-1',
      ]);
      expect(ids(AgendaFilter.program), ['event-1', 'event-2']);
      expect(ids(AgendaFilter.mine), ['event-2']);
    });

    test('a seat without its event is not guessed', () {
      const d = {'seatRow': '3', 'seatNumber': '12'};
      expect(MySeat.fromJson({'details': d}), isNull);
      final s = MySeat.fromJson({
        'details': {...d, 'programEventId': '5'},
      });
      expect((s?.eventId, s?.row, s?.seat), (5, '3', '12'));
    });

    test('opens today, or on the first day while all is ahead', () {
      final items = agendaItems(program: [event(1, at(26, 9), at(26, 10))]);
      expect(openingDay(items, at(1, 12)), DateTime(2027, 1, 26));
      expect(openingDay(items, at(26, 23)), DateTime(2027, 1, 26));
      expect(openingDay(items, at(30, 9)), DateTime(2027, 1, 30));
      expect(openingDay(const [], at(3, 9)), DateTime(2027, 1, 3));
    });

    test('the nearest day is the next, else the last one before', () {
      final items = agendaItems(
        program: [
          event(1, at(20, 9), at(20, 10)),
          event(2, at(26, 9), at(26, 10)),
        ],
      );
      expect(nearestDay(items, DateTime(2027, 1, 21)), DateTime(2027, 1, 26));
      expect(nearestDay(items, DateTime(2027, 1, 28)), DateTime(2027, 1, 26));
      expect(nearestDay(const [], DateTime(2027, 1, 28)), isNull);
    });
  });

  test('notifications about the program open its event', () {
    const byEvent = InboxNotification(
      id: 1,
      title: '',
      body: '',
      entityName: 'ProgramEvent',
      entityId: 5,
    );
    expect(byEvent.program, const ProgramRef(5));
    Push.opened({
      'type': 'ProgramParticipationReminder',
      'entityName': 'ProgramParticipation',
      'entityId': '70',
    });
    expect(Push.openedEvent.value, const ProgramRef(70, isPart: true));
    final e = event(5, at(26, 9), at(26, 10), mine: speaker);
    expect(Push.openedEvent.value!.find([e]), e);
    expect(const ProgramRef(70).find([e]), isNull);
  });

  test('nothing stays, or arrives late, after sign-out', () async {
    program.events = [event(1, at(26, 9), at(26, 10))];
    final late = Agenda.refresh();
    Agenda.clear();
    await late;
    expect(Agenda.items(), isEmpty);
    expect(Agenda.failed.value, isEmpty);
  });

  group('screen', () {
    late DateTime now;
    setUp(() => now = at(10, 9));

    Future<AppLocalizations> pump(
      WidgetTester tester,
      Widget home, {
      Locale? locale,
      double width = 390,
    }) async {
      AppLocale.notifier.value = locale ?? AppLocale.ar;
      Session.roles = const [Session.guestRole];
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
          home: home,
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      return AppLocalizations.of(tester.element(find.byType(Scaffold).last));
    }

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
    }

    Future<void> tapDay(WidgetTester tester, int day) async {
      await tester.tap(find.byKey(ValueKey('day-2027-1-$day')));
      await settle(tester);
    }

    Future<void> leave(WidgetTester tester) async {
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    }

    testWidgets('opens on the first day; a tap shows another', (tester) async {
      program.events = [
        event(1, at(26, 9), at(26, 11), mine: speaker),
        event(2, at(27, 9), at(27, 11), venue: '', mine: speaker),
      ];
      final l = await pump(tester, ProgramScreen(now: () => now));
      expect(find.text('جلسة 1'), findsOneWidget);
      expect(find.text('جلسة 2'), findsNothing);
      await tapDay(tester, 27);
      expect(find.text('جلسة 1'), findsNothing);
      expect(find.text('جلسة 2'), findsOneWidget);
      expect(find.text(l.calPlaceLater), findsOneWidget);
      await leave(tester);
    });

    testWidgets('an empty day leads to the nearest one', (tester) async {
      program.events = [event(1, at(26, 9), at(26, 11), mine: speaker)];
      final l = await pump(tester, ProgramScreen(now: () => now));
      await tapDay(tester, 20);
      expect(find.text(l.calNoneDay), findsOneWidget);
      await tester.tap(find.text(l.calNearest('الثلاثاء ٢٦ يناير')));
      await settle(tester);
      expect(find.text('جلسة 1'), findsOneWidget);
      await leave(tester);
    });

    testWidgets('marks only what is running', (tester) async {
      now = at(26, 8, 59);
      program.events = [
        event(1, at(26, 9), at(26, 11), mine: speaker),
        event(2, at(26, 11), at(26, 12), mine: speaker),
      ];
      final l = await pump(tester, ProgramScreen(now: () => now));
      expect(find.text(l.programNow), findsNothing);
      now = at(26, 9);
      await settle(tester);
      expect(find.text(l.programNow), findsOneWidget);
      now = at(26, 12);
      await settle(tester);
      expect(find.text(l.programNow), findsNothing);
      await leave(tester);
    });

    testWidgets('the calendar has it all; the program only its own', (
      tester,
    ) async {
      program.events = [
        event(1, at(26, 9), at(26, 11)),
        event(2, at(26, 11), at(26, 12), mine: speaker),
        event(3, at(26, 11, 30), at(26, 13), mine: speaker),
      ];
      hotel.stay = stay(26, 28);
      final l = await pump(tester, ProgramScreen(now: () => now));
      expect(find.text('جلسة 1'), findsOneWidget);
      expect(find.text('جلسة 2'), findsOneWidget);
      expect(find.text('الوصول إلى الفندق'), findsOneWidget);
      expect(find.text(l.calConflict), findsNWidgets(2));

      await tester.tap(find.text(l.navProgramFull));
      await settle(tester);
      expect(find.text('جلسة 1'), findsOneWidget);
      expect(find.text(l.calRoleSpeaker), findsNWidgets(2));
      expect(find.text('الوصول إلى الفندق'), findsNothing);
      expect(find.text(l.calConflict), findsNothing);
      await leave(tester);
    });

    testWidgets('filters the day, and stays on it', (tester) async {
      program.events = [
        event(1, at(26, 9), at(26, 11)),
        event(2, at(27, 11), at(27, 12), mine: speaker),
      ];
      cars.list = [car(1, CarRequestStatus.approved)];
      final l = await pump(tester, ProgramScreen(now: () => now));
      Future<void> filter(AgendaFilter f) async {
        await tester.tap(find.byKey(ValueKey('filter-${f.name}')));
        await settle(tester);
      }

      await filter(AgendaFilter.transport);
      expect(find.text('جلسة 1'), findsNothing);
      expect(find.text('سيارة إلى المتحف 1'), findsOneWidget);
      await filter(AgendaFilter.program);
      expect(find.text('جلسة 1'), findsOneWidget);
      expect(find.text('سيارة إلى المتحف 1'), findsNothing);
      // Nothing of the guest's here: the way to where there is.
      await filter(AgendaFilter.mine);
      expect(find.text('الثلاثاء ٢٦ يناير'), findsOneWidget);
      expect(find.text(l.calNoneMine), findsOneWidget);
      await tester.tap(find.text(l.calNearest('الأربعاء ٢٧ يناير')));
      await settle(tester);
      expect(find.text('جلسة 2'), findsOneWidget);
      await leave(tester);
    });

    testWidgets('above it: the hotel, the officer and the next car', (
      tester,
    ) async {
      Finder cell(String id) => find.byKey(ValueKey('context-$id'));
      cars.list = [car(1, CarRequestStatus.underReview)];
      await pump(tester, ProgramScreen(now: () => now));
      for (final id in ['hotel', 'officer', 'car']) {
        expect(cell(id), findsNothing);
      }
      hotel.stay = stay(25, 28);
      travel.officers = const [
        ReceptionOfficer(id: 1, name: 'القائد', accompanying: true),
        ReceptionOfficer(id: 2, name: 'المستقبِل'),
      ];
      cars.list = [
        car(1, CarRequestStatus.approved, end: const DayTime(21, 0)),
      ];
      await Agenda.refresh();
      await settle(tester);
      expect(cell('hotel'), findsOneWidget);
      expect(find.text('المستقبِل'), findsOneWidget);
      expect(find.text('القائد'), findsNothing);
      expect(find.text('٢٦ يناير · ٨:٠٠ م'), findsOneWidget);
      // Once the ride is over there is no next one.
      now = at(26, 21);
      await settle(tester);
      expect(cell('car'), findsNothing);
      await leave(tester);
    });

    testWidgets('shows the seat of that event only', (tester) async {
      program.events = [event(1, at(26, 9), at(26, 11))];
      own.calendar = const GuestCalendar(
        seats: {2: MySeat(eventId: 2, row: '9', seat: '9')},
      );
      final l = await pump(
        tester,
        ProgramEventScreen(const ProgramRef(1), now: () => now),
      );
      expect(find.text(l.calYourSeat), findsNothing);
      own.calendar = const GuestCalendar(
        seats: {1: MySeat(eventId: 1, row: '3', seat: '12')},
      );
      await Agenda.refresh();
      await settle(tester);
      expect(find.text('الصف ٣ · مقعد ١٢'), findsOneWidget);
      // A seat that cannot load does not take the event with it.
      own.fails = true;
      await Agenda.refresh();
      await settle(tester);
      expect(find.text('جلسة 1'), findsOneWidget);
      Agenda.clear();
      expect(GuestCalendarService.current.value, isNull);
      await leave(tester);
    });

    testWidgets(
      'the program opens on the day it is, and leads to the calendar',
      (tester) async {
        now = at(27, 9, 45);
        program.events = [
          event(1, at(26, 9), at(26, 11)),
          event(2, at(27, 9, 30), at(27, 11), mine: speaker),
          event(3, at(28, 9), at(28, 11)),
        ];
        final l = await pump(
          tester,
          ProgramScreen(mine: false, now: () => now),
        );
        // The guest's own comes first, on the right in Arabic.
        expect(
          tester.getCenter(find.text(l.calMine)).dx,
          greaterThan(tester.getCenter(find.text(l.navProgramFull)).dx),
        );
        expect(find.text('جلسة 2'), findsOneWidget);
        expect(find.text(l.programNow), findsOneWidget);
        // The day leaves the program: another shows.
        await tester.tap(find.byKey(const ValueKey('tab-2027-1-28')));
        await settle(tester);
        expect(find.text('جلسة 3'), findsOneWidget);
        program.events = program.events.take(2).toList();
        await Agenda.refresh();
        await settle(tester);
        expect(find.text('جلسة 2'), findsOneWidget);
        await tester.tap(find.text(l.calMine));
        await settle(tester);
        expect(find.byKey(const ValueKey('calendar')), findsOneWidget);
        expect(find.byKey(const ValueKey('program')), findsNothing);

        // Each side stays on its own day.
        await tapDay(tester, 25);
        expect(find.text(l.calNoneDay), findsOneWidget);
        await tester.tap(find.text(l.navProgramFull).first);
        await settle(tester);
        expect(find.text('جلسة 2'), findsOneWidget);
        await tester.tap(find.text(l.calMine));
        await settle(tester);
        expect(find.text(l.calNoneDay), findsOneWidget);
        await leave(tester);
      },
    );

    testWidgets('the program says when it is not out, or cannot load', (
      tester,
    ) async {
      travel.fails = true;
      final l = await pump(tester, ProgramScreen(mine: false, now: () => now));
      expect(find.text(l.calNoProgram), findsOneWidget);
      Agenda.clear();
      program.fails = true;
      await Agenda.refresh();
      await settle(tester);
      expect(find.text(l.progLoadFailed), findsOneWidget);
      program
        ..fails = false
        ..events = [event(1, at(26, 9), at(26, 11))];
      await tester.tap(find.text(l.myReqRetry));
      await settle(tester);
      expect(find.text('جلسة 1'), findsOneWidget);
      // The trip is not the program's to report.
      expect(find.textContaining(l.calSourceTrip), findsNothing);
      await leave(tester);
    });

    testWidgets('a private appointment is on the calendar only, and opens', (
      tester,
    ) async {
      program.events = [event(2, at(26, 9), at(26, 11))];
      own.calendar = GuestCalendar(
        appointments: [meeting(about: 'يرجى الحضور قبل الموعد')],
      );
      final l = await pump(tester, ProgramScreen(now: () => now));
      expect(find.text('لقاء مع رئيس اللجنة'), findsOneWidget);
      expect(find.text(l.calPrivate), findsOneWidget);
      await tester.tap(find.text('لقاء مع رئيس اللجنة'));
      await settle(tester);
      expect(find.text('٦:٠٠ م – ٦:٣٠ م'), findsOneWidget);
      expect(find.text('يرجى الحضور قبل الموعد'), findsOneWidget);
      // Staff take it off while it is open.
      own.calendar = const GuestCalendar();
      await Agenda.refresh();
      await settle(tester);
      expect(find.text(l.calGone), findsOneWidget);
      await tester.tap(find.text(l.calBack));
      await settle(tester);

      await tester.tap(find.text(l.navProgramFull));
      await settle(tester);
      expect(find.byKey(const ValueKey('tab-2027-1-25')), findsNothing);
      expect(find.text('جلسة 2'), findsOneWidget);
      await leave(tester);
    });

    testWidgets('says where the guest is, in words for the guest', (
      tester,
    ) async {
      final l = await pump(tester, ProgramScreen(now: () => now));
      final status = find.byKey(const ValueKey('context-status'));
      expect(status, findsNothing);
      own.calendar = const GuestCalendar(
        status: GuestStatus(code: 'CheckedIn', name: 'تم التسكين'),
      );
      await Agenda.refresh();
      await settle(tester);
      expect(find.text(l.calStatusHotel), findsOneWidget);
      own.calendar = const GuestCalendar(
        status: GuestStatus(code: 'Later', name: 'حالة جديدة'),
      );
      await Agenda.refresh();
      await settle(tester);
      expect(find.text('حالة جديدة'), findsOneWidget);
      await leave(tester);
    });

    testWidgets('counts the nights between check-in and check-out', (
      tester,
    ) async {
      hotel.stay = stay(24, 27);
      final l = await pump(tester, ProgramScreen(now: () => now));
      String night(int n) =>
          l.calNight('فندق الماسة', localDigits(n), localDigits(3));
      expect(find.text(night(1)), findsOneWidget);
      await tapDay(tester, 26);
      expect(find.text(night(3)), findsOneWidget);
      await tapDay(tester, 27);
      expect(find.textContaining('الليلة'), findsNothing);
      await leave(tester);
    });

    testWidgets('a part that fails leaves the rest, and retries alone', (
      tester,
    ) async {
      program.events = [event(1, at(26, 9), at(26, 11), mine: speaker)];
      travel.fails = true;
      final l = await pump(tester, ProgramScreen(now: () => now));
      expect(find.text('جلسة 1'), findsOneWidget);
      expect(find.text(l.calLoadFailed(l.calSourceTrip)), findsOneWidget);
      // The day may only look empty.
      await tapDay(tester, 25);
      expect(find.text(l.calNoneDay), findsNothing);

      final before = program.loads;
      travel
        ..fails = false
        ..travel = GuestTravel(arrival: overnight);
      await tester.tap(find.text(l.myReqRetry));
      await settle(tester);
      expect(program.loads, before);
      expect(find.text(l.calLoadFailed(l.calSourceTrip)), findsNothing);
      expect(find.text('الوصول إلى القاهرة'), findsOneWidget);
      await leave(tester);
    });

    testWidgets('keeps what it had when the network goes', (tester) async {
      program.events = [event(1, at(26, 9), at(26, 11), mine: speaker)];
      final l = await pump(tester, ProgramScreen(now: () => now));
      program.fails = true;
      await Agenda.refresh();
      await settle(tester);
      expect(find.text('جلسة 1'), findsOneWidget);
      expect(find.textContaining(l.calUpdatedAt('').trim()), findsOneWidget);
      await leave(tester);
    });

    testWidgets('folds to a week, and unfolds', (tester) async {
      program.events = [
        for (var i = 0; i < 9; i++)
          event(i, at(26, 8 + i), at(26, 9 + i), mine: speaker),
      ];
      final l = await pump(tester, ProgramScreen(now: () => now));
      expect(find.bySemanticsLabel(l.calNextMonth), findsOneWidget);
      final scroll = find.byKey(const ValueKey('calendar'));
      await tester.drag(scroll, const Offset(0, -150));
      await settle(tester);
      final position = tester
          .state<ScrollableState>(
            find
                .descendant(of: scroll, matching: find.byType(Scrollable))
                .first,
          )
          .position;
      // Never half folded.
      // January 2027 takes six weeks from a Saturday.
      expect(position.pixels, 5 * MonthGrid.rowHeight);
      expect(find.bySemanticsLabel(l.calPrevWeek), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(l.calPrevWeek));
      await settle(tester);
      expect(find.text('الثلاثاء ١٩ يناير'), findsOneWidget);
      await leave(tester);
    });

    testWidgets('stops at the months with something in them', (tester) async {
      now = DateTime(2026, 12, 25, 9);
      program.events = [event(1, at(26, 9), at(26, 11), mine: speaker)];
      final l = await pump(tester, ProgramScreen(now: () => now));
      expect(find.text('يناير ٢٠٢٧'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(l.calNextMonth));
      await settle(tester);
      expect(find.text('يناير ٢٠٢٧'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(l.calPrevMonth));
      await settle(tester);
      expect(find.text('ديسمبر ٢٠٢٦'), findsOneWidget);
      expect(find.text('الجمعة ٢٥ ديسمبر'), findsOneWidget);
      await leave(tester);
    });

    testWidgets('an event that is taken off says so while open', (
      tester,
    ) async {
      program.events = [
        event(
          1,
          at(26, 9),
          at(26, 11),
          mine: speaker,
          people: const [
            ProgramPart(id: 9, role: ProgramRole.chair, name: 'رئيس'),
          ],
        ),
      ];
      final l = await pump(
        tester,
        ProgramEventScreen(const ProgramRef(1), now: () => now),
      );
      expect(find.text('بحثي'), findsOneWidget);
      expect(find.text('رئيس'), findsOneWidget);
      program.events = [];
      await Agenda.refresh();
      await settle(tester);
      expect(find.text(l.calGone), findsOneWidget);
      await leave(tester);
    });

    testWidgets('an event that cannot load is not called gone', (tester) async {
      program.fails = true;
      final l = await pump(
        tester,
        ProgramEventScreen(const ProgramRef(1), now: () => now),
      );
      expect(find.text(l.calGone), findsNothing);
      expect(find.text(l.calEventFailed), findsOneWidget);
      program
        ..fails = false
        ..events = [event(1, at(26, 9), at(26, 11), mine: speaker)];
      await tester.tap(find.text(l.myReqRetry));
      await settle(tester);
      expect(find.text('جلسة 1'), findsOneWidget);
      await leave(tester);
    });

    testWidgets('fits a small phone in both languages', (tester) async {
      program.events = [
        event(
          1,
          at(26, 9),
          at(27, 1),
          title: 'جلسة علمية طويلة العنوان جدًا عن إسهامات المخترعين ' * 2,
          type: ProgramType.visit,
          departure: at(26, 8, 30),
          mine: speaker,
        ),
        event(2, at(26, 10), at(26, 12), mine: speaker),
      ];
      travel.travel = GuestTravel(arrival: overnight);
      hotel.stay = stay(24, 27);
      cars.list = [car(1, CarRequestStatus.approved)];
      travel.officers = const [
        ReceptionOfficer(id: 1, name: 'اسم طويل جدًا لمسؤول الاستقبال'),
      ];
      own.calendar = GuestCalendar(
        appointments: [meeting(place: 'مكان طويل الاسم جدًا ' * 4, about: 'x')],
        seats: const {1: MySeat(eventId: 1, row: '3', seat: '12')},
        status: GuestStatus(code: 'New', name: 'حالة طويلة جدًا ' * 6),
      );
      now = at(26, 10, 30);
      for (final locale in [AppLocale.ar, AppLocale.en]) {
        for (final page in [
          ProgramScreen(key: ValueKey((locale, true)), now: () => now),
          ProgramScreen(key: ValueKey(locale), mine: false, now: () => now),
          ProgramEventScreen(
            key: ValueKey(locale),
            const ProgramRef(1),
            now: () => now,
          ),
          AppointmentScreen(key: ValueKey(locale), 9, now: () => now),
        ]) {
          await pump(tester, page, locale: locale, width: 330);
          expect(tester.takeException(), isNull, reason: '$locale $page');
        }
      }
      await leave(tester);
    });
  });
}
