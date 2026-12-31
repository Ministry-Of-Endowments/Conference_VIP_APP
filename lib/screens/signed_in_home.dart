import 'package:flutter/widgets.dart';

import '../api/session.dart';
import 'companion_screen.dart';
import 'shell.dart';

/// The first screen of whoever is signed in: the whole app for a guest, and
/// a companion's own trip for a companion.
Widget signedInHome() =>
    Session.isCompanion ? const CompanionScreen.mine() : const VipShell();
