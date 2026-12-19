import 'package:flutter/material.dart';

import '../app/locale.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.showBack = true});

  /// The profile is also a tab in the shell, where there is no back button.
  final bool showBack;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Offset _target = Offset.zero;
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    // Spacing follows Figma "24 · بياناتي الشخصية · غامق".
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            widget.showBack ? const VipTopBar() : const SizedBox(height: 62),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        2,
                        16,
                        widget.showBack ? 24 : 120,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Inset(
                            child: FadeSlideIn(
                              child: SizedBox(
                                height: 18,
                                child: Text(
                                  context.l10n.profileEyebrow,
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
                                  context.l10n.profileTitle,
                                  style: display(size: 30),
                                ),
                              ),
                            ),
                          ),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 120),
                            child: _tiltCard(),
                          ),
                          const SizedBox(height: 20),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 220),
                            child: _Inset(
                              child: SizedBox(
                                height: 24,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.l10n.profileContactInfo,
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
                                        context.l10n.profileEdit,
                                        style: body(
                                          size: 12,
                                          weight: FontWeight.w700,
                                          color: VipColors.goldAccent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 280),
                            child: const _ContactCard(),
                          ),
                          const SizedBox(height: 20),
                          _Inset(
                            child: FadeSlideIn(
                              delay: const Duration(milliseconds: 360),
                              child: SizedBox(
                                height: 26,
                                child: Text(
                                  context.l10n.profileStayPrefs,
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
                            delay: const Duration(milliseconds: 420),
                            child: Row(
                              children: [
                                _Pref(
                                  icon: 'utensils',
                                  label: context.l10n.profilePrefMeal,
                                ),
                                const SizedBox(width: 8),
                                _Pref(
                                  icon: 'hotel',
                                  label: context.l10n.profilePrefHighFloor,
                                ),
                                const SizedBox(width: 8),
                                _Pref(
                                  icon: 'user_gold',
                                  label: context.l10n.profilePrefCompanion,
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(height: 24),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 480),
                            child: PressScale(
                              onTap: () {},
                              child: Container(
                                height: 54,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: VipColors.borderStrong,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      context.l10n.profileRequestEdit,
                                      style: body(
                                        size: 16,
                                        weight: FontWeight.w800,
                                        color: VipColors.goldAccent,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const VipIcon('edit_gold', size: 18),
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
            ),
          ],
        ),
      ),
    );
  }

  /// ID card that tilts in 3D with the finger and springs back on release.
  Widget _tiltCard() {
    return GestureDetector(
      onPanStart: (_) => setState(() => _dragging = true),
      onPanUpdate: (d) => setState(() {
        _target = Offset(
          (_target.dx + d.delta.dx * 0.004).clamp(-0.35, 0.35),
          (_target.dy - d.delta.dy * 0.004).clamp(-0.35, 0.35),
        );
      }),
      onPanEnd: (_) => setState(() {
        _dragging = false;
        _target = Offset.zero;
      }),
      child: TweenAnimationBuilder<Offset>(
        tween: Tween(begin: Offset.zero, end: _target),
        duration: _dragging ? Duration.zero : const Duration(milliseconds: 450),
        curve: Curves.elasticOut,
        builder: (context, o, child) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateX(o.dy)
            ..rotateY(o.dx),
          child: child,
        ),
        child: const _IdCard(),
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

class _IdCard extends StatelessWidget {
  const _IdCard();

  @override
  Widget build(BuildContext context) {
    // Figma id card 358×190; positions below are inside its 1px border.
    return Container(
      height: 190,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: VipColors.surfaceHighlight,
        borderRadius: BorderRadius.circular(24),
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
          const PositionedDirectional(
            end: -62,
            top: -22,
            child: LatticeBackground(size: 220, opacity: 0.7),
          ),
          PositionedDirectional(
            start: 16,
            top: 20,
            width: 86,
            height: 104,
            child: Container(
              alignment: Alignment.center,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: VipColors.goldFill(0.12),
                border: Border.all(color: VipColors.goldA(0.55)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: GuestPhoto(
                fallback: Text(
                  Persona.initial,
                  style: display(size: 40, color: VipColors.goldText),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            start: 118,
            top: 22,
            child: Text(
              context.l10n.profileCardEyebrow,
              style: body(
                size: 10,
                weight: FontWeight.w800,
                color: VipColors.goldText,
              ),
            ),
          ),
          PositionedDirectional(
            start: 118,
            end: 14,
            top: 40,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(Persona.fullName, style: display(size: 20)),
            ),
          ),
          PositionedDirectional(
            start: 118,
            end: 14,
            top: 74,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                '${Persona.roleShort} · ${Persona.country}',
                style: body(size: 12, color: VipColors.textTertiary),
              ),
            ),
          ),
          PositionedDirectional(
            start: 118,
            top: 98,
            child: VipChip(
              label: '${Persona.vipNo} · VIP',
            ), // In RTL, VIP sits on the left, as in Figma
          ),
          PositionedDirectional(
            end: 14,
            top: 126,
            child: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const VipIcon('qr_id', size: 28, color: VipColors.ink),
            ),
          ),
          PositionedDirectional(
            end: 70,
            top: 142,
            child: Text(
              context.l10n.profileShownAtGates,
              style: body(size: 11, color: VipColors.textTertiary),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard();

  @override
  Widget build(BuildContext context) {
    // Figma: 174 tall, three 58 rows, rules inset 16 on both sides.
    return VipCard(
      radius: 20,
      child: Column(
        children: [
          _ContactRow(
            icon: 'phone',
            label: context.l10n.profilePhone,
            value: Persona.phone,
            first: true,
          ),
          _ContactRow(
            icon: 'mail',
            label: context.l10n.profileEmail,
            value: Persona.email,
          ),
          _ContactRow(
            icon: 'pin_gold',
            label: context.l10n.profileCountry,
            value: Persona.country,
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    this.first = false,
  });

  final String icon;
  final String label;
  final String value;
  final bool first;

  @override
  Widget build(BuildContext context) {
    // Icon 16 from the start at y 18; label at y 9, value at y 27; text 48 from the start.
    return SizedBox(
      height: first ? 57 : 58,
      child: Stack(
        children: [
          if (!first)
            Positioned(
              left: 16,
              right: 16,
              top: 0,
              child: SizedBox(
                height: 1,
                child: ColoredBox(color: VipColors.borderSubtle),
              ),
            ),
          PositionedDirectional(
            start: 16,
            top: first ? 17 : 18,
            child: VipIcon(icon, size: 20),
          ),
          PositionedDirectional(
            start: 48,
            top: first ? 8 : 9,
            child: Text(
              label,
              style: body(size: 11, color: VipColors.textTertiary),
            ),
          ),
          PositionedDirectional(
            start: 48,
            top: first ? 26 : 27,
            child: Text(value, style: body(size: 14, weight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _Pref extends StatelessWidget {
  const _Pref({required this.icon, required this.label});

  final String icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    // Figma pref tile 100×64: icon at y 11, label at y 37 (outer).
    return PressScale(
      child: SizedBox(
        width: 100,
        height: 64,
        child: VipCard(
          radius: 18,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 10,
                child: Center(child: VipIcon(icon, size: 20)),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 36,
                // Shrinks a longer English label to fit the 100-wide tile.
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topCenter,
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: body(size: 11, weight: FontWeight.w700),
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
