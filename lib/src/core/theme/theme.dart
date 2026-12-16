import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

class const AppTheme._() {
  /// Color used as a fallback seed for the theme when no dynamic color is
  /// available and no user-selected color is provided.
  static const fallbackSeedColor = Colors.yellow;

  static const _pageTransitionsTheme = PageTransitionsTheme(
    builders: {
      .android: FadeForwardsPageTransitionsBuilder(),
      .iOS: CupertinoPageTransitionsBuilder(),
    },
  );

  static ThemeData _themeBuilder(ColorScheme cs) {
    final base = ThemeData(colorScheme: cs);

    return base.copyWith(
      typography: Typography.material2025(colorScheme: cs),
      pageTransitionsTheme: _pageTransitionsTheme,
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        variant: .material3Expressive,
      ),
      filledButtonTheme: const FilledButtonThemeData(
        variant: .material3Expressive,
      ),
      outlinedButtonTheme: const OutlinedButtonThemeData(
        variant: .material3Expressive,
      ),
      textSelectionTheme: TextSelectionThemeData(
        selectionColor: base.colorScheme.primary.withValues(alpha: 0.3),
        selectionHandleColor: base.colorScheme.primary,
        cursorColor: base.colorScheme.primary,
      ),
      dialogTheme: base.dialogTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: .circular(28)),
        clipBehavior: .antiAlias,
        backgroundColor: base.colorScheme.surfaceContainerHigh,
        iconColor: base.colorScheme.secondary,
        titleTextStyle: TextStyle(
          fontSize: 24,
          height: 32 / 24,
          fontWeight: .w400,
          color: base.colorScheme.onSurface,
        ),
      ),
      bottomSheetTheme: base.bottomSheetTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: .circular(52)),
        clipBehavior: .antiAlias,
        constraints: const BoxConstraints(maxWidth: 560),
        showDragHandle: false,
        backgroundColor: base.colorScheme.surfaceContainerHigh,
      ),
    );
  }

  static ThemeData fromColorScheme(ColorScheme cs) => _themeBuilder(cs);

  static ThemeData light() =>
      _themeBuilder(ColorScheme.fromSeed(seedColor: fallbackSeedColor));
}
