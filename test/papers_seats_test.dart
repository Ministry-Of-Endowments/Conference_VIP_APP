import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/api/api_config.dart';
import 'package:vip_app/api/research.dart';
import 'package:vip_app/api/seats.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/app/theme.dart';
import 'package:vip_app/app/tilt.dart';
import 'package:vip_app/app/widgets.dart';
import 'package:vip_app/screens/certificate_screen.dart';
import 'package:vip_app/screens/library_screen.dart';
import 'package:vip_app/screens/map_screen.dart';
import 'package:vip_app/screens/ticket_screen.dart';

/// `--dart-define=SHOTS=<folder>` saves the screens there as pictures.
const _shots = String.fromEnvironment('SHOTS');

const _paper = ResearchPaper(
  id: 7,
  title: 'إسهامات المخترعين المسلمين في علم الميكانيكا وأثرها في الصناعة',
  researcher: 'د. أحمد سالم',
  hasFile: true,
);
const _noFile = ResearchPaper(
  id: 8,
  title: 'Water clocks of Al-Jazari',
  researcher: 'John Smith',
);

void main() {
  final sensor = Tilt.gravity;

  tearDown(() {
    Tilt.gravity = sensor;
    ResearchService.instance = ApiResearchService();
    SeatService.instance = ApiSeatService();
    SeatService.clear();
    AppLocale.notifier.value = AppLocale.ar;
    AppTheme.notifier.value = ThemeMode.system;
    Session.clear();
  });

  test('reads the papers, the certificates and the seats', () async {
    HttpOverrides.global = null;
    final calls = <String>[];
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() async {
      ApiConfig.baseUrl = ApiConfig.defaultBaseUrl;
      await server.close(force: true);
    });
    // ResearchPaperDto and MySeatDto.
    Map<String, dynamic> paper(int id, String? url) => {
      'id': id,
      'title': ' بحث ',
      'researcherGuestId': 3,
      'researcherName': 'د. أحمد سالم',
      'statusCode': 'Accepted',
      'downloadUrl': url,
      'hasCertificate': true,
    };
    server.listen((r) async {
      calls.add('${r.uri}');
      final data = switch (r.uri.path) {
        '/api/research/library' => [
          paper(1, '/api/research/1/file'),
          paper(2, null),
        ],
        '/api/certificates/me' => [paper(1, null)],
        '/api/seating/me' => [
          {
            'seatingMapId': 1,
            'mapName': 'الافتتاح',
            'rowLabel': 'B',
            'seatNumber': '14',
            'venueName': 'القاعة الكبرى',
          },
          {
            'mapName': 'الختام',
            'rowLabel': 'A',
            'seatNumber': '3',
            'venueName': null,
          },
        ],
        _ => null,
      };
      if (data == null) {
        r.response.add([1, 2, 3]);
      } else {
        r.response
          ..headers.contentType = ContentType.json
          ..write(jsonEncode({'status': 'success', 'data': data}));
      }
      await r.response.close();
    });
    ApiConfig.baseUrl = 'http://127.0.0.1:${server.port}';
    Session.accessToken = 'a';

    final service = ResearchService.instance;
    final papers = await service.library();
    expect([for (final p in papers) p.hasFile], [true, false]);
    expect(papers.first.title, 'بحث');
    expect(papers.first.matches('أحمد'), isTrue);
    expect((await service.certificates()).single.id, 1);
    calls.clear();
    await service.paperFile(1);
    await service.certificateFile(1);
    expect(calls, ['/api/research/1/file', '/api/research/1/certificate']);

    await SeatService.refresh();
    final seats = SeatService.current.value!;
    expect([for (final s in seats) s.hall], ['القاعة الكبرى', 'الختام']);
    expect((seats.first.row, seats.first.seat), ('B', '14'));

    // An answer after sign-out is dropped.
    final loading = SeatService.refresh();
    SeatService.clear();
    await loading;
    expect(SeatService.current.value, isNull);
  });

  group('screens', () {
    late _Research research;
    late _Seats seats;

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
      Tilt.gravity = () => const Stream.empty();
      ResearchService.instance = research = _Research();
      SeatService.instance = seats = _Seats();
    });

    Future<AppLocalizations> pump(
      WidgetTester tester,
      Widget home, {
      double width = 390,
    }) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, 900);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepaintBoundary(
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.isLight ? ThemeData.light() : ThemeData.dark(),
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

    /// Files open outside the test's clock.
    Future<void> tapFile(WidgetTester tester, Finder target) async {
      await tester.runAsync(() async {
        await tester.tap(target);
        await Future<void>.delayed(const Duration(milliseconds: 400));
      });
      await _run(tester);
    }

    testWidgets('the library shows the papers of the server', (tester) async {
      final l = await pump(tester, const LibraryScreen());
      expect(find.text(_paper.title), findsOneWidget);
      expect(find.text('John Smith'), findsOneWidget);
      expect(find.text(l.libraryPapers(2, '٢')), findsOneWidget);

      await tapFile(tester, find.text(_paper.title));
      expect(research.opened, [7]);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await _run(tester);

      // Nothing to open yet: it says so and asks for nothing.
      await tester.tap(find.text(_noFile.title));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(l.libraryNoFile), findsOneWidget);
      expect(research.opened, [7]);
      await tester.pump(const Duration(seconds: 6));

      await tester.tap(find.text(l.libraryViewAll));
      await _run(tester);
      await _shot(tester, 'papers');
      await tapFile(tester, find.text(_paper.title).last);
      expect(research.opened, [7, 7]);
      await _leave(tester);
    });

    testWidgets('search finds a title or a researcher', (tester) async {
      final l = await pump(tester, const LibraryScreen());
      await tester.tap(
        find.byWidgetPredicate((w) => w is VipIcon && w.name == 'b_search'),
      );
      await _run(tester);
      await tester.enterText(find.byType(TextField), 'smith');
      await _run(tester);
      expect(find.text(_noFile.title), findsOneWidget);
      expect(find.text(_paper.title), findsNothing);
      await _shot(tester, 'library_search');
      await tester.enterText(find.byType(TextField), 'xyz');
      await _run(tester);
      expect(find.text(l.libraryNoResults), findsOneWidget);
      await _leave(tester);
    });

    testWidgets('the library says when it is empty or offline', (tester) async {
      research.offline = true;
      final l = await pump(tester, const LibraryScreen());
      expect(find.text(l.libraryLoadFailed), findsOneWidget);
      await _shot(tester, 'library_offline');
      research
        ..offline = false
        ..papers = const [];
      await tester.tap(find.text(l.myReqRetry));
      await _run(tester);
      expect(find.text(l.libraryEmpty), findsOneWidget);
      expect(find.text(l.libraryViewAll), findsNothing);
      await _shot(tester, 'library_empty');
      await _leave(tester);
    });

    testWidgets('a certificate is the guest’s own, and opens', (tester) async {
      final l = await pump(tester, const CertificateScreen());
      expect(find.text(_paper.title), findsOneWidget);
      expect(find.text(_paper.researcher), findsOneWidget);
      await tapFile(tester, find.text(l.certDownload));
      expect(research.certificatesOpened, [7]);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      await _leave(tester);
    });

    testWidgets('without a certificate none is shown', (tester) async {
      research.offline = true;
      final l = await pump(tester, const CertificateScreen());
      expect(find.text(l.certLoadFailed), findsOneWidget);
      research
        ..offline = false
        ..mine = const [];
      await tester.tap(find.text(l.myReqRetry));
      await _run(tester);
      expect(find.text(l.certNone), findsOneWidget);
      expect(find.text(l.certDownload), findsNothing);
      await _shot(tester, 'certificate_none');
      await _leave(tester);
    });

    testWidgets('the ticket has the guest’s own seat', (tester) async {
      final l = await pump(tester, const TicketScreen());
      expect(find.text('القاعة الكبرى'), findsOneWidget);
      expect(find.text('١٤'), findsOneWidget);
      expect(find.text(l.ticketOtherSeats), findsOneWidget);
      expect(find.text('قاعة المؤتمرات'), findsOneWidget);
      await _leave(tester);

      SeatService.clear();
      seats.seats = const [];
      await pump(tester, const TicketScreen());
      expect(find.text(l.ticketSeatNone), findsOneWidget);
      expect(find.text(l.ticketOtherSeats), findsNothing);
      await _shot(tester, 'ticket_none');
      await _leave(tester);

      SeatService.clear();
      seats.offline = true;
      await pump(tester, const TicketScreen());
      seats
        ..offline = false
        ..seats = _Seats().seats;
      await tester.tap(find.text(l.ticketSeatFailed));
      await _run(tester);
      expect(find.text('١٤'), findsOneWidget);
      await _leave(tester);
    });

    testWidgets('the map has the same seats as the ticket', (tester) async {
      final l = await pump(tester, const MapScreen());
      expect(find.text(l.mapYourSeat), findsOneWidget);
      expect(find.text('القاعة الكبرى'), findsOneWidget);
      expect(find.text('الصف B · المقعد ١٤'), findsOneWidget);
      expect(find.text('قاعة المؤتمرات'), findsOneWidget);
      // The seat and the gate it used to show to everyone.
      expect(find.textContaining('١٢'), findsNothing);
      expect(find.textContaining('بوابة'), findsNothing);
      await _leave(tester);

      SeatService.clear();
      seats.seats = const [];
      await pump(tester, const MapScreen());
      expect(find.text(l.ticketSeatNone), findsOneWidget);
      expect(find.text(l.mapYourSeat), findsNothing);
      await _shot(tester, 'map_none');
      await _leave(tester);

      SeatService.clear();
      seats.offline = true;
      await pump(tester, const MapScreen());
      seats
        ..offline = false
        ..seats = _Seats().seats;
      await tester.tap(find.text(l.ticketSeatFailed));
      await _run(tester);
      expect(find.text('الصف B · المقعد ١٤'), findsOneWidget);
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
          for (final (name, page) in const [
            ('library', LibraryScreen()),
            ('certificate', CertificateScreen()),
            ('ticket', TicketScreen()),
            ('map', MapScreen()),
          ]) {
            await pump(tester, page, width: 340);
            expect(tester.takeException(), isNull, reason: '$name $tag');
            await _shot(tester, '${name}_$tag');
            await tester.pumpWidget(const SizedBox());
          }
        }
      }
      await _leave(tester);
    });
  });
}

Future<void> _run(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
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

/// A 1×1 PNG.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class _Research implements ResearchService {
  bool offline = false;
  List<ResearchPaper> papers = const [_paper, _noFile];
  List<ResearchPaper> mine = const [_paper];
  final opened = <int>[];
  final certificatesOpened = <int>[];

  @override
  Future<List<ResearchPaper>> library() async =>
      offline ? throw const SocketException('offline') : papers;

  @override
  Future<List<ResearchPaper>> certificates() async =>
      offline ? throw const SocketException('offline') : mine;

  @override
  Future<Uint8List> paperFile(int id) async {
    opened.add(id);
    return _png;
  }

  @override
  Future<Uint8List> certificateFile(int id) async {
    certificatesOpened.add(id);
    return _png;
  }
}

class _Seats implements SeatService {
  bool offline = false;
  List<HallSeat> seats = const [
    HallSeat(hall: 'القاعة الكبرى', row: 'B', seat: '14'),
    HallSeat(hall: 'قاعة المؤتمرات', row: 'A', seat: '3'),
  ];

  @override
  Future<List<HallSeat>> load() async =>
      offline ? throw const SocketException('offline') : seats;
}
