import 'dart:async';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fresh_list/src/core/extensions/build_context_extensions.dart';
import 'package:fresh_list/src/core/mixins/hook.dart';
import 'package:fresh_list/src/core/mixins/showable.dart';
import 'package:fresh_list/src/core/sharing/shared_grocery_list_codec.dart';
import 'package:fresh_list/src/core/sharing/text_grocery_list_parser.dart';
import 'package:fresh_list/src/core/utils/haptics_helper.dart';
import 'package:fresh_list/src/core/widgets/app_sheet.dart';
import 'package:fresh_list/src/core/widgets/app_snack.dart';
import 'package:fresh_list/src/features/home/notifiers/grocery_list_notifier.dart';
import 'package:fresh_list/src/features/home/widgets/items_added_snack.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class ImportListBottomSheet extends StatefulWidget
    with ShowableBottomSheetMixin<List<SharedGrocery>> {
  const new({this.initialText, super.key});

  final String? initialText;

  /// Opens the import sheet and, if confirmed, adds parsed items to the active
  /// grocery list and shows [ItemsAddedSnack].
  static Future<void> showAndImport(
    BuildContext context, {
    String? initialText,
  }) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final items = await ImportListBottomSheet(initialText: initialText)
        .show(context);
    if (items == null || items.isEmpty || !context.mounted) return;

    final sub = container.listen(groceryListNotifierProvider, (_, _) {});
    try {
      await container.read(groceryListNotifierProvider.future);
      final added = await container
          .read(groceryListNotifierProvider.notifier)
          .importGroceries(items.lock);
      if (!context.mounted) return;
      ItemsAddedSnack(added).show(context);
    } finally {
      sub.close();
    }
  }

  @override
  State<ImportListBottomSheet> createState() => _ImportListBottomSheetState();
}

class _ImportListBottomSheetState extends State<ImportListBottomSheet>
    with HookMixin {
  String get initialText => widget.initialText ?? '';

  late final controller = useTextEditingController(text: initialText);
  late final parsedItemsNotifier = useValue<List<SharedGrocery>>(
    TextGroceryListParser.parse(initialText),
  );

  @override
  void initState() {
    super.initState();
    controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    parsedItemsNotifier.value = TextGroceryListParser.parse(controller.text);
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;

    final text = data?.text;
    if (text == null || text.trim().isEmpty) {
      const _ClipboardEmptySnack().show(context);
      return;
    }

    unawaited(HapticsHelper.selection());
    controller.value = TextEditingValue(
      text: text,
      selection: .collapsed(offset: text.length),
    );
  }

  void _submit() {
    final items = parsedItemsNotifier.value;
    if (items.isEmpty) return;
    unawaited(HapticsHelper.light());
    Navigator.pop(context, items);
  }

  @override
  Widget build(BuildContext context) {
    final cs = ColorScheme.of(context);
    final strings = context.strings;
    final textTheme = TextTheme.of(context);

    return AppSheet(
      backgroundColor: cs.surfaceContainerLow,
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        spacing: 12,
        children: [
          Row(
            children: [
              const CloseButton(),
              Expanded(
                child: Text(
                  strings.import_list_title,
                  style: GoogleFonts.unbounded(
                    textStyle: textTheme.titleLarge,
                    fontWeight: .w600,
                    letterSpacing: -.3,
                  ),
                  textAlign: .center,
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          TextField(
            controller: controller,
            autofocus: widget.initialText == null,
            minLines: 4,
            maxLines: 8,
            textCapitalization: .sentences,
            decoration: InputDecoration(
              hintText: strings.import_list_hint,
              filled: true,
              fillColor: cs.surfaceContainerHigh,
              border: OutlineInputBorder(
                borderRadius: .circular(20),
                borderSide: .none,
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: ValueListenableBuilder(
                  valueListenable: parsedItemsNotifier,
                  builder: (context, items, _) {
                    return Text(
                      strings.import_detected_count(items.length),
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    );
                  },
                ),
              ),
              TextButton.icon(
                onPressed: _pasteFromClipboard,
                icon: const Icon(Icons.content_paste_rounded, size: 18),
                label: Text(strings.import_paste_clipboard),
              ),
            ],
          ),
          ValueListenableBuilder(
            valueListenable: parsedItemsNotifier,
            builder: (context, items, _) {
              return FilledButton(
                onPressed: items.isNotEmpty ? _submit : null,
                child: Text(strings.import_action),
              );
            },
          ),
        ],
      ),
    );
  }
}

class const _ClipboardEmptySnack() extends AppSnack {
  @override
  SnackBarBuilder build(BuildContext context) {
    final strings = context.strings;
    return SnackBarBuilder()
      ..text = strings.import_clipboard_empty
      ..icon = Icons.content_paste_off_rounded;
  }
}
