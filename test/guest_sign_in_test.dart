import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/api/api_client.dart';
import 'package:vip_app/api/api_config.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/app/persona.dart';
import 'package:vip_app/screens/car_entry.dart';
import 'package:vip_app/screens/car_request_screen.dart';
import 'package:vip_app/screens/my_car_screen.dart';

/// Sign-in for both kinds of guest: a VIP loads `/api/vip-guests/me`, a
/// regular foreign guest loads `/api/guests/me`, and any other account
/// (staff, driver) is refused.
void main() {
  late HttpServer server;
  late List<String> roles;
  late List<String> paths;
  Object? accountId;

  setUp(() async {
    HttpOverrides.global = null;
    paths = [];
    accountId = null;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    ApiConfig.baseUrl = 'http://127.0.0.1:${server.port}';
    server.listen((req) async {
      await utf8.decodeStream(req);
      paths.add(req.uri.path);
      final Object? data = switch (req.uri.path) {
        '/api/auth/login' => {'accessToken': 'a', 'refreshToken': 'r'},
        '/api/auth/me' => {'id': accountId, 'roles': roles},
        '/api/vip-guests/me' => {
          'id': 1,
          'fullName': 'ضيف VIP',
          'userName': 'vipguest',
        },
        '/api/guests/me' => {
          'id': 2,
          'fullName': 'ضيف أجنبي',
          'userName': 'guestuser',
          'assignedCar': null,
        },
        '/api/companions/me' => {
          'companion': {
            'id': 4,
            'guestId': 9,
            'fullName': 'John Smith',
            'email': 'john@example.com',
            'phoneNumber': '+201000000020',
            'passportNumber': 'P7654321',
          },
          'visa': {'visaNumber': 'V99'},
        },
        _ => null,
      };
      req.response.statusCode = data == null ? 404 : 200;
      req.response.write(jsonEncode({'status': 'success', 'data': data}));
      await req.response.close();
    });
  });

  tearDown(() async {
    Session.clear();
    await server.close(force: true);
  });

  test(
    'a VIP guest loads the VIP profile and sees the permanent car',
    () async {
      roles = ['VipGuest'];
      await ApiClient.signIn('vipguest', 'pw');
      expect(paths, contains('/api/vip-guests/me'));
      expect(Session.isSignedIn, isTrue);
      expect(Persona.isVip, isTrue);
      expect(carEntryScreen(), isA<MyCarScreen>());
    },
  );

  test('a regular guest loads the guest profile and requests cars', () async {
    roles = ['Guest'];
    await ApiClient.signIn('guestuser', 'pw');
    expect(paths, contains('/api/guests/me'));
    expect(paths, isNot(contains('/api/vip-guests/me')));
    expect(Session.isSignedIn, isTrue);
    expect(Persona.isVip, isFalse);
    expect(Persona.username, 'guestuser');
    expect(carEntryScreen(), isA<CarRequestScreen>());
  });

  test('the account id is read as text or as a number', () async {
    roles = ['Guest'];
    for (final (id, read) in [('41', 41), (41, 41), ('not-a-number', null)]) {
      accountId = id;
      await ApiClient.signIn('guestuser', 'pw');
      expect(Session.isSignedIn, isTrue);
      expect(Session.userId, read);
    }
  });

  test('a companion loads only their own, and no passport is kept', () async {
    roles = ['Companion'];
    await ApiClient.signIn('john@example.com', 'pw');
    expect(paths.where((p) => p.endsWith('/me')), [
      '/api/auth/me',
      '/api/companions/me',
    ]);
    expect(Session.isSignedIn, isTrue);
    expect((Session.isCompanion, Session.isVip), (true, false));
    expect(Persona.username, 'john@example.com');
    // Not a guest's id.
    expect(Session.profile!.id, 0);
    for (final private in ['P7654321', 'V99']) {
      expect(Session.profileJson, isNot(contains(private)));
    }

    paths.clear();
    await ApiClient.catchUp();
    expect(paths, ['/api/auth/me', '/api/companions/me']);
    expect(Session.isCompanion, isTrue);
  });

  test('a staff or driver account is refused', () async {
    roles = ['Driver'];
    await expectLater(
      ApiClient.signIn('driveruser', 'pw'),
      throwsA(isA<ApiException>()),
    );
    expect(Session.isSignedIn, isFalse);
  });
}
