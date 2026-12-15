import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fresh_list/l10n/gen/app_localizations.dart';
import 'package:fresh_list/src/core/constants/consts.dart';
import 'package:fresh_list/src/core/localization/locale_notifier.dart';
import 'package:fresh_list/src/core/theme/always_scrollbar_behavior.dart';
import 'package:fresh_list/src/core/theme/color_preset_notifier.dart';
import 'package:fresh_list/src/core/theme/dynamic_color_notifier.dart';
import 'package:fresh_list/src/core/theme/theme.dart';
import 'package:fresh_list/src/core/theme/theme_notifier.dart';
import 'package:fresh_list/src/router/router.dart';
import 'package:material_ui/material_ui.dart';

final _appThemesProvider = Provider<({ThemeData light, ThemeData dark})>((ref) {
  final preset = ref.watch(colorPresetNotifierProvider);
  final dynamicScheme = preset == .dynamic
      ? ref.watch(dynamicColorNotifierProvider)
      : null;

  final seedColor = preset.color ?? AppTheme.fallbackSeedColor;
  final ColorScheme lightScheme = dynamicScheme != null
      ? dynamicScheme.light
      : .fromSeed(seedColor: seedColor);
  final ColorScheme darkScheme = dynamicScheme != null
      ? dynamicScheme.dark
      : .fromSeed(seedColor: seedColor, brightness: .dark);

  return (
    light: AppTheme.fromColorScheme(lightScheme),
    dark: AppTheme.fromColorScheme(darkScheme),
  );
});

class App extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themes = ref.watch(_appThemesProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: ref.watch(localeNotifierProvider),
      theme: themes.light,
      darkTheme: themes.dark,
      themeMode: ref.watch(themeNotifierProvider),
      scrollBehavior: const AlwaysScrollbarBehavior(),
      routerConfig: ref.watch(routerProvider(kDebugMode)),
      builder: (context, child) {
        final mediaQueryData = MediaQuery.of(context);
        final isDark = Theme.of(context).brightness == .dark;
        final iconBrightness = isDark ? Brightness.light : Brightness.dark;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: iconBrightness,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarIconBrightness: iconBrightness,
            systemNavigationBarContrastEnforced: false,
          ),
          child: MediaQuery(
            data: mediaQueryData.copyWith(
              textScaler: mediaQueryData.textScaler.clamp(maxScaleFactor: 1.1),
            ),
            child: child!,
          ),
        );
      },
    );
  }
}
