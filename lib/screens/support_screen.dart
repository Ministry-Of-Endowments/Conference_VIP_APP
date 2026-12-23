import 'package:flutter/material.dart';

import '../api/support_requests.dart';
import '../app/cairo_time.dart';
import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'support_thread_screen.dart';
import 'support_widgets.dart';

/// The Support tab: start a request of any type, and follow the open and
/// ended ones with the last thing said in each.
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key, this.now = cairoNow});

  /// The clock, so tests can fix "today".
  final DateTime Function() now;

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  /// The list has no last comment, so it is loaded with each open request;
  /// a guest has a few at most.
  static const _maxDetails = 10;

  List<SupportRequest>? _requests;
  final _details = <int, SupportDetails>{};
  bool _failed = false;
  bool _ended = false;
  bool _loading = false;
  bool _again = false;

  @override
  void initState() {
    super.initState();
    SupportService.changes.addListener(_load);
    SupportService.instance.loadTypes().catchError((_) {});
    _load();
  }

  @override
  void dispose() {
    SupportService.changes.removeListener(_load);
    super.dispose();
  }

  /// Changes that come while it loads make it load once more, not at once.
  Future<void> _load() async {
    _again = true;
    if (_loading) return;
    _loading = true;
    while (_again && mounted) {
      _again = false;
      await _loadOnce();
    }
    _loading = false;
  }

  Future<void> _loadOnce() async {
    final service = SupportService.instance;
    try {
      final list = await service.myRequests();
      if (!mounted) return;
      setState(() {
        _requests = list;
        _failed = false;
      });
      await Future.wait([
        service.loadUnread().catchError((_) {}),
        for (final r in list.where((r) => !r.status.isFinal).take(_maxDetails))
          service.details(r.id).then((d) {
            if (mounted) setState(() => _details[r.id] = d);
          }, onError: (_) {}),
      ]);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _open(SupportRequest r) =>
      Navigator.of(context)
          .push(vipRoute(SupportThreadScreen(id: r.id, request: r)));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final all = _requests;
    final open = all?.where((r) => !r.status.isFinal).toList() ?? const [];
    final ended = all?.where((r) => r.status.isFinal).toList() ?? const [];
    final shown = _ended ? ended : open;
    return Scaffold(
      body: Stack(
        children: [
          const PositionedDirectional(
            start: -120,
            top: -120,
            child: LatticeMotif(size: 320, lightOpacity: 0.16),
          ),
          SafeArea(
            bottom: false,
            child: RefreshIndicator(
              color: VipColors.gold,
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
                children: [
                  _inset(
                    Text(
                      l.supEyebrow,
                      style: body(
                        size: 12,
                        weight: FontWeight.w800,
                        color: VipColors.goldText,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  _inset(Text(l.supTitle, style: display(size: 30))),
                  const SizedBox(height: 18),
                  SupportTypeRow(
                    onSelect: (t) =>
                        Navigator.of(context).push(vipRoute(newSupportForm(t))),
                  ),
                  const SizedBox(height: 20),
                  if (all == null && _failed)
                    _Empty(
                      title: l.myReqLoadFailed,
                      action: l.myReqRetry,
                      onAction: _load,
                    )
                  else if (all == null)
                    const Padding(
                      padding: EdgeInsets.only(top: 48),
                      child: Center(
                        child: CircularProgressIndicator(color: VipColors.gold),
                      ),
                    )
                  else if (all.isEmpty)
                    _Empty(title: l.supHelp, text: l.supEmpty)
                  else ...[
                    Row(
                      children: [
                        Expanded(
                          child: _inset(
                            Text(
                              l.supYours,
                              style: body(size: 15, weight: FontWeight.w800),
                            ),
                          ),
                        ),
                        _chip(l.supOpen(localDigits(open.length)), false),
                        const SizedBox(width: 8),
                        _chip(l.supEnded(localDigits(ended.length)), true),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (shown.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Text(
                          _ended ? l.supNoneEnded : l.supNoneOpen,
                          textAlign: TextAlign.center,
                          style: body(size: 13, color: VipColors.textTertiary),
                        ),
                      ),
                    ValueListenableBuilder<Map<int, List<int>>>(
                      valueListenable: SupportService.unread,
                      builder: (context, unread, _) => Column(
                        children: [
                          for (final r in shown)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _Card(
                                request: r,
                                details: _details[r.id],
                                unread: unread[r.id]?.length ?? 0,
                                now: widget.now(),
                                onTap: () => _open(r),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inset(Widget child) =>
      Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: child);

  Widget _chip(String label, bool ended) {
    final on = ended == _ended;
    return PressScale(
      onTap: () => setState(() => _ended = ended),
      child: AnimatedContainer(
        key: ValueKey(ended ? 'support-ended' : 'support-open'),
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
          label,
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

class _Card extends StatelessWidget {
  const _Card({
    required this.request,
    required this.details,
    required this.unread,
    required this.now,
    required this.onTap,
  });

  final SupportRequest request;
  final SupportDetails? details;
  final int unread;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final d = details;
    final comment = d?.latestComment;
    final tripAt = d?.trip?.start;
    final about = tripAt == null
        ? supportTypeLabel(l, request.type)
        : formatTripStart(tripAt, now);
    // The last comment, or else what the guest first wrote.
    final (String who, String text, DateTime at)? last = comment != null
        ? (
            d!.isMine(comment) ? l.supYou : _or(comment.authorName, l.supTeam),
            comment.content,
            comment.createdAt,
          )
        : d != null
        ? (d.byStaff ? l.supTeam : l.supYou, d.description, request.createdAt)
        : null;
    return PressScale(
      scale: 0.98,
      onTap: onTap,
      child: Container(
        key: ValueKey('support-${request.id}'),
        padding: const EdgeInsets.fromLTRB(15, 13, 15, 13),
        decoration: BoxDecoration(
          color: VipColors.surfaceCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: VipColors.borderSubtle),
        ),
        child: Column(
          children: [
            Row(
              children: [
                SupportTypeDisc(type: request.type),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.subject,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: body(size: 14, weight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${supportNumber(request.number)} · $about',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: body(size: 11, color: VipColors.textTertiary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SupportStatusBadge(status: request.status),
              ],
            ),
            if (last != null || unread > 0) ...[
              const SizedBox(height: 12),
              Divider(height: 1, thickness: 1, color: VipColors.borderSubtle),
              const SizedBox(height: 11),
              Row(
                children: [
                  Expanded(
                    child: last == null
                        ? const SizedBox()
                        : Text.rich(
                            TextSpan(
                              text: '${last.$1}: ',
                              style: body(
                                size: 12,
                                weight: FontWeight.w800,
                                color: VipColors.goldAccent,
                              ),
                              children: [
                                TextSpan(
                                  text: last.$2.replaceAll('\n', ' '),
                                  style: body(
                                    size: 12,
                                    color: VipColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                  ),
                  if (last != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      formatMoment(last.$3, now),
                      style: body(size: 11, color: VipColors.textMuted),
                    ),
                  ],
                  if (unread > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      constraints: const BoxConstraints(minWidth: 20),
                      height: 20,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: VipColors.gold,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        localDigits(unread),
                        style: body(
                          size: 11,
                          weight: FontWeight.w800,
                          color: VipColors.ink,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _or(String v, String other) => v.isEmpty ? other : v;
}

class _Empty extends StatelessWidget {
  const _Empty({required this.title, this.text, this.action, this.onAction});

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
          child: const VipIcon('nav_support', size: 26),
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
