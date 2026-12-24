import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../api/session.dart';
import '../app/car_art.dart';
import '../app/dial.dart';
import '../app/formats.dart';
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
                                    child: Text(
                                      l.myCarTitle,
                                      style: display(size: 30),
                                    ),
                                  ),
                                ),
                              ),
                              // Not faded in: the plate lands on it.
                              const _CarHero(),
                              const SizedBox(height: 16),
                              FadeSlideIn(
                                delay: const Duration(milliseconds: 180),
                                child: _DriverCard(
                                  onCall: () => callDriver(context),
                                ),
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

/// Hero 358×260: the guest's car drives in over the lattice, brakes, and
/// flashes its lights above the plate. After that a light passes over it now
/// and then. With reduced motion it is simply there.
class _CarHero extends StatefulWidget {
  const _CarHero();

  @override
  State<_CarHero> createState() => _CarHeroState();
}

class _CarHeroState extends State<_CarHero> with TickerProviderStateMixin {
  late final AnimationController _arrive = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  late final AnimationController _shine = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5200),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _arrive.value = 1;
    } else {
      _arrive.forward().whenComplete(() {
        if (mounted) _shine.repeat();
      });
    }
  }

  @override
  void dispose() {
    _arrive.dispose();
    _shine.dispose();
    super.dispose();
  }

  Widget _car(BuildContext context) {
    final car = Session.profile?.assignedCar;
    // Nothing assigned yet: the plain outline, and nothing drives in.
    if (car == null) return const VipIcon('a_car_big', size: 120);
    final t = _arrive.value;
    const drive = Interval(0.08, 0.66, curve: Curves.easeOutCubic);
    final left = 1 - drive.transform(t);
    // The nose dips as the car stops, then settles.
    final brake = ((t - 0.42) / 0.36).clamp(0.0, 1.0);
    // On while driving, then two flashes on arrival.
    final flash = ((t - 0.72) / 0.28).clamp(0.0, 1.0);
    final lights = t < 0.72
        ? 1 - const Interval(0.6, 0.72).transform(t)
        : math.pow(math.sin(flash * math.pi * 2), 2).toDouble();
    final toStart = Directionality.of(context) == TextDirection.rtl ? 1 : -1;
    return Transform.translate(
      offset: Offset(toStart * left * _travel, 0),
      child: CarArt(
        car: car,
        width: _carWidth,
        travel: left * _travel / _carWidth,
        lights: lights,
        pitch: 0.022 * math.sin(brake * math.pi),
        sheen: (_shine.value * 3.4).clamp(0.0, 1.0),
      ),
    );
  }

  static const double _carWidth = 262;
  static const double _travel = 340;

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
            top: Persona.hasCar ? 52 : 39,
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: Listenable.merge([_arrive, _shine]),
                builder: (context, _) => _car(context),
              ),
            ),
          ),
          Positioned(top: 169, child: CarPlateHero(Persona.plate)),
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
              Persona.driverPhone.isEmpty
                  ? l.myCarDriverRole
                  : formatPhone(Persona.driverPhone),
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
