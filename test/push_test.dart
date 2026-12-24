import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vip_app/api/api_client.dart';
import 'package:vip_app/api/api_config.dart';
import 'package:vip_app/api/notifications.dart';
import 'package:vip_app/api/push.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/app/locale.dart';

class _FakeSource implements PushSource {
  bool allowed = true;
  int deleted = 0;
  final refreshes = StreamController<String>.broadcast();

  @override
  Future<bool> requestPermission() async => allowed;
  @override
  Future<String?> getToken() async => 'first-device-token';
  @override
  Future<void> deleteToken() async => deleted++;
  @override
  Stream<String> get onTokenRefresh => refreshes.stream;
}

/// Registering this phone for notifications (`/api/device-tokens`).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HttpServer server;
  late _FakeSource source;
  late List<(String, Map<String, dynamic>)> calls;
  late bool refuseDelete;

  Future<void> until(bool Function() done) async {
    for (var i = 0; i < 200 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(done(), isTrue);
  }

  setUp(() async {
    HttpOverrides.global = null;
    SharedPreferences.setMockInitialValues({});
    AppLocale.notifier.value = AppLocale.ar;
    calls = [];
    refuseDelete = false;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    ApiConfig.baseUrl = 'http://127.0.0.1:${server.port}';
    server.listen((req) async {
      final text = await utf8.decodeStream(req);
      Map<String, dynamic> data = const {};
      switch (req.uri.path) {
        case '/api/auth/login':
          data = {'accessToken': 'a', 'refreshToken': 'r'};
        case '/api/auth/me':
          data = {
            'roles': ['Guest'],
          };
        case '/api/guests/me':
          data = {'id': 1, 'fullName': 'Guest'};
        case '/api/device-tokens':
          expect(req.headers.value('authorization'), 'Bearer a');
          calls.add((req.method, jsonDecode(text) as Map<String, dynamic>));
          if (req.method == 'DELETE' && refuseDelete) {
            req.response.statusCode = 500;
          }
      }
      req.response.write(jsonEncode({'status': 'success', 'data': data}));
      await req.response.close();
    });
    source = _FakeSource();
    Push.use(source);
    await ApiClient.signIn('guest', 'pw');
  });

  tearDown(() async {
    Push.use(null);
    Push.openedRequest.value = null;
    Push.openedTopic.value = null;
    Session.clear();
    await server.close(force: true);
  });

  test('registers the phone after sign-in, in the app language', () async {
    await Push.start();
    final (method, body) = calls.single;
    expect(method, 'POST');
    expect(body['token'], 'first-device-token');
    expect(body['platform'], 'Android');
    expect(body['language'], 'ar');
    expect(body['installationId'], hasLength(32));
  });

  test('sends nothing when the guest does not allow notifications', () async {
    source.allowed = false;
    await Push.start();
    source.refreshes.add('second-device-token');
    await pumpEventQueue();
    expect(calls, isEmpty);
  });

  test('a new token or language registers again, same install', () async {
    await Push.start();
    source.refreshes.add('second-device-token');
    await until(() => calls.length == 2);
    AppLocale.notifier.value = AppLocale.en;
    await until(() => calls.length == 3);
    expect(calls[1].$2['token'], 'second-device-token');
    expect(calls[2].$2['token'], 'second-device-token');
    expect(calls[2].$2['language'], 'en');
    expect(calls.map((c) => c.$2['installationId']).toSet(), hasLength(1));
  });

  test('signing out removes the phone and registers no more', () async {
    await Push.start();
    await Push.stop();
    expect(calls.last.$1, 'DELETE');
    expect(calls.last.$2['token'], 'first-device-token');
    expect(source.deleted, 0);
    source.refreshes.add('second-device-token');
    await pumpEventQueue();
    expect(calls, hasLength(2));
  });

  test('drops the token when the server cannot remove it', () async {
    await Push.start();
    refuseDelete = true;
    await Push.stop();
    expect(source.deleted, 1);
  });

  test('drops the token when the server ends the session', () async {
    await Push.start();
    Session.ended.value++;
    await pumpEventQueue();
    expect(source.deleted, 1);
  });

  test('a tap keeps the request of any type to open', () {
    Push.opened({'type': 'other'});
    expect(Push.openedRequest.value, isNull);
    Push.opened({'supportRequestId': '7', 'requestType': 'Accommodation'});
    expect(Push.openedRequest.value, 7);
    // The support id, never the car request's own number.
    Push.opened({'supportRequestId': '8', 'publicCarRequestId': '12'});
    expect(Push.openedRequest.value, 8);
    expect(Push.openedTopic.value, isNull);

    // As AccommodationNotifier sends it.
    Push.opened({
      'type': 'AccommodationAssigned',
      'entityName': 'GuestAccommodation',
      'entityId': '1',
    });
    expect(Push.openedTopic.value, NoticeTopic.stay);
    expect(Push.openedRequest.value, 8);
  });
}
