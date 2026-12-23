import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/api_client.dart';
import '../api/api_config.dart';
import '../api/biometric_login.dart';
import '../app/glass.dart';
import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';
import 'contact_us_screen.dart';
import 'shell.dart';

/// Figma "01 · تسجيل الدخول" and its error state "26 · تسجيل الدخول (خطأ)".
///
/// Signs in against the conference API with a username (or email) and a
/// password, then loads the guest's profile. The Figma design asks for a
/// 6-digit code; the API has no code sign-in yet, so the second field is a
/// password.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.askBiometric = false, this.notice});

  /// Asks for the fingerprint at once, if it is on. Used when the app opens,
  /// not after a sign-out.
  final bool askBiometric;

  /// Shown under the form when the screen opens, for example after the
  /// server ended the session.
  final String? notice;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _user = TextEditingController();
  final _code = TextEditingController();
  final _codeFocus = FocusNode();
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  bool _hidden = true;
  bool _busy = false;
  String? _error;

  /// The username is what is missing, so its field turns red.
  bool _userMissing = false;
  Locale? _locale;

  /// Set when the guest can sign in with the fingerprint.
  BiometricKind _biometric = BiometricKind.none;

  @override
  void initState() {
    super.initState();
    _error = widget.notice;
    _loadBiometric();
  }

  Future<void> _loadBiometric() async {
    if (!await BiometricLogin.canSignIn()) return;
    final kind = await BiometricLogin.kind();
    if (!mounted) return;
    setState(() => _biometric = kind);
    if (widget.askBiometric) _submitBiometric();
  }

  @override
  void dispose() {
    _user.dispose();
    _code.dispose();
    _codeFocus.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    // A message in the previous language goes away with it.
    if (_locale != null && _locale != locale) _error = null;
    _locale = locale;
  }

  void _clearError(String _) {
    if (_error != null) setState(() => _error = null);
  }

  void _fail(String message, {bool userMissing = false}) {
    setState(() {
      _error = message;
      _userMissing = userMissing;
    });
    _shake.forward(from: 0);
    HapticFeedback.mediumImpact();
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    final login = _user.text.trim();
    if (login.isEmpty) {
      _fail(context.l10n.loginErrUsername, userMissing: true);
      return;
    }
    if (_code.text.isEmpty) {
      _fail(context.l10n.loginErrPassword);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ApiClient.signIn(login, _code.text);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      // Keep the password, so a typo can be fixed without typing it all again.
      _fail(e.message);
      return;
    } catch (_) {
      // An answer the app cannot read: say so instead of checking for ever.
      if (!mounted) return;
      setState(() => _busy = false);
      _fail(context.l10n.loginErrUnexpected);
      return;
    }
    await BiometricLogin.onPasswordSignIn();
    if (!mounted) return;
    _enter();
  }

  Future<void> _submitBiometric() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    final l = context.l10n;
    try {
      final result = await BiometricLogin.signIn(l);
      if (!mounted) return;
      if (result == BiometricResult.ok) return _enter();
      setState(() => _busy = false);
      final message = result.message(l);
      if (message != null) _fail(message);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        // The stored token has ended: only the password works now.
        if (e.statusCode == 401) _biometric = BiometricKind.none;
      });
      _fail(e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      _fail(l.loginErrUnexpected);
    }
  }

  void _enter() {
    setState(() => _busy = false);
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) => const VipShell(),
        transitionsBuilder: (_, a, _, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  /// Height of the brand area with the keyboard closed. The full brand keeps
  /// this size while it fades, so it does not shrink frame by frame as the
  /// keyboard slides up; the sheet simply covers it.
  double? _brandHeight;

  /// Set when the guest taps outside the fields, so the full brand starts to
  /// come back as the keyboard starts to close, not once it is gone.
  bool _dismissing = false;

  @override
  Widget build(BuildContext context) {
    // Read above the Scaffold, which hides the keyboard height from its body.
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    if (inset == 0) _dismissing = false;
    final keyboardOpen = inset > 0 && !_dismissing;
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          if (inset > 0) setState(() => _dismissing = true);
          FocusScope.of(context).unfocus();
        },
        child: Column(
          children: [
            // Brand block: Figma y 0–410, scaled down on short screens. While
            // the keyboard is open only the two logos stay, at a readable size.
            Expanded(
              child: SafeArea(
                bottom: false,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (inset == 0) _brandHeight = constraints.maxHeight;
                    return TweenAnimationBuilder<double>(
                      tween: Tween(end: keyboardOpen ? 1 : 0),
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeInOutCubic,
                      builder: (context, t, _) => _brandArea(constraints, t),
                    );
                  },
                ),
              ),
            ),
            FadeSlideIn(
              delay: const Duration(milliseconds: 350),
              offset: const Offset(0, 0.15),
              // Its own layer: only moves while the keyboard opens.
              child: RepaintBoundary(child: _sheet(context)),
            ),
          ],
        ),
      ),
    );
  }

  /// The brand block at [t] between keyboard closed (0) and open (1).
  ///
  /// The same two logos glide from their place in the brand down to the
  /// middle of the room left above the sheet, shrinking to fit, while the
  /// rest of the brand fades out in the first part of the move. One element
  /// moving, rather than two copies cross-fading, is what keeps it calm.
  Widget _brandArea(BoxConstraints constraints, double t) {
    final width = constraints.maxWidth;
    final room = constraints.maxHeight;
    // The full brand keeps its keyboard-closed size, so it does not shrink
    // frame by frame as the keyboard slides up; the sheet covers its foot.
    final fullHeight = math.max(_brandHeight ?? room, room);
    final fullScale = math.min(1.0, math.min(width / 390, fullHeight / 410));
    final compactScale = math.max(
      0.0,
      math.min(
        1.0,
        math.min(
          (room - 12) / _BrandLogos.height,
          (width - 32) / _BrandLogos.width,
        ),
      ),
    );
    // Logo row centre: Figma y 106 + 50 in the brand; mid-room when compact.
    final centerY = lerpDouble(
      _BrandLogos.top * fullScale + 50 * fullScale,
      room / 2,
      t,
    )!;
    final scale = lerpDouble(fullScale, compactScale, t)!;
    // The text is gone by 55% of the way in, and back only in the last 55%
    // of the way out, so it never overlaps the logos while they move.
    final textOpacity = 1 - const Interval(0, 0.55).transform(t);

    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        IgnorePointer(
          ignoring: t > 0.5,
          child: Opacity(
            opacity: textOpacity,
            child: Transform.translate(
              offset: Offset(0, -10 * t),
              child: TickerMode(
                // Stops the lattice while it cannot be seen.
                enabled: t < 1,
                child: RepaintBoundary(
                  child: OverflowBox(
                    alignment: Alignment.topCenter,
                    minHeight: fullHeight,
                    maxHeight: fullHeight,
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        width: 390,
                        height: 410,
                        child: _Brand(onLanguage: AppLocale.toggle),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: centerY - _BrandLogos.height / 2,
          height: _BrandLogos.height,
          child: Center(
            child: Transform.scale(
              scale: scale,
              child: const RepaintBoundary(child: _BrandLogos()),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sheet(BuildContext context) {
    // Follows the mode: navy in dark mode, white in light mode (Figma has it
    // dark in both). 390 wide, 28 top radius, gold hairline on top; content
    // 20 from the edges.
    const radius = BorderRadius.vertical(top: Radius.circular(28));
    const padding = EdgeInsetsDirectional.fromSTEB(20, 24, 20, 0);
    final border = Border(top: BorderSide(color: VipColors.goldA(0.35)));
    final content = SafeArea(
      top: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.loginTitle,
            style: body(
              size: 16,
              weight: FontWeight.w800,
              color: AppTheme.palette.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          _Label(context.l10n.loginUsernameLabel),
          const SizedBox(height: 6),
          _Field(
            controller: _user,
            hint: context.l10n.loginUsernameHint,
            error: _error != null && _userMissing,
            onChanged: _clearError,
            keyboardType: TextInputType.emailAddress,
            ltr: true,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => _codeFocus.requestFocus(),
          ),
          const SizedBox(height: 14),
          _Label(context.l10n.loginPasswordLabel),
          const SizedBox(height: 6),
          AnimatedBuilder(
            animation: _shake,
            builder: (context, child) => Transform.translate(
              offset: Offset(
                math.sin(_shake.value * math.pi * 6) * 8 * (1 - _shake.value),
                0,
              ),
              child: child,
            ),
            child: _Field(
              controller: _code,
              focusNode: _codeFocus,
              hint: '••••••••',
              error: _error != null && !_userMissing,
              obscure: _hidden,
              enabled: !_busy,
              keyboardType: TextInputType.visiblePassword,
              ltr: true,
              textInputAction: TextInputAction.done,
              onChanged: _clearError,
              onSubmitted: (_) => _submit(),
              trailing: GestureDetector(
                onTap: () => setState(() => _hidden = !_hidden),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: VipIcon(_hidden ? 'eye' : 'eye_off', size: 20),
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _error == null
                ? const SizedBox(height: 20)
                : Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsetsDirectional.only(top: 1, end: 6),
                          child: VipIcon('alert', size: 14),
                        ),
                        Expanded(
                          child: Text(
                            _error!,
                            style: body(
                              size: 12,
                              color: AppTheme.palette.danger,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GoldButton(
                  label: _busy
                      ? context.l10n.loginChecking
                      : context.l10n.loginButton,
                  onTap: _busy ? null : _submit,
                ),
              ),
              if (_biometric != BiometricKind.none) ...[
                const SizedBox(width: 10),
                Semantics(
                  button: true,
                  label: context.l10n.bioLogin(_biometric.label(context.l10n)),
                  child: PressScale(
                    onTap: _busy ? null : _submitBiometric,
                    child: Container(
                      width: 54,
                      height: 54,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: VipColors.goldFill(0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: VipColors.goldA(0.45)),
                      ),
                      child: VipIcon(_biometric.icon, size: 28),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 22),
          Center(
            child: PressScale(
              onTap: () =>
                  Navigator.of(context).push(vipRoute(const ContactUsScreen())),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${context.l10n.loginNoCredentials} ',
                      style: body(color: AppTheme.palette.textSecondary),
                    ),
                    TextSpan(
                      text: context.l10n.loginContactUs,
                      style: body(
                        weight: FontWeight.w800,
                        color: AppTheme.palette.goldAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
    // Glass only in dark mode; in light mode the sheet is solid white, as
    // there is nothing behind it to show through.
    if (AppGlass.enabled && !AppTheme.isLight) {
      return SizedBox(
        width: double.infinity,
        child: GlassSurface(
          borderRadius: radius,
          tint: AppTheme.palette.surfaceCard,
          dark: true,
          // Only a plain background is behind the sheet, so a blur would not
          // show, and blurring this large moving area each frame makes the
          // keyboard animation stutter on Android.
          blur: 0,
          opacity: 0.75,
          border: border,
          padding: padding,
          child: content,
        ),
      );
    }
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.palette.surfaceCard,
        borderRadius: radius,
        border: border,
        // Lifts the white sheet off the page in light mode.
        boxShadow: [
          if (AppTheme.isLight)
            BoxShadow(
              color: VipColors.shadow,
              blurRadius: 24,
              offset: const Offset(0, -6),
            ),
        ],
      ),
      padding: padding,
      child: content,
    );
  }
}

/// The two logos as one row, as placed in the Figma brand: awqaf 104 and
/// council 112 wide, 100 tall, 20 apart, centred. Drawn apart from [_Brand]
/// so they can move on their own while the keyboard opens.
class _BrandLogos extends StatelessWidget {
  const _BrandLogos();

  static const double width = 236;
  static const double height = 100;

  /// Figma y of the row in the brand.
  static const double top = 106;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: Row(
      children: [
        FadeSlideIn(
          delay: const Duration(milliseconds: 120),
          child: Image.asset(
            'assets/images/logo_awqaf.png',
            width: 104,
            height: 100,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(width: 20),
        FadeSlideIn(
          delay: const Duration(milliseconds: 60),
          // Long-press: set the API server address (for testing).
          child: GestureDetector(
            onLongPress: () => _editServer(context),
            child: Image.asset(
              councilLogo,
              width: 112,
              height: 100,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Round-ended 44-tall button at the top of the brand block: glass in glass
/// mode, a card-coloured pill otherwise.
class _TopButton extends StatelessWidget {
  const _TopButton({required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final content = SizedBox(
      width: width,
      height: 44,
      child: Center(child: child),
    );
    if (AppGlass.enabled) {
      return GlassSurface(
        borderRadius: BorderRadius.circular(22),
        child: content,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: VipColors.surfaceCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: VipColors.borderDefault),
      ),
      child: content,
    );
  }
}

/// Figma y values (frame 390 wide): language pill (20, 16), logos at 106,
/// conference lines 232 / 253, title 281, tagline 330, date chip 374.
class _Brand extends StatelessWidget {
  const _Brand({required this.onLanguage});

  final VoidCallback onLanguage;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const PositionedDirectional(
          end: 35,
          top: 40,
          child: LatticeBackground(size: 320, opacity: 0.6),
        ),
        PositionedDirectional(
          end: 20,
          top: 16,
          child: PressScale(
            onTap: onLanguage,
            child: _TopButton(
              width: 80,
              child: Text(
                context.l10n.langToggle,
                style: body(
                  size: 13,
                  weight: FontWeight.w700,
                  color: VipColors.goldAccent,
                ),
              ),
            ),
          ),
        ),
        // Light / dark mode, beside the language pill. Same switch as in
        // My Account.
        PositionedDirectional(
          end: 108,
          top: 16,
          child: Semantics(
            button: true,
            label: context.l10n.accountMenuLightMode,
            toggled: AppTheme.isLight,
            child: const PressScale(
              onTap: AppTheme.toggle,
              child: _TopButton(width: 44, child: VipIcon('sun', size: 18)),
            ),
          ),
        ),
        // The logos (Figma y 106) are drawn by [_BrandLogos], above this.
        Positioned(
          left: 0,
          right: 0,
          top: 228,
          child: FadeSlideIn(
            delay: const Duration(milliseconds: 180),
            child: Column(
              children: [
                SizedBox(
                  height: 21,
                  child: Text(
                    context.l10n.brandConference,
                    style: body(color: VipColors.textSecondary, height: 1.6),
                  ),
                ),
                SizedBox(
                  height: 21,
                  child: Text(
                    context.l10n.brandCouncil,
                    style: body(color: VipColors.textSecondary, height: 1.6),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 45,
                  child: Text(
                    context.l10n.brandTitle,
                    style: display(size: 36, height: 1.25),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  context.l10n.brandTagline,
                  style: display(
                    size: 18,
                    weight: FontWeight.w600,
                    color: VipColors.goldAccent,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 374,
          child: FadeSlideIn(
            delay: const Duration(milliseconds: 240),
            child: Center(
              child: Container(
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: VipColors.surfaceCard,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    context.l10n.brandDate,
                    style: body(size: 12, color: VipColors.textSecondary),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: body(
        size: 12,
        weight: FontWeight.w700,
        color: AppTheme.palette.textSecondary,
      ),
    );
  }
}

/// Figma input: 52 tall, 14 radius, field background, 1px strong border
/// (1.5px danger border in the error state), text 16 in from the right.
class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.hint,
    this.focusNode,
    this.error = false,
    this.obscure = false,
    this.enabled = true,
    this.ltr = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.trailing,
  });

  final TextEditingController controller;
  final String hint;
  final FocusNode? focusNode;
  final bool error;
  final bool obscure;
  final bool enabled;

  /// Usernames, emails and passwords are typed left to right.
  final bool ltr;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 52,
      padding: const EdgeInsetsDirectional.only(start: 16, end: 12),
      decoration: BoxDecoration(
        color: AppTheme.palette.fieldBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: error
              ? AppTheme.palette.danger
              : AppTheme.palette.borderStrong,
          width: error ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              enabled: enabled,
              obscureText: obscure,
              obscuringCharacter: '•',
              autocorrect: false,
              enableSuggestions: !obscure && !ltr,
              textDirection: ltr ? TextDirection.ltr : null,
              textAlign: TextAlign.start,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              cursorColor: VipColors.gold,
              style: body(size: 15, color: AppTheme.palette.textPrimary),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: body(size: 15, color: AppTheme.palette.textMuted),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Lets a tester point the app at another API server.
Future<void> _editServer(BuildContext context) async {
  HapticFeedback.selectionClick();
  final ctrl = TextEditingController(text: ApiConfig.baseUrl);
  final result = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: VipColors.surfaceCard,
      title: Text(context.l10n.serverTitle, style: display(size: 18)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.serverHint,
            style: body(size: 12, color: VipColors.textMuted),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: ctrl,
            autofocus: true,
            keyboardType: TextInputType.url,
            autocorrect: false,
            textDirection: TextDirection.ltr,
            style: body(size: 14, color: VipColors.textPrimary),
            decoration: const InputDecoration(hintText: 'http://'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(
            context.l10n.cancel,
            style: body(size: 14, color: VipColors.textSecondary),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, ctrl.text),
          child: Text(
            context.l10n.save,
            style: body(size: 14, color: VipColors.goldText),
          ),
        ),
      ],
    ),
  );
  ctrl.dispose();
  if (result == null || !context.mounted) return;
  final ok = await ApiConfig.save(result);
  if (!context.mounted) return;
  showVipToast(
    context,
    ok
        ? context.l10n.serverSaved(ApiConfig.baseUrl)
        : context.l10n.serverInvalid,
    icon: ok ? 'check' : 'alert',
  );
}
