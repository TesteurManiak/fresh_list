import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fresh_list/src/core/sharing/shared_text_receiver.dart';
import 'package:fresh_list/src/features/home/widgets/import_list_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Listens to [sharedTextProvider] above all routes and opens
/// [ImportListBottomSheet] on top of the active screen.
class SharedTextListener extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<SharedTextListener> createState() => _SharedTextListenerState();
}

class _SharedTextListenerState extends ConsumerState<SharedTextListener> {
  bool _isImportingSharedText = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _drainSharedText();
    });
  }

  Future<void> _drainSharedText() async {
    if (_isImportingSharedText || !mounted) return;
    _isImportingSharedText = true;

    try {
      while (mounted) {
        final text = ref.read(sharedTextProvider);
        if (text == null) break;
        ref.read(sharedTextProvider.notifier).clear();
        await ImportListBottomSheet.showAndImport(context, initialText: text);
      }
    } finally {
      _isImportingSharedText = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(sharedTextProvider, (_, next) {
      if (next != null) {
        _drainSharedText();
      }
    });

    return widget.child;
  }
}
