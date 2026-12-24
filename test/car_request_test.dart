import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/api/car_requests.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/app/theme.dart';
import 'package:vip_app/screens/car_request_screen.dart';

/// Mini-SRS FR-TRN-11 and BR-TRN-14: the car request form fields and checks.
void main() {
  // Tuesday 26 January 2027, 10:30, Cairo time.
  final now = DateTime(2027, 1, 26, 10, 30);
  const link = 'https://maps.app.goo.gl/AbC123';
  CarRequestDraft valid({
    DateTime? date,
    DayTime start = const DayTime(12, 0),
    DayTime? end,
  }) => CarRequestDraft(
    destination: 'فندق الماسة',
    mapsLink: link,
    date: date,
    start: start,
    end: end,
  );

  group('validation', () {
    test('a full request is valid', () {
      expect(
        validateCarRequest(
          valid(date: DateTime(2027, 1, 27), end: const DayTime(13, 0)),
          now,
        ),
        isEmpty,
      );
    });

    test('the map link, date, end time and notes are optional', () {
      expect(validateCarRequest(valid(), now), isEmpty);
      const noLink = CarRequestDraft(
        destination: 'فندق الماسة',
        start: DayTime(12, 0),
      );
      expect(validateCarRequest(noLink, now), isEmpty);
    });

    test('an empty form names every required field', () {
      expect(validateCarRequest(const CarRequestDraft(), now), {
        CarRequestField.destination: CarRequestError.destinationRequired,
        CarRequestField.start: CarRequestError.startRequired,
      });
    });

    test('a blank destination counts as empty', () {
      final d = CarRequestDraft(
        destination: '   ',
        mapsLink: link,
        start: const DayTime(12, 0),
      );
      expect(
        validateCarRequest(d, now)[CarRequestField.destination],
        CarRequestError.destinationRequired,
      );
    });

    test('the date is not in the past', () {
      expect(validateCarRequest(valid(date: DateTime(2027, 1, 25)), now), {
        CarRequestField.date: CarRequestError.dateInPast,
      });
    });

    test('a start time that has passed today is refused', () {
      expect(validateCarRequest(valid(start: const DayTime(10, 0)), now), {
        CarRequestField.start: CarRequestError.startInPast,
      });
    });

    test('the same early time is fine on a later day', () {
      expect(
        validateCarRequest(
          valid(date: DateTime(2027, 1, 27), start: const DayTime(8, 0)),
          now,
        ),
        isEmpty,
      );
    });

    test('the end time is after the start time', () {
      for (final end in [const DayTime(12, 0), const DayTime(11, 0)]) {
        expect(validateCarRequest(valid(end: end), now), {
          CarRequestField.end: CarRequestError.endNotAfterStart,
        });
      }
    });

    test('the link must be a Google Maps link', () {
      final d = CarRequestDraft(
        destination: 'x',
        mapsLink: 'https://example.com/place',
        start: const DayTime(12, 0),
      );
      expect(validateCarRequest(d, now), {
        CarRequestField.mapsLink: CarRequestError.mapsLinkInvalid,
      });
    });
  });

  group('Google Maps links', () {
    test('accepts the forms Google Maps shares', () {
      for (final l in [
        'https://maps.app.goo.gl/AbC123',
        'https://www.google.com/maps/place/Cairo',
        'https://maps.google.com/?q=30.04,31.23',
        'https://goo.gl/maps/xyz',
        '  https://maps.app.goo.gl/AbC123  ',
      ]) {
        expect(isGoogleMapsLink(l), isTrue, reason: l);
      }
    });

    test('refuses other links and plain text', () {
      for (final l in [
        'maps.app.goo.gl/AbC123',
        'https://maps.app.goo.gl/',
        'https://www.google.com/search?q=cairo',
        'https://goo.gl/other',
        'https://google.com.evil.example/maps',
        // The server refuses these, so the form does too.
        'https://google.com.eg/maps?q=30.04,31.23',
        'https://maps.google.eg/?q=30.04,31.23',
        'https://g.co/kgs/abc',
        'https://example.com/maps',
        'ftp://maps.google.com',
        'فندق الماسة',
      ]) {
        expect(isGoogleMapsLink(l), isFalse, reason: l);
      }
    });
  });

  group('form', () {
    late _FakeService service;

    setUp(() {
      service = _FakeService();
      CarRequestService.instance = service;
      AppTheme.notifier.value = ThemeMode.dark;
    });

    tearDown(() => CarRequestService.instance = DemoCarRequestService());

    Future<AppLocalizations> pump(WidgetTester tester) async {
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
          home: CarRequestScreen(now: () => now),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      return AppLocalizations.of(tester.element(find.byType(CarRequestScreen)));
    }

    Future<void> send(WidgetTester tester, AppLocalizations l) async {
      final button = find.text(l.carReqConfirm);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('shows the SRS fields and no old demo choices', (tester) async {
      final l = await pump(tester);
      for (final label in [
        l.carReqDestination,
        l.carReqMapsLink,
        l.carReqDate,
        l.carReqStart,
        l.carReqEnd,
        l.carReqNotesLabel,
      ]) {
        expect(find.textContaining(label), findsWidgets, reason: label);
      }
      expect(find.text(l.carReqDateToday), findsOneWidget);
    });

    testWidgets('an empty form shows the errors and sends nothing', (
      tester,
    ) async {
      final l = await pump(tester);
      expect(find.text(l.carReqErrDestination), findsNothing);

      await send(tester, l);

      expect(find.text(l.carReqErrDestination), findsOneWidget);
      expect(find.text(l.carReqErrStartRequired), findsOneWidget);
      expect(service.sent, isEmpty);
    });

    testWidgets('the keyboard stays closed after picking the date', (
      tester,
    ) async {
      final l = await pump(tester);
      await tester.enterText(find.byKey(const Key('carReqDestination')), 'x');
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);

      await tester.tap(find.text(l.carReqDateToday));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
      Navigator.of(tester.element(find.byType(DatePickerDialog))).pop();
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('errors clear as the guest fixes the fields', (tester) async {
      final l = await pump(tester);
      await send(tester, l);

      await tester.enterText(
        find.byKey(const Key('carReqDestination')),
        'فندق الماسة',
      );
      await tester.enterText(find.byKey(const Key('carReqMapsLink')), 'abc');
      await tester.pump();
      expect(find.text(l.carReqErrDestination), findsNothing);
      expect(find.text(l.carReqErrMapsInvalid), findsOneWidget);

      await tester.enterText(find.byKey(const Key('carReqMapsLink')), link);
      await tester.pump();
      expect(find.text(l.carReqErrMapsInvalid), findsNothing);
      // Left empty it is fine too.
      await tester.enterText(find.byKey(const Key('carReqMapsLink')), 'abc');
      await tester.pump();
      await tester.enterText(find.byKey(const Key('carReqMapsLink')), '');
      await tester.pump();
      expect(find.text(l.carReqErrMapsInvalid), findsNothing);
      // Still no start time, so still nothing sent.
      await send(tester, l);
      expect(find.text(l.carReqErrStartRequired), findsOneWidget);
      expect(service.sent, isEmpty);
    });
  });
}

class _FakeService implements CarRequestService {
  final sent = <CarRequestDraft>[];

  @override
  Future<CarRequest> submit(CarRequestDraft draft) async {
    sent.add(draft);
    return CarRequest(
      number: '1',
      destination: draft.destination,
      mapsLink: draft.mapsLink,
      day: DateTime(2027, 1, 26),
      start: draft.start!,
      createdAt: DateTime(2027, 1, 26),
    );
  }

  @override
  Future<List<CarRequest>> myRequests() async => const [];

  @override
  Future<CarRequest> cancel(CarRequest request) => throw UnimplementedError();
}
