import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vip_app/app/theme.dart';

class _Swatch extends StatefulWidget {
  const _Swatch();

  @override
  State<_Swatch> createState() => _SwatchState();
}

class _SwatchState extends State<_Swatch> {
  int taps = 0;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => setState(() => taps++),
    child: ColoredBox(
      color: VipColors.bgBase,
      child: Text('$taps', textDirection: TextDirection.ltr),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppTheme.notifier.value = ThemeMode.system;
  });

  Color shown(WidgetTester t) => t
      .widget<ColoredBox>(
        find.descendant(
          of: find.byType(_Swatch),
          matching: find.byType(ColoredBox),
        ),
      )
      .color;

  testWidgets('switching repaints const widgets and keeps their state', (
    tester,
  ) async {
    AppTheme.notifier.value = ThemeMode.dark;
    await tester.pumpWidget(const VipThemeScope(child: _Swatch()));
    await tester.tap(find.byType(_Swatch));
    await tester.pump();
    expect(shown(tester), VipPalette.dark.bgBase);

    await AppTheme.toggle();
    await tester.pump();
    expect(shown(tester), VipPalette.light.bgBase);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('follows the phone until the guest chooses', (tester) async {
    final phone = tester.platformDispatcher;
    addTearDown(phone.clearAllTestValues);
    phone.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpWidget(const VipThemeScope(child: _Swatch()));
    expect(shown(tester), VipPalette.dark.bgBase);

    phone.platformBrightnessTestValue = Brightness.light;
    await tester.pump();
    expect(shown(tester), VipPalette.light.bgBase);

    await AppTheme.set(ThemeMode.light);
    phone.platformBrightnessTestValue = Brightness.dark;
    await tester.pump();
    expect(shown(tester), VipPalette.light.bgBase);

    await AppTheme.load();
    expect(AppTheme.notifier.value, ThemeMode.light);
  });
}
