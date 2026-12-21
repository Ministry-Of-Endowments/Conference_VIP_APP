import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../api/car_requests.dart';
import '../api/session.dart';
import '../app/dial.dart';
import '../app/formats.dart';
import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'car_request_screen.dart';
import 'request_details_screen.dart';
import 'request_status.dart';

/// A regular guest's car tile on Home (Mini-SRS FR-TRN-15, backlog US-043).
///
/// With an approved request it shows the car's type, colour, plate and ETA;
/// a tap opens the driver's name, photo and a call button. With none, it
/// offers a new car request. It loads again whenever the guest's requests
/// change, so it goes away once the request is closed.
class GuestCarTile extends StatefulWidget {
  const GuestCarTile({super.key});

  @override
  State<GuestCarTile> createState() => _GuestCarTileState();
}

class _GuestCarTileState extends State<GuestCarTile> {
  CarRequest? _ride;

  /// An open request not approved yet (pending or under review): the guest
  /// cannot send another, so the tile opens this one instead of the form.
  CarRequest? _waiting;

  @override
  void initState() {
    super.initState();
    CarRequestService.changes.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    CarRequestService.changes.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await CarRequestService.instance.myRequests();
      final ride = homeCarRequest(list);
      final open = openCarRequest(list);
      if (mounted) {
        setState(() {
          _ride = ride;
          _waiting = ride == null ? open : null;
        });
      }
    } catch (_) {
      // Offline: keep what is shown.
    }
  }

  @override
  Widget build(BuildContext context) {
    final ride = _ride;
    final l = context.l10n;
    final waiting = _waiting;
    if ((ride == null || ride.car == null) && waiting != null) {
      return _Tile(
        key: const ValueKey('home-car-waiting'),
        title: l.homeRequestCar,
        chip: requestStatusLabel(context, waiting.status),
        line: waiting.destination,
        onTap: () =>
            Navigator.of(context)
                .push(vipRoute(RequestDetailsScreen(request: waiting))),
      );
    }
    if (ride == null || ride.car == null) {
      return _Tile(
        key: const ValueKey('home-car-request'),
        title: l.homeRequestCar,
        chip: l.carReqService,
        onTap: () =>
            Navigator.of(context).push(vipRoute(const CarRequestScreen())),
      );
    }
    final car = ride.car!;
    return _Tile(
      key: const ValueKey('home-car-approved'),
      title: l.homeYourCar,
      chip: ride.eta != null
          ? l.homeCarArrives(formatTime(ride.eta!))
          : l.reqStatusApproved,
      line: formatCarLine(car),
      plate: formatPlate(car),
      onTap: () => showRideSheet(context, ride),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.title,
    required this.chip,
    required this.onTap,
    this.line,
    this.plate,
  });

  final String title;
  final String chip;
  final String? line;
  final String? plate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: VipCard(
        radius: 22,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(21),
          child: Stack(
            children: [
              const PositionedDirectional(
                end: -24,
                top: 60,
                child: VipIcon('car_big', size: 120),
              ),
              PositionedDirectional(
                start: 16,
                end: 16,
                top: 14,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(size: 15, weight: FontWeight.w800),
                ),
              ),
              PositionedDirectional(
                start: 16,
                top: 40,
                child: GoldChip(
                  label: chip,
                  color: VipColors.successTint,
                  textColor: VipColors.success,
                ),
              ),
              if (line != null)
                PositionedDirectional(
                  start: 16,
                  end: 16,
                  top: 74,
                  child: Text(
                    line!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: body(
                      size: 11,
                      weight: FontWeight.w600,
                      color: VipColors.textSecondary,
                    ),
                  ),
                ),
              if (plate != null)
                PositionedDirectional(
                  start: 16,
                  top: 102,
                  child: _Plate(plate!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Plate extends StatelessWidget {
  const _Plate(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: 120,
    height: 32,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: VipColors.plateBg,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: VipColors.borderStrong),
    ),
    child: Text(
      text,
      maxLines: 1,
      style: body(size: 14, weight: FontWeight.w800, color: VipColors.ink),
    ),
  );
}

/// The driver's name, photo and a call button for an approved request,
/// with a way into the full request details.
Future<void> showRideSheet(BuildContext context, CarRequest ride) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: VipColors.surfaceCard,
      barrierColor: VipColors.ink.withValues(alpha: 0.55),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        side: BorderSide(color: VipColors.borderDefault),
      ),
      builder: (_) => RideSheet(ride: ride),
    );

class RideSheet extends StatelessWidget {
  const RideSheet({super.key, required this.ride});

  final CarRequest ride;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final car = ride.car!;
    final name = formatDriverName(car);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: VipColors.borderStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _DriverPhoto(car: car, name: name),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.reqDetDriver,
                        style: body(size: 11, color: VipColors.textTertiary),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        name,
                        style: body(size: 17, weight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _Info(label: l.reqDetCar, value: formatCarLine(car)),
            _Info(label: l.reqDetPlate, value: formatPlate(car)),
            if (ride.eta != null)
              _Info(label: l.reqDetEta, value: formatTime(ride.eta!)),
            const SizedBox(height: 20),
            GoldButton(
              key: const ValueKey('ride-call'),
              label: l.homeCallDriver,
              icon: 'phone',
              onTap: () => callDriver(context, phone: car.driverPhone),
            ),
            const SizedBox(height: 12),
            PressScale(
              onTap: () {
                final nav = Navigator.of(context);
                nav.pop();
                nav.push(vipRoute(RequestDetailsScreen(request: ride)));
              },
              child: Container(
                height: 54,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: VipColors.borderStrong),
                ),
                child: Text(
                  l.homeRideDetails,
                  style: body(
                    size: 15,
                    weight: FontWeight.w700,
                    color: VipColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The driver's photo when there is one, else the first letter of the name.
/// The driver's photo, or their initial while it loads or when there is
/// none. The photo is a server path that needs the guest's token
/// (`/api/car-requests/me/{id}/driver-photo`), so it is fetched through
/// [ApiClient.getBytes], not as a plain image link.
class _DriverPhoto extends StatefulWidget {
  const _DriverPhoto({required this.car, required this.name});

  final AssignedCar car;
  final String name;

  @override
  State<_DriverPhoto> createState() => _DriverPhotoState();
}

class _DriverPhotoState extends State<_DriverPhoto> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final url = widget.car.driverPhotoUrl;
    if (url == null || url.isEmpty) return;
    try {
      final bytes = await ApiClient.getBytes(url);
      if (mounted && bytes.isNotEmpty) setState(() => _bytes = bytes);
    } catch (_) {
      // No photo or offline: keep the initial.
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.name;
    final bytes = _bytes;
    final initial = Text(
      name.isEmpty ? '' : name.characters.first,
      style: body(size: 22, weight: FontWeight.w800, color: VipColors.goldText),
    );
    return Container(
      width: 56,
      height: 56,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: VipColors.goldFill(0.12),
        shape: BoxShape.circle,
        border: Border.all(color: VipColors.goldA(0.35)),
      ),
      child: bytes == null
          ? initial
          : Image.memory(
              bytes,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => initial,
            ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: body(size: 12, color: VipColors.textTertiary),
          ),
        ),
        Expanded(
          child: Text(value, style: body(size: 13, weight: FontWeight.w700)),
        ),
      ],
    ),
  );
}
