import 'package:flutter/material.dart';

import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';

/// Figma "25 · قارئ البحث · غامق" (node 17:631).
///
/// Demo reader: swipe or use the toolbar arrows to turn pages, double-tap the
/// page to enlarge the text. A gold bar in the toolbar shows reading progress
/// through the book, including how far down the current page you have read.
class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, this.title});

  /// Shown in the top bar (the book or paper being read). Defaults to the
  /// conference proceedings.
  final String? title;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  static const _total = 120;
  static const _navy = Color(0xFF182848);

  int _page = 3; // Figma opens on page 3
  bool _forward = true;
  bool _zoomed = false;
  double _scrolled = 0; // 0..1 down the current page
  bool _downloading = false;

  void _turn(int delta) {
    final next = (_page + delta).clamp(1, _total);
    if (next == _page) return;
    setState(() {
      _forward = delta > 0;
      _page = next;
      _scrolled = 0;
    });
  }

  Future<void> _download() async {
    if (_downloading) return;
    setState(() => _downloading = true);
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;
    setState(() => _downloading = false);
    showVipToast(context, context.l10n.readerDownloaded);
  }

  bool _onScroll(ScrollNotification n) {
    final max = n.metrics.maxScrollExtent;
    final v = max <= 0 ? 1.0 : (n.metrics.pixels / max).clamp(0.0, 1.0);
    if ((v - _scrolled).abs() > 0.01) setState(() => _scrolled = v);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final progress = ((_page - 1) + _scrolled) / _total;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Figma lattice: x 170, y −150, 340 square.
            const PositionedDirectional(
              start: -120,
              top: -150,
              child: LatticeBackground(size: 340, opacity: 0.5),
            ),
            Column(
              children: [
                VipTopBar(
                  title: widget.title ?? context.l10n.libraryFeaturedTitle,
                  trailing: PressScale(
                    onTap: _download,
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: VipColors.borderStrong),
                      ),
                      child: const VipIcon('b_download', size: 18),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    // Page at y 68 (6 below the bar), toolbar at y 690,
                    // button at y 766.
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      16,
                      6,
                      16,
                      24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: FadeSlideIn(child: _pageView())),
                        const SizedBox(height: 22),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 120),
                          child: _toolbar(progress),
                        ),
                        const SizedBox(height: 20),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 180),
                          child: GoldButton(
                            label: _downloading
                                ? context.l10n.readerDownloading
                                : context.l10n.readerDownload,
                            icon: 'b_download_dark',
                            onTap: _download,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pageView() {
    // RTL book: swipe right (finger moves left→right) goes forward and the
    // next page slides in from the left; an LTR book does the opposite.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final side = rtl ? 1.0 : -1.0;
    return GestureDetector(
      onDoubleTap: () => setState(() => _zoomed = !_zoomed),
      onHorizontalDragEnd: (d) {
        final v = (d.primaryVelocity ?? 0) * side;
        if (v > 250) _turn(1);
        if (v < -250) _turn(-1);
      },
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: VipColors.cream,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 24,
              spreadRadius: -6,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 380),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, anim) {
            final incoming = child.key == ValueKey(_page);
            final dir = (_forward ? -1.0 : 1.0) * side;
            final begin = Offset(incoming ? dir * 0.25 : -dir * 0.25, 0);
            return FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween(begin: begin, end: Offset.zero).animate(anim),
                child: child,
              ),
            );
          },
          child: _PageContent(
            key: ValueKey(_page),
            page: _page,
            zoomed: _zoomed,
            onScroll: _onScroll,
          ),
        ),
      ),
    );
  }

  Widget _toolbar(double progress) {
    return SizedBox(
      height: 56,
      child: VipCard(
        radius: 28,
        child: Stack(
          children: [
            PositionedDirectional(
              start: 15,
              top: 9,
              child: _RoundButton(icon: 'b_next', onTap: () => _turn(1)),
            ),
            PositionedDirectional(
              end: 15,
              top: 9,
              child: _RoundButton(icon: 'b_chev', onTap: () => _turn(-1)),
            ),
            PositionedDirectional(
              end: 0,
              start: 0,
              top: 17,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Text(
                  context.l10n.readerPageOf(
                    localDigits(_page),
                    localDigits(_total),
                  ),
                  key: ValueKey(_page),
                  textAlign: TextAlign.center,
                  style: body(size: 13, weight: FontWeight.w700),
                ),
              ),
            ),
            // Reading progress through the book.
            PositionedDirectional(
              end: 64,
              start: 64,
              bottom: 9,
              height: 2,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(1),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: ColoredBox(color: VipColors.borderSubtle),
                    ),
                    Positioned.fill(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: progress),
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.easeOutCubic,
                        builder: (context, v, _) => FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: v.clamp(0.0, 1.0),
                          child: const ColoredBox(color: VipColors.gold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, this.onTap});

  final String icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scale: 0.88,
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: VipColors.goldA(0.12),
          shape: BoxShape.circle,
        ),
        child: VipIcon(icon, size: 18, color: VipColors.goldAccent),
      ),
    );
  }
}

/// One cream page (Figma 358×600): title y 40, byline y 80, gold rule y 106,
/// body from y 128 with 32 side margins, page number 15 from the bottom.
class _PageContent extends StatelessWidget {
  const _PageContent({
    super.key,
    required this.page,
    required this.zoomed,
    required this.onScroll,
  });

  final int page;
  final bool zoomed;
  final bool Function(ScrollNotification) onScroll;

  static const _navy = _ReaderScreenState._navy;

  @override
  Widget build(BuildContext context) {
    final papers = _papersOf(context.l10n);
    final paper = papers[page % papers.length];
    final text = body(
      size: zoomed ? 15 : 12,
      color: VipColors.ink,
      height: 1.9,
    );
    return Stack(
      children: [
        Positioned.fill(
          child: NotificationListener<ScrollNotification>(
            onNotification: onScroll,
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(32, 40, 32, 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 40,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topCenter,
                      child: Text(
                        paper.$1,
                        style: display(size: 22, color: _navy),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 26,
                    child: Text(
                      paper.$2,
                      textAlign: TextAlign.center,
                      style: body(size: 12, color: _navy),
                    ),
                  ),
                  const Center(
                    child: SizedBox(
                      width: 80,
                      height: 1,
                      child: ColoredBox(color: VipColors.gold),
                    ),
                  ),
                  const SizedBox(height: 21),
                  for (final para in paper.$3) ...[
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 250),
                      style: text,
                      child: Text(para, textAlign: TextAlign.justify),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        ),
        PositionedDirectional(
          end: 0,
          start: 0,
          bottom: 15,
          child: Text(
            localDigits(page),
            textAlign: TextAlign.center,
            style: body(size: 11, color: _navy),
          ),
        ),
      ],
    );
  }
}

// Fictional demo papers (title, author · affiliation, paragraphs).
List<(String, String, List<String>)> _papersOf(AppLocalizations l) => [
  (
    l.readerPaper1Title,
    l.readerPaper1Byline,
    [l.readerPaper1Para1, l.readerPaper1Para2, l.readerPaper1Para3],
  ),
  (
    l.readerPaper2Title,
    l.readerPaper2Byline,
    [l.readerPaper2Para1, l.readerPaper2Para2, l.readerPaper2Para3],
  ),
  (
    l.readerPaper3Title,
    l.readerPaper3Byline,
    [l.readerPaper3Para1, l.readerPaper3Para2, l.readerPaper3Para3],
  ),
  (
    l.readerPaper4Title,
    l.readerPaper4Byline,
    [l.readerPaper4Para1, l.readerPaper4Para2, l.readerPaper4Para3],
  ),
];
