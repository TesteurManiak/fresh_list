import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class SheetTile extends StatelessWidget {
  const new({
    required this.title,
    this.subtitle,
    this.leading,
    this.selected = false,
    this.borderRadius = .zero,
    this.onTap,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool selected;
  final BorderRadius borderRadius;
  final VoidCallback? onTap;

  static const gap = 4.0;
  static const outer = Radius.circular(20);
  static const inner = Radius.circular(6);

  // M3 Expressive outer vs. inner radii + pill morph on selection
  static BorderRadius radiusFor(int index, int length, bool selected) {
    return selected
        ? .circular(28)
        : .vertical(
            top: index == 0 ? outer : inner,
            bottom: index == length - 1 ? outer : inner,
          );
  }

  @override
  Widget build(BuildContext context) {
    final cs = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final fgColor = selected ? cs.onSecondaryContainer : cs.onSurface;
    final subtitleColor = selected
        ? cs.onSecondaryContainer.withValues(alpha: 0.8)
        : cs.onSurfaceVariant;

    final titleWidget = Text(
      title,
      style: GoogleFonts.googleSans(
        textStyle: textTheme.titleMedium,
        fontWeight: selected ? .w700 : .w500,
        color: fgColor,
      ),
      maxLines: 1,
      overflow: .ellipsis,
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: ShapeDecoration(
        color: selected ? cs.secondaryContainer : cs.surfaceContainerHighest,
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
      ),
      clipBehavior: .antiAlias,
      child: Material(
        type: .transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Padding(
            padding: .symmetric(
              horizontal: 20,
              vertical: subtitle != null ? 12 : 16,
            ),
            child: Row(
              spacing: 12,
              children: [
                ?leading,
                Expanded(
                  child: switch (subtitle) {
                    final s? => Column(
                      crossAxisAlignment: .start,
                      mainAxisSize: .min,
                      spacing: 2,
                      children: [
                        titleWidget,
                        Text(
                          s,
                          style: textTheme.bodySmall?.copyWith(
                            color: subtitleColor,
                            fontFeatures: const [.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    null => titleWidget,
                  },
                ),
                if (selected)
                  Icon(
                    Icons.check_circle_rounded,
                    color: cs.onSecondaryContainer,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
