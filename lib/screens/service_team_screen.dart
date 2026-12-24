import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../api/travel.dart';
import '../app/dial.dart';
import '../app/locale.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/widgets.dart';

/// Figma "10 · فريق خدمتكم · غامق" (node 5:86).
class ServiceTeamScreen extends StatelessWidget {
  const ServiceTeamScreen({super.key});

  static const _step = Duration(milliseconds: 60);

  // Demo team (fictional). The driver and coordinator come from the persona.
  void _call(BuildContext context, String who) =>
      showVipToast(context, context.l10n.teamCalling(who), icon: 'phone');

  void _message(BuildContext context, String who) =>
      showVipToast(context, context.l10n.teamChatOpened(who), icon: 'chat');

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Figma lattice: x 190, y −120, 320 square.
            const PositionedDirectional(
              start: -120,
              top: -120,
              child: LatticeBackground(size: 320, opacity: 0.5),
            ),
            Column(
              children: [
                const VipTopBar(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      16,
                      2,
                      16,
                      24,
                    ),
                    children: [
                      FadeSlideIn(
                        child: _Inset(
                          child: SizedBox(
                            height: 18,
                            child: Text(
                              l.teamEyebrow,
                              style: body(
                                size: 12,
                                weight: FontWeight.w800,
                                color: VipColors.goldText,
                              ),
                            ),
                          ),
                        ),
                      ),
                      FadeSlideIn(
                        delay: _step,
                        child: _Inset(
                          child: SizedBox(
                            height: 54,
                            child: Text(l.teamTitle, style: display(size: 30)),
                          ),
                        ),
                      ),
                      // y 136 orbit block; its lowest avatar ends at y 398.
                      FadeSlideIn(delay: _step * 2, child: const _TeamOrbit()),
                      FadeSlideIn(
                        delay: _step * 3,
                        child: _CoordinatorCard(
                          onCall: () => _call(context, l.teamWhoCoordinator),
                          onMessage: () =>
                              _message(context, l.teamWhoCoordinator),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // y 490 heading, members from y 514 every 80.
                      FadeSlideIn(
                        delay: _step * 4,
                        child: _Inset(
                          child: SizedBox(
                            height: 24,
                            child: Text(
                              l.teamOthers,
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
                        delay: _step * 5,
                        child: _Member(
                          initial: Persona.driverInitial,
                          name: Persona.driver,
                          sub: l.teamDriverSub(Persona.plate),
                          onCall: () => callDriver(context),
                          onMessage: () => _message(context, l.teamWhoDriver),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FadeSlideIn(
                        delay: _step * 6,
                        child: _ReceptionMember(
                          onMessage: () =>
                              _message(context, l.teamWhoReception),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FadeSlideIn(
                        delay: _step * 7,
                        child: _Member(
                          initial: l.teamOpsInitial,
                          name: l.teamOpsName,
                          sub: l.teamOpsSub,
                          onCall: () => _call(context, l.teamWhoOps),
                          onMessage: () => _message(context, l.teamWhoOps),
                        ),
                      ),
                    ],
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

/// Headings sit 20 from the screen edge (4 more than the 16 content inset).
class _Inset extends StatelessWidget {
  const _Inset({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: child);
}

/// Coordinator in the middle of two orbits with the rest of the team on the
/// outer ring. A soft "available" pulse radiates from the coordinator and a
/// gold spark travels round the outer orbit.
class _TeamOrbit extends StatefulWidget {
  const _TeamOrbit();

  @override
  State<_TeamOrbit> createState() => _TeamOrbitState();
}

class _TeamOrbitState extends State<_TeamOrbit>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // Figma block 358 wide from y 136; orbit centre at (179, 125), outer
    // radius 120. Everything is placed relative to the centre so it stays
    // centred on narrower phones.
    return SizedBox(
      height: 262,
      child: LayoutBuilder(
        builder: (context, box) {
          final cx = box.maxWidth / 2;
          const cy = 125.0;
          Widget at(double dx, double dy, double size, Widget child) =>
              PositionedDirectional(
                end: cx + dx - size / 2,
                top: cy + dy - size / 2,
                width: size,
                height: size,
                child: child,
              );
          Widget label(double dx, double top, String text) =>
              PositionedDirectional(
                end: cx + dx - 60,
                width: 120,
                top: top,
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: body(
                    size: 10,
                    weight: FontWeight.w700,
                    color: VipColors.textSecondary,
                  ),
                ),
              );
          return Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedBuilder(
                animation: _c,
                builder: (context, _) => Positioned.fill(
                  child: CustomPaint(
                    painter: _OrbitPainter(center: Offset(cx, cy), t: _c.value),
                  ),
                ),
              ),
              // Coordinator: gold 60 circle at the centre.
              at(
                0,
                0,
                60,
                Container(
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: VipColors.gold,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    Persona.coordinatorInitial,
                    style: display(size: 26.4, color: VipColors.ink),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 162,
                child: Text(
                  Persona.coordinator,
                  textAlign: TextAlign.center,
                  style: body(size: 14, weight: FontWeight.w800),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 184,
                child: Text(
                  l.teamCoordinatorRole,
                  textAlign: TextAlign.center,
                  style: body(size: 11, color: VipColors.goldText),
                ),
              ),
              // Satellites at −150°, −30° and 90° on the outer orbit.
              at(-103.92, -60, 40, _Avatar(initial: Persona.driverInitial)),
              label(-103.92, 87, l.teamDriverLabel),
              at(
                103.92,
                -60,
                40,
                ValueListenableBuilder(
                  valueListenable: TravelService.current,
                  builder: (context, trip, _) =>
                      _Avatar(initial: _officerInitial(trip)),
                ),
              ),
              label(103.92, 87, l.teamReceptionLabel),
              at(0, 120, 40, _Avatar(initial: l.teamOpsInitial)),
              label(-53.5, 226, l.teamOpsLabel),
              // "Available now" chip: Figma x 20, y 140 (4 inside the block).
              PositionedDirectional(
                end: 4,
                top: 4,
                child: GoldChip(
                  label: l.teamAvailableNow,
                  color: VipColors.successTint,
                  textColor: VipColors.success,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter({required this.center, required this.t});

  final Offset center;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, 119.5, ring..color = VipColors.goldA(0.35));
    canvas.drawCircle(center, 69.5, ring..color = VipColors.goldA(0.16));

    // Availability pulse: two staggered rings expanding from the coordinator.
    for (final phase in [0.0, 0.5]) {
      final p = (t * 2 + phase) % 1.0;
      canvas.drawCircle(
        center,
        30 + p * 40,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = VipColors.gold.withValues(alpha: 0.45 * (1 - p)),
      );
    }

    // Spark travelling round the outer orbit, with a short fading tail.
    for (var i = 0; i < 8; i++) {
      final a = -math.pi / 2 + (t - i * 0.006) * math.pi * 2;
      final pos = center + Offset(math.cos(a), math.sin(a)) * 119.5;
      canvas.drawCircle(
        pos,
        i == 0 ? 2.6 : 2.2 - i * 0.2,
        Paint()..color = VipColors.goldAccent.withValues(alpha: 1 - i / 8),
      );
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter old) => old.t != t || old.center != center;
}

/// 40 avatar with a gold-tinted fill and initial (Figma "avatar").
class _Avatar extends StatelessWidget {
  const _Avatar({required this.initial, this.base});

  final String initial;
  final Color? base;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        // Opaque so the orbit line does not run through the avatar.
        color: Color.alphaBlend(
          VipColors.goldA(0.08),
          base ?? VipColors.tintBase,
        ),
        shape: BoxShape.circle,
        border: Border.all(color: VipColors.goldA(0.45)),
      ),
      child: Text(
        initial,
        style: display(size: 17.6, color: VipColors.goldAccent),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.fill,
    this.iconColor,
    this.border,
    this.onTap,
  });

  final String icon;
  final Color fill;
  final Color? iconColor;
  final Color? border;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scale: 0.9,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: border == null ? null : Border.all(color: border!),
        ),
        child: VipIcon(icon, size: 20, color: iconColor),
      ),
    );
  }
}

/// Figma "coordinator actions" 358×72 highlight card.
class _CoordinatorCard extends StatelessWidget {
  const _CoordinatorCard({required this.onCall, required this.onMessage});

  final VoidCallback onCall;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: VipColors.surfaceHighlight,
        borderRadius: BorderRadius.circular(22),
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
        children: [
          PositionedDirectional(
            start: 15,
            end: 110,
            top: 13,
            child: Text(
              context.l10n.teamDirectContact,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(size: 13, weight: FontWeight.w800),
            ),
          ),
          PositionedDirectional(
            start: 15,
            end: 110,
            top: 37,
            child: Text(
              context.l10n.teamRepliesInMinutes,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(size: 11, color: VipColors.textTertiary),
            ),
          ),
          PositionedDirectional(
            end: 15,
            top: 15,
            child: _RoundAction(
              icon: 'phone',
              fill: VipColors.action,
              iconColor: VipColors.onAction,
              onTap: onCall,
            ),
          ),
          PositionedDirectional(
            end: 63,
            top: 15,
            child: _RoundAction(
              icon: 'chat',
              fill: VipColors.goldA(0.16),
              border: VipColors.goldA(0.35),
              onTap: onMessage,
            ),
          ),
        ],
      ),
    );
  }
}

String _officerInitial(GuestTrip? trip) {
  final name = trip?.officers.firstOrNull?.name ?? '';
  return name.isEmpty ? '–' : name.characters.first;
}

/// The officer who meets the guest at the airport, once there is one.
class _ReceptionMember extends StatelessWidget {
  const _ReceptionMember({required this.onMessage});

  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: TravelService.current,
    builder: (context, trip, _) {
      final l = context.l10n;
      final officer = trip?.officers.firstOrNull;
      return _Member(
        initial: _officerInitial(trip),
        name: officer?.name ?? l.teamReceptionLabel,
        sub: officer == null
            ? l.teamReceptionNotSet
            : officer.title.isEmpty
            ? l.teamReceptionLabel
            : officer.title,
        onCall: () => callReception(context, officer?.phone ?? ''),
        onMessage: onMessage,
      );
    },
  );
}

/// Team member row card (Figma 358×68).
class _Member extends StatelessWidget {
  const _Member({
    required this.initial,
    required this.name,
    required this.sub,
    required this.onCall,
    required this.onMessage,
  });

  final String initial;
  final String name;
  final String sub;
  final VoidCallback onCall;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 68,
      child: VipCard(
        radius: 18,
        child: Stack(
          children: [
            PositionedDirectional(
              start: 15,
              top: 13,
              child: _Avatar(initial: initial, base: VipColors.surfaceCard),
            ),
            PositionedDirectional(
              start: 67,
              end: 110,
              top: 13,
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: body(size: 14, weight: FontWeight.w800),
              ),
            ),
            PositionedDirectional(
              start: 67,
              end: 110,
              top: 35,
              child: Text(
                sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: body(size: 11, color: VipColors.textTertiary),
              ),
            ),
            PositionedDirectional(
              end: 15,
              top: 13,
              child: _RoundAction(
                icon: 'phone',
                fill: VipColors.goldA(0.12),
                onTap: onCall,
              ),
            ),
            PositionedDirectional(
              end: 61,
              top: 13,
              child: _RoundAction(
                icon: 'chat',
                fill: VipColors.goldA(0.08),
                onTap: onMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
