import 'dart:io';

import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../api/api_client.dart';
import '../api/car_requests.dart';
import '../api/support_live.dart';
import '../api/support_requests.dart';
import '../app/cairo_time.dart';
import '../app/chat_composer.dart';
import '../app/dial.dart';
import '../app/formats.dart';
import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'support_widgets.dart';

/// One support request as a conversation: what the guest asked for, each
/// step it went through, and the comments and files of both sides in time
/// order. An approved car request has the car and driver on top.
class SupportThreadScreen extends StatefulWidget {
  const SupportThreadScreen({
    super.key,
    required this.id,
    this.request,
    this.now = cairoNow,
  });

  final int id;

  /// What the list already knows, shown while the rest loads.
  final SupportRequest? request;

  /// The clock, so tests can fix "today".
  final DateTime Function() now;

  @override
  State<SupportThreadScreen> createState() => _SupportThreadScreenState();
}

class _SupportThreadScreenState extends State<SupportThreadScreen> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  final _key = SendKey();
  SupportThread? _thread;
  String? _error;
  bool _loading = false;
  bool _again = false;

  /// A comment, a file or the cancellation is on its way.
  bool _busy = false;
  int _shown = 0;

  SupportService get _service => SupportService.instance;

  @override
  void initState() {
    super.initState();
    SupportService.changes.addListener(_load);
    SupportLive.watch(widget.id);
    _load();
  }

  @override
  void dispose() {
    SupportService.changes.removeListener(_load);
    SupportLive.unwatch(widget.id);
    // A reply seen here may have reached the inbox only after it loaded.
    if (_thread != null) _markRead();
    _input.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _markRead() => _service.markRead(widget.id).catchError((_) {});

  /// Changes that come while it loads make it load once more, not at once.
  Future<void> _load() async {
    _again = true;
    if (_loading) return;
    _loading = true;
    while (_again && mounted) {
      _again = false;
      try {
        final thread = await _service.thread(widget.id);
        if (!mounted) return;
        setState(() {
          _thread = thread;
          _error = null;
        });
        _markRead();
        final count =
            thread.comments.length +
            thread.attachments.length +
            thread.steps.length;
        if (count != _shown) {
          _shown = count;
          _toBottom();
        }
      } catch (e) {
        if (!mounted) return;
        final l = context.l10n;
        setState(() => _error = supportError(l, e, l.supLoadFailed));
      }
    }
    _loading = false;
  }

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      _scroll.position.maxScrollExtent,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  });

  /// Runs one action at a time and says why it failed. Returns whether it
  /// was done; the change itself makes the screen load again.
  Future<bool> _do(Future<void> Function() action, String failure) async {
    setState(() => _busy = true);
    try {
      await action();
      return true;
    } catch (e) {
      if (!mounted) return false;
      showVipToast(
        context,
        supportError(context.l10n, e, failure),
        icon: 'alert',
      );
      // The request moved on meanwhile (reviewed, closed…): show it as it is.
      if (e is ApiException && e.codes.isNotEmpty) _load();
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _busy) return;
    final body = {'content': text, 'isInternal': false};
    final sent = await _do(
      () => _service.comment(widget.id, body, _key.of(body)),
      context.l10n.supCommentFailed,
    );
    if (!sent || !mounted) return;
    _key.reset();
    // Keep what was typed while it was on its way.
    if (_input.text.trim() == text) _input.clear();
    setState(() {});
  }

  Future<void> _attach() async {
    if (_busy) return;
    final file = await pickSupportFile(context);
    if (file == null || !mounted) return;
    await _do(
      () => _service.attach(widget.id, file),
      context.l10n.supAttachFailed,
    );
  }

  Future<void> _cancel(SupportDetails details) async {
    if (_busy) return;
    final l = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: VipColors.surfaceCard,
        title: Text(l.reqDetCancelTitle, style: display(size: 18)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              l.reqDetCancelKeep,
              style: body(size: 13, color: VipColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              l.reqDetCancelConfirm,
              style: body(
                size: 13,
                weight: FontWeight.w800,
                color: VipColors.danger,
              ),
            ),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    final done = await _do(
      () => _service.cancel(details),
      l.reqDetCancelFailed,
    );
    if (done && mounted) {
      showVipToast(context, l.reqDetCancelled, icon: 'check');
    }
  }

  Future<void> _openFile(SupportAttachment a) async {
    if (_busy) return;
    await _do(() async {
      final bytes = await _service.download(a);
      if (!mounted) return;
      if (a.isImage) {
        showSupportPhoto(context, bytes);
        return;
      }
      // Only the app can read this folder; the name is ours, not the server's.
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/support-${a.id}.pdf');
      await file.writeAsBytes(bytes, flush: true);
      final result = await OpenFilex.open(file.path, type: 'application/pdf');
      if (result.type != ResultType.done) throw StateError('no viewer');
    }, context.l10n.supFilePickFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final thread = _thread;
    final request = thread?.details.request ?? widget.request;
    return Scaffold(
      body: Column(
        children: [
          _Header(
            request: request,
            trip: thread?.details.trip,
            now: widget.now(),
          ),
          Expanded(
            child: thread == null
                ? Center(
                    child: _error == null
                        ? const CircularProgressIndicator(color: VipColors.gold)
                        : _failed(l),
                  )
                : RefreshIndicator(
                    color: VipColors.gold,
                    onRefresh: _load,
                    child: ListView(
                      controller: _scroll,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                      children: [
                        if (thread.car?.car != null) ...[
                          _CarCard(request: thread.car!),
                          const SizedBox(height: 16),
                        ],
                        if (thread.details.request.status.canCancel) ...[
                          _CancelCard(
                            text:
                                thread.details.request.status ==
                                    SupportStatus.pending
                                ? l.supNotStarted
                                : l.supInReview,
                            onCancel: () => _cancel(thread.details),
                          ),
                          const SizedBox(height: 16),
                        ],
                        for (final w in _timeline(l, thread))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: w,
                          ),
                      ],
                    ),
                  ),
          ),
          if (thread != null)
            thread.details.request.status.isFinal
                ? _Ended(type: thread.details.request.type)
                : ChatComposer(
                    hint: l.supComment,
                    controller: _input,
                    focus: _focus,
                    active: !_busy && _input.text.trim().isNotEmpty,
                    onChanged: (_) => setState(() {}),
                    onSend: _send,
                    onAttach: _attach,
                  ),
        ],
      ),
    );
  }

  Widget _failed(AppLocalizations l) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(_error!, style: body(size: 13, color: VipColors.textTertiary)),
      const SizedBox(height: 12),
      PressScale(
        onTap: _load,
        child: Text(
          l.myReqRetry,
          style: body(
            size: 13,
            weight: FontWeight.w800,
            color: VipColors.goldAccent,
          ),
        ),
      ),
    ],
  );

  List<Widget> _timeline(AppLocalizations l, SupportThread t) {
    final d = t.details;
    final r = d.request;
    final now = widget.now();
    final team = switch (r.type) {
      SupportType.accommodation => l.supTeamStay,
      SupportType.reception => l.supTeamReception,
      SupportType.transportation || SupportType.general => l.supTeamOps,
    };
    final entries = <(DateTime, Widget)>[];

    for (final s in t.steps) {
      final label = s.isFirst
          ? l.supStepSent(team)
          : switch (s.status) {
              SupportStatus.pending => l.reqStatusPending,
              SupportStatus.underReview => l.reqStatusUnderReview,
              SupportStatus.approved => l.supStepApproved,
              SupportStatus.inProgress => l.supStepInProgress,
              SupportStatus.closed => l.supStepClosed,
              SupportStatus.rejected => l.supStepRejected,
              SupportStatus.cancelled => l.supStepCancelled,
            };
      entries.add((
        s.at,
        _Step(s.isFirst ? label : '$label · ${formatMoment(s.at, now)}'),
      ));
      if (s.status == SupportStatus.rejected) {
        final trip = d.trip?.rejectionReason ?? '';
        final reason = trip.isNotEmpty ? trip : s.reason;
        if (reason.isNotEmpty) {
          entries.add((
            s.at,
            _Bubble(
              sender: l.reqDetRejectReason,
              text: reason,
              time: formatMoment(s.at, now),
            ),
          ));
        }
      }
    }
    // The reply that came with the team's last decision.
    final reply = d.trip?.opsReply ?? '';
    if (reply.isNotEmpty && t.steps.isNotEmpty) {
      entries.add((
        t.steps.last.at,
        _Bubble(
          sender: l.reqDetOpsReply,
          text: reply,
          time: formatMoment(t.steps.last.at, now),
        ),
      ));
    }
    for (final c in t.comments) {
      entries.add((
        c.createdAt,
        _Bubble(
          sender: d.isMine(c)
              ? null
              : (c.authorName.isEmpty ? l.supTeam : c.authorName),
          text: c.content,
          time: formatMoment(c.createdAt, now),
        ),
      ));
    }
    for (final a in t.attachments) {
      final mine = d.isAuthor(a.uploadedById, a.uploadedByName);
      entries.add((
        a.createdAt,
        _Bubble(
          sender: mine
              ? null
              : (a.uploadedByName.isEmpty ? l.supTeam : a.uploadedByName),
          text: a.fileName,
          time: formatMoment(a.createdAt, now),
          onOpen: () => _openFile(a),
        ),
      ));
    }

    // Dart's sort may swap entries of the same moment, so keep their order.
    final order = [for (final (i, e) in entries.indexed) (e.$1, i, e.$2)]
      ..sort((a, b) {
        final byTime = a.$1.compareTo(b.$1);
        return byTime != 0 ? byTime : a.$2.compareTo(b.$2);
      });
    return [
      _Bubble(
        sender: d.byStaff ? l.supTeam : null,
        text: _asked(l, d, now),
        time: formatMoment(r.createdAt, now),
      ),
      for (final e in order) e.$3,
      if (r.status == SupportStatus.pending && t.comments.isEmpty)
        Text(
          l.supAddDetails,
          textAlign: TextAlign.center,
          style: body(size: 12, color: VipColors.textSecondary, height: 1.6),
        ),
    ];
  }

  /// The guest's request; for a car, the trip comes before the notes.
  String _asked(AppLocalizations l, SupportDetails d, DateTime now) {
    final trip = d.trip;
    if (trip == null) return d.description;
    String time(DateTime t) => formatTime(DayTime(t.hour, t.minute));
    final start = trip.start;
    final end = trip.end;
    final subject = d.request.subject;
    return [
      subject,
      if (trip.pickup.isNotEmpty) l.supFrom(trip.pickup),
      if (start != null)
        '${formatTripDay(start, now)} · ${time(start)}'
            '${end == null ? '' : ' – ${time(end)}'}',
      if (d.description != subject) d.description,
    ].join('\n');
  }
}

/// Card strip under the status bar: what the request is and its status.
class _Header extends StatelessWidget {
  const _Header({required this.request, required this.trip, required this.now});

  final SupportRequest? request;
  final SupportTrip? trip;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final r = request;
    final at = trip?.start;
    return Container(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
      decoration: BoxDecoration(
        color: VipColors.surfaceCard,
        border: Border(bottom: BorderSide(color: VipColors.borderSubtle)),
      ),
      child: SizedBox(
        height: 75,
        child: Row(
          children: [
            PressScale(
              onTap: () => Navigator.of(context).maybePop(),
              child: const SizedBox(
                width: 52,
                height: 60,
                child: Center(child: BackIcon()),
              ),
            ),
            if (r != null) ...[
              SupportTypeDisc(type: r.type),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.subject,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: body(size: 15, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${supportNumber(r.number)} · '
                      '${at == null ? supportTypeLabel(context.l10n, r.type) : formatTripStart(at, now)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: body(size: 11, color: VipColors.textTertiary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SupportStatusBadge(status: r.status),
              const SizedBox(width: 16),
            ],
          ],
        ),
      ),
    );
  }
}

/// The assigned car: arrival time and plate, then the car, driver and call.
class _CarCard extends StatelessWidget {
  const _CarCard({required this.request});

  final CarRequest request;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final car = request.car!;
    final eta = request.eta;
    final driver = formatDriverName(car);
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: VipColors.surfaceHighlight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: VipColors.borderDefault),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: eta == null
                    ? const SizedBox()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.supCarArrives,
                            style: body(
                              size: 11,
                              color: VipColors.textTertiary,
                            ),
                          ),
                          Text(
                            formatTime(eta),
                            style: display(
                              size: 24,
                              color: VipColors.goldAccent,
                            ),
                          ),
                        ],
                      ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: VipColors.cream,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  formatPlate(car),
                  style: body(
                    size: 14,
                    weight: FontWeight.w800,
                    color: VipColors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, thickness: 1, color: VipColors.borderSubtle),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatCarLine(car),
                      style: body(size: 14, weight: FontWeight.w800),
                    ),
                    if (driver.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        l.supDriver(driver),
                        style: body(size: 12, color: VipColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              if (car.driverPhone.isNotEmpty)
                PressScale(
                  onTap: () => callDriver(context, phone: car.driverPhone),
                  child: Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: VipColors.action,
                      shape: BoxShape.circle,
                    ),
                    child: VipIcon(
                      'phone',
                      size: 18,
                      color: VipColors.onAction,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CancelCard extends StatelessWidget {
  const _CancelCard({required this.text, required this.onCancel});

  final String text;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.only(start: 16, end: 6),
    decoration: BoxDecoration(
      color: VipColors.surfaceHighlight,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: VipColors.borderDefault),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: body(size: 12, color: VipColors.textSecondary),
          ),
        ),
        TextButton(
          onPressed: onCancel,
          child: Text(
            context.l10n.reqDetCancel,
            style: body(
              size: 13,
              weight: FontWeight.w800,
              color: VipColors.danger,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Step extends StatelessWidget {
  const _Step(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: VipColors.goldFill(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: body(
          size: 11,
          weight: FontWeight.w800,
          color: VipColors.goldAccent,
        ),
      ),
    ),
  );
}

/// A comment, or a file when [onOpen] is set. The guest's own have no
/// [sender] and sit on the end side.
class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.sender,
    required this.text,
    required this.time,
    this.onOpen,
  });

  final String? sender;
  final String text;
  final String time;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final mine = sender == null;
    final ink = mine ? VipColors.onAction : VipColors.textPrimary;
    final bubble = Container(
      constraints: const BoxConstraints(maxWidth: 280, minWidth: 120),
      padding: const EdgeInsets.fromLTRB(14, 9, 14, 8),
      decoration: BoxDecoration(
        color: mine ? VipColors.action : VipColors.surfaceCard,
        border: mine ? null : Border.all(color: VipColors.borderSubtle),
        borderRadius: BorderRadiusDirectional.only(
          topStart: const Radius.circular(18),
          topEnd: const Radius.circular(18),
          bottomStart: Radius.circular(mine ? 18 : 6),
          bottomEnd: Radius.circular(mine ? 6 : 18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!mine) ...[
            Text(
              sender!,
              style: body(
                size: 11,
                weight: FontWeight.w800,
                color: VipColors.goldAccent,
              ),
            ),
            const SizedBox(height: 4),
          ],
          if (onOpen == null)
            Text(text, style: body(size: 13, color: ink, height: 1.6))
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                VipIcon('file', size: 18, color: ink),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: body(size: 13, weight: FontWeight.w700, color: ink),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 4),
          Text(
            time,
            style: body(
              size: 10,
              color: mine
                  ? VipColors.onAction.withValues(alpha: 0.7)
                  : VipColors.textMuted,
            ),
          ),
        ],
      ),
    );
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: onOpen == null ? bubble : PressScale(onTap: onOpen, child: bubble),
    );
  }
}

/// In place of the composer once the request is final.
class _Ended extends StatelessWidget {
  const _Ended({required this.type});

  final SupportType type;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: VipColors.surfaceCard,
      border: Border(top: BorderSide(color: VipColors.borderSubtle)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          children: [
            Text(
              context.l10n.supEndedNote,
              textAlign: TextAlign.center,
              style: body(size: 12, color: VipColors.textTertiary),
            ),
            const SizedBox(height: 12),
            PressScale(
              onTap: () =>
                  Navigator.of(context)
                      .pushReplacement(vipRoute(newSupportForm(type))),
              child: Container(
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: VipColors.goldA(0.45)),
                ),
                child: Text(
                  context.l10n.supNew,
                  style: body(
                    size: 15,
                    weight: FontWeight.w800,
                    color: VipColors.goldAccent,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
