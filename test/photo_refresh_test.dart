import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/api/api_client.dart';
import 'package:vip_app/api/api_config.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/app/person_photo.dart';

/// Staff can replace a photo without changing its id or link (UAT-BR-01), so
/// a profile reload brings the photos again even when its JSON is the same.
void main() {
  late HttpServer server;
  late Map<String, dynamic> me;

  /// What each photo link answers now; a missing one answers 404.
  late Map<String, List<int>> files;

  // Two different 1x1 PNGs.
  final first = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
  );
  final second = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
  );

  setUp(() async {
    HttpOverrides.global = null;
    files = {'/guest.png': first, '/driver.png': first};
    me = {
      'id': 1,
      'fullName': 'ضيف VIP',
      'photoDownloadUrl': '/guest.png',
      'assignedCar': {'id': 1, 'driverPhotoDownloadUrl': '/driver.png'},
    };
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    ApiConfig.baseUrl = 'http://127.0.0.1:${server.port}';
    server.listen((req) async {
      await utf8.decodeStream(req);
      final path = req.uri.path;
      final data = switch (path) {
        '/api/auth/login' => {'accessToken': 'a', 'refreshToken': 'r'},
        '/api/auth/me' => {
          'roles': ['VipGuest'],
        },
        '/api/vip-guests/me' => me,
        _ => null,
      };
      if (data != null) {
        req.response.write(jsonEncode({'status': 'success', 'data': data}));
      } else if (files[path] case final bytes?) {
        req.response.add(bytes);
      } else {
        req.response.statusCode = 404;
      }
      await req.response.close();
    });
  });

  tearDown(() async {
    Session.clear();
    await server.close(force: true);
  });

  Future<void> until(bool Function() done) async {
    for (var i = 0; i < 200 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(done(), isTrue, reason: 'timed out');
  }

  Future<void> signIn() async {
    await ApiClient.signIn('vipguest', 'pw');
    await until(
      () => Session.photo.value != null && Session.driverPhoto.value != null,
    );
  }

  bool same(List<int>? a, List<int> b) =>
      a != null && base64Encode(a) == base64Encode(b);

  test('photos replaced behind the same links show after a reload', () async {
    await signIn();
    files = {'/guest.png': second, '/driver.png': second};
    expect(await ApiClient.reloadProfile(), isFalse);
    await until(
      () =>
          same(Session.photo.value, second) &&
          same(Session.driverPhoto.value, second),
    );
  });

  test('the guest photo loads again when the profile changed too', () async {
    await signIn();
    files['/guest.png'] = second;
    me = {...me, 'fullName': 'اسم جديد'};
    expect(await ApiClient.reloadProfile(), isTrue);
    await until(() => same(Session.photo.value, second));
  });

  test('a photo that fails to load keeps the one shown', () async {
    await signIn();
    files = {'/driver.png': second};
    await ApiClient.reloadProfile();
    await until(() => same(Session.driverPhoto.value, second));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(same(Session.photo.value, first), isTrue);
  });

  test('a removed photo goes back to the initial', () async {
    await signIn();
    me = {...me}..remove('photoDownloadUrl');
    await ApiClient.reloadProfile();
    await until(() => Session.photo.value == null);
  });

  testWidgets('a photo on screen loads again with the profile', (tester) async {
    List<int>? shown() {
      final image = tester.widgetList<Image>(find.byType(Image)).firstOrNull;
      return (image?.image as MemoryImage?)?.bytes;
    }

    Future<void> untilShown(List<int> bytes) async {
      for (var i = 0; i < 200 && !same(shown(), bytes); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await tester.pump();
      }
      expect(same(shown(), bytes), isTrue);
    }

    await tester.runAsync(() async {
      await signIn();
      await tester.pumpWidget(
        const MaterialApp(
          home: PersonPhoto(url: '/driver.png', name: 'سائق'),
        ),
      );
      await untilShown(first);
      files['/driver.png'] = second;
      await ApiClient.reloadProfile();
      await untilShown(second);
    });
  });
}
