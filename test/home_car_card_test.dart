import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/api/car_requests.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/screens/home_car_card.dart';
import 'package:vip_app/screens/request_details_screen.dart';

/// Mini-SRS FR-TRN-15 / backlog US-043: the approved request's car on a
/// regular guest's Home, with the driver and a call button on tap; it goes
/// away once the request is closed.
void main() {
  final today = DateTime(2027, 1, 26);
  const car = AssignedCar(
    id: 1,
    brandAr: 'تويوتا',
    brandEn: 'Toyota',
    typeAr: 'سيدان',
    typeEn: 'Sedan',
    model: 'Camry',
    colorAr: 'أسود',
    colorEn: 'Black',
    plateLetters: 'أ ب ج',
    plateNumbers: '1234',
    statusCode: 'AssignedToRequest',
    statusName: 'مع ضيف',
    driverId: 10,
    driverNameAr: 'سائق تجريبي',
    driverNameEn: 'Demo Driver',
    driverPhone: '+201000000003',
  );

  CarRequest request(
    String number, {
    CarRequestStatus status = CarRequestStatus.approved,
    DayTime start = const DayTime(17, 0),
    int dayOffset = 0,
    AssignedCar? withCar = car,
    DayTime? eta = const DayTime(16, 50),
  }) => CarRequest(
    number: number,
    destination: 'مقر المؤتمر',
    mapsLink: 'https://maps.app.goo.gl/x',
    day: today.add(Duration(days: dayOffset)),
    start: start,
    createdAt: today,
    status: status,
    car: withCar,
    eta: eta,
  );

  group('homeCarRequest', () {
    test('is null with no approved request', () {
      expect(homeCarRequest([]), isNull);
      expect(
        homeCarRequest([
          request('1', status: CarRequestStatus.pending),
          request('2', status: CarRequestStatus.closed),
          request('3', status: CarRequestStatus.rejected),
          request('4', status: CarRequestStatus.cancelled),
        ]),
        isNull,
      );
    });

    test('needs a car on the request', () {
      expect(homeCarRequest([request('1', withCar: null)]), isNull);
    });

    test('picks the earliest trip among approved ones', () {
      final r = homeCarRequest([
        request('later', start: const DayTime(18, 0)),
        request('tomorrow', start: const DayTime(9, 0), dayOffset: 1),
        request('earliest', start: const DayTime(16, 0)),
      ]);
      expect(r?.number, 'earliest');
    });
  });

  test('the demo service reports sent and cancelled requests', () async {
    final service = DemoCarRequestService(delay: Duration.zero, samples: false);
    final before = CarRequestService.changes.value;
    final r = await service.submit(
      const CarRequestDraft(
        destination: 'فندق',
        mapsLink: 'https://maps.app.goo.gl/x',
        start: DayTime(23, 59),
      ),
    );
    expect(CarRequestService.changes.value, before + 1);
    await service.cancel(r);
    expect(CarRequestService.changes.value, before + 2);
  });

  group('home card', () {
    late _FakeService service;

    setUp(() {
      service = _FakeService();
      CarRequestService.instance = service;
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
          home: const Scaffold(
            body: Center(
              child: SizedBox(width: 173, height: 152, child: GuestCarTile()),
            ),
          ),
        ),
      );
      await _settle(tester);
      return AppLocalizations.of(tester.element(find.byType(GuestCarTile)));
    }

    testWidgets('offers a car request when nothing is open', (tester) async {
      service.requests = [request('1', status: CarRequestStatus.rejected)];
      final l = await pump(tester);
      expect(find.byKey(const ValueKey('home-car-request')), findsOneWidget);
      expect(find.text(l.homeRequestCar), findsOneWidget);
    });

    testWidgets('shows a waiting request instead of a new one', (tester) async {
      service.requests = [request('1', status: CarRequestStatus.underReview)];
      final l = await pump(tester);
      expect(find.byKey(const ValueKey('home-car-waiting')), findsOneWidget);
      expect(find.text(l.reqStatusUnderReview), findsOneWidget);
      expect(find.text('مقر المؤتمر'), findsOneWidget);
    });

    testWidgets('shows the approved car, plate and arrival time', (
      tester,
    ) async {
      service.requests = [request('1040')];
      final l = await pump(tester);
      expect(find.byKey(const ValueKey('home-car-approved')), findsOneWidget);
      expect(find.text(l.homeYourCar), findsOneWidget);
      expect(find.textContaining('تويوتا Camry'), findsOneWidget);
      expect(find.textContaining('١٢٣٤'), findsOneWidget);
      expect(find.textContaining(l.homeCarArrives('')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a tap shows the driver, a call button and the details', (
      tester,
    ) async {
      service.requests = [request('1040')];
      final l = await pump(tester);
      await tester.tap(find.byType(GuestCarTile));
      await _settle(tester);

      expect(find.byType(RideSheet), findsOneWidget);
      expect(find.text('سائق تجريبي'), findsOneWidget);
      expect(find.byKey(const ValueKey('ride-call')), findsOneWidget);

      await tester.tap(find.text(l.homeRideDetails));
      await _settle(tester);
      expect(find.byType(RideSheet), findsNothing);
      expect(find.byType(RequestDetailsScreen), findsOneWidget);
    });

    testWidgets('appears when approved and goes away when closed', (
      tester,
    ) async {
      service.requests = [request('1040', status: CarRequestStatus.pending)];
      await pump(tester);
      expect(find.byKey(const ValueKey('home-car-waiting')), findsOneWidget);

      service.requests = [request('1040')];
      CarRequestService.changes.value++;
      await _settle(tester);
      expect(find.byKey(const ValueKey('home-car-approved')), findsOneWidget);

      service.requests = [request('1040', status: CarRequestStatus.closed)];
      CarRequestService.changes.value++;
      await _settle(tester);
      expect(find.byKey(const ValueKey('home-car-request')), findsOneWidget);
    });
  });
}

class _FakeService implements CarRequestService {
  List<CarRequest> requests = [];

  @override
  Future<List<CarRequest>> myRequests() async => List.of(requests);

  @override
  Future<CarRequest> submit(CarRequestDraft draft) =>
      throw UnimplementedError();

  @override
  Future<CarRequest> cancel(CarRequest request) => throw UnimplementedError();
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}
