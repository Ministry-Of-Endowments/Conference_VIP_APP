import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/support_requests.dart';
import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'support_thread_screen.dart';
import 'support_widgets.dart';

/// A new accommodation, reception or general request: the guest writes it in
/// their own words and may attach files. A car has its own form.
class NewSupportScreen extends StatefulWidget {
  const NewSupportScreen({super.key, this.type = SupportType.general});

  final SupportType type;

  @override
  State<NewSupportScreen> createState() => _NewSupportScreenState();
}

class _NewSupportScreenState extends State<NewSupportScreen> {
  final _text = TextEditingController();
  final _files = <SupportFile>[];
  final _key = SendKey();
  late SupportType _type = widget.type;
  bool _sending = false;
  bool _missing = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _select(SupportType t) {
    if (_sending) return;
    if (t == SupportType.transportation) {
      swapSupportForm(context, t);
    } else {
      setState(() => _type = t);
    }
  }

  Future<void> _attach() async {
    if (_sending) return;
    final file = await pickSupportFile(context);
    if (file != null && mounted) setState(() => _files.add(file));
  }

  Future<void> _send() async {
    if (_sending) return;
    FocusScope.of(context).unfocus();
    if (_text.text.trim().isEmpty) {
      HapticFeedback.mediumImpact();
      setState(() => _missing = true);
      return;
    }
    setState(() => _sending = true);
    final service = SupportService.instance;
    final SupportDetails created;
    try {
      final body = supportBody(_type, _text.text);
      created = await service.create(body, _key.of(body));
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      showVipToast(
        context,
        supportError(context.l10n, e, context.l10n.carReqErrSend),
        icon: 'alert',
      );
      return;
    }
    // The request is in; a file that fails can be attached from its screen.
    var failed = false;
    for (final file in _files) {
      try {
        await service.attach(created.request.id, file);
      } catch (_) {
        failed = true;
      }
    }
    if (!mounted) return;
    if (failed) {
      showVipToast(context, context.l10n.supAttachFailedSent, icon: 'alert');
    }
    Navigator.of(context).pushReplacement(
      vipRoute(
        SupportThreadScreen(id: created.request.id, request: created.request),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            VipTopBar(title: l.supNew),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  SupportTypeHeader(selected: _type, onSelect: _select),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      l.supHelp,
                      style: body(size: 15, weight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: VipColors.fieldBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: _missing
                            ? VipColors.danger
                            : VipColors.borderDefault,
                      ),
                    ),
                    child: TextField(
                      key: const Key('supportText'),
                      controller: _text,
                      readOnly: _sending,
                      minLines: 6,
                      maxLines: 12,
                      maxLength: 4000,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      cursorColor: VipColors.gold,
                      style: body(size: 14, height: 1.6),
                      onChanged: (_) {
                        if (_missing) setState(() => _missing = false);
                      },
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        counterText: '',
                        hintText: l.supHint,
                        hintStyle: body(size: 14, color: VipColors.textMuted),
                      ),
                    ),
                  ),
                  if (_missing)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                      child: Text(
                        l.supTextRequired,
                        style: body(
                          size: 12,
                          weight: FontWeight.w700,
                          color: VipColors.danger,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  for (final f in _files) _fileRow(f),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: PressScale(
                      onTap: _attach,
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: VipColors.borderDefault),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const VipIcon('c_clip', size: 18),
                            const SizedBox(width: 8),
                            Text(
                              l.supAttach,
                              style: body(
                                size: 13,
                                weight: FontWeight.w700,
                                color: VipColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      const VipIcon('info', size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l.supNotify,
                          style: body(size: 12, color: VipColors.textTertiary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GoldButton(
                    label: _sending ? l.carReqSending : l.supSend,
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

  Widget _fileRow(SupportFile f) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        const SizedBox(width: 4),
        const VipIcon('file', size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            f.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: body(size: 13),
          ),
        ),
        IconButton(
          tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
          onPressed: _sending ? null : () => setState(() => _files.remove(f)),
          icon: Icon(Icons.close, size: 18, color: VipColors.textTertiary),
        ),
      ],
    ),
  );
}
