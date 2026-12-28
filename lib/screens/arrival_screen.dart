import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/guest_calendar.dart';
import '../api/session.dart';
import '../app/journey_art.dart';
import '../app/locale.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/unveil.dart';

/// Who is welcomed to Cairo, and when: once for each guest on this phone,
/// after staff record that they arrived.
class ArrivalWelcome {
  ArrivalWelcome._();

  /// A guest may open the app only at the hotel, so the steps right after the
  /// airport count as well.
  static const _arrived = {'ArrivedAtAirport', 'EnRouteToHotel', 'CheckedIn'};

  static String _key(int guest) => 'arrival_welcomed_$guest';

  static Future<bool> isDue() async {
    final guest = Session.profile?.id;
    if (guest == null || !hasArrived) return false;
    final prefs = await SharedPreferences.getInstance();
    // The guest may have signed out meanwhile.
    return prefs.getBool(_key(guest)) != true &&
        Session.profile?.id == guest &&
        hasArrived;
  }

  /// Whether staff have the guest in Cairo now.
  static bool get hasArrived =>
      _arrived.contains(GuestCalendarService.current.value?.status?.code);

  static Future<void> markShown() async {
    final guest = Session.profile?.id;
    if (guest == null) return;
    await (await SharedPreferences.getInstance()).setBool(_key(guest), true);
  }
}

/// Opens over Home, which shows again as the scene fades.
Route<void> arrivalRoute({
  required GlobalKey homeName,
  required ValueNotifier<bool> hideHomeName,
}) => PageRouteBuilder(
  opaque: false,
  transitionDuration: const Duration(milliseconds: 450),
  reverseTransitionDuration: Duration.zero,
  pageBuilder: (_, _, _) =>
      ArrivalScreen(homeName: homeName, hideHomeName: hideHomeName),
  transitionsBuilder: (_, a, _, child) =>
      FadeTransition(opacity: a, child: child),
);

/// "Your journey": a plane lands by the Nile, Cairo lights up, and the guest
/// is welcomed by name. The name then glides to its place on Home. A tap
/// skips ahead.
class ArrivalScreen extends StatefulWidget {
  const ArrivalScreen({
    super.key,
    required this.homeName,
    required this.hideHomeName,
  });

  /// The guest's name on Home, where the name here ends up.
  final GlobalKey homeName;

  /// True while the name is on its way there, so it does not show twice.
  final ValueNotifier<bool> hideHomeName;

  @override
  State<ArrivalScreen> createState() => _ArrivalScreenState();
}

class _ArrivalScreenState extends State<ArrivalScreen>
    with TickerProviderStateMixin {
  static const _seconds = 6.5;

  /// In seconds: the plane, the city, then the words.
  late final AnimationController _clock = AnimationController(
    vsync: this,
    upperBound: _seconds,
    duration: const Duration(milliseconds: 6500),
  );
  late final AnimationController _exit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1050),
  );
  Timer? _still;
  bool _started = false;
  bool _left = false;

  /// Where the name goes; null when Home does not show it.
  Rect? _target;

  @override
  void initState() {
    super.initState();
    _clock.addStatusListener((s) {
      if (s == AnimationStatus.completed) _leave();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      // Reduced motion: the finished picture, held long enough to read.
      _clock.value = 5.6;
      _still = Timer(const Duration(seconds: 4), _leave);
    } else {
      _clock.forward();
    }
  }

  @override
  void dispose() {
    _still?.cancel();
    _clock.dispose();
    _exit.dispose();
    super.dispose();
  }

  Future<void> _leave() async {
    if (_left || !mounted) return;
    _left = true;
    _still?.cancel();
    if (!MediaQuery.disableAnimationsOf(context)) {
      setState(() => _target = _homeName());
      widget.hideHomeName.value = _target != null;
    }
    await _exit.forward();
    if (!mounted) return;
    // Only this one: a tapped notification may have opened a page above.
    Navigator.of(context).removeRoute(ModalRoute.of(context)!);
  }

  /// Null when it is not on the screen, such as on a scrolled Home.
  Rect? _homeName() {
    final name = widget.homeName.currentContext?.findRenderObject();
    final here = context.findRenderObject();
    if (name is! RenderBox || here is! RenderBox) return null;
    if (!name.attached || !name.hasSize || name.size.isEmpty) return null;
    final rect = MatrixUtils.transformRect(
      name.getTransformTo(null),
      Offset.zero & name.size,
    ).shift(-here.localToGlobal(Offset.zero));
    final top = MediaQuery.paddingOf(context).top;
    return rect.top >= top && rect.bottom <= here.size.height ? rect : null;
  }

  Size _nameSize(BuildContext context, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(
        text: Persona.fullName,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final size = painter.size;
    painter.dispose();
    return size;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _leave,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final h = box.maxHeight;
            // Drawn for 390 wide; on a short screen the height decides.
            final s = math.min(w / 390, h / 700);
            final top = h * 0.25;
            final nameStyle = display(size: 30);
            final natural = _nameSize(context, nameStyle);
            final nameHeight = 60 * s;
            final fit = math.min(
              nameHeight / natural.height,
              (w - 48) / natural.width,
            );
            final from = Rect.fromCenter(
              center: Offset(w / 2, top + 30 * s + nameHeight / 2),
              width: natural.width * fit,
              height: natural.height * fit,
            );
            return Stack(
              children: [
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: AnimatedBuilder(
                      animation: _exit,
                      builder: (context, child) {
                        final out = Curves.easeInOutCubic.transform(
                          (_exit.value / 0.8).clamp(0, 1),
                        );
                        return Opacity(
                          opacity: 1 - out,
                          child: Transform.translate(
                            offset: Offset(0, out * JourneyPainter.drop),
                            child: child,
                          ),
                        );
                      },
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: JourneyPainter(
                            clock: _clock,
                            scale: s,
                            gy: h * JourneyPainter.horizon / 844,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                _line(
                  top: top,
                  height: 30 * s,
                  from: 3.5,
                  to: 4.4,
                  child: Text(
                    l.arrivalWelcome,
                    style: body(
                      size: 19 * s,
                      weight: FontWeight.w800,
                      color: VipColors.goldText,
                    ),
                  ),
                ),
                _line(
                  top: top + 30 * s + nameHeight,
                  height: 26 * s,
                  from: 4.6,
                  to: 5.5,
                  child: Text(
                    l.brandConference,
                    style: body(size: 13 * s, color: VipColors.textSecondary),
                  ),
                ),
                AnimatedBuilder(
                  animation: Listenable.merge([_clock, _exit]),
                  builder: (context, child) {
                    final q = Curves.easeInOutCubic.transform(_exit.value);
                    final target = _target;
                    final written = JourneyPainter.part(
                      _clock.value,
                      3.85,
                      5.05,
                      Curves.easeInOutCubic,
                    );
                    return Positioned.fromRect(
                      rect: target == null ? from : Rect.lerp(from, target, q)!,
                      child: Opacity(
                        opacity: target == null ? 1 - q : 1,
                        child: Unveil(
                          // After an early tap it is written on the way.
                          progress: math.max(written, target == null ? 0 : q),
                          child: child!,
                        ),
                      ),
                    );
                  },
                  child: FittedBox(
                    fit: BoxFit.fill,
                    child: Text(
                      Persona.fullName,
                      maxLines: 1,
                      softWrap: false,
                      style: nameStyle,
                    ),
                  ),
                ),
                _line(
                  top: h - MediaQuery.paddingOf(context).bottom - 34 * s,
                  height: 20 * s,
                  from: 4.9,
                  to: 5.6,
                  child: Text(
                    l.arrivalContinue,
                    style: body(size: 11.5 * s, color: VipColors.textTertiary),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// A centred line, written between two moments and gone when the name
  /// leaves.
  Widget _line({
    required double top,
    required double height,
    required double from,
    required double to,
    required Widget child,
  }) => Positioned(
    left: 24,
    right: 24,
    top: top,
    height: height,
    child: AnimatedBuilder(
      animation: Listenable.merge([_clock, _exit]),
      builder: (context, child) => Opacity(
        opacity: 1 - (_exit.value / 0.3).clamp(0.0, 1.0),
        child: Center(
          child: Unveil(
            progress: JourneyPainter.part(
              _clock.value,
              from,
              to,
              Curves.easeInOutCubic,
            ),
            child: child!,
          ),
        ),
      ),
      child: FittedBox(fit: BoxFit.scaleDown, child: child),
    ),
  );
}
