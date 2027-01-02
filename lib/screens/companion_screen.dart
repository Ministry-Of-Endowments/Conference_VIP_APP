import 'dart:async';

import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../api/notifications.dart';
import '../api/push.dart';
import '../api/session.dart';
import '../api/support_requests.dart';
import '../api/travel.dart';
import '../app/biometric_prompt.dart';
import '../app/dial.dart';
import '../app/formats.dart';
import '../app/glass.dart';
import '../app/locale.dart';
import '../app/person_photo.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'account_screen.dart';
import 'nav_bar.dart';
import 'notification_bell.dart';
import 'program_widgets.dart';
import 'trip_widgets.dart';

/// A companion on the guest's trip screen: their name, who they are to the
/// guest, and how they travel the way that is showing.
class CompanionRow extends StatelessWidget {
  const CompanionRow({
    super.key,
    required this.companion,
    required this.toCairo,
    required this.guestWay,
    required this.onTap,
  });

  final TripCompanion companion;
  final bool toCairo;
  final FlightWay? guestWay;
  final VoidCallback onTap;

  /// Null while nothing says how they travel.
  String? _flight(AppLocalizations l) {
    final side = toCairo ? companion.arrival : companion.departure;
    if (side == null) return null;
    final way = side.way;
    if (way == null) return side.isAway ? l.compAway : l.compFlightNotSet;
    if (guestWay != null && way.isSameAs(guestWay!)) return l.compSameFlight;
    return l.compOtherFlight(
      '\u2066${[for (final leg in way.legs) leg.number].join(' + ')}\u2069',
    );
  }

  @override
  Widget build(BuildContext context) {
    final line = [
      // Apart, so Arabic words keep their order inside English.
      if (companion.relationship.isNotEmpty)
        '\u2068${companion.relationship}\u2069',
      ?_flight(context.l10n),
    ].join(' · ');
    return PressScale(
      onTap: onTap,
      child: VipCard(
        radius: 18,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            PersonPhoto(url: null, name: companion.name, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ServerText(
                    companion.name,
                    maxLines: 1,
                    style: body(size: 14, weight: FontWeight.w800),
                  ),
                  if (line.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      line,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: body(size: 11, color: VipColors.textTertiary),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            const VipIcon('b_chev', size: 18),
          ],
        ),
      ),
    );
  }
}

/// One of the guest's companions: their flights, where they stay and who
/// meets them (/api/companions/{id}).
///
/// [CompanionScreen.mine] is the same for a companion who signed in
/// themselves (/api/companions/me). It is then the whole app, in tabs like
/// the guest's, with their own inbox: the server gives a companion nothing
/// else.
class CompanionScreen extends StatefulWidget {
  const CompanionScreen({super.key, required TripCompanion this.companion});
  const CompanionScreen.mine({super.key}) : companion = null;

  final TripCompanion? companion;

  @override
  State<CompanionScreen> createState() => _CompanionScreenState();
}

class _CompanionScreenState extends State<CompanionScreen>
    with WidgetsBindingObserver {
  static const _step = Duration(milliseconds: 60);

  CompanionProfile? _profile;
  bool _failed = false;

  /// Staff removed this companion.
  bool _gone = false;
  bool _opening = false;
  int _loads = 0;
  int _tab = 0;

  bool get _mine => widget.companion == null;

  /// As in the guest's shell: returning to the app loads again after this.
  static const _reloadAfter = Duration(seconds: 30);
  DateTime _loadedAt = DateTime.now();
  Timer? _offer;
  StreamSubscription<String>? _received;

  @override
  void initState() {
    super.initState();
    _load();
    if (!_mine) return;
    WidgetsBinding.instance.addObserver(this);
    // As in the guest's shell: the fingerprint first, then the phone's own
    // question about notifications.
    _offer = Timer(const Duration(milliseconds: 900), () async {
      if (!mounted) return;
      await offerBiometricLogin(context);
      if (mounted) await Push.start();
    });
    _received = Push.received.listen(_onPush);
    Push.openedTopic.addListener(_openTapped);
    // A tap that started the app waited for the sign-in.
    WidgetsBinding.instance.addPostFrameCallback((_) => _openTapped());
  }

  /// A notification arrived while the app is open: show it and load what it
  /// is about.
  void _onPush(String text) {
    showVipToast(context, text, icon: 'bell');
    // The inbox, if it is open, loads again too.
    SupportService.changes.value++;
    _load();
  }

  /// Shows the tab of a tapped notification, over whatever was open.
  void _openTapped() {
    final topic = Push.openedTopic.value;
    if (topic == null || !mounted) return;
    Push.openedTopic.value = null;
    final mine = ModalRoute.of(context);
    Navigator.of(context).popUntil((route) => route == mine || route.isFirst);
    _showTopic(topic);
  }

  void _showTopic(NoticeTopic topic) {
    setState(() => _tab = topic == NoticeTopic.stay ? 1 : 0);
    _load();
  }

  @override
  void dispose() {
    _offer?.cancel();
    if (_mine) {
      WidgetsBinding.instance.removeObserver(this);
      _received?.cancel();
      Push.openedTopic.removeListener(_openTapped);
      NotificationService.unread.value = 0;
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed ||
        DateTime.now().difference(_loadedAt) < _reloadAfter) {
      return;
    }
    _load();
  }

  Future<void> _load() async {
    final n = ++_loads;
    _loadedAt = DateTime.now();
    if (_mine) {
      // For the dot on the bell.
      unawaited(NotificationService.instance.loadUnread().catchError((_) {}));
    }
    if (_failed) setState(() => _failed = false);
    try {
      final service = TravelService.instance;
      final profile = await switch (widget.companion) {
        final c? => service.companion(c.id),
        null => service.me(),
      };
      if (!mounted || n != _loads) return;
      setState(() {
        _profile = profile;
        _gone = false;
      });
    } catch (e) {
      if (!mounted || n != _loads) return;
      setState(() {
        _failed = true;
        _gone = e is ApiException && e.statusCode == 404;
        if (_gone) _profile = null;
      });
    }
  }

  Future<void> _openTicket({required bool toCairo}) async {
    final id = widget.companion?.id ?? _profile?.id;
    if (_opening || id == null) return;
    _opening = true;
    try {
      await openFlightTicket(
        context,
        () => TravelService.instance.companionTicket(id, toCairo: toCairo),
      );
    } finally {
      _opening = false;
    }
  }

  @override
  Widget build(BuildContext context) => _mine ? _tabs() : _onePage();

  Widget _onePage() {
    final l = context.l10n;
    return Scaffold(
      body: _page(const VipTopBar(), [
        FadeSlideIn(
          child: TripInset(
            child: Text(
              l.compTitle,
              style: body(
                size: 12,
                weight: FontWeight.w800,
                color: VipColors.goldText,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        ..._loaded(
          (p) => [
            _person(p),
            ..._journeys(p),
            const SizedBox(height: 20),
            TripHeading(l.compStay, delay: _step * 3),
            _stay(p),
            ..._officers(p),
          ],
        ),
      ]),
    );
  }

  Widget _tabs() {
    final l = context.l10n;
    return Scaffold(
      // As in the guest's shell: glass has something to show through.
      extendBody: AppGlass.enabled,
      body: IndexedStack(
        index: _tab,
        children: [
          _page(
            _bar(l.compMineTitle),
            _loaded(
              (p) => [
                _person(p),
                ..._journeys(p),
                const SizedBox(height: 20),
                TripHeading(l.compVisa, delay: _step * 3),
                FadeSlideIn(
                  delay: _step * 3,
                  child: _Visa(profile: p),
                ),
                ..._officers(p),
              ],
            ),
          ),
          _page(_bar(l.compStay), _loaded((p) => [_stay(p)])),
          // Needs nothing from the server, so signing out always works.
          _page(_bar(l.accountTitle), const [
            _Account(),
            SizedBox(height: 16),
            PhoneSettings(),
            SizedBox(height: 16),
            SignOutButton(),
          ]),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: VipNavBar(
            items: [
              ('plane', l.compMineTitle),
              ('hotel', l.compStay),
              ('nav_user', l.navAccount),
            ],
            selected: _tab,
            onSelect: (i) => setState(() => _tab = i),
          ),
        ),
      ),
    );
  }

  Widget _bar(String title) => VipTopBar(
    title: title,
    showBack: false,
    trailing: NotificationBell(onTopic: _showTopic),
  );

  Widget _page(Widget bar, List<Widget> children) => SafeArea(
    bottom: false,
    child: Stack(
      children: [
        const PositionedDirectional(
          end: -120,
          top: -100,
          child: LatticeBackground(size: 320, opacity: 0.5),
        ),
        Column(
          children: [
            bar,
            Expanded(
              child: RefreshIndicator(
                color: VipColors.gold,
                onRefresh: _load,
                // Its own context knows how much the glass bar covers.
                child: Builder(
                  builder: (context) => ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      16,
                      2,
                      16,
                      24 + MediaQuery.paddingOf(context).bottom,
                    ),
                    children: children,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  /// [content] once it is here; until then, that it loads or why it cannot.
  List<Widget> _loaded(List<Widget> Function(CompanionProfile p) content) {
    final l = context.l10n;
    final profile = _profile;
    if (profile != null) return content(profile);
    return [
      SizedBox(
        height: 300,
        child: Center(
          child: !_failed
              ? const CircularProgressIndicator(color: VipColors.gold)
              : _gone
              ? TripMessage(title: _mine ? l.compMineGone : l.compGone)
              : TripMessage(
                  title: _mine ? l.compMineLoadFailed : l.compLoadFailed,
                  action: l.myReqRetry,
                  onAction: _load,
                ),
        ),
      ),
    ];
  }

  Widget _person(CompanionProfile p) => FadeSlideIn(
    delay: _step,
    child: _Person(profile: p, mine: _mine),
  );

  List<Widget> _journeys(CompanionProfile p) {
    final l = context.l10n;
    return [
      ..._flights(l, p.arrival, toCairo: true),
      ..._flights(l, p.departure, toCairo: false),
      if (p.arrival.way != null || p.departure.way != null) ...[
        const SizedBox(height: 8),
        Text(
          l.tripLocalTimes,
          textAlign: TextAlign.center,
          style: body(size: 10, color: VipColors.textMuted),
        ),
      ],
    ];
  }

  Widget _stay(CompanionProfile p) => FadeSlideIn(
    delay: _step * 3,
    child: p.stay == null
        ? _Note(context.l10n.compStayNotSet)
        : _Stay(stay: p.stay!),
  );

  List<Widget> _officers(CompanionProfile p) => [
    if (p.officers.isNotEmpty) ...[
      const SizedBox(height: 20),
      TripHeading(
        _mine ? context.l10n.compMineReception : context.l10n.compReception,
        delay: _step * 4,
      ),
      for (final (i, officer) in p.officers.indexed) ...[
        if (i > 0) const SizedBox(height: 8),
        FadeSlideIn(
          delay: _step * 4,
          child: OfficerCard(officer: officer),
        ),
      ],
    ],
  ];

  List<Widget> _flights(
    AppLocalizations l,
    CompanionWay side, {
    required bool toCairo,
  }) {
    final way = side.way;
    return [
      const SizedBox(height: 20),
      TripHeading(
        toCairo ? l.tripArrivalFlight : l.tripReturnFlight,
        delay: _step * 2,
      ),
      if (way == null)
        FadeSlideIn(
          delay: _step * 2,
          child: _Note(side.isAway ? l.compAway : l.compFlightNotSet),
        )
      else
        for (final (i, leg) in way.legs.indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          FadeSlideIn(
            delay: _step * 2,
            child: LegRow(leg: leg, showDay: true),
          ),
        ],
      if (side.hasTicket) ...[
        const SizedBox(height: 8),
        FadeSlideIn(
          delay: _step * 2,
          child: TripButton(
            label: toCairo ? l.compArrivalTicket : l.compReturnTicket,
            icon: 'b_download',
            onTap: () => _openTicket(toCairo: toCairo),
          ),
        ),
      ],
    ];
  }
}

/// How the guest reads where a companion is. A status the app does not know
/// keeps the server's name.
String _statusLabel(AppLocalizations l, CompanionProfile p) =>
    switch (p.statusCode) {
      'AwaitingArrival' => l.compStatusAwaiting,
      'ArrivedAtAirport' => l.compStatusAirport,
      'EnRouteToHotel' => l.calStatusToHotel,
      'CheckedIn' => l.calStatusHotel,
      'AtHall' => l.calStatusHall,
      'OnVisitOrRecreation' => l.calStatusVisit,
      'OnExternalErrand' => l.calStatusErrand,
      'CheckedOut' => l.compStatusCheckedOut,
      'LeftCountry' => l.compStatusLeft,
      _ => p.statusName,
    };

/// Who is signed in, from what the phone keeps.
class _Account extends StatelessWidget {
  const _Account();

  @override
  Widget build(BuildContext context) => VipCard(
    padding: const EdgeInsets.all(16),
    child: Row(
      children: [
        PersonPhoto(url: null, name: Session.profile?.fullName ?? ''),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ServerText(
                Session.profile?.fullName ?? '',
                maxLines: 2,
                style: body(size: 17, weight: FontWeight.w800),
              ),
              for (final v in [Persona.email, Persona.phone])
                if (v.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  ServerText(
                    v,
                    maxLines: 1,
                    style: body(size: 12, color: VipColors.textTertiary),
                  ),
                ],
            ],
          ),
        ),
      ],
    ),
  );
}

class _Person extends StatelessWidget {
  const _Person({required this.profile, required this.mine});

  final CompanionProfile profile;

  /// The companion reads it: whom they travel with, and no call to themselves.
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final status = _statusLabel(l, profile);
    return VipCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          PersonPhoto(url: null, name: profile.name),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ServerText(
                  profile.name,
                  maxLines: 2,
                  style: body(size: 17, weight: FontWeight.w800),
                ),
                if (profile.relationship.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  ServerText(
                    profile.relationship,
                    maxLines: 1,
                    style: body(size: 12, color: VipColors.textTertiary),
                  ),
                ],
                if (mine && profile.host.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    // Apart, so an Arabic name keeps its order in English.
                    l.compMineHost('\u2068${profile.host}\u2069'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: body(size: 12, color: VipColors.textTertiary),
                  ),
                ],
                if (status.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  ServerText(
                    status,
                    maxLines: 1,
                    style: body(
                      size: 12,
                      weight: FontWeight.w800,
                      color: VipColors.goldText,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!mine && profile.phone.isNotEmpty) ...[
            const SizedBox(width: 10),
            _Call(phone: profile.phone, name: profile.name),
          ],
        ],
      ),
    );
  }
}

/// The companion's own visa: only where it stands.
class _Visa extends StatelessWidget {
  const _Visa({required this.profile});

  final CompanionProfile profile;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final status = switch (profile.visaStatus) {
      'Issued' => l.compVisaIssued,
      'NotRequired' => l.compVisaNotRequired,
      'RejectedOrStuck' => l.compVisaStuck,
      _ => null,
    };
    if (status == null) return _Note(l.compVisaNotSet);
    final type = switch (profile.visaType) {
      'VisaOnArrival' => l.compVisaOnArrival,
      'PriorVisa' => l.compVisaPrior,
      _ => '',
    };
    return VipCard(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(status, style: body(size: 14, weight: FontWeight.w800)),
          if (type.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(type, style: body(size: 12, color: VipColors.textTertiary)),
          ],
        ],
      ),
    );
  }
}

/// The hotel, and the other place if they stay in one.
class _Stay extends StatelessWidget {
  const _Stay({required this.stay});

  final CompanionStay stay;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final days = [
      for (final d in [stay.checkIn, stay.checkOut])
        if (d != null) formatDate(d),
    ].join(' – ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stay.hotel.isNotEmpty)
          _Place(
            icon: 'hotel',
            name: stay.hotel,
            line: [
              if (stay.room.isNotEmpty) l.compRoom(localDigits(stay.room)),
              if (days.isNotEmpty) days,
            ].join(' · '),
          ),
        if (stay.hotel.isNotEmpty && stay.place.isNotEmpty)
          const SizedBox(height: 8),
        if (stay.place.isNotEmpty)
          _Place(
            icon: 'pin_gold',
            name: stay.place,
            line: [
              l.compPlace,
              // The dates are the hotel's when there is one.
              if (stay.hotel.isEmpty && days.isNotEmpty) days,
            ].join(' · '),
            phone: stay.placePhone,
          ),
      ],
    );
  }
}

class _Place extends StatelessWidget {
  const _Place({
    required this.icon,
    required this.name,
    required this.line,
    this.phone = '',
  });

  final String icon;
  final String name;
  final String line;
  final String phone;

  @override
  Widget build(BuildContext context) => VipCard(
    radius: 18,
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        VipIcon(icon, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ServerText(
                name,
                maxLines: 2,
                style: body(size: 14, weight: FontWeight.w800),
              ),
              if (line.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  line,
                  style: body(size: 11, color: VipColors.textTertiary),
                ),
              ],
              if (phone.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  formatPhone(phone),
                  style: body(size: 12, color: VipColors.textSecondary),
                ),
              ],
            ],
          ),
        ),
        if (phone.isNotEmpty) ...[
          const SizedBox(width: 10),
          _Call(phone: phone, name: name),
        ],
      ],
    ),
  );
}

class _Call extends StatelessWidget {
  const _Call({required this.phone, required this.name});

  final String phone;
  final String name;

  @override
  Widget build(BuildContext context) => PressScale(
    scale: 0.9,
    onTap: () => callNamed(context, phone, name),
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
  );
}

/// Says what is missing, or why.
class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => VipCard(
    radius: 16,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    child: Text(text, style: body(size: 12, color: VipColors.textTertiary)),
  );
}
