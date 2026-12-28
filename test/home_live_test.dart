import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/api/guest_calendar.dart';
import 'package:vip_app/api/program.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/api/stay.dart';
import 'package:vip_app/api/travel.dart';
import 'package:vip_app/app/agenda.dart';
import 'package:vip_app/app/gears.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/app/schedule.dart';
import 'package:vip_app/app/widgets.dart';
import 'package:vip_app/screens/home_screen.dart';

void main() {
  DateTime day1(int h, [int m = 0, int s = 0]) =>
      DateTime(2027, 1, 26, h, m, s);
  DateTime day2(int h, [int m = 0]) => DateTime(2027, 1, 27, h, m);

  ProgramEvent event(
    int id,
    DateTime start,
    DateTime end, {
    String? title,
    ProgramType type = ProgramType.scientific,
    String venue = 'القاعة الرئيسية',
    ProgramRole? role,
  }) => ProgramEvent(
    id: id,
    title: title ?? 'جلسة $id',
    type: type,
    start: start,
    end: end,
    venue: venue,
    mine: role == null ? null : ProgramPart(id: id, role: role),
  );
  final program = [
    event(1, day1(9), day1(11), type: ProgramType.opening),
    event(2, day1(11), day1(12, 30), role: ProgramRole.speaker),
    event(
      3,
      day1(16, 30),
      day1(18),
      type: ProgramType.bookFair,
      role: ProgramRole.participant,
      venue: '',
    ),
    event(4, day2(9, 30), day2(11, 30)),
    event(5, day2(15, 30), day2(17), type: ProgramType.closing),
  ];

  /// Everything has answered, with no trip and no stay.
  void load(List<ProgramEvent> events) {
    ProgramService.current.value = events;
    TravelService.current.value = const GuestTrip();
    StayService.current.value = const StayAnswer(null);
    GuestCalendarService.current.value = const GuestCalendar();
  }

  group('schedule', () {
    test('Home features the next event, and a new one for half an hour', () {
      int? at(DateTime t) => featuredEvent(program, t)?.id;
      expect(at(DateTime(2026, 12, 24)), 1);
      expect(at(day1(9, 29)), 1);
      expect(at(day1(9, 30)), 2);
      expect(at(day1(23)), 4);
      // The last one stays to its end.
      expect(at(day2(16, 59)), 5);
      expect(at(day2(17)), isNull);
      expect(featuredEvent(const [], day1(9)), isNull);
    });

    test('of two that start together the guest\'s own comes first', () {
      final two = [
        event(1, day1(9), day1(10)),
        event(2, day1(9), day1(10), role: ProgramRole.chair),
        event(3, day1(10), day1(11), role: ProgramRole.chair),
      ];
      expect(featuredEvent(two, day1(8))?.id, 2);
      // One shorter than half an hour goes when it ends.
      final short = [
        event(1, day1(9), day1(9, 10)),
        event(2, day1(10), day1(11)),
      ];
      expect(featuredEvent(short, day1(9, 10))?.id, 2);
    });

    test('the rail moves from stop to stop', () {
      final stops = [day1(9), day1(11), day1(13, 30), day1(16, 30)];
      expect(dayProgress(stops, day1(8)), 0);
      expect(dayProgress(stops, day1(10)), 0.5);
      expect(dayProgress(stops, day1(11)), 1);
      expect(dayProgress(stops, day1(20)), 3);
      expect(dayProgress([day1(9)], day1(20)), 0);
      expect(dayProgress([day1(9), day1(9)], day1(9, 1)), 1);
    });

    test('a full day shows the four around the next one', () {
      final items = agendaItems(
        program: [
          for (var i = 0; i < 7; i++)
            event(i, day1(9 + i), day1(10 + i), role: ProgramRole.participant),
        ],
      );
      List<int> at(DateTime t) => [
        for (final i in railStops(items, t)) i.event!.id,
      ];
      expect(at(day1(8)), [0, 1, 2, 3]);
      expect(at(day1(12, 30)), [3, 4, 5, 6]);
      expect(at(day1(23)), [3, 4, 5, 6]);
    });
  });

  test('the countdown uses the largest unit left', () {
    final d = HomeCountdown.of(
      const Duration(days: 32, hours: 10, minutes: 4, seconds: 9),
    );
    expect((d.unit, d.value, d.rest, d.ring), ('d', 32, '10:04:09', 1.0));
    final h = HomeCountdown.of(const Duration(hours: 6, minutes: 5));
    expect((h.unit, h.value, h.rest), ('h', 6, '05:00'));
    final m = HomeCountdown.of(const Duration(minutes: 45));
    expect((m.unit, m.value, m.rest, m.ring), ('m', 45, ':00', 0.75));
    final s = HomeCountdown.of(const Duration(seconds: 15));
    expect((s.unit, s.value, s.rest, s.ring), ('s', 15, '', 0.25));
  });

  test('a gap of the driven gear meets each tooth of the other', () {
    final a = Gear(24);
    final b = Gear(12);
    const direction = 0.7;
    // A tooth of [a] points straight at [b].
    const turn = direction;
    final pitch = 2 * math.pi / b.teeth;
    final facing = (direction + math.pi - a.turnOf(b, direction, turn)) / pitch;
    expect((facing - facing.floor()), closeTo(0.5, 1e-9));
  });

  group('screens', () {
    late DateTime now;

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

    setUp(() => load(program));

    tearDown(() {
      Agenda.clear();
      Session.clear();
      AppLocale.notifier.value = AppLocale.ar;
    });

    Future<AppLocalizations> pump(
      WidgetTester tester,
      Widget home, {
      Locale? locale,
      double width = 390,
    }) async {
      AppLocale.notifier.value = locale ?? AppLocale.ar;
      Session.roles = const [Session.vipRole];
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
          home: Scaffold(body: home),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 1));
      return AppLocalizations.of(tester.element(find.byType(Scaffold).last));
    }

    Future<void> tick(WidgetTester tester, DateTime to) async {
      now = to;
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 600));
    }

    Future<void> leave(WidgetTester tester) async {
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    }

    testWidgets('counts down, says now, then moves on', (tester) async {
      now = day1(8, 15);
      final l = await pump(tester, HomeScreen(now: () => now));
      expect(find.text('٤٥'), findsOneWidget);
      expect(find.text(l.homeNextEvent), findsOneWidget);

      await tick(tester, day1(8, 59, 53));
      expect(find.text('٧'), findsOneWidget);
      expect(find.text('ثوانٍ'), findsOneWidget);

      await tick(tester, day1(9));
      expect(find.text(l.homeNow), findsOneWidget);
      expect(find.text(l.programNow), findsOneWidget);

      await tick(tester, day1(9, 30));
      expect(find.text(l.homeNow), findsNothing);
      expect(find.text('جلسة 2'), findsOneWidget);
      await leave(tester);
    });

    testWidgets('welcomes a guest who arrived before the first day', (
      tester,
    ) async {
      now = day1(8).subtract(const Duration(days: 2));
      final l = await pump(tester, HomeScreen(now: () => now));
      expect(find.text(l.homeWelcomeSoon), findsOneWidget);
      GuestCalendarService.current.value = const GuestCalendar(
        status: GuestStatus(code: 'ArrivedAtAirport'),
      );
      await tester.pump();
      expect(find.text(l.homeWelcomeSoon), findsNothing);
      expect(find.text(l.arrivalWelcome), findsOneWidget);
      await tick(tester, day1(8));
      expect(find.text(l.homeWelcome), findsOneWidget);
      await leave(tester);
    });

    testWidgets('no stop on the rail blinks when the day starts', (
      tester,
    ) async {
      now = day1(8, 59);
      final l = await pump(tester, HomeScreen(now: () => now));
      final stop = find.byKey(const ValueKey('event-3'));
      final before = tester.state(
        find.descendant(of: stop, matching: find.byType(FadeSlideIn)),
      );
      await tick(tester, day1(9, 30));
      expect(
        tester.state(
          find.descendant(of: stop, matching: find.byType(FadeSlideIn)),
        ),
        same(before),
      );
      expect(find.text(l.homeRailBookFair), findsOneWidget);
      await leave(tester);
    });

    testWidgets('fits a small phone in both languages at every stage', (
      tester,
    ) async {
      load([
        event(
          9,
          day1(8),
          day1(8, 30),
          title: 'جلسة علمية طويلة العنوان عن إسهامات المخترعين في الحضارة',
          role: ProgramRole.chair,
        ),
        ...program,
      ]);
      for (final locale in [AppLocale.ar, AppLocale.en]) {
        for (final t in [
          DateTime(2026, 12, 24, 10),
          day1(9, 10),
          day1(23),
          day2(13, 20),
          day2(20),
        ]) {
          now = t;
          await pump(
            tester,
            HomeScreen(key: ValueKey((locale, t)), now: () => now),
            locale: locale,
            width: 340,
          );
          expect(tester.takeException(), isNull, reason: '$locale $t');
        }
      }
      await leave(tester);
    });

    testWidgets('your day has only the guest\'s own', (tester) async {
      now = day1(8);
      final l = await pump(tester, HomeScreen(now: () => now));
      expect(find.text(l.homeRailYourTalk), findsOneWidget);
      expect(find.text(l.homeRailOpening), findsNothing);
      expect(find.text(l.calCount(2, localDigits(2))), findsOneWidget);
      // The day after has nothing: the nearest one with something.
      await tick(tester, day2(8));
      expect(find.text(l.homeRailYourTalk), findsOneWidget);
      await leave(tester);
    });

    testWidgets('says so with no program, no plans, or no network', (
      tester,
    ) async {
      now = day1(0).subtract(const Duration(days: 5));
      load(const []);
      final l = await pump(tester, HomeScreen(now: () => now));
      expect(find.text(l.calNoProgram), findsOneWidget);
      expect(find.text(l.homeNoPlans), findsOneWidget);
      expect(find.text('٥'), findsOneWidget);

      Agenda.clear();
      Agenda.failed.value = {
        AgendaSource.program,
        AgendaSource.trip,
        AgendaSource.stay,
        AgendaSource.appointments,
      };
      await tick(tester, now);
      expect(find.text(l.progLoadFailed), findsOneWidget);
      expect(find.text(l.homePlansFailed), findsOneWidget);

      load(program);
      Agenda.failed.value = const {};
      await tick(tester, now);
      expect(find.text('جلسة 1'), findsOneWidget);
      await leave(tester);
    });

    testWidgets('says goodbye after the conference', (tester) async {
      now = day2(18);
      final l = await pump(tester, HomeScreen(now: () => now));
      expect(find.text(l.homeConferenceOver), findsOneWidget);
      expect(find.text(l.homeOverTitle), findsOneWidget);
      await leave(tester);
    });
  });
}
