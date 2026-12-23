import 'package:flutter/material.dart';

import 'theme.dart';
import 'widgets.dart';

/// Figma "Chat composer" (23:764): 76 tall, attach 12 from the start edge,
/// 46-tall field, 44 gold send button 12 from the end edge.
class ChatComposer extends StatelessWidget {
  const ChatComposer({
    super.key,
    required this.hint,
    required this.controller,
    required this.focus,
    required this.active,
    required this.onChanged,
    required this.onSend,
    required this.onAttach,
  });

  final String hint;
  final TextEditingController controller;
  final FocusNode focus;
  final bool active;
  final ValueChanged<String> onChanged;
  final VoidCallback onSend;
  final VoidCallback onAttach;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: VipColors.surfaceCard,
        border: Border(top: BorderSide(color: VipColors.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 75,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 17),
                child: PressScale(
                  onTap: onAttach,
                  child: const SizedBox(
                    width: 36,
                    height: 36,
                    child: Center(child: VipIcon('c_clip', size: 20)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(top: 12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 46,
                    padding: const EdgeInsetsDirectional.only(
                      start: 15,
                      end: 15,
                    ),
                    decoration: BoxDecoration(
                      color: VipColors.fieldBg,
                      borderRadius: BorderRadius.circular(23),
                      border: Border.all(
                        color: active
                            ? VipColors.goldA(0.45)
                            : VipColors.borderDefault,
                      ),
                    ),
                    alignment: AlignmentDirectional.centerStart,
                    child: TextField(
                      controller: controller,
                      focusNode: focus,
                      onChanged: onChanged,
                      onSubmitted: (_) => onSend(),
                      textInputAction: TextInputAction.send,
                      cursorColor: VipColors.gold,
                      style: body(size: 13),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: hint,
                        hintStyle: body(size: 13, color: VipColors.textMuted),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 13),
                child: PressScale(
                  onTap: onSend,
                  scale: 0.9,
                  child: AnimatedScale(
                    scale: active ? 1.06 : 1,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutBack,
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: VipColors.action,
                        shape: BoxShape.circle,
                        boxShadow: [
                          if (active)
                            BoxShadow(
                              color: VipColors.goldA(0.35),
                              blurRadius: 14,
                            ),
                        ],
                      ),
                      child: const VipIcon('send', size: 20),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
  }
}
