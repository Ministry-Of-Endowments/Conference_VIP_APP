import 'dart:async';

import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../api/notifications.dart';
import '../api/guest_calendar.dart';
import '../api/push.dart';
import '../api/car_requests.dart';
import '../api/support_live.dart';
import '../api/support_requests.dart';
import '../app/agenda.dart';
import '../app/biometric_prompt.dart';
import '../app/glass.dart';
import '../app/locale.dart';
import '../app/session_refresh.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'arrival_screen.dart';
import 'home_screen.dart';
import 'account_screen.dart';
import 'library_screen.dart';
import 'program_event_screen.dart';
import 'program_screen.dart';
import 'support_screen.dart';
import 'my_trip_screen.dart';
import 'stay_screen.dart';
import 'support_thread_screen.dart';

/// Bottom-navigation shell. Tabs match the Figma nav bar (RTL: home on the right).
class VipShell extends StatefulWidget {
  const VipShell({super.key});

  @override
  State<VipShell> createState() => _VipShellState();
}

class _VipShellState extends State<VipShell> with WidgetsBindingObserver {
  int _index = 0;

  /// Kept, so changing tabs does not rebuild Home.
  late final _home = HomeScreen(nameKey: _homeName, hideName: _hideHomeName);
  final _homeName = GlobalKey();
  final _hideHomeName = ValueNotifier(false);

  /// When the profile was last loaded; returning to the app reloads it if
  /// this is older than [_reloadAfter].
  DateTime _loadedAt = DateTime.now();
  static const _reloadAfter = Duration(seconds: 30);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The phone cuts the connection of an app in the background anyway.
    if (state == AppLifecycleState.paused) SupportLive.stop();
    if (state != AppLifecycleState.resumed) return;
    SupportLive.start();
    _welcomeArrival();
    final now = DateTime.now();
    if (now.difference(_loadedAt) < _reloadAfter) return;
    _reload();
  }

  void _reload() {
    _loadedAt = DateTime.now();
    // A changed car or driver shows; an ended session goes to sign-in.
    ApiClient.reloadProfile().catchError((_) => false);
    // Changed requests show on the Support tab and the home car card.
    SupportService.changed();
    _loadTrip();
  }

  /// The program, the flight and the hotel, for every screen that names them.
  /// Their own screens say when they cannot load.
  void _loadTrip() => Agenda.refresh(const {
    AgendaSource.program,
    AgendaSource.trip,
    AgendaSource.stay,
    AgendaSource.appointments,
  });

  void _loadCars() => Agenda.refresh(const {AgendaSource.cars});

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadTrip();
    _loadCars();
    CarRequestService.changes.addListener(_loadCars);
    SupportLive.start();
    // The shell opens right after a sign-in: let it fade in, then offer the
    // fingerprint (only the first time), and after it the phone's own
    // question about notifications.
    _offer = Timer(const Duration(milliseconds: 900), () async {
      await _welcome;
      if (!mounted) return;
      _asking = true;
      try {
        await offerBiometricLogin(context);
      } finally {
        _asking = false;
      }
      // One that came meanwhile waited for the answer.
      await _welcomeArrival();
      if (mounted) await Push.start();
    });
    GuestCalendarService.current.addListener(_welcomeArrival);
    _received = Push.received.listen(_onPush);
    SupportService.changes.addListener(_countUnread);
    _countUnread();
    Push.openedRequest.addListener(_openTapped);
    Push.openedTopic.addListener(_openTopic);
    Push.openedEvent.addListener(_openEvent);
    // A tap that started the app waited for the sign-in.
    WidgetsBinding.instance.addPostFrameCallback((_) => _openTapped());
    WidgetsBinding.instance.addPostFrameCallback((_) => _openTopic());
    WidgetsBinding.instance.addPostFrameCallback((_) => _openEvent());
  }

  /// The welcome on screen, or null.
  Future<void>? _welcome;

  /// The fingerprint question is open or about to be.
  bool _asking = false;

  /// Welcomes a guest who has just arrived in Cairo, once. It never covers
  /// what the guest is doing: it waits for them to be on Home.
  Future<void> _welcomeArrival() async {
    if (!_canWelcome || !await ArrivalWelcome.isDue()) return;
    if (!mounted || !_canWelcome) return;
    final shown = Navigator.of(context)
        .push(arrivalRoute(homeName: _homeName, hideHomeName: _hideHomeName));
    _welcome = shown;
    unawaited(ArrivalWelcome.markShown());
    await shown;
    _welcome = null;
    if (mounted) _hideHomeName.value = false;
  }

  bool get _canWelcome {
    final phase = WidgetsBinding.instance.lifecycleState;
    return mounted &&
        _welcome == null &&
        !_asking &&
        _index == 0 &&
        (phase == null || phase == AppLifecycleState.resumed) &&
        (ModalRoute.of(context)?.isCurrent ?? false);
  }

  /// For the dot on the home bell. Any change may have brought a notification.
  void _countUnread() =>
      NotificationService.instance.loadUnread().catchError((_) {});

  /// A notification arrived while the app is open: show it and load what it
  /// is about.
  void _onPush(String text) {
    showVipToast(context, text, icon: 'bell');
    _reload();
  }

  /// Opens the request of a tapped notification.
  void _openTapped() {
    final id = Push.openedRequest.value;
    if (id == null || !mounted) return;
    Push.openedRequest.value = null;
    SupportService.changed();
    Navigator.of(context).push(vipRoute(SupportThreadScreen(id: id)));
  }

  /// Opens the trip or the hotel of a tapped notification.
  void _openTopic() {
    final topic = Push.openedTopic.value;
    if (topic == null || !mounted) return;
    Push.openedTopic.value = null;
    Navigator.of(context).push(
      vipRoute(switch (topic) {
        NoticeTopic.trip => const MyTripScreen(),
        NoticeTopic.stay => const StayScreen(),
      }),
    );
  }

  /// Opens the program event of a tapped notification.
  void _openEvent() {
    final ref = Push.openedEvent.value;
    if (ref == null || !mounted) return;
    Push.openedEvent.value = null;
    Navigator.of(context).push(vipRoute(ProgramEventScreen(ref)));
  }

  late final Timer _offer;
  late final StreamSubscription<String> _received;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    SupportLive.stop();
    SupportService.changes.removeListener(_countUnread);
    SupportService.unread.value = const {};
    NotificationService.unread.value = 0;
    CarRequestService.changes.removeListener(_loadCars);
    GuestCalendarService.current.removeListener(_welcomeArrival);
    Agenda.clear();
    _hideHomeName.dispose();
    _offer.cancel();
    _received.cancel();
    Push.openedRequest.removeListener(_openTapped);
    Push.openedTopic.removeListener(_openTopic);
    Push.openedEvent.removeListener(_openEvent);
    super.dispose();
  }

  List<(String, String)> _items(BuildContext context) => [
    ('nav_home', context.l10n.navHome),
    ('nav_cal', context.l10n.navProgram),
    ('nav_support', context.l10n.navSupport),
    ('nav_book', context.l10n.navLibrary),
    ('nav_user', context.l10n.navAccount),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // In glass mode the pages run on under the bar, so it has something to
      // show through.
      extendBody: AppGlass.enabled,
      body: SessionRebuild(
        child: IndexedStack(
          index: _index,
          children: [
            _home,
            const ProgramScreen(showBack: false),
            const SupportScreen(),
            const LibraryScreen(showBack: false),
            const AccountScreen(showBack: false),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: _NavBar(
            items: _items(context),
            selected: _index,
            onSelect: (i) {
              setState(() => _index = i);
              _welcomeArrival();
            },
          ),
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({
    required this.items,
    required this.selected,
    required this.onSelect,
  });

  final List<(String, String)> items;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    // Figma: items start 12 from the top, 23 in from the start edge, 52 wide,
    // spread evenly.
    const padding = EdgeInsets.only(left: 25, right: 23, top: 12);
    const radius = 34.0;
    final row = _items(context);
    if (!AppGlass.enabled) {
      return Container(
        height: 70,
        padding: padding,
        decoration: BoxDecoration(
          color: VipColors.surfaceCard,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: VipColors.borderDefault),
        ),
        child: row,
      );
    }
    // Glass mode: Apple's Liquid Glass on iPhone, Flutter glass elsewhere.
    if (AppGlass.nativeGlass) {
      return SizedBox(
        height: 70,
        child: Stack(
          children: [
            const Positioned.fill(child: NativeLiquidGlass(radius: radius)),
            Padding(padding: padding, child: row),
          ],
        ),
      );
    }
    return SizedBox(
      height: 70,
      child: GlassSurface(
        borderRadius: BorderRadius.circular(radius),
        padding: padding,
        child: row,
      ),
    );
  }

  Widget _items(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < items.length; i++)
          SizedBox(
            width: 52,
            child: PressScale(
              onTap: () => onSelect(i),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    width: 52,
                    height: 28,
                    decoration: BoxDecoration(
                      color: selected == i
                          ? VipColors.goldFill(0.16)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: _UnreadBadge(
                      show: items[i].$1 == 'nav_support',
                      child: VipIcon(
                        items[i].$1,
                        size: 20,
                        color: selected == i
                            ? VipColors.goldAccent
                            : VipColors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 250),
                    style: body(
                      size: 11,
                      weight: selected == i ? FontWeight.w800 : FontWeight.w700,
                      color: selected == i
                          ? VipColors.goldAccent
                          : VipColors.textMuted,
                    ),
                    child: Text(
                      items[i].$2,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// The number of unread support notifications on the tab's icon.
class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.show, required this.child});

  final bool show;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!show) return child;
    return ValueListenableBuilder<Map<int, List<int>>>(
      valueListenable: SupportService.unread,
      builder: (context, unread, _) {
        final count = unread.values.fold(0, (sum, ids) => sum + ids.length);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            child,
            if (count > 0)
              PositionedDirectional(
                end: -9,
                top: -7,
                child: Container(
                  key: const ValueKey('support-unread'),
                  constraints: const BoxConstraints(minWidth: 16),
                  height: 16,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: VipColors.orange,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    localDigits(count > 99 ? '99+' : count),
                    style: body(
                      size: 9,
                      weight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
