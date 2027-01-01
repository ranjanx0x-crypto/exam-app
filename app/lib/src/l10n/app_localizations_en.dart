// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PrepOdisha';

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
      'I am this user\'s parent or legal guardian. I agree to them using PrepOdisha and to their data being processed for this app.';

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

  @override
  String get appTagline => 'Your complete exam preparation partner';

  @override
  String get langPickTitle => 'Choose your language';

  @override
  String get langChangeLater => 'You can change this later in Settings.';

  @override
  String get goalsTitle => 'What are you preparing for?';

  @override
  String get goalsSubtitle =>
      'Pick one or more exams. You can change this anytime.';

  @override
  String get goalsDailyTime => 'Daily study time';

  @override
  String minutesShort(int n) {
    return '$n min';
  }

  @override
  String get goalsStart => 'Start preparing';

  @override
  String goalsSelected(int count) {
    return '$count selected';
  }

  @override
  String get goalsPickOne => 'Pick at least one exam.';

  @override
  String get goalsNoExams =>
      'No exams are available yet. Please check back soon.';

  @override
  String get navHome => 'Home';

  @override
  String get navStudy => 'Study';

  @override
  String get navTests => 'Tests';

  @override
  String get navMe => 'Me';

  @override
  String homeGreeting(String name) {
    return 'Namaskar, $name';
  }

  @override
  String get homeGreetingNoName => 'Namaskar';

  @override
  String get syllabusDone => 'Syllabus done';

  @override
  String topicsOf(int done, int total) {
    return '$done of $total topics';
  }

  @override
  String accuracyLabel(int pct) {
    return '$pct% accuracy';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count day streak',
      one: '1 day streak',
    );
    return '$_temp0';
  }

  @override
  String get todayPlan => 'Today\'s plan';

  @override
  String get todayPlanSteps => 'Read the notes, then take the topic test.';

  @override
  String get todayAllDone =>
      'Today\'s plan is done. Great work! Come back tomorrow.';

  @override
  String get syllabusComplete =>
      'You\'ve finished the whole syllabus. Keep revising your weak topics.';

  @override
  String get planEmpty => 'The syllabus for this exam is being prepared.';

  @override
  String get start => 'Start';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get actionStudy => 'Study';

  @override
  String get actionPractice => 'Practice';

  @override
  String get actionDailyQuiz => 'Daily quiz';

  @override
  String get actionMock => 'Mock test';

  @override
  String get actionPapers => 'Previous papers';

  @override
  String get actionDoubt => 'Ask a doubt';

  @override
  String get comingSoon => 'Soon';

  @override
  String comingSoonTitle(String feature) {
    return '$feature is coming soon';
  }

  @override
  String get comingSoonBody =>
      'We\'re building this now. It will arrive in a free app update.';

  @override
  String get ok => 'OK';

  @override
  String get needsRevision => 'Needs revision';

  @override
  String scorePct(int pct) {
    return '$pct%';
  }

  @override
  String get myExams => 'My exams';

  @override
  String get changeExams => 'Change exams';

  @override
  String dailyGoal(int n) {
    return 'Daily goal: $n min';
  }

  @override
  String chapterOf(int n, int total) {
    return 'Chapter $n of $total';
  }

  @override
  String get nextChapter => 'Next chapter';

  @override
  String get notesMissing =>
      'Notes for this topic are being written. You can still take the topic test.';

  @override
  String readMinutes(int n) {
    return '$n min read';
  }

  @override
  String get aiWritten => 'Written with AI';

  @override
  String get markRead => 'Mark as read';

  @override
  String get notesRead => 'Read';

  @override
  String get takeTopicTest => 'Topic test';

  @override
  String get noTestYet => 'No test for this topic yet.';

  @override
  String get topicDone => 'Completed';

  @override
  String get topicNotFound => 'This topic isn\'t available.';

  @override
  String get studyNotes => 'Study notes';

  @override
  String get practiceSets => 'Practice sets';

  @override
  String get settingsOpen => 'Settings';

  @override
  String get statStreak => 'Streak';

  @override
  String get statSyllabus => 'Syllabus';

  @override
  String get navLearn => 'Learn';

  @override
  String get navPractice => 'Practice';

  @override
  String get navUpdates => 'Updates';

  @override
  String get navProfile => 'Profile';

  @override
  String get brandMotto => 'Learn · Practice · Succeed';

  @override
  String get homeLetsPrepare => 'Let\'s prepare today.';

  @override
  String get preparingFor => 'You\'re preparing for';

  @override
  String get actionDailyTest => 'Daily test';

  @override
  String get statDayStreak => 'Day streak';

  @override
  String get statTests => 'Tests';

  @override
  String get learnTitle => 'Study materials';

  @override
  String get filterAll => 'All';

  @override
  String subjectProgress(int count, int pct) {
    return '$count topics · $pct% complete';
  }

  @override
  String get practiceTitle => 'Practice centre';

  @override
  String get dailyPracticeSub => 'New questions every day';

  @override
  String get mockSub => 'Timed, real exam pattern';

  @override
  String get papersSub => 'Official past papers';

  @override
  String get topicPractice => 'Topic-wise practice';

  @override
  String get topicPracticeSub => 'Practice sets by topic';

  @override
  String get weakAreas => 'Weak areas';

  @override
  String get weakNone =>
      'No weak topics yet. Mark a topic \"I\'m weak at this\" or take topic tests to find them.';

  @override
  String get keepGoing => 'Keep going!';

  @override
  String get keepGoingBody => 'Study a little every day to grow your streak.';

  @override
  String get updatesTitle => 'Exam updates';

  @override
  String get updatesSoonTitle => 'No confirmed dates yet';

  @override
  String get updatesSoonBody =>
      'We show dates only from official websites, always with the source link. New dates appear here and as notifications.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get dailyPracticeTitle => 'Daily practice';

  @override
  String get guideTitle => 'Exam guide';

  @override
  String get guideOverview => 'About the exam';

  @override
  String get guideEligibility => 'Eligibility';

  @override
  String get guideStages => 'Selection process';

  @override
  String get guidePattern => 'Exam pattern';

  @override
  String get guideSyllabus => 'Full syllabus';

  @override
  String get guideMissing =>
      'The guide for this exam is being prepared. You can still study the syllabus below.';

  @override
  String get guideUnofficial =>
      'Compiled from public information. Always check the latest official notification.';

  @override
  String get guideOfficial =>
      'Based on the official notification. Check the latest one before you apply.';

  @override
  String get guideSources => 'Sources';

  @override
  String get startPreparation => 'Start preparation';

  @override
  String paperSummary(int questions, int marks, int minutes) {
    return '$questions questions · $marks marks · $minutes min';
  }

  @override
  String get pathTitle => 'Preparation path';

  @override
  String pathSeries(int n) {
    return 'Series $n';
  }

  @override
  String pathProgress(int done, int total) {
    return '$done of $total topics done';
  }

  @override
  String get pathNotes => 'Notes';

  @override
  String get pathPractice => 'Practice';

  @override
  String get pathNext => 'Next up';

  @override
  String get pathHow =>
      'Each topic: read the notes, then practise from easy to hard. Take a full mock after each series.';

  @override
  String get mockTitle => 'Mock tests';

  @override
  String get mockStart => 'Start mock test';

  @override
  String mockNegative(String mark) {
    return 'Negative marking: −$mark per wrong answer';
  }

  @override
  String get mockNoNegative => 'No negative marking';

  @override
  String mockMarksEach(String marks) {
    return '$marks marks per question';
  }

  @override
  String mockShort(int have, int need) {
    return 'The question bank is still growing: this mock has $have of the real $need questions, and the time is cut to match.';
  }

  @override
  String mockRepeats(int n) {
    return '$n questions repeat from your earlier mocks (you have seen every other question).';
  }

  @override
  String mockFresh(int n) {
    return '$n questions you have not seen before';
  }

  @override
  String get mockUnavailable => 'Mock tests for this exam are coming soon.';

  @override
  String get mockEmpty => 'Not enough questions in the bank yet for a mock.';

  @override
  String get mockRules =>
      'The timer starts now and the test submits itself when time is up. You can change answers and mark questions for review until you submit.';

  @override
  String get mockSubmit => 'Submit';

  @override
  String get mockSubmitTitle => 'Submit the test?';

  @override
  String mockSubmitBody(int answered, int total, int marked) {
    return 'Answered $answered of $total. Marked for review: $marked.';
  }

  @override
  String get mockMark => 'Mark for review';

  @override
  String get mockUnmark => 'Unmark';

  @override
  String get mockClear => 'Clear';

  @override
  String get mockPalette => 'Question palette';

  @override
  String get mockTimeUp => 'Time is up. Your test was submitted.';

  @override
  String mockScore(String score, String max) {
    return '$score / $max';
  }

  @override
  String get mockAnalysis => 'Section analysis';

  @override
  String mockAccuracy(int pct) {
    return 'Accuracy $pct%';
  }

  @override
  String mockTimeTaken(String time) {
    return 'Time taken: $time';
  }

  @override
  String get mockHistory => 'Your past mocks';

  @override
  String get mockLeaveBody =>
      'Leaving now ends the test without saving a score.';

  @override
  String mockSectionOf(int n, String name) {
    return 'Section $n: $name';
  }

  @override
  String get palAnswered => 'Answered';

  @override
  String get palNotAnswered => 'Not answered';

  @override
  String get palNotVisited => 'Not visited';

  @override
  String get palMarked => 'Marked for review';

  @override
  String get timedMode => 'Timed mode';

  @override
  String timedOn(int minutes) {
    return 'Timer: $minutes min for this set';
  }

  @override
  String get levelEasy => 'Easy';

  @override
  String get levelMedium => 'Medium';

  @override
  String get levelHard => 'Hard';

  @override
  String get practiceTimer => 'Exam-pace timer (1 min per question)';

  @override
  String get pyqTitle => 'Previous papers';

  @override
  String get pyqOfficialHeader => 'Real previous papers';

  @override
  String get pyqOfficialNote =>
      'Real papers of past exams. They open here inside the app.';

  @override
  String get pyqPaper => 'Question paper';

  @override
  String get pyqKey => 'Answer key';

  @override
  String get pyqTakeTest => 'Take test';

  @override
  String get pyqTestNote =>
      'Real questions from this paper. The answers were worked out by AI, not given by the board. Questions with an unsure answer are left out.';

  @override
  String get pyqSource => 'Official page';

  @override
  String get pyqNotPublished => 'Not published officially';

  @override
  String get pyqNotFound => 'Not found on the official site yet';

  @override
  String get pyqNone =>
      'No real paper of this exam is available yet. Take the full tests above: same pattern, time and marking.';

  @override
  String pyqChecked(String date) {
    return 'Checked on $date';
  }

  @override
  String get practicePaperHeader => 'Practice papers by PrepOdisha';

  @override
  String get practicePaperNote =>
      'Full-length papers in the exam\'s pattern, written by PrepOdisha. They are not real previous papers.';

  @override
  String get pyqPatternHeader => 'Practice in the previous-year pattern';

  @override
  String get pyqPatternNote =>
      'Full tests in the official pattern, timing and marking. Questions are new (written for PrepOdisha), not real past papers.';

  @override
  String pyqPatternTest(int n) {
    return 'Pattern test $n';
  }

  @override
  String get pyqPatternLabel => 'Not a real past paper';

  @override
  String get pyqNoPattern =>
      'Pattern tests appear once the exam guide is ready.';

  @override
  String get pyqOpenFailed => 'Could not open the link';

  @override
  String get evNotification => 'Notification';

  @override
  String get evLastDate => 'Last date';

  @override
  String get evExam => 'Exam';

  @override
  String get evAdmitCard => 'Admit card';

  @override
  String get evResult => 'Result';

  @override
  String get evToday => 'Today';

  @override
  String evInDays(int n) {
    return 'In $n days';
  }

  @override
  String evDaysAgo(int n) {
    return '$n days ago';
  }

  @override
  String get evSource => 'Official source';

  @override
  String get updatesPushNote =>
      'You get a notification when a new date is published for your exams.';

  @override
  String get markWeak => 'I\'m weak at this';

  @override
  String get unmarkWeak => 'Remove from weak topics';

  @override
  String get markedWeakSnack => 'Added to weak topics for extra practice';

  @override
  String get doubtTitle => 'Ask a doubt';

  @override
  String get doubtSub => 'Get an explanation for any study question';

  @override
  String get doubtHint =>
      'Type your question (e.g. How do I find compound interest for 2 years?)';

  @override
  String get doubtTopicHint => 'Topic (optional)';

  @override
  String get doubtSend => 'Send';

  @override
  String get doubtTooShort => 'Please write at least 5 characters (max 1000).';

  @override
  String get doubtWaiting =>
      'Waiting for answer: AI explanations are added once a day.';

  @override
  String get doubtAnswered => 'Answer';

  @override
  String get doubtAiNote =>
      'AI-written explanation. Check important facts with your book or teacher.';

  @override
  String get doubtNone => 'No doubts yet. Ask anything about your syllabus.';

  @override
  String get doubtExpertTitle => 'Ask a human expert';

  @override
  String get doubtExpertSoon =>
      'Coming soon: teachers will answer doubts here.';

  @override
  String get doubtDelete => 'Delete';

  @override
  String get doubtPrivacy =>
      'Don\'t include your name, phone number or other personal details.';

  @override
  String get premiumTitle => 'PrepOdisha Premium';

  @override
  String get premiumHeadline =>
      'Unlimited full mock tests and previous-year pattern tests';

  @override
  String get premiumF1 => 'Unlimited timed mock tests in the real exam pattern';

  @override
  String get premiumF2 => 'All 5 previous-year pattern tests per exam';

  @override
  String get premiumF3 => 'No ads';

  @override
  String get premiumF4 => 'Expert doubt answers (when launched)';

  @override
  String get premiumFree =>
      'Always free: study notes, topic practice, daily quiz, exam calendar, AI doubt answers.';

  @override
  String get premiumActive => 'Premium is active. Thank you!';

  @override
  String get premiumNotYet =>
      'Premium is not on sale yet: all features are free for now.';

  @override
  String get premiumPending =>
      'Payment pending. Premium unlocks when Google Play confirms it.';

  @override
  String get premiumRestore => 'Restore purchase';

  @override
  String get premiumTerms =>
      'Rs 49/month or Rs 399/year, billed by Google Play. Auto-renews; cancel any time in Play Store → Payments & subscriptions.';

  @override
  String get premiumMockLocked => 'Full mocks are part of Premium';

  @override
  String get premiumUnlock => 'See Premium';

  @override
  String get mePremium => 'Premium';

  @override
  String get doubtSendFailed =>
      'Could not send. You can ask one doubt per minute; please try again shortly.';

  @override
  String get deleteAccount => 'Delete my account';

  @override
  String get deleteAccountBody =>
      'Your profile, progress, test history, doubts and sign-in account will be permanently deleted within 7 days. This cannot be undone. A Premium subscription must be cancelled separately in the Play Store.';

  @override
  String get deleteAccountConfirm => 'Delete';

  @override
  String get deleteAccountDone =>
      'Deletion requested. You have been signed out.';

  @override
  String get legalPrivacy => 'Privacy policy';

  @override
  String get legalTerms => 'Terms of use';

  @override
  String get pdfOpen => 'Open PDF';

  @override
  String get pdfLoading => 'Loading the PDF…';

  @override
  String get pdfFailed =>
      'The official website did not send this PDF. Try again, or open it on the website.';

  @override
  String get openWebsite => 'Open website';

  @override
  String get evBrief => 'In short';

  @override
  String get evNoBrief =>
      'No summary yet. Read the official notice for full details.';

  @override
  String get evReadPdf => 'Read the notification (PDF)';

  @override
  String get evNoPdf => 'The PDF for this notice is not linked yet.';

  @override
  String get evApply => 'Apply on the official website';

  @override
  String get evOfficialSite => 'Official website';

  @override
  String get topicTests => 'Tests on this topic';

  @override
  String get startFullTest => 'Start full test';

  @override
  String get fullTest => 'Full test';

  @override
  String get fullTestSub => 'Whole exam pattern, with timer';

  @override
  String get homeLessons => 'Lessons';

  @override
  String get homeLessonsSub => 'Read every topic';

  @override
  String get homeTopicTests => 'Topic tests';

  @override
  String get homeTopicTestsSub => 'All question sets';

  @override
  String get homeChooseExam => 'Your exam';

  @override
  String get homeAllTopics => 'Everything in this exam';

  @override
  String get addExam => 'Add exam';

  @override
  String get listen => 'Listen';

  @override
  String get listenSub => 'Lessons and questions read aloud';

  @override
  String get listenLesson => 'Listen to this topic';

  @override
  String get listenLessons => 'Lessons';

  @override
  String get listenBoth => 'Lessons + questions';

  @override
  String get listenPlay => 'Play';

  @override
  String get listenPause => 'Pause';

  @override
  String get listenNext => 'Next topic';

  @override
  String get listenPrevious => 'Previous topic';

  @override
  String get listenSpeed => 'Speed';

  @override
  String get listenKeepOpen =>
      'Topics play one after another. Keep this screen open while you listen. Start it before you drive.';

  @override
  String get listenNoVoice =>
      'This phone has no voice for this language. In phone Settings, search for “Text-to-speech” and install the voice, or use the app in English.';

  @override
  String get listenNothing => 'Nothing to read aloud in this topic yet.';

  @override
  String get listenDone => 'You have reached the end.';

  @override
  String get notOfficial =>
      'PrepOdisha is a private study app. It is not a government app and is not linked to OSSC, OSSSC, OPSC, SSC or any other board. Always check dates on the official website.';

  @override
  String fullTestN(int n) {
    return 'Test $n';
  }

  @override
  String get pyqLoadFailed =>
      'Could not load the previous papers. Check your internet and try again.';

  @override
  String get pyqPatternLoadFailed =>
      'Could not load the pattern tests. Check your internet and try again.';

  @override
  String get pyqOfficial => 'From the exam board\'s website';

  @override
  String get pyqCopy =>
      'Copy of the real paper from a free papers site, not from the board\'s website';

  @override
  String get pyqTestNoteBoard =>
      'Real questions with the correct answers marked in the paper. Questions with pictures or unclear text are left out.';

  @override
  String get lessonContents => 'All pages of this lesson';

  @override
  String get shortNotes => 'Short notes · full lesson coming';

  @override
  String lessonNextOf(int n, int total) {
    return 'Next: page $n of $total';
  }

  @override
  String fullLesson(int n) {
    return 'Full lesson · $n pages';
  }

  @override
  String lessonPageOf(int n, int total) {
    return 'Page $n of $total';
  }

  @override
  String get lessonNextPage => 'Next page';

  @override
  String get analysisTitle => 'My analysis';

  @override
  String get analysisLoadFailed =>
      'Could not load your tests. Check your internet and try again.';

  @override
  String get analysisSub => 'Section scores, weak topics and past tests';

  @override
  String get analysisEmpty =>
      'Nothing to show yet. Take a full test, and your section scores and weak topics will appear here.';

  @override
  String get analysisTopics => 'Topics to improve';

  @override
  String get analysisHint =>
      'Less than 60% right, or marked weak by you. Tap a topic to study it.';

  @override
  String get analysisNoWeak => 'No weak topics found yet.';

  @override
  String get analysisTakeTest => 'Take a full test';

  @override
  String analysisLastTests(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'From your last $n full tests',
      one: 'From your last full test',
    );
    return '$_temp0';
  }

  @override
  String get analysisTestGone => 'This test is no longer in your recent tests.';

  @override
  String get gkTitle => 'GK & Current Affairs';

  @override
  String get gkSubtitle => 'New every day, plus the Odisha GK book';

  @override
  String get gkNews => 'Current affairs';

  @override
  String get gkDaily => 'Daily GK';

  @override
  String get gkOdisha => 'Odisha GK';

  @override
  String get gkQuiz => 'Take this day\'s quiz';

  @override
  String get gkEmpty => 'Nothing here yet. Pull down to refresh.';

  @override
  String get gkOdishaIntro =>
      'Learn Odisha chapter by chapter, from the beginning.';

  @override
  String get areaOdisha => 'Odisha';

  @override
  String get areaIndia => 'India';

  @override
  String get areaWorld => 'World';

  @override
  String get areaEconomy => 'Economy';

  @override
  String get areaScience => 'Science';

  @override
  String get areaSports => 'Sports';

  @override
  String get areaAwards => 'Awards & people';

  @override
  String gkSource(String source) {
    return 'Source: $source';
  }
}
