import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fresh_list/src/core/constants/consts.dart';
import 'package:fresh_list/src/core/mixins/hook.dart';
import 'package:fresh_list/src/features/home/notifiers/shopping_list_notifier.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class ListTitle extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ListTitle> createState() => _ListTitleState();
}

class _ListTitleState extends ConsumerState<ListTitle> with HookMixin {
  late final editionNotifier = useValue(false);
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

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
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
      child: InkWell(
        onTap: () {
          controller.text = title;
          editionNotifier.value = true;
        },
        child: Text(
          title,
          style: textStyle,
          maxLines: 1,
          overflow: .ellipsis,
        ),
      ),
    );
  }
}
