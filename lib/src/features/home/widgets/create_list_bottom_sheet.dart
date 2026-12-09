import 'package:fresh_list/src/core/extensions/build_context_extensions.dart';
import 'package:fresh_list/src/core/mixins/hook.dart';
import 'package:fresh_list/src/core/mixins/showable.dart';
import 'package:fresh_list/src/core/widgets/app_sheet.dart';
import 'package:fresh_list/src/core/widgets/expressive_search_field.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class CreateListBottomSheet extends StatefulWidget
    with ShowableBottomSheetMixin<String> {
  const new({super.key});

  @override
  State<CreateListBottomSheet> createState() => _CreateListBottomSheetState();
}

class _CreateListBottomSheetState extends State<CreateListBottomSheet>
    with HookMixin {
  late final controller = useTextEditingController();
  late final canSubmitNotifier = useValue(false);

  @override
  void initState() {
    super.initState();
    controller.addListener(() {
      canSubmitNotifier.value = controller.text.trim().isNotEmpty;
    });
  }

  void _submit() {
    final trimmed = controller.text.trim();
    if (trimmed.isEmpty) return;
    Navigator.pop(context, trimmed);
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
        spacing: 16,
        children: [
          Row(
            children: [
              const CloseButton(),
              Expanded(
                child: Text(
                  strings.new_list,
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
          ExpressiveSearchField(
            autofocus: true,
            hintText: strings.list_name_hint,
            textCapitalization: .sentences,
            controller: controller,
            onSubmitted: (_) => _submit(),
          ),
          ValueListenableBuilder(
            valueListenable: canSubmitNotifier,
            builder: (context, canSubmit, _) {
              return FilledButton(
                onPressed: canSubmit ? _submit : null,
                child: Text(strings.create),
              );
            },
          ),
        ],
      ),
    );
  }
}
