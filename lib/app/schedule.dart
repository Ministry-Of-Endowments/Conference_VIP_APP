import 'dart:async';

import 'package:flutter/widgets.dart';

import 'cairo_time.dart';
import 'locale.dart';

/// The conference program, in Cairo time. Home and the Program screen both
/// read it. The API has no program yet; when it does, load it here.
enum ConferenceEvent {
  opening(26, 9, 0, 11, 0),
  session1(26, 11, 0, 12, 30, isTalk: true),
  lunch1(26, 13, 0, 13, 30, isBreak: true),
  workshop(26, 13, 30, 16, 30),
  bookFair(26, 16, 30, 18, 15),
  session3(27, 9, 30, 11, 30),
  session4(27, 11, 30, 13, 0),
  lunch2(27, 13, 0, 14, 0, isBreak: true),
  closing(27, 14, 0, 15, 30),
  honoring(27, 15, 30, 17, 0);

  const ConferenceEvent(
    this._day,
    this._hour,
    this._minute,
    this._endHour,
    this._endMinute, {
    this.isBreak = false,
    this.isTalk = false,
  });

  final int _day;
  final int _hour;
  final int _minute;
  final int _endHour;
  final int _endMinute;
  final bool isBreak;

  /// The guest speaks in this one.
  final bool isTalk;

  DateTime get start => DateTime(2027, 1, _day, _hour, _minute);
  DateTime get end => DateTime(2027, 1, _day, _endHour, _endMinute);

  /// 0 for the first day of the conference, 1 for the second.
  int get day => _day - 26;

  bool isRunning(DateTime now) => !now.isBefore(start) && now.isBefore(end);

  String title(AppLocalizations l) => switch (this) {
    opening => l.programOpeningSession,
    session1 => l.programScientificSession1,
    lunch1 || lunch2 => l.programLunchBreak,
    workshop => l.programWorkshopDevices,
    bookFair => l.programBookFairVisit,
    session3 => l.programScientificSession3,
    session4 => l.programScientificSession4,
    closing => l.programClosingSession,
    honoring => l.programHonoringCeremony,
  };

  String place(AppLocalizations l) => switch (this) {
    lunch1 || lunch2 => l.programNileHall,
    workshop => l.programHallB,
    bookFair => l.programEgyptExhibitionCenter,
    _ => l.programMainHall,
  };

  /// «٠٩:٠٠» or «1:30», without am or pm.
  String get clock {
    final hour = _hour > 12 ? '${_hour - 12}' : '$_hour'.padLeft(2, '0');
    return localDigits('$hour:${'$_minute'.padLeft(2, '0')}');
  }

  String period(AppLocalizations l) => _hour < 12 ? l.programAm : l.programPm;

  static List<ConferenceEvent> onDay(int day, {bool breaks = true}) => [
    for (final e in values)
      if (e.day == day && (breaks || !e.isBreak)) e,
  ];

  /// The day to show at [now]: the first until it is over, then the second.
  static int dayAt(DateTime now) => now.isBefore(DateTime(2027, 1, 27)) ? 0 : 1;

  /// How long an event stays on Home's main card after it starts, for guests
  /// who are still on their way in.
  static const keepAfterStart = Duration(minutes: 30);

  /// The event Home puts first: one that has just started, else the next one.
  /// Null once the conference is over.
  static ConferenceEvent? featuredAt(DateTime now) {
    for (final e in values) {
      if (!e.isBreak && now.isBefore(e.start.add(keepAfterStart))) return e;
    }
    return honoring.isRunning(now) ? honoring : null;
  }
}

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
