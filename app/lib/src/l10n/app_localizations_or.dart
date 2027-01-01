// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Oriya (`or`).
class AppLocalizationsOr extends AppLocalizations {
  AppLocalizationsOr([String locale = 'or']) : super(locale);

  @override
  String get appTitle => 'PrepOdisha';

  @override
  String get homeTitle => 'ମୂଳପୃଷ୍ଠା';

  @override
  String get homeWelcome => 'ସ୍ୱାଗତ';

  @override
  String get homeNoExamsYet =>
      'ଏପର୍ଯ୍ୟନ୍ତ କୌଣସି ପରୀକ୍ଷା ଉପଲବ୍ଧ ନାହିଁ। ପରୀକ୍ଷା ବିଷୟବସ୍ତୁ ଆଡମିନ୍ ଦଳ ଯୋଗ କରନ୍ତି।';

  @override
  String get settingsTitle => 'ସେଟିଂସ';

  @override
  String get settingsTheme => 'ଥିମ୍';

  @override
  String get themeSystem => 'ସିଷ୍ଟମ୍ ଅନୁଯାୟୀ';

  @override
  String get themeLight => 'ଆଲୋକ';

  @override
  String get themeDark => 'ଅନ୍ଧାର';

  @override
  String get settingsLanguage => 'ଭାଷା';

  @override
  String get languageSystem => 'ଡିଭାଇସ୍ ଭାଷା';

  @override
  String get settingsBackend => 'ସର୍ଭର ସଂଯୋଗ';

  @override
  String get settingsAbout => 'ବିଷୟରେ';

  @override
  String get backendTitle => 'ସର୍ଭର ସଂଯୋଗ';

  @override
  String backendReady(String projectId) {
    return 'ପ୍ରୋଜେକ୍ଟ $projectId ସହ ସଂଯୁକ୍ତ।';
  }

  @override
  String get backendNotConfigured =>
      'ଏହି ବିଲ୍ଡରେ ସର୍ଭର ସେଟିଂସ ନାହିଁ, ତେଣୁ ସାଇନ୍-ଇନ୍ ଓ ଅନଲାଇନ୍ ବିଷୟବସ୍ତୁ ଉପଲବ୍ଧ ନାହିଁ।';

  @override
  String get backendMissingKeys => 'ଅନୁପସ୍ଥିତ ବିଲ୍ଡ ସେଟିଂସ:';

  @override
  String get backendFailed => 'ସର୍ଭର ସହ ସଂଯୋଗ ହୋଇପାରିଲା ନାହିଁ।';

  @override
  String backendErrorDetail(String error) {
    return 'ବିବରଣୀ: $error';
  }

  @override
  String get offlineBanner => 'ଅଫଲାଇନ୍: ସର୍ଭର ସେଟ୍ ହୋଇନାହିଁ';

  @override
  String aboutVersion(String version) {
    return 'ସଂସ୍କରଣ $version';
  }

  @override
  String homeWelcomeName(String name) {
    return 'ସ୍ୱାଗତ, $name';
  }

  @override
  String get signInSubtitle =>
      'ସବୁ ଡିଭାଇସରେ ଆପଣଙ୍କ ପ୍ରଗତି ସଞ୍ଚୟ କରିବାକୁ ସାଇନ୍ ଇନ୍ କରନ୍ତୁ।';

  @override
  String get signInWithGoogle => 'Google ସହ ଆଗକୁ ବଢ଼ନ୍ତୁ';

  @override
  String get signInBackendUnavailable =>
      'ଏହି ବିଲ୍ଡରେ ସର୍ଭର ସେଟିଂସ ନ ଥିବାରୁ ସାଇନ୍-ଇନ୍ ଉପଲବ୍ଧ ନାହିଁ।';

  @override
  String get signInGoogleNotConfigured =>
      'ଏହି ବିଲ୍ଡରେ Google ସାଇନ୍-ଇନ୍ ସେଟ୍ ହୋଇନାହିଁ।';

  @override
  String get signInNetworkError =>
      'ଇଣ୍ଟରନେଟ୍ ସଂଯୋଗ ନାହିଁ। ସଂଯୋଗ ଯାଞ୍ଚ କରି ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get signInFailed => 'ସାଇନ୍-ଇନ୍ ବିଫଳ ହେଲା। ଦୟାକରି ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get signOut => 'ସାଇନ୍ ଆଉଟ୍';

  @override
  String get signOutConfirmTitle => 'ଏହି ଡିଭାଇସରୁ ସାଇନ୍ ଆଉଟ୍ କରିବେ?';

  @override
  String get cancel => 'ବାତିଲ୍';

  @override
  String get homeExams => 'ପରୀକ୍ଷା';

  @override
  String get homeRecent => 'ସାମ୍ପ୍ରତିକ ଅଭ୍ୟାସ';

  @override
  String get homeNoAttempts =>
      'ଆପଣ ଏପର୍ଯ୍ୟନ୍ତ ଅଭ୍ୟାସ କରିନାହାଁନ୍ତି। ଆରମ୍ଭ କରିବାକୁ ଏକ ପରୀକ୍ଷା ବାଛନ୍ତୁ।';

  @override
  String get statQuizzes => 'କୁଇଜ୍';

  @override
  String get statQuestions => 'ପ୍ରଶ୍ନ';

  @override
  String get statAccuracy => 'ସଠିକତା';

  @override
  String get loadFailed =>
      'ଲୋଡ୍ ହୋଇପାରିଲା ନାହିଁ। ପୁଣି ଚେଷ୍ଟା ପାଇଁ ତଳକୁ ଟାଣନ୍ତୁ।';

  @override
  String get examNotFound => 'ଏହି ପରୀକ୍ଷା ଉପଲବ୍ଧ ନାହିଁ।';

  @override
  String get examNoSubjects =>
      'ଏହି ପରୀକ୍ଷା ପାଇଁ ଏପର୍ଯ୍ୟନ୍ତ କୌଣସି ବିଷୟ ପ୍ରକାଶିତ ହୋଇନାହିଁ।';

  @override
  String get topicNoSets => 'ଏପର୍ଯ୍ୟନ୍ତ କୌଣସି ଅଭ୍ୟାସ ସେଟ୍ ନାହିଁ।';

  @override
  String questionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countଟି ପ୍ରଶ୍ନ',
      one: '1ଟି ପ୍ରଶ୍ନ',
    );
    return '$_temp0';
  }

  @override
  String get premiumLocked => 'ପ୍ରିମିୟମ୍ (ଶୀଘ୍ର ଆସୁଛି)';

  @override
  String get setNotFound => 'ଏହି ଅଭ୍ୟାସ ସେଟ୍ ଉପଲବ୍ଧ ନାହିଁ।';

  @override
  String get setContentError =>
      'ଏହି ଅଭ୍ୟାସ ସେଟରେ ବିଷୟବସ୍ତୁ ତ୍ରୁଟି ଅଛି, ତେଣୁ ଖୋଲିହେବ ନାହିଁ। ଦୟାକରି ଅନ୍ୟ ଏକ ସେଟ୍ ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String questionOf(int n, int total) {
    return '$totalରୁ ପ୍ରଶ୍ନ $n';
  }

  @override
  String get correct => 'ଠିକ୍';

  @override
  String get incorrect => 'ଭୁଲ୍';

  @override
  String get previous => 'ପୂର୍ବବର୍ତ୍ତୀ';

  @override
  String get next => 'ପରବର୍ତ୍ତୀ';

  @override
  String get skip => 'ଛାଡ଼ନ୍ତୁ';

  @override
  String get finish => 'ଶେଷ କରନ୍ତୁ';

  @override
  String scoreOf(int correct, int total) {
    return '$correct/$total';
  }

  @override
  String resultBreakdown(int correct, int wrong, int skipped) {
    return '$correct ଠିକ୍ · $wrong ଭୁଲ୍ · $skipped ଛାଡ଼ିଲେ';
  }

  @override
  String get saving => 'ସଞ୍ଚୟ ହେଉଛି…';

  @override
  String get savedToHistory => 'ଆପଣଙ୍କ ଇତିହାସରେ ସଞ୍ଚୟ ହେଲା।';

  @override
  String get saveFailed => 'ଏହି ଫଳାଫଳ ସଞ୍ଚୟ ହୋଇପାରିଲା ନାହିଁ।';

  @override
  String get retry => 'ପୁଣି ଚେଷ୍ଟା';

  @override
  String get review => 'ଉତ୍ତର ସମୀକ୍ଷା';

  @override
  String get yourAnswer => 'ଆପଣଙ୍କ ଉତ୍ତର';

  @override
  String get correctAnswer => 'ଠିକ୍ ଉତ୍ତର';

  @override
  String get skipped => 'ଛାଡ଼ିଦିଆଯାଇଛି';

  @override
  String get done => 'ହେଲା';

  @override
  String get quizLeaveTitle => 'ଏହି କୁଇଜ୍ ଛାଡ଼ିବେ?';

  @override
  String get quizLeaveBody => 'ଏପର୍ଯ୍ୟନ୍ତର ଆପଣଙ୍କ ଉତ୍ତର ସଞ୍ଚୟ ହେବ ନାହିଁ।';

  @override
  String get quizLeave => 'ଛାଡ଼ନ୍ତୁ';

  @override
  String get categoryOdishaState => 'ଓଡ଼ିଶା ରାଜ୍ୟ ପରୀକ୍ଷା';

  @override
  String get categoryCentralGovt => 'କେନ୍ଦ୍ର ସରକାରୀ ଚାକିରି';

  @override
  String get categoryEntrance => 'ପ୍ରବେଶିକା ପରୀକ୍ଷା';

  @override
  String get categorySchoolBoard => 'ସ୍କୁଲ ବୋର୍ଡ';

  @override
  String get categoryOther => 'ଅନ୍ୟାନ୍ୟ ପରୀକ୍ଷା';

  @override
  String get ageTitle => 'ଆପଣଙ୍କ ଜନ୍ମ ତାରିଖ';

  @override
  String get ageBody =>
      'ଭାରତର ଶିଶୁ-ଗୋପନୀୟତା ଆଇନ ମାନିବା ପାଇଁ ଏହା ଆବଶ୍ୟକ। ପରେ ଏହା ବଦଳାଯାଇପାରିବ ନାହିଁ।';

  @override
  String get agePick => 'ଜନ୍ମ ତାରିଖ ବାଛନ୍ତୁ';

  @override
  String get ageInvalid => 'ଦୟାକରି ଏକ ବୈଧ ଜନ୍ମ ତାରିଖ ବାଛନ୍ତୁ।';

  @override
  String get continueLabel => 'ଆଗକୁ ବଢ଼ନ୍ତୁ';

  @override
  String get consentTitle => 'ପିତାମାତା ବା ଅଭିଭାବକଙ୍କ ସମ୍ମତି';

  @override
  String get consentBody =>
      'ଆପଣଙ୍କ ବୟସ 18ରୁ କମ୍। ଏହି ଆପ୍ ବ୍ୟବହାର କରିବା ପୂର୍ବରୁ ଭାରତୀୟ ଆଇନ ଅନୁଯାୟୀ ଆପଣଙ୍କ ପିତାମାତା ବା ଅଭିଭାବକଙ୍କ ସମ୍ମତି ଆବଶ୍ୟକ। ଦୟାକରି ଫୋନଟି ସେମାନଙ୍କୁ ଦିଅନ୍ତୁ।';

  @override
  String get consentParentName => 'ପିତାମାତା/ଅଭିଭାବକଙ୍କ ନାମ';

  @override
  String get consentRelation => 'ସମ୍ପର୍କ';

  @override
  String get relationParent => 'ପିତାମାତା';

  @override
  String get relationGuardian => 'ଆଇନଗତ ଅଭିଭାବକ';

  @override
  String get consentParentEmail => 'ପିତାମାତା/ଅଭିଭାବକଙ୍କ ଇମେଲ୍';

  @override
  String get consentDeclaration =>
      'ମୁଁ ଏହି ବ୍ୟବହାରକାରୀଙ୍କ ପିତାମାତା ବା ଆଇନଗତ ଅଭିଭାବକ। ସେମାନେ PrepOdisha ବ୍ୟବହାର କରିବା ଏବଂ ଏହି ଆପ୍ ପାଇଁ ସେମାନଙ୍କ ତଥ୍ୟ ପ୍ରକ୍ରିୟାକରଣ ହେବାରେ ମୁଁ ସମ୍ମତି ଦେଉଛି।';

  @override
  String get consentSubmit => 'ସମ୍ମତି ଦିଅନ୍ତୁ';

  @override
  String get consentPendingNote =>
      'ପିତାମାତାଙ୍କ ଇମେଲ୍ ଯାଞ୍ଚ ଏପର୍ଯ୍ୟନ୍ତ ଚାଲୁ ହୋଇନାହିଁ। ଏହି ଘୋଷଣା ରେକର୍ଡ ହୋଇଛି ଏବଂ ସର୍ବସାଧାରଣ ଲଞ୍ଚ ପୂର୍ବରୁ ଯାଞ୍ଚ କରାଯିବ।';

  @override
  String get fieldRequired => 'ଆବଶ୍ୟକ';

  @override
  String get emailInvalid => 'ଏକ ବୈଧ ଇମେଲ୍ ଠିକଣା ଦିଅନ୍ତୁ';

  @override
  String get saveFailedRetry =>
      'ସଞ୍ଚୟ ହୋଇପାରିଲା ନାହିଁ। ସଂଯୋଗ ଯାଞ୍ଚ କରି ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get languageName => 'ଓଡ଼ିଆ';

  @override
  String get appTagline => 'ଆପଣଙ୍କ ସମ୍ପୂର୍ଣ୍ଣ ପରୀକ୍ଷା ପ୍ରସ୍ତୁତି ସାଥୀ';

  @override
  String get langPickTitle => 'ଆପଣଙ୍କ ଭାଷା ବାଛନ୍ତୁ';

  @override
  String get langChangeLater => 'ଏହାକୁ ପରେ ସେଟିଂସରେ ବଦଳାଇପାରିବେ।';

  @override
  String get goalsTitle => 'ଆପଣ କେଉଁ ପରୀକ୍ଷା ପାଇଁ ପ୍ରସ୍ତୁତି କରୁଛନ୍ତି?';

  @override
  String get goalsSubtitle =>
      'ଗୋଟିଏ ବା ଅଧିକ ପରୀକ୍ଷା ବାଛନ୍ତୁ। ଯେକୌଣସି ସମୟରେ ବଦଳାଇପାରିବେ।';

  @override
  String get goalsDailyTime => 'ଦୈନିକ ପଢ଼ା ସମୟ';

  @override
  String minutesShort(int n) {
    return '$n ମିନିଟ';
  }

  @override
  String get goalsStart => 'ପ୍ରସ୍ତୁତି ଆରମ୍ଭ କରନ୍ତୁ';

  @override
  String goalsSelected(int count) {
    return '$countଟି ବଛାଗଲା';
  }

  @override
  String get goalsPickOne => 'ଅତି କମରେ ଗୋଟିଏ ପରୀକ୍ଷା ବାଛନ୍ତୁ।';

  @override
  String get goalsNoExams =>
      'ଏବେ କୌଣସି ପରୀକ୍ଷା ଉପଲବ୍ଧ ନାହିଁ। ଦୟାକରି କିଛି ସମୟ ପରେ ଦେଖନ୍ତୁ।';

  @override
  String get navHome => 'ମୂଳ';

  @override
  String get navStudy => 'ପଢ଼ା';

  @override
  String get navTests => 'ପରୀକ୍ଷା';

  @override
  String get navMe => 'ମୁଁ';

  @override
  String homeGreeting(String name) {
    return 'ନମସ୍କାର, $name';
  }

  @override
  String get homeGreetingNoName => 'ନମସ୍କାର';

  @override
  String get syllabusDone => 'ପାଠ୍ୟକ୍ରମ ସମ୍ପୂର୍ଣ୍ଣ';

  @override
  String topicsOf(int done, int total) {
    return '$totalଟି ମଧ୍ୟରୁ $doneଟି ବିଷୟ';
  }

  @override
  String accuracyLabel(int pct) {
    return '$pct% ସଠିକତା';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ଦିନର ଧାରା',
      one: '1 ଦିନର ଧାରା',
    );
    return '$_temp0';
  }

  @override
  String get todayPlan => 'ଆଜିର ଯୋଜନା';

  @override
  String get todayPlanSteps =>
      'ପ୍ରଥମେ ନୋଟ୍ସ ପଢ଼ନ୍ତୁ, ତା\'ପରେ ବିଷୟ ପରୀକ୍ଷା ଦିଅନ୍ତୁ।';

  @override
  String get todayAllDone =>
      'ଆଜିର ଯୋଜନା ସମ୍ପୂର୍ଣ୍ଣ। ବହୁତ ଭଲ! କାଲି ପୁଣି ଆସନ୍ତୁ।';

  @override
  String get syllabusComplete =>
      'ଆପଣ ସମ୍ପୂର୍ଣ୍ଣ ପାଠ୍ୟକ୍ରମ ଶେଷ କରିଛନ୍ତି। ଦୁର୍ବଳ ବିଷୟଗୁଡ଼ିକ ପୁନରାବୃତ୍ତି କରନ୍ତୁ।';

  @override
  String get planEmpty => 'ଏହି ପରୀକ୍ଷାର ପାଠ୍ୟକ୍ରମ ପ୍ରସ୍ତୁତ ହେଉଛି।';

  @override
  String get start => 'ଆରମ୍ଭ';

  @override
  String get quickActions => 'ଶୀଘ୍ର ପଦକ୍ଷେପ';

  @override
  String get actionStudy => 'ପଢ଼ନ୍ତୁ';

  @override
  String get actionPractice => 'ଅଭ୍ୟାସ';

  @override
  String get actionDailyQuiz => 'ଦୈନିକ କୁଇଜ';

  @override
  String get actionMock => 'ମକ୍ ଟେଷ୍ଟ';

  @override
  String get actionPapers => 'ପୂର୍ବ ପ୍ରଶ୍ନପତ୍ର';

  @override
  String get actionDoubt => 'ସନ୍ଦେହ ପଚାରନ୍ତୁ';

  @override
  String get comingSoon => 'ଶୀଘ୍ର';

  @override
  String comingSoonTitle(String feature) {
    return '$feature ଶୀଘ୍ର ଆସୁଛି';
  }

  @override
  String get comingSoonBody =>
      'ଆମେ ଏହା ତିଆରି କରୁଛୁ। ଏହା ଏକ ମାଗଣା ଆପ୍ ଅପଡେଟରେ ଆସିବ।';

  @override
  String get ok => 'ଠିକ ଅଛି';

  @override
  String get needsRevision => 'ପୁନରାବୃତ୍ତି ଦରକାର';

  @override
  String scorePct(int pct) {
    return '$pct%';
  }

  @override
  String get myExams => 'ମୋ ପରୀକ୍ଷା';

  @override
  String get changeExams => 'ପରୀକ୍ଷା ବଦଳାନ୍ତୁ';

  @override
  String dailyGoal(int n) {
    return 'ଦୈନିକ ଲକ୍ଷ୍ୟ: $n ମିନିଟ';
  }

  @override
  String chapterOf(int n, int total) {
    return 'ଅଧ୍ୟାୟ $n / $total';
  }

  @override
  String get nextChapter => 'ପରବର୍ତ୍ତୀ ଅଧ୍ୟାୟ';

  @override
  String get notesMissing =>
      'ଏହି ବିଷୟର ନୋଟ୍ସ ଲେଖାଯାଉଛି। ଆପଣ ତଥାପି ବିଷୟ ପରୀକ୍ଷା ଦେଇପାରିବେ।';

  @override
  String readMinutes(int n) {
    return '$n ମିନିଟ ପଢ଼ା';
  }

  @override
  String get aiWritten => 'AI ସାହାଯ୍ୟରେ ଲିଖିତ';

  @override
  String get markRead => 'ପଢ଼ା ହେଲା ବୋଲି ଚିହ୍ନିତ କରନ୍ତୁ';

  @override
  String get notesRead => 'ପଢ଼ା ହୋଇଛି';

  @override
  String get takeTopicTest => 'ବିଷୟ ପରୀକ୍ଷା';

  @override
  String get noTestYet => 'ଏହି ବିଷୟର ପରୀକ୍ଷା ଏବେ ନାହିଁ।';

  @override
  String get topicDone => 'ସମ୍ପୂର୍ଣ୍ଣ';

  @override
  String get topicNotFound => 'ଏହି ବିଷୟ ଉପଲବ୍ଧ ନାହିଁ।';

  @override
  String get studyNotes => 'ପଢ଼ା ନୋଟ୍ସ';

  @override
  String get practiceSets => 'ଅଭ୍ୟାସ ସେଟ୍';

  @override
  String get settingsOpen => 'ସେଟିଂସ';

  @override
  String get statStreak => 'ଧାରା';

  @override
  String get statSyllabus => 'ପାଠ୍ୟକ୍ରମ';

  @override
  String get navLearn => 'ପଢ଼ା';

  @override
  String get navPractice => 'ଅଭ୍ୟାସ';

  @override
  String get navUpdates => 'ଅପଡେଟ୍';

  @override
  String get navProfile => 'ପ୍ରୋଫାଇଲ';

  @override
  String get brandMotto => 'ଶିଖନ୍ତୁ · ଅଭ୍ୟାସ କରନ୍ତୁ · ସଫଳ ହୁଅନ୍ତୁ';

  @override
  String get homeLetsPrepare => 'ଆସନ୍ତୁ ଆଜି ପ୍ରସ୍ତୁତି କରିବା।';

  @override
  String get preparingFor => 'ଆପଣ ପ୍ରସ୍ତୁତି କରୁଛନ୍ତି';

  @override
  String get actionDailyTest => 'ଦୈନିକ ଟେଷ୍ଟ';

  @override
  String get statDayStreak => 'ଦିନର ଧାରା';

  @override
  String get statTests => 'ଟେଷ୍ଟ';

  @override
  String get learnTitle => 'ପାଠ୍ୟ ସାମଗ୍ରୀ';

  @override
  String get filterAll => 'ସବୁ';

  @override
  String subjectProgress(int count, int pct) {
    return '$countଟି ବିଷୟ · $pct% ସମ୍ପୂର୍ଣ୍ଣ';
  }

  @override
  String get practiceTitle => 'ଅଭ୍ୟାସ କେନ୍ଦ୍ର';

  @override
  String get dailyPracticeSub => 'ପ୍ରତିଦିନ ନୂଆ ପ୍ରଶ୍ନ';

  @override
  String get mockSub => 'ସମୟବଦ୍ଧ, ପ୍ରକୃତ ପରୀକ୍ଷା ଢାଞ୍ଚା';

  @override
  String get papersSub => 'ସରକାରୀ ପୂର୍ବ ପ୍ରଶ୍ନପତ୍ର';

  @override
  String get topicPractice => 'ବିଷୟଭିତ୍ତିକ ଅଭ୍ୟାସ';

  @override
  String get topicPracticeSub => 'ବିଷୟ ଅନୁସାରେ ଅଭ୍ୟାସ ସେଟ୍';

  @override
  String get weakAreas => 'ଦୁର୍ବଳ ଦିଗ';

  @override
  String get weakNone =>
      'ଏପର୍ଯ୍ୟନ୍ତ କୌଣସି ଦୁର୍ବଳ ବିଷୟ ନାହିଁ। ବିଷୟକୁ \"ମୁଁ ଏଥିରେ ଦୁର୍ବଳ\" ଚିହ୍ନିତ କରନ୍ତୁ କିମ୍ବା ଟେଷ୍ଟ ଦିଅନ୍ତୁ।';

  @override
  String get keepGoing => 'ଏମିତି ଜାରି ରଖନ୍ତୁ!';

  @override
  String get keepGoingBody => 'ଧାରା ବଢ଼ାଇବା ପାଇଁ ପ୍ରତିଦିନ ଟିକେ ପଢ଼ନ୍ତୁ।';

  @override
  String get updatesTitle => 'ପରୀକ୍ଷା ଅପଡେଟ୍';

  @override
  String get updatesSoonTitle => 'ଏପର୍ଯ୍ୟନ୍ତ କୌଣସି ନିଶ୍ଚିତ ତାରିଖ ନାହିଁ';

  @override
  String get updatesSoonBody =>
      'ଆମେ କେବଳ ସରକାରୀ ୱେବସାଇଟର ତାରିଖ ଉତ୍ସ ଲିଙ୍କ ସହିତ ଦେଖାଉ। ନୂଆ ତାରିଖ ଏଠାରେ ଓ ବିଜ୍ଞପ୍ତି ଭାବେ ଆସିବ।';

  @override
  String get profileTitle => 'ପ୍ରୋଫାଇଲ';

  @override
  String get dailyPracticeTitle => 'ଦୈନିକ ଅଭ୍ୟାସ';

  @override
  String get guideTitle => 'ପରୀକ୍ଷା ଗାଇଡ୍';

  @override
  String get guideOverview => 'ପରୀକ୍ଷା ବିଷୟରେ';

  @override
  String get guideEligibility => 'ଯୋଗ୍ୟତା';

  @override
  String get guideStages => 'ଚୟନ ପ୍ରକ୍ରିୟା';

  @override
  String get guidePattern => 'ପରୀକ୍ଷା ଢାଞ୍ଚା';

  @override
  String get guideSyllabus => 'ସମ୍ପୂର୍ଣ୍ଣ ପାଠ୍ୟକ୍ରମ';

  @override
  String get guideMissing =>
      'ଏହି ପରୀକ୍ଷାର ଗାଇଡ୍ ପ୍ରସ୍ତୁତ ହେଉଛି। ତଳେ ଥିବା ପାଠ୍ୟକ୍ରମ ପଢ଼ିପାରିବେ।';

  @override
  String get guideUnofficial =>
      'ସାର୍ବଜନୀନ ତଥ୍ୟରୁ ସଂକଳିତ। ସର୍ବଦା ସର୍ବଶେଷ ସରକାରୀ ବିଜ୍ଞପ୍ତି ଦେଖନ୍ତୁ।';

  @override
  String get guideOfficial =>
      'ସରକାରୀ ବିଜ୍ଞପ୍ତି ଅନୁଯାୟୀ। ଆବେଦନ ପୂର୍ବରୁ ସର୍ବଶେଷ ବିଜ୍ଞପ୍ତି ଦେଖନ୍ତୁ।';

  @override
  String get guideSources => 'ଉତ୍ସ';

  @override
  String get startPreparation => 'ପ୍ରସ୍ତୁତି ଆରମ୍ଭ କରନ୍ତୁ';

  @override
  String paperSummary(int questions, int marks, int minutes) {
    return '$questions ପ୍ରଶ୍ନ · $marks ମାର୍କ · $minutes ମିନିଟ୍';
  }

  @override
  String get pathTitle => 'ପ୍ରସ୍ତୁତି ପଥ';

  @override
  String pathSeries(int n) {
    return 'ସିରିଜ୍ $n';
  }

  @override
  String pathProgress(int done, int total) {
    return '$totalଟି ମଧ୍ୟରୁ $doneଟି ବିଷୟ ସମ୍ପୂର୍ଣ୍ଣ';
  }

  @override
  String get pathNotes => 'ନୋଟ୍ସ';

  @override
  String get pathPractice => 'ଅଭ୍ୟାସ';

  @override
  String get pathNext => 'ପରବର୍ତ୍ତୀ';

  @override
  String get pathHow =>
      'ପ୍ରତି ବିଷୟ: ପ୍ରଥମେ ନୋଟ୍ସ ପଢ଼ନ୍ତୁ, ତା\'ପରେ ସହଜରୁ କଠିନ ଅଭ୍ୟାସ କରନ୍ତୁ। ପ୍ରତି ସିରିଜ୍ ପରେ ଏକ ପୂର୍ଣ୍ଣ ମକ୍ ଦିଅନ୍ତୁ।';

  @override
  String get mockTitle => 'ମକ୍ ଟେଷ୍ଟ';

  @override
  String get mockStart => 'ମକ୍ ଟେଷ୍ଟ ଆରମ୍ଭ କରନ୍ତୁ';

  @override
  String mockNegative(String mark) {
    return 'ନେଗେଟିଭ୍ ମାର୍କିଂ: ପ୍ରତି ଭୁଲ ଉତ୍ତରରେ −$mark';
  }

  @override
  String get mockNoNegative => 'ନେଗେଟିଭ୍ ମାର୍କିଂ ନାହିଁ';

  @override
  String mockMarksEach(String marks) {
    return 'ପ୍ରତି ପ୍ରଶ୍ନ $marks ମାର୍କ';
  }

  @override
  String mockShort(int have, int need) {
    return 'ପ୍ରଶ୍ନ ଭଣ୍ଡାର ଏବେ ବଢ଼ୁଛି: ଏହି ମକ୍‌ରେ ପ୍ରକୃତ $needଟି ମଧ୍ୟରୁ $haveଟି ପ୍ରଶ୍ନ ଅଛି, ସମୟ ମଧ୍ୟ ସେହି ଅନୁସାରେ କମ୍।';
  }

  @override
  String mockRepeats(int n) {
    return '$nଟି ପ୍ରଶ୍ନ ଆପଣଙ୍କ ପୂର୍ବ ମକ୍‌ରୁ ପୁନରାବୃତ୍ତି (ବାକି ସବୁ ପ୍ରଶ୍ନ ଆପଣ ଦେଖିସାରିଛନ୍ତି)।';
  }

  @override
  String mockFresh(int n) {
    return 'ଆପଣ ଦେଖିନଥିବା $nଟି ପ୍ରଶ୍ନ';
  }

  @override
  String get mockUnavailable => 'ଏହି ପରୀକ୍ଷାର ମକ୍ ଟେଷ୍ଟ ଶୀଘ୍ର ଆସୁଛି।';

  @override
  String get mockEmpty => 'ମକ୍ ପାଇଁ ଭଣ୍ଡାରରେ ଏବେ ଯଥେଷ୍ଟ ପ୍ରଶ୍ନ ନାହିଁ।';

  @override
  String get mockRules =>
      'ସମୟ ଏବେଠାରୁ ଆରମ୍ଭ ହେବ, ସମୟ ସରିଲେ ଟେଷ୍ଟ ନିଜେ ଦାଖଲ ହେବ। ଦାଖଲ ପୂର୍ବରୁ ଉତ୍ତର ବଦଳାଇ ପାରିବେ ଓ ପୁନର୍ବିଚାର ପାଇଁ ଚିହ୍ନିତ କରିପାରିବେ।';

  @override
  String get mockSubmit => 'ଦାଖଲ କରନ୍ତୁ';

  @override
  String get mockSubmitTitle => 'ଟେଷ୍ଟ ଦାଖଲ କରିବେ?';

  @override
  String mockSubmitBody(int answered, int total, int marked) {
    return '$totalଟି ମଧ୍ୟରୁ $answeredଟି ଉତ୍ତର ଦିଆଯାଇଛି। ପୁନର୍ବିଚାର ପାଇଁ ଚିହ୍ନିତ: $marked।';
  }

  @override
  String get mockMark => 'ପୁନର୍ବିଚାର ପାଇଁ ଚିହ୍ନିତ';

  @override
  String get mockUnmark => 'ଚିହ୍ନ ହଟାନ୍ତୁ';

  @override
  String get mockClear => 'ସଫା କରନ୍ତୁ';

  @override
  String get mockPalette => 'ପ୍ରଶ୍ନ ତାଲିକା';

  @override
  String get mockTimeUp => 'ସମୟ ସରିଗଲା। ଆପଣଙ୍କ ଟେଷ୍ଟ ଦାଖଲ ହେଲା।';

  @override
  String mockScore(String score, String max) {
    return '$score / $max';
  }

  @override
  String get mockAnalysis => 'ବିଭାଗ ବିଶ୍ଳେଷଣ';

  @override
  String mockAccuracy(int pct) {
    return 'ସଠିକତା $pct%';
  }

  @override
  String mockTimeTaken(String time) {
    return 'ନିଆଯାଇଥିବା ସମୟ: $time';
  }

  @override
  String get mockHistory => 'ଆପଣଙ୍କ ପୂର୍ବ ମକ୍';

  @override
  String get mockLeaveBody => 'ଏବେ ଛାଡ଼ିଲେ ସ୍କୋର ସେଭ୍ ନହୋଇ ଟେଷ୍ଟ ଶେଷ ହେବ।';

  @override
  String mockSectionOf(int n, String name) {
    return 'ବିଭାଗ $n: $name';
  }

  @override
  String get palAnswered => 'ଉତ୍ତର ଦିଆଯାଇଛି';

  @override
  String get palNotAnswered => 'ଉତ୍ତର ଦିଆଯାଇନି';

  @override
  String get palNotVisited => 'ଦେଖାଯାଇନି';

  @override
  String get palMarked => 'ପୁନର୍ବିଚାର ପାଇଁ ଚିହ୍ନିତ';

  @override
  String get timedMode => 'ସମୟ ସୀମା ମୋଡ୍';

  @override
  String timedOn(int minutes) {
    return 'ଟାଇମର୍: ଏହି ସେଟ୍ ପାଇଁ $minutes ମିନିଟ୍';
  }

  @override
  String get levelEasy => 'ସହଜ';

  @override
  String get levelMedium => 'ମଧ୍ୟମ';

  @override
  String get levelHard => 'କଠିନ';

  @override
  String get practiceTimer => 'ପରୀକ୍ଷା ଗତି ଟାଇମର (ପ୍ରତି ପ୍ରଶ୍ନ ୧ ମିନିଟ)';

  @override
  String get pyqTitle => 'ପୂର୍ବ ପ୍ରଶ୍ନପତ୍ର';

  @override
  String get pyqOfficialHeader => 'ପ୍ରକୃତ ପୂର୍ବ ପ୍ରଶ୍ନପତ୍ର';

  @override
  String get pyqOfficialNote =>
      'ପୂର୍ବ ପରୀକ୍ଷାର ପ୍ରକୃତ ପ୍ରଶ୍ନପତ୍ର। ଏହି ଆପ୍ ଭିତରେ ଖୋଲିବ।';

  @override
  String get pyqPaper => 'ପ୍ରଶ୍ନପତ୍ର';

  @override
  String get pyqKey => 'ଉତ୍ତର ସୂଚୀ';

  @override
  String get pyqTakeTest => 'ଟେଷ୍ଟ ଦିଅନ୍ତୁ';

  @override
  String get pyqTestNote =>
      'ଏହି ପ୍ରଶ୍ନପତ୍ରର ପ୍ରକୃତ ପ୍ରଶ୍ନ। ଉତ୍ତର AI ବାହାର କରିଛି, ବୋର୍ଡ ଦେଇନାହିଁ। ଅନିଶ୍ଚିତ ଉତ୍ତର ଥିବା ପ୍ରଶ୍ନ ବାଦ ଦିଆଯାଇଛି।';

  @override
  String get pyqSource => 'ସରକାରୀ ପୃଷ୍ଠା';

  @override
  String get pyqNotPublished => 'ସରକାରୀ ଭାବେ ପ୍ରକାଶିତ ହୋଇନାହିଁ';

  @override
  String get pyqNotFound => 'ସରକାରୀ ସାଇଟରେ ଏପର୍ଯ୍ୟନ୍ତ ମିଳିନାହିଁ';

  @override
  String get pyqNone =>
      'ଏହି ପରୀକ୍ଷାର ପ୍ରକୃତ ପ୍ରଶ୍ନପତ୍ର ଏପର୍ଯ୍ୟନ୍ତ ମିଳିନାହିଁ। ଉପରର ପୂର୍ଣ୍ଣ ଟେଷ୍ଟ ଦିଅନ୍ତୁ: ସେହି ଢାଞ୍ଚା, ସମୟ ଓ ମାର୍କିଂ।';

  @override
  String pyqChecked(String date) {
    return '$date ରେ ଯାଞ୍ଚ';
  }

  @override
  String get practicePaperHeader => 'PrepOdisha ର ଅଭ୍ୟାସ ପ୍ରଶ୍ନପତ୍ର';

  @override
  String get practicePaperNote =>
      'ପରୀକ୍ଷାର ଢାଞ୍ଚାରେ PrepOdisha ଲେଖିଥିବା ପୂର୍ଣ୍ଣ ପ୍ରଶ୍ନପତ୍ର। ଏଗୁଡ଼ିକ ପ୍ରକୃତ ପୂର୍ବ ପ୍ରଶ୍ନପତ୍ର ନୁହେଁ।';

  @override
  String get pyqPatternHeader => 'ପୂର୍ବ ବର୍ଷର ଢାଞ୍ଚାରେ ଅଭ୍ୟାସ';

  @override
  String get pyqPatternNote =>
      'ସରକାରୀ ଢାଞ୍ଚା, ସମୟ ଓ ମାର୍କିଂରେ ପୂର୍ଣ୍ଣ ଟେଷ୍ଟ। ପ୍ରଶ୍ନଗୁଡ଼ିକ ନୂଆ (PrepOdisha ପାଇଁ ଲେଖା), ପ୍ରକୃତ ପୂର୍ବ ପ୍ରଶ୍ନପତ୍ର ନୁହେଁ।';

  @override
  String pyqPatternTest(int n) {
    return 'ଢାଞ୍ଚା ଟେଷ୍ଟ $n';
  }

  @override
  String get pyqPatternLabel => 'ପ୍ରକୃତ ପୂର୍ବ ପ୍ରଶ୍ନପତ୍ର ନୁହେଁ';

  @override
  String get pyqNoPattern => 'ପରୀକ୍ଷା ଗାଇଡ ପ୍ରସ୍ତୁତ ହେଲେ ଢାଞ୍ଚା ଟେଷ୍ଟ ଦେଖାଯିବ।';

  @override
  String get pyqOpenFailed => 'ଲିଙ୍କ ଖୋଲିହେଲା ନାହିଁ';

  @override
  String get evNotification => 'ବିଜ୍ଞପ୍ତି';

  @override
  String get evLastDate => 'ଶେଷ ତାରିଖ';

  @override
  String get evExam => 'ପରୀକ୍ଷା';

  @override
  String get evAdmitCard => 'ଆଡମିଟ କାର୍ଡ';

  @override
  String get evResult => 'ଫଳାଫଳ';

  @override
  String get evToday => 'ଆଜି';

  @override
  String evInDays(int n) {
    return '$n ଦିନ ପରେ';
  }

  @override
  String evDaysAgo(int n) {
    return '$n ଦିନ ପୂର୍ବରୁ';
  }

  @override
  String get evSource => 'ସରକାରୀ ଉତ୍ସ';

  @override
  String get updatesPushNote =>
      'ଆପଣଙ୍କ ପରୀକ୍ଷା ପାଇଁ ନୂଆ ତାରିଖ ପ୍ରକାଶ ହେଲେ ବିଜ୍ଞପ୍ତି ପାଇବେ।';

  @override
  String get markWeak => 'ମୁଁ ଏଥିରେ ଦୁର୍ବଳ';

  @override
  String get unmarkWeak => 'ଦୁର୍ବଳ ବିଷୟରୁ ହଟାନ୍ତୁ';

  @override
  String get markedWeakSnack => 'ଅଧିକ ଅଭ୍ୟାସ ପାଇଁ ଦୁର୍ବଳ ବିଷୟରେ ଯୋଡ଼ାଗଲା';

  @override
  String get doubtTitle => 'ସନ୍ଦେହ ପଚାରନ୍ତୁ';

  @override
  String get doubtSub => 'ଯେକୌଣସି ପାଠ ପ୍ରଶ୍ନର ବ୍ୟାଖ୍ୟା ପାଆନ୍ତୁ';

  @override
  String get doubtHint =>
      'ଆପଣଙ୍କ ପ୍ରଶ୍ନ ଲେଖନ୍ତୁ (ଯେପରି ୨ ବର୍ଷର ଚକ୍ରବୃଦ୍ଧି ସୁଧ କିପରି ବାହାର କରିବି?)';

  @override
  String get doubtTopicHint => 'ବିଷୟ (ଇଚ୍ଛାଧୀନ)';

  @override
  String get doubtSend => 'ପଠାନ୍ତୁ';

  @override
  String get doubtTooShort => 'ଅତି କମରେ ୫ ଅକ୍ଷର ଲେଖନ୍ତୁ (ସର୍ବାଧିକ ୧୦୦୦)।';

  @override
  String get doubtWaiting => 'ଉତ୍ତର ଅପେକ୍ଷାରେ: AI ବ୍ୟାଖ୍ୟା ଦିନକୁ ଥରେ ଯୋଡ଼ାଯାଏ।';

  @override
  String get doubtAnswered => 'ଉତ୍ତର';

  @override
  String get doubtAiNote =>
      'AI ଲିଖିତ ବ୍ୟାଖ୍ୟା। ଗୁରୁତ୍ୱପୂର୍ଣ୍ଣ ତଥ୍ୟ ବହି କିମ୍ବା ଶିକ୍ଷକଙ୍କ ସହ ମିଳାନ୍ତୁ।';

  @override
  String get doubtNone =>
      'ଏପର୍ଯ୍ୟନ୍ତ କୌଣସି ସନ୍ଦେହ ନାହିଁ। ପାଠ୍ୟକ୍ରମ ବିଷୟରେ ଯାହା ବି ପଚାରନ୍ତୁ।';

  @override
  String get doubtExpertTitle => 'ବିଶେଷଜ୍ଞଙ୍କୁ ପଚାରନ୍ତୁ';

  @override
  String get doubtExpertSoon => 'ଶୀଘ୍ର ଆସୁଛି: ଶିକ୍ଷକମାନେ ଏଠାରେ ଉତ୍ତର ଦେବେ।';

  @override
  String get doubtDelete => 'ବିଲୋପ';

  @override
  String get doubtPrivacy =>
      'ନିଜ ନାମ, ଫୋନ ନମ୍ବର କିମ୍ବା ବ୍ୟକ୍ତିଗତ ତଥ୍ୟ ଲେଖନ୍ତୁ ନାହିଁ।';

  @override
  String get premiumTitle => 'PrepOdisha ପ୍ରିମିୟମ୍';

  @override
  String get premiumHeadline =>
      'ଅସୀମିତ ପୂର୍ଣ୍ଣ ମକ୍ ଟେଷ୍ଟ ଓ ପୂର୍ବ ବର୍ଷ ଢାଞ୍ଚା ଟେଷ୍ଟ';

  @override
  String get premiumF1 => 'ପ୍ରକୃତ ପରୀକ୍ଷା ଢାଞ୍ଚାରେ ଅସୀମିତ ସମୟବଦ୍ଧ ମକ୍ ଟେଷ୍ଟ';

  @override
  String get premiumF2 => 'ପ୍ରତି ପରୀକ୍ଷାର ସମସ୍ତ ୫ଟି ପୂର୍ବ ବର୍ଷ ଢାଞ୍ଚା ଟେଷ୍ଟ';

  @override
  String get premiumF3 => 'ବିଜ୍ଞାପନ ନାହିଁ';

  @override
  String get premiumF4 => 'ବିଶେଷଜ୍ଞଙ୍କ ସନ୍ଦେହ ଉତ୍ତର (ଆରମ୍ଭ ହେଲେ)';

  @override
  String get premiumFree =>
      'ସର୍ବଦା ମାଗଣା: ପାଠ ନୋଟ୍, ବିଷୟ ଅଭ୍ୟାସ, ଦୈନିକ କୁଇଜ୍, ପରୀକ୍ଷା କ୍ୟାଲେଣ୍ଡର, AI ସନ୍ଦେହ ଉତ୍ତର।';

  @override
  String get premiumActive => 'ପ୍ରିମିୟମ୍ ସକ୍ରିୟ। ଧନ୍ୟବାଦ!';

  @override
  String get premiumNotYet =>
      'ପ୍ରିମିୟମ୍ ଏପର୍ଯ୍ୟନ୍ତ ବିକ୍ରି ହେଉନାହିଁ: ବର୍ତ୍ତମାନ ସବୁ ମାଗଣା।';

  @override
  String get premiumPending =>
      'ପେମେଣ୍ଟ ଅପେକ୍ଷାରେ। Google Play ନିଶ୍ଚିତ କଲେ ପ୍ରିମିୟମ୍ ଖୋଲିବ।';

  @override
  String get premiumRestore => 'କ୍ରୟ ପୁନଃସ୍ଥାପନ';

  @override
  String get premiumTerms =>
      'ମାସିକ Rs 49 କିମ୍ବା ବାର୍ଷିକ Rs 399, Google Play ଦ୍ୱାରା। ସ୍ୱତଃ ନବୀକରଣ; Play Store → Payments & subscriptions ରେ ଯେକୌଣସି ସମୟରେ ବାତିଲ କରନ୍ତୁ।';

  @override
  String get premiumMockLocked => 'ପୂର୍ଣ୍ଣ ମକ୍ ପ୍ରିମିୟମ୍ର ଅଂଶ';

  @override
  String get premiumUnlock => 'ପ୍ରିମିୟମ୍ ଦେଖନ୍ତୁ';

  @override
  String get mePremium => 'ପ୍ରିମିୟମ୍';

  @override
  String get doubtSendFailed =>
      'ପଠାଯାଇପାରିଲା ନାହିଁ। ମିନିଟରେ ଗୋଟିଏ ସନ୍ଦେହ ପଚାରିପାରିବେ; ଟିକେ ପରେ ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get deleteAccount => 'ମୋ ଆକାଉଣ୍ଟ ବିଲୋପ କରନ୍ତୁ';

  @override
  String get deleteAccountBody =>
      'ଆପଣଙ୍କ ପ୍ରୋଫାଇଲ, ପ୍ରଗତି, ଟେଷ୍ଟ ଇତିହାସ, ସନ୍ଦେହ ଓ ସାଇନ-ଇନ ଆକାଉଣ୍ଟ ୭ ଦିନ ମଧ୍ୟରେ ସ୍ଥାୟୀ ଭାବେ ବିଲୋପ ହେବ। ଏହାକୁ ଫେରାଇ ହେବ ନାହିଁ। ପ୍ରିମିୟମ୍ ସବସ୍କ୍ରିପସନ Play Store ରେ ଅଲଗା ଭାବେ ବାତିଲ କରନ୍ତୁ।';

  @override
  String get deleteAccountConfirm => 'ବିଲୋପ';

  @override
  String get deleteAccountDone => 'ବିଲୋପ ଅନୁରୋଧ ହେଲା। ଆପଣ ସାଇନ ଆଉଟ ହୋଇଛନ୍ତି।';

  @override
  String get legalPrivacy => 'ଗୋପନୀୟତା ନୀତି';

  @override
  String get legalTerms => 'ବ୍ୟବହାର ସର୍ତ୍ତାବଳୀ';

  @override
  String get pdfOpen => 'PDF ଖୋଲନ୍ତୁ';

  @override
  String get pdfLoading => 'PDF ଆସୁଛି…';

  @override
  String get pdfFailed =>
      'ସରକାରୀ ୱେବସାଇଟ୍ ଏହି PDF ଦେଲା ନାହିଁ। ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ କିମ୍ବା ୱେବସାଇଟରେ ଖୋଲନ୍ତୁ।';

  @override
  String get openWebsite => 'ୱେବସାଇଟ୍ ଖୋଲନ୍ତୁ';

  @override
  String get evBrief => 'ସଂକ୍ଷେପରେ';

  @override
  String get evNoBrief =>
      'ସାରାଂଶ ଏପର୍ଯ୍ୟନ୍ତ ନାହିଁ। ପୂର୍ଣ୍ଣ ବିବରଣୀ ପାଇଁ ସରକାରୀ ବିଜ୍ଞପ୍ତି ପଢ଼ନ୍ତୁ।';

  @override
  String get evReadPdf => 'ବିଜ୍ଞପ୍ତି ପଢ଼ନ୍ତୁ (PDF)';

  @override
  String get evNoPdf => 'ଏହି ବିଜ୍ଞପ୍ତିର PDF ଏପର୍ଯ୍ୟନ୍ତ ଯୋଡ଼ା ହୋଇନାହିଁ।';

  @override
  String get evApply => 'ସରକାରୀ ୱେବସାଇଟରେ ଆବେଦନ କରନ୍ତୁ';

  @override
  String get evOfficialSite => 'ସରକାରୀ ୱେବସାଇଟ୍';

  @override
  String get topicTests => 'ଏହି ବିଷୟର ଟେଷ୍ଟ';

  @override
  String get startFullTest => 'ପୂର୍ଣ୍ଣ ଟେଷ୍ଟ ଆରମ୍ଭ କରନ୍ତୁ';

  @override
  String get fullTest => 'ପୂର୍ଣ୍ଣ ଟେଷ୍ଟ';

  @override
  String get fullTestSub => 'ପୂରା ପରୀକ୍ଷା ଢାଞ୍ଚା, ସମୟ ସହ';

  @override
  String get homeLessons => 'ପାଠ';

  @override
  String get homeLessonsSub => 'ସବୁ ବିଷୟ ପଢ଼ନ୍ତୁ';

  @override
  String get homeTopicTests => 'ବିଷୟ ଟେଷ୍ଟ';

  @override
  String get homeTopicTestsSub => 'ସବୁ ପ୍ରଶ୍ନ ସେଟ୍';

  @override
  String get homeChooseExam => 'ଆପଣଙ୍କ ପରୀକ୍ଷା';

  @override
  String get homeAllTopics => 'ଏହି ପରୀକ୍ଷାର ସବୁ ବିଷୟ';

  @override
  String get addExam => 'ପରୀକ୍ଷା ଯୋଡ଼ନ୍ତୁ';

  @override
  String get listen => 'ଶୁଣନ୍ତୁ';

  @override
  String get listenSub => 'ପାଠ ଓ ପ୍ରଶ୍ନ ଶୁଣନ୍ତୁ';

  @override
  String get listenLesson => 'ଏହି ବିଷୟ ଶୁଣନ୍ତୁ';

  @override
  String get listenLessons => 'ପାଠ';

  @override
  String get listenBoth => 'ପାଠ + ପ୍ରଶ୍ନ';

  @override
  String get listenPlay => 'ଚଲାନ୍ତୁ';

  @override
  String get listenPause => 'ବିରତି';

  @override
  String get listenNext => 'ପରବର୍ତ୍ତୀ ବିଷୟ';

  @override
  String get listenPrevious => 'ପୂର୍ବ ବିଷୟ';

  @override
  String get listenSpeed => 'ଗତି';

  @override
  String get listenKeepOpen =>
      'ବିଷୟଗୁଡ଼ିକ ଗୋଟିଏ ପରେ ଗୋଟିଏ ଚାଲିବ। ଶୁଣିବା ସମୟରେ ଏହି ସ୍କ୍ରିନ୍ ଖୋଲା ରଖନ୍ତୁ। ଗାଡ଼ି ଚଲାଇବା ପୂର୍ବରୁ ଆରମ୍ଭ କରନ୍ତୁ।';

  @override
  String get listenNoVoice =>
      'ଏହି ଫୋନରେ ଏହି ଭାଷାର ସ୍ୱର ନାହିଁ। ଫୋନ Settings ରେ “Text-to-speech” ଖୋଜି ସ୍ୱର ଇନଷ୍ଟଲ କରନ୍ତୁ, କିମ୍ବା ଆପ୍ ଇଂରାଜୀରେ ବ୍ୟବହାର କରନ୍ତୁ।';

  @override
  String get listenNothing => 'ଏହି ବିଷୟରେ ଶୁଣିବା ପାଇଁ ଏପର୍ଯ୍ୟନ୍ତ କିଛି ନାହିଁ।';

  @override
  String get listenDone => 'ଆପଣ ଶେଷରେ ପହଞ୍ଚିଛନ୍ତି।';

  @override
  String get notOfficial =>
      'PrepOdisha ଏକ ଘରୋଇ ପଢ଼ା ଆପ୍। ଏହା ସରକାରୀ ଆପ୍ ନୁହେଁ ଏବଂ OSSC, OSSSC, OPSC, SSC କିମ୍ବା ଅନ୍ୟ କୌଣସି ବୋର୍ଡ ସହ ଜଡ଼ିତ ନୁହେଁ। ତାରିଖ ସରକାରୀ ୱେବସାଇଟରେ ଯାଞ୍ଚ କରନ୍ତୁ।';

  @override
  String fullTestN(int n) {
    return 'ଟେଷ୍ଟ $n';
  }

  @override
  String get pyqLoadFailed =>
      'ପୂର୍ବ ପ୍ରଶ୍ନପତ୍ର ଲୋଡ୍ ହେଲା ନାହିଁ। ଇଣ୍ଟରନେଟ୍ ଦେଖି ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get pyqPatternLoadFailed =>
      'ଢାଞ୍ଚା ଟେଷ୍ଟ ଲୋଡ୍ ହେଲା ନାହିଁ। ଇଣ୍ଟରନେଟ୍ ଦେଖି ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get pyqOfficial => 'ପରୀକ୍ଷା ବୋର୍ଡର ୱେବସାଇଟରୁ';

  @override
  String get pyqCopy =>
      'ପ୍ରକୃତ ପ୍ରଶ୍ନପତ୍ରର ନକଲ, ଏକ ମାଗଣା ସାଇଟରୁ; ବୋର୍ଡର ୱେବସାଇଟରୁ ନୁହେଁ';

  @override
  String get pyqTestNoteBoard =>
      'ପ୍ରକୃତ ପ୍ରଶ୍ନ, ପ୍ରଶ୍ନପତ୍ରରେ ଚିହ୍ନିତ ଠିକ୍ ଉତ୍ତର ସହ। ଚିତ୍ର ଥିବା ବା ଅସ୍ପଷ୍ଟ ପ୍ରଶ୍ନ ବାଦ ଦିଆଯାଇଛି।';

  @override
  String get lessonContents => 'ଏହି ପାଠର ସବୁ ପୃଷ୍ଠା';

  @override
  String get shortNotes => 'ସଂକ୍ଷିପ୍ତ ନୋଟ୍ · ପୂର୍ଣ୍ଣ ପାଠ ଆସୁଛି';

  @override
  String lessonNextOf(int n, int total) {
    return 'ପରବର୍ତ୍ତୀ: ପୃଷ୍ଠା $n / $total';
  }

  @override
  String fullLesson(int n) {
    return 'ପୂର୍ଣ୍ଣ ପାଠ · $n ପୃଷ୍ଠା';
  }

  @override
  String lessonPageOf(int n, int total) {
    return 'ପୃଷ୍ଠା $n / $total';
  }

  @override
  String get lessonNextPage => 'ପରବର୍ତ୍ତୀ ପୃଷ୍ଠା';

  @override
  String get analysisTitle => 'ମୋର ବିଶ୍ଳେଷଣ';

  @override
  String get analysisLoadFailed =>
      'ଆପଣଙ୍କ ଟେଷ୍ଟ ଲୋଡ୍ ହୋଇପାରିଲା ନାହିଁ। ଇଣ୍ଟରନେଟ୍ ଯାଞ୍ଚ କରି ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get analysisSub => 'ବିଭାଗ ଅନୁସାରେ ସ୍କୋର, ଦୁର୍ବଳ ବିଷୟ ଓ ପୂର୍ବ ଟେଷ୍ଟ';

  @override
  String get analysisEmpty =>
      'ଏପର୍ଯ୍ୟନ୍ତ କିଛି ନାହିଁ। ଗୋଟିଏ ପୂର୍ଣ୍ଣ ଟେଷ୍ଟ ଦିଅନ୍ତୁ, ଆପଣଙ୍କ ବିଭାଗ ସ୍କୋର ଓ ଦୁର୍ବଳ ବିଷୟ ଏଠାରେ ଦେଖାଯିବ।';

  @override
  String get analysisTopics => 'ସୁଧାରିବାକୁ ଥିବା ବିଷୟ';

  @override
  String get analysisHint =>
      '60% ରୁ କମ୍ ଠିକ୍, କିମ୍ବା ଆପଣ ଦୁର୍ବଳ ଚିହ୍ନିତ କରିଛନ୍ତି। ପଢ଼ିବାକୁ ବିଷୟ ଉପରେ ଟାପ୍ କରନ୍ତୁ।';

  @override
  String get analysisNoWeak => 'ଏପର୍ଯ୍ୟନ୍ତ କୌଣସି ଦୁର୍ବଳ ବିଷୟ ମିଳିନାହିଁ।';

  @override
  String get analysisTakeTest => 'ପୂର୍ଣ୍ଣ ଟେଷ୍ଟ ଦିଅନ୍ତୁ';

  @override
  String analysisLastTests(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ଆପଣଙ୍କ ଶେଷ $nଟି ପୂର୍ଣ୍ଣ ଟେଷ୍ଟରୁ',
      one: 'ଆପଣଙ୍କ ଶେଷ ପୂର୍ଣ୍ଣ ଟେଷ୍ଟରୁ',
    );
    return '$_temp0';
  }

  @override
  String get analysisTestGone =>
      'ଏହି ଟେଷ୍ଟ ଆଉ ଆପଣଙ୍କ ସାମ୍ପ୍ରତିକ ଟେଷ୍ଟ ତାଲିକାରେ ନାହିଁ।';

  @override
  String get gkTitle => 'ଜିକେ ଓ ସାମ୍ପ୍ରତିକ ଘଟଣା';

  @override
  String get gkSubtitle => 'ପ୍ରତିଦିନ ନୂଆ, ସହ ଓଡ଼ିଶା ଜିକେ ବହି';

  @override
  String get gkNews => 'ସାମ୍ପ୍ରତିକ ଘଟଣା';

  @override
  String get gkDaily => 'ଦୈନିକ ଜିକେ';

  @override
  String get gkOdisha => 'ଓଡ଼ିଶା ଜିକେ';

  @override
  String get gkQuiz => 'ଏହି ଦିନର କୁଇଜ୍ ଦିଅନ୍ତୁ';

  @override
  String get gkEmpty => 'ଏଠାରେ ଏପର୍ଯ୍ୟନ୍ତ କିଛି ନାହିଁ। ତଳକୁ ଟାଣି ପୁଣି ଦେଖନ୍ତୁ।';

  @override
  String get gkOdishaIntro =>
      'ଓଡ଼ିଶା ବିଷୟରେ ଆରମ୍ଭରୁ, ଅଧ୍ୟାୟ ଅଧ୍ୟାୟ କରି ପଢ଼ନ୍ତୁ।';

  @override
  String get areaOdisha => 'ଓଡ଼ିଶା';

  @override
  String get areaIndia => 'ଭାରତ';

  @override
  String get areaWorld => 'ବିଶ୍ୱ';

  @override
  String get areaEconomy => 'ଅର୍ଥନୀତି';

  @override
  String get areaScience => 'ବିଜ୍ଞାନ';

  @override
  String get areaSports => 'କ୍ରୀଡ଼ା';

  @override
  String get areaAwards => 'ପୁରସ୍କାର ଓ ବ୍ୟକ୍ତି';

  @override
  String gkSource(String source) {
    return 'ଉତ୍ସ: $source';
  }
}
