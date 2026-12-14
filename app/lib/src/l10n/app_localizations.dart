import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_or.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('or'),
  ];

  /// App name (owner decision 2026-12-14).
  ///
  /// In en, this message translates to:
  /// **'Pariksha Sathi'**
  String get appTitle;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @homeWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get homeWelcome;

  /// No description provided for @homeNoExamsYet.
  ///
  /// In en, this message translates to:
  /// **'No exams are available yet. Exam content is added by the admin team.'**
  String get homeNoExamsYet;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get languageSystem;

  /// No description provided for @settingsBackend.
  ///
  /// In en, this message translates to:
  /// **'Server connection'**
  String get settingsBackend;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @backendTitle.
  ///
  /// In en, this message translates to:
  /// **'Server connection'**
  String get backendTitle;

  /// No description provided for @backendReady.
  ///
  /// In en, this message translates to:
  /// **'Connected to project {projectId}.'**
  String backendReady(String projectId);

  /// No description provided for @backendNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'This build has no server configuration, so sign-in and online content are unavailable.'**
  String get backendNotConfigured;

  /// No description provided for @backendMissingKeys.
  ///
  /// In en, this message translates to:
  /// **'Missing build settings:'**
  String get backendMissingKeys;

  /// No description provided for @backendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the server.'**
  String get backendFailed;

  /// No description provided for @backendErrorDetail.
  ///
  /// In en, this message translates to:
  /// **'Details: {error}'**
  String backendErrorDetail(String error);

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline mode: server not configured'**
  String get offlineBanner;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @homeWelcomeName.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String homeWelcomeName(String name);

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save your progress across devices.'**
  String get signInSubtitle;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get signInWithGoogle;

  /// No description provided for @signInBackendUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is unavailable because this build has no server configuration.'**
  String get signInBackendUnavailable;

  /// No description provided for @signInGoogleNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not set up in this build.'**
  String get signInGoogleNotConfigured;

  /// No description provided for @signInNetworkError.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get signInNetworkError;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. Please try again.'**
  String get signInFailed;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of this device?'**
  String get signOutConfirmTitle;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @homeExams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get homeExams;

  /// No description provided for @homeRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent practice'**
  String get homeRecent;

  /// No description provided for @homeNoAttempts.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t practised yet. Pick an exam to start.'**
  String get homeNoAttempts;

  /// No description provided for @statQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get statQuizzes;

  /// No description provided for @statQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get statQuestions;

  /// No description provided for @statAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get statAccuracy;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load. Pull down to retry.'**
  String get loadFailed;

  /// No description provided for @examNotFound.
  ///
  /// In en, this message translates to:
  /// **'This exam isn\'t available.'**
  String get examNotFound;

  /// No description provided for @examNoSubjects.
  ///
  /// In en, this message translates to:
  /// **'No subjects have been published for this exam yet.'**
  String get examNoSubjects;

  /// No description provided for @topicNoSets.
  ///
  /// In en, this message translates to:
  /// **'No practice sets yet.'**
  String get topicNoSets;

  /// No description provided for @questionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question} other{{count} questions}}'**
  String questionCount(int count);

  /// No description provided for @premiumLocked.
  ///
  /// In en, this message translates to:
  /// **'Premium (coming soon)'**
  String get premiumLocked;

  /// No description provided for @setNotFound.
  ///
  /// In en, this message translates to:
  /// **'This practice set isn\'t available.'**
  String get setNotFound;

  /// No description provided for @setContentError.
  ///
  /// In en, this message translates to:
  /// **'This practice set has a content error and can\'t be opened. Please try another set.'**
  String get setContentError;

  /// No description provided for @questionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {n} of {total}'**
  String questionOf(int n, int total);

  /// No description provided for @correct.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correct;

  /// No description provided for @incorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get incorrect;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @scoreOf.
  ///
  /// In en, this message translates to:
  /// **'{correct}/{total}'**
  String scoreOf(int correct, int total);

  /// No description provided for @resultBreakdown.
  ///
  /// In en, this message translates to:
  /// **'{correct} correct · {wrong} wrong · {skipped} skipped'**
  String resultBreakdown(int correct, int wrong, int skipped);

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @savedToHistory.
  ///
  /// In en, this message translates to:
  /// **'Saved to your history.'**
  String get savedToHistory;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save this result.'**
  String get saveFailed;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review answers'**
  String get review;

  /// No description provided for @yourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get yourAnswer;

  /// No description provided for @correctAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get correctAnswer;

  /// No description provided for @skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get skipped;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @quizLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this quiz?'**
  String get quizLeaveTitle;

  /// No description provided for @quizLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Your answers so far won\'t be saved.'**
  String get quizLeaveBody;

  /// No description provided for @quizLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get quizLeave;

  /// No description provided for @categoryOdishaState.
  ///
  /// In en, this message translates to:
  /// **'Odisha state exams'**
  String get categoryOdishaState;

  /// No description provided for @categoryCentralGovt.
  ///
  /// In en, this message translates to:
  /// **'Central government jobs'**
  String get categoryCentralGovt;

  /// No description provided for @categoryEntrance.
  ///
  /// In en, this message translates to:
  /// **'Entrance exams'**
  String get categoryEntrance;

  /// No description provided for @categorySchoolBoard.
  ///
  /// In en, this message translates to:
  /// **'School boards'**
  String get categorySchoolBoard;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other exams'**
  String get categoryOther;

  /// No description provided for @ageTitle.
  ///
  /// In en, this message translates to:
  /// **'Your date of birth'**
  String get ageTitle;

  /// No description provided for @ageBody.
  ///
  /// In en, this message translates to:
  /// **'We need this to follow India\'s child-privacy law. It can\'t be changed later.'**
  String get ageBody;

  /// No description provided for @agePick.
  ///
  /// In en, this message translates to:
  /// **'Select date of birth'**
  String get agePick;

  /// No description provided for @ageInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please select a valid date of birth.'**
  String get ageInvalid;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent or guardian consent'**
  String get consentTitle;

  /// No description provided for @consentBody.
  ///
  /// In en, this message translates to:
  /// **'You are under 18. Indian law requires your parent or guardian to agree before you use this app. Please hand the phone to them.'**
  String get consentBody;

  /// No description provided for @consentParentName.
  ///
  /// In en, this message translates to:
  /// **'Parent/guardian name'**
  String get consentParentName;

  /// No description provided for @consentRelation.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get consentRelation;

  /// No description provided for @relationParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get relationParent;

  /// No description provided for @relationGuardian.
  ///
  /// In en, this message translates to:
  /// **'Legal guardian'**
  String get relationGuardian;

  /// No description provided for @consentParentEmail.
  ///
  /// In en, this message translates to:
  /// **'Parent/guardian email'**
  String get consentParentEmail;

  /// No description provided for @consentDeclaration.
  ///
  /// In en, this message translates to:
  /// **'I am this user\'s parent or legal guardian. I agree to them using Pariksha Sathi and to their data being processed for this app.'**
  String get consentDeclaration;

  /// No description provided for @consentSubmit.
  ///
  /// In en, this message translates to:
  /// **'Give consent'**
  String get consentSubmit;

  /// No description provided for @consentPendingNote.
  ///
  /// In en, this message translates to:
  /// **'Email verification of the parent is not live yet. This declaration is recorded and will be verified before public launch.'**
  String get consentPendingNote;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get emailInvalid;

  /// No description provided for @saveFailedRetry.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Check your connection and try again.'**
  String get saveFailedRetry;

  /// Name of this language, in this language (shown in the language picker).
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageName;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'or'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'or':
      return AppLocalizationsOr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
