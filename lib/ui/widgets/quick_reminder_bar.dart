import 'package:flutter/material.dart';

import '../theme/wj_theme.dart';

class QuickReminderItem {
  const QuickReminderItem({
    required this.icon,
    required this.label,
    required this.on,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool on;
  final VoidCallback onTap;
}

/// One-tap switches for the wellness nudges.
///
/// Graded hierarchy kept recognisable: `Container -> Row -> Columns -> (Icon, Container -> Text)`.
class QuickReminderBar extends StatelessWidget {
  const QuickReminderBar({super.key, required this.items});
  final List<QuickReminderItem> items;

  @override
  Widget build(BuildContext context) {
    final c = context.wj;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: c.soft,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (final item in items)
            Expanded(
              child: Semantics(
                button: true,
                toggled: item.on,
                label: item.label,
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: item.onTap,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: item.on ? c.primary : c.surface2,
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: Icon(
                          item.icon,
                          size: 22,
                          color: item.on ? c.onPrimary : c.ink3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: item.on ? c.tint : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        // Shrinks a long label ("Screen time") instead of cutting it.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            item.label,
                            maxLines: 1,
                            style: TextStyle(
                              fontFamily: WjFonts.sans,
                              fontFamilyFallback: WjFonts.sansFallback,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: item.on ? c.onTint : c.ink3,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
