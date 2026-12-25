import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../api/car_requests.dart';
import '../api/notifications.dart';
import '../api/session.dart';
import 'agenda.dart';
import 'theme.dart';

/// Rebuilds [child] from scratch when the signed-in guest's profile changes
/// (Session.changes), so values read from Persona, even inside const
/// widgets, show the new car or driver. It moves only on a real change, so
/// the reset is rare.
class SessionRebuild extends StatelessWidget {
  const SessionRebuild({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: Session.changes,
    builder: (context, version, _) =>
        KeyedSubtree(key: ValueKey(version), child: child),
  );
}

/// Pull down to load the profile again (Mini-SRS: car data updates on any
/// change). A failed reload says nothing: an ended session takes the guest
/// to the sign-in screen by itself.
class ProfileRefresh extends StatelessWidget {
  const ProfileRefresh({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    color: VipColors.gold,
    onRefresh: () async {
      CarRequestService.changes.value++;
      NotificationService.instance.loadUnread().catchError((_) {});
      Agenda.refresh(const {
        AgendaSource.program,
        AgendaSource.trip,
        AgendaSource.stay,
        AgendaSource.appointments,
      });
      try {
        await ApiClient.reloadProfile();
      } catch (_) {
        // Offline, or the session ended (handled at the app root).
      }
    },
    child: child,
  );
}
