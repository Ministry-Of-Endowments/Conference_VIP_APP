import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vip_app/api/guest_calendar.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/screens/arrival_screen.dart';
import 'package:vip_app/screens/shell.dart';

class _Calendar implements GuestCalendarService {
  String? code;

  @override
  Future<GuestCalendar> load() async =>
      GuestCalendar(status: code == null ? null : GuestStatus(code: code!));
}

void main() {
  late _Calendar calendar;
  final welcome = find.byType(ArrivalScreen);

  GuestProfile guest(int id) =>
      GuestProfile.fromJson({'id': id, 'fullName': 'سامر', 'userName': 'g'});

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    final real = GuestCalendarService.instance;
    GuestCalendarService.instance = calendar = _Calendar();
    addTearDown(() => GuestCalendarService.instance = real);
    Session.roles = const [Session.guestRole];
    Session.profile = guest(1);
    addTearDown(Session.clear);
    AppLocale.notifier.value = AppLocale.ar;
  });

  Future<void> run(WidgetTester tester, Duration time) async {
    for (var t = Duration.zero; t < time; t += _step) {
      await tester.pump(_step);
    }
  }

  Future<void> open(WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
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
        home: const VipShell(),
      ),
    );
    await run(tester, const Duration(seconds: 1));
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 40));
  }

  Future<void> status(WidgetTester tester, String? code) async {
    calendar.code = code;
    await GuestCalendarService.refresh();
    await run(tester, const Duration(milliseconds: 600));
  }

  testWidgets('welcomes the guest once, then leaves Home as it was', (
    tester,
  ) async {
    calendar.code = 'ArrivedAtAirport';
    await open(tester);
    expect(welcome, findsOneWidget);
    expect(
      find.descendant(of: welcome, matching: find.text('أهلًا بكم في القاهرة')),
      findsOneWidget,
    );
    await run(tester, const Duration(seconds: 8));
    expect(welcome, findsNothing);
    expect(find.text('سامر').hitTestable(), findsOneWidget);
    // Neither the next step of the trip nor a new start brings it back.
    await status(tester, 'EnRouteToHotel');
    expect(welcome, findsNothing);
    await close(tester);
    await open(tester);
    expect(welcome, findsNothing);
    await close(tester);
    // Another guest on the same phone has their own.
    Session.profile = guest(2);
    await open(tester);
    expect(welcome, findsOneWidget);
    await run(tester, const Duration(seconds: 8));
    await close(tester);
  });

  testWidgets('does not welcome a guest who is not in Cairo', (tester) async {
    await open(tester);
    expect(find.text('أهلًا بكم في القاهرة'), findsNothing);
    for (final code in ['AwaitingArrival', 'LeftCountry', null]) {
      await status(tester, code);
      expect(welcome, findsNothing, reason: '$code');
    }
    await close(tester);
  });

  testWidgets('waits for the guest to be on Home', (tester) async {
    await open(tester);
    await tester.tap(find.text('حسابي').last);
    await run(tester, const Duration(milliseconds: 600));
    await status(tester, 'ArrivedAtAirport');
    expect(welcome, findsNothing);
    await tester.tap(find.text('الرئيسية').last);
    await run(tester, const Duration(milliseconds: 600));
    expect(welcome, findsOneWidget);
    await run(tester, const Duration(seconds: 8));
    await close(tester);
  });

  testWidgets('a tap skips, and the name lands on its place on Home', (
    tester,
  ) async {
    await open(tester);
    final home = tester.getRect(find.text('سامر'));
    await status(tester, 'ArrivedAtAirport');
    await tester.tapAt(const Offset(195, 600));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1040));
    final flying = tester.getRect(
      find.descendant(of: welcome, matching: find.text('سامر')),
    );
    expect((flying.topLeft - home.topLeft).distance, lessThan(1));
    expect((flying.bottomRight - home.bottomRight).distance, lessThan(1));
    await run(tester, const Duration(milliseconds: 200));
    expect(welcome, findsNothing);
    await close(tester);
  });

  testWidgets('waits under a page that opened above it', (tester) async {
    calendar.code = 'ArrivedAtAirport';
    await open(tester);
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.push(MaterialPageRoute<void>(builder: (_) => const Text('page')));
    await run(tester, const Duration(seconds: 9));
    expect(find.text('page'), findsOneWidget);
    navigator.pop();
    await run(tester, const Duration(seconds: 9));
    expect(find.text('page'), findsNothing);
    expect(welcome, findsNothing);
    expect(find.byType(VipShell), findsOneWidget);
    await close(tester);
  });

  testWidgets('reduced motion shows the finished picture', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    calendar.code = 'CheckedIn';
    await open(tester);
    expect(welcome, findsOneWidget);
    await run(tester, const Duration(seconds: 2));
    expect(welcome, findsOneWidget);
    await run(tester, const Duration(seconds: 4));
    expect(welcome, findsNothing);
    await close(tester);
  });
}

const _step = Duration(milliseconds: 50);
