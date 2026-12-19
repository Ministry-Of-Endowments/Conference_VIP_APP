import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'certificate_screen.dart';
import 'honorees_screen.dart';
import 'recommendations_screen.dart';
import 'reader_screen.dart';

/// Figma "12 · المكتبة · غامق" (node 6:33). Also the 3rd bottom-nav tab.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, this.showBack = true});

  /// As a shell tab there is no back arrow and the nav bar overlays the bottom.
  final bool showBack;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _Book {
  const _Book(this.title, this.caption, this.color, {this.locked = false});

  final String title;
  final String caption;
  final Color color;
  final bool locked;
}

class _LibraryScreenState extends State<LibraryScreen> {
  static const _step = Duration(milliseconds: 60);

  static List<_Book> _booksOf(AppLocalizations l) => [
    _Book(l.libraryBook1Title, l.libraryBook1Caption, VipColors.goldFill(0.16)),
    _Book(
      l.libraryBook2Title,
      l.libraryBook2Caption,
      VipColors.surfaceHighlight,
    ),
    _Book(
      l.libraryBook3Title,
      l.libraryBook3Caption,
      VipColors.goldFill(0.08),
      locked: true,
    ),
    _Book(l.libraryBook4Title, l.libraryBook4Caption, VipColors.surfaceCard),
  ];

  bool _searching = false;
  String _query = '';
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open(String title) =>
      Navigator.of(context).push(vipRoute(ReaderScreen(title: title)));

  void _toggleSearch() => setState(() {
    _searching = !_searching;
    if (!_searching) {
      _query = '';
      _controller.clear();
    }
  });

  void _openCertificate() =>
      Navigator.of(context).push(vipRoute(const CertificateScreen()));

  void _openHonorees() =>
      Navigator.of(context).push(vipRoute(const HonoreesScreen()));

  @override
  Widget build(BuildContext context) {
    final tab = !widget.showBack;
    final l = context.l10n;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final all = _booksOf(l);
    final q = _query.toLowerCase();
    final books = _query.isEmpty
        ? all
        : all.where((b) => b.title.toLowerCase().contains(q)).toList();

    final searchButton = PressScale(
      onTap: _toggleSearch,
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: VipColors.surfaceCard,
          shape: BoxShape.circle,
          border: Border.all(color: VipColors.borderSubtle),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (c, a) => RotationTransition(
            turns: Tween(begin: 0.75, end: 1.0).animate(a),
            child: FadeTransition(opacity: a, child: c),
          ),
          child: _searching
              ? Icon(
                  Icons.close_rounded,
                  key: ValueKey('x'),
                  size: 20,
                  color: VipColors.goldAccent,
                )
              : const VipIcon('b_search', key: ValueKey('s'), size: 20),
        ),
      ),
    );

    // Tab variant follows Figma exactly: search at y 20, eyebrow y 24,
    // title y 42, featured card y 96. Pushed variant adds the 62 top bar.
    final eyebrowTop = tab ? 4.0 : 2.0;
    final header = SizedBox(
      height: tab ? 76 : 78,
      child: Stack(
        children: [
          PositionedDirectional(
            start: 4,
            end: tab ? 56 : 4,
            top: eyebrowTop,
            height: 18 + 54,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              layoutBuilder: (current, previous) => Stack(
                alignment: AlignmentDirectional.topStart,
                children: [...previous, ?current],
              ),
              child: _searching
                  ? Padding(
                      key: const ValueKey('field'),
                      padding: const EdgeInsets.only(top: 6),
                      child: _SearchField(
                        controller: _controller,
                        onChanged: (v) => setState(() => _query = v.trim()),
                      ),
                    )
                  : Column(
                      key: const ValueKey('title'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FadeSlideIn(
                          child: SizedBox(
                            height: 18,
                            child: Text(
                              l.libraryEyebrow,
                              style: body(
                                size: 12,
                                weight: FontWeight.w800,
                                color: VipColors.goldText,
                              ),
                            ),
                          ),
                        ),
                        FadeSlideIn(
                          delay: _step,
                          child: Text(l.libraryTitle, style: display(size: 30)),
                        ),
                      ],
                    ),
            ),
          ),
          if (tab) PositionedDirectional(end: 0, top: 0, child: searchButton),
        ],
      ),
    );

    return Scaffold(
      body: SafeArea(
        // As a tab, the list runs on under the bottom bar; its own bottom
        // padding keeps the last item clear of it.
        bottom: !tab,
        child: Column(
          children: [
            if (!tab) VipTopBar(trailing: searchButton),
            Expanded(
              child: ListView(
                padding: EdgeInsets.only(
                  top: tab ? 20 : 0,
                  bottom: tab ? 120 : 24,
                ),
                children: [
                  _pad(header),
                  _pad(
                    FadeSlideIn(
                      delay: _step * 2,
                      child: _FeaturedBook(
                        onTap: () => _open(l.libraryFeaturedTitle),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  // y 310 shelf heading with "view all" on the left (y 312).
                  _pad(
                    FadeSlideIn(
                      delay: _step * 3,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: SizedBox(
                          height: 26,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.libraryOnShelf,
                                style: body(
                                  size: 13,
                                  weight: FontWeight.w800,
                                  color: VipColors.textSecondary,
                                ),
                              ),
                              const Spacer(),
                              PressScale(
                                onTap: () =>
                                    showVipToast(context, l.libraryAllOnShelf),
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    l.libraryViewAll,
                                    style: body(
                                      size: 12,
                                      weight: FontWeight.w700,
                                      color: VipColors.goldAccent,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // y 336 shelf, full-bleed, 170 tall.
                  SizedBox(
                    height: 170,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 260),
                            child: books.isEmpty
                                ? Center(
                                    key: const ValueKey('empty'),
                                    child: Text(
                                      l.libraryNoResults,
                                      style: body(
                                        size: 12,
                                        color: VipColors.textTertiary,
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    key: ValueKey(books.length),
                                    scrollDirection: Axis.horizontal,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    itemCount: books.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(width: 8),
                                    itemBuilder: (context, i) => FadeSlideIn(
                                      delay: _step * (4 + i),
                                      // Books slide in from the end side.
                                      offset: Offset(rtl ? -0.15 : 0.15, 0),
                                      child: _ShelfBook(
                                        book: books[i],
                                        onTap: books[i].locked
                                            ? () => showVipToast(
                                                context,
                                                l.libraryLockedToast,
                                              )
                                            : () => _open(books[i].title),
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        // Shelf line at y 466 (130 into the shelf).
                        PositionedDirectional(
                          end: 16,
                          start: 16,
                          top: 130,
                          height: 2,
                          child: IgnorePointer(
                            child: ColoredBox(color: VipColors.goldA(0.35)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  // y 524 heading, tiles at y 548.
                  _pad(
                    FadeSlideIn(
                      delay: _step * 8,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: SizedBox(
                          height: 24,
                          child: Text(
                            l.libraryFromConference,
                            style: body(
                              size: 13,
                              weight: FontWeight.w800,
                              color: VipColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  _pad(
                    FadeSlideIn(
                      delay: _step * 9,
                      child: Row(
                        children: [
                          Expanded(
                            child: _Tile(
                              icon: 'b_file',
                              label: l.libraryTileRecs,
                              onTap: () => Navigator.of(
                                context,
                              ).push(vipRoute(const RecommendationsScreen())),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _Tile(
                              icon: 'b_award',
                              label: l.libraryTileCertificate,
                              onTap: _openCertificate,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _Tile(
                              icon: 'b_star',
                              label: l.libraryTileHonorees,
                              onTap: _openHonorees,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pad(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: child,
  );
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: VipColors.surfaceCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: VipColors.goldA(0.35)),
      ),
      alignment: Alignment.center,
      child: TextField(
        controller: controller,
        autofocus: true,
        onChanged: onChanged,
        cursorColor: VipColors.gold,
        style: body(size: 14, weight: FontWeight.w700),
        decoration: InputDecoration(
          isCollapsed: true,
          border: InputBorder.none,
          hintText: context.l10n.librarySearchHint,
          hintStyle: body(size: 14, color: VipColors.textMuted),
        ),
      ),
    );
  }
}

/// Featured book card (Figma 358×196). The cover floats gently.
class _FeaturedBook extends StatefulWidget {
  const _FeaturedBook({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_FeaturedBook> createState() => _FeaturedBookState();
}

class _FeaturedBookState extends State<_FeaturedBook>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..repeat();

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Positions are inside the 1px border (Figma values minus 1).
    return PressScale(
      onTap: widget.onTap,
      scale: 0.98,
      child: Container(
        height: 196,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: VipColors.surfaceHighlight,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: VipColors.goldA(0.35)),
          boxShadow: [
            BoxShadow(
              color: VipColors.shadow,
              blurRadius: 24,
              spreadRadius: -6,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const PositionedDirectional(
              end: -31,
              top: 89,
              child: VipIcon('gears', width: 150, height: 125),
            ),
            PositionedDirectional(
              start: 19,
              top: 19,
              child: AnimatedBuilder(
                animation: _float,
                builder: (context, child) {
                  final a = _float.value * math.pi * 2;
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0015)
                      ..translateByDouble(0, math.sin(a) * 3, 0, 1)
                      ..rotateY(math.sin(a) * 0.08),
                    child: child,
                  );
                },
                child: const _Cover(),
              ),
            ),
            PositionedDirectional(
              start: 147,
              top: 21,
              child: GoldChip(
                label: context.l10n.libraryNew,
                color: VipColors.orange,
                textColor: Colors.white,
              ),
            ),
            PositionedDirectional(
              start: 147,
              end: 8,
              top: 55,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  context.l10n.libraryFeaturedTitle,
                  style: display(size: 20),
                ),
              ),
            ),
            PositionedDirectional(
              start: 147,
              top: 89,
              child: Text(
                context.l10n.libraryVolumeLine(42, localDigits(42)),
                style: body(size: 12, color: VipColors.textTertiary),
              ),
            ),
            PositionedDirectional(
              start: 147,
              top: 125,
              child: Container(
                height: 36,
                padding: const EdgeInsetsDirectional.only(start: 16, end: 12),
                decoration: BoxDecoration(
                  color: VipColors.action,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.l10n.libraryReadNow,
                      style: body(
                        size: 12,
                        weight: FontWeight.w800,
                        color: VipColors.onAction,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const VipIcon('b_book_dark', size: 18),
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

/// Navy book cover 112×156 with a gold spine on the left.
class _Cover extends StatelessWidget {
  const _Cover();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 156,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: VipColors.navy,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: VipColors.goldA(0.55)),
        boxShadow: [
          BoxShadow(
            color: VipColors.shadow,
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -1,
            top: -1,
            width: 10,
            height: 156,
            child: ColoredBox(color: VipColors.goldA(0.35)),
          ),
          Positioned(
            left: 17,
            top: 9,
            width: 86,
            height: 136,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: VipColors.goldA(0.55)),
              ),
            ),
          ),
          Positioned(
            left: 10,
            right: 0,
            top: 25,
            child: Text(
              localDigits(37),
              textAlign: TextAlign.center,
              style: display(size: 34, color: VipColors.gold, height: 1.4),
            ),
          ),
          const Positioned(
            left: 45,
            top: 79,
            width: 30,
            height: 1,
            child: ColoredBox(color: VipColors.gold),
          ),
          Positioned(
            left: 10,
            right: 0,
            top: 97,
            child: Text(
              context.l10n.libraryCoverLabel,
              textAlign: TextAlign.center,
              style: display(size: 13, color: VipColors.gold),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shelf book 104×128 with gold bands, caption 8 below.
class _ShelfBook extends StatelessWidget {
  const _ShelfBook({required this.book, this.onTap});

  final _Book book;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final band = ColoredBox(color: VipColors.goldA(0.55));
    return PressScale(
      onTap: onTap,
      child: SizedBox(
        width: 104,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 104,
              height: 128,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: book.color,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: VipColors.goldA(0.35)),
                boxShadow: [
                  BoxShadow(
                    color: VipColors.shadow,
                    blurRadius: 12,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: -1,
                    top: -1,
                    width: 6,
                    height: 128,
                    child: ColoredBox(color: VipColors.goldA(0.35)),
                  ),
                  for (final y in [13.0, 17.0, 105.0, 109.0])
                    Positioned(
                      left: 17,
                      top: y,
                      width: 72,
                      height: 1,
                      child: band,
                    ),
                  Positioned(
                    left: 13,
                    width: 84,
                    top: 0,
                    bottom: 0,
                    // Figma title starts at y 65, a little below centre.
                    child: Align(
                      alignment: const Alignment(0, 0.15),
                      child: Text(
                        book.title,
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: display(
                          size: 11,
                          weight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                  if (book.locked)
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 84,
                      child: Icon(
                        Icons.lock_outline_rounded,
                        size: 12,
                        color: VipColors.goldA(0.7),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              book.caption,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
              style: body(size: 10, color: VipColors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}

/// "From the conference" tile (Figma 114×96).
class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.label, this.onTap});

  final String icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: SizedBox(
        height: 96,
        child: VipCard(
          radius: 20,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 13,
                child: Center(
                  child: Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: VipColors.goldFill(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: VipIcon(icon, size: 20),
                  ),
                ),
              ),
              Positioned(
                left: 4,
                right: 4,
                top: 63,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: body(size: 12, weight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
