import 'package:flutter/material.dart';

import '../api/car_requests.dart';
import '../app/cairo_time.dart';
import '../app/formats.dart';
import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'car_request_screen.dart';
import 'request_details_screen.dart';
import 'request_status.dart';

/// My Requests (Mini-SRS FR-TRN-12): every car request of the guest, newest
/// first, with a status badge and a filter by status. A request opens its
/// details (FR-TRN-13).
class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key, this.now = cairoNow});

  /// The clock, so tests can fix "today".
  final DateTime Function() now;

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  List<CarRequest>? _requests;
  bool _failed = false;

  /// Null shows every status.
  CarRequestStatus? _filter;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await CarRequestService.instance.myRequests();
      if (!mounted) return;
      setState(() {
        _requests = [...list]
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        _failed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _open(CarRequest r) async {
    await Navigator.of(context)
        .push(vipRoute(RequestDetailsScreen(request: r, now: widget.now)));
    // The guest may have cancelled it.
    await _load();
  }

  Future<void> _newRequest() async {
    await Navigator.of(context)
        .push(vipRoute(CarRequestScreen(now: widget.now)));
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final all = _requests;
    final shown = all == null || _filter == null
        ? all
        : all.where((r) => r.status == _filter).toList();
    return Scaffold(
      body: Stack(
        children: [
          // Lattice 320 hangs off the top-start corner.
          const PositionedDirectional(
            start: -120,
            top: -120,
            child: IgnorePointer(
              child: LatticeBackground(size: 320, opacity: 0.6),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const VipTopBar(),
                Expanded(
                  child: RefreshIndicator(
                    color: VipColors.gold,
                    onRefresh: _load,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                      children: [
                        _Inset(
                          child: Text(
                            l.myReqSection,
                            style: body(
                              size: 12,
                              weight: FontWeight.w800,
                              color: VipColors.goldText,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        _Inset(
                          child: Text(l.myReqTitle, style: display(size: 30)),
                        ),
                        const SizedBox(height: 14),
                        _Filters(
                          selected: _filter,
                          counts: {
                            for (final s in CarRequestStatus.values)
                              s: all?.where((r) => r.status == s).length ?? 0,
                          },
                          total: all?.length ?? 0,
                          onSelect: (s) => setState(() => _filter = s),
                        ),
                        const SizedBox(height: 16),
                        if (_failed && all == null)
                          _Message(
                            text: l.myReqLoadFailed,
                            action: l.myReqRetry,
                            onAction: _load,
                          )
                        else if (shown == null)
                          const Padding(
                            padding: EdgeInsets.only(top: 48),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: VipColors.gold,
                              ),
                            ),
                          )
                        else if (shown.isEmpty)
                          _Message(
                            text: _filter == null
                                ? l.myReqEmpty
                                : l.myReqEmptyFiltered,
                          )
                        else
                          for (final r in shown)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _RequestCard(
                                request: r,
                                now: widget.now(),
                                onTap: () => _open(r),
                              ),
                            ),
                        const SizedBox(height: 14),
                        // One open request at a time: a new one waits
                        // until it is rejected, closed or cancelled.
                        if (all != null && openCarRequest(all) != null)
                          Text(
                            l.myReqOneOpen,
                            key: const ValueKey('my-requests-one-open'),
                            textAlign: TextAlign.center,
                            style: body(
                              size: 12,
                              color: VipColors.textSecondary,
                              height: 1.6,
                            ),
                          )
                        else
                          GoldButton(
                            label: l.myReqNewCar,
                            icon: 'a_car_ink',
                            onTap: _newRequest,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Headings sit 20 from the screen edge (4 more than the 16 content inset).
class _Inset extends StatelessWidget {
  const _Inset({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: child);
}

/// «الكل» then one chip per status, each with its count; scrolls sideways.
class _Filters extends StatelessWidget {
  const _Filters({
    required this.selected,
    required this.counts,
    required this.total,
    required this.onSelect,
  });

  final CarRequestStatus? selected;
  final Map<CarRequestStatus, int> counts;
  final int total;
  final ValueChanged<CarRequestStatus?> onSelect;

  @override
  Widget build(BuildContext context) {
    final chips = <(CarRequestStatus?, String, int)>[
      (null, context.l10n.myReqFilterAll, total),
      for (final s in CarRequestStatus.values)
        (s, requestStatusLabel(context, s), counts[s] ?? 0),
    ];
    // Seven chips: build them all (not lazily) so every one can be reached.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < chips.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _chip(chips[i]),
          ],
        ],
      ),
    );
  }

  Widget _chip((CarRequestStatus?, String, int) chip) {
    final (status, label, count) = chip;
    final on = status == selected;
    return PressScale(
      onTap: () => onSelect(status),
      child: AnimatedContainer(
        key: ValueKey('filter-${status?.name ?? 'all'}'),
        duration: const Duration(milliseconds: 220),
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? VipColors.action : VipColors.surfaceCard,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: on ? VipColors.action : VipColors.borderSubtle,
          ),
        ),
        child: Text(
          '$label  ${localDigits(count)}',
          style: body(
            size: 12,
            weight: FontWeight.w800,
            color: on ? VipColors.onAction : VipColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.now,
    required this.onTap,
  });

  final CarRequest request;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = request;
    return PressScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(15, 13, 15, 14),
        decoration: BoxDecoration(
          color: VipColors.surfaceCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: VipColors.borderSubtle),
          boxShadow: [
            BoxShadow(
              color: VipColors.shadow,
              blurRadius: 24,
              spreadRadius: -6,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  context.l10n.myReqActiveNo(localDigits(r.number)),
                  style: body(
                    size: 12,
                    weight: FontWeight.w800,
                    color: VipColors.goldText,
                  ),
                ),
                const Spacer(),
                RequestStatusBadge(status: r.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              r.destination,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(size: 14, weight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              formatTrip(r, now),
              style: body(size: 12, color: VipColors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Column(
        children: [
          const VipIcon('b_car', size: 36),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: body(size: 13, color: VipColors.textTertiary, height: 1.6),
          ),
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
}
