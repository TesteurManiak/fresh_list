import 'dart:ui';

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_prop_testing/flutter_prop_testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/src/core/extensions/theme_mode_extensions.dart';
import 'package:fresh_list/src/core/models/grocery_list.dart';
import 'package:fresh_list/src/core/shared_prefs/shared_prefs.dart';
import 'package:fresh_list/src/core/theme/color_preset.dart';
import 'package:fresh_list/src/core/theme/color_preset_notifier.dart';
import 'package:fresh_list/src/core/theme/dynamic_color_notifier.dart';
import 'package:fresh_list/src/core/theme/theme_notifier.dart';
import 'package:fresh_list/src/features/home/notifiers/active_list_id_notifier.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

typedef _ThemeModel = ({ThemeMode mode, Brightness brightness});

class _ThemeSut {
  new _(this.container, this.brightness);

  ProviderContainer container;
  Brightness brightness;

  static Future<_ThemeSut> create() async {
    SharedPreferences.setMockInitialValues({});
    late _ThemeSut sut;
    final container = _buildContainer(() => sut.brightness);
    sut = _ThemeSut._(container, Brightness.light);
    container.read(themeNotifierProvider);
    await container.read(themeNotifierProvider.notifier).init();
    return sut;
  }

  static ProviderContainer _buildContainer(
    Brightness Function() readBrightness,
  ) {
    return ProviderContainer(
      overrides: [
        platformBrightnessProvider.overrideWith((_) => readBrightness()),
      ],
    );
  }

  Future<void> reload() async {
    container.dispose();
    container = _buildContainer(() => brightness)..read(themeNotifierProvider);
    await container.read(themeNotifierProvider.notifier).init();
  }

  void dispose() => container.dispose();
}

@immutable
class _SetThemeModeCommand extends PropertyCommand<_ThemeSut, _ThemeModel> {
  const new(this.mode);

  final ThemeMode mode;

  @override
  String get description => 'SetThemeMode(${mode.name})';

  @override
  _ThemeModel updateModel(_ThemeModel model) =>
      (mode: mode, brightness: model.brightness);

  @override
  Future<void> execute(_ThemeSut sut, _ThemeModel updatedModel) async {
    await sut.container.read(themeNotifierProvider.notifier).setThemeMode(mode);
  }

  @override
  bool operator ==(Object other) =>
      other is _SetThemeModeCommand && other.mode == mode;

  @override
  int get hashCode => Object.hash(_SetThemeModeCommand, mode);
}

@immutable
class _ToggleThemeCommand extends PropertyCommand<_ThemeSut, _ThemeModel> {
  const new();

  @override
  String get description => 'ToggleTheme()';

  @override
  _ThemeModel updateModel(_ThemeModel model) {
    final nextMode = model.mode.isPlatformDark(model.brightness)
        ? ThemeMode.light
        : ThemeMode.dark;
    return (mode: nextMode, brightness: model.brightness);
  }

  @override
  Future<void> execute(_ThemeSut sut, _ThemeModel updatedModel) async {
    await sut.container.read(themeNotifierProvider.notifier).toggle();
  }

  @override
  bool operator ==(Object other) => other is _ToggleThemeCommand;

  @override
  int get hashCode => (_ToggleThemeCommand).hashCode;
}

@immutable
class _ChangeBrightnessCommand extends PropertyCommand<_ThemeSut, _ThemeModel> {
  const new(this.brightness);

  final Brightness brightness;

  @override
  String get description => 'ChangeBrightness(${brightness.name})';

  @override
  _ThemeModel updateModel(_ThemeModel model) =>
      (mode: model.mode, brightness: brightness);

  @override
  Future<void> execute(_ThemeSut sut, _ThemeModel updatedModel) async {
    sut.brightness = brightness;
    sut.container.invalidate(platformBrightnessProvider);
  }

  @override
  bool operator ==(Object other) =>
      other is _ChangeBrightnessCommand && other.brightness == brightness;

  @override
  int get hashCode => Object.hash(_ChangeBrightnessCommand, brightness);
}

@immutable
class _ResetThemeCommand extends PropertyCommand<_ThemeSut, _ThemeModel> {
  const new();

  @override
  String get description => 'ResetTheme()';

  @override
  _ThemeModel updateModel(_ThemeModel model) =>
      (mode: ThemeMode.system, brightness: model.brightness);

  @override
  Future<void> execute(_ThemeSut sut, _ThemeModel updatedModel) async {
    await sut.container.read(themeNotifierProvider.notifier).reset();
  }

  @override
  bool operator ==(Object other) => other is _ResetThemeCommand;

  @override
  int get hashCode => (_ResetThemeCommand).hashCode;
}

@immutable
class _ReloadThemeContainerCommand
    extends PropertyCommand<_ThemeSut, _ThemeModel> {
  const new();

  @override
  String get description => 'ReloadThemeContainer()';

  @override
  _ThemeModel updateModel(_ThemeModel model) => model;

  @override
  Future<void> execute(_ThemeSut sut, _ThemeModel updatedModel) async {
    await sut.reload();
  }

  @override
  bool operator ==(Object other) => other is _ReloadThemeContainerCommand;

  @override
  int get hashCode => (_ReloadThemeContainerCommand).hashCode;
}

class _ColorPresetSut {
  new _(this.container);

  ProviderContainer container;

  static Future<_ColorPresetSut> create() async {
    SharedPreferences.setMockInitialValues({});
    final container = _buildContainer()..read(colorPresetNotifierProvider);
    await container.read(colorPresetNotifierProvider.notifier).init();
    return _ColorPresetSut._(container);
  }

  static ProviderContainer _buildContainer() {
    return ProviderContainer(
      overrides: [isDynamicColorSupportedProvider.overrideWithValue(false)],
    );
  }

  Future<void> reload() async {
    container.dispose();
    container = _buildContainer()..read(colorPresetNotifierProvider);
    await container.read(colorPresetNotifierProvider.notifier).init();
  }

  void dispose() => container.dispose();
}

@immutable
class _SetColorPresetCommand
    extends PropertyCommand<_ColorPresetSut, ColorPreset> {
  const new(this.preset);

  final ColorPreset preset;

  @override
  String get description => 'SetPreset(${preset.name})';

  @override
  ColorPreset updateModel(ColorPreset model) => preset;

  @override
  Future<void> execute(_ColorPresetSut sut, ColorPreset updatedModel) async {
    await sut.container
        .read(colorPresetNotifierProvider.notifier)
        .setPreset(preset);
  }

  @override
  bool operator ==(Object other) =>
      other is _SetColorPresetCommand && other.preset == preset;

  @override
  int get hashCode => Object.hash(_SetColorPresetCommand, preset);
}

@immutable
class _ResetColorPresetCommand
    extends PropertyCommand<_ColorPresetSut, ColorPreset> {
  const new();

  @override
  String get description => 'ResetPreset()';

  @override
  ColorPreset updateModel(ColorPreset model) => ColorPreset.fallback;

  @override
  Future<void> execute(_ColorPresetSut sut, ColorPreset updatedModel) async {
    await sut.container.read(colorPresetNotifierProvider.notifier).reset();
  }

  @override
  bool operator ==(Object other) => other is _ResetColorPresetCommand;

  @override
  int get hashCode => (_ResetColorPresetCommand).hashCode;
}

@immutable
class _ReloadColorPresetContainerCommand
    extends PropertyCommand<_ColorPresetSut, ColorPreset> {
  const new();

  @override
  String get description => 'ReloadColorPresetContainer()';

  @override
  ColorPreset updateModel(ColorPreset model) => model;

  @override
  Future<void> execute(_ColorPresetSut sut, ColorPreset updatedModel) async {
    await sut.reload();
  }

  @override
  bool operator ==(Object other) => other is _ReloadColorPresetContainerCommand;

  @override
  int get hashCode => (_ReloadColorPresetContainerCommand).hashCode;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ThemeNotifier', () {
    test('falls back to ThemeMode.system for out-of-bounds indices', () async {
      await forAll(intStrategy(min: -500, max: 500), (rawIndex) async {
        SharedPreferences.setMockInitialValues({
          ThemeNotifier.themeKey.key: rawIndex,
        });

        final container = ProviderContainer();
        try {
          container.read(themeNotifierProvider);
          await container.read(themeNotifierProvider.notifier).init();

          final expected = rawIndex >= 0 && rawIndex < ThemeMode.values.length
              ? ThemeMode.values[rawIndex]
              : ThemeMode.system;
          expect(container.read(themeNotifierProvider), equals(expected));
        } finally {
          container.dispose();
        }
      }, iterations: 80);
    });

    test(
      'persists and restores theme mode across toggle, reset, and reload',
      () async {
        await forAllCommands<_ThemeSut, _ThemeModel>(
          createSut: _ThemeSut.create,
          createModel: () =>
              (mode: ThemeMode.system, brightness: Brightness.light),
          commands: [
            elementOf(ThemeMode.values).map(_SetThemeModeCommand.new),
            elementOf(const [_ToggleThemeCommand()]),
            elementOf(Brightness.values).map(_ChangeBrightnessCommand.new),
            elementOf(const [_ResetThemeCommand()]),
            elementOf(const [_ReloadThemeContainerCommand()]),
          ],
          checkInvariant: (sut, model) async {
            expect(
              sut.container.read(themeNotifierProvider),
              equals(model.mode),
            );

            if (model.mode != ThemeMode.system) {
              final prefs = await sut.container.read(
                sharedPreferencesProvider.future,
              );
              expect(
                prefs.getInt(ThemeNotifier.themeKey.key),
                equals(model.mode.index),
              );
            }
          },
          tearDownSut: (sut) => sut.dispose(),
          iterations: 35,
          maxCommands: 15,
          maxShrinkEvaluations: 150,
          shrinkTimeout: const Duration(seconds: 5),
        );
      },
    );
  });

  group('ColorPreset & ColorPresetNotifier', () {
    test(
      'fromIndex clamps arbitrary integers to ColorPreset.dynamic',
      () async {
        await forAll(intStrategy(min: -500, max: 500), (rawIndex) async {
          final expected = rawIndex >= 0 && rawIndex < ColorPreset.values.length
              ? ColorPreset.values[rawIndex]
              : ColorPreset.dynamic;
          expect(ColorPreset.fromIndex(rawIndex), equals(expected));

          SharedPreferences.setMockInitialValues({
            ColorPresetNotifier.colorSchemeIndexKey.key: rawIndex,
          });

          final container = ProviderContainer(
            overrides: [
              isDynamicColorSupportedProvider.overrideWithValue(false),
            ],
          );
          try {
            container.read(colorPresetNotifierProvider);
            await container.read(colorPresetNotifierProvider.notifier).init();
            expect(
              container.read(colorPresetNotifierProvider),
              equals(expected),
            );
          } finally {
            container.dispose();
          }
        }, iterations: 60);
      },
    );

    test(
      'persists preset selection and updates colorSeedProvider across reload',
      () async {
        const presetPool = [
          ColorPreset.dynamic,
          ColorPreset.yellow,
          ColorPreset.red,
          ColorPreset.teal,
          ColorPreset.blueGrey,
        ];

        await forAllCommands<_ColorPresetSut, ColorPreset>(
          createSut: _ColorPresetSut.create,
          createModel: () => ColorPreset.fallback,
          commands: [
            elementOf(presetPool).map(_SetColorPresetCommand.new),
            elementOf(const [_ResetColorPresetCommand()]),
            elementOf(const [_ReloadColorPresetContainerCommand()]),
          ],
          checkInvariant: (sut, model) {
            expect(
              sut.container.read(colorPresetNotifierProvider),
              equals(model),
            );
            expect(sut.container.read(colorSeedProvider), equals(model.color));
          },
          tearDownSut: (sut) => sut.dispose(),
          iterations: 35,
          maxCommands: 15,
          maxShrinkEvaluations: 150,
          shrinkTimeout: const Duration(seconds: 5),
        );
      },
    );
  });

  group('ActiveListIdNotifier', () {
    test(
      'persists final selected GroceryListId across container recreation',
      () async {
        final idsStrategy = listStrategy(
          intStrategy(min: 0, max: 5000),
          minLength: 1,
          maxLength: 15,
        );

        await forAll(idsStrategy, (ids) async {
          SharedPreferences.setMockInitialValues({});

          final container = ProviderContainer();
          try {
            container.read(activeListIdNotifierProvider);
            final notifier = container.read(
              activeListIdNotifierProvider.notifier,
            );
            await notifier.init();
            for (final id in ids) {
              await notifier.select(GroceryListId(id));
            }
          } finally {
            container.dispose();
          }

          final freshContainer = ProviderContainer();
          try {
            freshContainer.read(activeListIdNotifierProvider);
            await freshContainer
                .read(activeListIdNotifierProvider.notifier)
                .init();
            expect(
              freshContainer.read(activeListIdNotifierProvider),
              equals(GroceryListId(ids.last)),
            );
          } finally {
            freshContainer.dispose();
          }
        }, iterations: 40);
      },
    );
  });
}
