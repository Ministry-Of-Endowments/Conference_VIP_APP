import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vip_app/app/widgets.dart';

void main() {
  /// What the server says when the attendance is not confirmed (UAT-BR-02).
  const reason = 'لا يمكن إضافة خدمات لوجستية قبل تأكيد حضور الضيف.';

  setUpAll(() async {
    final loader = FontLoader('Almarai');
    for (final f in ['Almarai-Regular', 'Almarai-Bold', 'Almarai-ExtraBold']) {
      loader.addFont(rootBundle.load('assets/fonts/$f.ttf'));
    }
    await loader.load();
  });

  Future<void> show(WidgetTester tester, String message) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    showVipToast(context, message, icon: 'alert');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  double cardHeight(WidgetTester tester, String message) => tester
      .getSize(
        find
            .ancestor(of: find.text(message), matching: find.byType(Container))
            .first,
      )
      .height;

  testWidgets('a long reason is shown whole and stays longer', (tester) async {
    await show(tester, reason);
    final text = tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(reason), matching: find.byType(RichText)),
    );
    expect(text.maxLines, isNull);
    // More than one line on a small phone: one line used to cut it.
    expect(
      text.size.height,
      greaterThan(
        text.getFullHeightForCaret(const TextPosition(offset: 0)) * 1.5,
      ),
    );
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(milliseconds: 2100));
    expect(find.text(reason), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text(reason), findsNothing);
  });

  testWidgets('a short message keeps the 60-tall card', (tester) async {
    await show(tester, 'تم');
    expect(cardHeight(tester, 'تم'), 60);
    await tester.pump(const Duration(milliseconds: 2100));
    await tester.pump();
    expect(find.text('تم'), findsNothing);
  });
}
