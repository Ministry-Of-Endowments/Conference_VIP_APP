import 'package:flutter/material.dart';

import '../api/notifications.dart';
import '../app/opens_to.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'notifications_screen.dart';

/// Opens the inbox. It has a dot while something there is unread.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key, this.onTopic});

  /// See [NotificationsScreen.onTopic].
  final ValueChanged<NoticeTopic>? onTopic;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: NotificationService.unread,
    builder: (context, unread, _) => OpensTo(
      page: () => NotificationsScreen(onTopic: onTopic),
      child: RoundIcon(icon: 'bell', badge: unread > 0),
    ),
  );
}

/// A round button of the top row, with a dot when something is unread.
class RoundIcon extends StatelessWidget {
  const RoundIcon({super.key, required this.icon, this.badge = false});

  final String icon;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: VipColors.surfaceCard,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: VipColors.borderDefault),
            ),
            alignment: Alignment.center,
            child: VipIcon(icon, size: 20),
          ),
          if (badge)
            const PositionedDirectional(end: 10, top: 9, child: _PulseDot()),
        ],
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot();

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Figma badge: 12px orange rounded square with a 2px card-colored border.
    return ScaleTransition(
      scale: Tween(
        begin: 0.85,
        end: 1.1,
      ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: VipColors.orange,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: VipColors.surfaceCard, width: 2),
        ),
      ),
    );
  }
}
