import 'package:flutter/material.dart';

import '../app/locale.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/widgets.dart';

/// Figma "18 · إفادة المشاركة · غامق" (node 13:386).
class CertificateScreen extends StatefulWidget {
  const CertificateScreen({super.key});

  @override
  State<CertificateScreen> createState() => _CertificateScreenState();
}

const _navy = Color(0xFF182848);

class _CertificateScreenState extends State<CertificateScreen> {
  bool _downloading = false;

  Future<void> _download() async {
    if (_downloading) return;
    setState(() => _downloading = true);
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    setState(() => _downloading = false);
    showVipToast(context, context.l10n.certSaved);
  }

  @override
  Widget build(BuildContext context) {
    // Spacing follows Figma 18: certificate y 140 (460 tall, 20 from the
    // edges), availability chip y 616, buttons y 766.
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const VipTopBar(),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        16,
                        2,
                        16,
                        24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Heading(
                            child: FadeSlideIn(
                              child: SizedBox(
                                height: 18,
                                child: Text(
                                  context.l10n.certEyebrow,
                                  style: body(
                                    size: 12,
                                    weight: FontWeight.w800,
                                    color: VipColors.gold,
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
                                child: Text(
                                  context.l10n.certTitle,
                                  style: display(size: 30),
                                ),
                              ),
                            ),
                          ),
                          const _Heading(
                            child: FadeSlideIn(
                              delay: Duration(milliseconds: 120),
                              offset: Offset(0, 0.04),
                              child: _Certificate(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 300),
                            child: Center(
                              child: Container(
                                height: 24,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: VipColors.goldA(0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  widthFactor: 1,
                                  child: Text(
                                    context.l10n.certAvailableAfter,
                                    style: body(
                                      size: 11,
                                      weight: FontWeight.w800,
                                      color: VipColors.goldAccent,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(height: 24),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 360),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _GoldAction(
                                    label: _downloading
                                        ? context.l10n.readerDownloading
                                        : context.l10n.certDownload,
                                    busy: _downloading,
                                    onTap: _download,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _OutlineButton(
                                    label: context.l10n.recsShare,
                                    onTap: () => showVipToast(
                                      context,
                                      context.l10n.certLinkCopied,
                                    ),
                                  ),
                                ),
                              ],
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
}

/// Figma "certificate": 350×460 cream sheet with a double gold frame. Text is
/// centred; the signature sits centred 70 from the end (left in Arabic), the
/// reference number 70 from the start, and the seal in the middle at y 360.
class _Certificate extends StatefulWidget {
  const _Certificate();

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
        color: VipColors.cream,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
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
            child: Center(
              child: IgnorePointer(child: VipIcon('lattice', size: 200)),
            ),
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
                Persona.fullName,
                style: display(size: 22, color: _navy),
              ),
            ),
          ),
          PositionedDirectional(
            end: 0,
            start: 0,
            top: 244,
            child: Center(
              child: SizedBox(
                width: 270,
                child: Text(
                  context.l10n.certBody,
                  textAlign: TextAlign.center,
                  style: navyBody(12, height: 1.75),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: 25,
            top: 374,
            child: Container(
              width: 90,
              height: 1,
              color: VipColors.goldA(0.55),
            ),
          ),
          PositionedDirectional(
            end: 0,
            width: 140,
            top: 380,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  context.l10n.certSignatory,
                  style: display(
                    size: 11,
                    weight: FontWeight.w600,
                    color: _navy,
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            start: 0,
            width: 140,
            top: 380,
            child: Center(
              child: Text(context.l10n.certRefNo, style: navyBody(10)),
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
          color: VipColors.gold,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: VipColors.gold.withValues(alpha: 0.18),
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
                    color: VipColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 18,
                height: 18,
                child: busy
                    ? const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: VipColors.ink,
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

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: VipColors.borderStrong),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: body(
                  size: 16,
                  weight: FontWeight.w800,
                  color: VipColors.goldAccent,
                ),
              ),
              const SizedBox(width: 8),
              const VipIcon('send', size: 18, color: VipColors.goldAccent),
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
