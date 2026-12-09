import 'dart:async';

import 'package:expressive_loading_indicator/expressive_loading_indicator.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fresh_list/src/core/extensions/build_context_extensions.dart';
import 'package:fresh_list/src/core/mixins/showable.dart';
import 'package:fresh_list/src/core/models/grocery_list.dart';
import 'package:fresh_list/src/core/utils/haptics_helper.dart';
import 'package:fresh_list/src/core/widgets/app_sheet.dart';
import 'package:fresh_list/src/core/widgets/sheet_tile.dart';
import 'package:fresh_list/src/core/widgets/swipe_to_delete_background.dart';
import 'package:fresh_list/src/features/home/notifiers/active_list_id_notifier.dart';
import 'package:fresh_list/src/features/home/notifiers/shopping_lists_notifier.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class ListSwitcherSheet extends ConsumerWidget
    with ShowableBottomSheetMixin<bool> {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.strings;
    final textTheme = TextTheme.of(context);
    final cs = ColorScheme.of(context);
    final listsValue = ref.watch(shoppingListsNotifierProvider);
    final activeId = ref.watch(activeListIdNotifierProvider);

    return AppSheet(
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        spacing: 16,
        children: [
          Text(
            strings.lists_title,
            style: GoogleFonts.unbounded(
              textStyle: textTheme.headlineSmall,
              color: cs.onSurface,
              fontWeight: .w600,
              letterSpacing: -.4,
            ),
            textAlign: .center,
          ),
          Flexible(
            child: listsValue.when(
              skipLoadingOnReload: true,
              data: (lists) {
                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: lists.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: SheetTile.gap),
                  itemBuilder: (context, index) {
                    final summary = lists[index];
                    final isSelected = summary.list.id == activeId;

                    return _ListSwitcherTile(
                      summary: summary,
                      selected: isSelected,
                      canDelete: lists.length > 1,
                      borderRadius: SheetTile.radiusFor(
                        index,
                        lists.length,
                        isSelected,
                      ),
                    );
                  },
                );
              },
              error: (_, _) => Padding(
                padding: const .symmetric(vertical: 24),
                child: Text(strings.generic_error, textAlign: .center),
              ),
              loading: () => Padding(
                padding: const .symmetric(vertical: 24),
                child: Center(child: LoadingIndicator()),
              ),
            ),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              shape: const StadiumBorder(),
              textStyle: textTheme.titleMedium?.copyWith(fontWeight: .w600),
            ),
            onPressed: () {
              unawaited(HapticsHelper.light());
              Navigator.pop(context, true);
            },
            icon: const Icon(Icons.add_rounded),
            label: Text(strings.new_list),
          ),
        ],
      ),
    );
  }
}

class _ListSwitcherTile extends ConsumerStatefulWidget {
  const new({
    required this.summary,
    required this.selected,
    required this.canDelete,
    required this.borderRadius,
  });

  final GroceryListSummary summary;
  final bool selected;
  final bool canDelete;
  final BorderRadius borderRadius;

  @override
  ConsumerState<_ListSwitcherTile> createState() => _ListSwitcherTileState();
}

class _ListSwitcherTileState extends ConsumerState<_ListSwitcherTile> {
  static const _dismissThreshold = 0.4;

  double dragProgress = 0;
  bool hasTriggeredHaptic = false;

  @override
  Widget build(BuildContext context) {
    final cs = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final strings = context.strings;
    final summary = widget.summary;
    final selected = widget.selected;
    final borderRadius = widget.borderRadius;
    final isThresholdReached = dragProgress >= _dismissThreshold;

    final fgColor = selected ? cs.onSecondaryContainer : cs.onSurface;
    final subtitleColor = selected
        ? cs.onSecondaryContainer.withValues(alpha: 0.8)
        : cs.onSurfaceVariant;

    final tile = AnimatedContainer(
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
          borderRadius: borderRadius,
          onTap: () {
            unawaited(HapticsHelper.selection());
            unawaited(
              ref
                  .read(activeListIdNotifierProvider.notifier)
                  .select(summary.list.id),
            );
            Navigator.pop(context);
          },
          child: Padding(
            padding: const .symmetric(horizontal: 20, vertical: 12),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    mainAxisSize: .min,
                    spacing: 2,
                    children: [
                      Text(
                        summary.list.name,
                        style: GoogleFonts.googleSans(
                          textStyle: textTheme.titleMedium,
                          fontWeight: selected ? .w700 : .w500,
                          color: fgColor,
                        ),
                        maxLines: 1,
                        overflow: .ellipsis,
                      ),
                      Text(
                        strings.nearby_item_count(summary.itemCount),
                        style: textTheme.bodySmall?.copyWith(
                          color: subtitleColor,
                          fontFeatures: const [.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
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

    if (!widget.canDelete) return tile;

    return Dismissible(
      key: Key('ListSwitcherTile-${summary.list.id}'),
      direction: .endToStart,
      dismissThresholds: const {.endToStart: _dismissThreshold},
      onUpdate: (details) {
        setState(() => dragProgress = details.progress);

        if (details.progress >= _dismissThreshold && !hasTriggeredHaptic) {
          HapticFeedback.lightImpact();
          hasTriggeredHaptic = true;
        } else if (details.progress < _dismissThreshold &&
            hasTriggeredHaptic) {
          hasTriggeredHaptic = false;
        }
      },
      onDismissed: (_) {
        unawaited(HapticsHelper.medium());
        unawaited(
          ref
              .read(shoppingListsNotifierProvider.notifier)
              .deleteList(summary.list.id),
        );
      },
      background: SwipeToDeleteBackground(
        isThresholdReached: isThresholdReached,
        dragProgress: dragProgress,
      ),
      child: tile,
    );
  }
}
