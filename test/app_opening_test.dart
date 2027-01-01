import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vip_app/api/saved_session.dart';
import 'package:vip_app/api/session.dart';
import 'package:vip_app/api/support_requests.dart';
import 'package:vip_app/app/theme.dart';
import 'package:vip_app/app/widgets.dart';
import 'package:vip_app/main.dart';
import 'package:vip_app/screens/login_screen.dart';
import 'package:vip_app/screens/shell.dart';
import 'package:vip_app/screens/support_screen.dart';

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

    testWidgets('light and dark mode are switched on Home', (tester) async {
      AppTheme.notifier.value = ThemeMode.dark;
      addTearDown(() => AppTheme.notifier.value = ThemeMode.system);
      await open(tester);
      final mode = find.byKey(const ValueKey('home-mode'));
      String icon() => tester
          .widget<VipIcon>(
            find.descendant(of: mode, matching: find.byType(VipIcon)),
          )
          .name;
      await AppTheme.set(ThemeMode.dark);
      await tester.pump();
      await tester.tap(mode);
      await tester.pump(const Duration(milliseconds: 400));
      expect(AppTheme.notifier.value, ThemeMode.light);
      expect(icon(), 'moon');
      await tester.tap(mode);
      await tester.pump(const Duration(milliseconds: 400));
      expect(AppTheme.notifier.value, ThemeMode.dark);
      expect(icon(), 'sun');
      await close(tester);
    });

    testWidgets('the Support tab says what is unread and opens', (
      tester,
    ) async {
      await open(tester);
      final badge = find.byKey(const ValueKey('support-unread'));
      // IndexedStack keeps the other tabs offstage, which find skips.
      expect(find.byType(SupportScreen), findsNothing);
      SupportService.unread.value = const {};
      await tester.pump();
      expect(badge, findsNothing);
      SupportService.unread.value = const {
        7: [1],
      };
      await tester.pump();
      expect(badge, findsOneWidget);

      await tester.tap(badge);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(SupportScreen), findsOneWidget);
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
