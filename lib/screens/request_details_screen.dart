import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api/car_requests.dart';
import '../api/session.dart';
import '../app/dial.dart';
import '../app/formats.dart';
import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'request_status.dart';

/// One car request (Mini-SRS FR-TRN-13, FR-TRN-14): what the guest entered,
/// the status, the operations room's reply or the rejection reason, the car,
/// driver and arrival time once approved, and a cancel button before
/// approval.
class RequestDetailsScreen extends StatefulWidget {
  const RequestDetailsScreen({
    super.key,
    required this.request,
    this.now = DateTime.now,
  });

  final CarRequest request;

  /// The clock, so tests can fix "today".
  final DateTime Function() now;

  @override
  State<RequestDetailsScreen> createState() => _RequestDetailsScreenState();
}

class _RequestDetailsScreenState extends State<RequestDetailsScreen> {
  late CarRequest _r = widget.request;
  bool _cancelling = false;

  Future<void> _cancel() async {
    final l = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: VipColors.surfaceCard,
        title: Text(l.reqDetCancelTitle, style: display(size: 18)),
        content: Text(
          l.reqDetCancelBody,
          style: body(size: 13, color: VipColors.textSecondary, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              l.reqDetCancelKeep,
              style: body(size: 13, color: VipColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              l.reqDetCancelConfirm,
              style: body(
                size: 13,
                weight: FontWeight.w800,
                color: VipColors.danger,
              ),
            ),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _cancelling = true);
    try {
      final updated = await CarRequestService.instance.cancel(_r.number);
      if (!mounted) return;
      setState(() {
        _r = updated;
        _cancelling = false;
      });
      showVipToast(context, l.reqDetCancelled, icon: 'check');
    } catch (_) {
      if (!mounted) return;
      setState(() => _cancelling = false);
      showVipToast(context, l.reqDetCancelFailed, icon: 'alert');
    }
  }

  Future<void> _openMap() async {
    var opened = false;
    final uri = Uri.tryParse(_r.mapsLink);
    if (uri != null) {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        opened = false;
      }
    }
    if (!opened && mounted) {
      showVipToast(context, context.l10n.reqDetMapFailed, icon: 'pin');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final r = _r;
    final now = widget.now();
    final car = r.car;
    final approved = r.status == CarRequestStatus.approved;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            VipTopBar(title: l.myReqActiveNo(localDigits(r.number))),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(r.destination, style: display(size: 24)),
                      ),
                      const SizedBox(width: 12),
                      RequestStatusBadge(status: r.status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _Card(
                    children: [
                      _Row(label: l.reqDetWhen, value: formatTrip(r, now)),
                      _Row(
                        label: l.carReqMapsLink,
                        value: l.reqDetOpenMap,
                        accent: true,
                        onTap: _openMap,
                      ),
                      if (r.notes.isNotEmpty)
                        _Row(label: l.carReqNotesLabel, value: r.notes),
                    ],
                  ),
                  if (r.status == CarRequestStatus.rejected) ...[
                    const SizedBox(height: 12),
                    _Note(
                      title: l.reqDetRejectReason,
                      text: r.rejectionReason.isEmpty
                          ? l.reqDetNoReason
                          : r.rejectionReason,
                      danger: true,
                    ),
                  ],
                  if (r.opsReply.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _Note(title: l.reqDetOpsReply, text: r.opsReply),
                  ],
                  if (approved && car != null) ...[
                    const SizedBox(height: 12),
                    _Card(
                      children: [
                        if (r.eta != null)
                          _Row(
                            label: l.reqDetEta,
                            value: formatTime(r.eta!),
                            accent: true,
                          ),
                        _Row(label: l.reqDetCar, value: _carLine(car)),
                        _Row(label: l.reqDetPlate, value: _plate(car)),
                        _Row(
                          label: l.reqDetDriver,
                          value: _pick(car.driverNameAr, car.driverNameEn),
                          trailing: PressScale(
                            onTap: () =>
                                callDriver(context, phone: car.driverPhone),
                            child: Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: VipColors.action,
                                shape: BoxShape.circle,
                              ),
                              child: VipIcon(
                                'a_phone_ink',
                                size: 18,
                                color: VipColors.onAction,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (r.status.isFinal) ...[
                    const SizedBox(height: 12),
                    Text(
                      l.reqDetFinal,
                      textAlign: TextAlign.center,
                      style: body(size: 12, color: VipColors.textMuted),
                    ),
                  ],
                  if (r.status.canCancel) ...[
                    const SizedBox(height: 24),
                    PressScale(
                      onTap: _cancelling ? null : _cancel,
                      child: Container(
                        height: 54,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: VipColors.danger),
                        ),
                        child: Text(
                          _cancelling ? l.reqDetCancelling : l.reqDetCancel,
                          style: body(
                            size: 15,
                            weight: FontWeight.w800,
                            color: VipColors.danger,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _pick(String ar, String en) => AppLocale.isAr || en.isEmpty ? ar : en;

/// «تويوتا Camry · سيدان · أسود».
String _carLine(AssignedCar c) => [
  [_pick(c.brandAr, c.brandEn), c.model].where((v) => v.isNotEmpty).join(' '),
  _pick(c.typeAr, c.typeEn),
  _pick(c.colorAr, c.colorEn),
].where((v) => v.isNotEmpty).join(' · ');

/// Plate letters stay Arabic, as on the plate.
String _plate(AssignedCar c) =>
    '${AppLocale.isAr ? c.plateLetters : '\u2067${c.plateLetters}\u2069'} '
            '${localDigits(c.plateNumbers)}'
        .trim();

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: VipColors.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: VipColors.borderSubtle),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(height: 1, thickness: 1, color: VipColors.borderSubtle),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.accent = false,
    this.onTap,
    this.trailing,
  });

  final String label;
  final String value;
  final bool accent;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: body(size: 11, color: VipColors.textTertiary),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: body(
                    size: 14,
                    weight: FontWeight.w700,
                    color: accent
                        ? VipColors.goldAccent
                        : VipColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
    return onTap == null ? content : PressScale(onTap: onTap, child: content);
  }
}

/// The operations room's reply, or the rejection reason in red.
class _Note extends StatelessWidget {
  const _Note({required this.title, required this.text, this.danger = false});

  final String title;
  final String text;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final ink = danger ? VipColors.danger : VipColors.goldAccent;
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 12, 15, 14),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ink.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: body(size: 12, weight: FontWeight.w800, color: ink),
          ),
          const SizedBox(height: 4),
          Text(
            text,
            style: body(size: 13, color: VipColors.textPrimary, height: 1.6),
          ),
        ],
      ),
    );
  }
}
