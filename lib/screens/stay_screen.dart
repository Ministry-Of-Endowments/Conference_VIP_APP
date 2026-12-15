import 'package:flutter/material.dart';

import '../app/locale.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'car_request_screen.dart';
import 'map_screen.dart';

/// Figma "09 · الإقامة · غامق" (node 5:46).
class StayScreen extends StatelessWidget {
  const StayScreen({super.key});

  static const _step = Duration(milliseconds: 60);

  @override
  Widget build(BuildContext context) {
    // Spacing follows the Figma frame: content 16 from the edges, headings 20;
    // the top bar covers y 0–62 so content starting at y=Y sits Y−62 below it.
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
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // y 64 eyebrow, y 82 title, key card at y 140.
                          FadeSlideIn(
                            child: _Inset(
                              child: SizedBox(
                                height: 18,
                                child: Text(
                                  context.l10n.stayEyebrow,
                                  style: body(
                                    size: 12,
                                    weight: FontWeight.w800,
                                    color: VipColors.gold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          FadeSlideIn(
                            delay: _step,
                            child: _Inset(
                              child: SizedBox(
                                height: 58,
                                child: Text(
                                  Persona.hotel,
                                  style: display(size: 30),
                                ),
                              ),
                            ),
                          ),
                          FadeSlideIn(
                            delay: _step * 2,
                            child: const _KeyCard(),
                          ),
                          const SizedBox(height: 20),
                          // y 380 heading, services at y 404.
                          FadeSlideIn(
                            delay: _step * 3,
                            child: _Inset(
                              child: SizedBox(
                                height: 24,
                                child: Text(
                                  context.l10n.stayHotelServices,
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
                            delay: _step * 4,
                            child: Row(
                              children: [
                                Expanded(
                                  child: _Service(
                                    icon: 'utensils',
                                    title: context.l10n.stayRestaurant,
                                    sub: context.l10n.stayRestaurantHours,
                                    onTap: () => showVipToast(
                                      context,
                                      context.l10n.stayRestaurantToast,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _Service(
                                    icon: 'phone',
                                    title: context.l10n.stayRoomService,
                                    sub: context.l10n.stayRoomServiceSub,
                                    onTap: () => showVipToast(
                                      context,
                                      context.l10n.stayRoomServiceToast,
                                      icon: 'phone',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          FadeSlideIn(
                            delay: _step * 5,
                            child: Row(
                              children: [
                                Expanded(
                                  child: _Service(
                                    icon: 'b_car',
                                    title: context.l10n.stayCar,
                                    sub: context.l10n.stayCarSub,
                                    onTap: () => Navigator.of(
                                      context,
                                    ).push(vipRoute(const CarRequestScreen())),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _Service(
                                    icon: 'b_clock',
                                    title: context.l10n.stayBreakfast,
                                    sub: context.l10n.stayBreakfastHours,
                                    onTap: () => showVipToast(
                                      context,
                                      context.l10n.stayBreakfastToast,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          // y 604 reception card.
                          FadeSlideIn(
                            delay: _step * 6,
                            child: const _Reception(),
                          ),
                          const Spacer(),
                          const SizedBox(height: 24),
                          FadeSlideIn(
                            delay: _step * 7,
                            child: _OutlineButton(
                              label: context.l10n.stayMapButton,
                              icon: 'b_map',
                              onTap: () =>
                                  Navigator.of(context)
                                      .push(vipRoute(const MapScreen())),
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

/// Headings sit 20 from the screen edge (4 more than the 16 content inset).
class _Inset extends StatelessWidget {
  const _Inset({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: child);
}

/// Room key card (Figma 358×220). A soft light sweep crosses it like a key
/// card being read, and the room number rises in digit by digit.
class _KeyCard extends StatefulWidget {
  const _KeyCard();

  @override
  State<_KeyCard> createState() => _KeyCardState();
}

class _KeyCardState extends State<_KeyCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  )..repeat();

  // Digits of the room in the current language ("١٢٠٤" or "1204").
  static String get _roomNo =>
      Persona.room.replaceAll(RegExp('[^0-9\u0660-\u0669]'), '');

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Positions are inside the 1px border (Figma values minus 1).
    return Container(
      height: 220,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: VipColors.surfaceHighlight,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: VipColors.goldA(0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 24,
            spreadRadius: -6,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          const PositionedDirectional(
            end: 149,
            top: -81,
            child: LatticeBackground(size: 280, opacity: 0.6),
          ),
          // Key-card read sweep: from the start side to the end side.
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _sweep,
                builder: (context, _) {
                  final t = Curves.easeInOut.transform(
                    (_sweep.value / 0.45).clamp(0.0, 1.0),
                  );
                  final x = 1.6 - t * 3.2;
                  return Transform.flip(
                    flipX: Directionality.of(context) == TextDirection.ltr,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(x - 0.5, -1),
                          end: Alignment(x + 0.5, 1),
                          colors: [
                            Colors.transparent,
                            VipColors.goldA(0.07),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          PositionedDirectional(
            start: 15,
            top: 19,
            child: Text(
              context.l10n.stayYourRoom,
              style: body(
                size: 12,
                weight: FontWeight.w800,
                color: VipColors.textTertiary,
              ),
            ),
          ),
          PositionedDirectional(
            start: 15,
            top: 35,
            child: Row(
              // Digits read left to right even in RTL text.
              textDirection: TextDirection.ltr,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < _roomNo.length; i++)
                  FadeSlideIn(
                    delay: Duration(milliseconds: 260 + i * 90),
                    offset: const Offset(0, 0.25),
                    child: Text(
                      _roomNo[i],
                      style: display(
                        size: 64,
                        color: VipColors.gold,
                        height: 1.2,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          PositionedDirectional(
            start: 15,
            top: 115,
            child: Text(
              context.l10n.staySuiteFloor(Persona.floor),
              style: body(
                size: 12,
                weight: FontWeight.w700,
                color: VipColors.textSecondary,
              ),
            ),
          ),
          PositionedDirectional(
            end: 15,
            top: 19,
            child: GoldChip(
              label: context.l10n.stayCheckedIn,
              color: VipColors.success.withValues(alpha: 0.14),
              textColor: VipColors.success,
            ),
          ),
          const Positioned(
            left: 15,
            right: 15,
            top: 149,
            child: SizedBox(
              height: 1,
              child: ColoredBox(color: VipColors.borderSubtle),
            ),
          ),
          _Fact(
            start: 15,
            label: context.l10n.stayCheckInLabel,
            value: Persona.checkIn,
          ),
          _Fact(
            start: 135,
            label: context.l10n.stayCheckOutLabel,
            value: Persona.checkOut,
          ),
          _Fact(
            start: 255,
            label: context.l10n.stayNights,
            value: localDigits(3),
          ),
        ],
      ),
    );
  }
}

/// Label at y 163 and value at y 179 inside the key card.
class _Fact extends StatelessWidget {
  const _Fact({required this.start, required this.label, required this.value});

  /// Distance from the start edge (the right in Arabic, as in Figma).
  final double start;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return PositionedDirectional(
      start: start,
      top: 163,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 16,
            child: Text(
              label,
              style: body(size: 10, color: VipColors.textTertiary),
            ),
          ),
          Text(value, style: body(size: 13, weight: FontWeight.w800)),
        ],
      ),
    );
  }
}

/// Hotel service tile (Figma 173×82).
class _Service extends StatelessWidget {
  const _Service({
    required this.icon,
    required this.title,
    required this.sub,
    this.onTap,
  });

  final String icon;
  final String title;
  final String sub;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: SizedBox(
        height: 82,
        child: VipCard(
          radius: 20,
          child: Stack(
            children: [
              PositionedDirectional(
                start: 15,
                top: 13,
                child: _IconDot(icon: icon),
              ),
              PositionedDirectional(
                start: 63,
                end: 8,
                top: 15,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(size: 13, weight: FontWeight.w800),
                ),
              ),
              PositionedDirectional(
                start: 15,
                top: 55,
                child: Text(
                  sub,
                  style: body(size: 11, color: VipColors.textTertiary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconDot extends StatelessWidget {
  const _IconDot({required this.icon});

  final String icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: VipColors.goldA(0.12),
        shape: BoxShape.circle,
      ),
      child: VipIcon(icon, size: 20),
    );
  }
}

/// Conference reception desk (Figma 358×80) with a gold call button.
class _Reception extends StatelessWidget {
  const _Reception();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: VipCard(
        radius: 20,
        child: Stack(
          children: [
            PositionedDirectional(
              start: 15,
              top: 15,
              child: Text(
                context.l10n.stayReceptionTitle,
                style: body(size: 13, weight: FontWeight.w800),
              ),
            ),
            PositionedDirectional(
              start: 15,
              top: 39,
              child: Text(
                context.l10n.stayReceptionSub,
                style: body(size: 11, color: VipColors.textTertiary),
              ),
            ),
            PositionedDirectional(
              end: 15,
              top: 19,
              child: PressScale(
                onTap: () => showVipToast(
                  context,
                  context.l10n.stayReceptionToast,
                  icon: 'phone',
                ),
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: VipColors.gold,
                    shape: BoxShape.circle,
                  ),
                  child: const VipIcon('phone', size: 20, color: VipColors.ink),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Secondary 54-tall outlined button (Figma "Button" secondary variant).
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
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: VipColors.borderStrong),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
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
    );
  }
}
