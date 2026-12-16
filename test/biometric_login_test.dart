import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vip_app/api/api_client.dart';
import 'package:vip_app/api/api_config.dart';
import 'package:vip_app/api/biometric_login.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/app/biometric_prompt.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/app/theme.dart';

/// A phone whose fingerprint check succeeds unless [error] is set.
class _FakePhone extends LocalAuthPlatform {
  List<BiometricType> enrolled = [BiometricType.strong];
  LocalAuthExceptionCode? error;
  int prompts = 0;

  @override
  Future<bool> authenticate({
    required String localizedReason,
    required Iterable<AuthMessages> authMessages,
    AuthenticationOptions options = const AuthenticationOptions(),
  }) async {
    prompts++;
    if (error != null) throw LocalAuthException(code: error!);
    return true;
  }

  @override
  Future<List<BiometricType>> getEnrolledBiometrics() async => enrolled;
}

void _signInAs(String user, {String token = 'token-1'}) {
  Session.accessToken = 'access';
  Session.refreshToken = token;
  Session.profile = GuestProfile.fromJson({
    'id': 1,
    'fullName': 'Guest',
    'userName': user,
  });
}

Widget _app() => MaterialApp(
  locale: AppLocale.en,
  supportedLocales: AppLocale.supported,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  builder: (_, child) => VipThemeScope(child: child!),
  home: Builder(
    builder: (context) => TextButton(
      onPressed: () => offerBiometricLogin(context),
      child: const Text('go'),
    ),
  ),
);

const _title = 'Turn on fingerprint sign-in?';

void main() {
  late _FakePhone phone;

  setUp(() {
    phone = _FakePhone();
    LocalAuthPlatform.instance = phone;
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    AppLocale.notifier.value = AppLocale.en;
    Session.clear();
  });

  Future<void> offer(WidgetTester tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
  }

  group('pop-up', () {
    testWidgets('turning it on keeps the token', (tester) async {
      _signInAs('guest');
      await offer(tester);
      expect(find.text(_title), findsOneWidget);

      await tester.tap(find.text('Turn on'));
      await tester.pumpAndSettle();
      expect(find.text(_title), findsNothing);
      expect(await BiometricLogin.isEnabled(), isTrue);
      expect(await BiometricLogin.canSignIn(), isTrue);
    });

    testWidgets('asks each guest only once', (tester) async {
      _signInAs('guest');
      await offer(tester);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(await BiometricLogin.isEnabled(), isFalse);

      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text(_title), findsNothing);

      _signInAs('other');
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text(_title), findsOneWidget);
    });

    testWidgets('stays away when no fingerprint is set up', (tester) async {
      phone.enrolled = [];
      _signInAs('guest');
      await offer(tester);
      expect(find.text(_title), findsNothing);

      // Asked later, once one is added.
      phone.enrolled = [BiometricType.strong];
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text(_title), findsOneWidget);
    });

    testWidgets('a refused fingerprint leaves it off', (tester) async {
      phone.error = LocalAuthExceptionCode.biometricLockout;
      _signInAs('guest');
      await offer(tester);
      await tester.tap(find.text('Turn on'));
      await tester.pumpAndSettle();
      expect(find.text(_title), findsOneWidget);
      expect(find.textContaining('Too many failed attempts'), findsOneWidget);
      expect(await BiometricLogin.isEnabled(), isFalse);
    });
  });

  group('sign-in', () {
    final l = lookupAppLocalizations(AppLocale.en);
    late HttpServer server;
    late List<String> validTokens;

    setUp(() async {
      HttpOverrides.global = null;
      validTokens = ['token-1'];
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      ApiConfig.baseUrl = 'http://127.0.0.1:${server.port}';
      server.listen((req) async {
        final body = await utf8.decodeStream(req);
        Object? data;
        if (req.uri.path == '/api/auth/refresh') {
          final token = (jsonDecode(body) as Map)['refreshToken'];
          if (validTokens.contains(token)) {
            data = {'accessToken': 'new', 'refreshToken': token};
          }
        } else if (req.uri.path == '/api/auth/me') {
          data = {
            'roles': ['VipGuest'],
          };
        } else {
          data = {'id': 1, 'fullName': 'Guest', 'userName': 'guest'};
        }
        req.response.statusCode = data == null ? 401 : 200;
        req.response.write(jsonEncode({'status': 'success', 'data': data}));
        await req.response.close();
      });
    });

    tearDown(() => server.close(force: true));

    test('restores the guest after the app restarts', () async {
      _signInAs('guest');
      await BiometricLogin.enable(l);
      Session.clear();

      expect(await BiometricLogin.signIn(l), BiometricResult.ok);
      expect(Session.isSignedIn, isTrue);
      expect(Session.accessToken, 'new');
    });

    test('a cancelled fingerprint does not sign in', () async {
      _signInAs('guest');
      await BiometricLogin.enable(l);
      Session.clear();
      phone.error = LocalAuthExceptionCode.userCanceled;

      expect(await BiometricLogin.signIn(l), BiometricResult.cancelled);
      expect(Session.isSignedIn, isFalse);
    });

    test('an ended token asks for the password, then works again', () async {
      _signInAs('guest');
      await BiometricLogin.enable(l);
      Session.clear();
      validTokens = ['token-2'];

      await expectLater(
        BiometricLogin.signIn(l),
        throwsA(
          isA<ApiException>().having((e) => e.message, 'message', l.bioExpired),
        ),
      );
      expect(Session.isSignedIn, isFalse);
      expect(await BiometricLogin.canSignIn(), isFalse);

      _signInAs('guest', token: 'token-2');
      await BiometricLogin.onPasswordSignIn();
      Session.clear();
      expect(await BiometricLogin.signIn(l), BiometricResult.ok);
    });

    test('another guest signing in forgets the first one', () async {
      _signInAs('guest');
      await BiometricLogin.enable(l);
      _signInAs('other', token: 'token-9');
      await BiometricLogin.onPasswordSignIn();
      expect(await BiometricLogin.canSignIn(), isFalse);
    });
  });
}
