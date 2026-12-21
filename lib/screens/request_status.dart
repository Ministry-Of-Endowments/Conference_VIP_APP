import 'package:flutter/widgets.dart';

import '../api/car_requests.dart';
import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';

/// The status name the guest reads (Mini-SRS 4.2).
String requestStatusLabel(BuildContext context, CarRequestStatus s) {
  final l = context.l10n;
  return switch (s) {
    CarRequestStatus.pending => l.reqStatusPending,
    CarRequestStatus.underReview => l.reqStatusUnderReview,
    CarRequestStatus.approved => l.reqStatusApproved,
    CarRequestStatus.rejected => l.reqStatusRejected,
    CarRequestStatus.closed => l.reqStatusClosed,
    CarRequestStatus.cancelled => l.reqStatusCancelled,
  };
}

/// A coloured badge with the request status: gold while waiting, green
/// when approved, red when rejected, grey once closed or cancelled.
class RequestStatusBadge extends StatelessWidget {
  const RequestStatusBadge({super.key, required this.status});

  final CarRequestStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color ink) = switch (status) {
      CarRequestStatus.pending || CarRequestStatus.underReview => (
        VipColors.goldFill(0.16),
        VipColors.goldAccent,
      ),
      CarRequestStatus.approved => (VipColors.successTint, VipColors.success),
      CarRequestStatus.rejected => (
        VipColors.danger.withValues(alpha: 0.14),
        VipColors.danger,
      ),
      CarRequestStatus.closed || CarRequestStatus.cancelled => (
        VipColors.surfaceHighlight,
        VipColors.textTertiary,
      ),
    };
    return GoldChip(
      label: requestStatusLabel(context, status),
      color: bg,
      textColor: ink,
    );
  }
}
