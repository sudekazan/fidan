// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Fidan';

  @override
  String get slogan => 'Grow your focus.';

  @override
  String get tabFocus => 'Focus';

  @override
  String get tabForest => 'Forest';

  @override
  String get tabStats => 'Stats';

  @override
  String get tabProfile => 'Profile';

  @override
  String get start => 'Start focusing';

  @override
  String get giveUp => 'Give up';

  @override
  String get giveUpKeep => 'Keep going';

  @override
  String leaveWarning(int n) {
    return 'Your tree is about to wither — come back within $n seconds.';
  }

  @override
  String get streakLost => 'Today is the best day to start a new streak.';

  @override
  String get breakShort => 'Short break';

  @override
  String get breakTitle => 'Stretch, sip some water';

  @override
  String get focusDoneNotif => 'Your tree has grown! Time for a break?';

  @override
  String get breakDoneNotif => 'Break\'s over. Plant another tree?';

  @override
  String get dailyReminder => 'How about adding a tree to your forest today?';

  @override
  String streakReminder(int n) {
    return 'Keep your $n-day streak alive — 25 minutes is enough.';
  }

  @override
  String get backupPrompt => 'Don\'t lose your forest — back it up.';

  @override
  String get creatureNew => 'A butterfly joined your forest!';

  @override
  String get shieldText => 'Your tree is growing. See you soon.';

  @override
  String get coachLimit => 'Your coach will be ready again tomorrow.';

  @override
  String get saveError =>
      'We couldn\'t save your session. Retrying — your data is safe.';

  @override
  String get treePine => 'Pine';

  @override
  String get treeOlive => 'Olive';

  @override
  String get treePlane => 'Plane Tree';

  @override
  String get treeLinden => 'Linden';

  @override
  String get treeCedar => 'Cedar';

  @override
  String get treeOak => 'Oak';

  @override
  String get treeCherry => 'Cherry';

  @override
  String get treeJudas => 'Judas Tree';

  @override
  String get levelSeed => 'Seed';

  @override
  String get levelSprout => 'Sprout';

  @override
  String get levelSapling => 'Sapling';

  @override
  String get levelTree => 'Tree';

  @override
  String get levelGrove => 'Grove';

  @override
  String get levelForest => 'Forest';

  @override
  String get badgeFirstTree => 'First Sapling';

  @override
  String get badgeEarlyBird => 'Early Bird';

  @override
  String get badgeNightOwl => 'Night Owl';

  @override
  String get badgeStreak3 => '3-Day Streak';

  @override
  String get badgeStreak7 => 'Weekly Streak';

  @override
  String get badgeStreak30 => 'Monthly Streak';

  @override
  String get badgeStreak100 => '100 Days';

  @override
  String get badgeMarathon => 'Marathon';

  @override
  String get badgeFullCycle => 'Full Cycle';

  @override
  String get badgeLoyal => 'Loyal';

  @override
  String get badgeHours10 => '10 Hours';

  @override
  String get badgeHours100 => '100 Hours';

  @override
  String get badgeGrove => 'Grove';

  @override
  String get badgeCollector => 'Collector';

  @override
  String get today => 'Today';

  @override
  String minutes(int n) {
    return '$n min';
  }

  @override
  String hoursMinutes(int h, String m) {
    return '$h h $m min';
  }

  @override
  String dailyGoal(int done, int goal) {
    return 'Daily goal $done / $goal min';
  }

  @override
  String streakDays(int n) {
    return '$n-day streak';
  }

  @override
  String coinsA11y(int n) {
    return '$n coins';
  }

  @override
  String get custom => 'Custom';

  @override
  String get modePomodoro => 'Pomodoro';

  @override
  String get modeStopwatch => 'Stopwatch';

  @override
  String get chooseTree => 'Choose a tree';

  @override
  String get randomTree => 'Random';

  @override
  String unlockFor(int price) {
    return 'Unlock for $price coins';
  }

  @override
  String get chooseTag => 'Choose a tag';

  @override
  String get noTag => 'No tag';

  @override
  String get newTag => 'New tag';

  @override
  String get editTag => 'Edit tag';

  @override
  String get tagName => 'Name';

  @override
  String get tagColor => 'Color';

  @override
  String get save => 'Save';

  @override
  String get deleteTag => 'Delete tag';

  @override
  String get tagDeleted => 'Tag deleted';

  @override
  String get undo => 'Undo';

  @override
  String get tagStudy => 'Study';

  @override
  String get tagWork => 'Work';

  @override
  String get tagReading => 'Reading';

  @override
  String get focusDuration => 'Focus duration';

  @override
  String setMinutes(int n) {
    return 'Set $n min';
  }

  @override
  String startA11y(int minutes, String tag) {
    return 'Start focusing, $minutes minutes, $tag';
  }

  @override
  String focusOf(int n, int total) {
    return 'Focus $n of $total';
  }

  @override
  String get lockNote => 'Locking your phone is fine. Leaving the app is not.';

  @override
  String get finish => 'Finish';

  @override
  String minutesLeftA11y(int n) {
    return '$n minutes left';
  }

  @override
  String minutesElapsedA11y(int n) {
    return '$n minutes';
  }

  @override
  String focusMinutesDone(int n) {
    return '$n minutes of focus';
  }

  @override
  String coinsEarned(int n) {
    return '+$n coins';
  }

  @override
  String newBadge(String name) {
    return 'New badge: $name';
  }

  @override
  String levelUp(int n, String title) {
    return 'You reached level $n: $title';
  }

  @override
  String startBreakMinutes(int n) {
    return 'Start $n-min break';
  }

  @override
  String get skipBreak => 'Skip break';

  @override
  String breakStartsIn(int n) {
    return 'Break starts in $n';
  }

  @override
  String get noTreeTitle => 'Saved to your stats';

  @override
  String leftAppReason(int n) {
    return 'You left the app for more than $n seconds.';
  }

  @override
  String get leftAppReasonNow => 'You left the app during focus.';

  @override
  String get breakLong => 'Long break';

  @override
  String get breathe => 'Breathe';

  @override
  String upNext(int n, int total) {
    return 'Up next: Focus $n of $total';
  }

  @override
  String get endBreak => 'End break';

  @override
  String get startNextFocus => 'Start next focus';

  @override
  String get comingSoon => 'This screen is coming soon.';

  @override
  String get notNow => 'Not now';

  @override
  String get leaveWarningNow => 'Your tree is about to wither — come back now.';

  @override
  String get notifPrimerTitle => 'Want us to let you know when a session ends?';

  @override
  String get notifPrimerYes => 'Yes, notify me';

  @override
  String get periodDay => 'Day';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodYear => 'Year';

  @override
  String get previousPeriod => 'Previous period';

  @override
  String get nextPeriod => 'Next period';

  @override
  String get statPlanted => 'Trees planted';

  @override
  String get statWithered => 'Withered';

  @override
  String get statFocusTime => 'Focus time';

  @override
  String get treeCollection => 'Tree collection';

  @override
  String get forestHint => 'Tap a tree to see that session.';

  @override
  String get forestEmpty => 'Your forest will grow here';

  @override
  String get plantFirstTree => 'Plant the first tree';

  @override
  String get witheredTree => 'Withered tree';

  @override
  String clearFor(int n) {
    return 'Clear for $n coins';
  }

  @override
  String get clearHint => 'It stays in your stats as a given-up session.';

  @override
  String clearNotEnough(int n) {
    return 'You need $n coins to clear it.';
  }

  @override
  String forestA11y(int planted, int withered) {
    return 'Forest: $planted trees, $withered withered';
  }

  @override
  String get creatureFlowers => 'Flowers bloomed in your forest!';

  @override
  String get creatureBee => 'A bee joined your forest!';

  @override
  String get creaturePond => 'A pond appeared in your forest!';

  @override
  String get creatureBirds => 'Birds came to your forest!';

  @override
  String get share => 'Share';

  @override
  String get shareToday => 'Today';

  @override
  String get shareThisWeek => 'This week';

  @override
  String get shareThisMonth => 'This month';

  @override
  String shareCaption(int n, String period, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n trees',
      one: '1 tree',
    );
    return '$period $_temp0 · $time';
  }

  @override
  String get unlocked => 'Unlocked';

  @override
  String get storyPine =>
      'Pine forests cover Turkey\'s coasts and mountains, filling the air with the scent of resin.';

  @override
  String get storyOlive =>
      'Olive trees can live for more than a thousand years; their branch has long been a sign of peace.';

  @override
  String get storyPlane =>
      'In Anatolia, plane trees shade village squares for centuries.';

  @override
  String get storyLinden =>
      'Linden blossoms scent the streets in early summer and are dried for a calming tea.';

  @override
  String get storyCedar =>
      'Taurus cedars grow high in the Taurus Mountains in wide, flat layers of branches.';

  @override
  String get storyOak =>
      'Oaks grow slowly and live long; their acorns feed squirrels, jays and many other animals.';

  @override
  String get storyCherry =>
      'Cherry trees bloom white and pink in spring; the fruit\'s name comes from Kerasus, today\'s Giresun.';

  @override
  String get storyJudas =>
      'Every April, Judas trees paint the shores of the Bosphorus purple.';

  @override
  String get liveFocusing => 'Focusing';

  @override
  String liveFocusingTag(String tag) {
    return 'Focusing · $tag';
  }

  @override
  String get liveBreak => 'Break';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Plant your first tree';

  @override
  String get onboardingTitle1 => 'Focus. Grow a forest.';

  @override
  String get onboardingBody1 =>
      'Every focus session plants a tree. Stay with it and watch it grow.';

  @override
  String get onboardingTitle2 => 'Leave the app and your tree withers.';

  @override
  String get onboardingBody2 =>
      'Locking your phone or taking a call is fine. You get a few seconds to come back.';

  @override
  String get onboardingTitle3 => 'Focus every day, grow your forest.';

  @override
  String get onboardingBody3 =>
      'Your trees turn into a forest, and flowers, butterflies and birds move in.';

  @override
  String onboardingPage(int n, int total) {
    return 'Page $n of $total';
  }

  @override
  String levelLabel(int n, String title) {
    return 'Level $n · $title';
  }

  @override
  String xpToNext(int level, int xp) {
    return '$xp XP to level $level';
  }

  @override
  String xpProgressA11y(int done, int need) {
    return '$done of $need XP';
  }

  @override
  String get statCoins => 'Coins';

  @override
  String get statStreak => 'Streak';

  @override
  String get statBestStreak => 'Best streak';

  @override
  String daysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String streakFreezes(int n, int max) {
    return 'Freezes $n/$max';
  }

  @override
  String get badgesTitle => 'Badges';

  @override
  String badgesCount(int n, int total) {
    return '$n/$total';
  }

  @override
  String get myTags => 'My tags';

  @override
  String get settings => 'Settings';

  @override
  String get badgeHowFirstTree => 'Plant your first tree';

  @override
  String get badgeHowEarlyBird => 'Complete 5 sessions before 9 AM';

  @override
  String get badgeHowNightOwl => 'Complete 5 sessions after 10 PM';

  @override
  String get badgeHowStreak3 => 'Reach a 3-day streak';

  @override
  String get badgeHowStreak7 => 'Reach a 7-day streak';

  @override
  String get badgeHowStreak30 => 'Reach a 30-day streak';

  @override
  String get badgeHowStreak100 => 'Reach a 100-day streak';

  @override
  String get badgeHowMarathon => 'Focus for 90 minutes in one go';

  @override
  String get badgeHowFullCycle =>
      'Finish a 4-focus Pomodoro cycle without stopping';

  @override
  String get badgeHowLoyal =>
      'Complete 20 sessions in a row without a withered tree';

  @override
  String get badgeHowHours10 => 'Focus for 10 hours in total';

  @override
  String get badgeHowHours100 => 'Focus for 100 hours in total';

  @override
  String get badgeHowGrove => 'Plant 100 trees';

  @override
  String get badgeHowCollector => 'Unlock all 8 tree species';

  @override
  String badgeEarnedOn(String date) {
    return 'Earned on $date';
  }

  @override
  String get badgeNotEarned => 'Not earned yet';

  @override
  String badgeLockedA11y(String name) {
    return '$name, locked';
  }

  @override
  String badgeEarnedA11y(String name) {
    return '$name, earned';
  }

  @override
  String get tagsEmpty => 'No tags yet';

  @override
  String get settingsTimer => 'Timer';

  @override
  String get settingsFocusRules => 'Focus rules';

  @override
  String get settingsSoundHaptics => 'Sound & haptics';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsData => 'Data';

  @override
  String get settingFocus => 'Focus';

  @override
  String get settingShortBreak => 'Short break';

  @override
  String get settingLongBreak => 'Long break';

  @override
  String get settingLongBreakEvery => 'Long break every';

  @override
  String focusesCount(int n) {
    return '$n focuses';
  }

  @override
  String get settingAutoBreak => 'Auto-start breaks';

  @override
  String get settingAutoFocus => 'Auto-start next focus';

  @override
  String get settingGrace => 'Grace period';

  @override
  String get settingGraceHint =>
      'How long you can leave the app before your tree withers.';

  @override
  String secondsShort(int n) {
    return '$n s';
  }

  @override
  String get settingHaptics => 'Haptics';

  @override
  String get settingDailyReminder => 'Daily reminder';

  @override
  String get settingReminderTime => 'Reminder time';

  @override
  String get settingStreakReminder => 'Streak reminder';

  @override
  String get settingStreakReminderHint =>
      'At 20:00 if you haven\'t focused that day.';

  @override
  String get settingTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingLanguage => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get exportData => 'Export data';

  @override
  String get deleteAllData => 'Delete all data';

  @override
  String get deleteAllTitle => 'Delete all data?';

  @override
  String get deleteAllBody =>
      'Your trees, sessions, coins, badges and tags will be deleted from this device. This can\'t be undone.';

  @override
  String deleteAllPrompt(String word) {
    return 'Type $word to confirm';
  }

  @override
  String get deleteWord => 'DELETE';

  @override
  String get deleteAllConfirm => 'Delete everything';

  @override
  String get deleteAllDone => 'All data deleted';

  @override
  String get cancel => 'Cancel';

  @override
  String get statsEmpty =>
      'Complete your first session to see your stats here.';

  @override
  String get statCompleted => 'Completed';

  @override
  String changeUp(int n) {
    return '+$n% vs before';
  }

  @override
  String changeDown(int n) {
    return '−$n% vs before';
  }

  @override
  String completionRate(int n) {
    return '$n% finished';
  }

  @override
  String streakNow(String days) {
    return 'Now $days';
  }

  @override
  String get statsTimeline => 'Focus over time';

  @override
  String get statsByTag => 'By tag';

  @override
  String get statsHours => 'Most productive hours';

  @override
  String get statsHoursHint => 'Last 30 days';

  @override
  String barTooltip(int n, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessions',
      one: '1 session',
    );
    return '$time · $_temp0';
  }

  @override
  String tagShare(int percent, String time) {
    return '$time · $percent%';
  }

  @override
  String statsChartA11y(String total) {
    return '$total of focus in this period';
  }

  @override
  String statsHoursA11y(String day, String hour) {
    return 'Most focus on $day around $hour';
  }

  @override
  String get account => 'Account';

  @override
  String get accountBackupTitle => 'Back up your forest';

  @override
  String get accountBackupBody =>
      'Sign in so your trees stay safe if you change or lose your phone.';

  @override
  String get signInWithApple => 'Sign in with Apple';

  @override
  String get appleAccount => 'Apple account';

  @override
  String lastBackup(String time) {
    return 'Last backup: $time';
  }

  @override
  String get neverBackedUp => 'Not backed up yet';

  @override
  String get backupNow => 'Back up now';

  @override
  String get backingUp => 'Backing up…';

  @override
  String get backupDone => 'Backup complete';

  @override
  String get backupFailed =>
      'Couldn\'t back up. Your data is safe on this phone; we\'ll try again later.';

  @override
  String get signInFailed => 'Couldn\'t sign in. Please try again.';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutHint => 'Your data stays on this phone.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'All your backups will be deleted from our server and Fidan\'s access to your Apple ID will be removed. This can\'t be undone.';

  @override
  String get deleteAccountLocal => 'Also delete data on this phone';

  @override
  String get accountDeleted => 'Your account was deleted';

  @override
  String get accountDeleteFailed =>
      'Couldn\'t delete your account. Check your connection and try again.';

  @override
  String get signInSuggestTitle => 'Don\'t lose your forest. Back it up.';

  @override
  String get treeMaple => 'Maple';

  @override
  String get treeMagnolia => 'Magnolia';

  @override
  String get treeSnowPine => 'Snow Pine';

  @override
  String get treeWisteria => 'Wisteria';

  @override
  String get storyMaple =>
      'Anatolian maples paint mountain slopes red and orange every autumn.';

  @override
  String get storyMagnolia =>
      'Magnolias bloomed before bees existed; beetles were their first visitors.';

  @override
  String get storySnowPine =>
      'On winter peaks, pines carry snow on their branches and stay green all year.';

  @override
  String get storyWisteria =>
      'Wisteria climbs old garden walls and fills spring streets with purple clusters.';

  @override
  String get proBadge => 'PRO';

  @override
  String get proIncluded => 'Included with Pro';

  @override
  String get proTitle => 'Fidan Pro';

  @override
  String get proSubtitle => 'Grow a richer forest, focus deeper.';

  @override
  String get proBenefitCoach => 'Focus Coach';

  @override
  String get proBenefitBlocking => 'Unlimited app blocking';

  @override
  String get proBenefitTrees => 'Exclusive trees & 2× coins';

  @override
  String get proBenefitStats => 'Full stats & 8 sounds';

  @override
  String get planYearly => 'Yearly';

  @override
  String get planMonthly => 'Monthly';

  @override
  String get planLifetime => 'Lifetime';

  @override
  String planPerMonth(String price) {
    return '$price / month';
  }

  @override
  String planTrial(int days) {
    return '$days-day free trial';
  }

  @override
  String get planOneTime => 'One-time payment';

  @override
  String planSave(int percent) {
    return 'Save $percent%';
  }

  @override
  String startTrial(int days) {
    return 'Start $days-day free trial';
  }

  @override
  String get subscribeNow => 'Subscribe';

  @override
  String get buyLifetime => 'Buy lifetime';

  @override
  String trialTerms(String date, String price) {
    return 'Free until $date, then $price/year. Cancel anytime in Settings.';
  }

  @override
  String yearlyTerms(String price) {
    return '$price/year, renews automatically. Cancel anytime in Settings.';
  }

  @override
  String monthlyTerms(String price) {
    return '$price/month, renews automatically. Cancel anytime in Settings.';
  }

  @override
  String lifetimeTerms(String price) {
    return '$price once. Yours forever.';
  }

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get termsOfUse => 'Terms';

  @override
  String get privacyPolicy => 'Privacy';

  @override
  String get purchaseFailed =>
      'Payment couldn\'t be completed. You haven\'t been charged.';

  @override
  String get purchasesUnavailable =>
      'Purchases aren\'t available right now. Please try again later.';

  @override
  String get restoreDone => 'Your Pro is back.';

  @override
  String get restoreNone => 'No purchases found to restore.';

  @override
  String get restoreFailed =>
      'Couldn\'t restore purchases. Check your connection and try again.';

  @override
  String get proThanksTitle => 'Welcome to Fidan Pro!';

  @override
  String get proThanksBody =>
      'Thanks for supporting Fidan. Your forest just got richer.';

  @override
  String get proThanksButton => 'Let\'s focus';

  @override
  String get close => 'Close';

  @override
  String get tryPro => 'Try Fidan Pro';

  @override
  String get tryProBody => 'Exclusive trees, full stats, coach and more.';

  @override
  String proPlanLabel(String plan) {
    return 'Fidan Pro · $plan';
  }

  @override
  String proRenews(String date) {
    return 'Renews on $date';
  }

  @override
  String proEnds(String date) {
    return 'Ends on $date';
  }

  @override
  String get proForever => 'Yours forever';

  @override
  String get statsProLocked =>
      'Free plan shows the last 30 days. Get Pro for your full history.';

  @override
  String get statsHoursLocked => 'See your most productive hours with Pro.';

  @override
  String get getPro => 'Get Pro';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String tagLimit(int n) {
    return 'The free plan includes $n tags. Get Pro for unlimited tags.';
  }

  @override
  String get coachTitle => 'Focus Coach';

  @override
  String get coachSplitTitle => 'Split a task';

  @override
  String get coachSplitBody =>
      'Write what you need to do. Your coach splits it into 25-minute steps.';

  @override
  String get coachTaskLabel => 'Your task';

  @override
  String get coachTaskHint =>
      'e.g. Study for the optimization final, week 3 slides';

  @override
  String get coachSplit => 'Split into steps';

  @override
  String get coachThinking => 'Your coach is thinking…';

  @override
  String coachStepLabel(int n) {
    return 'Step $n';
  }

  @override
  String get coachStartFirst => 'Start the first step';

  @override
  String get coachNewTask => 'New task';

  @override
  String get coachPrivacy =>
      'Only your task text and summary stats are sent to the coach.';

  @override
  String get coachFailed => 'Your coach couldn\'t answer. Please try again.';

  @override
  String get coachUnavailable => 'The coach isn\'t available right now.';

  @override
  String get coachSignIn =>
      'Sign in to use your coach. It keeps your plans with your backup.';

  @override
  String get coachWeeklyTitle => 'Last week';

  @override
  String coachWeeklyTip(String tip) {
    return 'Try this: $tip';
  }

  @override
  String get coachWeeklyEmpty =>
      'Finish a few sessions this week and your coach will review them next Monday.';

  @override
  String get coachSample => 'Example';

  @override
  String get coachSampleTask =>
      'Study for the optimization final, week 3 slides';

  @override
  String get coachSampleStep1 => 'Skim week 3 slides and mark key formulas';

  @override
  String get coachSampleStep2 => 'Rewrite the formulas on one summary page';

  @override
  String get coachSampleStep3 => 'Solve two practice problems from the slides';

  @override
  String get coachSampleWeekly =>
      'Your most productive hours were 10:00–12:00. Put your hardest topics there.';

  @override
  String get soundRain => 'Rain';

  @override
  String get soundForest => 'Forest';

  @override
  String get soundCafe => 'Cafe';

  @override
  String get soundWaves => 'Waves';

  @override
  String get soundFireplace => 'Fireplace';

  @override
  String get soundWind => 'Wind';

  @override
  String get soundBrownNoise => 'Brown noise';

  @override
  String get soundNightInsects => 'Night insects';

  @override
  String get soundChimes => 'Wind chimes';

  @override
  String get soundBird => 'Bird song';

  @override
  String get soundGong => 'Soft gong';

  @override
  String get soundOff => 'Off';

  @override
  String soundPillOn(String name) {
    return '$name · On';
  }

  @override
  String get soundPillOff => 'Sound · Off';

  @override
  String get backgroundSound => 'Background sound';

  @override
  String get settingCompletionSound => 'Completion sound';

  @override
  String get settingForestSounds => 'Forest sounds';

  @override
  String get blockingTitle => 'App blocking';

  @override
  String get blockingIntro =>
      'Block distracting apps while your tree grows. iOS will ask for Screen Time permission. Apple never tells Fidan which apps you choose.';

  @override
  String get blockingAllow => 'Allow Screen Time';

  @override
  String get blockingDenied =>
      'Screen Time permission is off. You can turn it on in iPhone Settings > Screen Time.';

  @override
  String get blockingMode => 'Mode';

  @override
  String get blockingModeOff => 'Off';

  @override
  String get blockingModeFocus => 'During focus only';

  @override
  String get blockingChoose => 'Apps to block';

  @override
  String get blockingNone => 'None';

  @override
  String blockingCount(int apps, int categories) {
    String _temp0 = intl.Intl.pluralLogic(
      apps,
      locale: localeName,
      other: '$apps apps',
      one: '1 app',
    );
    String _temp1 = intl.Intl.pluralLogic(
      categories,
      locale: localeName,
      other: '$categories categories',
      one: '1 category',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get blockingFreeNote =>
      'Free: up to 3 apps. Pro: unlimited apps and categories.';

  @override
  String get blockingLimitTitle => 'Up to 3 apps on the free plan';

  @override
  String get blockingLimitBody =>
      'Fidan Pro blocks unlimited apps and whole categories like Social or Games.';

  @override
  String get blockingPickerTitle => 'Choose apps';

  @override
  String get blockingHowItWorks =>
      'When a session starts, the apps you chose won\'t open. They open again when the session ends or you give up.';

  @override
  String get doneLabel => 'Done';

  @override
  String get farmPreviewGroup => 'Trial';

  @override
  String get farmPreview => 'Farm map trial';

  @override
  String get farmPreviewStart => 'Start';

  @override
  String get farmPreviewMiddle => 'Midway';

  @override
  String get farmPreviewFull => 'Full';

  @override
  String farmPreviewFrames(int fps, int worst) {
    return '$fps fps · $worst ms';
  }

  @override
  String get farmEdit => 'Arrange';

  @override
  String get farmEditTitle => 'Arrange your farm';

  @override
  String get farmEditDone => 'Done';

  @override
  String get farmDecor => 'Decorations';

  @override
  String get farmStorage => 'Tap an item in storage to place it';

  @override
  String get farmStorageEmpty => 'Your storage is empty';

  @override
  String get farmPlaceHere => 'Place here';

  @override
  String get farmStoreItem => 'Put in storage';

  @override
  String get farmTurnItem => 'Turn around';

  @override
  String get farmNoRoom => 'There\'s no free spot nearby';

  @override
  String get farmRegionLeftMeadow => 'Left Meadow';

  @override
  String get farmRegionRightMeadow => 'Right Meadow';

  @override
  String get farmRegionUpper => 'Upper Meadow';

  @override
  String get farmRegionTop => 'Far Meadow';

  @override
  String get farmRegionFarBank => 'Far Bank';

  @override
  String farmRegionLevel(int n) {
    return 'Level $n';
  }

  @override
  String farmRegionInfo(int n) {
    return '$n tiles of land. It joins your farm and you can place anything on it.';
  }

  @override
  String farmRegionOpen(int n) {
    return 'Buy for $n coins';
  }

  @override
  String farmRegionNeedsLevel(int n) {
    return 'Opens at level $n';
  }

  @override
  String farmNeedsCoins(int n) {
    return 'You need $n more coins';
  }

  @override
  String get farmDecorPath => 'Stone path';

  @override
  String get farmDecorFence => 'Fence';

  @override
  String get farmDecorFlowerBed => 'Flower bed';

  @override
  String get farmDecorBench => 'Bench';

  @override
  String get farmDecorLantern => 'Lantern';

  @override
  String get farmDecorScarecrow => 'Scarecrow';

  @override
  String get farmDecorWell => 'Well';

  @override
  String get farmDecorFountain => 'Fountain';

  @override
  String get farmDecorWindmill => 'Windmill';

  @override
  String get farmParcelNeighbor => 'First buy the land next to yours';

  @override
  String get farmParcelUpper => 'First buy all of the land above';

  @override
  String get tabFarm => 'Farm';

  @override
  String get farmCollectAll => 'Collect all';

  @override
  String get farmDragSickle => 'Drag the sickle over the field';

  @override
  String get farmDragSeed => 'Drag the seeds over the field';

  @override
  String get farmSickle => 'Harvest';

  @override
  String get farmCropWheat => 'Wheat';

  @override
  String get farmCropSunflower => 'Sunflower';

  @override
  String get farmCropGrape => 'Grapes';

  @override
  String get farmMilk => 'Milk';

  @override
  String get farmEggs => 'Eggs';

  @override
  String get farmFruit => 'Fruit';

  @override
  String farmProgress(int done, int total) {
    return '$done / $total min';
  }

  @override
  String farmFocusMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Focus for $n more minutes and it will be ready.',
      one: 'Focus for 1 more minute and it will be ready.',
    );
    return '$_temp0';
  }

  @override
  String get farmClose => 'Close';

  @override
  String farmFocusFor(int n) {
    return 'Focus for $n min';
  }

  @override
  String get farmShop => 'Shop';

  @override
  String get farmShopAnimals => 'Animals';

  @override
  String get farmShopBuildings => 'Buildings';

  @override
  String get farmShopTrees => 'Trees';

  @override
  String get farmHen => 'Hen';

  @override
  String get farmCow => 'Cow';

  @override
  String get farmField => 'Field';

  @override
  String get farmCoop => 'Coop';

  @override
  String get farmBarn => 'Barn';

  @override
  String get farmCoopBigger => 'Bigger coop';

  @override
  String get farmBarnBigger => 'Bigger barn';

  @override
  String farmOwnedCount(int have, int max) {
    return '$have / $max';
  }

  @override
  String farmYield(int coins, int n) {
    return '$coins coins every $n min';
  }

  @override
  String get farmComesWithHen => 'Comes with a hen';

  @override
  String get farmComesWithCow => 'Comes with a cow';

  @override
  String farmHoldsHens(int n) {
    return 'Room for $n hens';
  }

  @override
  String farmHoldsCows(int n) {
    return 'Room for $n cows';
  }

  @override
  String get farmFree => 'Free';

  @override
  String get farmOnFarm => 'On your farm';

  @override
  String get farmAllBought => 'You have them all';

  @override
  String get farmNeedsCoop => 'Get a coop first';

  @override
  String get farmNeedsBarn => 'Get a barn first';

  @override
  String get farmNeedsBiggerCoop => 'Upgrade the coop first';

  @override
  String get farmNeedsBiggerBarn => 'Upgrade the barn first';

  @override
  String farmLevelTitle(int n) {
    return 'Level $n!';
  }

  @override
  String get farmLevelNew => 'New on your farm';

  @override
  String get farmLevelNothing => 'Your farm keeps growing with every session.';

  @override
  String get farmNewLand => 'New land';

  @override
  String get farmOpenShop => 'Open the shop';

  @override
  String focusPlanTitle(int n) {
    return 'On your farm in $n min';
  }

  @override
  String get focusPlanStopwatch => 'Growing on your farm';

  @override
  String get focusWillBeReady => 'Will be ready';

  @override
  String focusWillNeed(int n) {
    return '$n min to go';
  }

  @override
  String get focusReadyNow => 'Ready';

  @override
  String get focusWaiting =>
      'Some produce is ready. Collect it so the next one can grow.';

  @override
  String get focusEmptyField =>
      'A field is empty. Plant seeds and they\'ll grow while you focus.';

  @override
  String get focusFirstPrompt => 'Ready for your first focus?';

  @override
  String get focusFarmWorking => 'Your farm is at work';

  @override
  String get giveUpQuestion =>
      'These minutes won\'t count for your farm. Are you sure?';

  @override
  String get focusMissed => 'Not this time. Your farm is just as you left it.';

  @override
  String get focusTryAgain => 'Try again';

  @override
  String get resultHarvest => 'Harvest time!';

  @override
  String get resultGrew => 'Your farm grew!';

  @override
  String get resultTooShort =>
      'Stopwatch sessions under 10 minutes don\'t move your farm forward.';

  @override
  String get resultCollect => 'Ready to collect';

  @override
  String get resultOnTheWay => 'On the way';

  @override
  String get resultKept =>
      'Take a break anytime. The minutes you\'ve built up stay.';

  @override
  String resultCollected(int n) {
    return 'Collected: +$n coins';
  }

  @override
  String get breakHarvest => 'You have produce to collect';

  @override
  String liveReadyAtEnd(String names) {
    return 'Ready at the end: $names';
  }
}
