import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/session.dart';
import '../app/locale.dart';
import '../app/theme.dart';
import '../app/persona.dart';
import '../app/widgets.dart';
import 'new_support_screen.dart';
import 'ops_inquiry_screen.dart';

/// Asks the operations room: a real support request for a signed-in guest.
/// Before sign-in (this screen also opens from there) the demo chat stays.
Widget opsChannel() =>
    Session.isSignedIn ? const NewSupportScreen() : const OpsInquiryScreen();

/// Figma "19 · تواصل معنا · غامق" (node 13:417).
/// The operations-room channel opens a support request; the coordinator
/// channel opens the same chat on the coordinator thread.
class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  static List<(String, String)> _faq(AppLocalizations l) => [
    (l.contactFaq1Q, l.contactFaq1A),
    (l.contactFaq2Q, l.contactFaq2A),
    (l.contactFaq3Q, l.contactFaq3A),
  ];

  void _showAnswer(BuildContext context, (String, String) qa) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: VipColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 24),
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
              const SizedBox(height: 18),
              FadeSlideIn(child: Text(qa.$1, style: display(size: 18))),
              const SizedBox(height: 10),
              FadeSlideIn(
                delay: const Duration(milliseconds: 60),
                child: Text(
                  qa.$2,
                  style: body(
                    size: 13,
                    color: VipColors.textSecondary,
                    height: 1.7,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final faq = _faq(l);
    // Spacing follows Figma 19: hotline y 140 (150 tall), heading y 310,
    // channels from y 334 (66 tall, 12 apart), FAQ y 580.
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            const PositionedDirectional(
              start: -120,
              top: -120,
              child: LatticeMotif(size: 320, lightOpacity: 0.16),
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
                              height: 18,
                              child: Text(
                                l.contactEyebrow,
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
                              child: Text(
                                l.contactTitle,
                                style: display(size: 30),
                              ),
                            ),
                          ),
                        ),
                        const FadeSlideIn(
                          delay: Duration(milliseconds: 120),
                          child: _Hotline(),
                        ),
                        const SizedBox(height: 20),
                        _Heading(
                          child: FadeSlideIn(
                            delay: const Duration(milliseconds: 180),
                            child: SizedBox(
                              height: 24,
                              child: Text(
                                l.contactChannelsHeading,
                                style: body(
                                  size: 13,
                                  weight: FontWeight.w800,
                                  color: VipColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 240),
                          child: _Channel(
                            icon: 'chat',
                            title: l.contactOpsTitle,
                            sub: l.contactOpsSub,
                            onTap: () =>
                                Navigator.of(context)
                                    .push(vipRoute(opsChannel())),
                          ),
                        ),
                        const SizedBox(height: 12),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 300),
                          child: _Channel(
                            icon: 'user_gold',
                            title: l.contactCoordinatorTitle,
                            sub: Persona.coordinator,
                            onTap: () => Navigator.of(context).push(
                              vipRoute(
                                const OpsInquiryScreen(
                                  thread: ChatThread.coordinator,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 360),
                          child: _Channel(
                            icon: 'mail',
                            title: l.contactEmailTitle,
                            sub: 'vip@example.org',
                            onTap: () {
                              Clipboard.setData(
                                const ClipboardData(text: 'vip@example.org'),
                              );
                              showVipToast(context, l.contactEmailCopied);
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 420),
                          child: SizedBox(
                            height: 110,
                            child: VipCard(
                              radius: 20,
                              color: VipColors.goldFill(0.08),
                              borderColor: VipColors.goldA(0.35),
                              child: Stack(
                                children: [
                                  const PositionedDirectional(
                                    end: -8,
                                    top: 12,
                                    child: _SpinningGears(),
                                  ),
                                  PositionedDirectional(
                                    start: 16,
                                    top: 14,
                                    child: Text(
                                      l.contactFaqTitle,
                                      style: body(
                                        size: 13,
                                        weight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  for (var i = 0; i < faq.length; i++)
                                    PositionedDirectional(
                                      start: 16,
                                      end: 16,
                                      top: 37.0 + 20 * i,
                                      child: PressScale(
                                        onTap: () =>
                                            _showAnswer(context, faq[i]),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 3,
                                          ),
                                          child: Text(
                                            '— ${faq[i].$1}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: body(
                                              size: 12,
                                              color: VipColors.textSecondary,
                                            ),
                                          ),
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

/// Figma "hotline": 150-tall highlight card; text 16 from the start edge, the
/// gold call button 28 from the end edge inside an 80 pulse ring (inner values).
class _Hotline extends StatelessWidget {
  const _Hotline();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: VipCard(
        radius: 26,
        color: VipColors.surfaceHighlight,
        borderColor: VipColors.goldA(0.35),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: Stack(
            children: [
              const PositionedDirectional(
                end: -52,
                top: -22,
                child: LatticeMotif(size: 190, lightOpacity: 0.35),
              ),
              PositionedDirectional(
                start: 16,
                top: 20,
                child: Text(
                  context.l10n.contactHotlineTitle,
                  style: body(
                    size: 12,
                    weight: FontWeight.w800,
                    color: VipColors.goldText,
                  ),
                ),
              ),
              PositionedDirectional(
                start: 16,
                top: 40,
                child: Text(localDigits('16000'), style: display(size: 44)),
              ),
              PositionedDirectional(
                start: 16,
                top: 96,
                child: Text(
                  context.l10n.contactHotlineHours,
                  style: body(size: 11, color: VipColors.textTertiary),
                ),
              ),
              const PositionedDirectional(
                end: 20,
                top: 36,
                child: _PulseRing(),
              ),
              PositionedDirectional(
                end: 28,
                top: 44,
                child: PressScale(
                  scale: 0.9,
                  onTap: () => showVipToast(
                    context,
                    context.l10n.contactCallingHotline,
                    icon: 'phone',
                  ),
                  child: Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: VipColors.action,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: VipColors.shadow,
                          blurRadius: 12,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: VipIcon(
                      'phone',
                      size: 24,
                      color: VipColors.onAction,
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

/// The static 80 ring from Figma plus an expanding ripple that loops.
class _PulseRing extends StatefulWidget {
  const _PulseRing();

  @override
  State<_PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<_PulseRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 80,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = Curves.easeOut.transform(_c.value);
          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: VipColors.goldA(0.35)),
                ),
              ),
              Transform.scale(
                scale: 0.8 + 0.55 * t,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: VipColors.goldA(0.5 * (1 - t)),
                      width: 1.5,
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
}

class _SpinningGears extends StatefulWidget {
  const _SpinningGears();

  @override
  State<_SpinningGears> createState() => _SpinningGearsState();
}

class _SpinningGearsState extends State<_SpinningGears>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => Transform.rotate(
        angle: (Curves.easeInOut.transform(_c.value) - 0.5) * 0.12,
        child: child,
      ),
      child: const Opacity(
        opacity: 0.7,
        child: VipIcon('gears', width: 96, height: 80),
      ),
    );
  }
}

/// Figma "channel": 66-tall card; icon disc 16 from the right, text 68,
/// chevron 14 from the left (inner values).
class _Channel extends StatelessWidget {
  const _Channel({
    required this.icon,
    required this.title,
    required this.sub,
    required this.onTap,
  });

  final String icon;
  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      scale: 0.98,
      onTap: onTap,
      child: SizedBox(
        height: 66,
        child: VipCard(
          radius: 18,
          child: Stack(
            children: [
              PositionedDirectional(
                start: 16,
                top: 11,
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
              PositionedDirectional(
                start: 68,
                end: 40,
                top: 11,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(size: 14, weight: FontWeight.w800),
                ),
              ),
              PositionedDirectional(
                start: 68,
                end: 40,
                top: 33,
                child: Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(size: 11, color: VipColors.textTertiary),
                ),
              ),
              const PositionedDirectional(
                end: 14,
                top: 21,
                child: VipIcon('c_chev', size: 20),
              ),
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
