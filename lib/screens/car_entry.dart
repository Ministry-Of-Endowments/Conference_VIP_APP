import 'package:flutter/widgets.dart';

import '../app/persona.dart';
import 'car_request_screen.dart';
import 'my_car_screen.dart';

/// Where a car shortcut leads: a VIP guest sees the permanent car and
/// driver; a regular foreign guest requests a car (Mini-SRS FR-TRN-10).
Widget carEntryScreen() =>
    Persona.isVip ? const MyCarScreen() : const CarRequestScreen();
