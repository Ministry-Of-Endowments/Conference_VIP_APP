import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../api/session.dart';

import '../app/dial.dart';
import '../app/locale.dart';
import '../app/persona.dart';
import '../app/session_refresh.dart';
import '../app/theme.dart';
import '../app/widgets.dart';

/// Figma "21 · سيارتي · غامق".
class MyCarScreen extends StatelessWidget {
  const MyCarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SessionRebuild(
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const VipTopBar(),
              Expanded(
                child: ProfileRefresh(
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Inset(
                                child: FadeSlideIn(
                                  child: SizedBox(
                                    height: 18,
                                    child: Text(
                                      l.myCarSection,
                                      style: body(
                                        size: 12,
                                        weight: FontWeight.w800,
                                        color: VipColors.goldText,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              _Inset(
                                child: FadeSlideIn(
                                  delay: const Duration(milliseconds: 60),
                                  child: SizedBox(
                                    height: 58,
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l.myCarTitle,
                                          style: display(size: 30),
                                        ),
                                        const Spacer(),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 10,
                                          ),
                                          child: GoldChip(
                                            label: l.myCarWaitingChip,
                                            color: VipColors.successTint,
                                            textColor: VipColors.success,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const FadeSlideIn(
                                delay: Duration(milliseconds: 120),
                                child: _CarHero(),
                              ),
                              const SizedBox(height: 16),
                              FadeSlideIn(
                                delay: const Duration(milliseconds: 180),
                                child: _DriverCard(
                                  onCall: () => callDriver(context),
                                ),
                              ),
                              const SizedBox(height: 14),
                              const FadeSlideIn(
                                delay: Duration(milliseconds: 240),
                                child: _WaitingCard(),
                              ),
                              const Spacer(),
                              const SizedBox(height: 24),
                            ],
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

BoxDecoration _cardDecoration({
  required Color color,
  required Color border,
  double radius = 20,
}) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: border),
  boxShadow: [
    BoxShadow(
      color: VipColors.shadow,
      blurRadius: 24,
      spreadRadius: -6,
      offset: const Offset(0, 8),
    ),
  ],
);

/// Hero 358×260: car outline floats gently over the lattice, plate below.
class _CarHero extends StatefulWidget {
  const _CarHero();

  @override
  State<_CarHero> createState() => _CarHeroState();
}

class _CarHeroState extends State<_CarHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260,
      clipBehavior: Clip.antiAlias,
      decoration: _cardDecoration(
        color: VipColors.surfaceHighlight,
        border: VipColors.goldA(0.35),
        radius: 22,
      ),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          const Positioned(
            top: -11,
            child: IgnorePointer(
              child: LatticeBackground(size: 200, opacity: 0.7),
            ),
          ),
          Positioned(
            top: 39,
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, -3 * math.sin(_c.value * math.pi * 2)),
                child: child,
              ),
              child: const VipIcon('a_car_big', size: 120),
            ),
          ),
          Positioned(top: 169, child: _Plate()),
          Positioned(
            top: 225,
            left: 16,
            right: 16,
            child: Text(
              Persona.carModel,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(
                size: 12,
                weight: FontWeight.w700,
                color: VipColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Egyptian plate 160×44: green band with "Egypt" in both scripts, plate
/// number below.
class _Plate extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      height: 44,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: VipColors.plateBg,
        borderRadius: BorderRadius.circular(8),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: VipColors.borderStrong),
      ),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 12,
            child: Container(
              color: VipColors.success,
              alignment: Alignment.center,
              child: Text(
                context.l10n.myCarPlateBand,
                style: body(
                  size: 7,
                  weight: FontWeight.w800,
                  color: Colors.white,
                  height: 1,
                ),
              ),
            ),
          ),
          Positioned(
            top: 15,
            child: Text(
              Persona.plate,
              style: body(
                size: 20,
                weight: FontWeight.w800,
                color: VipColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverCard extends StatelessWidget {
  const _DriverCard({required this.onCall});

  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      height: 86,
      decoration: _cardDecoration(
        color: VipColors.surfaceCard,
        border: VipColors.borderSubtle,
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            start: 15,
            top: 17,
            child: ValueListenableBuilder<Uint8List?>(
              valueListenable: Session.driverPhoto,
              builder: (context, photo, _) => Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: VipColors.goldFill(0.12),
                  shape: BoxShape.circle,
                  border: Border.all(color: VipColors.goldA(0.45)),
                ),
                child: photo != null
                    ? Image.memory(
                        photo,
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      )
                    : Text(
                        Persona.driverInitial,
                        style: display(
                          size: 22.88,
                          color: VipColors.goldAccent,
                        ),
                      ),
              ),
            ),
          ),
          PositionedDirectional(
            start: 79,
            end: 64,
            top: 19,
            child: Text(
              Persona.driver,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(size: 15, weight: FontWeight.w800),
            ),
          ),
          PositionedDirectional(
            start: 79,
            end: 64,
            top: 45,
            child: Text(
              l.myCarDriverRole,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(size: 11, color: VipColors.textTertiary),
            ),
          ),
          PositionedDirectional(
            end: 15,
            top: 22,
            child: _RoundButton(
              icon: 'a_phone_ink',
              color: VipColors.action,
              onTap: onCall,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scale: 0.9,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: VipIcon(icon, size: 20),
      ),
    );
  }
}

class _WaitingCard extends StatelessWidget {
  const _WaitingCard();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      height: 96,
      decoration: _cardDecoration(
        color: VipColors.surfaceCard,
        border: VipColors.borderSubtle,
      ),
      child: Stack(
        children: [
          const PositionedDirectional(
            start: 15,
            top: 17,
            child: VipIcon('pin_gold', size: 20),
          ),
          PositionedDirectional(
            start: 43,
            top: 17,
            child: Text(
              l.myCarWaitSpot,
              style: body(size: 11, color: VipColors.textTertiary),
            ),
          ),
          PositionedDirectional(
            start: 43,
            end: 15,
            top: 35,
            child: Text(
              l.myCarWaitPlace(Persona.hotel),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(size: 14, weight: FontWeight.w800),
            ),
          ),
          Positioned(
            left: 15,
            right: 15,
            top: 63,
            child: Container(height: 1, color: VipColors.borderSubtle),
          ),
          PositionedDirectional(
            start: 15,
            top: 71,
            child: Text(
              l.myCarLastUpdate(localDigits('14:42')),
              style: body(size: 10, color: VipColors.textMuted),
            ),
          ),
          PositionedDirectional(
            end: 15,
            top: 71,
            child: Text(
              l.myCarWalk,
              style: body(
                size: 10,
                weight: FontWeight.w700,
                color: VipColors.goldAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
