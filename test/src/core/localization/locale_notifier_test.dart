import 'dart:ui';

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_prop_testing/flutter_prop_testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/l10n/gen/app_localizations.dart';
import 'package:fresh_list/src/core/localization/locale_notifier.dart';
import 'package:fresh_list/src/core/shared_prefs/shared_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _LocaleModel = ({Locale? saved, Locale system});

Locale _resolveExpectedLocale(Locale locale) =>
    locale.languageCode == 'fr' ? const Locale('fr') : const Locale('en');

Locale _expectedActiveLocale(_LocaleModel model) =>
    model.saved ?? _resolveExpectedLocale(model.system);

class _LocaleSut {
  new _(this.container, this.systemLocale);

  ProviderContainer container;
  Locale systemLocale;

  static Future<_LocaleSut> create() async {
    SharedPreferences.setMockInitialValues({});
    late _LocaleSut sut;
    final container = _buildContainer(() => sut.systemLocale);
    sut = _LocaleSut._(container, const Locale('en'));
    container.read(localeNotifierProvider);
    await container.read(localeNotifierProvider.notifier).init();
    return sut;
  }

  static ProviderContainer _buildContainer(Locale Function() readSystemLocale) {
    return ProviderContainer(
      overrides: [systemLocaleProvider.overrideWith((_) => readSystemLocale())],
    );
  }

  Future<void> reload() async {
    container.dispose();
    container = _buildContainer(() => systemLocale)
      ..read(localeNotifierProvider);
    await container.read(localeNotifierProvider.notifier).init();
  }

  void dispose() => container.dispose();
}

@immutable
class _SetLocaleCommand extends PropertyCommand<_LocaleSut, _LocaleModel> {
  const new(this.locale);

  final Locale locale;

  @override
  String get description => 'SetLocale(${locale.languageCode})';

  @override
  _LocaleModel updateModel(_LocaleModel model) =>
      (saved: _resolveExpectedLocale(locale), system: model.system);

  @override
  Future<void> execute(_LocaleSut sut, _LocaleModel updatedModel) async {
    await sut.container.read(localeNotifierProvider.notifier).setLocale(locale);
  }

  @override
  bool operator ==(Object other) =>
      other is _SetLocaleCommand && other.locale == locale;

  @override
  int get hashCode => Object.hash(_SetLocaleCommand, locale);
}

@immutable
class _ResetLocaleCommand extends PropertyCommand<_LocaleSut, _LocaleModel> {
  const new();

  @override
  String get description => 'ResetLocale()';

  @override
  _LocaleModel updateModel(_LocaleModel model) =>
      (saved: null, system: model.system);

  @override
  Future<void> execute(_LocaleSut sut, _LocaleModel updatedModel) async {
    await sut.container.read(localeNotifierProvider.notifier).reset();
  }

  @override
  bool operator ==(Object other) => other is _ResetLocaleCommand;

  @override
  int get hashCode => (_ResetLocaleCommand).hashCode;
}

@immutable
class _ChangeSystemLocaleCommand
    extends PropertyCommand<_LocaleSut, _LocaleModel> {
  const new(this.system);

  final Locale system;

  @override
  String get description => 'ChangeSystemLocale(${system.languageCode})';

  @override
  _LocaleModel updateModel(_LocaleModel model) =>
      (saved: model.saved, system: system);

  @override
  Future<void> execute(_LocaleSut sut, _LocaleModel updatedModel) async {
    sut.systemLocale = system;
    sut.container
      ..invalidate(systemLocaleProvider)
      ..read(localeNotifierProvider);
    await sut.container.read(localeNotifierProvider.notifier).init();
  }

  @override
  bool operator ==(Object other) =>
      other is _ChangeSystemLocaleCommand && other.system == system;

  @override
  int get hashCode => Object.hash(_ChangeSystemLocaleCommand, system);
}

@immutable
class _ReloadLocaleContainerCommand
    extends PropertyCommand<_LocaleSut, _LocaleModel> {
  const new();

  @override
  String get description => 'ReloadContainer()';

  @override
  _LocaleModel updateModel(_LocaleModel model) => model;

  @override
  Future<void> execute(_LocaleSut sut, _LocaleModel updatedModel) async {
    await sut.reload();
  }

  @override
  bool operator ==(Object other) => other is _ReloadLocaleContainerCommand;

  @override
  int get hashCode => (_ReloadLocaleContainerCommand).hashCode;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocaleNotifier', () {
    test(
      'arbitrary persisted language codes resolve safely to supported locales',
      () async {
        final inputStrategy = combine2(
          const StringStrategy.alphanumeric(minLength: 1, maxLength: 8),
          elementOf(const [Locale('en'), Locale('fr'), Locale('de')]),
        );

        await forAll(inputStrategy, (input) async {
          final (rawCode, sysLocale) = input;
          SharedPreferences.setMockInitialValues({
            LocaleNotifier.localeKey.key: rawCode,
          });

          final container = ProviderContainer(
            overrides: [systemLocaleProvider.overrideWith((_) => sysLocale)],
          );
          try {
            container.read(localeNotifierProvider);
            await container.read(localeNotifierProvider.notifier).init();

            final resolved = container.read(localeNotifierProvider);
            expect(AppLocalizations.supportedLocales, contains(resolved));
            expect(
              resolved,
              equals(rawCode == 'fr' ? const Locale('fr') : const Locale('en')),
            );
          } finally {
            container.dispose();
          }
        }, iterations: 60);
      },
    );

    test(
      'keeps cached locale, SharedPreferences, and system locale in sync',
      () async {
        const localePool = [
          Locale('en'),
          Locale('fr'),
          Locale('es'),
          Locale('de'),
        ];

        await forAllCommands<_LocaleSut, _LocaleModel>(
          createSut: _LocaleSut.create,
          createModel: () => (saved: null, system: const Locale('en')),
          commands: [
            elementOf(localePool).map(_SetLocaleCommand.new),
            elementOf(const [_ResetLocaleCommand()]),
            elementOf(localePool).map(_ChangeSystemLocaleCommand.new),
            elementOf(const [_ReloadLocaleContainerCommand()]),
          ],
          checkInvariant: (sut, model) async {
            final active = sut.container.read(localeNotifierProvider);
            expect(active, equals(_expectedActiveLocale(model)));

            final prefs = await sut.container.read(
              sharedPreferencesProvider.future,
            );
            expect(
              prefs.getString(LocaleNotifier.localeKey.key),
              equals(model.saved?.languageCode),
            );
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
}
