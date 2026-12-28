import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../api/api_client.dart';
import '../api/car_requests.dart';
import '../api/support_requests.dart';
import '../app/formats.dart';
import '../app/locale.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'car_request_screen.dart';
import 'new_support_screen.dart';

String supportTypeLabel(AppLocalizations l, SupportType t) => switch (t) {
  SupportType.transportation => l.supTypeCar,
  SupportType.accommodation => l.supTypeStay,
  SupportType.reception => l.supTypeReception,
  SupportType.general => l.supTypeInquiry,
};

String supportTypeIcon(SupportType t) => switch (t) {
  SupportType.transportation => 'b_car',
  SupportType.accommodation => 'hotel',
  SupportType.reception => 'c_users',
  SupportType.general => 'chat',
};

/// Whether the guest may ask for [t]. A VIP has a car for the whole stay and
/// is never offered a car request (Mini-SRS FR-TRN-10, BR-TRN-04).
bool _canAsk(SupportType t) =>
    t != SupportType.transportation || !Persona.isVip;

/// Who on the team wrote: «محمد حسن · مسئول الإقامة», or just the name when
/// the server sent no role, or none the app knows. Of several roles, the first
/// known one is shown.
String supportSender(AppLocalizations l, String name, List<String> roles) {
  final job = roles
      .map((role) => _roleLabel(l, role))
      .firstWhere((label) => label.isNotEmpty, orElse: () => '');
  if (name.isEmpty) return job.isEmpty ? l.supTeam : job;
  // Some accounts are named after the job.
  return job.isEmpty || job == name ? name : '$name · $job';
}

String _roleLabel(AppLocalizations l, String role) => switch (role) {
  'HotelSupervisor' => l.supRoleStay,
  'AirportReception' => l.supRoleReception,
  'CarOfficer' => l.supRoleCars,
  'Coordinator' => l.supRoleCoordinator,
  'FlightOfficer' => l.supRoleFlights,
  'OperationsRoom' => l.supRoleOps,
  'Administrator' || 'SuperAdmin' => l.supRoleAdmin,
  _ => '',
};

/// The form for a new request of type [t], or a general one when the guest
/// may not ask for [t].
Widget newSupportForm(SupportType t) => !_canAsk(t)
    ? const NewSupportScreen(type: SupportType.general)
    : t == SupportType.transportation
    ? const CarRequestScreen(fromSupport: true)
    : NewSupportScreen(type: t);

/// `SR-2026-000041` keeps its order inside Arabic text.
String supportNumber(String number) => '\u2066$number\u2069';

/// «١:٥٢ م» today, «أمس ١:٥٢ م», or with the full day.
String formatMoment(DateTime at, DateTime now) {
  final time = formatTime(DayTime(at.hour, at.minute));
  final today =
      at.year == now.year && at.month == now.month && at.day == now.day;
  return today ? time : '${formatTripDay(at, now)} $time';
}

/// When a trip starts: «اليوم ٢:٣٠ م».
String formatTripStart(DateTime at, DateTime now) =>
    '${formatTripDay(at, now)} ${formatTime(DayTime(at.hour, at.minute))}';

/// Why a support call failed, in the app's language.
String supportError(AppLocalizations l, Object e, String fallback) {
  if (e is! ApiException) return fallback;
  for (final code in e.codes) {
    final known = switch (code) {
      'SUPPORT_REQUEST_CONCURRENCY_CONFLICT' => l.supErrChanged,
      'SUPPORT_REQUEST_COMMENT_CLOSED' => l.supEndedNote,
      'SUPPORT_REQUEST_INVALID_TRANSITION' => l.supErrTransition,
      'SUPPORT_REQUEST_SCHEDULE_CONFLICT' => l.supErrSchedule,
      'SUPPORT_REQUEST_NOT_FOUND' ||
      'SUPPORT_REQUEST_FORBIDDEN' => l.supErrNotFound,
      _ => null,
    };
    if (known != null) return known;
  }
  if (e.statusCode == 404) return l.supErrNotFound;
  return e.message.isNotEmpty ? e.message : fallback;
}

/// Gold while waiting, green when approved, red when rejected, grey once
/// closed or cancelled.
class SupportStatusBadge extends StatelessWidget {
  const SupportStatusBadge({super.key, required this.status});

  final SupportStatus status;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final gold = (VipColors.goldFill(0.16), VipColors.goldAccent);
    final green = (VipColors.successTint, VipColors.success);
    final red = (VipColors.danger.withValues(alpha: 0.14), VipColors.danger);
    final grey = (VipColors.surfaceHighlight, VipColors.textTertiary);
    final (label, (bg, ink)) = switch (status) {
      SupportStatus.pending => (l.reqStatusPending, gold),
      SupportStatus.underReview => (l.reqStatusUnderReview, gold),
      SupportStatus.approved => (l.reqStatusApproved, green),
      SupportStatus.inProgress => (l.supStepInProgress, green),
      SupportStatus.closed => (l.reqStatusClosed, grey),
      SupportStatus.rejected => (l.reqStatusRejected, red),
      SupportStatus.cancelled => (l.reqStatusCancelled, grey),
    };
    return GoldChip(label: label, color: bg, textColor: ink);
  }
}

/// The type's icon in a gold ring.
class SupportTypeDisc extends StatelessWidget {
  const SupportTypeDisc({super.key, required this.type, this.size = 44});

  final SupportType type;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: VipColors.goldFill(0.08),
      shape: BoxShape.circle,
      border: Border.all(color: VipColors.goldA(0.45)),
    ),
    child: VipIcon(supportTypeIcon(type), size: 20),
  );
}

/// The request types side by side. On the tab they start a request; on a
/// form the [selected] one is filled.
class SupportTypeRow extends StatelessWidget {
  const SupportTypeRow({super.key, this.selected, required this.onSelect});

  final SupportType? selected;
  final ValueChanged<SupportType> onSelect;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<Set<SupportType>>(
        valueListenable: SupportService.types,
        builder: (context, types, _) {
          final shown = SupportType.values
              .where((t) => types.contains(t) && _canAsk(t))
              .toList();
          return Row(
            children: [
              for (final (i, t) in shown.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: _tile(context, t)),
              ],
            ],
          );
        },
      );

  Widget _tile(BuildContext context, SupportType t) {
    final on = t == selected;
    return Semantics(
      button: true,
      selected: on,
      child: PressScale(
        onTap: () => onSelect(t),
        child: AnimatedContainer(
          key: ValueKey('support-type-${t.name}'),
          duration: const Duration(milliseconds: 220),
          height: 88,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: on ? VipColors.action : VipColors.surfaceCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: on ? VipColors.action : VipColors.borderSubtle,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (selected == null)
                SupportTypeDisc(type: t, size: 40)
              else
                VipIcon(
                  supportTypeIcon(t),
                  size: 22,
                  color: on ? VipColors.onAction : null,
                ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  supportTypeLabel(context.l10n, t),
                  style: body(
                    size: 12,
                    weight: FontWeight.w800,
                    color: on ? VipColors.onAction : VipColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The type row on a form: another type opens its form in place of this one.
class SupportTypeHeader extends StatelessWidget {
  const SupportTypeHeader({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final SupportType selected;
  final ValueChanged<SupportType> onSelect;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          context.l10n.supKind,
          style: body(size: 15, weight: FontWeight.w800),
        ),
      ),
      const SizedBox(height: 10),
      SupportTypeRow(selected: selected, onSelect: onSelect),
      const SizedBox(height: 20),
    ],
  );
}

/// Swaps one form for another without a page transition.
void swapSupportForm(BuildContext context, SupportType type) =>
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => newSupportForm(type),
      ),
    );

/// Asks for a photo or a file and checks it as the server will. Null when
/// the guest picked nothing or the file cannot be sent (a toast says why).
Future<SupportFile?> pickSupportFile(BuildContext context) async {
  final photo = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: VipColors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          for (final (isPhoto, icon, label) in [
            (true, Icons.image_outlined, context.l10n.supAttachPhoto),
            (false, Icons.description_outlined, context.l10n.supAttachFile),
          ])
            ListTile(
              leading: Icon(icon, size: 22, color: VipColors.goldAccent),
              title: Text(
                label,
                style: body(size: 14, weight: FontWeight.w700),
              ),
              onTap: () => Navigator.of(context).pop(isPhoto),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (photo == null || !context.mounted) return null;
  final l = context.l10n;
  final SupportFile file;
  try {
    final XFile? picked;
    if (photo) {
      // Made smaller, which also turns an iPhone's HEIC photo into a JPEG.
      picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 2400,
        maxHeight: 2400,
        imageQuality: 85,
      );
    } else {
      picked = await openFile(
        acceptedTypeGroups: [
          XTypeGroup(
            extensions: SupportFile.extensions,
            mimeTypes: const [
              'image/jpeg',
              'image/png',
              'image/webp',
              'application/pdf',
            ],
            uniformTypeIdentifiers: const [
              'public.jpeg',
              'public.png',
              'org.webmproject.webp',
              'com.adobe.pdf',
            ],
          ),
        ],
      );
    }
    if (picked == null) return null;
    file = SupportFile(picked.name, await picked.readAsBytes());
  } catch (_) {
    if (context.mounted) {
      showVipToast(context, l.supFilePickFailed, icon: 'alert');
    }
    return null;
  }
  if (!context.mounted) return null;
  final problem = file.contentType == null
      ? l.supFileType
      : file.isTooBig
      ? l.supFileBig
      : null;
  if (problem != null) {
    showVipToast(context, problem, icon: 'alert');
    return null;
  }
  return file;
}

/// A photo from the request, full screen.
void showSupportPhoto(BuildContext context, Uint8List bytes) =>
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.9),
      builder: (context) => GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: InteractiveViewer(
          maxScale: 5,
          child: Center(child: Image.memory(bytes)),
        ),
      ),
    );

/// A list with nothing in it, or that could not be loaded.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.icon = 'nav_support',
    required this.title,
    this.text,
    this.action,
    this.onAction,
  });

  final String icon;

  final String title;
  final String? text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 60, 24, 0),
    child: Column(
      children: [
        Container(
          width: 76,
          height: 76,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: VipColors.goldFill(0.08),
            shape: BoxShape.circle,
            border: Border.all(color: VipColors.goldA(0.45)),
          ),
          child: VipIcon(icon, size: 26),
        ),
        const SizedBox(height: 16),
        Text(title, textAlign: TextAlign.center, style: display(size: 22)),
        if (text != null) ...[
          const SizedBox(height: 10),
          Text(
            text!,
            textAlign: TextAlign.center,
            style: body(size: 13, color: VipColors.textSecondary, height: 1.7),
          ),
        ],
        if (action != null) ...[
          const SizedBox(height: 12),
          PressScale(
            onTap: onAction,
            child: Text(
              action!,
              style: body(
                size: 13,
                weight: FontWeight.w800,
                color: VipColors.goldAccent,
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
