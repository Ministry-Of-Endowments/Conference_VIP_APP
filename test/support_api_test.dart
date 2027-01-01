import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/api/api_client.dart';
import 'package:vip_app/api/api_config.dart';
import 'package:vip_app/api/car_requests.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/api/support_live.dart';
import 'package:vip_app/api/support_requests.dart';

/// Support requests (/api/support-requests) as the app sends and reads them,
/// against a local server that answers as the integration guide says.
void main() {
  late HttpServer server;
  late List<({String method, String path, String body, HttpHeaders headers})>
  calls;
  late List<WebSocket> sockets;
  late List<Map<String, dynamic>> hub;
  (int, Map<String, dynamic>)? refusal;
  late bool expired;

  final service = ApiSupportService();

  Map<String, dynamic> details() => {
    'id': 41,
    'requestNumber': 'SR-2026-000041',
    'requesterId': 12,
    'requesterName': 'Guest Example',
    'createdById': 18,
    'createdByName': 'Guest Example',
    'type': 'Transportation',
    'status': 'Approved',
    'subject': 'Airport transfer',
    'description': 'One car',
    // Sent without a zone: UTC.
    'createdAt': '2026-12-23T08:00:00',
    'rowVersion': 'AAAAAAAAB9E=',
    'latestVisibleComment': {
      'id': 7,
      'authorId': 4,
      'authorName': 'Ops',
      'content': 'On the way',
      'createdAt': '2026-12-23T08:10:00',
    },
    'publicCarRequestId': 15,
    'transportation': {
      'destination': 'Cairo Airport',
      'startAt': '2026-12-24T09:00:00',
      'endAt': null,
      'operationsReply': 'Assigned',
    },
  };

  Object? answer(String method, String path) => switch ((method, path)) {
    (_, '/api/auth/login') => {'accessToken': 'a', 'refreshToken': 'r'},
    (_, '/api/auth/refresh') => {'accessToken': 'b', 'refreshToken': 'r'},
    (_, '/api/auth/me') => {
      'id': 18,
      'roles': ['Guest'],
    },
    (_, '/api/guests/me') => {'id': 12, 'fullName': 'Guest Example'},
    (_, '/api/support-requests/lookups/types') => [
      {'code': 'Transportation', 'isAvailableForCreation': true},
      {'code': 'Accommodation', 'isAvailableForCreation': false},
      {'code': 'SomethingNew', 'isAvailableForCreation': true},
    ],
    (_, '/api/support-requests/my-requests') => {
      'items': [
        {...details(), 'id': 40, 'createdAt': '2026-12-20T08:00:00'},
        details(),
      ],
    },
    ('GET', '/api/support-requests/41/comments') => [
      details()['latestVisibleComment'],
      {
        'id': 8,
        'authorId': 4,
        'content': 'staff only',
        'isInternal': true,
        'createdAt': '2026-12-23T08:11:00',
      },
    ],
    ('GET', '/api/support-requests/41/attachments') => [
      {
        'id': 3,
        'supportRequestId': 41,
        'uploadedById': 18,
        'originalFileName': 'ticket.pdf',
        'createdAt': '2026-12-23T08:12:00',
      },
    ],
    ('GET', '/api/support-requests/41/history') => [
      {
        'previousStatus': null,
        'newStatus': 'Pending',
        'changedAt': '2026-12-23T08:00:00',
      },
      {
        'previousStatus': 'Pending',
        'newStatus': 'Approved',
        'changedAt': '2026-12-23T08:20:00',
      },
    ],
    ('GET', '/api/car-requests/me/15') => {
      'id': 15,
      'statusCode': 'Approved',
      'carId': 2,
      'carModel': 'Camry',
      'etaAt': '2026-12-24T08:50:00',
    },
    ('GET', '/api/notifications') => {
      'items': [
        {'id': 88, 'entityName': 'SupportRequest', 'entityId': 41},
        {'id': 89, 'entityName': 'SupportRequest', 'entityId': 41},
        {'id': 90, 'entityName': 'SupportRequest', 'entityId': 40},
        {'id': 91, 'entityName': 'Other', 'entityId': 41},
      ],
    },
    _ => details(),
  };

  setUp(() async {
    HttpOverrides.global = null;
    calls = [];
    sockets = [];
    hub = [];
    refusal = null;
    expired = false;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    ApiConfig.baseUrl = 'http://127.0.0.1:${server.port}';
    server.listen((req) async {
      if (req.uri.path == '/hubs/support-requests') {
        expect(req.uri.queryParameters['access_token'], isNotEmpty);
        final socket = await WebSocketTransformer.upgrade(req);
        sockets.add(socket);
        socket.listen((data) {
          for (final r in '$data'.split('\x1e').where((r) => r.isNotEmpty)) {
            final m = jsonDecode(r) as Map<String, dynamic>;
            hub.add(m);
            if (m['protocol'] == 'json') socket.add('{}\x1e');
          }
        });
        return;
      }
      final body = await latin1.decodeStream(req);
      calls.add((
        method: req.method,
        path: req.uri.toString(),
        body: body,
        headers: req.headers,
      ));
      final path = req.uri.path;
      if (expired && req.headers.value('authorization') == 'Bearer a') {
        req.response.statusCode = 401;
        req.response.write('{}');
      } else if (refusal != null && req.method == 'POST') {
        req.response.statusCode = refusal!.$1;
        req.response.write(jsonEncode(refusal!.$2));
      } else {
        req.response.headers.contentType = ContentType.json;
        req.response.write(
          jsonEncode({'status': 'success', 'data': answer(req.method, path)}),
        );
      }
      await req.response.close();
    });
    await ApiClient.signIn('guest', 'pw');
    calls.clear();
  });

  tearDown(() async {
    SupportLive.stop();
    SupportService.unread.value = const {};
    SupportService.types.value = SupportType.values.toSet();
    Session.clear();
    for (final s in sockets) {
      unawaited(s.close());
    }
    await server.close(force: true);
  });

  Future<void> until(bool Function() done) async {
    for (var i = 0; i < 400 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(done(), isTrue);
  }

  test('reads the list newest first, in Cairo time', () async {
    final list = await service.myRequests();
    expect(list.map((r) => r.id), [41, 40]);
    expect(list.first.createdAt, DateTime(2026, 12, 23, 10));
    expect(list.first.type, SupportType.transportation);
    expect(list.first.status, SupportStatus.approved);
  });

  test('offers only the types the server takes', () async {
    await service.loadTypes();
    expect(SupportService.types.value, {SupportType.transportation});
  });

  test('reads a thread with its car, and nothing internal', () async {
    final t = await service.thread(41);
    expect(t.comments.map((c) => c.content), ['On the way']);
    expect(t.details.isMine(t.comments.single), isFalse);
    // An older server sends no roles.
    expect(t.comments.single.authorRoles, isEmpty);
    expect(
      SupportComment.fromJson(const {
        'authorRoles': ['Coordinator', 'CarOfficer'],
      }).authorRoles,
      ['Coordinator', 'CarOfficer'],
    );
    expect(t.attachments.single.isImage, isFalse);
    expect(t.details.isAuthor(18, ''), isTrue);
    expect(t.steps.map((s) => s.isFirst), [true, false]);
    // The car comes by the car request's own id.
    expect(t.car?.car?.model, 'Camry');
    expect(t.car?.eta, const DayTime(10, 50));
    expect(t.details.trip?.start, DateTime(2026, 12, 24, 11));
    expect(t.details.byStaff, isFalse);
  });

  test('sends a request with its key', () async {
    final body = supportBody(
      SupportType.accommodation,
      '  Late check-out\nUntil 4 PM ',
    );
    expect(body, {
      'type': 'Accommodation',
      'subject': 'Late check-out',
      'description': 'Late check-out\nUntil 4 PM',
    });
    await service.create(body, 'key-12345678');
    final call = calls.single;
    expect((call.method, call.path), ('POST', '/api/support-requests'));
    expect(call.headers.value('idempotency-key'), 'key-12345678');
    expect(jsonDecode(call.body), body);
  });

  test('sends a car request with its trip in UTC', () {
    final body = carBody(
      const CarRequestDraft(
        pickup: 'Hotel',
        destination: 'Airport',
        mapsLink: 'https://maps.app.goo.gl/x',
        start: DayTime(12, 0),
      ),
      DateTime(2027, 1, 26, 9),
      subject: 'Car to Airport',
    );
    expect(body['type'], 'Transportation');
    expect(body['description'], 'Car to Airport');
    expect(body['startAt'], '2027-01-26T10:00:00.000Z');
    expect(body['pickupLocationName'], 'Hotel');
    expect(body.containsKey('endAt'), isFalse);
  });

  test('a subject is never longer than the server takes', () {
    final body = supportBody(SupportType.general, '😀' * 300);
    expect((body['subject'] as String).length, lessThanOrEqualTo(80));
    expect((body['subject'] as String).runes.first, '😀'.runes.first);
  });

  test('the key stays for a retry and changes with the text', () {
    final key = SendKey();
    final first = key.of({'content': 'a'});
    expect(first.length, inInclusiveRange(8, 100));
    expect(key.of({'content': 'a'}), first);
    expect(key.of({'content': 'b'}), isNot(first));
    final second = key.of({'content': 'b'});
    key.reset();
    expect(key.of({'content': 'b'}), isNot(second));
  });

  test('uploads a file, again after the token expired', () async {
    expired = true;
    final file = SupportFile(
      'ticket.pdf',
      Uint8List.fromList(utf8.encode('%PDF-1.7 x')),
    );
    await service.attach(41, file);
    final uploads = calls.where((c) => c.path.endsWith('/attachments'));
    expect(uploads.length, 2);
    final sent = uploads.last;
    expect(sent.headers.value('authorization'), 'Bearer b');
    expect(sent.headers.contentType?.mimeType, 'multipart/form-data');
    expect(sent.headers.value('idempotency-key'), file.key);
    expect(sent.body, contains('name="file"; filename="ticket.pdf"'));
    expect(sent.body, contains('content-type: application/pdf'));
    expect(sent.body, contains('%PDF-1.7 x'));
    expect(sent.body, contains('name="isInternal"'));
  });

  test('a file is named after what it holds', () {
    final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]);
    expect(SupportFile('a.JPEG', jpeg).name, 'a.JPEG');
    expect(SupportFile('a.webp', jpeg).name, 'a.jpg');
    expect(SupportFile('photo', jpeg).name, 'photo.jpg');
    expect(SupportFile('a.pdf', jpeg).contentType, 'image/jpeg');
    expect(SupportFile('a.pdf', Uint8List(9)).contentType, isNull);
  });

  test('cancels with the row version, and tells the codes apart', () async {
    final d = await service.details(41);
    await service.cancel(d);
    expect(calls.last.path, '/api/support-requests/41/cancel');
    expect(jsonDecode(calls.last.body), {'rowVersion': 'AAAAAAAAB9E='});

    refusal = (
      409,
      {
        'status': 'error',
        'message': 'فشل',
        'errors': ['SUPPORT_REQUEST_CONCURRENCY_CONFLICT', 'تم تعديل الطلب.'],
      },
    );
    await expectLater(
      service.cancel(d),
      throwsA(
        isA<ApiException>()
            .having((e) => e.codes, 'codes', [
              'SUPPORT_REQUEST_CONCURRENCY_CONFLICT',
            ])
            .having((e) => e.message, 'message', 'تم تعديل الطلب.'),
      ),
    );
  });

  test('counts unread by request and marks one read', () async {
    await service.loadUnread();
    expect(SupportService.unread.value, {
      41: [88, 89],
      40: [90],
    });
    calls.clear();
    await service.markRead(41);
    expect(calls.where((c) => c.method == 'POST').map((c) => c.path).toSet(), {
      '/api/notifications/88/read',
      '/api/notifications/89/read',
    });
    expect(SupportService.unread.value.keys, [40]);
  });

  test('live: subscribes, hears a change, and comes back', () async {
    final delays = SupportLive.retryAfter;
    SupportLive.retryAfter = const [Duration(milliseconds: 10)];
    addTearDown(() => SupportLive.retryAfter = delays);
    var changes = 0;
    void count() => changes++;
    SupportService.changes.addListener(count);
    addTearDown(() => SupportService.changes.removeListener(count));

    Iterable<String> targets() =>
        hub.map((m) => m['target']).whereType<String>();

    SupportLive.watch(41);
    addTearDown(() => SupportLive.unwatch(41));
    SupportLive.start();
    await until(() => targets().length == 2);
    expect(targets(), ['SubscribeMyLists', 'SubscribeRequest']);
    expect(hub.last['arguments'], [41]);
    expect(changes, 0);

    sockets.last.add(
      '{"type":6}\x1e'
      '{"type":1,"target":"supportRequestEvent",'
      '"arguments":[{"supportRequestId":41}]}\x1e',
    );
    await until(() => changes == 1);

    // Dropped: it subscribes again and loads what it missed.
    await sockets.last.close();
    await until(() => sockets.length == 2 && targets().length == 4);
    await until(() => changes == 2);

    SupportLive.stop();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(sockets.length, 2);
  });
}
