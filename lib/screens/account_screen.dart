import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../api/biometric_login.dart';
import '../api/push.dart';
import '../api/saved_session.dart';
import '../api/session.dart';
import '../app/glass.dart';
import '../app/locale.dart';
import '../app/persona.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'certificate_screen.dart';
import 'login_screen.dart';
import 'contact_us_screen.dart';
import 'notifications_screen.dart';
import '../screens/profile_screen.dart';

/// Figma "13 · حسابي · غامق" (node 6:99). Also the 4th bottom-nav tab.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, this.showBack = true});

  /// As a shell tab there is no back arrow and the nav bar overlays the bottom.
  final bool showBack;

  static const _step = Duration(milliseconds: 60);

  void _push(BuildContext context, Widget page) =>
      Navigator.of(context).push(vipRoute(page));

  void _openCertificate(BuildContext context) =>
      Navigator.of(context).push(vipRoute(const CertificateScreen()));

  void _openContact(BuildContext context) =>
      Navigator.of(context).push(vipRoute(const ContactUsScreen()));

  // Switches between Arabic and English; the app rebuilds in the new language.
  void _switchLanguage() => AppLocale.toggle();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = Text(
      l10n.accountTitle,
      style: body(size: 14, weight: FontWeight.w800),
    );
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Figma lattice: x 100, y −150, 380 square.
            const PositionedDirectional(
              start: -90,
              top: -150,
              child: LatticeBackground(size: 380, opacity: 0.5),
            ),
            Column(
              children: [
                showBack
                    ? VipTopBar(title: l10n.accountTitle)
                    : SizedBox(
                        height: 62,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Center(child: title),
                        ),
                      ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      8,
                      16,
                      showBack ? 24 : 120,
                    ),
                    children: [
                      // y 70 avatar 120.
                      const FadeSlideIn(child: Center(child: _Avatar())),
                      const SizedBox(height: 10),
                      // y 200 name, y 240 role, y 264 chip.
                      FadeSlideIn(
                        delay: _step,
                        child: SizedBox(
                          height: 40,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.topCenter,
                            child: Text(
                              Persona.fullName,
                              style: display(size: 26, height: 1.4),
                            ),
                          ),
                        ),
                      ),
                      FadeSlideIn(
                        delay: _step * 2,
                        child: SizedBox(
                          height: 24,
                          child: Text(
                            '${Persona.roleShort} · ${Persona.country}',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: body(
                              size: 12,
                              color: VipColors.textTertiary,
                            ),
                          ),
                        ),
                      ),
                      FadeSlideIn(
                        delay: _step * 3,
                        child: Center(
                          child: GoldChip(
                            label: Persona.isVip
                                ? l10n.homeGuestOfHonour
                                : l10n.homeConferenceGuest,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // y 304 stats card.
                      FadeSlideIn(delay: _step * 4, child: const _Stats()),
                      const SizedBox(height: 16),
                      // y 396 menu card.
                      FadeSlideIn(
                        delay: _step * 5,
                        child: VipCard(
                          radius: 20,
                          child: Column(
                            children: [
                              _MenuRow(
                                icon: 'b_user',
                                label: l10n.accountMenuProfile,
                                first: true,
                                onTap: () =>
                                    _push(context, const ProfileScreen()),
                              ),
                              _MenuRow(
                                icon: 'b_award',
                                label: l10n.accountMenuCertificate,
                                onTap: () => _openCertificate(context),
                              ),
                              _MenuRow(
                                icon: 'b_bell',
                                label: l10n.accountMenuNotifications,
                                onTap: () =>
                                    _push(context, const NotificationsScreen()),
                              ),
                              _MenuRow(
                                icon: 'b_chat',
                                label: l10n.accountMenuContact,
                                onTap: () => _openContact(context),
                              ),
                              _MenuRow(
                                icon: 'b_info',
                                label: l10n.langToggle,
                                onTap: _switchLanguage,
                              ),
                              const _BiometricRow(),
                              _MenuRow(
                                icon: 'b_star',
                                label: l10n.accountMenuGlassMode,
                                last: true,
                                onTap: AppGlass.toggle,
                                isOn: AppGlass.enabled,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // y 672 sign out.
                      FadeSlideIn(
                        delay: _step * 6,
                        child: const SignOutButton(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SignOutButton extends StatelessWidget {
  const SignOutButton({super.key});

  static Future<void> _signOut(BuildContext context) async {
    final nav = Navigator.of(context, rootNavigator: true);
    // First, so closing the app now cannot leave the guest signed in.
    await SavedSession.forget();
    await Push.stop();
    // Fingerprint sign-in keeps this refresh token on the device, so it is
    // revoked on the server only when fingerprint sign-in is off.
    if (!await BiometricLogin.isEnabled()) await ApiClient.logout();
    Session.clear();
    // A call that was running may have kept it again.
    await SavedSession.sync();
    nav.pushAndRemoveUntil(vipRoute(const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) => Center(
    child: PressScale(
      onTap: () => _signOut(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Text(
          context.l10n.accountSignOut,
          style: body(
            size: 13,
            weight: FontWeight.w800,
            color: VipColors.danger,
          ),
        ),
      ),
    ),
  );
}

/// The settings of the phone alone, for a companion, who has no account page.
class PhoneSettings extends StatelessWidget {
  const PhoneSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return VipCard(
      radius: 20,
      child: Column(
        children: [
          _MenuRow(
            icon: 'b_info',
            label: l.langToggle,
            first: true,
            onTap: AppLocale.toggle,
          ),
          _MenuRow(
            icon: 'sun',
            label: l.accountMenuLightMode,
            onTap: AppTheme.toggle,
            isOn: AppTheme.isLight,
          ),
          const _BiometricRow(),
          _MenuRow(
            icon: 'b_star',
            label: l.accountMenuGlassMode,
            last: true,
            onTap: AppGlass.toggle,
            isOn: AppGlass.enabled,
          ),
        ],
      ),
    );
  }
}

/// 120 avatar with the guest initial. A thin gold arc slowly circles it.
class _Avatar extends StatefulWidget {
  const _Avatar();

  @override
  State<_Avatar> createState() => _AvatarState();
}

class _AvatarState extends State<_Avatar> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 120,
            height: 120,
            alignment: Alignment.center,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: VipColors.surfaceHighlight,
              shape: BoxShape.circle,
              border: Border.all(color: VipColors.goldA(0.55), width: 1.5),
            ),
            child: GuestPhoto(
              fallback: Text(
                Persona.initial,
                style: display(size: 52, color: VipColors.goldText),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => Transform.rotate(
                  angle: _c.value * math.pi * 2,
                  child: CustomPaint(painter: _ArcPainter()),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(0.75);
    canvas.drawArc(
      rect,
      0,
      math.pi * 0.6,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          endAngle: math.pi * 0.6,
          colors: [VipColors.goldA(0), VipColors.goldAccent],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) => false;
}

/// Stats card (Figma 358×76): three equal columns split by 44-tall rules.
/// Numbers count up on entry.
class _Stats extends StatelessWidget {
  const _Stats();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (2, l10n.accountStatDays(2)),
      (8, l10n.accountStatEvents(8)),
      (1, l10n.accountStatSpeeches(1)),
    ];
    return SizedBox(
      height: 76,
      child: VipCard(
        radius: 20,
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0)
                SizedBox(
                  width: 1,
                  height: 44,
                  child: ColoredBox(color: VipColors.borderDefault),
                ),
              Expanded(
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 9,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: items[i].$1.toDouble()),
                        duration: Duration(milliseconds: 700 + i * 250),
                        curve: Curves.easeOutCubic,
                        builder: (context, v, _) => Text(
                          localDigits(v.round()),
                          textAlign: TextAlign.center,
                          style: display(
                            size: 28,
                            color: VipColors.goldText,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 47,
                      child: Text(
                        items[i].$2,
                        textAlign: TextAlign.center,
                        style: body(size: 11, color: VipColors.textTertiary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Turns fingerprint sign-in on or off. Hidden on phones without one.
class _BiometricRow extends StatefulWidget {
  const _BiometricRow();

  @override
  State<_BiometricRow> createState() => _BiometricRowState();
}

class _BiometricRowState extends State<_BiometricRow> {
  BiometricKind _kind = BiometricKind.none;
  bool _on = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    BiometricLogin.enabled.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    BiometricLogin.enabled.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final kind = await BiometricLogin.kind();
    final on = await BiometricLogin.isEnabled();
    if (!mounted) return;
    setState(() {
      _kind = kind;
      _on = on;
    });
  }

  Future<void> _toggle() async {
    if (_busy) return;
    _busy = true;
    final l = context.l10n;
    final method = _kind.label(l);
    final String? message;
    if (_on) {
      await BiometricLogin.disable();
      message = l.bioDisabled(method);
    } else {
      final result = await BiometricLogin.enable(l);
      message = result == BiometricResult.ok
          ? l.bioEnabled(method)
          : result.message(l);
    }
    _busy = false;
    if (mounted && message != null) showVipToast(context, message);
  }

  @override
  Widget build(BuildContext context) {
    if (_kind == BiometricKind.none) return const SizedBox.shrink();
    final l = context.l10n;
    return _MenuRow(
      icon: _kind.icon,
      label: l.bioLogin(_kind.label(l)),
      onTap: _toggle,
      isOn: _on,
    );
  }
}

/// The switch at the end of a menu row; the whole row is the button.
class _Switch extends StatelessWidget {
  const _Switch({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: 40,
      height: 24,
      padding: const EdgeInsets.all(3),
      alignment: on
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
        color: on ? VipColors.action : VipColors.borderStrong,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: on ? VipColors.onAction : VipColors.surfaceCard,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Menu row (Figma 52 tall). The first and last rows lose 1 px to the card
/// border, so content there sits 1 higher, matching the Figma −1 offset.
class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    this.first = false,
    this.last = false,
    this.onTap,
    this.isOn,
  });

  final String icon;
  final String label;
  final bool first;
  final bool last;
  final VoidCallback? onTap;

  /// Shows a switch in this state in place of the chevron.
  final bool? isOn;

  @override
  Widget build(BuildContext context) {
    final o = first ? -1.0 : 0.0;
    return Semantics(
      button: true,
      toggled: isOn,
      child: PressScale(
        onTap: onTap,
        scale: 0.98,
        child: SizedBox(
          height: first || last ? 51 : 52,
          child: Stack(
            children: [
              if (!first)
                Positioned(
                  left: 15,
                  right: 15,
                  top: 0,
                  child: SizedBox(
                    height: 1,
                    child: ColoredBox(color: VipColors.borderSubtle),
                  ),
                ),
              PositionedDirectional(
                start: 15,
                top: 10 + o,
                child: Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: VipColors.goldFill(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: VipIcon(icon, size: 18),
                ),
              ),
              PositionedDirectional(
                start: 59,
                top: 16 + o,
                child: Text(
                  label,
                  style: body(size: 14, weight: FontWeight.w700),
                ),
              ),
              PositionedDirectional(
                end: 15,
                top: (isOn == null ? 16 : 14) + o,
                child: isOn == null
                    ? const VipIcon('b_chev', size: 20)
                    : _Switch(on: isOn!),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
