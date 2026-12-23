import 'package:flutter/material.dart';

import '../app/locale.dart';
import '../app/theme.dart';
import '../app/persona.dart';
import '../app/widgets.dart';
import 'contact_us_screen.dart';
import 'ops_inquiry_screen.dart';

/// Figma "38 · الدردشة · ضيف · غامق" (node 24:831): the guest's chat threads.
/// Each thread opens a live conversation ([OpsInquiryScreen]).
class GuestChatScreen extends StatefulWidget {
  const GuestChatScreen({super.key});

  @override
  State<GuestChatScreen> createState() => _GuestChatScreenState();
}

class _ThreadData {
  const _ThreadData({
    required this.kind,
    required this.title,
    required this.chip,
    required this.preview,
    required this.time,
    required this.unread,
    this.icon,
    this.letter,
    this.boldWeight = FontWeight.w800,
    this.goldChip = false,
  });

  final ChatThread kind;
  final String title;
  final String chip;
  final String preview;
  final String time;
  final int unread;
  final String? icon;
  final String? letter;
  final FontWeight boldWeight;
  final bool goldChip;
}

List<_ThreadData> _threads(AppLocalizations l) => [
  _ThreadData(
    kind: ChatThread.general,
    title: l.opsGeneralTitle,
    chip: l.chatGeneralChip,
    goldChip: true,
    preview: '${l.opsCommittee}: ${l.opsSeedGeneral2}',
    time: localDigits('15:12'),
    unread: 4,
    icon: 'c_users',
  ),
  _ThreadData(
    kind: ChatThread.ops,
    title: l.opsTitle,
    chip: l.chatOpsChip,
    preview: l.chatOpsPreview,
    time: localDigits('14:30'),
    unread: 0,
    icon: 'chat',
    boldWeight: FontWeight.w700,
  ),
  _ThreadData(
    kind: ChatThread.coordinator,
    title: Persona.coordinator,
    chip: l.chatCoordinatorChip,
    preview: l.opsSeedCoordinator2,
    time: localDigits('14:45'),
    unread: 1,
    letter: Persona.coordinatorInitial,
  ),
];

class _GuestChatScreenState extends State<GuestChatScreen> {
  final Set<int> _read = {};

  void _open(int i) {
    setState(() => _read.add(i));
    final kind = _threads(context.l10n)[i].kind;
    Navigator.of(context).push(
      vipRoute(
        kind == ChatThread.ops ? opsChannel() : OpsInquiryScreen(thread: kind),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final threads = _threads(l);
    // Spacing follows Figma 38: eyebrow y 64, title y 80, threads card y 144,
    // note y 412; content 16 from the edges, headings 20.
    return Scaffold(
      body: VipHeaderBand(
        height: 180,
        child: Stack(
          children: [
            const PositionedDirectional(
              start: -120,
              top: -150,
              child: LatticeMotif(size: 340, lightOpacity: 0.13),
            ),
            Column(
              children: [
                const VipTopBar(),
                Expanded(
                  child: SingleChildScrollView(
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
                              height: 16,
                              child: Text(
                                l.chatEyebrow,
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
                              height: 64,
                              child: Text(
                                l.chatTitle,
                                style: display(size: 30),
                              ),
                            ),
                          ),
                        ),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 120),
                          child: VipCard(
                            radius: 20,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(19),
                              child: Column(
                                children: [
                                  for (var i = 0; i < threads.length; i++)
                                    FadeSlideIn(
                                      delay: Duration(
                                        milliseconds: 180 + 60 * i,
                                      ),
                                      offset: Offset(
                                        context.isAr ? 0.04 : -0.04,
                                        0,
                                      ),
                                      child: _ThreadRow(
                                        data: threads[i],
                                        divider: i > 0,
                                        last: i == threads.length - 1,
                                        unread: _read.contains(i)
                                            ? 0
                                            : threads[i].unread,
                                        onTap: () => _open(i),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 420),
                          child: VipCard(
                            radius: 16,
                            color: VipColors.surfaceHighlight,
                            borderColor: VipColors.goldA(0.35),
                            child: SizedBox(
                              height: 74,
                              child: Stack(
                                children: [
                                  PositionedDirectional(
                                    start: 16,
                                    top: 14,
                                    child: VipIcon(
                                      'info',
                                      size: 18,
                                      color: VipColors.goldAccent,
                                    ),
                                  ),
                                  PositionedDirectional(
                                    start: 46,
                                    end: 14,
                                    top: 12,
                                    child: Text(
                                      l.chatNote,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: body(
                                        size: 12,
                                        color: VipColors.textSecondary,
                                        height: 1.6,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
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
}

/// Figma "thread": 84-tall row (83 visible + 1px divider). Avatar 13 from the
/// right, text 69, time and unread badge 13 from the left (card-inner values).
class _ThreadRow extends StatelessWidget {
  const _ThreadRow({
    required this.data,
    required this.divider,
    required this.last,
    required this.unread,
    required this.onTap,
  });

  final _ThreadData data;
  final bool divider;
  final bool last;
  final int unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hot = unread > 0;
    return PressScale(
      onTap: onTap,
      scale: 0.98,
      child: Container(
        height: divider && !last ? 84 : 83,
        decoration: BoxDecoration(
          border: divider
              ? Border(top: BorderSide(color: VipColors.borderSubtle))
              : null,
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              start: 13,
              top: 17,
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: VipColors.goldFill(0.08),
                  shape: BoxShape.circle,
                  border: Border.all(color: VipColors.goldA(0.45)),
                ),
                child: data.icon != null
                    ? VipIcon(data.icon!, size: 20)
                    : Text(
                        data.letter ?? '',
                        style: display(
                          size: 18.5,
                          weight: FontWeight.w600,
                          color: VipColors.goldAccent,
                        ),
                      ),
              ),
            ),
            PositionedDirectional(
              start: 69,
              end: 60,
              top: 14,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(top: 1),
                      child: Text(
                        data.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: body(size: 14, weight: data.boldWeight),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    height: 22,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: VipColors.goldA(data.goldChip ? 0.16 : 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        data.chip,
                        style: body(
                          size: 11,
                          weight: FontWeight.w800,
                          color: data.goldChip
                              ? VipColors.goldAccent
                              : VipColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              start: 69,
              top: 38,
              width: 220,
              child: Text(
                data.preview,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: body(
                  size: 12,
                  height: 1.5,
                  color: hot ? VipColors.textSecondary : VipColors.textTertiary,
                ),
              ),
            ),
            PositionedDirectional(
              end: 13,
              top: 16,
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                style: body(
                  size: 11,
                  color: hot ? VipColors.goldAccent : VipColors.textMuted,
                ),
                child: Text(data.time),
              ),
            ),
            PositionedDirectional(
              end: 13,
              top: 42,
              child: AnimatedScale(
                scale: hot ? 1 : 0,
                duration: const Duration(milliseconds: 320),
                curve: hot ? Curves.easeOutBack : Curves.easeInBack,
                child: _UnreadBadge(count: unread == 0 ? data.unread : unread),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gold unread counter that breathes softly to draw the eye.
class _UnreadBadge extends StatefulWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  State<_UnreadBadge> createState() => _UnreadBadgeState();
}

class _UnreadBadgeState extends State<_UnreadBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = localDigits(widget.count);
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => Container(
        width: 20,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: VipColors.gold,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: VipColors.goldA(0.45 * _c.value),
              blurRadius: 4 + 6 * _c.value,
            ),
          ],
        ),
        child: child,
      ),
      child: Text(
        label,
        style: body(size: 11, weight: FontWeight.w800, color: VipColors.ink),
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
