import 'package:flutter/material.dart';

import '../api/research.dart';
import '../app/locale.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'support_widgets.dart';
import 'trip_widgets.dart';

/// Figma "18 · إفادة المشاركة · غامق" (node 13:386).
class CertificateScreen extends StatefulWidget {
  const CertificateScreen({super.key});

  @override
  State<CertificateScreen> createState() => _CertificateScreenState();
}

const _navy = VipColors.navy;

class _CertificateScreenState extends State<CertificateScreen> {
  /// The guest's papers that have a certificate; null until they load.
  List<ResearchPaper>? _papers;
  bool _failed = false;

  /// The certificate that is loading, by its paper.
  int? _opening;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_failed) setState(() => _failed = false);
    try {
      final papers = await ResearchService.instance.certificates();
      if (mounted) setState(() => _papers = papers);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _open(ResearchPaper paper) async {
    if (_opening != null) return;
    setState(() => _opening = paper.id);
    await openServerFile(
      context,
      () => ResearchService.instance.certificateFile(paper.id),
      name: 'certificate-${paper.id}',
      failed: context.l10n.certOpenFailed,
    );
    if (mounted) setState(() => _opening = null);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const VipTopBar(),
            Expanded(
              child: RefreshIndicator(
                color: VipColors.gold,
                onRefresh: _load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    16,
                    2,
                    16,
                    24 + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    _Heading(
                      child: FadeSlideIn(
                        child: SizedBox(
                          height: 18,
                          child: Text(
                            l.certEyebrow,
                            style: body(
                              size: 12,
                              weight: FontWeight.w800,
                              color: VipColors.goldText,
                            ),
                          ),
                        ),
                      ),
                    ),
                    _Heading(
                      child: FadeSlideIn(
                        delay: const Duration(milliseconds: 60),
                        child: SizedBox(
                          height: 58,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.topStart,
                            child: Text(l.certTitle, style: display(size: 30)),
                          ),
                        ),
                      ),
                    ),
                    ..._content(l),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(AppLocalizations l) {
    final papers = _papers;
    if (papers == null) {
      return [
        if (_failed)
          EmptyState(
            icon: 'b_award',
            title: l.certLoadFailed,
            action: l.myReqRetry,
            onAction: _load,
          )
        else
          const SizedBox(
            height: 300,
            child: Center(
              child: CircularProgressIndicator(color: VipColors.gold),
            ),
          ),
      ];
    }
    if (papers.isEmpty) {
      return [
        EmptyState(icon: 'b_award', title: l.certNone, text: l.certNoneText),
      ];
    }
    return [
      for (final (i, paper) in papers.indexed) ...[
        if (i > 0) const SizedBox(height: 32),
        _Heading(
          child: FadeSlideIn(
            delay: const Duration(milliseconds: 120),
            offset: const Offset(0, 0.04),
            child: _Certificate(paper: paper),
          ),
        ),
        const SizedBox(height: 16),
        FadeSlideIn(
          delay: const Duration(milliseconds: 300),
          child: _GoldAction(
            label: _opening == paper.id ? l.readerDownloading : l.certDownload,
            busy: _opening == paper.id,
            onTap: () => _open(paper),
          ),
        ),
      ],
    ];
  }
}

/// Figma "certificate": 350×460 cream sheet with a double gold frame. Text is
/// centred, with the seal in the middle at y 360. It only shows whom the
/// certificate is for and why: the official one is the server's file.
class _Certificate extends StatefulWidget {
  const _Certificate({required this.paper});

  final ResearchPaper paper;

  @override
  State<_Certificate> createState() => _CertificateState();
}

class _CertificateState extends State<_Certificate>
    with SingleTickerProviderStateMixin {
  // One gloss sweep across the paper after it lands, then the seal stamps.
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    TextStyle navyBody(double size, {double? height}) =>
        body(size: size, color: _navy, height: height);
    return Container(
      height: 460,
      decoration: BoxDecoration(
        color: VipColors.plateBg,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: VipColors.shadow,
            blurRadius: 24,
            spreadRadius: -6,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: VipColors.goldA(0.55), width: 1.5),
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: VipColors.goldA(0.35)),
              ),
            ),
          ),
          const PositionedDirectional(
            end: 0,
            start: 0,
            top: 160,
            child: Center(child: LatticeMotif(size: 200, lightOpacity: 0.12)),
          ),
          // Council logo (58 wide) and Awqaf letterhead (56) at y 24, 8 apart.
          PositionedDirectional(
            end: 0,
            start: 0,
            top: 24,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/logo_awqaf.png',
                  width: 56,
                  height: 54,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Image.asset(
                    'assets/images/c_council_navy.png',
                    width: 58,
                    height: 52,
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
          ),
          _centered(
            80,
            Text(
              context.l10n.certCouncil,
              style: display(size: 12, weight: FontWeight.w600, color: _navy),
            ),
          ),
          _centered(
            110,
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                context.l10n.certHeading,
                style: display(size: 30, color: _navy),
              ),
            ),
          ),
          PositionedDirectional(
            end: 0,
            start: 0,
            top: 158,
            child: Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 100),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, w, _) =>
                    Container(width: w, height: 1.5, color: VipColors.gold),
              ),
            ),
          ),
          _centered(176, Text(context.l10n.certCertifies, style: navyBody(12))),
          _centered(
            198,
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                widget.paper.researcher.isEmpty
                    ? Persona.fullName
                    : widget.paper.researcher,
                style: display(size: 22, color: _navy),
              ),
            ),
          ),
          _centered(
            244,
            Text(
              context.l10n.certFor,
              textAlign: TextAlign.center,
              style: navyBody(12, height: 1.5),
            ),
          ),
          _centered(
            286,
            Text(
              widget.paper.title,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: body(
                size: 14,
                weight: FontWeight.w800,
                color: _navy,
                height: 1.5,
              ),
            ),
          ),
          PositionedDirectional(
            end: 0,
            start: 0,
            top: 360,
            child: Center(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, child) {
                  final p = ((_c.value - 0.45) / 0.3).clamp(0.0, 1.0);
                  final t = Curves.easeOutBack.transform(p);
                  return Opacity(
                    opacity: Curves.easeOut.transform(p),
                    child: Transform.scale(scale: 1.8 - 0.8 * t, child: child),
                  );
                },
                child: const _Seal(),
              ),
            ),
          ),
          // Gloss sweep.
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) {
                  final p = Curves.easeInOut.transform(
                    (_c.value / 0.6).clamp(0.0, 1.0),
                  );
                  final x = -2.0 + 4.0 * p;
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(x - 0.6, -1),
                        end: Alignment(x + 0.6, 1),
                        colors: [
                          Colors.white.withValues(alpha: 0),
                          Colors.white.withValues(alpha: p < 1 ? 0.45 : 0),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _centered(double top, Widget child) => PositionedDirectional(
    end: 20,
    start: 20,
    top: top,
    child: Center(child: child),
  );
}

class _Seal extends StatelessWidget {
  const _Seal();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: VipColors.orange,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: VipColors.orange.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.all(60 * 0.0781),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
              ),
            ),
          ),
          Text(localDigits(37), style: display(size: 24, color: Colors.white)),
        ],
      ),
    );
  }
}

class _GoldAction extends StatelessWidget {
  const _GoldAction({required this.label, required this.busy, this.onTap});

  final String label;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: VipColors.action,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: VipColors.action.withValues(alpha: 0.18),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  label,
                  key: ValueKey(label),
                  style: body(
                    size: 16,
                    weight: FontWeight.w800,
                    color: VipColors.onAction,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 18,
                height: 18,
                child: busy
                    ? CircularProgressIndicator(
                        strokeWidth: 2,
                        color: VipColors.onAction,
                      )
                    : const VipIcon('c_download', size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Headings (and the certificate) sit 20 from the screen edge.
class _Heading extends StatelessWidget {
  const _Heading({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: child);
}
