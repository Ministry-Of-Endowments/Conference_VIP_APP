import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/api/program.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/api/stay.dart';
import 'package:vip_app/app/agenda.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/app/persona.dart';
import 'package:vip_app/app/theme.dart';
import 'package:vip_app/app/tilt.dart';
import 'package:vip_app/screens/digital_id.dart';
import 'package:vip_app/screens/home_screen.dart';

/// `--dart-define=SHOTS=<folder>` saves the screens there as pictures.
const _shots = String.fromEnvironment('SHOTS');

GuestProfile _guest({
  int id = 58,
  String name = 'د. سامر عبد الرحمن الخطيب',
  String organization = 'جامعة الأزهر الشريف',
  String role = 'أستاذ الفقه المقارن',
}) => GuestProfile(
  id: id,
  fullName: name,
  protocolTitle: role,
  countryName: 'الأردن',
  email: 'guest@example.com',
  phoneNumber: '+962700000000',
  userName: 'samer',
  guestCategoryName: '',
  organization: organization,
);

void main() {
  final sensor = Tilt.gravity;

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
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  setUp(() {
    Tilt.gravity = () => const Stream.empty();
    Session.profile = _guest();
    ProgramService.current.value = const [];
    StayService.current.value = StayAnswer(
      HotelStay(
        hotel: 'فندق الماسة',
        room: '1204',
        roomTypeAr: 'جناح',
        roomTypeEn: 'Suite',
        checkIn: DateTime(2027, 1, 25),
        checkOut: DateTime(2027, 1, 28),
        nights: 3,
      ),
    );
  });

  tearDown(() {
    Tilt.gravity = sensor;
    Agenda.clear();
    Session.clear();
    AppLocale.notifier.value = AppLocale.ar;
    AppTheme.notifier.value = ThemeMode.system;
  });

  Future<void> run(WidgetTester tester, [int ms = 1500]) async {
    for (var i = 0; i < ms; i += 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<AppLocalizations> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    bool still = false,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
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
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: still),
            child: child!,
          ),
          home: Scaffold(
            body: HomeScreen(now: () => DateTime(2027, 1, 20, 10)),
          ),
        ),
      ),
    );
    await run(tester);
    return AppLocalizations.of(tester.element(find.byType(Scaffold).first));
  }

  Future<void> leave(WidgetTester tester) async {
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  }

  final button = find.byKey(const ValueKey('home-id'));
  final card = find.byType(DigitalIdCard);
  Finder onCard(String text) =>
      find.descendant(of: card, matching: find.textContaining(text));

  test('each guest has a code of their own', () {
    expect(Persona.invitation, 'CN37-0058');
    Session.profile = _guest(id: 12345);
    expect(Persona.invitation, 'CN37-12345');
  });

  testWidgets('a tap shows the card; the cross and a tap outside close it', (
    tester,
  ) async {
    await pump(tester);
    expect(card, findsNothing);
    await tester.tap(button);
    await run(tester);
    for (final text in [
      'سامر',
      'أستاذ الفقه المقارن',
      'CN37-0058',
      'الأردن',
      'جامعة الأزهر الشريف',
      'فندق الماسة',
    ]) {
      expect(onCard(text), findsOneWidget, reason: text);
    }
    // Someone who scans the card needs neither.
    expect(onCard('guest@example.com'), findsNothing);
    expect(onCard('+962'), findsNothing);

    // It is a card on its side, and a tap turns it over to the large code.
    final face = tester.getSize(card);
    expect(face.width / face.height, closeTo(85.6 / 54, .01));
    await tester.tap(find.byKey(const ValueKey('id-card')));
    await run(tester);
    expect(card, findsNothing);
    expect(find.byType(DigitalIdBack), findsOneWidget);
    expect(find.textContaining('CN37-0058'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('id-card')));
    await run(tester);
    expect(card, findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('id-close')));
    await run(tester);
    expect(card, findsNothing);

    await tester.tap(button);
    await run(tester);
    await tester.tapAt(const Offset(8, 60));
    await run(tester);
    expect(card, findsNothing);
    await leave(tester);
  });

  testWidgets('leaves out what the server does not have', (tester) async {
    Session.profile = _guest(organization: '');
    StayService.current.value = const StayAnswer(null);
    final l = await pump(tester, still: true);
    await tester.tap(button);
    await run(tester);
    expect(onCard(l.profileCountry), findsOneWidget);
    expect(onCard(l.idOrganization), findsNothing);
    expect(onCard(l.homeStay), findsNothing);
    await leave(tester);
  });

  testWidgets('a long organization, role or hotel is never cut', (
    tester,
  ) async {
    const ministry = 'وزارة الاتصالات وتكنولوجيا المعلومات';
    const long = 'الأمانة العامة للمجلس الأعلى للشئون الإسلامية والأوقاف';
    for (final (i, (organization, role, hotel)) in const [
      (ministry, 'وزير الاتصالات وتكنولوجيا المعلومات', 'فندق الماسة'),
      (
        long,
        'رئيس المجلس الأعلى للشئون الإسلامية والأوقاف والمقدسات الإسلامية',
        'فندق الماسة كابيتال بالعاصمة الإدارية الجديدة',
      ),
    ].indexed) {
      for (final width in const [390.0, 320.0]) {
        for (final mode in [ThemeMode.dark, ThemeMode.light]) {
          AppTheme.notifier.value = mode;
          Session.profile = _guest(organization: organization, role: role);
          StayService.current.value = StayAnswer(
            HotelStay(
              hotel: hotel,
              room: '1',
              roomTypeAr: '',
              roomTypeEn: '',
              checkIn: DateTime(2027, 1, 25),
              checkOut: DateTime(2027, 1, 28),
              nights: 3,
            ),
          );
          await pump(tester, size: Size(width, 844), still: true);
          await tester.tap(button);
          await run(tester);
          for (final text in [organization, role, hotel]) {
            final paragraph = tester.renderObject<RenderParagraph>(
              find.descendant(
                of: onCard(text),
                matching: find.byType(RichText),
                matchRoot: true,
              ),
            );
            expect(paragraph.didExceedMaxLines, isFalse, reason: text);
            // Inside the card, and clear of its edge.
            final shown = tester.getRect(onCard(text));
            final face = tester.getRect(card);
            expect(face.contains(shown.topLeft), isTrue, reason: text);
            expect(face.contains(shown.bottomRight), isTrue, reason: text);
          }
          await _shot(tester, 'long${i}_${mode.name}_${width.toInt()}');
          await leave(tester);
        }
      }
    }
  });

  testWidgets('no guest, no code', (tester) async {
    Session.profile = null;
    await pump(tester);
    expect(button, findsNothing);
    await leave(tester);
  });

  testWidgets('Home is not taller for it', (tester) async {
    await pump(tester);
    double height() => tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .maxScrollExtent;
    final withCode = height();
    await leave(tester);
    Session.profile = _guest(id: 0);
    await pump(tester);
    expect(button, findsNothing);
    expect(withCode, height());
    await leave(tester);
  });

  testWidgets('fits every phone in both languages and themes', (tester) async {
    for (final size in const [Size(390, 844), Size(320, 568)]) {
      for (final locale in [AppLocale.ar, AppLocale.en]) {
        for (final mode in [ThemeMode.light, ThemeMode.dark]) {
          AppLocale.notifier.value = locale;
          AppTheme.notifier.value = mode;
          final tag =
              '${locale.languageCode}_${mode.name}_${size.width.toInt()}';
          await pump(tester, size: size);
          expect(tester.takeException(), isNull, reason: tag);
          await _shot(tester, 'home_$tag');
          await tester.tap(button);
          await run(tester, 250);
          if (locale == AppLocale.ar) await _shot(tester, 'turn_$tag');
          await run(tester);
          expect(tester.takeException(), isNull, reason: tag);
          final shown = tester.getRect(card);
          expect(shown.top, greaterThanOrEqualTo(0), reason: tag);
          expect(shown.bottom, lessThanOrEqualTo(size.height), reason: tag);
          await _shot(tester, 'id_$tag');
          await tester.tap(find.byKey(const ValueKey('id-card')));
          await run(tester);
          expect(tester.takeException(), isNull, reason: tag);
          await _shot(tester, 'back_$tag');
          await tester.pumpWidget(const SizedBox());
        }
      }
    }
    await leave(tester);
  });
}

Future<void> _shot(WidgetTester tester, String name) async {
  if (_shots.isEmpty) return;
  // Pictures load outside the test's clock.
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
