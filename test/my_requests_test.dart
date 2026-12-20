import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/api/car_requests.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/app/theme.dart';
import 'package:vip_app/screens/my_requests_screen.dart';
import 'package:vip_app/screens/request_details_screen.dart';

/// Mini-SRS FR-TRN-12 (My Requests), FR-TRN-13 (details) and FR-TRN-14
/// (cancel before approval).
void main() {
  // Tuesday 26 January 2027, 10:30, Cairo time.
  final now = DateTime(2027, 1, 26, 10, 30);
  const draft = CarRequestDraft(
    destination: 'فندق الماسة',
    mapsLink: 'https://maps.app.goo.gl/AbC123',
    start: DayTime(12, 0),
  );

  group('demo service', () {
    late DemoCarRequestService service;

    setUp(() {
      service = DemoCarRequestService(
        delay: Duration.zero,
        samples: false,
        now: () => now,
      );
    });

    test('a sent request is pending and listed', () async {
      final r = await service.submit(draft);
      expect(r.status, CarRequestStatus.pending);
      expect(r.day, DateTime(2027, 1, 26));
      expect((await service.myRequests()).single.number, r.number);
    });

    test('lists the newest first', () async {
      var t = now;
      final s = DemoCarRequestService(
        delay: Duration.zero,
        samples: false,
        now: () => t = t.add(const Duration(minutes: 1)),
      );
      final first = await s.submit(draft);
      final second = await s.submit(draft);
      expect((await s.myRequests()).map((r) => r.number), [
        second.number,
        first.number,
      ]);
    });

    test('cancels before approval only', () async {
      final r = await service.submit(draft);
      final cancelled = await service.cancel(r);
      expect(cancelled.status, CarRequestStatus.cancelled);
      expect(cancelled.status.isFinal, isTrue);
      await expectLater(service.cancel(r), throwsStateError);
    });

    test('the samples cover approved, closed and rejected', () async {
      final s = DemoCarRequestService(delay: Duration.zero, now: () => now);
      final statuses = (await s.myRequests()).map((r) => r.status).toSet();
      expect(statuses, {
        CarRequestStatus.approved,
        CarRequestStatus.closed,
        CarRequestStatus.rejected,
      });
      final approved = (await s.myRequests()).firstWhere(
        (r) => r.number == '1040',
      );
      await expectLater(s.cancel(approved), throwsStateError);
    });
  });

  test('which statuses can be cancelled or are final', () {
    expect(CarRequestStatus.values.where((s) => s.canCancel), [
      CarRequestStatus.pending,
      CarRequestStatus.underReview,
    ]);
    expect(CarRequestStatus.values.where((s) => s.isFinal), [
      CarRequestStatus.rejected,
      CarRequestStatus.closed,
      CarRequestStatus.cancelled,
    ]);
  });

  group('screens', () {
    late DemoCarRequestService service;

    setUp(() {
      AppTheme.notifier.value = ThemeMode.dark;
      service = DemoCarRequestService(delay: Duration.zero, now: () => now);
      CarRequestService.instance = service;
    });

    tearDown(() => CarRequestService.instance = DemoCarRequestService());

    Future<AppLocalizations> pump(WidgetTester tester, Widget home) async {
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
          home: home,
        ),
      );
      await _settle(tester);
      return AppLocalizations.of(tester.element(find.byWidget(home)));
    }

    testWidgets('lists every request with its status, newest first', (
      tester,
    ) async {
      final l = await pump(tester, MyRequestsScreen(now: () => now));
      final numbers = ['1040', '1036', '1031']
          .map((n) => tester.getTopLeft(find.text(l.myReqActiveNo(_ar(n)))).dy)
          .toList();
      expect(numbers, orderedEquals([...numbers]..sort()));
      expect(find.text(l.reqStatusApproved), findsWidgets);
      expect(find.text(l.reqStatusClosed), findsWidgets);
      expect(find.text(l.reqStatusRejected), findsWidgets);
    });

    testWidgets('filters by status', (tester) async {
      final l = await pump(tester, MyRequestsScreen(now: () => now));
      await tester.ensureVisible(find.byKey(const ValueKey('filter-rejected')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('filter-rejected')));
      await _settle(tester);
      expect(find.text('خان الخليلي'), findsOneWidget);
      expect(find.text('معرض القاهرة الدولي للكتاب'), findsNothing);

      await tester.ensureVisible(find.byKey(const ValueKey('filter-pending')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('filter-pending')));
      await _settle(tester);
      expect(find.text(l.myReqEmptyFiltered), findsOneWidget);
    });

    testWidgets('says so when there are no requests', (tester) async {
      CarRequestService.instance = DemoCarRequestService(
        delay: Duration.zero,
        samples: false,
      );
      final l = await pump(tester, MyRequestsScreen(now: () => now));
      expect(find.text(l.myReqEmpty), findsOneWidget);
    });

    testWidgets('an approved request shows the car, driver and ETA', (
      tester,
    ) async {
      final r = ((await tester.runAsync(service.myRequests))!)
          .firstWhere((r) => r.status == CarRequestStatus.approved);
      final l = await pump(
        tester,
        RequestDetailsScreen(request: r, now: () => now),
      );
      expect(find.text(l.reqDetEta), findsOneWidget);
      expect(find.text(l.reqDetDriver), findsOneWidget);
      expect(find.text('سائق تجريبي'), findsOneWidget);
      expect(find.text(r.opsReply), findsOneWidget);
      expect(find.text(l.reqDetCancel), findsNothing);
    });

    testWidgets('a rejected request shows the reason and cannot change', (
      tester,
    ) async {
      final r = ((await tester.runAsync(service.myRequests))!)
          .firstWhere((r) => r.status == CarRequestStatus.rejected);
      final l = await pump(
        tester,
        RequestDetailsScreen(request: r, now: () => now),
      );
      expect(find.text(l.reqDetRejectReason), findsOneWidget);
      expect(find.text(r.rejectionReason), findsOneWidget);
      expect(find.text(l.reqDetFinal), findsOneWidget);
      expect(find.text(l.reqDetCancel), findsNothing);
      expect(find.text(l.reqDetEta), findsNothing);
    });

    testWidgets('a pending request can be cancelled after confirming', (
      tester,
    ) async {
      final r = (await tester.runAsync(() => service.submit(draft)))!;
      final l = await pump(
        tester,
        RequestDetailsScreen(request: r, now: () => now),
      );
      expect(find.text(l.reqStatusPending), findsOneWidget);

      await tester.tap(find.text(l.reqDetCancel));
      await _settle(tester);
      await tester.tap(find.text(l.reqDetCancelKeep));
      await _settle(tester);
      expect(find.text(l.reqStatusPending), findsOneWidget);

      await tester.tap(find.text(l.reqDetCancel));
      await _settle(tester);
      await tester.tap(find.text(l.reqDetCancelConfirm));
      await _settle(tester);
      expect(find.text(l.reqStatusCancelled), findsOneWidget);
      expect(find.text(l.reqDetCancel), findsNothing);
      expect(
        ((await tester.runAsync(service.myRequests))!)
            .firstWhere((x) => x.number == r.number)
            .status,
        CarRequestStatus.cancelled,
      );
    });
  });
}

/// The lattice behind My Requests turns forever, so pumpAndSettle would
/// never return: pump long enough for loads, fades and dialogs instead.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

/// Request numbers show in Arabic digits in the Arabic UI.
String _ar(String n) =>
    n.replaceAllMapped(RegExp('[0-9]'), (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)]);
