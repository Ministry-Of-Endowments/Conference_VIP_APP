import 'package:flutter/material.dart';

import '../app/agenda.dart';
import '../app/cairo_time.dart';
import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'calendar_view.dart';
import 'program_view.dart';

/// Figma "03 · البرنامج" (day 1) and "44 · البرنامج · اليوم الثاني" (day 2),
/// with the guest's own calendar beside it: a wide switch at the top goes
/// between the guest's appointments and the conference's program.
class ProgramScreen extends StatefulWidget {
  const ProgramScreen({
    super.key,
    this.showBack = true,
    this.mine = true,
    this.now = cairoNow,
  });

  /// The program is also a tab in the shell, where there is no back button.
  final bool showBack;

  /// Opens on the guest's own calendar, or else on the conference's program.
  final bool mine;

  /// The clock, so tests can fix the time.
  final DateTime Function() now;

  @override
  State<ProgramScreen> createState() => _ProgramScreenState();
}

class _ProgramScreenState extends State<ProgramScreen>
    with SingleTickerProviderStateMixin {
  late bool _mine = widget.mine;

  /// The day of the conference's program the guest picked.
  DateTime? _day;

  /// The side that was just chosen comes in.
  late final _in = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    // In the shell everything is already on its way.
    if (!widget.showBack) return;
    final missing = {
      for (final s in AgendaSource.values)
        if (!Agenda.isLoaded(s)) s,
    };
    if (missing.isNotEmpty) Agenda.refresh(missing);
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  void _show(bool mine, {DateTime? day}) {
    if (mine == _mine) return;
    setState(() {
      _mine = mine;
      _day = day ?? _day;
    });
    _in.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = widget.showBack ? 24.0 : 110.0;
    final shown = CurvedAnimation(parent: _in, curve: Curves.easeOutCubic);
    // The calendar is at the start, the program at the end.
    final from =
        (_mine ? .06 : -.06) *
        (Directionality.of(context) == TextDirection.rtl ? 1 : -1);
    return Scaffold(
      body: Stack(
        children: [
          // Figma lattice 340 at (-150, -140).
          const PositionedDirectional(
            end: -150,
            top: -140,
            child: IgnorePointer(
              child: LatticeBackground(size: 340, opacity: 0.6),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    VipTopBar(showBack: widget.showBack),
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        widget.showBack ? 62 : 16,
                        6,
                        16,
                        0,
                      ),
                      child: _Sides(mine: _mine, onChanged: _show),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: FadeTransition(
                    opacity: shown,
                    child: SlideTransition(
                      position: Tween(
                        begin: Offset(from, 0),
                        end: Offset.zero,
                      ).animate(shown),
                      // Both stay, each on its day and where it was scrolled.
                      child: IndexedStack(
                        index: _mine ? 1 : 0,
                        sizing: StackFit.expand,
                        children: [
                          TickerMode(
                            enabled: !_mine,
                            child: ProgramView(
                              day: _day,
                              onDay: (d) => setState(() => _day = d),
                              bottom: bottom,
                              now: widget.now,
                            ),
                          ),
                          TickerMode(
                            enabled: _mine,
                            child: CalendarView(
                              onProgram: (d) => _show(false, day: d),
                              bottom: bottom,
                              now: widget.now,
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
        ],
      ),
    );
  }
}

/// «مواعيدي | برنامج المؤتمر», across the screen.
class _Sides extends StatelessWidget {
  const _Sides({required this.mine, required this.onChanged});

  final bool mine;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const d = Duration(milliseconds: 280);
    Widget side(bool value, String icon, String label) {
      final on = value == mine;
      final color = on ? VipColors.onAction : VipColors.textSecondary;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(value),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    children: [
                      VipIcon(icon, size: 17, color: color),
                      const SizedBox(width: 7),
                      Text(
                        label,
                        style: body(
                          size: 14,
                          weight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: VipColors.surfaceCard,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: VipColors.borderDefault),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: d,
            curve: Curves.easeOutCubic,
            alignment: mine
                ? AlignmentDirectional.centerStart
                : AlignmentDirectional.centerEnd,
            child: FractionallySizedBox(
              widthFactor: .5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: VipColors.action,
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
          Row(
            children: [
              side(true, 'cal', l.calMine),
              side(false, 'nav_book', l.navProgramFull),
            ],
          ),
        ],
      ),
    );
  }
}
