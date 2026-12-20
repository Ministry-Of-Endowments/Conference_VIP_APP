import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/locale.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'car_entry.dart';
import 'ticket_screen.dart';

/// Figma "04 · تفاصيل الجلسة · غامق".
class SessionDetailsScreen extends StatelessWidget {
  const SessionDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            VipTopBar(title: context.l10n.sessionTitle),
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
                          const FadeSlideIn(child: _Hero()),
                          const SizedBox(height: 16),
                          const FadeSlideIn(
                            delay: Duration(milliseconds: 60),
                            child: _TalkCard(),
                          ),
                          const SizedBox(height: 18),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 120),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: SizedBox(
                                height: 24,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.l10n.sessionSpeakers,
                                      style: body(
                                        size: 13,
                                        weight: FontWeight.w800,
                                        color: VipColors.textSecondary,
                                      ),
                                    ),
                                    const Spacer(),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(
                                        context.l10n.sessionSpeakerCount(
                                          4,
                                          localDigits(4),
                                        ),
                                        style: body(
                                          size: 11,
                                          color: VipColors.textMuted,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const _Speakers(),
                          const Spacer(),
                          const SizedBox(height: 32),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 480),
                            child: Row(
                              children: [
                                Expanded(
                                  child: GoldButton(
                                    label: context.l10n.sessionEntryTicket,
                                    icon: 'qr_small',
                                    onTap: () => Navigator.of(context)
                                        .push(vipRoute(const TicketScreen())),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _OutlineButton(
                                    label: Persona.isVip
                                        ? context.l10n.myCarTitle
                                        : context.l10n.sessionCarAfter,
                                    icon: 'a_car_acc',
                                    onTap: () =>
                                        Navigator.of(context)
                                            .push(vipRoute(carEntryScreen())),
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

BoxDecoration _cardDecoration({
  required Color color,
  Color? border,
  double radius = 22,
}) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(radius),
  border: border == null ? null : Border.all(color: border),
  boxShadow: [
    BoxShadow(
      color: VipColors.shadow,
      blurRadius: 24,
      spreadRadius: -6,
      offset: const Offset(0, 8),
    ),
  ],
);

/// Hero 358×214. Positions are inside the 1px border.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 214,
      clipBehavior: Clip.antiAlias,
      decoration: _cardDecoration(
        color: VipColors.surfaceHighlight,
        border: VipColors.goldA(0.35),
      ),
      child: Stack(
        children: [
          const PositionedDirectional(
            end: -71,
            top: -41,
            child: IgnorePointer(
              child: LatticeBackground(size: 230, opacity: 0.6),
            ),
          ),
          PositionedDirectional(
            start: 15,
            top: 17,
            child: GoldChip(label: context.l10n.sessionScientific),
          ),
          PositionedDirectional(
            end: 15,
            top: 21,
            child: Text(
              context.l10n.sessionDate,
              style: body(
                size: 11,
                weight: FontWeight.w700,
                color: VipColors.textTertiary,
              ),
            ),
          ),
          PositionedDirectional(
            start: 15,
            top: 47,
            child: Text(
              localDigits('11:00'),
              style: display(size: 44, color: VipColors.goldText),
            ),
          ),
          PositionedDirectional(
            start: 131,
            top: 65,
            child: Text(
              context.l10n.sessionEndTime,
              style: display(
                size: 18,
                weight: FontWeight.w600,
                color: VipColors.textSecondary,
              ),
            ),
          ),
          PositionedDirectional(
            start: 15,
            end: 15,
            top: 111,
            child: Text(
              context.l10n.programScientificSession1,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: display(size: 22),
            ),
          ),
          PositionedDirectional(
            end: 15,
            start: 15,
            top: 155,
            child: Container(height: 1, color: VipColors.borderSubtle),
          ),
          PositionedDirectional(
            start: 19,
            end: 15,
            top: 169,
            child: Row(
              children: [
                const VipIcon('pin_gold', size: 16),
                const SizedBox(width: 22),
                Text(
                  context.l10n.programMainHall,
                  style: body(size: 12, weight: FontWeight.w700),
                ),
                const SizedBox(width: 24),
                const VipIcon('user_gold', size: 16),
                const SizedBox(width: 22),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      context.l10n.sessionChairLine,
                      style: body(size: 12, color: VipColors.textSecondary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "كلمتكم" card 358×150: countdown ring, time line and speaking order bar.
class _TalkCard extends StatefulWidget {
  const _TalkCard();

  @override
  State<_TalkCard> createState() => _TalkCardState();
}

class _TalkCardState extends State<_TalkCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 250), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      clipBehavior: Clip.antiAlias,
      decoration: _cardDecoration(
        color: Color.alphaBlend(VipColors.goldA(0.08), VipColors.tintBase),
        border: VipColors.goldA(0.35),
      ),
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final ring = Curves.easeOutCubic.transform(_c.value);
          final bar = Curves.easeOutCubic.transform(
            ((_c.value - 0.25) / 0.75).clamp(0.0, 1.0),
          );
          return Stack(
            children: [
              PositionedDirectional(
                start: 15,
                top: 15,
                child: Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: VipColors.orange,
                    shape: BoxShape.circle,
                  ),
                  child: const VipIcon('mic', size: 14),
                ),
              ),
              PositionedDirectional(
                start: 49,
                top: 17,
                child: Text(
                  context.l10n.programYourTalk,
                  style: body(
                    size: 13,
                    weight: FontWeight.w800,
                    color: VipColors.orange,
                  ),
                ),
              ),
              PositionedDirectional(
                start: 15,
                end: 87,
                top: 45,
                child: Text(
                  context.l10n.sessionTalkLine,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(size: 14, weight: FontWeight.w700),
                ),
              ),
              PositionedDirectional(
                end: 15,
                top: 13,
                width: 56,
                height: 56,
                child: CustomPaint(
                  painter: _ArcPainter(
                    progress: 0.6 * ring,
                    color: VipColors.orange,
                    track: VipColors.goldA(0.16),
                    stroke: 3.92,
                  ),
                  child: Center(
                    child: Text(
                      context.l10n.sessionCountdown,
                      style: display(size: 14),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                start: 15,
                top: 81,
                child: Text(
                  context.l10n.sessionYourOrder,
                  style: body(size: 11, color: VipColors.textTertiary),
                ),
              ),
              PositionedDirectional(
                end: 15,
                start: 15,
                top: 103,
                height: 10,
                child: Row(
                  children: [
                    _slot(938),
                    const SizedBox(width: 4),
                    _slot(677),
                    const SizedBox(width: 4),
                    _slot(547, fill: bar),
                    const SizedBox(width: 4),
                    _slot(938),
                    const SizedBox(width: 4),
                  ],
                ),
              ),
              PositionedDirectional(
                start: 15,
                top: 119,
                child: Text(
                  context.l10n.sessionFirst,
                  style: body(size: 10, color: VipColors.textMuted),
                ),
              ),
              PositionedDirectional(
                start: 217,
                top: 119,
                child: Opacity(
                  opacity: bar,
                  child: Text(
                    context.l10n.sessionYouThird,
                    style: body(
                      size: 10,
                      weight: FontWeight.w800,
                      color: VipColors.orange,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Order slot; [fill] (0–1) grows the orange "you" slot from the start.
  Widget _slot(int flex, {double? fill}) {
    return Expanded(
      flex: flex,
      child: Container(
        decoration: BoxDecoration(
          color: VipColors.goldFill(0.16),
          borderRadius: BorderRadius.circular(5),
        ),
        alignment: AlignmentDirectional.centerStart,
        child: fill == null
            ? null
            : FractionallySizedBox(
                widthFactor: fill,
                heightFactor: 1,
                child: Container(
                  decoration: BoxDecoration(
                    color: VipColors.orange,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
      ),
    );
  }
}

/// Ring with a track and a clockwise arc from 12 o'clock (Figma ring, flat ends).
class _ArcPainter extends CustomPainter {
  _ArcPainter({
    required this.progress,
    required this.color,
    required this.track,
    required this.stroke,
  });

  final double progress;
  final Color color;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(stroke / 2);
    canvas.drawArc(
      r,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    canvas.drawArc(
      r,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.progress != progress;
}

class _Speaker {
  const _Speaker(
    this.initial,
    this.name,
    this.sub,
    this.no, {
    this.you = false,
  });

  final String initial;
  final String name;
  final String sub;
  final String no;
  final bool you;
}

List<_Speaker> _speakersOf(AppLocalizations l) => [
  _Speaker(
    l.sessionSpeaker1Initial,
    l.sessionSpeaker1Name,
    l.sessionSpeaker1Sub,
    localDigits(1),
  ),
  _Speaker(
    l.sessionSpeaker2Initial,
    l.sessionSpeaker2Name,
    l.sessionSpeaker2Sub,
    localDigits(2),
  ),
  _Speaker(
    Persona.initial,
    Persona.name,
    l.sessionYourTalkSub,
    localDigits(3),
    you: true,
  ),
  _Speaker(
    l.sessionSpeaker4Initial,
    l.sessionSpeaker4Name,
    l.sessionSpeaker4Sub,
    localDigits(4),
  ),
];

/// Speakers list 358×248: four 62-tall rows; positions are from the outer edge
/// (the border is painted on top so rows can reach it).
class _Speakers extends StatelessWidget {
  const _Speakers();

  @override
  Widget build(BuildContext context) {
    final speakers = _speakersOf(context.l10n);
    // Rows slide in from the end side.
    final dx = Directionality.of(context) == TextDirection.rtl ? -0.04 : 0.04;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: _cardDecoration(color: VipColors.surfaceCard, radius: 20),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: VipColors.borderSubtle),
      ),
      child: Column(
        children: [
          for (var i = 0; i < speakers.length; i++)
            FadeSlideIn(
              delay: Duration(milliseconds: 180 + i * 60),
              offset: Offset(dx, 0),
              child: _SpeakerRow(speaker: speakers[i], rule: i > 0),
            ),
        ],
      ),
    );
  }
}

class _SpeakerRow extends StatelessWidget {
  const _SpeakerRow({required this.speaker, required this.rule});

  final _Speaker speaker;
  final bool rule;

  @override
  Widget build(BuildContext context) {
    final you = speaker.you;
    return Container(
      height: 62,
      color: you ? VipColors.goldA(0.08) : null,
      child: Stack(
        children: [
          if (rule)
            PositionedDirectional(
              end: 16,
              start: 16,
              top: 0,
              child: Container(height: 1, color: VipColors.borderSubtle),
            ),
          PositionedDirectional(
            start: 16,
            top: 11,
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: you ? VipColors.orange : VipColors.goldFill(0.08),
                shape: BoxShape.circle,
                border: Border.all(
                  color: you ? VipColors.orange : VipColors.goldA(0.45),
                ),
              ),
              child: Text(
                speaker.initial,
                style: display(
                  size: 17.6,
                  color: you ? Colors.white : VipColors.goldAccent,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            start: 68,
            end: you ? 104 : 48,
            top: 12,
            child: Text(
              speaker.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(size: 14, weight: FontWeight.w800),
            ),
          ),
          PositionedDirectional(
            start: 68,
            end: you ? 104 : 48,
            top: 34,
            child: Text(
              speaker.sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(size: 12, color: VipColors.textTertiary),
            ),
          ),
          PositionedDirectional(
            end: 18,
            top: 20,
            child: Text(
              speaker.no,
              style: display(
                size: 18,
                color: you ? VipColors.orange : VipColors.textMuted,
              ),
            ),
          ),
          if (you)
            PositionedDirectional(
              end: 54,
              top: 19,
              child: Container(
                height: 22,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: VipColors.orange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  context.l10n.sessionYou,
                  style: body(
                    size: 11,
                    weight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Secondary Figma button: 54 tall, 1px strong border, accent label + icon.
class _OutlineButton extends StatelessWidget {
  const _OutlineButton({required this.label, required this.icon, this.onTap});

  final String label;
  final String icon;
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
              VipIcon(icon, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
