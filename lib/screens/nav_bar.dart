import 'package:flutter/material.dart';

import '../api/support_requests.dart';
import '../app/glass.dart';
import '../app/locale.dart';
import '../app/theme.dart';
import '../app/widgets.dart';

/// The bottom bar of the guest's shell and of a companion's.
class VipNavBar extends StatelessWidget {
  const VipNavBar({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
  });

  final List<(String, String)> items;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    // Figma: items start 12 from the top, 23 in from the start edge, 52 wide,
    // spread evenly.
    const padding = EdgeInsets.only(left: 25, right: 23, top: 12);
    const radius = 34.0;
    final row = _items(context);
    if (!AppGlass.enabled) {
      return Container(
        height: 70,
        padding: padding,
        decoration: BoxDecoration(
          color: VipColors.surfaceCard,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: VipColors.borderDefault),
        ),
        child: row,
      );
    }
    // Glass mode: Apple's Liquid Glass on iPhone, Flutter glass elsewhere.
    if (AppGlass.nativeGlass) {
      return SizedBox(
        height: 70,
        child: Stack(
          children: [
            const Positioned.fill(child: NativeLiquidGlass(radius: radius)),
            Padding(padding: padding, child: row),
          ],
        ),
      );
    }
    return SizedBox(
      height: 70,
      child: GlassSurface(
        borderRadius: BorderRadius.circular(radius),
        padding: padding,
        child: row,
      ),
    );
  }

  Widget _items(BuildContext context) {
    return Row(
      // A few tabs would sit far apart at the two ends.
      mainAxisAlignment: items.length < 5
          ? MainAxisAlignment.spaceEvenly
          : MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < items.length; i++)
          SizedBox(
            width: 52,
            child: PressScale(
              onTap: () => onSelect(i),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    width: 52,
                    height: 28,
                    decoration: BoxDecoration(
                      color: selected == i
                          ? VipColors.goldFill(0.16)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: _UnreadBadge(
                      show: items[i].$1 == 'nav_support',
                      child: VipIcon(
                        items[i].$1,
                        size: 20,
                        color: selected == i
                            ? VipColors.goldAccent
                            : VipColors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 250),
                    style: body(
                      size: 11,
                      weight: selected == i ? FontWeight.w800 : FontWeight.w700,
                      color: selected == i
                          ? VipColors.goldAccent
                          : VipColors.textMuted,
                    ),
                    child: Text(
                      items[i].$2,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// The number of unread support notifications on the tab's icon.
class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.show, required this.child});

  final bool show;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!show) return child;
    return ValueListenableBuilder<Map<int, List<int>>>(
      valueListenable: SupportService.unread,
      builder: (context, unread, _) {
        final count = unread.values.fold(0, (sum, ids) => sum + ids.length);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            child,
            if (count > 0)
              PositionedDirectional(
                end: -9,
                top: -7,
                child: Container(
                  key: const ValueKey('support-unread'),
                  constraints: const BoxConstraints(minWidth: 16),
                  height: 16,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: VipColors.orange,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    localDigits(count > 99 ? '99+' : count),
                    style: body(
                      size: 9,
                      weight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
