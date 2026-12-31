import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/api_client.dart';
import '../api/car_requests.dart';
import '../api/support_requests.dart';
import '../app/cairo_time.dart';
import '../app/formats.dart';
import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'my_requests_screen.dart';
import 'request_sent_screen.dart';
import 'support_thread_screen.dart';
import 'support_widgets.dart';

/// The car request form for a regular foreign guest (Mini-SRS FR-TRN-11):
/// destination, optional Google Maps link and date, start time, optional end
/// time and notes, checked by [validateCarRequest] before sending.
class CarRequestScreen extends StatefulWidget {
  const CarRequestScreen({
    super.key,
    this.now = cairoNow,
    this.fromSupport = false,
  });

  /// Opened from the Support tab: the other request types show above the
  /// form, and the sent request opens as a conversation.
  final bool fromSupport;

  /// The clock, so tests can fix "today".
  final DateTime Function() now;

  @override
  State<CarRequestScreen> createState() => _CarRequestScreenState();
}

class _CarRequestScreenState extends State<CarRequestScreen> {
  final _pickup = TextEditingController();
  final _destination = TextEditingController();
  final _mapsLink = TextEditingController();
  final _notes = TextEditingController();
  DateTime? _date;
  DayTime? _start;
  DayTime? _end;
  bool _sending = false;
  final _key = SendKey();

  /// Errors show only after the first send attempt, then update as the
  /// guest types.
  bool _tried = false;

  CarRequestDraft get _draft => CarRequestDraft(
    pickup: _pickup.text,
    destination: _destination.text,
    mapsLink: _mapsLink.text,
    date: _date,
    start: _start,
    end: _end,
    notes: _notes.text.trim(),
  );

  Map<CarRequestField, CarRequestError> get _errors =>
      _tried ? validateCarRequest(_draft, widget.now()) : const {};

  @override
  void dispose() {
    _pickup.dispose();
    _destination.dispose();
    _mapsLink.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _changed() {
    if (_tried) setState(() {});
  }

  Future<void> _pasteLink() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) return;
    _mapsLink.text = text;
    _changed();
  }

  /// Takes the focus from the field itself, so closing a picker does not give
  /// it back and open the keyboard over the form.
  void _leaveField() => FocusManager.instance.primaryFocus?.unfocus();

  Future<void> _pickDate() async {
    _leaveField();
    final today = widget.now();
    final first = DateTime(today.year, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? first,
      firstDate: first,
      lastDate: first.add(const Duration(days: 90)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime({required bool start}) async {
    _leaveField();
    final now = widget.now();
    final current = start ? _start : _end;
    final picked = await showTimePicker(
      context: context,
      initialTime: current != null
          ? TimeOfDay(hour: current.hour, minute: current.minute)
          : TimeOfDay(hour: now.hour, minute: now.minute),
    );
    if (picked == null) return;
    final t = DayTime(picked.hour, picked.minute);
    setState(() => start ? _start = t : _end = t);
  }

  Future<void> _send() async {
    if (_sending) return;
    FocusScope.of(context).unfocus();
    setState(() => _tried = true);
    if (validateCarRequest(_draft, widget.now()).isNotEmpty) {
      HapticFeedback.mediumImpact();
      return;
    }
    setState(() => _sending = true);
    final Widget sent;
    try {
      sent = await _submit();
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      showVipToast(
        context,
        carRequestSendError(context.l10n, e),
        icon: 'alert',
      );
      return;
    }
    if (!mounted) return;
    // The sent screen replaces the form, so Back does not reopen it filled.
    Navigator.of(context).pushReplacement(vipRoute(sent));
  }

  /// Sends the request and returns the screen that shows it.
  Future<Widget> _submit() async {
    if (!widget.fromSupport) {
      final request = await CarRequestService.instance.submit(_draft);
      return RequestSentScreen(request: request, now: widget.now);
    }
    final body = carBody(
      _draft,
      widget.now(),
      subject: context.l10n.supCarTo(_draft.destination.trim()),
    );
    final created = await SupportService.instance.create(body, _key.of(body));
    return SupportThreadScreen(
      id: created.request.id,
      request: created.request,
    );
  }

  String? _message(CarRequestField field) {
    final l = context.l10n;
    return switch (_errors[field]) {
      null => null,
      CarRequestError.destinationRequired => l.carReqErrDestination,
      CarRequestError.mapsLinkInvalid => l.carReqErrMapsInvalid,
      CarRequestError.dateInPast => l.carReqErrDatePast,
      CarRequestError.startRequired => l.carReqErrStartRequired,
      CarRequestError.startInPast => l.carReqErrStartPast,
      CarRequestError.endNotAfterStart => l.carReqErrEndBeforeStart,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            widget.fromSupport
                ? VipTopBar(title: l.supNew)
                : VipTopBar(
                    trailing: _MyRequestsButton(label: l.carReqMyRequests),
                  ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  if (widget.fromSupport) ...[
                    const SizedBox(height: 8),
                    SupportTypeHeader(
                      selected: SupportType.transportation,
                      onSelect: (t) {
                        if (_sending || t == SupportType.transportation) return;
                        swapSupportForm(context, t);
                      },
                    ),
                  ],
                  _Heading(
                    child: FadeSlideIn(
                      child: Text(
                        l.carReqService,
                        style: body(
                          size: 12,
                          weight: FontWeight.w800,
                          color: VipColors.goldText,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  _Heading(
                    child: FadeSlideIn(
                      delay: const Duration(milliseconds: 60),
                      child: Text(l.carReqWhereTo, style: display(size: 30)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (widget.fromSupport)
                    _Labeled(
                      label: l.supPickup,
                      optional: l.carReqOptional,
                      child: _TextBox(
                        key: const Key('carReqPickup'),
                        controller: _pickup,
                        icon: 'pin',
                        maxLength: 200,
                        hint: l.supPickupHint,
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 120),
                    child: _Labeled(
                      label: l.carReqDestination,
                      error: _message(CarRequestField.destination),
                      child: _TextBox(
                        key: const Key('carReqDestination'),
                        controller: _destination,
                        icon: 'pin',
                        // The server takes up to 500 characters.
                        maxLength: 500,
                        hint: l.carReqDestinationHint,
                        error: _message(CarRequestField.destination) != null,
                        textInputAction: TextInputAction.next,
                        onChanged: (_) => _changed(),
                      ),
                    ),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 160),
                    child: _Labeled(
                      label: l.carReqMapsLink,
                      optional: l.carReqOptional,
                      error: _message(CarRequestField.mapsLink),
                      child: _TextBox(
                        key: const Key('carReqMapsLink'),
                        controller: _mapsLink,
                        icon: 'c_map',
                        hint: 'https://maps.app.goo.gl/…',
                        ltr: true,
                        keyboardType: TextInputType.url,
                        error: _message(CarRequestField.mapsLink) != null,
                        onChanged: (_) => _changed(),
                        trailing: _SmallButton(
                          label: l.carReqPaste,
                          onTap: _pasteLink,
                        ),
                      ),
                    ),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 200),
                    child: _Labeled(
                      label: l.carReqDate,
                      optional: l.carReqOptional,
                      error: _message(CarRequestField.date),
                      child: _PickerBox(
                        key: const Key('carReqDate'),
                        icon: 'cal',
                        value: _date == null ? null : formatDay(_date!),
                        placeholder: l.carReqDateToday,
                        error: _message(CarRequestField.date) != null,
                        onTap: _pickDate,
                        onClear: _date == null
                            ? null
                            : () => setState(() => _date = null),
                      ),
                    ),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 240),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _Labeled(
                            label: l.carReqStart,
                            error: _message(CarRequestField.start),
                            child: _PickerBox(
                              key: const Key('carReqStart'),
                              icon: 'b_clock',
                              value: _start == null
                                  ? null
                                  : formatTime(_start!),
                              placeholder: l.carReqChoose,
                              error: _message(CarRequestField.start) != null,
                              onTap: () => _pickTime(start: true),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _Labeled(
                            label: l.carReqEnd,
                            optional: l.carReqOptional,
                            error: _message(CarRequestField.end),
                            child: _PickerBox(
                              key: const Key('carReqEnd'),
                              icon: 'b_clock',
                              value: _end == null ? null : formatTime(_end!),
                              placeholder: l.carReqChoose,
                              error: _message(CarRequestField.end) != null,
                              onTap: () => _pickTime(start: false),
                              onClear: _end == null
                                  ? null
                                  : () => setState(() => _end = null),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 280),
                    child: _Labeled(
                      label: l.carReqNotesLabel,
                      optional: l.carReqOptional,
                      child: _TextBox(
                        key: const Key('carReqNotes'),
                        controller: _notes,
                        icon: 'edit',
                        hint: l.carReqNotesHint,
                        maxLines: 3,
                        maxLength: 500,
                      ),
                    ),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 320),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 6,
                        end: 8,
                        top: 4,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 1),
                            child: VipIcon('info', size: 16),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${l.carReqInfo}\n${l.carReqCairoTime}',
                              style: body(
                                size: 12,
                                color: VipColors.textMuted,
                                height: 1.55,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  GoldButton(
                    label: _sending ? l.carReqSending : l.carReqConfirm,
                    icon: _sending ? null : 'send',
                    onTap: _send,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Headings sit 20 from the screen edge (4 more than the 16 content inset).
class _Heading extends StatelessWidget {
  const _Heading({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: child);
}

class _MyRequestsButton extends StatelessWidget {
  const _MyRequestsButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: () =>
          Navigator.of(context).push(vipRoute(const MyRequestsScreen())),
      child: Container(
        width: 90,
        height: 32,
        padding: const EdgeInsetsDirectional.only(start: 15, end: 13),
        decoration: BoxDecoration(
          color: VipColors.action,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: VipColors.borderDefault),
        ),
        child: Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  label,
                  style: body(
                    size: 12,
                    weight: FontWeight.w800,
                    color: VipColors.onAction,
                  ),
                ),
              ),
            ),
            VipIcon('file', size: 18, color: VipColors.onAction),
          ],
        ),
      ),
    );
  }
}

/// A field label, the field, and its error underneath.
class _Labeled extends StatelessWidget {
  const _Labeled({
    required this.label,
    required this.child,
    this.optional,
    this.error,
  });

  final String label;
  final String? optional;
  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Heading(
            child: Text.rich(
              TextSpan(
                text: label,
                children: [
                  if (optional != null)
                    TextSpan(
                      text: '  ·  $optional',
                      style: body(size: 11, color: VipColors.textTertiary),
                    ),
                ],
              ),
              style: body(
                size: 13,
                weight: FontWeight.w800,
                color: VipColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 6),
          child,
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: AlignmentDirectional.topStart,
            child: error == null
                ? const SizedBox(width: double.infinity)
                : _Heading(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        error!,
                        style: body(
                          size: 12,
                          weight: FontWeight.w700,
                          color: VipColors.danger,
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

BoxDecoration _boxDecoration({required bool error}) => BoxDecoration(
  color: VipColors.fieldBg,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(
    color: error ? VipColors.danger : VipColors.borderDefault,
    width: error ? 1.5 : 1,
  ),
);

class _TextBox extends StatelessWidget {
  const _TextBox({
    super.key,
    required this.controller,
    required this.icon,
    required this.hint,
    this.error = false,
    this.ltr = false,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.maxLength,
    this.onChanged,
    this.trailing,
  });

  final TextEditingController controller;
  final String icon;
  final String hint;
  final bool error;

  /// Links are typed left to right.
  final bool ltr;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int maxLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsetsDirectional.only(start: 15, end: 10),
      decoration: _boxDecoration(error: error),
      child: Row(
        crossAxisAlignment: maxLines > 1
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(top: maxLines > 1 ? 18 : 0),
            child: VipIcon(icon, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: TextField(
                controller: controller,
                autocorrect: !ltr,
                enableSuggestions: !ltr,
                textDirection: ltr ? TextDirection.ltr : null,
                keyboardType:
                    keyboardType ??
                    (maxLines > 1 ? TextInputType.multiline : null),
                textInputAction: textInputAction,
                minLines: 1,
                maxLines: maxLines,
                maxLength: maxLength,
                maxLengthEnforcement: MaxLengthEnforcement.enforced,
                onChanged: onChanged,
                cursorColor: VipColors.gold,
                style: body(size: 14, color: VipColors.textPrimary),
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  counterText: '',
                  hintText: hint,
                  hintTextDirection: ltr ? TextDirection.ltr : null,
                  hintStyle: body(size: 13, color: VipColors.textMuted),
                ),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A tappable box that opens a date or time picker.
class _PickerBox extends StatelessWidget {
  const _PickerBox({
    super.key,
    required this.icon,
    required this.value,
    required this.placeholder,
    required this.onTap,
    this.error = false,
    this.onClear,
  });

  final String icon;
  final String? value;
  final String placeholder;
  final VoidCallback onTap;
  final bool error;

  /// Shown as a small × when the field is optional and has a value.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 56,
        padding: const EdgeInsetsDirectional.only(start: 15, end: 8),
        decoration: _boxDecoration(error: error),
        child: Row(
          children: [
            VipIcon(icon, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                value ?? placeholder,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: body(
                  size: 14,
                  weight: value == null ? FontWeight.w400 : FontWeight.w700,
                  color: value == null
                      ? VipColors.textMuted
                      : VipColors.textPrimary,
                ),
              ),
            ),
            if (onClear != null)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onClear,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    '×',
                    style: body(size: 18, color: VipColors.textTertiary),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: VipColors.goldFill(0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: VipColors.goldA(0.35)),
        ),
        child: Text(
          label,
          style: body(
            size: 12,
            weight: FontWeight.w800,
            color: VipColors.goldAccent,
          ),
        ),
      ),
    );
  }
}

/// Why sending failed, in the app's language: a fixed code the server sends
/// in `errors` is said here; otherwise its own reason, else a general line.
String carRequestSendError(AppLocalizations l, Object e) {
  if (e is! ApiException) return l.carReqErrSend;
  for (final code in e.codes) {
    final known = switch (code) {
      'OpenRequestExists' => l.carReqErrOpenExists,
      'StartAtInPast' => l.carReqErrStartPast,
      'ReturnTimeExceeded' => l.carReqErrAfterReturn,
      'InvalidDestinationMapUrl' => l.carReqErrMapsInvalid,
      'DestinationTooLong' => l.carReqErrDestinationLong,
      'GuestNotesTooLong' => l.carReqErrNotesLong,
      'SUPPORT_REQUEST_SCHEDULE_CONFLICT' => l.supErrSchedule,
      'SUPPORT_REQUEST_CUTOVER_NOT_READY' => l.carReqErrNotReady,
      _ => null,
    };
    if (known != null) return known;
  }
  return e.message.isNotEmpty ? e.message : l.carReqErrSend;
}
