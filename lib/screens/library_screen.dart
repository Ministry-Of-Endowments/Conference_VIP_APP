import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../api/research.dart';
import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'certificate_screen.dart';
import 'honorees_screen.dart';
import 'program_widgets.dart';
import 'recommendations_screen.dart';
import 'support_widgets.dart';
import 'trip_widgets.dart';

/// Figma "12 · المكتبة · غامق" (node 6:33). Also the 3rd bottom-nav tab.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, this.showBack = true});

  /// As a shell tab there is no back arrow and the nav bar overlays the bottom.
  final bool showBack;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

/// Opens a paper in the phone's own viewer, one at a time.
mixin _OpensPapers<T extends StatefulWidget> on State<T> {
  /// The paper that is loading.
  int? _opening;

  Future<void> _open(ResearchPaper paper) async {
    final l = context.l10n;
    if (_opening != null) return;
    if (!paper.hasFile) {
      showVipToast(context, l.libraryNoFile, icon: 'file');
      return;
    }
    setState(() => _opening = paper.id);
    await openServerFile(
      context,
      () => ResearchService.instance.paperFile(paper.id),
      name: 'research-${paper.id}',
      failed: l.libraryOpenFailed,
    );
    if (mounted) setState(() => _opening = null);
  }
}

class _LibraryScreenState extends State<LibraryScreen>
    with _OpensPapers<LibraryScreen> {
  static const _step = Duration(milliseconds: 60);

  /// How many stand on the shelf; "view all" lists the rest.
  static const _onShelf = 10;

  /// The accepted papers; null until they load.
  List<ResearchPaper>? _papers;
  bool _failed = false;

  bool _searching = false;
  String _query = '';
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_failed) setState(() => _failed = false);
    try {
      final papers = await ResearchService.instance.library();
      if (mounted) setState(() => _papers = papers);
    } catch (_) {
      // What it had before still shows.
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openAll() {
    final papers = _papers;
    if (papers == null || papers.isEmpty) return;
    Navigator.of(context).push(vipRoute(_PapersScreen(papers: papers)));
  }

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
    final papers = _papers;
    final found = _query.isEmpty
        ? const <ResearchPaper>[]
        : [...?papers?.where((p) => p.matches(_query))];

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
              child: RefreshIndicator(
                color: VipColors.gold,
                onRefresh: _load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(
                    top: tab ? 20 : 0,
                    bottom: tab ? 120 : 24,
                  ),
                  children: [
                    _pad(header),
                    // The papers that match take the place of everything else.
                    if (_query.isNotEmpty && papers != null) ...[
                      if (found.isEmpty)
                        EmptyState(icon: 'b_search', title: l.libraryNoResults),
                      for (final p in found)
                        _pad(
                          _PaperRow(
                            paper: p,
                            opening: _opening == p.id,
                            onTap: () => _open(p),
                          ),
                        ),
                    ] else ...[
                      _pad(
                        FadeSlideIn(
                          delay: _step * 2,
                          child: _FeaturedBook(
                            count: papers?.length ?? 0,
                            onTap: _openAll,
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
                                  if (papers?.isNotEmpty ?? false)
                                    PressScale(
                                      onTap: _openAll,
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
                                child: papers == null || papers.isEmpty
                                    ? _ShelfNote(
                                        key: ValueKey((
                                          papers == null,
                                          _failed,
                                        )),
                                        title: papers != null
                                            ? l.libraryEmpty
                                            : _failed
                                            ? l.libraryLoadFailed
                                            : null,
                                        text: papers != null
                                            ? l.libraryEmptyText
                                            : null,
                                        onRetry: papers == null ? _load : null,
                                      )
                                    : ListView.separated(
                                        key: const ValueKey('papers'),
                                        scrollDirection: Axis.horizontal,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                        itemCount: math.min(
                                          papers.length,
                                          _onShelf,
                                        ),
                                        separatorBuilder: (_, _) =>
                                            const SizedBox(width: 8),
                                        itemBuilder: (context, i) => FadeSlideIn(
                                          delay: _step * (4 + i),
                                          // Books slide in from the end side.
                                          offset: Offset(rtl ? -0.15 : 0.15, 0),
                                          child: _ShelfBook(
                                            paper: papers[i],
                                            color: _bookColor(i),
                                            opening: _opening == papers[i].id,
                                            onTap: () => _open(papers[i]),
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                            // Shelf line at y 466 (130 into the shelf).
                            if (papers?.isNotEmpty ?? false)
                              PositionedDirectional(
                                end: 16,
                                start: 16,
                                top: 130,
                                height: 2,
                                child: IgnorePointer(
                                  child: ColoredBox(
                                    color: VipColors.goldA(0.35),
                                  ),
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
                                  onTap: () => Navigator.of(context).push(
                                    vipRoute(const RecommendationsScreen()),
                                  ),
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
                  ],
                ),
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

Color _bookColor(int i) => switch (i % 4) {
  0 => VipColors.goldFill(0.16),
  1 => VipColors.surfaceHighlight,
  2 => VipColors.goldFill(0.08),
  _ => VipColors.surfaceCard,
};

/// What the shelf says while it has no papers: [title], or a spinner.
class _ShelfNote extends StatelessWidget {
  const _ShelfNote({super.key, this.title, this.text, this.onRetry});

  final String? title;
  final String? text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: title == null
        ? const CircularProgressIndicator(color: VipColors.gold)
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: body(size: 15, weight: FontWeight.w800),
                ),
                if (text != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    text!,
                    textAlign: TextAlign.center,
                    style: body(size: 12, color: VipColors.textTertiary),
                  ),
                ],
                if (onRetry != null)
                  PressScale(
                    onTap: onRetry,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        context.l10n.myReqRetry,
                        style: body(
                          size: 13,
                          weight: FontWeight.w800,
                          color: VipColors.goldAccent,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
  );
}

/// Every accepted paper, by its full title.
class _PapersScreen extends StatefulWidget {
  const _PapersScreen({required this.papers});

  final List<ResearchPaper> papers;

  @override
  State<_PapersScreen> createState() => _PapersScreenState();
}

class _PapersScreenState extends State<_PapersScreen>
    with _OpensPapers<_PapersScreen> {
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          VipTopBar(title: context.l10n.libraryFeaturedTitle),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.fromLTRB(
                16,
                4,
                16,
                16 + MediaQuery.paddingOf(context).bottom,
              ),
              itemCount: widget.papers.length,
              itemBuilder: (context, i) {
                final paper = widget.papers[i];
                return _PaperRow(
                  paper: paper,
                  opening: _opening == paper.id,
                  onTap: () => _open(paper),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class _PaperRow extends StatelessWidget {
  const _PaperRow({
    required this.paper,
    required this.opening,
    required this.onTap,
  });

  final ResearchPaper paper;
  final bool opening;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: PressScale(
      onTap: onTap,
      scale: 0.98,
      child: VipCard(
        radius: 18,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ServerText(
                    paper.title,
                    style: body(size: 14, weight: FontWeight.w800, height: 1.5),
                  ),
                  if (paper.researcher.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    ServerText(
                      paper.researcher,
                      style: body(size: 12, color: VipColors.textTertiary),
                    ),
                  ],
                  if (!paper.hasFile) ...[
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.libraryNoFile,
                      style: body(size: 11, color: VipColors.textMuted),
                    ),
                  ],
                ],
              ),
            ),
            if (paper.hasFile) ...[
              const SizedBox(width: 12),
              SizedBox.square(
                dimension: 20,
                child: opening
                    ? const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: VipColors.gold,
                      )
                    : const VipIcon('b_file', size: 20),
              ),
            ],
          ],
        ),
      ),
    ),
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
  const _FeaturedBook({required this.count, required this.onTap});

  /// How many papers there are; 0 before they load too.
  final int count;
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
                widget.count == 0
                    ? ''
                    : context.l10n.libraryPapers(
                        widget.count,
                        localDigits(widget.count),
                      ),
                style: body(size: 12, color: VipColors.textTertiary),
              ),
            ),
            if (widget.count > 0)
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
  const _ShelfBook({
    required this.paper,
    required this.color,
    required this.opening,
    required this.onTap,
  });

  final ResearchPaper paper;
  final Color color;
  final bool opening;
  final VoidCallback onTap;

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
                color: color,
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
                        paper.title,
                        textAlign: TextAlign.center,
                        textDirection: directionOf(paper.title),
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
                  if (opening)
                    Positioned.fill(
                      child: ColoredBox(
                        color: VipColors.bgBase.withValues(alpha: 0.6),
                        child: const Center(
                          child: SizedBox.square(
                            dimension: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: VipColors.gold,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              paper.researcher,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
