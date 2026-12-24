import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/app/gears.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/app/schedule.dart';
import 'package:vip_app/app/widgets.dart';
import 'package:vip_app/screens/home_screen.dart';
import 'package:vip_app/screens/program_screen.dart';

void main() {
  DateTime day1(int h, [int m = 0, int s = 0]) =>
      DateTime(2027, 1, 26, h, m, s);
  DateTime day2(int h, [int m = 0]) => DateTime(2027, 1, 27, h, m);

  group('schedule', () {
    test('events are in order and do not overlap', () {
      const all = ConferenceEvent.values;
      for (var i = 1; i < all.length; i++) {
        expect(all[i].start.isBefore(all[i - 1].end), isFalse);
      }
    });

    test('Home features the next event, and a new one for half an hour', () {
      ConferenceEvent? at(DateTime t) => ConferenceEvent.featuredAt(t);
      expect(at(DateTime(2026, 12, 24)), ConferenceEvent.opening);
      expect(at(day1(9, 29)), ConferenceEvent.opening);
      expect(at(day1(9, 30)), ConferenceEvent.session1);
      // Lunch is not featured.
      expect(at(day1(13)), ConferenceEvent.workshop);
      expect(at(day1(23)), ConferenceEvent.session3);
      expect(at(day2(16, 59)), ConferenceEvent.honoring);
      expect(at(day2(17)), isNull);
    });

    test('the rail moves from stop to stop', () {
      final stops = ConferenceEvent.onDay(0, breaks: false);
      expect(dayProgress(stops, day1(8)), 0);
      expect(dayProgress(stops, day1(10)), 0.5);
      expect(dayProgress(stops, day1(11)), 1);
      expect(dayProgress(stops, day1(20)), 3);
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

    tearDown(() {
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
      expect(find.text(l.programScientificSession1), findsOneWidget);
      await leave(tester);
    });

    testWidgets('no stop on the rail blinks when the day starts', (
      tester,
    ) async {
      now = day1(8, 59);
      final l = await pump(tester, HomeScreen(now: () => now));
      final stop = find.byKey(const ValueKey(ConferenceEvent.bookFair));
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

    testWidgets('says goodbye after the conference', (tester) async {
      now = day2(18);
      final l = await pump(tester, HomeScreen(now: () => now));
      expect(find.text(l.homeConferenceOver), findsOneWidget);
      expect(find.text(l.homeOverTitle), findsOneWidget);
      await leave(tester);
    });

    testWidgets('the program marks only what is running', (tester) async {
      now = DateTime(2026, 12, 24);
      final l = await pump(tester, ProgramScreen(now: () => now));
      expect(find.text(l.programNow), findsNothing);
      await tick(tester, day1(9, 5));
      expect(find.text(l.programNow), findsOneWidget);
      await tick(tester, day1(11, 5));
      expect(find.text(l.programNow), findsNothing);
      await leave(tester);
    });

    testWidgets('the program opens on the second day during it', (
      tester,
    ) async {
      now = day2(9, 45);
      final l = await pump(tester, ProgramScreen(now: () => now));
      expect(find.text(l.programScientificSession3), findsOneWidget);
      expect(find.text(l.programNow), findsOneWidget);
      await leave(tester);
    });
  });
}
