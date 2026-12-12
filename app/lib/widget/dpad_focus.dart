import 'package:flutter/material.dart';

/// Wraps any card, tile, or chip with a clear high-contrast D-Pad / keyboard focus ring
/// and automatic scroll-into-view for Android TV remotes and keyboard navigation.
class DpadFocusable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final BorderRadius borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final bool autofocus;

  const DpadFocusable({
    required this.child,
    this.onTap,
    this.onLongPress,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.backgroundColor,
    this.borderColor,
    this.autofocus = false,
    super.key,
  });

  @override
  State<DpadFocusable> createState() => _DpadFocusableState();
}

class _DpadFocusableState extends State<DpadFocusable> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = _focused
        ? cs.primary.withValues(alpha: 0.10)
        : (widget.backgroundColor ?? Colors.transparent);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 110),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: widget.borderRadius,
        border: Border.all(
          color: _focused ? cs.primary : (widget.borderColor ?? Colors.transparent),
          width: _focused ? 2.2 : 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: widget.borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          autofocus: widget.autofocus,
          borderRadius: widget.borderRadius,
          focusColor: cs.primary.withValues(alpha: 0.12),
          onFocusChange: (focused) {
            if (_focused != focused) {
              setState(() => _focused = focused);
            }
            if (focused && mounted) {
              Scrollable.ensureVisible(
                context,
                alignment: 0.35,
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutCubic,
              );
            }
          },
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          child: widget.child,
        ),
      ),
    );
  }
}
