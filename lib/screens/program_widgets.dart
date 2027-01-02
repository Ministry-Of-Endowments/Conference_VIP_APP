import 'package:flutter/material.dart';

import '../api/program.dart';
import '../app/locale.dart';

/// Text as the server has it. It may be Arabic in the English app: it keeps
/// its own direction, on the app's side of the page.
class ServerText extends StatelessWidget {
  const ServerText(this.text, {super.key, required this.style, this.maxLines});

  final String text;
  final TextStyle style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: style,
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    textAlign: AppLocale.isAr ? TextAlign.right : TextAlign.left,
    textDirection: directionOf(text),
  );
}

/// The way [text] reads, whatever the app's language.
TextDirection directionOf(String text) =>
    RegExp('[\u0600-\u06FF]').hasMatch(text)
    ? TextDirection.rtl
    : TextDirection.ltr;

String roleLabel(AppLocalizations l, ProgramRole role) => switch (role) {
  ProgramRole.chair => l.calRoleChair,
  ProgramRole.speaker => l.calRoleSpeaker,
  ProgramRole.researcher => l.calRoleResearcher,
  ProgramRole.participant => l.calRoleParticipant,
};

/// The server's own name stands in for a type the app does not know.
String typeLabel(AppLocalizations l, ProgramEvent e) => switch (e.type) {
  ProgramType.opening => l.calTypeOpening,
  ProgramType.scientific => l.calTypeScientific,
  ProgramType.workshop => l.calTypeWorkshop,
  ProgramType.closing => l.calTypeClosing,
  ProgramType.visit => l.calTypeVisit,
  ProgramType.bookFair => l.calTypeBookFair,
  ProgramType.fieldVisit => l.calTypeFieldVisit,
  ProgramType.entertainment => l.calTypeEntertainment,
  ProgramType.other => e.typeName,
};

/// A node with a soft halo that breathes, for what is running now.
class NowNode extends StatefulWidget {
  const NowNode({super.key, required this.color});

  final Color color;

  @override
  State<NowNode> createState() => _NowNodeState();
}

class _NowNodeState extends State<NowNode> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 12,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          final t = Curves.easeInOut.transform(_c.value);
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Transform.scale(
                scale: 1.3 + 0.6 * t,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color.withValues(alpha: 0.35 * (1 - 0.6 * t)),
                  ),
                  child: const SizedBox.square(dimension: 12),
                ),
              ),
              child!,
            ],
          );
        },
        child: Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: widget.color,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
