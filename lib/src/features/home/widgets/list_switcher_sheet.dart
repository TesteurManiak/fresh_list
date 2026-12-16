import 'package:expressive_loading_indicator/expressive_loading_indicator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fresh_list/src/core/extensions/build_context_extensions.dart';
import 'package:fresh_list/src/core/mixins/showable.dart';
import 'package:fresh_list/src/core/utils/haptics_helper.dart';
import 'package:fresh_list/src/core/widgets/app_sheet.dart';
import 'package:fresh_list/src/core/widgets/sheet_tile.dart';
import 'package:fresh_list/src/core/widgets/swipe_to_delete.dart';
import 'package:fresh_list/src/features/home/notifiers/active_list_id_notifier.dart';
import 'package:fresh_list/src/features/home/notifiers/shopping_lists_notifier.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart' hide LoadingIndicator;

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

                    return SwipeToDelete(
                      dismissKey: Key('ListSwitcherTile-${summary.list.id}'),
                      enabled: lists.length > 1,
                      onDismissed: () {
                        HapticsHelper.medium();
                        ref
                            .read(shoppingListsNotifierProvider.notifier)
                            .deleteList(summary.list.id);
                      },
                      child: SheetTile(
                        title: summary.list.name,
                        subtitle: strings.nearby_item_count(summary.itemCount),
                        selected: isSelected,
                        borderRadius: SheetTile.radiusFor(
                          index,
                          lists.length,
                          isSelected,
                        ),
                        onTap: () {
                          HapticsHelper.selection();
                          ref
                              .read(activeListIdNotifierProvider.notifier)
                              .select(summary.list.id);
                          Navigator.pop(context);
                        },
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
            onPressed: () {
              HapticsHelper.light();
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
