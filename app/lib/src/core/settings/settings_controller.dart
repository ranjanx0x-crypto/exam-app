import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'settings_repository.dart';

class SettingsState {
  const SettingsState({required this.themeMode, this.locale});

  final ThemeMode themeMode;
  final Locale? locale;
}

class SettingsController extends Notifier<SettingsState> {
  SettingsRepository get _repo => ref.read(settingsRepositoryProvider);

  @override
  SettingsState build() {
    final repo = ref.watch(settingsRepositoryProvider);
    return SettingsState(themeMode: repo.themeMode, locale: repo.locale);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _repo.setThemeMode(mode);
    state = SettingsState(themeMode: mode, locale: state.locale);
  }

  Future<void> setLocale(Locale? locale) async {
    await _repo.setLocale(locale);
    state = SettingsState(themeMode: state.themeMode, locale: locale);
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, SettingsState>(SettingsController.new);
