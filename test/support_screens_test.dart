import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/screens/support_widgets.dart';
import 'package:vip_app/api/api_client.dart';
import 'package:vip_app/api/car_requests.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/api/support_requests.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/app/widgets.dart';
import 'package:vip_app/screens/car_request_screen.dart';
import 'package:vip_app/screens/new_support_screen.dart';
import 'package:vip_app/screens/support_screen.dart';
import 'package:vip_app/screens/support_thread_screen.dart';

/// Set to a folder to save a picture of each screen there.
const _shots = String.fromEnvironment('SHOTS');

final _now = DateTime(2026, 12, 23, 14);
DateTime _at(int h, int m) => DateTime(2026, 12, 23, h, m);

void main() {
  late _FakeSupport service;

  setUpAll(() async {
    if (_shots.isEmpty) return;
    for (final (family, files) in [
      ('Almarai', ['Almarai-Regular', 'Almarai-Bold', 'Almarai-ExtraBold']),
      ('ElMessiri', ['ElMessiri']),
    ]) {
      final loader = FontLoader(family);
      for (final f in files) {
        loader.addFont(rootBundle.load('assets/fonts/$f.ttf'));
      }
      await loader.load();
    }
  });

  setUp(() {
    AppLocale.notifier.value = AppLocale.ar;
    Session.userId = 18;
    service = SupportService.instance = _FakeSupport();
  });

  tearDown(() {
    SupportService.instance = ApiSupportService();
    SupportService.unread.value = const {};
    Session.clear();
  });

  Future<AppLocalizations> pump(WidgetTester tester, Widget home) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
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
    await _settle(tester);
    return AppLocalizations.of(tester.element(find.byType(Scaffold).first));
  }

  testWidgets('the tab splits open and ended, with the last words', (
    tester,
  ) async {
    final l = await pump(tester, SupportScreen(now: () => _now));
    expect(find.text(l.supOpen('٢')), findsOneWidget);
    expect(find.text(l.supEnded('١')), findsOneWidget);
    expect(find.byKey(const ValueKey('support-3')), findsNothing);
    expect(find.textContaining('السائق في الطريق إليكم'), findsOneWidget);
    // Nothing said yet: the guest's own request stands there.
    expect(find.textContaining('أنتم: '), findsOneWidget);
    await _shot(tester, 'tab');

    await tester.tap(find.byKey(const ValueKey('support-ended')));
    await _settle(tester);
    expect(find.byKey(const ValueKey('support-3')), findsOneWidget);
    expect(find.byKey(const ValueKey('support-1')), findsNothing);
  });

  testWidgets('the tab says so when it is empty or offline', (tester) async {
    service.threads.clear();
    final l = await pump(tester, SupportScreen(now: () => _now));
    expect(find.text(l.supEmpty), findsOneWidget);
    await _shot(tester, 'empty');

    await tester.pumpWidget(const SizedBox());
    service.offline = true;
    await pump(tester, SupportScreen(now: () => _now));
    expect(find.text(l.myReqLoadFailed), findsOneWidget);
    service.offline = false;
    await tester.tap(find.text(l.myReqRetry));
    await _settle(tester);
    expect(find.text(l.supEmpty), findsOneWidget);
  });

  testWidgets('a VIP is never offered a car request (FR-TRN-10)', (
    tester,
  ) async {
    final l = await pump(tester, SupportScreen(now: () => _now));
    expect(find.text(l.supTypeCar), findsWidgets);
    await tester.pumpWidget(const SizedBox());

    Session.roles = const [Session.vipRole];
    addTearDown(Session.clear);
    service.threads.clear();
    await pump(tester, SupportScreen(now: () => _now));
    expect(find.text(l.supTypeCar), findsNothing);
    expect(find.text(l.supTypeReception), findsOneWidget);
    // Even from an old car request, a new one is a general request.
    expect(newSupportForm(SupportType.transportation), isA<NewSupportScreen>());
  });

  testWidgets('an approved car shows on top of its conversation', (
    tester,
  ) async {
    final l = await pump(tester, SupportThreadScreen(id: 1, now: () => _now));
    expect(find.text(l.supCarArrives), findsOneWidget);
    expect(find.text(l.supDriver('سائق تجريبي')), findsOneWidget);
    expect(find.text('\u200e+201000000003'), findsOneWidget);
    expect(find.text(l.reqDetCancel), findsNothing);
    expect(find.textContaining(l.supStepApproved), findsOneWidget);
    expect(service.read, contains(1));
    await _shot(tester, 'car');
  });

  testWidgets('sends a comment, and keeps the text and key if it fails', (
    tester,
  ) async {
    final l = await pump(tester, SupportThreadScreen(id: 2, now: () => _now));
    await _shot(tester, 'pending');
    service.offline = true;
    await tester.enterText(find.byType(TextField), 'نحتاج غرفة هادئة');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await _settle(tester);
    expect(find.text('نحتاج غرفة هادئة'), findsOneWidget);
    expect(find.text(l.supCommentFailed), findsOneWidget);

    service.offline = false;
    await tester.tap(
      find.byWidgetPredicate((w) => w is VipIcon && w.name == 'send'),
    );
    await _settle(tester);
    expect(service.keys, hasLength(2));
    expect(service.keys.toSet(), hasLength(1));
    // Now a bubble, no longer in the field.
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    expect(find.text('نحتاج غرفة هادئة'), findsOneWidget);
    await _pastToast(tester);
  });

  testWidgets('cancels after confirming; a stale request loads again', (
    tester,
  ) async {
    final l = await pump(tester, SupportThreadScreen(id: 2, now: () => _now));
    service.conflict = true;
    Future<void> cancel() async {
      await tester.tap(find.text(l.reqDetCancel));
      await _settle(tester);
      await tester.tap(find.text(l.reqDetCancelConfirm));
      await _settle(tester);
    }

    final before = service.loads;
    await cancel();
    expect(find.text(l.supErrChanged), findsOneWidget);
    expect(service.loads, greaterThan(before));

    service.conflict = false;
    await cancel();
    expect(find.text(l.supEndedNote), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await _pastToast(tester);
  });

  testWidgets('a reply says what its writer does', (tester) async {
    final t = service.threads[2]!;
    SupportComment by(int id, String name, List<String> roles) =>
        SupportComment(
          id: id,
          authorId: 40 + id,
          authorName: name,
          authorRoles: roles,
          content: 'رد $id',
          createdAt: _at(12, 20 + id),
        );
    service.threads[2] = SupportThread(
      details: t.details,
      steps: t.steps,
      comments: [
        by(1, 'محمد حسن', ['HotelSupervisor']),
        by(2, 'موظف بلا دور', []),
        by(3, 'موظف آخر', ['SomethingNew']),
        by(4, 'غرفة العمليات', ['OperationsRoom']),
        by(5, '', ['Administrator']),
        by(6, 'سارة علي', ['SomethingNew', 'Coordinator']),
        by(7, 'عمر فؤاد', ['FlightOfficer']),
      ],
    );
    final l = await pump(tester, SupportThreadScreen(id: 2, now: () => _now));
    for (final sender in [
      'محمد حسن · ${l.supRoleStay}',
      'موظف بلا دور',
      'موظف آخر',
      'غرفة العمليات',
      l.supRoleAdmin,
      'سارة علي · ${l.supRoleCoordinator}',
      'عمر فؤاد · ${l.supRoleFlights}',
    ]) {
      expect(find.text(sender, skipOffstage: false), findsOneWidget);
    }
    await _shot(tester, 'roles');
  });

  testWidgets('an ended request takes no comments', (tester) async {
    final l = await pump(tester, SupportThreadScreen(id: 3, now: () => _now));
    expect(find.text(l.supEndedNote), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await _shot(tester, 'ended');
  });

  testWidgets('says so when the request is not the guest\'s', (tester) async {
    final l = await pump(tester, SupportThreadScreen(id: 99, now: () => _now));
    expect(find.text(l.supErrNotFound), findsOneWidget);
  });

  testWidgets('a new request needs text, then opens as a conversation', (
    tester,
  ) async {
    final l = await pump(
      tester,
      const NewSupportScreen(type: SupportType.accommodation),
    );
    await _shot(tester, 'new');
    await tester.tap(find.text(l.supSend));
    await _settle(tester);
    expect(find.text(l.supTextRequired), findsOneWidget);
    expect(service.created, isEmpty);

    await tester.tap(find.byKey(const ValueKey('support-type-reception')));
    await _settle(tester);
    await tester.enterText(find.byKey(const Key('supportText')), 'استقبال ضيف');
    await tester.tap(find.text(l.supSend));
    await _settle(tester);
    expect(service.created.single['type'], 'Reception');
    expect(service.created.single['description'], 'استقبال ضيف');
    expect(find.byType(SupportThreadScreen), findsOneWidget);
  });

  testWidgets('choosing a car opens the trip form', (tester) async {
    await pump(tester, const NewSupportScreen());
    await tester.tap(find.byKey(const ValueKey('support-type-transportation')));
    await _settle(tester);
    expect(find.byType(CarRequestScreen), findsOneWidget);
    expect(find.byKey(const Key('carReqPickup')), findsOneWidget);
    await _shot(tester, 'newcar');
  });

  testWidgets('fits a small phone in English', (tester) async {
    AppLocale.notifier.value = AppLocale.en;
    await pump(tester, SupportScreen(now: () => _now));
    tester.view.physicalSize = const Size(320, 640);
    await _settle(tester);
    await _shot(tester, 'tab_en');
    await pump(tester, SupportThreadScreen(id: 1, now: () => _now));
    tester.view.physicalSize = const Size(320, 640);
    await _settle(tester);
    await _shot(tester, 'car_en');
    expect(tester.takeException(), isNull);
  });
}

/// The lattice turns forever, so pumpAndSettle would never return.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

Future<void> _pastToast(WidgetTester tester) =>
    tester.pump(const Duration(seconds: 6));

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

class _FakeSupport implements SupportService {
  bool offline = false;
  bool conflict = false;
  int loads = 0;
  final read = <int>[];
  final keys = <String>[];
  final created = <Map<String, dynamic>>[];

  late final threads = <int, SupportThread>{
    1: SupportThread(
      details: _details(
        1,
        SupportType.transportation,
        SupportStatus.approved,
        'سيارة إلى مقر المؤتمر',
        'معي مرافقان وحقيبتان، نحتاج سيارة واسعة.',
        comment: _comment('السائق في الطريق إليكم', 13, 52),
        trip: SupportTrip(
          destination: 'مقر المؤتمر',
          pickup: 'فندق الماسة',
          start: _at(14, 30),
        ),
      ),
      comments: [_comment('السائق في الطريق إليكم', 13, 52)],
      steps: [
        SupportStep(
          status: SupportStatus.pending,
          at: _at(13, 30),
          isFirst: true,
        ),
        SupportStep(status: SupportStatus.underReview, at: _at(13, 34)),
        SupportStep(status: SupportStatus.approved, at: _at(13, 50)),
      ],
      car: CarRequest(
        number: 'SR-2026-000001',
        destination: 'مقر المؤتمر',
        mapsLink: '',
        day: _now,
        start: const DayTime(14, 30),
        createdAt: _now,
        status: CarRequestStatus.approved,
        eta: const DayTime(14, 20),
        car: const AssignedCar(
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
          statusCode: '',
          statusName: '',
          driverId: 10,
          driverNameAr: 'سائق تجريبي',
          driverNameEn: 'Demo Driver',
          driverPhone: '+201000000003',
        ),
      ),
    ),
    2: SupportThread(
      details: _details(
        2,
        SupportType.accommodation,
        SupportStatus.pending,
        'هل يمكن تمديد الإقامة؟',
        'هل يمكن تمديد الإقامة ليلة إضافية بعد المؤتمر؟',
      ),
      steps: [
        SupportStep(
          status: SupportStatus.pending,
          at: _at(12, 15),
          isFirst: true,
        ),
      ],
    ),
    3: SupportThread(
      details: _details(
        3,
        SupportType.reception,
        SupportStatus.closed,
        'استقبال مرافق في المطار',
        'يصل مرافقي غدًا الساعة ٦ مساءً.',
      ),
      attachments: [
        SupportAttachment(
          id: 5,
          requestId: 3,
          uploadedById: 18,
          uploadedByName: 'ضيف',
          fileName: 'ticket.pdf',
          size: 10,
          createdAt: _at(12, 20),
        ),
      ],
      steps: [
        SupportStep(
          status: SupportStatus.pending,
          at: _at(12, 15),
          isFirst: true,
        ),
        SupportStep(status: SupportStatus.closed, at: _at(13, 0)),
      ],
    ),
  };

  static SupportComment _comment(String text, int h, int m, [int author = 4]) =>
      SupportComment(
        id: h * 60 + m,
        authorId: author,
        authorName: author == 4 ? 'مسئول السيارات' : 'ضيف',
        content: text,
        createdAt: _at(h, m),
      );

  static SupportDetails _details(
    int id,
    SupportType type,
    SupportStatus status,
    String subject,
    String text, {
    SupportComment? comment,
    SupportTrip? trip,
  }) => SupportDetails(
    request: SupportRequest(
      id: id,
      number: 'SR-2026-00000$id',
      type: type,
      status: status,
      subject: subject,
      createdAt: _at(12, 15),
    ),
    description: text,
    rowVersion: 'v',
    requesterName: 'ضيف',
    latestComment: comment,
    trip: trip,
  );

  void _check() {
    if (offline) throw StateError('offline');
  }

  void _set(
    int id, {
    SupportStatus? status,
    List<SupportComment> added = const [],
  }) {
    final t = threads[id]!;
    final d = t.details;
    threads[id] = SupportThread(
      details: _details(
        id,
        d.request.type,
        status ?? d.request.status,
        d.request.subject,
        d.description,
      ),
      comments: [...t.comments, ...added],
      attachments: t.attachments,
      steps: [
        ...t.steps,
        if (status != null) SupportStep(status: status, at: _now),
      ],
    );
    SupportService.changes.value++;
  }

  @override
  Future<void> loadTypes() async {}

  @override
  Future<List<SupportRequest>> myRequests() async {
    _check();
    return [for (final t in threads.values) t.details.request];
  }

  @override
  Future<SupportDetails> details(int id) async => threads[id]!.details;

  @override
  Future<SupportThread> thread(int id) async {
    loads++;
    _check();
    return threads[id] ?? (throw ApiException('', statusCode: 404));
  }

  @override
  Future<SupportDetails> create(Map<String, dynamic> body, String key) async {
    _check();
    created.add(body);
    threads[4] = SupportThread(
      details: _details(
        4,
        SupportType.fromCode(body['type'] as String),
        SupportStatus.pending,
        body['subject'] as String,
        body['description'] as String,
      ),
    );
    return threads[4]!.details;
  }

  @override
  Future<void> comment(int id, Map<String, dynamic> body, String key) async {
    keys.add(key);
    _check();
    _set(id, added: [_comment(body['content'] as String, 13, 55, 18)]);
  }

  @override
  Future<void> attach(int id, SupportFile file) async {}

  @override
  Future<Uint8List> download(SupportAttachment file) async => Uint8List(0);

  @override
  Future<void> cancel(SupportDetails details) async {
    if (conflict) {
      throw ApiException(
        'x',
        statusCode: 409,
        codes: const ['SUPPORT_REQUEST_CONCURRENCY_CONFLICT'],
      );
    }
    _set(details.request.id, status: SupportStatus.cancelled);
  }

  @override
  Future<void> loadUnread() async => SupportService.unread.value = {
    if (threads.isNotEmpty) 1: [7, 8],
  };

  @override
  Future<void> markRead(int id) async => read.add(id);
}
