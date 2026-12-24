import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/api/api_client.dart';
import 'package:vip_app/api/api_config.dart';
import 'package:vip_app/api/notifications.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/api/support_requests.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/app/widgets.dart';
import 'package:vip_app/screens/home_screen.dart';
import 'package:vip_app/screens/my_car_screen.dart';
import 'package:vip_app/screens/notifications_screen.dart';
import 'package:vip_app/screens/support_thread_screen.dart';

/// Set to a folder to save a picture of each screen there.
const _shots = String.fromEnvironment('SHOTS');

final _now = DateTime(2026, 12, 24, 14);

void main() {
  group('the inbox over the API', () {
    late HttpServer server;
    late List<String> calls;
    var unread = 3;
    HttpOverrides? overrides;

    setUp(() async {
      overrides = HttpOverrides.current;
      HttpOverrides.global = null;
      calls = [];
      unread = 3;
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      ApiConfig.baseUrl = 'http://127.0.0.1:${server.port}';
      server.listen((req) async {
        await req.drain<void>();
        calls.add('${req.method} ${req.uri}');
        final path = req.uri.path;
        if (path.endsWith('/read-all')) unread = 0;
        if (path.endsWith('/read')) unread--;
        final Object data = switch (path) {
          '/api/auth/login' => {'accessToken': 'a', 'refreshToken': 'r'},
          '/api/auth/me' => {
            'id': 18,
            'roles': ['Guest'],
          },
          '/api/guests/me' => {'id': 12, 'fullName': 'Guest Example'},
          '/api/notifications/unread-count' => {'count': unread},
          '/api/notifications' => {
            'items': [
              {
                'id': 88,
                'type': 'T03',
                'title': 'Approved',
                'body': 'A car was assigned.',
                'entityName': 'SupportRequest',
                'entityId': 41,
                'isRead': false,
                'createdAt': '2026-12-23T08:00:00',
              },
              {
                'id': 87,
                'type': 'CarDriverChanged',
                'title': 'Driver',
                'body': 'Changed',
                'entityName': 'Car',
                'entityId': 2,
                'isRead': true,
                'createdAt': '2026-12-22T08:00:00',
              },
            ],
            'totalCount': 31,
          },
          _ => const <String, dynamic>{},
        };
        req.response.headers.contentType = ContentType.json;
        req.response.write(jsonEncode({'status': 'success', 'data': data}));
        await req.response.close();
      });
      await ApiClient.signIn('guest', 'pw');
      calls.clear();
    });

    tearDown(() async {
      NotificationService.unread.value = 0;
      Session.clear();
      await server.close(force: true);
      HttpOverrides.global = overrides;
    });

    final service = ApiNotificationService();

    test('reads a page, in Cairo time', () async {
      final first = await service.page(1);
      expect(calls.single, contains('pageNumber=1&pageSize=30'));
      expect(first.hasMore, isTrue);
      expect(first.items.first.createdAt, DateTime(2026, 12, 23, 10));
      expect(first.items.first.supportRequestId, 41);
      expect(first.items.last.supportRequestId, isNull);
      expect(first.items.last.isCar, isTrue);
      expect(first.items.map((n) => n.isRead), [false, true]);
      expect((await service.page(2)).hasMore, isFalse);
    });

    test('counts the unread, again after each mark', () async {
      await service.loadUnread();
      expect(NotificationService.unread.value, 3);
      await service.markRead(88);
      expect(calls, contains('POST /api/notifications/88/read'));
      expect(NotificationService.unread.value, 2);
      await service.markAllRead();
      expect(calls, contains('POST /api/notifications/read-all'));
      expect(NotificationService.unread.value, 0);
    });

    test('an answer after sign-out counts nothing', () async {
      final loading = service.loadUnread();
      Session.clear();
      await loading.catchError((_) {});
      expect(NotificationService.unread.value, 0);
    });
  });

  group('the screen', () {
    late _FakeInbox inbox;

    // The real fonts, as the test one is too wide for the home screen.
    setUpAll(() async {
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
      inbox = NotificationService.instance = _FakeInbox();
      SupportService.instance = _NoSupport();
    });

    tearDown(() {
      NotificationService.instance = ApiNotificationService();
      SupportService.instance = ApiSupportService();
      NotificationService.unread.value = 0;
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

    Finder unreadDot(int id) => find.byKey(ValueKey('unread-$id'));

    testWidgets('lists by day, and marks all read', (tester) async {
      final l = await pump(tester, NotificationsScreen(now: () => _now));
      expect(find.text('اليوم'), findsOneWidget);
      expect(find.text('أمس'), findsOneWidget);
      expect(unreadDot(4), findsOneWidget);
      expect(unreadDot(1), findsNothing);
      await _shot(tester, 'notifications');

      inbox.offline = true;
      await tester.tap(find.text(l.notifMarkAll));
      await _settle(tester);
      expect(find.text(l.notifMarkFailed), findsOneWidget);
      expect(unreadDot(4), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));

      inbox.offline = false;
      SupportService.unread.value = const {
        41: [3, 4],
      };
      await tester.tap(find.text(l.notifMarkAll));
      await _settle(tester);
      expect(SupportService.unread.value, isEmpty);
      expect(unreadDot(4), findsNothing);
      expect(find.text(l.notifMarkAll), findsNothing);
    });

    testWidgets('a tap opens the request and reads all about it', (
      tester,
    ) async {
      await pump(tester, NotificationsScreen(now: () => _now));
      await tester.tap(find.byKey(const ValueKey('notification-4')));
      await tester.pump();
      expect(inbox.read, [4]);
      expect(unreadDot(4), findsNothing);
      expect(unreadDot(3), findsNothing, reason: 'the same request');
      expect(unreadDot(2), findsOneWidget);
      await _settle(tester);
      expect(
        tester.widget<SupportThreadScreen>(find.byType(SupportThreadScreen)).id,
        41,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('a VIP opens the car from its entry', (tester) async {
      Session.roles = const [Session.vipRole];
      await pump(tester, NotificationsScreen(now: () => _now));
      await tester.tap(find.byKey(const ValueKey('notification-2')));
      await _settle(tester);
      expect(find.byType(MyCarScreen), findsOneWidget);
    });

    testWidgets('loads the next page near the end, and new entries', (
      tester,
    ) async {
      inbox.all = [for (var i = 45; i > 0; i--) _entry(i, day: 24)];
      await pump(tester, NotificationsScreen(now: () => _now));
      expect(inbox.pages, [1]);
      await tester.drag(find.byType(ListView), const Offset(0, -6000));
      await _settle(tester);
      expect(inbox.pages, containsAllInOrder([1, 1, 2]));
      await tester.drag(find.byType(ListView), const Offset(0, -6000));
      await _settle(tester);
      expect(find.byKey(const ValueKey('notification-1')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      inbox.all = [_entry(46, day: 24), ...inbox.all];
      SupportService.changes.value++;
      await _settle(tester);
      await tester.drag(find.byType(ListView), const Offset(0, 20000));
      await _settle(tester);
      expect(find.byKey(const ValueKey('notification-46')), findsOneWidget);
    });

    testWidgets('says so when it is empty or offline', (tester) async {
      inbox.offline = true;
      final l = await pump(tester, NotificationsScreen(now: () => _now));
      expect(find.text(l.notifLoadFailed), findsOneWidget);
      inbox
        ..offline = false
        ..all = [];
      await tester.tap(find.text(l.myReqRetry));
      await _settle(tester);
      expect(find.text(l.notifEmpty), findsOneWidget);
      await _shot(tester, 'notifications_empty');
    });

    testWidgets('fits a small phone in English', (tester) async {
      AppLocale.notifier.value = AppLocale.en;
      await pump(tester, NotificationsScreen(now: () => _now));
      tester.view.physicalSize = const Size(320, 640);
      await _settle(tester);
      await _shot(tester, 'notifications_en');
      expect(tester.takeException(), isNull);
    });

    testWidgets('the home bell has a dot only with something unread', (
      tester,
    ) async {
      // A regular guest's home would load car requests from the network.
      Session.roles = const [Session.vipRole];
      await pump(tester, const Scaffold(body: HomeScreen()));
      final bell = find.byWidgetPredicate(
        (w) => w is VipIcon && w.name == 'bell',
      );
      Finder dot() => find.descendant(
        of: find.ancestor(of: bell, matching: find.byType(Stack)).first,
        matching: find.byType(ScaleTransition),
      );
      expect(dot(), findsNothing);
      NotificationService.unread.value = 2;
      await tester.pump();
      expect(dot(), findsOneWidget);
      await tester.tap(bell);
      await _settle(tester);
      expect(find.byType(NotificationsScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  });
}

InboxNotification _entry(
  int id, {
  required int day,
  String title = 'تعليق جديد',
  String body = 'يوجد تعليق جديد على الطلب SR-2026-000041.',
  String type = 'T13',
  String entity = 'SupportRequest',
  int entityId = 41,
  bool isRead = false,
}) => InboxNotification(
  id: id,
  title: title,
  body: body,
  type: type,
  entityName: entity,
  entityId: entityId,
  isRead: isRead,
  createdAt: DateTime(2026, 12, day, 13, id),
);

/// The conversation only has to open here, not to load.
class _NoSupport implements SupportService {
  @override
  Future<SupportThread> thread(int id) async => throw StateError('offline');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeInbox implements NotificationService {
  bool offline = false;
  final read = <int>[];
  final pages = <int>[];
  List<InboxNotification> all = [
    _entry(4, day: 24),
    _entry(
      3,
      day: 24,
      title: 'تم اعتماد طلب النقل',
      body: 'تم تخصيص سيارة وسائق للطلب SR-2026-000041.',
      type: 'T03',
    ),
    _entry(
      2,
      day: 23,
      title: 'تغيير السائق',
      body: 'تم تغيير سائق السيارة أ ب ج 1234. السائق الجديد: سائق تجريبي.',
      type: 'CarDriverChanged',
      entity: 'Car',
      entityId: 2,
    ),
    _entry(
      1,
      day: 23,
      title: 'Accommodation request in review',
      body: 'Accommodation request SR-2026-000040 is under review.',
      type: 'A02',
      entityId: 40,
      isRead: true,
    ),
  ];

  void _check() {
    if (offline) throw StateError('offline');
  }

  @override
  Future<NotificationPage> page(int number) async {
    pages.add(number);
    _check();
    return (
      items: all.skip((number - 1) * 30).take(30).toList(),
      hasMore: number * 30 < all.length,
    );
  }

  @override
  Future<void> loadUnread() async {}

  @override
  Future<void> markRead(int id) async => read.add(id);

  @override
  Future<void> markAllRead() async {
    _check();
    all = [for (final n in all) n.read()];
  }
}

/// Some screens animate forever, so pumpAndSettle would never return.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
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
