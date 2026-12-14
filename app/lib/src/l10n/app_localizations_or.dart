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
      'ଏପର୍ଯ୍ୟନ୍ତ କୌଣସି ଦୁର୍ବଳ ବିଷୟ ନାହିଁ। ଜାଣିବା ପାଇଁ ବିଷୟ ପରୀକ୍ଷା ଦିଅନ୍ତୁ।';

  @override
  String get keepGoing => 'ଏମିତି ଜାରି ରଖନ୍ତୁ!';

  @override
  String get keepGoingBody => 'ଧାରା ବଢ଼ାଇବା ପାଇଁ ପ୍ରତିଦିନ ଟିକେ ପଢ଼ନ୍ତୁ।';

  @override
  String get updatesTitle => 'ପରୀକ୍ଷା ଅପଡେଟ୍';

  @override
  String get updatesSoonTitle => 'ସରକାରୀ ଅପଡେଟ୍ ଶୀଘ୍ର ଆସୁଛି';

  @override
  String get updatesSoonBody =>
      'ବିଜ୍ଞପ୍ତି, ପରୀକ୍ଷା ତାରିଖ, ଆଡମିଟ କାର୍ଡ ଓ ଫଳାଫଳ, କେବଳ ସରକାରୀ ୱେବସାଇଟରୁ ଏବଂ ସର୍ବଦା ଉତ୍ସ ଲିଙ୍କ ସହିତ।';

  @override
  String get profileTitle => 'ପ୍ରୋଫାଇଲ';

  @override
  String get dailyPracticeTitle => 'ଦୈନିକ ଅଭ୍ୟାସ';
}
