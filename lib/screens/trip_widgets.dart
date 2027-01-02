import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../api/travel.dart';
import '../app/dial.dart';
import '../app/formats.dart';
import '../app/locale.dart';
import '../app/person_photo.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'support_widgets.dart';

Future<void> openFlightTicket(
  BuildContext context,
  Future<Uint8List> Function() load,
) => openServerFile(
  context,
  load,
  name: 'flight-ticket',
  failed: context.l10n.tripTicketFailed,
);

/// Opens a file of the server (a PDF or a picture) in the phone's own viewer,
/// which can also save it. Says [failed] when it cannot.
Future<void> openServerFile(
  BuildContext context,
  Future<Uint8List> Function() load, {
  required String name,
  required String failed,
}) async {
  try {
    final bytes = await load();
    if (!context.mounted) return;
    final (kind, type) = switch (bytes) {
      [0x25, 0x50, 0x44, 0x46, ...] => ('pdf', 'application/pdf'),
      [0x89, 0x50, 0x4E, 0x47, ...] => ('png', 'image/png'),
      [0x52, 0x49, 0x46, 0x46, ...] => ('webp', 'image/webp'),
      _ => ('jpg', 'image/jpeg'),
    };
    try {
      // Only the app can read this folder.
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$name.$kind');
      await file.writeAsBytes(bytes, flush: true);
      final result = await OpenFilex.open(file.path, type: type);
      if (result.type != ResultType.done) throw StateError('no viewer');
    } catch (_) {
      if (kind == 'pdf') rethrow;
      if (context.mounted) showSupportPhoto(context, bytes);
    }
  } catch (_) {
    if (context.mounted) {
      showVipToast(context, failed, icon: 'file');
    }
  }
}

class TripHeading extends StatelessWidget {
  const TripHeading(this.text, {super.key, this.delay = Duration.zero});

  final String text;
  final Duration delay;

  @override
  Widget build(BuildContext context) => FadeSlideIn(
    delay: delay,
    child: TripInset(
      child: SizedBox(
        height: 24,
        child: Text(
          text,
          style: body(
            size: 13,
            weight: FontWeight.w800,
            color: VipColors.textSecondary,
          ),
        ),
      ),
    ),
  );
}

/// A line or two in the middle, with a way to try again.
class TripMessage extends StatelessWidget {
  const TripMessage({
    super.key,
    required this.title,
    this.text,
    this.action,
    this.onAction,
  });

  final String title;
  final String? text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const VipIcon('plane', size: 32),
      const SizedBox(height: 12),
      Text(
        title,
        textAlign: TextAlign.center,
        style: body(size: 15, weight: FontWeight.w800),
      ),
      if (text != null) ...[
        const SizedBox(height: 6),
        Text(
          text!,
          textAlign: TextAlign.center,
          style: body(size: 12, color: VipColors.textTertiary, height: 1.6),
        ),
      ],
      if (action != null)
        TextButton(
          onPressed: onAction,
          child: Text(
            action!,
            style: body(
              size: 13,
              weight: FontWeight.w800,
              color: VipColors.goldText,
            ),
          ),
        ),
    ],
  );
}

/// One flight of a way with stops.
class LegRow extends StatelessWidget {
  const LegRow({super.key, required this.leg, this.showDay = false});

  final FlightLeg leg;

  /// Where no boarding pass above says which day it is.
  final bool showDay;

  @override
  Widget build(BuildContext context) {
    final days = FlightWay([leg], toCairo: true).daysLater;
    return VipCard(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${formatAirport(leg.from)} ${tr('إلى', 'to')} '
                  '${formatAirport(leg.to)}',
                  maxLines: showDay ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(size: 13, weight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Text(
                  [
                    if (showDay) formatDay(leg.departs),
                    formatFlight(leg),
                    // The server has terminals for Cairo only.
                    for (final t in [leg.fromTerminal, leg.toTerminal])
                      if (t.isNotEmpty) formatTerminal(t),
                  ].join(' · '),
                  maxLines: showDay ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(size: 11, color: VipColors.textTertiary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${formatClock(leg.departs)} – ${formatClock(leg.arrives)}'
            '${showDay && days > 0 ? ' (+${formatDays(days)})' : ''}',
            style: body(
              size: 11,
              weight: FontWeight.w700,
              color: VipColors.goldAccent,
            ),
          ),
        ],
      ),
    );
  }
}

class OfficerCard extends StatelessWidget {
  const OfficerCard({super.key, required this.officer});

  final ReceptionOfficer officer;

  @override
  Widget build(BuildContext context) => VipCard(
    radius: 18,
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        PersonPhoto(url: officer.photoUrl, name: officer.name, size: 48),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                officer.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: body(size: 14, weight: FontWeight.w800),
              ),
              const SizedBox(height: 3),
              Text(
                [
                  officer.accompanying
                      ? context.l10n.tripOfficerLeader
                      : context.l10n.tripOfficerResident,
                  if (officer.title.isNotEmpty) officer.title,
                ].join(' · '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: body(size: 11, color: VipColors.textTertiary),
              ),
              if (officer.phone.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  formatPhone(officer.phone),
                  style: body(size: 12, color: VipColors.textSecondary),
                ),
              ],
            ],
          ),
        ),
        if (officer.phone.isNotEmpty)
          PressScale(
            scale: 0.9,
            onTap: () => callReception(context, officer.phone),
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: VipColors.goldA(0.12),
                shape: BoxShape.circle,
              ),
              child: const VipIcon('phone', size: 20),
            ),
          ),
      ],
    ),
  );
}

/// Headings sit 20 from the screen edge (4 more than the 16 content inset).
class TripInset extends StatelessWidget {
  const TripInset({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: child);
}

/// Secondary 54-tall outlined button (Figma "Button" secondary variant).
class TripButton extends StatelessWidget {
  const TripButton({
    super.key,
    required this.label,
    required this.icon,
    this.onTap,
  });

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
