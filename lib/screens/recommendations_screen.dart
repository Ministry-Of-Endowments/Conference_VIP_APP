import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';

/// Figma "16 · توصيات المؤتمر · غامق" (node 12:458).
class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

const _navy = Color(0xFF182848);

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  static List<String> _filtersOf(AppLocalizations l) => [
    l.recsFilterAll,
    l.recsFilterScientific,
    l.recsFilterCultural,
    l.recsFilterInstitutional,
  ];

  /// (number, text, filter index of its category).
  static List<(String, String, int)> _itemsOf(AppLocalizations l) => [
    (localDigits(1), l.recsItem1, 1),
    (localDigits(2), l.recsItem2, 2),
    (localDigits(3), l.recsItem3, 1),
    (localDigits(4), l.recsItem4, 3),
  ];

  int _filter = 0;
  bool _downloading = false;

  Future<void> _download() async {
    if (_downloading) return;
    setState(() => _downloading = true);
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    setState(() => _downloading = false);
    showVipToast(context, context.l10n.recsSaved);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final filters = _filtersOf(l);
    final visible = [
      for (final it in _itemsOf(l))
        if (_filter == 0 || it.$3 == _filter) (it.$1, it.$2, filters[it.$3]),
    ];
    // Spacing follows Figma 16: hero y 140, chips y 306, cards from y 354
    // (84 tall, 12 apart), buttons y 766.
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
                                  l.recsEyebrow,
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
                                  l.recsTitle,
                                  style: display(size: 30),
                                ),
                              ),
                            ),
                          ),
                          const FadeSlideIn(
                            delay: Duration(milliseconds: 120),
                            child: _Hero(),
                          ),
                          const SizedBox(height: 16),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 180),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (var i = 0; i < filters.length; i++) ...[
                                    if (i > 0) const SizedBox(width: 8),
                                    _FilterChip(
                                      label: filters[i],
                                      selected: _filter == i,
                                      onTap: () => setState(() => _filter = i),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 320),
                            curve: Curves.easeOutCubic,
                            alignment: Alignment.topCenter,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 280),
                              layoutBuilder: (current, previous) => Stack(
                                alignment: Alignment.topCenter,
                                children: [...previous, ?current],
                              ),
                              child: Column(
                                key: ValueKey(_filter),
                                children: [
                                  for (var i = 0; i < visible.length; i++)
                                    Padding(
                                      padding: EdgeInsets.only(
                                        top: i == 0 ? 0 : 12,
                                      ),
                                      child: FadeSlideIn(
                                        delay: Duration(
                                          milliseconds: 240 + 60 * i,
                                        ),
                                        child: _RecCard(
                                          number: visible[i].$1,
                                          text: visible[i].$2,
                                          tag: visible[i].$3,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(height: 24),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 480),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _GoldAction(
                                    label: _downloading
                                        ? l.readerDownloading
                                        : l.recsDownload,
                                    busy: _downloading,
                                    onTap: _download,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _OutlineButton(
                                    label: l.recsShare,
                                    onTap: () =>
                                        showVipToast(context, l.recsLinkCopied),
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

/// Figma "hero": 150-tall cream plate with a gold double frame, the count and
/// the orange conference seal stamped bottom-left (card-inner values).
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: VipColors.cream,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: VipColors.goldA(0.55)),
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
              margin: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: VipColors.goldA(0.55)),
              ),
            ),
          ),
          const PositionedDirectional(
            end: -12,
            top: 28,
            child: Opacity(
              opacity: 0.3,
              child: VipIcon('gears', width: 130, height: 108),
            ),
          ),
          PositionedDirectional(
            start: 108,
            top: 30,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 12),
              duration: const Duration(milliseconds: 1100),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => Text(
                localDigits(v.round()),
                style: display(size: 44, color: _navy),
              ),
            ),
          ),
          PositionedDirectional(
            start: 168,
            end: 12,
            top: 38,
            child: Text(
              context.l10n.recsIssuedBy,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(size: 11, color: _navy),
            ),
          ),
          PositionedDirectional(
            start: 168,
            end: 12,
            top: 56,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                context.l10n.recsConferenceName,
                style: display(size: 13, weight: FontWeight.w600, color: _navy),
              ),
            ),
          ),
          PositionedDirectional(
            start: 16,
            top: 102,
            child: Text(
              context.l10n.recsConferenceTheme,
              style: display(size: 18, color: _navy),
            ),
          ),
          // Seal 56 rotated 8°, centred at (45.8, 111.6).
          const PositionedDirectional(
            end: 17.8,
            top: 83.6,
            child: _StampSeal(size: 56, fontSize: 23, angle: 8, delay: 700),
          ),
        ],
      ),
    );
  }
}

/// Orange wax seal that stamps down onto the paper.
class _StampSeal extends StatelessWidget {
  const _StampSeal({
    required this.size,
    required this.fontSize,
    required this.angle,
    required this.delay,
  });

  final double size;
  final double fontSize;
  final double angle;
  final int delay;

  @override
  Widget build(BuildContext context) {
    final total = delay + 520;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      builder: (context, v, child) {
        final p = ((v * total - delay) / 520).clamp(0.0, 1.0);
        final t = Curves.easeOutBack.transform(p);
        return Opacity(
          opacity: Curves.easeOut.transform(p),
          child: Transform.rotate(
            angle: (angle + 20 * (1 - t)) * math.pi / 180,
            child: Transform.scale(scale: 1.8 - 0.8 * t, child: child),
          ),
        );
      },
      child: Container(
        width: size,
        height: size,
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
                margin: EdgeInsets.all(size * 0.0781),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ),
            Text(
              localDigits(37),
              style: display(size: fontSize, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

/// 32-tall filter pill: gold when selected, tinted with a border otherwise.
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? VipColors.gold : VipColors.goldA(0.16),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? VipColors.gold : VipColors.borderDefault,
          ),
        ),
        child: Center(
          widthFactor: 1,
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 240),
            style: body(
              size: 12,
              weight: FontWeight.w800,
              color: selected ? VipColors.ink : VipColors.textSecondary,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}

/// Figma "recommendation": 84-tall card; number 16 from the start, text 52.
class _RecCard extends StatelessWidget {
  const _RecCard({required this.number, required this.text, required this.tag});

  final String number;
  final String text;
  final String tag;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      scale: 0.98,
      onTap: () => showVipToast(context, context.l10n.recsItemCopied(number)),
      child: SizedBox(
        height: 98,
        child: VipCard(
          radius: 18,
          child: Stack(
            children: [
              PositionedDirectional(
                start: 16,
                top: 8,
                child: Text(
                  number,
                  style: display(size: 34, color: VipColors.goldA(0.55)),
                ),
              ),
              PositionedDirectional(
                start: 52,
                end: 16,
                top: 14,
                child: Text(
                  text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: body(size: 13, height: 1.55),
                ),
              ),
              PositionedDirectional(
                start: 52,
                top: 64,
                child: Container(
                  height: 20,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: VipColors.goldA(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      tag,
                      style: body(
                        size: 11,
                        weight: FontWeight.w800,
                        color: VipColors.textMuted,
                      ),
                    ),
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

class _Heading extends StatelessWidget {
  const _Heading({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: child);
}
