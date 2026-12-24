import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/app/locale.dart';
import 'package:vip_app/app/opens_to.dart';
import 'package:vip_app/app/widgets.dart';

void main() {
  final nav = GlobalKey<NavigatorState>();
  var built = 0;

  setUp(() => built = 0);

  Future<void> pump(
    WidgetTester tester, {
    bool still = false,
    bool plate = false,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    Widget page(double top) => Scaffold(
      body: Padding(
        padding: EdgeInsets.only(top: top),
        child: _Counted(
          onInit: () => built++,
          child: plate ? const CarPlateHero('1234') : const Text('page'),
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        locale: AppLocale.ar,
        supportedLocales: AppLocale.supported,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: child!,
        ),
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomRight,
            child: SizedBox(
              width: 170,
              height: 150,
              child: OpensTo(
                page: () => page(100),
                showsPlate: plate,
                child: Column(
                  children: [
                    const Text('card'),
                    if (plate) const CarPlateHero('1234', width: 132),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  double shown(WidgetTester tester) => tester
      .widget<Opacity>(
        find
            .descendant(
              of: find.byType(OpensTo, skipOffstage: false),
              matching: find.byType(Opacity, skipOffstage: false),
              skipOffstage: false,
            )
            .first,
      )
      .opacity;

  Rect shape(WidgetTester tester) => tester
      .widgetList<ClipRRect>(find.byType(ClipRRect))
      .firstWhere((c) => c.clipper != null)
      .clipper!
      .getClip(const Size(390, 844))
      .outerRect;

  testWidgets('grows from the card to the whole screen, and back', (
    tester,
  ) async {
    await pump(tester);
    final card = tester.getRect(find.byType(OpensTo));
    await tester.tap(find.text('card'));
    // Never neither: the card stays until the growing shape is there.
    await tester.pump();
    expect(find.byType(ClipRRect), findsNothing);
    expect(shown(tester), 1);
    await tester.pump(const Duration(milliseconds: 1));
    expect(shape(tester).width, closeTo(card.width, 1));
    expect(shape(tester).top, closeTo(card.top, 2));
    expect(shown(tester), 0);

    await tester.pump(const Duration(milliseconds: 200));
    expect(shape(tester).width, inExclusiveRange(card.width, 390));
    await tester.pumpAndSettle();
    expect(shape(tester), const Rect.fromLTWH(0, 0, 390, 844));
    // The page is one and the same all the way.
    expect(built, 1);

    nav.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.text('page'), findsNothing);
    expect(shown(tester), 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('comes back when closed half way, and opens again', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('card'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    nav.currentState!.pop();
    await tester.pumpAndSettle();
    expect(shown(tester), 1);

    await tester.tap(find.text('card'));
    await tester.pumpAndSettle();
    expect(find.text('page'), findsOneWidget);
  });

  testWidgets('the card is back when its screen is removed, not closed', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('card'));
    await tester.pumpAndSettle();
    nav.currentState!.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const Scaffold()),
      (r) => r.isFirst,
    );
    await tester.pumpAndSettle();
    nav.currentState!.pop();
    await tester.pumpAndSettle();
    expect(shown(tester), 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('two quick taps open one screen', (tester) async {
    await pump(tester);
    await tester.tap(find.text('card'));
    await tester.tap(find.text('card'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(built, 1);
  });

  testWidgets('the plate flies to its place while the card grows', (
    tester,
  ) async {
    await pump(tester, plate: true);
    await tester.tap(find.text('card'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(CarPlate)).dy, 100);
    nav.currentState!.pop();
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(CarPlate)).width, 132);
    expect(tester.takeException(), isNull);
  });

  testWidgets('only fades with reduced motion', (tester) async {
    await pump(tester, still: true);
    await tester.tap(find.text('card'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(shown(tester), 1);
    expect(tester.getTopLeft(find.byType(_Counted)), const Offset(0, 100));
    await tester.pumpAndSettle();
    expect(find.text('page'), findsOneWidget);
  });
}

class _Counted extends StatefulWidget {
  const _Counted({required this.onInit, required this.child});

  final VoidCallback onInit;
  final Widget child;

  @override
  State<_Counted> createState() => _CountedState();
}

class _CountedState extends State<_Counted> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
