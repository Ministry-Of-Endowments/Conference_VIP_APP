import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/api/api_client.dart';
import 'package:vip_app/api/api_config.dart';
import 'package:vip_app/api/session.dart';

/// Reloading the profile after sign-in (Mini-SRS: car data updates on any
/// change) and ending the session when the server refuses it (FR-GST-11,
/// BR-GST-05: an apologising or disabled guest is blocked at once).
void main() {
  late HttpServer server;

  /// What `/api/vip-guests/me` answers now.
  late Map<String, dynamic> me;

  /// Whether the account is still active: when not, every authorized call
  /// and every refresh gets 401, as the backend does.
  late bool active;
  late int refreshes;

  setUp(() async {
    HttpOverrides.global = null;
    active = true;
    refreshes = 0;
    me = {
      'id': 1,
      'fullName': 'ضيف VIP',
      'userName': 'vipguest',
      'assignedCar': {'id': 1, 'model': 'Camry', 'driverName': 'سائق أول'},
    };
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    ApiConfig.baseUrl = 'http://127.0.0.1:${server.port}';
    server.listen((req) async {
      await utf8.decodeStream(req);
      Object? data;
      switch (req.uri.path) {
        case '/api/auth/login':
          data = {'accessToken': 'a', 'refreshToken': 'r'};
        case '/api/auth/refresh':
          refreshes++;
          if (active) data = {'accessToken': 'a2', 'refreshToken': 'r'};
        case '/api/auth/me':
          if (active) {
            data = {
              'roles': ['VipGuest'],
            };
          }
        case '/api/vip-guests/me':
          if (active) data = me;
      }
      req.response.statusCode = data == null ? 401 : 200;
      req.response.write(
        jsonEncode({
          'status': data == null ? 'error' : 'success',
          'data': data,
        }),
      );
      await req.response.close();
    });
    await ApiClient.signIn('vipguest', 'pw');
  });

  tearDown(() async {
    Session.clear();
    await server.close(force: true);
  });

  test('a reload with the same data changes nothing', () async {
    final before = Session.changes.value;
    expect(await ApiClient.reloadProfile(), isFalse);
    expect(Session.changes.value, before);
  });

  test('a new driver shows after a reload', () async {
    final before = Session.changes.value;
    me = {
      ...me,
      'assignedCar': {'id': 1, 'model': 'Camry', 'driverName': 'سائق ثان'},
    };
    expect(await ApiClient.reloadProfile(), isTrue);
    expect(Session.changes.value, before + 1);
    expect(Session.profile?.assignedCar?.driverNameAr, 'سائق ثان');
  });

  test('a disabled account ends the session at the next call', () async {
    final before = Session.ended.value;
    active = false;

    await expectLater(
      ApiClient.reloadProfile(),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'code', 401)),
    );

    expect(refreshes, 1);
    expect(Session.isSignedIn, isFalse);
    expect(Session.refreshToken, isNull);
    expect(Session.ended.value, before + 1);
  });

  test('a signed-out app does not report an ended session', () async {
    Session.clear();
    final before = Session.ended.value;
    active = false;
    expect(await ApiClient.reloadProfile(), isFalse);
    expect(Session.ended.value, before);
  });
}
