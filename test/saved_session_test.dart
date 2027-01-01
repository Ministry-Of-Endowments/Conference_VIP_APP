import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vip_app/api/api_client.dart';
import 'package:vip_app/api/api_config.dart';
import 'package:vip_app/api/saved_session.dart';
import 'package:vip_app/api/session.dart';

/// The guest stays signed in between runs of the app, with the tokens in
/// secure storage only.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const storage = FlutterSecureStorage();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    SavedSession.reset();
    Session.clear();
  });
  tearDown(() {
    Session.clear();
    ApiConfig.baseUrl = ApiConfig.defaultBaseUrl;
  });

  group('with the server', () {
    late HttpServer server;
    late String validAccess;
    late bool active;
    late int refreshes;

    setUp(() async {
      HttpOverrides.global = null;
      validAccess = 'access-1';
      active = true;
      refreshes = 0;
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      ApiConfig.baseUrl = 'http://127.0.0.1:${server.port}';
      server.listen((req) async {
        await utf8.decodeStream(req);
        final known =
            active &&
            req.headers.value('authorization') == 'Bearer $validAccess';
        Object? data;
        switch (req.uri.path) {
          case '/api/auth/login':
            data = {'accessToken': 'access-1', 'refreshToken': 'refresh-1'};
          case '/api/auth/refresh':
            refreshes++;
            await Future<void>.delayed(const Duration(milliseconds: 40));
            if (active) {
              data = {'accessToken': validAccess, 'refreshToken': 'refresh-1'};
            }
          case '/api/auth/me':
            if (known) {
              data = {
                'id': '7',
                'roles': ['Guest'],
              };
            }
          case '/api/guests/me':
            if (known) data = {'id': 1, 'fullName': 'ضيف', 'userName': 'g'};
        }
        req.response.statusCode = data == null ? 401 : 200;
        req.response.write(jsonEncode({'status': 'success', 'data': data}));
        await req.response.close();
      });
      await ApiClient.signIn('g', 'pw');
      await SavedSession.sync();
    });
    tearDown(() => server.close(force: true));

    test('opens signed in again, with nothing in shared preferences', () async {
      final prefs = await SharedPreferences.getInstance();
      for (final k in prefs.getKeys()) {
        expect('${prefs.get(k)}', isNot(contains('access-1')));
        expect('${prefs.get(k)}', isNot(contains('refresh-1')));
      }
      expect(prefs.getKeys(), {'session_saved'});
      expect('${await storage.readAll()}', isNot(contains('pw')));

      Session.clear();
      expect(await SavedSession.restore(), isTrue);
      expect(Session.profile?.fullName, 'ضيف');
      expect(Session.isVip, isFalse);
      expect(Session.userId, 7);
      expect(
        (Session.accessToken, Session.refreshToken),
        ('access-1', 'refresh-1'),
      );
    });

    test('an expired access token is renewed once, and kept', () async {
      Session.clear();
      await SavedSession.restore();
      validAccess = 'access-2';
      await Future.wait([
        for (var i = 0; i < 6; i++) ApiClient.get('/api/guests/me'),
      ]);
      expect(refreshes, 1);
      await SavedSession.sync();
      Session.clear();
      await SavedSession.restore();
      expect(Session.accessToken, 'access-2');
    });

    test('a session the server ended is not kept', () async {
      final before = Session.ended.value;
      active = false;
      await ApiClient.catchUp();
      expect(Session.ended.value, before + 1);
      await SavedSession.sync();
      expect(await storage.readAll(), isEmpty);
      expect(await SavedSession.restore(), isFalse);
    });

    test('a refresh that ends after sign-out brings nothing back', () async {
      validAccess = 'access-2';
      final late = ApiClient.get('/api/guests/me')
          .then((_) => true, onError: (_) => false);
      while (refreshes == 0) {
        await Future<void>.delayed(const Duration(milliseconds: 2));
      }
      await SavedSession.forget();
      Session.clear();
      expect(await late, isFalse);
      await SavedSession.sync();
      expect(Session.accessToken, isNull);
      expect(await storage.readAll(), isEmpty);
    });

    test('offline it still opens, and stays signed in', () async {
      Session.clear();
      await server.close(force: true);
      expect(await SavedSession.restore(), isTrue);
      await ApiClient.catchUp();
      expect(Session.isSignedIn, isTrue);
    });

    test('a new install does not open as the guest before it', () async {
      Session.clear();
      // An iPhone deletes the preferences with the app, not the Keychain.
      SharedPreferences.setMockInitialValues({});
      expect(await storage.readAll(), isNotEmpty);
      expect(await SavedSession.restore(), isFalse);
      expect(await storage.readAll(), isEmpty);
    });

    test('a token does not go to another server', () async {
      Session.clear();
      ApiConfig.baseUrl = 'http://127.0.0.1:1';
      expect(await SavedSession.restore(), isFalse);
      expect(Session.accessToken, isNull);
    });
  });
}
