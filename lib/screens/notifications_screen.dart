import 'package:flutter/material.dart';

import '../api/car_requests.dart';
import '../api/notifications.dart';
import '../api/support_requests.dart';
import '../app/cairo_time.dart';
import '../app/formats.dart';
import '../app/locale.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'my_car_screen.dart';
import 'my_requests_screen.dart';
import 'my_trip_screen.dart';
import 'program_event_screen.dart';
import 'stay_screen.dart';
import 'support_thread_screen.dart';
import 'support_widgets.dart';
import 'ticket_screen.dart';

/// The screen of each topic, for a guest.
Widget topicPage(NoticeTopic topic) => switch (topic) {
  NoticeTopic.trip => const MyTripScreen(),
  NoticeTopic.stay => const StayScreen(),
  NoticeTopic.seat => const TicketScreen(),
};

/// The guest's inbox, newest first and split by day. A tap marks the entry
/// read and opens the request or the car it is about.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.now = cairoNow, this.onTopic});

  /// The clock, so tests can fix "today".
  final DateTime Function() now;

  /// For a companion, whose topics are tabs under this screen: a tap closes
  /// it and gives the topic here. Null for a guest.
  final ValueChanged<NoticeTopic>? onTopic;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<InboxNotification>? _items;
  int _pages = 1;
  bool _hasMore = false;
  bool _failed = false;
  bool _loading = false;
  bool _again = false;
  bool _marking = false;

  NotificationService get _service => NotificationService.instance;

  @override
  void initState() {
    super.initState();
    // A push that arrives while the list is open moves this too.
    SupportService.changes.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    SupportService.changes.removeListener(_load);
    super.dispose();
  }

  /// Loads every page shown so far. Changes that come while it loads make it
  /// load once more, not at once.
  Future<void> _load() async {
    _again = true;
    if (_loading) return;
    _loading = true;
    while (_again && mounted) {
      _again = false;
      try {
        // By id: an entry moves to the next page when a new one arrives.
        final all = <int, InboxNotification>{};
        var more = true;
        for (var n = 1; n <= _pages && more; n++) {
          final page = await _service.page(n);
          for (final item in page.items) {
            all[item.id] = item;
          }
          more = page.hasMore;
        }
        if (!mounted) return;
        setState(() {
          _items = all.values.toList();
          _hasMore = more;
          _failed = false;
        });
      } catch (_) {
        if (mounted) setState(() => _failed = true);
      }
    }
    _loading = false;
  }

  bool _onScroll(ScrollNotification n) {
    if (_hasMore && !_loading && !_failed && n.metrics.extentAfter < 400) {
      _pages++;
      _load();
    }
    return false;
  }

  void _showRead(bool Function(InboxNotification) which) => setState(
    () => _items = [
      for (final n in _items!)
        if (!n.isRead && which(n)) n.read() else n,
    ],
  );

  Future<void> _open(InboxNotification item) async {
    final request = item.supportRequestId;
    if (!item.isRead) {
      // The conversation marks all of its request's entries read.
      _showRead(
        (n) =>
            n.id == item.id ||
            (request != null && n.supportRequestId == request),
      );
      _service.markRead(item.id).catchError((_) {});
    }
    final topic = item.topic;
    if (widget.onTopic case final show?) {
      if (topic == null) return;
      Navigator.of(context).pop();
      show(topic);
      return;
    }
    final Widget? page = request != null
        ? SupportThreadScreen(id: request)
        : item.program != null
        ? ProgramEventScreen(item.program!)
        : topic != null
        ? topicPage(topic)
        : !item.isCar
        ? null
        : Persona.isVip
        ? const MyCarScreen()
        : const MyRequestsScreen();
    if (page == null) return;
    await Navigator.of(context).push(vipRoute<void>(page));
    if (mounted) await _load();
  }

  Future<void> _markAll() async {
    if (_marking) return;
    _marking = true;
    try {
      await _service.markAllRead();
      // The number on the Support tab counts some of the same entries.
      SupportService.unread.value = const {};
      if (mounted) _showRead((_) => true);
    } catch (_) {
      if (mounted) {
        showVipToast(context, context.l10n.notifMarkFailed, icon: 'bell');
      }
    }
    _marking = false;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = _items;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            VipTopBar(
              title: l.accountMenuNotifications,
              trailing: items != null && items.any((n) => !n.isRead)
                  ? PressScale(
                      onTap: _markAll,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          l.notifMarkAll,
                          style: body(
                            size: 12,
                            weight: FontWeight.w800,
                            color: VipColors.goldAccent,
                          ),
                        ),
                      ),
                    )
                  : null,
            ),
            Expanded(
              child: RefreshIndicator(
                color: VipColors.gold,
                onRefresh: _load,
                child: NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: _list(l, items),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(AppLocalizations l, List<InboxNotification>? items) {
    final now = widget.now();
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: items == null || items.isEmpty
          ? 1
          : items.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, i) {
        if (items == null && _failed) {
          return EmptyState(
            icon: 'bell',
            title: l.notifLoadFailed,
            action: l.myReqRetry,
            onAction: _load,
          );
        }
        if (items != null && items.isEmpty) {
          return EmptyState(
            icon: 'bell',
            title: l.notifEmpty,
            text: widget.onTopic == null
                ? l.notifEmptyText
                : l.compNotifEmptyText,
          );
        }
        if (items == null || i == items.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: items != null && _failed
                  ? PressScale(
                      onTap: _load,
                      child: Text(
                        l.myReqRetry,
                        style: body(
                          size: 13,
                          weight: FontWeight.w800,
                          color: VipColors.goldAccent,
                        ),
                      ),
                    )
                  : const CircularProgressIndicator(color: VipColors.gold),
            ),
          );
        }
        final item = items[i];
        final at = item.createdAt;
        final day = at == null ? null : formatTripDay(at, now);
        final before = i == 0 ? null : items[i - 1].createdAt;
        final newDay =
            day != null &&
            (before == null || formatTripDay(before, now) != day);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (newDay)
              Padding(
                padding: EdgeInsets.fromLTRB(4, i == 0 ? 4 : 14, 4, 10),
                child: Text(
                  day,
                  style: body(
                    size: 12,
                    weight: FontWeight.w800,
                    color: VipColors.goldText,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _Card(item: item, onTap: () => _open(item)),
            ),
          ],
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.item, required this.onTap});

  final InboxNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final at = item.createdAt;
    return PressScale(
      scale: 0.98,
      onTap: onTap,
      child: Container(
        key: ValueKey('notification-${item.id}'),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: VipColors.surfaceCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: item.isRead ? VipColors.borderSubtle : VipColors.goldA(0.45),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: VipColors.goldFill(0.08),
                shape: BoxShape.circle,
                border: Border.all(color: VipColors.goldA(0.45)),
              ),
              child: VipIcon(_icon, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _text(
                          item.title,
                          body(
                            size: 13,
                            weight: item.isRead
                                ? FontWeight.w700
                                : FontWeight.w800,
                          ),
                        ),
                      ),
                      if (at != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          formatTime(DayTime(at.hour, at.minute)),
                          style: body(size: 11, color: VipColors.textMuted),
                        ),
                      ],
                      if (!item.isRead) ...[
                        const SizedBox(width: 8),
                        Container(
                          key: ValueKey('unread-${item.id}'),
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: VipColors.orange,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (item.body.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    _text(
                      item.body,
                      body(
                        size: 12,
                        color: VipColors.textSecondary,
                        height: 1.6,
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

  /// A support entry's type is a rule code such as `T03`: its letter is the
  /// request's type.
  String get _icon {
    if (item.isCar) return 'b_car';
    if (item.program != null) return 'cal';
    if (item.topic case final topic?) {
      return switch (topic) {
        NoticeTopic.trip => 'plane',
        NoticeTopic.stay => 'hotel',
        NoticeTopic.seat => 'pin',
      };
    }
    if (item.supportRequestId == null || item.type.isEmpty) return 'bell';
    return switch (item.type[0]) {
      'T' => supportTypeIcon(SupportType.transportation),
      'A' => supportTypeIcon(SupportType.accommodation),
      'R' => supportTypeIcon(SupportType.reception),
      'G' => supportTypeIcon(SupportType.general),
      _ => 'bell',
    };
  }

  /// The server's text may be Arabic in the English app: it keeps its own
  /// direction, on the app's side of the card.
  static Widget _text(String text, TextStyle style) => Text(
    text,
    style: style,
    textAlign: AppLocale.isAr ? TextAlign.right : TextAlign.left,
    textDirection: RegExp('[\u0600-\u06FF]').hasMatch(text)
        ? TextDirection.rtl
        : TextDirection.ltr,
  );
}
