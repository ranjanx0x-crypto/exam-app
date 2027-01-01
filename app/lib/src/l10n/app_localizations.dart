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
  /// **'PrepOdisha'**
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
  /// **'I am this user\'s parent or legal guardian. I agree to them using PrepOdisha and to their data being processed for this app.'**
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

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Your complete exam preparation partner'**
  String get appTagline;

  /// No description provided for @langPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get langPickTitle;

  /// No description provided for @langChangeLater.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Settings.'**
  String get langChangeLater;

  /// No description provided for @goalsTitle.
  ///
  /// In en, this message translates to:
  /// **'What are you preparing for?'**
  String get goalsTitle;

  /// No description provided for @goalsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick one or more exams. You can change this anytime.'**
  String get goalsSubtitle;

  /// No description provided for @goalsDailyTime.
  ///
  /// In en, this message translates to:
  /// **'Daily study time'**
  String get goalsDailyTime;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String minutesShort(int n);

  /// No description provided for @goalsStart.
  ///
  /// In en, this message translates to:
  /// **'Start preparing'**
  String get goalsStart;

  /// No description provided for @goalsSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String goalsSelected(int count);

  /// No description provided for @goalsPickOne.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one exam.'**
  String get goalsPickOne;

  /// No description provided for @goalsNoExams.
  ///
  /// In en, this message translates to:
  /// **'No exams are available yet. Please check back soon.'**
  String get goalsNoExams;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get navStudy;

  /// No description provided for @navTests.
  ///
  /// In en, this message translates to:
  /// **'Tests'**
  String get navTests;

  /// No description provided for @navMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get navMe;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Namaskar, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeGreetingNoName.
  ///
  /// In en, this message translates to:
  /// **'Namaskar'**
  String get homeGreetingNoName;

  /// No description provided for @syllabusDone.
  ///
  /// In en, this message translates to:
  /// **'Syllabus done'**
  String get syllabusDone;

  /// No description provided for @topicsOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} topics'**
  String topicsOf(int done, int total);

  /// No description provided for @accuracyLabel.
  ///
  /// In en, this message translates to:
  /// **'{pct}% accuracy'**
  String accuracyLabel(int pct);

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day streak} other{{count} day streak}}'**
  String streakDays(int count);

  /// No description provided for @todayPlan.
  ///
  /// In en, this message translates to:
  /// **'Today\'s plan'**
  String get todayPlan;

  /// No description provided for @todayPlanSteps.
  ///
  /// In en, this message translates to:
  /// **'Read the notes, then take the topic test.'**
  String get todayPlanSteps;

  /// No description provided for @todayAllDone.
  ///
  /// In en, this message translates to:
  /// **'Today\'s plan is done. Great work! Come back tomorrow.'**
  String get todayAllDone;

  /// No description provided for @syllabusComplete.
  ///
  /// In en, this message translates to:
  /// **'You\'ve finished the whole syllabus. Keep revising your weak topics.'**
  String get syllabusComplete;

  /// No description provided for @planEmpty.
  ///
  /// In en, this message translates to:
  /// **'The syllabus for this exam is being prepared.'**
  String get planEmpty;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @actionStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get actionStudy;

  /// No description provided for @actionPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get actionPractice;

  /// No description provided for @actionDailyQuiz.
  ///
  /// In en, this message translates to:
  /// **'Daily quiz'**
  String get actionDailyQuiz;

  /// No description provided for @actionMock.
  ///
  /// In en, this message translates to:
  /// **'Mock test'**
  String get actionMock;

  /// No description provided for @actionPapers.
  ///
  /// In en, this message translates to:
  /// **'Previous papers'**
  String get actionPapers;

  /// No description provided for @actionDoubt.
  ///
  /// In en, this message translates to:
  /// **'Ask a doubt'**
  String get actionDoubt;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get comingSoon;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'{feature} is coming soon'**
  String comingSoonTitle(String feature);

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'We\'re building this now. It will arrive in a free app update.'**
  String get comingSoonBody;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @needsRevision.
  ///
  /// In en, this message translates to:
  /// **'Needs revision'**
  String get needsRevision;

  /// No description provided for @scorePct.
  ///
  /// In en, this message translates to:
  /// **'{pct}%'**
  String scorePct(int pct);

  /// No description provided for @myExams.
  ///
  /// In en, this message translates to:
  /// **'My exams'**
  String get myExams;

  /// No description provided for @changeExams.
  ///
  /// In en, this message translates to:
  /// **'Change exams'**
  String get changeExams;

  /// No description provided for @dailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal: {n} min'**
  String dailyGoal(int n);

  /// No description provided for @chapterOf.
  ///
  /// In en, this message translates to:
  /// **'Chapter {n} of {total}'**
  String chapterOf(int n, int total);

  /// No description provided for @nextChapter.
  ///
  /// In en, this message translates to:
  /// **'Next chapter'**
  String get nextChapter;

  /// No description provided for @notesMissing.
  ///
  /// In en, this message translates to:
  /// **'Notes for this topic are being written. You can still take the topic test.'**
  String get notesMissing;

  /// No description provided for @readMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min read'**
  String readMinutes(int n);

  /// No description provided for @aiWritten.
  ///
  /// In en, this message translates to:
  /// **'Written with AI'**
  String get aiWritten;

  /// No description provided for @markRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get markRead;

  /// No description provided for @notesRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get notesRead;

  /// No description provided for @takeTopicTest.
  ///
  /// In en, this message translates to:
  /// **'Topic test'**
  String get takeTopicTest;

  /// No description provided for @noTestYet.
  ///
  /// In en, this message translates to:
  /// **'No test for this topic yet.'**
  String get noTestYet;

  /// No description provided for @topicDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get topicDone;

  /// No description provided for @topicNotFound.
  ///
  /// In en, this message translates to:
  /// **'This topic isn\'t available.'**
  String get topicNotFound;

  /// No description provided for @studyNotes.
  ///
  /// In en, this message translates to:
  /// **'Study notes'**
  String get studyNotes;

  /// No description provided for @practiceSets.
  ///
  /// In en, this message translates to:
  /// **'Practice sets'**
  String get practiceSets;

  /// No description provided for @settingsOpen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsOpen;

  /// No description provided for @statStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get statStreak;

  /// No description provided for @statSyllabus.
  ///
  /// In en, this message translates to:
  /// **'Syllabus'**
  String get statSyllabus;

  /// No description provided for @navLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get navLearn;

  /// No description provided for @navPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get navPractice;

  /// No description provided for @navUpdates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get navUpdates;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @brandMotto.
  ///
  /// In en, this message translates to:
  /// **'Learn · Practice · Succeed'**
  String get brandMotto;

  /// No description provided for @homeLetsPrepare.
  ///
  /// In en, this message translates to:
  /// **'Let\'s prepare today.'**
  String get homeLetsPrepare;

  /// No description provided for @preparingFor.
  ///
  /// In en, this message translates to:
  /// **'You\'re preparing for'**
  String get preparingFor;

  /// No description provided for @actionDailyTest.
  ///
  /// In en, this message translates to:
  /// **'Daily test'**
  String get actionDailyTest;

  /// No description provided for @statDayStreak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get statDayStreak;

  /// No description provided for @statTests.
  ///
  /// In en, this message translates to:
  /// **'Tests'**
  String get statTests;

  /// No description provided for @learnTitle.
  ///
  /// In en, this message translates to:
  /// **'Study materials'**
  String get learnTitle;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @subjectProgress.
  ///
  /// In en, this message translates to:
  /// **'{count} topics · {pct}% complete'**
  String subjectProgress(int count, int pct);

  /// No description provided for @practiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice centre'**
  String get practiceTitle;

  /// No description provided for @dailyPracticeSub.
  ///
  /// In en, this message translates to:
  /// **'New questions every day'**
  String get dailyPracticeSub;

  /// No description provided for @mockSub.
  ///
  /// In en, this message translates to:
  /// **'Timed, real exam pattern'**
  String get mockSub;

  /// No description provided for @papersSub.
  ///
  /// In en, this message translates to:
  /// **'Official past papers'**
  String get papersSub;

  /// No description provided for @topicPractice.
  ///
  /// In en, this message translates to:
  /// **'Topic-wise practice'**
  String get topicPractice;

  /// No description provided for @topicPracticeSub.
  ///
  /// In en, this message translates to:
  /// **'Practice sets by topic'**
  String get topicPracticeSub;

  /// No description provided for @weakAreas.
  ///
  /// In en, this message translates to:
  /// **'Weak areas'**
  String get weakAreas;

  /// No description provided for @weakNone.
  ///
  /// In en, this message translates to:
  /// **'No weak topics yet. Mark a topic \"I\'m weak at this\" or take topic tests to find them.'**
  String get weakNone;

  /// No description provided for @keepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going!'**
  String get keepGoing;

  /// No description provided for @keepGoingBody.
  ///
  /// In en, this message translates to:
  /// **'Study a little every day to grow your streak.'**
  String get keepGoingBody;

  /// No description provided for @updatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam updates'**
  String get updatesTitle;

  /// No description provided for @updatesSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'No confirmed dates yet'**
  String get updatesSoonTitle;

  /// No description provided for @updatesSoonBody.
  ///
  /// In en, this message translates to:
  /// **'We show dates only from official websites, always with the source link. New dates appear here and as notifications.'**
  String get updatesSoonBody;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @dailyPracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily practice'**
  String get dailyPracticeTitle;

  /// No description provided for @guideTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam guide'**
  String get guideTitle;

  /// No description provided for @guideOverview.
  ///
  /// In en, this message translates to:
  /// **'About the exam'**
  String get guideOverview;

  /// No description provided for @guideEligibility.
  ///
  /// In en, this message translates to:
  /// **'Eligibility'**
  String get guideEligibility;

  /// No description provided for @guideStages.
  ///
  /// In en, this message translates to:
  /// **'Selection process'**
  String get guideStages;

  /// No description provided for @guidePattern.
  ///
  /// In en, this message translates to:
  /// **'Exam pattern'**
  String get guidePattern;

  /// No description provided for @guideSyllabus.
  ///
  /// In en, this message translates to:
  /// **'Full syllabus'**
  String get guideSyllabus;

  /// No description provided for @guideMissing.
  ///
  /// In en, this message translates to:
  /// **'The guide for this exam is being prepared. You can still study the syllabus below.'**
  String get guideMissing;

  /// No description provided for @guideUnofficial.
  ///
  /// In en, this message translates to:
  /// **'Compiled from public information. Always check the latest official notification.'**
  String get guideUnofficial;

  /// No description provided for @guideOfficial.
  ///
  /// In en, this message translates to:
  /// **'Based on the official notification. Check the latest one before you apply.'**
  String get guideOfficial;

  /// No description provided for @guideSources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get guideSources;

  /// No description provided for @startPreparation.
  ///
  /// In en, this message translates to:
  /// **'Start preparation'**
  String get startPreparation;

  /// No description provided for @paperSummary.
  ///
  /// In en, this message translates to:
  /// **'{questions} questions · {marks} marks · {minutes} min'**
  String paperSummary(int questions, int marks, int minutes);

  /// No description provided for @pathTitle.
  ///
  /// In en, this message translates to:
  /// **'Preparation path'**
  String get pathTitle;

  /// No description provided for @pathSeries.
  ///
  /// In en, this message translates to:
  /// **'Series {n}'**
  String pathSeries(int n);

  /// No description provided for @pathProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} topics done'**
  String pathProgress(int done, int total);

  /// No description provided for @pathNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get pathNotes;

  /// No description provided for @pathPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get pathPractice;

  /// No description provided for @pathNext.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get pathNext;

  /// No description provided for @pathHow.
  ///
  /// In en, this message translates to:
  /// **'Each topic: read the notes, then practise from easy to hard. Take a full mock after each series.'**
  String get pathHow;

  /// No description provided for @mockTitle.
  ///
  /// In en, this message translates to:
  /// **'Mock tests'**
  String get mockTitle;

  /// No description provided for @mockStart.
  ///
  /// In en, this message translates to:
  /// **'Start mock test'**
  String get mockStart;

  /// No description provided for @mockNegative.
  ///
  /// In en, this message translates to:
  /// **'Negative marking: −{mark} per wrong answer'**
  String mockNegative(String mark);

  /// No description provided for @mockNoNegative.
  ///
  /// In en, this message translates to:
  /// **'No negative marking'**
  String get mockNoNegative;

  /// No description provided for @mockMarksEach.
  ///
  /// In en, this message translates to:
  /// **'{marks} marks per question'**
  String mockMarksEach(String marks);

  /// No description provided for @mockShort.
  ///
  /// In en, this message translates to:
  /// **'The question bank is still growing: this mock has {have} of the real {need} questions, and the time is cut to match.'**
  String mockShort(int have, int need);

  /// No description provided for @mockRepeats.
  ///
  /// In en, this message translates to:
  /// **'{n} questions repeat from your earlier mocks (you have seen every other question).'**
  String mockRepeats(int n);

  /// No description provided for @mockFresh.
  ///
  /// In en, this message translates to:
  /// **'{n} questions you have not seen before'**
  String mockFresh(int n);

  /// No description provided for @mockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Mock tests for this exam are coming soon.'**
  String get mockUnavailable;

  /// No description provided for @mockEmpty.
  ///
  /// In en, this message translates to:
  /// **'Not enough questions in the bank yet for a mock.'**
  String get mockEmpty;

  /// No description provided for @mockRules.
  ///
  /// In en, this message translates to:
  /// **'The timer starts now and the test submits itself when time is up. You can change answers and mark questions for review until you submit.'**
  String get mockRules;

  /// No description provided for @mockSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get mockSubmit;

  /// No description provided for @mockSubmitTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit the test?'**
  String get mockSubmitTitle;

  /// No description provided for @mockSubmitBody.
  ///
  /// In en, this message translates to:
  /// **'Answered {answered} of {total}. Marked for review: {marked}.'**
  String mockSubmitBody(int answered, int total, int marked);

  /// No description provided for @mockMark.
  ///
  /// In en, this message translates to:
  /// **'Mark for review'**
  String get mockMark;

  /// No description provided for @mockUnmark.
  ///
  /// In en, this message translates to:
  /// **'Unmark'**
  String get mockUnmark;

  /// No description provided for @mockClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get mockClear;

  /// No description provided for @mockPalette.
  ///
  /// In en, this message translates to:
  /// **'Question palette'**
  String get mockPalette;

  /// No description provided for @mockTimeUp.
  ///
  /// In en, this message translates to:
  /// **'Time is up. Your test was submitted.'**
  String get mockTimeUp;

  /// No description provided for @mockScore.
  ///
  /// In en, this message translates to:
  /// **'{score} / {max}'**
  String mockScore(String score, String max);

  /// No description provided for @mockAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Section analysis'**
  String get mockAnalysis;

  /// No description provided for @mockAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy {pct}%'**
  String mockAccuracy(int pct);

  /// No description provided for @mockTimeTaken.
  ///
  /// In en, this message translates to:
  /// **'Time taken: {time}'**
  String mockTimeTaken(String time);

  /// No description provided for @mockHistory.
  ///
  /// In en, this message translates to:
  /// **'Your past mocks'**
  String get mockHistory;

  /// No description provided for @mockLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Leaving now ends the test without saving a score.'**
  String get mockLeaveBody;

  /// No description provided for @mockSectionOf.
  ///
  /// In en, this message translates to:
  /// **'Section {n}: {name}'**
  String mockSectionOf(int n, String name);

  /// No description provided for @palAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get palAnswered;

  /// No description provided for @palNotAnswered.
  ///
  /// In en, this message translates to:
  /// **'Not answered'**
  String get palNotAnswered;

  /// No description provided for @palNotVisited.
  ///
  /// In en, this message translates to:
  /// **'Not visited'**
  String get palNotVisited;

  /// No description provided for @palMarked.
  ///
  /// In en, this message translates to:
  /// **'Marked for review'**
  String get palMarked;

  /// No description provided for @timedMode.
  ///
  /// In en, this message translates to:
  /// **'Timed mode'**
  String get timedMode;

  /// No description provided for @timedOn.
  ///
  /// In en, this message translates to:
  /// **'Timer: {minutes} min for this set'**
  String timedOn(int minutes);

  /// No description provided for @levelEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get levelEasy;

  /// No description provided for @levelMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get levelMedium;

  /// No description provided for @levelHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get levelHard;

  /// No description provided for @practiceTimer.
  ///
  /// In en, this message translates to:
  /// **'Exam-pace timer (1 min per question)'**
  String get practiceTimer;

  /// No description provided for @pyqTitle.
  ///
  /// In en, this message translates to:
  /// **'Previous papers'**
  String get pyqTitle;

  /// No description provided for @pyqOfficialHeader.
  ///
  /// In en, this message translates to:
  /// **'Real previous papers'**
  String get pyqOfficialHeader;

  /// No description provided for @pyqOfficialNote.
  ///
  /// In en, this message translates to:
  /// **'Real papers of past exams. They open here inside the app.'**
  String get pyqOfficialNote;

  /// No description provided for @pyqPaper.
  ///
  /// In en, this message translates to:
  /// **'Question paper'**
  String get pyqPaper;

  /// No description provided for @pyqKey.
  ///
  /// In en, this message translates to:
  /// **'Answer key'**
  String get pyqKey;

  /// No description provided for @pyqTakeTest.
  ///
  /// In en, this message translates to:
  /// **'Take test'**
  String get pyqTakeTest;

  /// No description provided for @pyqTestNote.
  ///
  /// In en, this message translates to:
  /// **'Real questions from this paper. The answers were worked out by AI, not given by the board. Questions with an unsure answer are left out.'**
  String get pyqTestNote;

  /// No description provided for @pyqSource.
  ///
  /// In en, this message translates to:
  /// **'Official page'**
  String get pyqSource;

  /// No description provided for @pyqNotPublished.
  ///
  /// In en, this message translates to:
  /// **'Not published officially'**
  String get pyqNotPublished;

  /// No description provided for @pyqNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found on the official site yet'**
  String get pyqNotFound;

  /// No description provided for @pyqNone.
  ///
  /// In en, this message translates to:
  /// **'No real paper of this exam is available yet. Take the full tests above: same pattern, time and marking.'**
  String get pyqNone;

  /// No description provided for @pyqChecked.
  ///
  /// In en, this message translates to:
  /// **'Checked on {date}'**
  String pyqChecked(String date);

  /// No description provided for @practicePaperHeader.
  ///
  /// In en, this message translates to:
  /// **'Practice papers by PrepOdisha'**
  String get practicePaperHeader;

  /// No description provided for @practicePaperNote.
  ///
  /// In en, this message translates to:
  /// **'Full-length papers in the exam\'s pattern, written by PrepOdisha. They are not real previous papers.'**
  String get practicePaperNote;

  /// No description provided for @pyqPatternHeader.
  ///
  /// In en, this message translates to:
  /// **'Practice in the previous-year pattern'**
  String get pyqPatternHeader;

  /// No description provided for @pyqPatternNote.
  ///
  /// In en, this message translates to:
  /// **'Full tests in the official pattern, timing and marking. Questions are new (written for PrepOdisha), not real past papers.'**
  String get pyqPatternNote;

  /// No description provided for @pyqPatternTest.
  ///
  /// In en, this message translates to:
  /// **'Pattern test {n}'**
  String pyqPatternTest(int n);

  /// No description provided for @pyqPatternLabel.
  ///
  /// In en, this message translates to:
  /// **'Not a real past paper'**
  String get pyqPatternLabel;

  /// No description provided for @pyqNoPattern.
  ///
  /// In en, this message translates to:
  /// **'Pattern tests appear once the exam guide is ready.'**
  String get pyqNoPattern;

  /// No description provided for @pyqOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link'**
  String get pyqOpenFailed;

  /// No description provided for @evNotification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get evNotification;

  /// No description provided for @evLastDate.
  ///
  /// In en, this message translates to:
  /// **'Last date'**
  String get evLastDate;

  /// No description provided for @evExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get evExam;

  /// No description provided for @evAdmitCard.
  ///
  /// In en, this message translates to:
  /// **'Admit card'**
  String get evAdmitCard;

  /// No description provided for @evResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get evResult;

  /// No description provided for @evToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get evToday;

  /// No description provided for @evInDays.
  ///
  /// In en, this message translates to:
  /// **'In {n} days'**
  String evInDays(int n);

  /// No description provided for @evDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} days ago'**
  String evDaysAgo(int n);

  /// No description provided for @evSource.
  ///
  /// In en, this message translates to:
  /// **'Official source'**
  String get evSource;

  /// No description provided for @updatesPushNote.
  ///
  /// In en, this message translates to:
  /// **'You get a notification when a new date is published for your exams.'**
  String get updatesPushNote;

  /// No description provided for @markWeak.
  ///
  /// In en, this message translates to:
  /// **'I\'m weak at this'**
  String get markWeak;

  /// No description provided for @unmarkWeak.
  ///
  /// In en, this message translates to:
  /// **'Remove from weak topics'**
  String get unmarkWeak;

  /// No description provided for @markedWeakSnack.
  ///
  /// In en, this message translates to:
  /// **'Added to weak topics for extra practice'**
  String get markedWeakSnack;

  /// No description provided for @doubtTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask a doubt'**
  String get doubtTitle;

  /// No description provided for @doubtSub.
  ///
  /// In en, this message translates to:
  /// **'Get an explanation for any study question'**
  String get doubtSub;

  /// No description provided for @doubtHint.
  ///
  /// In en, this message translates to:
  /// **'Type your question (e.g. How do I find compound interest for 2 years?)'**
  String get doubtHint;

  /// No description provided for @doubtTopicHint.
  ///
  /// In en, this message translates to:
  /// **'Topic (optional)'**
  String get doubtTopicHint;

  /// No description provided for @doubtSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get doubtSend;

  /// No description provided for @doubtTooShort.
  ///
  /// In en, this message translates to:
  /// **'Please write at least 5 characters (max 1000).'**
  String get doubtTooShort;

  /// No description provided for @doubtWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for answer: AI explanations are added once a day.'**
  String get doubtWaiting;

  /// No description provided for @doubtAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get doubtAnswered;

  /// No description provided for @doubtAiNote.
  ///
  /// In en, this message translates to:
  /// **'AI-written explanation. Check important facts with your book or teacher.'**
  String get doubtAiNote;

  /// No description provided for @doubtNone.
  ///
  /// In en, this message translates to:
  /// **'No doubts yet. Ask anything about your syllabus.'**
  String get doubtNone;

  /// No description provided for @doubtExpertTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask a human expert'**
  String get doubtExpertTitle;

  /// No description provided for @doubtExpertSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon: teachers will answer doubts here.'**
  String get doubtExpertSoon;

  /// No description provided for @doubtDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get doubtDelete;

  /// No description provided for @doubtPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Don\'t include your name, phone number or other personal details.'**
  String get doubtPrivacy;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'PrepOdisha Premium'**
  String get premiumTitle;

  /// No description provided for @premiumHeadline.
  ///
  /// In en, this message translates to:
  /// **'Unlimited full mock tests and previous-year pattern tests'**
  String get premiumHeadline;

  /// No description provided for @premiumF1.
  ///
  /// In en, this message translates to:
  /// **'Unlimited timed mock tests in the real exam pattern'**
  String get premiumF1;

  /// No description provided for @premiumF2.
  ///
  /// In en, this message translates to:
  /// **'All 5 previous-year pattern tests per exam'**
  String get premiumF2;

  /// No description provided for @premiumF3.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get premiumF3;

  /// No description provided for @premiumF4.
  ///
  /// In en, this message translates to:
  /// **'Expert doubt answers (when launched)'**
  String get premiumF4;

  /// No description provided for @premiumFree.
  ///
  /// In en, this message translates to:
  /// **'Always free: study notes, topic practice, daily quiz, exam calendar, AI doubt answers.'**
  String get premiumFree;

  /// No description provided for @premiumActive.
  ///
  /// In en, this message translates to:
  /// **'Premium is active. Thank you!'**
  String get premiumActive;

  /// No description provided for @premiumNotYet.
  ///
  /// In en, this message translates to:
  /// **'Premium is not on sale yet: all features are free for now.'**
  String get premiumNotYet;

  /// No description provided for @premiumPending.
  ///
  /// In en, this message translates to:
  /// **'Payment pending. Premium unlocks when Google Play confirms it.'**
  String get premiumPending;

  /// No description provided for @premiumRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchase'**
  String get premiumRestore;

  /// No description provided for @premiumTerms.
  ///
  /// In en, this message translates to:
  /// **'Rs 49/month or Rs 399/year, billed by Google Play. Auto-renews; cancel any time in Play Store → Payments & subscriptions.'**
  String get premiumTerms;

  /// No description provided for @premiumMockLocked.
  ///
  /// In en, this message translates to:
  /// **'Full mocks are part of Premium'**
  String get premiumMockLocked;

  /// No description provided for @premiumUnlock.
  ///
  /// In en, this message translates to:
  /// **'See Premium'**
  String get premiumUnlock;

  /// No description provided for @mePremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get mePremium;

  /// No description provided for @doubtSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send. You can ask one doubt per minute; please try again shortly.'**
  String get doubtSendFailed;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your profile, progress, test history, doubts and sign-in account will be permanently deleted within 7 days. This cannot be undone. A Premium subscription must be cancelled separately in the Play Store.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountDone.
  ///
  /// In en, this message translates to:
  /// **'Deletion requested. You have been signed out.'**
  String get deleteAccountDone;

  /// No description provided for @legalPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get legalPrivacy;

  /// No description provided for @legalTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get legalTerms;

  /// No description provided for @pdfOpen.
  ///
  /// In en, this message translates to:
  /// **'Open PDF'**
  String get pdfOpen;

  /// No description provided for @pdfLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the PDF…'**
  String get pdfLoading;

  /// No description provided for @pdfFailed.
  ///
  /// In en, this message translates to:
  /// **'The official website did not send this PDF. Try again, or open it on the website.'**
  String get pdfFailed;

  /// No description provided for @openWebsite.
  ///
  /// In en, this message translates to:
  /// **'Open website'**
  String get openWebsite;

  /// No description provided for @evBrief.
  ///
  /// In en, this message translates to:
  /// **'In short'**
  String get evBrief;

  /// No description provided for @evNoBrief.
  ///
  /// In en, this message translates to:
  /// **'No summary yet. Read the official notice for full details.'**
  String get evNoBrief;

  /// No description provided for @evReadPdf.
  ///
  /// In en, this message translates to:
  /// **'Read the notification (PDF)'**
  String get evReadPdf;

  /// No description provided for @evNoPdf.
  ///
  /// In en, this message translates to:
  /// **'The PDF for this notice is not linked yet.'**
  String get evNoPdf;

  /// No description provided for @evApply.
  ///
  /// In en, this message translates to:
  /// **'Apply on the official website'**
  String get evApply;

  /// No description provided for @evOfficialSite.
  ///
  /// In en, this message translates to:
  /// **'Official website'**
  String get evOfficialSite;

  /// No description provided for @topicTests.
  ///
  /// In en, this message translates to:
  /// **'Tests on this topic'**
  String get topicTests;

  /// No description provided for @startFullTest.
  ///
  /// In en, this message translates to:
  /// **'Start full test'**
  String get startFullTest;

  /// No description provided for @fullTest.
  ///
  /// In en, this message translates to:
  /// **'Full test'**
  String get fullTest;

  /// No description provided for @fullTestSub.
  ///
  /// In en, this message translates to:
  /// **'Whole exam pattern, with timer'**
  String get fullTestSub;

  /// No description provided for @homeLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get homeLessons;

  /// No description provided for @homeLessonsSub.
  ///
  /// In en, this message translates to:
  /// **'Read every topic'**
  String get homeLessonsSub;

  /// No description provided for @homeTopicTests.
  ///
  /// In en, this message translates to:
  /// **'Topic tests'**
  String get homeTopicTests;

  /// No description provided for @homeTopicTestsSub.
  ///
  /// In en, this message translates to:
  /// **'All question sets'**
  String get homeTopicTestsSub;

  /// No description provided for @homeChooseExam.
  ///
  /// In en, this message translates to:
  /// **'Your exam'**
  String get homeChooseExam;

  /// No description provided for @homeAllTopics.
  ///
  /// In en, this message translates to:
  /// **'Everything in this exam'**
  String get homeAllTopics;

  /// No description provided for @addExam.
  ///
  /// In en, this message translates to:
  /// **'Add exam'**
  String get addExam;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @listenSub.
  ///
  /// In en, this message translates to:
  /// **'Lessons and questions read aloud'**
  String get listenSub;

  /// No description provided for @listenLesson.
  ///
  /// In en, this message translates to:
  /// **'Listen to this topic'**
  String get listenLesson;

  /// No description provided for @listenLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get listenLessons;

  /// No description provided for @listenBoth.
  ///
  /// In en, this message translates to:
  /// **'Lessons + questions'**
  String get listenBoth;

  /// No description provided for @listenPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get listenPlay;

  /// No description provided for @listenPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get listenPause;

  /// No description provided for @listenNext.
  ///
  /// In en, this message translates to:
  /// **'Next topic'**
  String get listenNext;

  /// No description provided for @listenPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous topic'**
  String get listenPrevious;

  /// No description provided for @listenSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get listenSpeed;

  /// No description provided for @listenKeepOpen.
  ///
  /// In en, this message translates to:
  /// **'Topics play one after another. Keep this screen open while you listen. Start it before you drive.'**
  String get listenKeepOpen;

  /// No description provided for @listenNoVoice.
  ///
  /// In en, this message translates to:
  /// **'This phone has no voice for this language. In phone Settings, search for “Text-to-speech” and install the voice, or use the app in English.'**
  String get listenNoVoice;

  /// No description provided for @listenNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to read aloud in this topic yet.'**
  String get listenNothing;

  /// No description provided for @listenDone.
  ///
  /// In en, this message translates to:
  /// **'You have reached the end.'**
  String get listenDone;

  /// No description provided for @notOfficial.
  ///
  /// In en, this message translates to:
  /// **'PrepOdisha is a private study app. It is not a government app and is not linked to OSSC, OSSSC, OPSC, SSC or any other board. Always check dates on the official website.'**
  String get notOfficial;

  /// No description provided for @fullTestN.
  ///
  /// In en, this message translates to:
  /// **'Test {n}'**
  String fullTestN(int n);

  /// No description provided for @pyqLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the previous papers. Check your internet and try again.'**
  String get pyqLoadFailed;

  /// No description provided for @pyqPatternLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the pattern tests. Check your internet and try again.'**
  String get pyqPatternLoadFailed;

  /// No description provided for @pyqOfficial.
  ///
  /// In en, this message translates to:
  /// **'From the exam board\'s website'**
  String get pyqOfficial;

  /// No description provided for @pyqCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy of the real paper from a free papers site, not from the board\'s website'**
  String get pyqCopy;

  /// No description provided for @pyqTestNoteBoard.
  ///
  /// In en, this message translates to:
  /// **'Real questions with the correct answers marked in the paper. Questions with pictures or unclear text are left out.'**
  String get pyqTestNoteBoard;

  /// No description provided for @lessonContents.
  ///
  /// In en, this message translates to:
  /// **'All pages of this lesson'**
  String get lessonContents;

  /// No description provided for @shortNotes.
  ///
  /// In en, this message translates to:
  /// **'Short notes · full lesson coming'**
  String get shortNotes;

  /// No description provided for @lessonNextOf.
  ///
  /// In en, this message translates to:
  /// **'Next: page {n} of {total}'**
  String lessonNextOf(int n, int total);

  /// No description provided for @fullLesson.
  ///
  /// In en, this message translates to:
  /// **'Full lesson · {n} pages'**
  String fullLesson(int n);

  /// No description provided for @lessonPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {n} of {total}'**
  String lessonPageOf(int n, int total);

  /// No description provided for @lessonNextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get lessonNextPage;

  /// No description provided for @analysisTitle.
  ///
  /// In en, this message translates to:
  /// **'My analysis'**
  String get analysisTitle;

  /// No description provided for @analysisLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your tests. Check your internet and try again.'**
  String get analysisLoadFailed;

  /// No description provided for @analysisSub.
  ///
  /// In en, this message translates to:
  /// **'Section scores, weak topics and past tests'**
  String get analysisSub;

  /// No description provided for @analysisEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet. Take a full test, and your section scores and weak topics will appear here.'**
  String get analysisEmpty;

  /// No description provided for @analysisTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics to improve'**
  String get analysisTopics;

  /// No description provided for @analysisHint.
  ///
  /// In en, this message translates to:
  /// **'Less than 60% right, or marked weak by you. Tap a topic to study it.'**
  String get analysisHint;

  /// No description provided for @analysisNoWeak.
  ///
  /// In en, this message translates to:
  /// **'No weak topics found yet.'**
  String get analysisNoWeak;

  /// No description provided for @analysisTakeTest.
  ///
  /// In en, this message translates to:
  /// **'Take a full test'**
  String get analysisTakeTest;

  /// No description provided for @analysisLastTests.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{From your last full test} other{From your last {n} full tests}}'**
  String analysisLastTests(int n);

  /// No description provided for @analysisTestGone.
  ///
  /// In en, this message translates to:
  /// **'This test is no longer in your recent tests.'**
  String get analysisTestGone;

  /// No description provided for @gkTitle.
  ///
  /// In en, this message translates to:
  /// **'GK & Current Affairs'**
  String get gkTitle;

  /// No description provided for @gkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'New every day, plus the Odisha GK book'**
  String get gkSubtitle;

  /// No description provided for @gkNews.
  ///
  /// In en, this message translates to:
  /// **'Current affairs'**
  String get gkNews;

  /// No description provided for @gkDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily GK'**
  String get gkDaily;

  /// No description provided for @gkOdisha.
  ///
  /// In en, this message translates to:
  /// **'Odisha GK'**
  String get gkOdisha;

  /// No description provided for @gkQuiz.
  ///
  /// In en, this message translates to:
  /// **'Take this day\'s quiz'**
  String get gkQuiz;

  /// No description provided for @gkEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Pull down to refresh.'**
  String get gkEmpty;

  /// No description provided for @gkOdishaIntro.
  ///
  /// In en, this message translates to:
  /// **'Learn Odisha chapter by chapter, from the beginning.'**
  String get gkOdishaIntro;

  /// No description provided for @areaOdisha.
  ///
  /// In en, this message translates to:
  /// **'Odisha'**
  String get areaOdisha;

  /// No description provided for @areaIndia.
  ///
  /// In en, this message translates to:
  /// **'India'**
  String get areaIndia;

  /// No description provided for @areaWorld.
  ///
  /// In en, this message translates to:
  /// **'World'**
  String get areaWorld;

  /// No description provided for @areaEconomy.
  ///
  /// In en, this message translates to:
  /// **'Economy'**
  String get areaEconomy;

  /// No description provided for @areaScience.
  ///
  /// In en, this message translates to:
  /// **'Science'**
  String get areaScience;

  /// No description provided for @areaSports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get areaSports;

  /// No description provided for @areaAwards.
  ///
  /// In en, this message translates to:
  /// **'Awards & people'**
  String get areaAwards;

  /// No description provided for @gkSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String gkSource(String source);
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
