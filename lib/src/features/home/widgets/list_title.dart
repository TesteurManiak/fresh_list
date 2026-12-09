import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fresh_list/src/core/constants/consts.dart';
import 'package:fresh_list/src/core/extensions/build_context_extensions.dart';
import 'package:fresh_list/src/core/mixins/hook.dart';
import 'package:fresh_list/src/core/utils/haptics_helper.dart';
import 'package:fresh_list/src/features/home/notifiers/shopping_list_notifier.dart';
import 'package:fresh_list/src/features/home/notifiers/shopping_lists_notifier.dart';
import 'package:fresh_list/src/features/home/widgets/edit_list_bottom_sheet.dart';
import 'package:fresh_list/src/features/home/widgets/list_switcher_sheet.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';

class ListTitle extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ListTitle> createState() => _ListTitleState();
}

class _ListTitleState extends ConsumerState<ListTitle> with HookMixin {
  late final editionNotifier = useValue(false);
  late final isSheetOpenNotifier = useValue(false);
  late final controller = useTextEditingController();
  late final focusNode = useFocusNode();

  @override
  void initState() {
    super.initState();
    focusNode.addListener(() {
      if (!focusNode.hasFocus) {
        editionNotifier.value = false;
      }
    });
  }

  Future<void> _openSwitcher() async {
    unawaited(HapticsHelper.selection());
    isSheetOpenNotifier.value = true;
    final sub = ref.listenManual(shoppingListsNotifierProvider, (_, _) {});
    try {
      final shouldCreateList = await const ListSwitcherSheet().show(context);
      if (mounted) isSheetOpenNotifier.value = false;
      if (shouldCreateList != true || !mounted) return;

      final name = await const EditListBottomSheet().show(context);
      if (name == null || !mounted) return;

      await ref.read(shoppingListsNotifierProvider.notifier).createList(name);
    } finally {
      if (mounted) isSheetOpenNotifier.value = false;
      sub.close();
    }
  }

  void _startInlineRename(String currentTitle) {
    unawaited(HapticsHelper.light());
    controller.text = currentTitle;
    editionNotifier.value = true;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final cs = ColorScheme.of(context);
    final strings = context.strings;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final textStyle = GoogleFonts.unbounded(
      textStyle: textTheme.titleLarge,
      fontWeight: .w600,
      letterSpacing: -.3,
    );
    final title =
        ref.watch(shoppingListNotifierProvider).value?.name ??
        AppConstants.appName;

    return ValueListenableBuilder(
      valueListenable: editionNotifier,
      builder: (context, isEditing, child) {
        if (isEditing) {
          return TextField(
            key: const Key('list_title_inline_field'),
            controller: controller,
            focusNode: focusNode,
            autofocus: true,
            decoration: const InputDecoration(border: .none),
            onSubmitted: (value) {
              editionNotifier.value = false;
              ref.read(shoppingListNotifierProvider.notifier).rename(value);
            },
            style: textStyle,
          );
        }
        return child!;
      },
      child: Semantics(
        button: true,
        label: '$title, ${strings.switch_list_tooltip}',
        child: Tooltip(
          message: strings.switch_list_tooltip,
          child: Material(
            type: .transparency,
            child: InkWell(
              key: const Key('list_switcher_trigger'),
              borderRadius: .circular(24),
              onTap: _openSwitcher,
              onLongPress: () => _startInlineRename(title),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const .symmetric(horizontal: 6, vertical: 4),
                  child: Row(
                    mainAxisSize: .min,
                    spacing: 4,
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: textStyle,
                          maxLines: 1,
                          overflow: .ellipsis,
                        ),
                      ),
                      ValueListenableBuilder(
                        valueListenable: isSheetOpenNotifier,
                        builder: (context, isOpen, child) {
                          final target = isOpen ? 1.0 : 0.0;
                          if (disableAnimations) {
                            return Transform.rotate(
                              angle: target * math.pi,
                              child: child,
                            );
                          }
                          return SingleMotionBuilder(
                            motion: const MaterialSpringMotion
                                .expressiveSpatialFast(),
                            value: target,
                            builder: (_, value, child) => Transform.rotate(
                              angle: value * math.pi,
                              child: child,
                            ),
                            child: child,
                          );
                        },
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
