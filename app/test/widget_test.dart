import 'package:exam_app/src/app.dart';
import 'package:exam_app/src/bootstrap/backend_status.dart';
import 'package:exam_app/src/core/settings/settings_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pumpApp(WidgetTester tester, BackendStatus status) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        backendStatusProvider.overrideWithValue(status),
      ],
      child: const ExamApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('not configured: banner shown, status screen lists keys', (
    tester,
  ) async {
    await pumpApp(tester, const BackendNotConfigured(['FIREBASE_API_KEY']));

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.byKey(const Key('home.offlineBanner')), findsOneWidget);

    await tester.tap(find.text('Server connection'));
    await tester.pumpAndSettle();
    expect(find.text('- FIREBASE_API_KEY'), findsOneWidget);
  });

  testWidgets('ready: no offline banner', (tester) async {
    await pumpApp(tester, const BackendReady('demo-proj'));
    expect(find.byKey(const Key('home.offlineBanner')), findsNothing);
  });

  testWidgets('theme choice in settings changes the app theme', (tester) async {
    await pumpApp(tester, const BackendReady('p'));

    await tester.tap(find.byKey(const Key('home.settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('settings.themeMode'), 'dark');
  });
}
