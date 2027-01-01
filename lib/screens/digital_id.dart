import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../api/session.dart';
import '../api/stay.dart';
import '../app/fold.dart';
import '../app/locale.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/tilt.dart';
import '../app/widgets.dart';
import 'program_widgets.dart';

/// Home's small QR code beside the guest's name. A tap turns it into the
/// guest's [DigitalIdCard], over Home.
class DigitalIdButton extends StatelessWidget {
  const DigitalIdButton({super.key});

  void _open(BuildContext context) {
    final box = context.findRenderObject();
    final from = box is RenderBox && box.hasSize
        ? box.localToGlobal(box.size.center(Offset.zero))
        : null;
    final still = MediaQuery.disableAnimationsOf(context);
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: .62),
      transitionDuration: Duration(milliseconds: still ? 180 : 620),
      pageBuilder: (_, animation, _) =>
          _DigitalIdPopup(animation: animation, from: still ? null : from),
      transitionBuilder: (_, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: still ? Curves.linear : const Interval(0, .3),
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: context.l10n.idOpen,
    excludeSemantics: true,
    child: PressScale(
      key: const ValueKey('home-id'),
      scale: 0.92,
      onTap: () => _open(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58,
            height: 58,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: VipColors.goldA(0.7), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: VipColors.shadow,
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const _Code(size: 45),
          ),
          const SizedBox(height: 5),
          Text(
            context.l10n.idShort,
            style: body(
              size: 10,
              weight: FontWeight.w800,
              color: VipColors.goldText,
            ),
          ),
        ],
      ),
    ),
  );
}

class _Code extends StatelessWidget {
  const _Code({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => QrImageView(
    data: Persona.invitation,
    size: size,
    padding: EdgeInsets.zero,
    backgroundColor: Colors.white,
    eyeStyle: const QrEyeStyle(
      eyeShape: QrEyeShape.square,
      color: VipColors.ink,
    ),
    dataModuleStyle: const QrDataModuleStyle(
      dataModuleShape: QrDataModuleShape.square,
      color: VipColors.ink,
    ),
  );
}

/// The card grows out of the button at [from] while it turns from its back
/// to its face. A tap turns it over again, for the large code.
class _DigitalIdPopup extends StatefulWidget {
  const _DigitalIdPopup({required this.animation, required this.from});

  final Animation<double> animation;

  /// The button's centre on the screen, or null to only fade in.
  final Offset? from;

  @override
  State<_DigitalIdPopup> createState() => _DigitalIdPopupState();
}

class _DigitalIdPopupState extends State<_DigitalIdPopup>
    with SingleTickerProviderStateMixin {
  late final CurvedAnimation _grow = CurvedAnimation(
    parent: widget.animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  /// 1 is the face, 0 the back.
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 640),
    value: widget.from == null ? 1 : 0,
  );
  late final CurvedAnimation _turning = CurvedAnimation(
    parent: _turn,
    curve: Curves.easeInOutCubic,
  );
  bool _face = true;

  @override
  void initState() {
    super.initState();
    if (widget.from != null) _turn.forward();
  }

  @override
  void dispose() {
    _turning.dispose();
    _turn.dispose();
    _grow.dispose();
    super.dispose();
  }

  void _flip() {
    setState(() => _face = !_face);
    if (widget.from == null) {
      _turn.value = _face ? 1 : 0;
    } else {
      _face ? _turn.forward() : _turn.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final from = widget.from;
    final hint = _face ? l.idShowCode : l.idShowFace;
    final page = SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          // A narrow phone gets a smaller card, never a cut one.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    button: true,
                    hint: hint,
                    child: GestureDetector(
                      key: const ValueKey('id-card'),
                      onTap: _flip,
                      child: Tilt(
                        builder: (context, tilt) => TiltTransform(
                          tilt: tilt,
                          child: FlipCard(
                            animation: _turning,
                            front: DigitalIdCard(
                              tilt: tilt,
                              shine: widget.animation,
                            ),
                            back: DigitalIdBack(
                              tilt: tilt,
                              shine: widget.animation,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ExcludeSemantics(
                    // Its own ground, as Home's words show through behind.
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: VipColors.ink.withValues(alpha: .88),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        hint,
                        style: body(
                          size: 12,
                          color: Colors.white.withValues(alpha: .9),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    button: true,
                    label: MaterialLocalizations.of(context).closeButtonLabel,
                    excludeSemantics: true,
                    child: PressScale(
                      key: const ValueKey('id-close'),
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .14),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: .3),
                          ),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 22,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (from == null) return page;
    final centre = MediaQuery.sizeOf(context).center(Offset.zero);
    return AnimatedBuilder(
      animation: _grow,
      builder: (context, child) {
        final t = _grow.value;
        return Transform.translate(
          offset: (from - centre) * (1 - t),
          child: Transform.scale(scale: .16 + .84 * t, child: child),
        );
      },
      child: page,
    );
  }
}

/// One side of the card, in the shape of a bank or identity card
/// (85.6 × 54 mm).
class _Side extends StatelessWidget {
  const _Side({required this.tilt, required this.shine, required this.child});

  static const width = 358.0;
  static const height = 226.0;
  static const _radius = 18.0;

  final Animation<Offset> tilt;
  final Animation<double> shine;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: VipColors.surfaceCard,
      borderRadius: BorderRadius.circular(_radius),
    ),
    // Over the header too.
    foregroundDecoration: BoxDecoration(
      borderRadius: BorderRadius.circular(_radius),
      border: Border.all(color: VipColors.goldA(0.55)),
    ),
    child: Stack(
      children: [
        // Faint, as there is text over it.
        Positioned.fill(
          child: Opacity(
            opacity: .4,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: FoilPainter(tilt: tilt, enter: shine, radius: _radius),
              ),
            ),
          ),
        ),
        Positioned.fill(child: child),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: FoilPainter(
                tilt: tilt,
                enter: shine,
                edge: true,
                radius: _radius,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// The face of the guest's conference card: photo, name, what they do, a few
/// details, their QR code and number. A detail the server does not have is
/// left out.
class DigitalIdCard extends StatelessWidget {
  const DigitalIdCard({super.key, required this.tilt, required this.shine});

  final Animation<Offset> tilt;
  final Animation<double> shine;

  @override
  Widget build(BuildContext context) => _Side(
    tilt: tilt,
    shine: shine,
    child: Column(
      children: [
        const _Header(),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 11),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _Photo(),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 28,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            Persona.fullName,
                            style: display(size: 18, height: 1.3),
                          ),
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          Persona.role,
                          style: body(size: 11, color: VipColors.goldText),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(child: _Facts()),
                            SizedBox(width: 8),
                            _Tile(size: 88),
                          ],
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
  );
}

/// The back, with the code large enough to scan from a distance.
class DigitalIdBack extends StatelessWidget {
  const DigitalIdBack({super.key, required this.tilt, required this.shine});

  final Animation<Offset> tilt;
  final Animation<double> shine;

  @override
  Widget build(BuildContext context) => _Side(
    tilt: tilt,
    shine: shine,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const _Tile(size: 198),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(councilLogo, height: 58),
                const SizedBox(height: 14),
                Text(
                  context.l10n.idNumber,
                  style: body(size: 10, color: VipColors.textTertiary),
                ),
                const SizedBox(height: 2),
                FittedBox(fit: BoxFit.scaleDown, child: _number(16)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _number(double size) => Text(
  '\u2066${Persona.invitation}\u2069',
  style: body(size: size, weight: FontWeight.w800),
);

/// The band along the top: who gives the card.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) => Container(
    height: 46,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      color: VipColors.goldFill(0.14),
      border: Border(bottom: BorderSide(color: VipColors.goldA(0.45))),
    ),
    child: Row(
      children: [
        Image.asset(councilLogo, height: 34),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                context.l10n.profileCardEyebrow,
                maxLines: 1,
                style: body(size: 13, weight: FontWeight.w800),
              ),
              Text(
                context.l10n.brandConference,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: body(size: 9.5, color: VipColors.textTertiary),
              ),
            ],
          ),
        ),
        Image.asset(awqafLogo, height: 36),
      ],
    ),
  );
}

/// The photo, with the guest's number under it.
class _Photo extends StatelessWidget {
  const _Photo();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 88,
    child: Column(
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: VipColors.goldFill(0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: VipColors.goldA(0.55)),
            ),
            child: GuestPhoto(
              fallback: Text(
                Persona.initial,
                style: display(size: 42, color: VipColors.goldText),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        FittedBox(fit: BoxFit.scaleDown, child: _number(13)),
      ],
    ),
  );
}

/// The code on white, as scanners need in dark mode too.
class _Tile extends StatelessWidget {
  const _Tile({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final edge = size * .07;
    return Container(
      padding: EdgeInsets.all(edge),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * .07 + 4),
        border: Border.all(
          color: VipColors.goldA(0.35),
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
      child: _Code(size: size - edge * 2),
    );
  }
}

/// Up to three details beside the code. A long one takes more lines, and all
/// of them shrink together when that is too tall: a ministry's name is never
/// cut on someone's card.
class _Facts extends StatelessWidget {
  const _Facts();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: StayService.current,
    builder: (context, _, _) {
      final l = context.l10n;
      final facts = [
        (l.profileCountry, Session.profile?.countryName ?? ''),
        (l.idOrganization, Session.profile?.organization ?? ''),
        (l.homeStay, StayService.current.value?.stay?.hotel ?? ''),
      ].where((f) => f.$2.trim().isNotEmpty);
      final column = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (label, value)) in facts.indexed) ...[
            if (i > 0) const SizedBox(height: 4),
            Text(
              label,
              style: body(
                size: 8.5,
                height: 1.25,
                color: VipColors.textTertiary,
              ),
            ),
            ServerText(
              value,
              maxLines: 3,
              style: body(size: 11.5, weight: FontWeight.w800, height: 1.3),
            ),
          ],
        ],
      );
      return LayoutBuilder(
        builder: (context, box) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.bottomStart,
          child: SizedBox(width: box.maxWidth, child: column),
        ),
      );
    },
  );
}
