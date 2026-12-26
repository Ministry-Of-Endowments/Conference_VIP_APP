import 'dart:async';

import 'package:flutter/widgets.dart';

import '../api/program.dart';
import 'cairo_time.dart';

/// The first day of the conference.
final conferenceStart = DateTime(2027, 1, 26);

/// How long an event stays on Home's main card after it starts, for guests
/// who are still on their way in.
const keepAfterStart = Duration(minutes: 30);

/// The event Home puts first: one that has just started, else the next one.
/// Of two that start together, the guest's own. The last event stays until it
/// ends. Null once the program is over. [events] are in order.
ProgramEvent? featuredEvent(List<ProgramEvent> events, DateTime now) {
  ProgramEvent? found;
  for (final e in events) {
    final keep = e.start.add(keepAfterStart);
    if (!now.isBefore(e.end.isBefore(keep) ? e.end : keep) &&
        !now.isBefore(e.start)) {
      continue;
    }
    if (found == null) {
      found = e;
    } else if (e.start != found.start) {
      break;
    }
    if (e.mine != null) return e;
  }
  return found ?? events.where((e) => isRunning(e, now)).lastOrNull;
}

bool isRunning(ProgramEvent e, DateTime now) =>
    !now.isBefore(e.start) && now.isBefore(e.end);

/// Rebuilds as time passes, but only when [select] gives a new value. It
/// rests while its screen is covered or its tab is hidden.
class LiveClock extends StatefulWidget {
  const LiveClock({
    super.key,
    this.now = cairoNow,
    required this.select,
    required this.builder,
  });

  /// The clock, so tests can fix the time.
  final DateTime Function() now;
  final Object? Function(DateTime now) select;
  final Widget Function(BuildContext context, DateTime now) builder;

  static Object bySecond(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;
  static Object byMinute(DateTime t) => t.millisecondsSinceEpoch ~/ 60000;

  @override
  State<LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<LiveClock> {
  Timer? _timer;
  Object? _shown;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    if (active) {
      _timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (widget.select(widget.now()) != _shown) setState(() {});
      });
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.now();
    _shown = widget.select(now);
    return widget.builder(context, now);
  }
}
