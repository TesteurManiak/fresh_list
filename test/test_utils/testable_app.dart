import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:fresh_list/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable test shell wrapping [child] in a localized [MaterialApp] and a
/// Riverpod scope (either an existing [container] or [overrides]).
class TestableApp extends StatelessWidget {
  const new({
    required this.child,
    this.container,
    this.overrides = const [],
    this.theme,
    super.key,
  });

  final Widget child;
  final ProviderContainer? container;
  final List<Override> overrides;
  final ThemeData? theme;

  @override
  Widget build(BuildContext context) {
    final app = MaterialApp(
      theme: theme,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );

    if (container case final c?) {
      return UncontrolledProviderScope(container: c, child: app);
    }

    return ProviderScope(overrides: overrides, child: app);
  }
}
