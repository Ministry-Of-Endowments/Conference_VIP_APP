import 'dart:async';

import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../api/car_requests.dart';
import '../api/push.dart';
import '../app/biometric_prompt.dart';
import '../app/glass.dart';
import '../app/locale.dart';
import '../app/session_refresh.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'home_screen.dart';
import 'account_screen.dart';
import 'library_screen.dart';
import 'program_screen.dart';
import 'request_details_screen.dart';

/// Bottom-navigation shell. Tabs match the Figma nav bar (RTL: home on the right).
class VipShell extends StatefulWidget {
  const VipShell({super.key});

  @override
  State<VipShell> createState() => _VipShellState();
}

class _VipShellState extends State<VipShell> with WidgetsBindingObserver {
  int _index = 0;

  /// When the profile was last loaded; returning to the app reloads it if
  /// this is older than [_reloadAfter].
  DateTime _loadedAt = DateTime.now();
  static const _reloadAfter = Duration(seconds: 30);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final now = DateTime.now();
    if (now.difference(_loadedAt) < _reloadAfter) return;
    _reload();
  }

  void _reload() {
    _loadedAt = DateTime.now();
    // A changed car or driver shows; an ended session goes to sign-in.
    ApiClient.reloadProfile().catchError((_) => false);
    // Approved, closed or changed car requests show on the home card.
    CarRequestService.changes.value++;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // The shell opens right after a sign-in: let it fade in, then offer the
    // fingerprint (only the first time), and after it the phone's own
    // question about notifications.
    _offer = Timer(const Duration(milliseconds: 900), () async {
      if (!mounted) return;
      await offerBiometricLogin(context);
      if (mounted) await Push.start();
    });
    _received = Push.received.listen(_onPush);
    Push.openedRequest.addListener(_openTapped);
    // A tap that started the app waited for the sign-in.
    WidgetsBinding.instance.addPostFrameCallback((_) => _openTapped());
  }

  /// A notification arrived while the app is open: show it and load what it
  /// is about.
  void _onPush(String text) {
    showVipToast(context, text, icon: 'bell');
    _reload();
  }

  /// Opens the car request of a tapped notification.
  Future<void> _openTapped() async {
    final id = Push.openedRequest.value;
    if (id == null || !mounted) return;
    Push.openedRequest.value = null;
    CarRequestService.changes.value++;
    try {
      final requests = await CarRequestService.instance.myRequests();
      final request = requests.where((r) => r.id == id).firstOrNull;
      if (request == null || !mounted) return;
      Navigator.of(context)
          .push(vipRoute(RequestDetailsScreen(request: request)));
    } catch (_) {
      // Offline: Home is open and shows the request once it loads.
    }
  }

  late final Timer _offer;
  late final StreamSubscription<String> _received;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _offer.cancel();
    _received.cancel();
    Push.openedRequest.removeListener(_openTapped);
    super.dispose();
  }

  List<(String, String)> _items(BuildContext context) => [
    ('nav_home', context.l10n.navHome),
    ('nav_cal', context.l10n.navProgram),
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
          children: const [
            HomeScreen(),
            ProgramScreen(showBack: false),
            LibraryScreen(showBack: false),
            AccountScreen(showBack: false),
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
            onSelect: (i) => setState(() => _index = i),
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
                    child: VipIcon(
                      items[i].$1,
                      size: 20,
                      color: selected == i
                          ? VipColors.goldAccent
                          : VipColors.textMuted,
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
