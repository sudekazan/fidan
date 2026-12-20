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
  String get giveUpTitle => 'Your tree will wither. Are you sure?';

  @override
  String get giveUpKeep => 'Keep going';

  @override
  String get giveUpConfirm => 'Give up and let it wither';

  @override
  String get leaveWarning =>
      'Your tree is about to wither — come back within 10 seconds.';

  @override
  String get completeTitle => 'Your tree was planted!';

  @override
  String get withered => 'Not this time. Your next tree is waiting.';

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
}
