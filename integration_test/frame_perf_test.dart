// Frame timing on a real phone. Run in profile mode:
//
//   flutter drive --profile \
//     --driver=test_driver/perf_driver.dart \
//     --target=integration_test/frame_perf_test.dart -d <device>
//
// Each scenario collects the engine's own frame timings (FrameTiming). This
// needs no connection to the VM service, which a timeline trace or
// watchPerformance cannot make from inside the app on an iPhone. The driver
// writes
// build/frame_perf.json: per scenario, build and raster times (average, 90th
// and 99th percentile, worst) and the frames that missed their budget.
//
// The guest is signed in with a fake token and a VIP profile with a car, so
// no server is needed: calls to the API fail quietly and the screens show
// what they have.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:vip_app/api/biometric_login.dart';
import 'package:vip_app/api/car_requests.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/app/glass.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/app/theme.dart';
import 'package:vip_app/app/widgets.dart';
import 'package:vip_app/screens/account_screen.dart';
import 'package:vip_app/screens/my_car_screen.dart';
import 'package:vip_app/screens/my_trip_screen.dart';
import 'package:vip_app/screens/profile_screen.dart';
import 'package:vip_app/screens/shell.dart';
import 'package:vip_app/screens/stay_screen.dart';
import 'package:vip_app/screens/ticket_screen.dart';

const _me = {
  'id': 12,
  'userId': 8,
  'fullName': 'ضيف VIP تجريبي',
  'protocolTitle': 'وزير',
  'countryName': 'مصر',
  'email': 'vip.guest@conference.local',
  'phoneNumber': '+201000000001',
  'userName': 'perf-test-guest',
  'carId': 1,
  'assignedCar': {
    'id': 1,
    'vehicleBrandName': 'تويوتا',
    'vehicleBrandNameEn': 'Toyota',
    'vehicleTypeName': 'سيدان',
    'vehicleTypeNameEn': 'Sedan',
    'model': 'Camry',
    'colorName': 'أسود',
    'colorNameEn': 'Black',
    'plateLetters': 'أ ب ج',
    'plateNumbers': '1234',
    'carStatusCode': 'AssignedToVipGuest',
    'carStatusName': 'مخصصة لضيف VIP',
    'driverId': 10,
    'driverName': 'سائق تجريبي',
    'driverNameEn': 'Demo Driver',
    'driverPhoneNumber': '+201000000003',
  },
};

final _navigator = GlobalKey<NavigatorState>();

Widget _app() => ValueListenableBuilder<Locale>(
  valueListenable: AppLocale.notifier,
  builder: (context, locale, _) => MaterialApp(
    navigatorKey: _navigator,
    debugShowCheckedModeBanner: false,
    builder: (context, child) => VipThemeScope(child: child!),
    locale: locale,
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

double _ms(Duration d) => d.inMicroseconds / 1000;

double _percentile(List<double> sorted, double p) => sorted.isEmpty
    ? 0
    : sorted[((sorted.length - 1) * p).round().clamp(0, sorted.length - 1)];

double _round(double v) => (v * 100).round() / 100;

/// Build and raster times of [timings] against the [budget] of one frame.
Map<String, Object> _summary(List<FrameTiming> timings, double budget) {
  Map<String, Object> stats(List<double> values) {
    final sorted = [...values]..sort();
    final avg = sorted.isEmpty
        ? 0.0
        : sorted.reduce((a, b) => a + b) / sorted.length;
    return {
      'average_ms': _round(avg),
      'p90_ms': _round(_percentile(sorted, .9)),
      'p99_ms': _round(_percentile(sorted, .99)),
      'worst_ms': _round(sorted.isEmpty ? 0 : sorted.last),
      'over_budget': sorted.where((v) => v > budget).length,
    };
  }

  return {
    'frames': timings.length,
    'budget_ms': _round(budget),
    'build': stats([for (final t in timings) _ms(t.buildDuration)]),
    'raster': stats([for (final t in timings) _ms(t.rasterDuration)]),
    'total': stats([for (final t in timings) _ms(t.totalSpan)]),
  };
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // Draw every frame as the phone would, so animations are timed for real.
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  late bool glassBefore;

  setUpAll(() async {
    await AppLocale.load();
    await AppTheme.load();
    await AppGlass.load();
    glassBefore = AppGlass.enabled;
    Session.accessToken = 'perf-test';
    Session.roles = const [Session.vipRole];
    Session.profile = GuestProfile.fromJson(_me);
    CarRequestService.instance = DemoCarRequestService();
    // Keep the fingerprint offer from covering the screens.
    await BiometricLogin.markAsked();
  });

  tearDownAll(() async {
    await AppGlass.set(glassBefore);
    Session.clear();
  });

  /// Lets frames run for [time]. Not pumpAndSettle: Home, Program, Library
  /// and Account have animations that repeat for ever, so they never settle.
  Future<void> settle(
    WidgetTester tester, [
    Duration time = const Duration(milliseconds: 900),
  ]) async {
    final end = DateTime.now().add(time);
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  /// A quick swipe up then down from the middle of the screen.
  Future<void> scroll(WidgetTester tester) async {
    final size = tester.view.physicalSize / tester.view.devicePixelRatio;
    final middle = Offset(size.width / 2, size.height / 2);
    for (var i = 0; i < 2; i++) {
      await tester.flingFrom(middle, const Offset(0, -500), 2500);
      await settle(tester);
    }
    for (var i = 0; i < 2; i++) {
      await tester.flingFrom(middle, const Offset(0, 500), 2500);
      await settle(tester);
    }
  }

  /// Opens [page], scrolls it, and goes back.
  Future<void> visit(WidgetTester tester, Widget page) async {
    _navigator.currentState!.push(vipRoute(page));
    await settle(tester);
    await scroll(tester);
    _navigator.currentState!.pop();
    await settle(tester);
  }

  /// Runs [action] and keeps every frame's timing under [key] in the report.
  Future<void> measure(
    WidgetTester tester,
    String key,
    Future<void> Function() action,
  ) async {
    final timings = <FrameTiming>[];
    void collect(List<FrameTiming> t) => timings.addAll(t);
    SchedulerBinding.instance.addTimingsCallback(collect);
    await action();
    // The engine hands timings over in batches, about once a second.
    await settle(tester, const Duration(milliseconds: 1500));
    SchedulerBinding.instance.removeTimingsCallback(collect);
    final refresh = tester.view.display.refreshRate;
    final result = {
      'refresh_rate_hz': refresh.round(),
      ..._summary(timings, 1000 / refresh),
    };
    binding.reportData ??= {};
    binding.reportData![key] = result;
    // Also in the run's log, so a run cut short keeps what it measured.
    debugPrint('FRAME_PERF $key ${jsonEncode(result)}');
  }

  Future<void> tab(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).hitTestable().last);
    await settle(tester);
  }

  for (final glass in [true, false]) {
    final mode = glass ? 'glass' : 'plain';

    testWidgets('frames with $mode', (tester) async {
      await AppGlass.set(glass);
      await tester.pumpWidget(_app());
      // Let the shell fade in and the first images decode.
      await tester.pump(const Duration(seconds: 2));
      await settle(tester);
      final l = lookupAppLocalizations(AppLocale.notifier.value);

      await measure(tester, '${mode}_home_scroll', () => scroll(tester));

      await measure(tester, '${mode}_tabs', () async {
        for (final label in [
          l.navProgram,
          l.navLibrary,
          l.navAccount,
          l.navHome,
        ]) {
          await tab(tester, label);
        }
      });

      await tab(tester, l.navProgram);
      await measure(tester, '${mode}_program_scroll', () => scroll(tester));
      await tab(tester, l.navLibrary);
      await measure(tester, '${mode}_library_scroll', () => scroll(tester));
      await tab(tester, l.navHome);

      await measure(tester, '${mode}_screens', () async {
        await visit(tester, const MyCarScreen());
        await visit(tester, const ProfileScreen());
        await visit(tester, const AccountScreen());
        await visit(tester, const TicketScreen());
        await visit(tester, const StayScreen());
        await visit(tester, const MyTripScreen());
      });
    });
  }
}
