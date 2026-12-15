import 'dart:async';

import 'package:flutter/material.dart';

import '../app/locale.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/widgets.dart';

/// Which conversation [OpsInquiryScreen] shows. The operations room is the
/// Figma screen "42 · استفسار لغرفة العمليات"; the other two reuse the same
/// chat layout for the threads listed on "38 · الدردشة".
enum ChatThread { ops, general, coordinator }

/// Figma "42 · استفسار لغرفة العمليات · ضيف · غامق" (node 26:1101).
/// Live demo chat: sending adds a bubble, then a typing indicator and a
/// canned reply from the service team.
class OpsInquiryScreen extends StatefulWidget {
  const OpsInquiryScreen({super.key, this.thread = ChatThread.ops});

  final ChatThread thread;

  @override
  State<OpsInquiryScreen> createState() => _OpsInquiryScreenState();
}

/// Text that is resolved when shown, so the conversation follows the app
/// language even after it changes.
typedef _Text = String Function(AppLocalizations l);

class _Msg {
  _Msg.out(this.text, this.time)
    : incoming = false,
      sender = null,
      status = false;
  _Msg.inc(this.sender, this.text, this.time) : incoming = true, status = false;
  _Msg.status(this.text)
    : incoming = false,
      sender = null,
      time = '',
      status = true;

  final bool incoming;
  final bool status;
  final _Text? sender;
  final _Text text;

  /// Written with Latin digits; shown through [localDigits].
  final String time;
  bool animate = false;
}

class _ThreadSpec {
  const _ThreadSpec({
    required this.title,
    required this.subtitle,
    required this.sender,
    required this.replies,
    this.icon,
    this.letter,
  });

  final String title;
  final String subtitle;
  final String sender;
  final List<String> replies;
  final String? icon;
  final String? letter;
}

_ThreadSpec _specFor(ChatThread thread, AppLocalizations l) {
  switch (thread) {
    case ChatThread.ops:
      return _ThreadSpec(
        title: l.opsTitle,
        subtitle: l.opsSubtitle,
        sender: l.opsTitle,
        icon: 'chat',
        replies: [l.opsReply1, l.opsReply2, l.opsReply3],
      );
    case ChatThread.general:
      return _ThreadSpec(
        title: l.opsGeneralTitle,
        subtitle: l.opsGeneralSubtitle,
        sender: l.opsCommittee,
        icon: 'c_users',
        replies: [l.opsGeneralReply1, l.opsGeneralReply2],
      );
    case ChatThread.coordinator:
      return _ThreadSpec(
        title: Persona.coordinator,
        subtitle: l.opsCoordinatorSubtitle,
        sender: Persona.coordinator,
        letter: Persona.coordinatorInitial,
        replies: [l.opsCoordinatorReply1, l.opsCoordinatorReply2],
      );
  }
}

class _OpsInquiryScreenState extends State<OpsInquiryScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _focus = FocusNode();
  final List<Timer> _timers = [];
  late final List<_Msg> _messages = _seed();
  bool _typing = false;
  int _replyIx = 0;
  int _minute = 0;
  bool _hasText = false;

  static List<String> _types(AppLocalizations l) => [
    l.opsTypeStay,
    l.opsTypeTransport,
    l.opsTypeProgram,
    l.opsTypeSpecial,
  ];
  int _type = 0;

  static List<String> _quick(AppLocalizations l) => [
    l.opsQuickUrgent,
    l.opsQuickCar,
    l.opsTypeProgram,
  ];

  _ThreadSpec _spec(AppLocalizations l) => _specFor(widget.thread, l);

  List<_Msg> _seed() {
    switch (widget.thread) {
      case ChatThread.ops:
        String ops(AppLocalizations l) => l.opsTitle;
        return [
          _Msg.out((l) => l.opsSeedOps1, '10:02'),
          _Msg.inc(ops, (l) => l.opsSeedOps2, '10:05'),
          _Msg.status((l) => l.opsSeedOpsStatus),
          _Msg.inc(ops, (l) => l.opsSeedOps3(Persona.room), '10:40'),
        ];
      case ChatThread.general:
        String committee(AppLocalizations l) => l.opsCommittee;
        return [
          _Msg.inc(committee, (l) => l.opsSeedGeneral1, '15:00'),
          _Msg.inc(committee, (l) => l.opsSeedGeneral2, '15:12'),
        ];
      case ChatThread.coordinator:
        return [
          _Msg.out((l) => l.opsSeedCoordinator1, '14:40'),
          _Msg.inc(
            (_) => Persona.coordinator,
            (l) => l.opsSeedCoordinator2,
            '14:45',
          ),
        ];
    }
  }

  String _now() => '10:${(41 + (_minute++ % 19)).toString().padLeft(2, '0')}';

  void _send([String? quick]) {
    final text = (quick ?? _input.text).trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_Msg.out((_) => text, _now())..animate = true);
      if (quick == null) {
        _input.clear();
        _hasText = false;
      }
    });
    _toBottom();
    _timers.add(
      Timer(const Duration(milliseconds: 650), () {
        if (!mounted) return;
        setState(() => _typing = true);
        _toBottom();
      }),
    );
    _timers.add(
      Timer(const Duration(milliseconds: 2200), () {
        if (!mounted) return;
        final ix = _replyIx++;
        final thread = widget.thread;
        setState(() {
          _typing = false;
          _messages.add(
            _Msg.inc((l) => _specFor(thread, l).sender, (l) {
              final replies = _specFor(thread, l).replies;
              return replies[ix % replies.length];
            }, _now())..animate = true,
          );
        });
        _toBottom();
      }),
    );
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _pickType() async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: VipColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Builder(
        builder: (context) {
          final types = _types(context.l10n);
          return SafeArea(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: VipColors.borderStrong,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      context.l10n.opsInquiryType,
                      style: display(size: 18),
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (var i = 0; i < types.length; i++)
                    FadeSlideIn(
                      delay: Duration(milliseconds: 40 * i),
                      child: PressScale(
                        onTap: () => Navigator.of(context).pop(i),
                        child: Container(
                          height: 52,
                          margin: const EdgeInsetsDirectional.only(top: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          decoration: BoxDecoration(
                            color: i == _type
                                ? VipColors.goldA(0.12)
                                : VipColors.bgBase,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: i == _type
                                  ? VipColors.goldA(0.45)
                                  : VipColors.borderDefault,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  types[i],
                                  style: body(
                                    size: 14,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (i == _type) const VipIcon('check', size: 18),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (picked != null && mounted) setState(() => _type = picked);
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _input.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final isOps = widget.thread == ChatThread.ops;
    final topPad = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: Stack(
        children: [
          // Background motifs (Figma: lattice 470 at x -40 y 180, gears at x 250 y 90).
          PositionedDirectional(
            end: -40,
            top: topPad + 180,
            child: const IgnorePointer(
              child: Opacity(
                opacity: 0.6,
                child: VipIcon('lattice', size: 470),
              ),
            ),
          ),
          PositionedDirectional(
            start: -20,
            top: topPad + 90,
            child: const IgnorePointer(
              child: Opacity(
                opacity: 0.12,
                child: VipIcon('gears', width: 160, height: 133),
              ),
            ),
          ),
          Column(
            children: [
              _Header(spec: _spec(l), topPad: topPad, typing: _typing),
              if (isOps)
                FadeSlideIn(
                  delay: const Duration(milliseconds: 60),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      16,
                      12,
                      16,
                      0,
                    ),
                    child: _InquiryType(
                      value: _types(l)[_type],
                      onTap: _pickType,
                    ),
                  ),
                ),
              Expanded(
                child: ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 20),
                  itemCount: _messages.length + (_typing ? 1 : 0),
                  itemBuilder: (context, i) {
                    final Widget child;
                    if (i == _messages.length) {
                      child = const _Appear(
                        incoming: true,
                        child: _TypingBubble(),
                      );
                    } else {
                      final m = _messages[i];
                      final Widget bubble = m.status
                          ? _StatusChip(text: m.text(l))
                          : _Bubble(msg: m);
                      child = m.animate
                          ? _Appear(incoming: m.incoming, child: bubble)
                          : FadeSlideIn(
                              delay: Duration(milliseconds: 120 + 60 * i),
                              child: bubble,
                            );
                    }
                    return Padding(
                      padding: EdgeInsetsDirectional.only(top: i == 0 ? 0 : 10),
                      child: child,
                    );
                  },
                ),
              ),
              if (isOps)
                FadeSlideIn(
                  delay: const Duration(milliseconds: 360),
                  child: _QuickReplies(labels: _quick(l), onTap: _send),
                ),
              if (isOps) const SizedBox(height: 8),
              _Composer(
                controller: _input,
                focus: _focus,
                active: _hasText,
                onChanged: (v) {
                  final has = v.trim().isNotEmpty;
                  if (has != _hasText) setState(() => _hasText = has);
                },
                onSend: () => _send(),
                onAttach: () =>
                    showVipToast(context, l.opsAttachUnavailable, icon: 'info'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Figma "chat header": 76 tall card strip under the status bar.
class _Header extends StatelessWidget {
  const _Header({
    required this.spec,
    required this.topPad,
    required this.typing,
  });

  final _ThreadSpec spec;
  final double topPad;
  final bool typing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.only(top: topPad),
      decoration: const BoxDecoration(
        color: VipColors.surfaceCard,
        border: Border(bottom: BorderSide(color: VipColors.borderSubtle)),
      ),
      child: SizedBox(
        height: 75,
        child: Stack(
          children: [
            PositionedDirectional(
              start: 19,
              top: 27,
              child: PressScale(
                onTap: () => Navigator.of(context).maybePop(),
                child: const VipIcon('back', size: 22),
              ),
            ),
            PositionedDirectional(
              start: 49,
              top: 16,
              child: FadeSlideIn(
                child: _Avatar(icon: spec.icon, letter: spec.letter),
              ),
            ),
            PositionedDirectional(
              start: 105,
              end: 16,
              top: 18,
              child: FadeSlideIn(
                delay: const Duration(milliseconds: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 22,
                      child: Text(
                        spec.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: body(size: 15, weight: FontWeight.w800),
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Text(
                        typing ? context.l10n.opsTyping : spec.subtitle,
                        key: ValueKey(typing),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: body(
                          size: 12,
                          color: typing
                              ? VipColors.goldAccent
                              : VipColors.textTertiary,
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

class _Avatar extends StatelessWidget {
  const _Avatar({this.icon, this.letter});

  final String? icon;
  final String? letter;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: VipColors.goldA(0.08),
        shape: BoxShape.circle,
        border: Border.all(color: VipColors.goldA(0.45)),
      ),
      child: icon != null
          ? VipIcon(icon!, size: 20)
          : Text(
              letter ?? '',
              style: display(
                size: 18.5,
                weight: FontWeight.w600,
                color: VipColors.goldAccent,
              ),
            ),
    );
  }
}

/// Figma "inquiry type": 56-tall card, label 16 from the right, chevron 15 from the left.
class _InquiryType extends StatelessWidget {
  const _InquiryType({required this.value, required this.onTap});

  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scale: 0.98,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: VipColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: VipColors.borderSubtle),
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              start: 16,
              top: 7,
              child: Text(
                context.l10n.opsInquiryType,
                style: body(size: 11, color: VipColors.textTertiary),
              ),
            ),
            PositionedDirectional(
              start: 16,
              end: 40,
              top: 25,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.4),
                      end: Offset.zero,
                    ).animate(a),
                    child: child,
                  ),
                ),
                layoutBuilder: (current, previous) => Stack(
                  alignment: AlignmentDirectional.centerStart,
                  children: [...previous, ?current],
                ),
                child: Text(
                  value,
                  key: ValueKey(value),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(size: 14, weight: FontWeight.w700),
                ),
              ),
            ),
            const PositionedDirectional(
              end: 14,
              top: 18,
              child: VipIcon('c_chev', size: 18),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chat bubble (Figma component 23:762): 270 wide, incoming on the start
/// side (right in Arabic), the guest's own messages on the end side.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.msg});

  final _Msg msg;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final inc = msg.incoming;
    final fg = inc ? VipColors.textPrimary : VipColors.ink;
    return Align(
      alignment: inc
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: Container(
        width: 270,
        padding: EdgeInsetsDirectional.fromSTEB(
          inc ? 13 : 14,
          inc ? 9 : 10,
          inc ? 13 : 14,
          inc ? 7 : 8,
        ),
        decoration: BoxDecoration(
          color: inc ? VipColors.surfaceCard : VipColors.gold,
          border: inc ? Border.all(color: VipColors.borderSubtle) : null,
          borderRadius: BorderRadiusDirectional.only(
            topEnd: const Radius.circular(18),
            topStart: const Radius.circular(18),
            bottomEnd: Radius.circular(inc ? 18 : 6),
            bottomStart: Radius.circular(inc ? 6 : 18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (inc && msg.sender != null) ...[
              Text(
                msg.sender!(l),
                style: body(
                  size: 11,
                  weight: FontWeight.w800,
                  color: VipColors.goldAccent,
                ),
              ),
              const SizedBox(height: 4),
            ],
            Text(msg.text(l), style: body(size: 13, color: fg, height: 1.6)),
            const SizedBox(height: 4),
            Text(
              localDigits(msg.time),
              textAlign: TextAlign.end,
              style: body(
                size: 10,
                color: inc
                    ? VipColors.textMuted
                    : VipColors.ink.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// New messages grow out of their bubble's tail corner.
class _Appear extends StatelessWidget {
  const _Appear({required this.incoming, required this.child});

  final bool incoming;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - t)),
          child: Transform.scale(
            scale: 0.85 + 0.15 * t,
            alignment: incoming
                ? AlignmentDirectional.bottomStart
                : AlignmentDirectional.bottomEnd,
            child: child,
          ),
        ),
      ),
      child: child,
    );
  }
}

class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: VipColors.surfaceCard,
          border: Border.all(color: VipColors.borderSubtle),
          borderRadius: const BorderRadiusDirectional.only(
            topEnd: Radius.circular(18),
            topStart: Radius.circular(18),
            bottomEnd: Radius.circular(18),
            bottomStart: Radius.circular(6),
          ),
        ),
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                Builder(
                  builder: (context) {
                    final p = ((_c.value - i * 0.18) % 1.0);
                    final up = p < 0.5
                        ? Curves.easeInOut.transform(p * 2)
                        : Curves.easeInOut.transform((1 - p) * 2);
                    return Transform.translate(
                      offset: Offset(0, -4 * up),
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: VipColors.goldAccent.withValues(
                            alpha: 0.4 + 0.6 * up,
                          ),
                          shape: BoxShape.circle,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Figma "status": 32-tall row with a centred 24-tall gold chip.
class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: Center(
        child: Container(
          height: 24,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: VipColors.goldA(0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              text,
              style: body(
                size: 11,
                weight: FontWeight.w800,
                color: VipColors.goldAccent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma "quick replies": 60 tall, chips 24 tall at y 18, 16 from the right, 8 apart.
class _QuickReplies extends StatelessWidget {
  const _QuickReplies({required this.labels, required this.onTap});

  final List<String> labels;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 18),
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              PressScale(
                onTap: () => onTap(labels[i]),
                child: Container(
                  height: 24,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: VipColors.goldA(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: VipColors.borderDefault),
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      labels[i],
                      style: body(
                        size: 11,
                        weight: FontWeight.w800,
                        color: VipColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Figma "Chat composer" (23:764): 76 tall, attach 12 from the start edge,
/// 46-tall field, 44 gold send button 12 from the end edge.
class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.focus,
    required this.active,
    required this.onChanged,
    required this.onSend,
    required this.onAttach,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final bool active;
  final ValueChanged<String> onChanged;
  final VoidCallback onSend;
  final VoidCallback onAttach;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: VipColors.surfaceCard,
        border: Border(top: BorderSide(color: VipColors.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 75,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 17),
                child: PressScale(
                  onTap: onAttach,
                  child: const SizedBox(
                    width: 36,
                    height: 36,
                    child: Center(child: VipIcon('c_clip', size: 20)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(top: 12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 46,
                    padding: const EdgeInsetsDirectional.only(
                      start: 15,
                      end: 15,
                    ),
                    decoration: BoxDecoration(
                      color: VipColors.bgBase,
                      borderRadius: BorderRadius.circular(23),
                      border: Border.all(
                        color: active
                            ? VipColors.goldA(0.45)
                            : VipColors.borderDefault,
                      ),
                    ),
                    alignment: AlignmentDirectional.centerStart,
                    child: TextField(
                      controller: controller,
                      focusNode: focus,
                      onChanged: onChanged,
                      onSubmitted: (_) => onSend(),
                      textInputAction: TextInputAction.send,
                      cursorColor: VipColors.gold,
                      style: body(size: 13),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: context.l10n.opsComposerHint,
                        hintStyle: body(size: 13, color: VipColors.textMuted),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 13),
                child: PressScale(
                  onTap: onSend,
                  scale: 0.9,
                  child: AnimatedScale(
                    scale: active ? 1.06 : 1,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutBack,
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: VipColors.gold,
                        shape: BoxShape.circle,
                        boxShadow: [
                          if (active)
                            BoxShadow(
                              color: VipColors.goldA(0.35),
                              blurRadius: 14,
                            ),
                        ],
                      ),
                      child: const VipIcon('send', size: 20),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
  }
}
