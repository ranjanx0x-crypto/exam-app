// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pariksha Sathi';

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

  @override
  String get homeExams => 'Exams';

  @override
  String get homeRecent => 'Recent practice';

  @override
  String get homeNoAttempts =>
      'You haven\'t practised yet. Pick an exam to start.';

  @override
  String get statQuizzes => 'Quizzes';

  @override
  String get statQuestions => 'Questions';

  @override
  String get statAccuracy => 'Accuracy';

  @override
  String get loadFailed => 'Couldn\'t load. Pull down to retry.';

  @override
  String get examNotFound => 'This exam isn\'t available.';

  @override
  String get examNoSubjects =>
      'No subjects have been published for this exam yet.';

  @override
  String get topicNoSets => 'No practice sets yet.';

  @override
  String questionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
    );
    return '$_temp0';
  }

  @override
  String get premiumLocked => 'Premium (coming soon)';

  @override
  String get setNotFound => 'This practice set isn\'t available.';

  @override
  String get setContentError =>
      'This practice set has a content error and can\'t be opened. Please try another set.';

  @override
  String questionOf(int n, int total) {
    return 'Question $n of $total';
  }

  @override
  String get correct => 'Correct';

  @override
  String get incorrect => 'Incorrect';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get finish => 'Finish';

  @override
  String scoreOf(int correct, int total) {
    return '$correct/$total';
  }

  @override
  String resultBreakdown(int correct, int wrong, int skipped) {
    return '$correct correct · $wrong wrong · $skipped skipped';
  }

  @override
  String get saving => 'Saving…';

  @override
  String get savedToHistory => 'Saved to your history.';

  @override
  String get saveFailed => 'Couldn\'t save this result.';

  @override
  String get retry => 'Retry';

  @override
  String get review => 'Review answers';

  @override
  String get yourAnswer => 'Your answer';

  @override
  String get correctAnswer => 'Correct answer';

  @override
  String get skipped => 'Skipped';

  @override
  String get done => 'Done';

  @override
  String get quizLeaveTitle => 'Leave this quiz?';

  @override
  String get quizLeaveBody => 'Your answers so far won\'t be saved.';

  @override
  String get quizLeave => 'Leave';

  @override
  String get categoryOdishaState => 'Odisha state exams';

  @override
  String get categoryCentralGovt => 'Central government jobs';

  @override
  String get categoryEntrance => 'Entrance exams';

  @override
  String get categorySchoolBoard => 'School boards';

  @override
  String get categoryOther => 'Other exams';

  @override
  String get ageTitle => 'Your date of birth';

  @override
  String get ageBody =>
      'We need this to follow India\'s child-privacy law. It can\'t be changed later.';

  @override
  String get agePick => 'Select date of birth';

  @override
  String get ageInvalid => 'Please select a valid date of birth.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get consentTitle => 'Parent or guardian consent';

  @override
  String get consentBody =>
      'You are under 18. Indian law requires your parent or guardian to agree before you use this app. Please hand the phone to them.';

  @override
  String get consentParentName => 'Parent/guardian name';

  @override
  String get consentRelation => 'Relationship';

  @override
  String get relationParent => 'Parent';

  @override
  String get relationGuardian => 'Legal guardian';

  @override
  String get consentParentEmail => 'Parent/guardian email';

  @override
  String get consentDeclaration =>
      'I am this user\'s parent or legal guardian. I agree to them using Pariksha Sathi and to their data being processed for this app.';

  @override
  String get consentSubmit => 'Give consent';

  @override
  String get consentPendingNote =>
      'Email verification of the parent is not live yet. This declaration is recorded and will be verified before public launch.';

  @override
  String get fieldRequired => 'Required';

  @override
  String get emailInvalid => 'Enter a valid email address';

  @override
  String get saveFailedRetry =>
      'Couldn\'t save. Check your connection and try again.';

  @override
  String get languageName => 'English';
}
