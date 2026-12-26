import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vip_app/api/saved_session.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/main.dart';
import 'package:vip_app/screens/login_screen.dart';
import 'package:vip_app/screens/shell.dart';

/// Where the app opens. Apart from saved_session_test.dart, which uses real
/// connections: they do not mix with a widget test's clock.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    SavedSession.reset();
    Session.clear();
  });

  group('the app', () {
    Future<void> open(WidgetTester tester) async {
      Session.accessToken = 'a';
      Session.refreshToken = 'r';
      Session.roles = const [Session.guestRole];
      Session.profileJson = '{"id":1,"fullName":"ضيف","userName":"g"}';
      Session.profile = GuestProfile.fromJson(
        jsonDecode(Session.profileJson!) as Map<String, dynamic>,
      );
      await tester.runAsync(SavedSession.sync);
      SavedSession.reset();
      Session.clear();
      await tester.pumpWidget(const VipApp());
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      Session.clear();
      await tester.pump(const Duration(seconds: 40));
    }

    testWidgets('goes straight in when the guest is signed in', (tester) async {
      await open(tester);
      expect(find.byType(VipShell), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      await close(tester);
    });

    testWidgets('does so with the fingerprint on too', (tester) async {
      SharedPreferences.setMockInitialValues({'biometric_user': 'g'});
      await open(tester);
      expect(find.byType(VipShell), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      await close(tester);
    });
  });
}
