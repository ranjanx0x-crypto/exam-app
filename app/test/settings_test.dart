import 'package:exam_app/src/core/settings/settings_controller.dart';
import 'package:exam_app/src/core/settings/settings_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> makeContainer(Map<String, Object> initial) async {
  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  return ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
}

void main() {
  test('defaults: system theme, device locale', () async {
    final c = await makeContainer({});
    addTearDown(c.dispose);
    final s = c.read(settingsControllerProvider);
    expect(s.themeMode, ThemeMode.system);
    expect(s.locale, isNull);
  });

  test('theme and locale persist across containers', () async {
    final c1 = await makeContainer({});
    await c1
        .read(settingsControllerProvider.notifier)
        .setThemeMode(ThemeMode.dark);
    await c1
        .read(settingsControllerProvider.notifier)
        .setLocale(const Locale('en'));
    c1.dispose();

    final prefs = await SharedPreferences.getInstance();
    final c2 = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(c2.dispose);
    expect(c2.read(settingsControllerProvider).themeMode, ThemeMode.dark);
    expect(c2.read(settingsControllerProvider).locale, const Locale('en'));
  });

  test('clearing locale returns to device language', () async {
    final c = await makeContainer({'settings.locale': 'en'});
    addTearDown(c.dispose);
    await c.read(settingsControllerProvider.notifier).setLocale(null);
    expect(c.read(settingsControllerProvider).locale, isNull);
  });

  test('unknown stored theme value falls back to system', () async {
    final c = await makeContainer({'settings.themeMode': 'purple'});
    addTearDown(c.dispose);
    expect(c.read(settingsControllerProvider).themeMode, ThemeMode.system);
  });
}
