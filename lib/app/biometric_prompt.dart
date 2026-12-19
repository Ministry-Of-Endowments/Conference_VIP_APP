import 'package:flutter/material.dart';

import '../api/biometric_login.dart';
import 'locale.dart';
import 'theme.dart';
import 'widgets.dart';

/// Shows the "turn on fingerprint sign-in?" pop-up the first time a guest
/// signs in on this phone. Does nothing if they were asked before, if it is
/// already on, or if the phone has no fingerprint or face set up.
Future<void> offerBiometricLogin(BuildContext context) async {
  if (!await BiometricLogin.shouldOffer()) return;
  final kind = await BiometricLogin.kind();
  if (!context.mounted) return;
  await BiometricLogin.markAsked();
  if (!context.mounted) return;
  final on = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: VipColors.surfaceCard,
    barrierColor: VipColors.ink.withValues(alpha: 0.55),
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      side: BorderSide(color: VipColors.borderDefault),
    ),
    builder: (_) => BiometricPromptSheet(kind: kind),
  );
  if (on == true && context.mounted) {
    final l = context.l10n;
    showVipToast(context, l.bioEnabled(kind.label(l)));
  }
}

/// Not in the Figma file; built from its "O · اتصال" sheet (handle, title,
/// 54-tall primary and outlined buttons). Pops true once it is on.
class BiometricPromptSheet extends StatefulWidget {
  const BiometricPromptSheet({super.key, required this.kind});

  final BiometricKind kind;

  @override
  State<BiometricPromptSheet> createState() => _BiometricPromptSheetState();
}

class _BiometricPromptSheetState extends State<BiometricPromptSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _enable() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final l = context.l10n;
    final result = await BiometricLogin.enable(l);
    if (!mounted) return;
    if (result == BiometricResult.ok) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _busy = false;
      _error = result.message(l);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final method = widget.kind.label(l);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: VipColors.borderStrong,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: VipColors.goldFill(0.12),
                shape: BoxShape.circle,
                border: Border.all(color: VipColors.goldA(0.35)),
              ),
              child: VipIcon(widget.kind.icon, size: 36),
            ),
            const SizedBox(height: 16),
            Text(
              l.bioPromptTitle(method),
              textAlign: TextAlign.center,
              style: body(size: 17, weight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              l.bioPromptBody(method),
              textAlign: TextAlign.center,
              style: body(
                size: 13,
                color: VipColors.textSecondary,
                height: 1.6,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: body(size: 12, color: VipColors.danger, height: 1.5),
              ),
            ],
            const SizedBox(height: 24),
            GoldButton(label: l.bioEnable, onTap: _busy ? null : _enable),
            const SizedBox(height: 12),
            PressScale(
              onTap: _busy ? null : () => Navigator.of(context).pop(false),
              child: Container(
                height: 54,
                width: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: VipColors.borderStrong),
                ),
                child: Text(
                  l.bioNotNow,
                  style: body(
                    size: 15,
                    weight: FontWeight.w700,
                    color: VipColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
