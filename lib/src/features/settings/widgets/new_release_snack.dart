import 'package:fresh_list/src/core/extensions/build_context_extensions.dart';
import 'package:fresh_list/src/core/widgets/app_snack.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher_string.dart';

class const NewReleaseSnack({required final String releaseUrl})
    extends AppSnack {
  @override
  SnackBarBuilder build(BuildContext context) {
    final strings = context.strings;
    return SnackBarBuilder()
      ..text = strings.new_release_available
      ..icon = Icons.new_releases
      ..actionLabel = strings.update
      ..action = () => launchUrlString(releaseUrl, mode: .externalApplication);
  }
}
