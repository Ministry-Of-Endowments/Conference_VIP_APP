import 'package:flutter/material.dart';

import '../api/seats.dart';
import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'program_widgets.dart';

/// Loads the guest's seats when its screen opens.
mixin LoadsSeats<T extends StatefulWidget> on State<T> {
  /// The last load failed. Seats from before it still show.
  bool seatFailed = false;

  @override
  void initState() {
    super.initState();
    loadSeats();
  }

  Future<void> loadSeats() async {
    if (seatFailed) setState(() => seatFailed = false);
    try {
      await SeatService.refresh();
    } catch (_) {
      if (mounted) setState(() => seatFailed = true);
    }
  }
}

/// One seat: its hall, then the row and the number.
class SeatCard extends StatelessWidget {
  const SeatCard(this.seat, {super.key});

  final HallSeat seat;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    String value(String v) => v.isEmpty ? '—' : localDigits(v);
    return VipCard(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ServerText(
            value(seat.hall),
            maxLines: 2,
            style: body(size: 14, weight: FontWeight.w800),
          ),
          const SizedBox(height: 3),
          Text(
            '${l.ticketRow} ${value(seat.row)} · '
            '${l.ticketSeat} ${value(seat.seat)}',
            style: body(size: 12, color: VipColors.goldAccent),
          ),
        ],
      ),
    );
  }
}
