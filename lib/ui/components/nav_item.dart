import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// Sidebar/rail nav item with a morphing icon + sliding gold indicator that
/// reacts on hover and selection.
class NavItem extends StatefulWidget {
  final IconData icon;
  final IconData iconActive;
  final String label;
  final bool selected;
  final bool railOnly; // icon only (tablet rail)
  final VoidCallback onTap;
  const NavItem({
    super.key,
    required this.icon,
    required this.iconActive,
    required this.label,
    required this.selected,
    required this.onTap,
    this.railOnly = false,
  });

  @override
  State<NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<NavItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.selected;
    final lit = active || _hover;
    final color = active ? PP.goldBright : (lit ? PP.ink : PP.muted);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(vertical: 2),
          padding: EdgeInsets.symmetric(horizontal: widget.railOnly ? 0 : 12, vertical: 10),
          decoration: BoxDecoration(
            color: active
                ? PP.gold.withValues(alpha: .12)
                : (_hover ? PP.gold.withValues(alpha: .05) : Colors.transparent),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: active ? PP.hairlineStrong : Colors.transparent),
          ),
          child: Row(
            mainAxisAlignment:
                widget.railOnly ? MainAxisAlignment.center : MainAxisAlignment.start,
            children: [
              // sliding indicator
              AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                width: active ? 3 : 0,
                height: 16,
                margin: EdgeInsets.only(right: active && !widget.railOnly ? 9 : 0),
                decoration: BoxDecoration(
                  color: PP.goldBright,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              AnimatedScale(
                scale: lit ? 1.08 : 1.0,
                duration: const Duration(milliseconds: 220),
                child: Icon(active ? widget.iconActive : widget.icon, size: 18, color: color),
              ),
              if (!widget.railOnly) ...[
                const SizedBox(width: 11),
                Expanded(
                  child: Text(widget.label.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: T.caps(11.5, c: color, w: active ? 600 : 500, spacing: 0.14)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
