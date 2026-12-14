// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Exam Prep';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeWelcome => 'Welcome';

  @override
  String get homeNoExamsYet =>
      'No exams are available yet. Exam content is added by the admin team.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System default';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'Device language';

  @override
  String get settingsBackend => 'Server connection';

  @override
  String get settingsAbout => 'About';

  @override
  String get backendTitle => 'Server connection';

  @override
  String backendReady(String projectId) {
    return 'Connected to project $projectId.';
  }

  @override
  String get backendNotConfigured =>
      'This build has no server configuration, so sign-in and online content are unavailable.';

  @override
  String get backendMissingKeys => 'Missing build settings:';

  @override
  String get backendFailed => 'Could not connect to the server.';

  @override
  String backendErrorDetail(String error) {
    return 'Details: $error';
  }

  @override
  String get offlineBanner => 'Offline mode: server not configured';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String homeWelcomeName(String name) {
    return 'Welcome, $name';
  }

  @override
  String get signInSubtitle => 'Sign in to save your progress across devices.';

  @override
  String get signInWithGoogle => 'Continue with Google';

  @override
  String get signInBackendUnavailable =>
      'Sign-in is unavailable because this build has no server configuration.';

  @override
  String get signInGoogleNotConfigured =>
      'Google sign-in is not set up in this build.';

  @override
  String get signInNetworkError =>
      'No internet connection. Check your connection and try again.';

  @override
  String get signInFailed => 'Sign-in failed. Please try again.';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutConfirmTitle => 'Sign out of this device?';

  @override
  String get cancel => 'Cancel';
}
