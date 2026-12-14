import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'settings_repository.dart';

class SettingsState {
  const SettingsState({
    required this.themeMode,
    this.locale,
    this.languageChosen = true,
  });

  final ThemeMode themeMode;
  final Locale? locale;

  /// False until the first-launch language picker is answered.
  final bool languageChosen;

  SettingsState copyWith({
    ThemeMode? themeMode,
    Locale? Function()? locale,
    bool? languageChosen,
  }) => SettingsState(
    themeMode: themeMode ?? this.themeMode,
    locale: locale == null ? this.locale : locale(),
    languageChosen: languageChosen ?? this.languageChosen,
  );
}

class SettingsController extends Notifier<SettingsState> {
  SettingsRepository get _repo => ref.read(settingsRepositoryProvider);

  @override
  SettingsState build() {
    final repo = ref.watch(settingsRepositoryProvider);
    return SettingsState(
      themeMode: repo.themeMode,
      locale: repo.locale,
      languageChosen: repo.languageChosen,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _repo.setThemeMode(mode);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> setLocale(Locale? locale) async {
    await _repo.setLocale(locale);
    state = state.copyWith(locale: () => locale);
  }

  /// First-launch language picker.
  Future<void> chooseLanguage(Locale locale) async {
    await _repo.setLocale(locale);
    await _repo.setLanguageChosen();
    state = state.copyWith(locale: () => locale, languageChosen: true);
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, SettingsState>(SettingsController.new);
