import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('tr'),
  ];

  /// Uygulama adı
  ///
  /// In en, this message translates to:
  /// **'Fidan'**
  String get appName;

  /// Slogan
  ///
  /// In en, this message translates to:
  /// **'Grow your focus.'**
  String get slogan;

  /// Alt sekme
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get tabFocus;

  /// Alt sekme
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get tabStats;

  /// Alt sekme
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// Ana buton
  ///
  /// In en, this message translates to:
  /// **'Start focusing'**
  String get start;

  /// Seans sırasında vazgeç butonu
  ///
  /// In en, this message translates to:
  /// **'Give up'**
  String get giveUp;

  /// Vazgeç onayı: devam
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get giveUpKeep;

  /// Seri bozulunca
  ///
  /// In en, this message translates to:
  /// **'Today is the best day to start a new streak.'**
  String get streakLost;

  /// Mola başlığı
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get breakShort;

  /// Mola alt başlığı
  ///
  /// In en, this message translates to:
  /// **'Stretch, sip some water'**
  String get breakTitle;

  /// Odak bitti bildirimi
  ///
  /// In en, this message translates to:
  /// **'Your farm grew! Time for a break?'**
  String get focusDoneNotif;

  /// Mola bitti bildirimi
  ///
  /// In en, this message translates to:
  /// **'Break\'s over. Ready for another focus?'**
  String get breakDoneNotif;

  /// Günlük hatırlatma
  ///
  /// In en, this message translates to:
  /// **'How about some time for your farm today?'**
  String get dailyReminder;

  /// Seri hatırlatması
  ///
  /// In en, this message translates to:
  /// **'Keep your {n}-day streak alive — 25 minutes is enough.'**
  String streakReminder(int n);

  /// iOS shield screen text (EK E shield_text)
  ///
  /// In en, this message translates to:
  /// **'Your farm is at work. See you soon.'**
  String get shieldText;

  /// Daily limit reached (EK E)
  ///
  /// In en, this message translates to:
  /// **'Your coach will be ready again tomorrow.'**
  String get coachLimit;

  /// Kayıt hatası
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save your session. Retrying — your data is safe.'**
  String get saveError;

  /// Ağaç türü
  ///
  /// In en, this message translates to:
  /// **'Pine'**
  String get treePine;

  /// Ağaç türü
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get treeOlive;

  /// Ağaç türü
  ///
  /// In en, this message translates to:
  /// **'Plane Tree'**
  String get treePlane;

  /// Ağaç türü
  ///
  /// In en, this message translates to:
  /// **'Linden'**
  String get treeLinden;

  /// Ağaç türü
  ///
  /// In en, this message translates to:
  /// **'Cedar'**
  String get treeCedar;

  /// Ağaç türü
  ///
  /// In en, this message translates to:
  /// **'Oak'**
  String get treeOak;

  /// Ağaç türü
  ///
  /// In en, this message translates to:
  /// **'Cherry'**
  String get treeCherry;

  /// Ağaç türü
  ///
  /// In en, this message translates to:
  /// **'Judas Tree'**
  String get treeJudas;

  /// Seviye 1–2
  ///
  /// In en, this message translates to:
  /// **'Seed'**
  String get levelSeed;

  /// Seviye 3–5
  ///
  /// In en, this message translates to:
  /// **'Sprout'**
  String get levelSprout;

  /// Seviye 6–9
  ///
  /// In en, this message translates to:
  /// **'Sapling'**
  String get levelSapling;

  /// Seviye 10–14
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get levelField;

  /// Seviye 15–19
  ///
  /// In en, this message translates to:
  /// **'Garden'**
  String get levelGarden;

  /// Seviye 20+
  ///
  /// In en, this message translates to:
  /// **'Farm'**
  String get levelFarm;

  /// Rozet
  ///
  /// In en, this message translates to:
  /// **'First Sprout'**
  String get badgeFirstTree;

  /// Rozet
  ///
  /// In en, this message translates to:
  /// **'Early Bird'**
  String get badgeEarlyBird;

  /// Rozet
  ///
  /// In en, this message translates to:
  /// **'Night Owl'**
  String get badgeNightOwl;

  /// Rozet
  ///
  /// In en, this message translates to:
  /// **'3-Day Streak'**
  String get badgeStreak3;

  /// Rozet
  ///
  /// In en, this message translates to:
  /// **'Weekly Streak'**
  String get badgeStreak7;

  /// Rozet
  ///
  /// In en, this message translates to:
  /// **'Monthly Streak'**
  String get badgeStreak30;

  /// Rozet
  ///
  /// In en, this message translates to:
  /// **'100 Days'**
  String get badgeStreak100;

  /// Rozet
  ///
  /// In en, this message translates to:
  /// **'Marathon'**
  String get badgeMarathon;

  /// Rozet
  ///
  /// In en, this message translates to:
  /// **'Full Cycle'**
  String get badgeFullCycle;

  /// Rozet
  ///
  /// In en, this message translates to:
  /// **'Loyal'**
  String get badgeLoyal;

  /// Rozet
  ///
  /// In en, this message translates to:
  /// **'10 Hours'**
  String get badgeHours10;

  /// Rozet
  ///
  /// In en, this message translates to:
  /// **'100 Hours'**
  String get badgeHours100;

  /// Rozet
  ///
  /// In en, this message translates to:
  /// **'Master Farmer'**
  String get badgeGrove;

  /// Rozet
  ///
  /// In en, this message translates to:
  /// **'Orchard'**
  String get badgeCollector;

  /// Odak ekranı üst satırı
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// Kısa dakika
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String minutes(int n);

  /// Saat ve dakika
  ///
  /// In en, this message translates to:
  /// **'{h} h {m} min'**
  String hoursMinutes(int h, String m);

  /// Günlük hedef çubuğu
  ///
  /// In en, this message translates to:
  /// **'Daily goal {done} / {goal} min'**
  String dailyGoal(int done, int goal);

  /// Seri
  ///
  /// In en, this message translates to:
  /// **'{n}-day streak'**
  String streakDays(int n);

  /// Coin hapı ekran okuyucu
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 coin} other{{n} coins}}'**
  String coinsA11y(int n);

  /// Özel süre çipi
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// Odak modu: süreyi geri sayar (Pomodoro)
  ///
  /// In en, this message translates to:
  /// **'Countdown'**
  String get modePomodoro;

  /// Mod
  ///
  /// In en, this message translates to:
  /// **'Stopwatch'**
  String get modeStopwatch;

  /// Rastgele ağaç
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get randomTree;

  /// Kilitli ağacı açma butonu
  ///
  /// In en, this message translates to:
  /// **'{price, plural, =1{Unlock for 1 coin} other{Unlock for {price} coins}}'**
  String unlockFor(int price);

  /// Etiket seç alt sayfası
  ///
  /// In en, this message translates to:
  /// **'Choose a tag'**
  String get chooseTag;

  /// Etiket seçilmemiş
  ///
  /// In en, this message translates to:
  /// **'No tag'**
  String get noTag;

  /// Yeni etiket
  ///
  /// In en, this message translates to:
  /// **'New tag'**
  String get newTag;

  /// Etiket düzenle başlığı
  ///
  /// In en, this message translates to:
  /// **'Edit tag'**
  String get editTag;

  /// Etiket adı alanı
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get tagName;

  /// Etiket rengi
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get tagColor;

  /// Kaydet butonu
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Etiketi sil
  ///
  /// In en, this message translates to:
  /// **'Delete tag'**
  String get deleteTag;

  /// Etiket silindi bildirimi
  ///
  /// In en, this message translates to:
  /// **'Tag deleted'**
  String get tagDeleted;

  /// Geri al
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// Başlangıç etiketi
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get tagStudy;

  /// Başlangıç etiketi
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get tagWork;

  /// Başlangıç etiketi
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get tagReading;

  /// Özel süre alt sayfası
  ///
  /// In en, this message translates to:
  /// **'Focus duration'**
  String get focusDuration;

  /// Özel süre onay butonu
  ///
  /// In en, this message translates to:
  /// **'Set {n} min'**
  String setMinutes(int n);

  /// Ana buton ekran okuyucu
  ///
  /// In en, this message translates to:
  /// **'Start focusing, {minutes} minutes, {tag}'**
  String startA11y(int minutes, String tag);

  /// Döngü
  ///
  /// In en, this message translates to:
  /// **'Focus {n} of {total}'**
  String focusOf(int n, int total);

  /// Aktif seans notu
  ///
  /// In en, this message translates to:
  /// **'You can lock your phone or use other apps. Your focus keeps going.'**
  String get lockNote;

  /// Kronometre bitir
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// Zamanlayıcı ekran okuyucu
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 minute left} other{{n} minutes left}}'**
  String minutesLeftA11y(int n);

  /// Kronometre ekran okuyucu
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 minute} other{{n} minutes}}'**
  String minutesElapsedA11y(int n);

  /// Seans tamamlandı
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 minute of focus} other{{n} minutes of focus}}'**
  String focusMinutesDone(int n);

  /// Kazanılan coin
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{+1 coin} other{+{n} coins}}'**
  String coinsEarned(int n);

  /// Yeni rozet kartı
  ///
  /// In en, this message translates to:
  /// **'New badge: {name}'**
  String newBadge(String name);

  /// Seviye atlama
  ///
  /// In en, this message translates to:
  /// **'You reached level {n}: {title}'**
  String levelUp(int n, String title);

  /// Molaya başla butonu
  ///
  /// In en, this message translates to:
  /// **'Start {n}-min break'**
  String startBreakMinutes(int n);

  /// Molayı atla
  ///
  /// In en, this message translates to:
  /// **'Skip break'**
  String get skipBreak;

  /// Otomatik mola geri sayımı
  ///
  /// In en, this message translates to:
  /// **'Break starts in {n}'**
  String breakStartsIn(int n);

  /// Kısa kronometre seansı başlığı
  ///
  /// In en, this message translates to:
  /// **'Saved to your stats'**
  String get noTreeTitle;

  /// Mola başlığı
  ///
  /// In en, this message translates to:
  /// **'Long break'**
  String get breakLong;

  /// Nefes dairesi
  ///
  /// In en, this message translates to:
  /// **'Breathe'**
  String get breathe;

  /// Mola kartı
  ///
  /// In en, this message translates to:
  /// **'Up next: Focus {n} of {total}'**
  String upNext(int n, int total);

  /// Molayı bitir
  ///
  /// In en, this message translates to:
  /// **'End break'**
  String get endBreak;

  /// Mola bitince
  ///
  /// In en, this message translates to:
  /// **'Start next focus'**
  String get startNextFocus;

  /// Henüz yapılmamış sekmeler için geçici metin
  ///
  /// In en, this message translates to:
  /// **'This screen is coming soon.'**
  String get comingSoon;

  /// Kapatma butonu
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// Bildirim izni açıklaması
  ///
  /// In en, this message translates to:
  /// **'Want us to let you know when a session ends?'**
  String get notifPrimerTitle;

  /// Bildirim izni: evet
  ///
  /// In en, this message translates to:
  /// **'Yes, notify me'**
  String get notifPrimerYes;

  /// Orman/istatistik dönem seçici
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get periodDay;

  /// Dönem seçici
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get periodWeek;

  /// Dönem seçici
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get periodMonth;

  /// Dönem seçici
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get periodYear;

  /// Ok butonu erişilebilirlik etiketi
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get previousPeriod;

  /// Ok butonu erişilebilirlik etiketi
  ///
  /// In en, this message translates to:
  /// **'Next period'**
  String get nextPeriod;

  /// Orman özet kartı
  ///
  /// In en, this message translates to:
  /// **'Focus time'**
  String get statFocusTime;

  /// Kuru ağacı temizleme butonu
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Clear for 1 coin} other{Clear for {n} coins}}'**
  String clearFor(int n);

  /// Temizleme açıklaması
  ///
  /// In en, this message translates to:
  /// **'It stays in your stats as a given-up session.'**
  String get clearHint;

  /// Coin yetmediğinde
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{You need 1 coin to clear it.} other{You need {n} coins to clear it.}}'**
  String clearNotEnough(int n);

  /// Orman ekranı paylaş butonu
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// Koleksiyonda açılmış tür
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get unlocked;

  /// Live Activity başlığı (etiket yoksa)
  ///
  /// In en, this message translates to:
  /// **'Focusing'**
  String get liveFocusing;

  /// Live Activity başlığı
  ///
  /// In en, this message translates to:
  /// **'Focusing · {tag}'**
  String liveFocusingTag(String tag);

  /// Live Activity mola başlığı
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get liveBreak;

  /// Onboarding: skip button (top right)
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// Onboarding: next page button
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// Onboarding: last page button
  ///
  /// In en, this message translates to:
  /// **'Start your farm'**
  String get onboardingStart;

  /// Onboarding page 1 title
  ///
  /// In en, this message translates to:
  /// **'Focus. Grow a farm.'**
  String get onboardingTitle1;

  /// Onboarding page 1 text
  ///
  /// In en, this message translates to:
  /// **'Time on your farm only moves while you focus. Crops grow, hens lay eggs and cows give milk.'**
  String get onboardingBody1;

  /// Onboarding page 2 title
  ///
  /// In en, this message translates to:
  /// **'Give up and your farm stops.'**
  String get onboardingTitle2;

  /// Onboarding page 2 text
  ///
  /// In en, this message translates to:
  /// **'Locking your phone, taking a call or using another app is fine.'**
  String get onboardingBody2;

  /// Onboarding page 3 title
  ///
  /// In en, this message translates to:
  /// **'Focus every day, grow your farm.'**
  String get onboardingTitle3;

  /// Onboarding page 3 text
  ///
  /// In en, this message translates to:
  /// **'What you collect turns into coins for animals, trees and new land.'**
  String get onboardingBody3;

  /// Onboarding page indicator (screen reader)
  ///
  /// In en, this message translates to:
  /// **'Page {n} of {total}'**
  String onboardingPage(int n, int total);

  /// Profile: level and level title
  ///
  /// In en, this message translates to:
  /// **'Level {n} · {title}'**
  String levelLabel(int n, String title);

  /// Profile: XP left to next level
  ///
  /// In en, this message translates to:
  /// **'{xp} XP to level {level}'**
  String xpToNext(int level, int xp);

  /// Profile: level bar (screen reader)
  ///
  /// In en, this message translates to:
  /// **'{done} of {need} XP'**
  String xpProgressA11y(int done, int need);

  /// Profile stat
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get statCoins;

  /// Profile stat
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get statStreak;

  /// Profile stat
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get statBestStreak;

  /// Number of days
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String daysCount(int n);

  /// Profile: saved streak freezes (max 2, Pro 3)
  ///
  /// In en, this message translates to:
  /// **'Freezes {n}/{max}'**
  String streakFreezes(int n, int max);

  /// Profile: badges header
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get badgesTitle;

  /// Profile: earned badges count
  ///
  /// In en, this message translates to:
  /// **'{n}/{total}'**
  String badgesCount(int n, int total);

  /// Profile row and screen title
  ///
  /// In en, this message translates to:
  /// **'My tags'**
  String get myTags;

  /// Profile row and screen title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Badge: how to earn
  ///
  /// In en, this message translates to:
  /// **'Complete your first focus session'**
  String get badgeHowFirstTree;

  /// Badge: how to earn
  ///
  /// In en, this message translates to:
  /// **'Complete 5 sessions before 9 AM'**
  String get badgeHowEarlyBird;

  /// Badge: how to earn
  ///
  /// In en, this message translates to:
  /// **'Complete 5 sessions after 10 PM'**
  String get badgeHowNightOwl;

  /// Badge: how to earn
  ///
  /// In en, this message translates to:
  /// **'Reach a 3-day streak'**
  String get badgeHowStreak3;

  /// Badge: how to earn
  ///
  /// In en, this message translates to:
  /// **'Reach a 7-day streak'**
  String get badgeHowStreak7;

  /// Badge: how to earn
  ///
  /// In en, this message translates to:
  /// **'Reach a 30-day streak'**
  String get badgeHowStreak30;

  /// Badge: how to earn
  ///
  /// In en, this message translates to:
  /// **'Reach a 100-day streak'**
  String get badgeHowStreak100;

  /// Badge: how to earn
  ///
  /// In en, this message translates to:
  /// **'Focus for 90 minutes in one go'**
  String get badgeHowMarathon;

  /// Badge: how to earn
  ///
  /// In en, this message translates to:
  /// **'Finish a full round of 4 focuses without stopping'**
  String get badgeHowFullCycle;

  /// Badge: how to earn
  ///
  /// In en, this message translates to:
  /// **'Complete 20 sessions in a row without giving up'**
  String get badgeHowLoyal;

  /// Badge: how to earn
  ///
  /// In en, this message translates to:
  /// **'Focus for 10 hours in total'**
  String get badgeHowHours10;

  /// Badge: how to earn
  ///
  /// In en, this message translates to:
  /// **'Focus for 100 hours in total'**
  String get badgeHowHours100;

  /// Badge: how to earn
  ///
  /// In en, this message translates to:
  /// **'Complete 100 focus sessions'**
  String get badgeHowGrove;

  /// Badge: how to earn
  ///
  /// In en, this message translates to:
  /// **'Unlock all 8 tree species'**
  String get badgeHowCollector;

  /// Badge detail: earned date
  ///
  /// In en, this message translates to:
  /// **'Earned on {date}'**
  String badgeEarnedOn(String date);

  /// Badge detail
  ///
  /// In en, this message translates to:
  /// **'Not earned yet'**
  String get badgeNotEarned;

  /// Badge grid (screen reader)
  ///
  /// In en, this message translates to:
  /// **'{name}, locked'**
  String badgeLockedA11y(String name);

  /// Badge grid (screen reader)
  ///
  /// In en, this message translates to:
  /// **'{name}, earned'**
  String badgeEarnedA11y(String name);

  /// My tags: empty state
  ///
  /// In en, this message translates to:
  /// **'No tags yet'**
  String get tagsEmpty;

  /// Settings group
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get settingsTimer;

  /// Settings group
  ///
  /// In en, this message translates to:
  /// **'Focus rules'**
  String get settingsFocusRules;

  /// Settings group
  ///
  /// In en, this message translates to:
  /// **'Sound & haptics'**
  String get settingsSoundHaptics;

  /// Settings group
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// Settings group
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// Settings group
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get settingFocus;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get settingShortBreak;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Long break'**
  String get settingLongBreak;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Long break every'**
  String get settingLongBreakEvery;

  /// Settings: long break interval value
  ///
  /// In en, this message translates to:
  /// **'{n} focuses'**
  String focusesCount(int n);

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Auto-start breaks'**
  String get settingAutoBreak;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Auto-start next focus'**
  String get settingAutoFocus;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get settingHaptics;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get settingDailyReminder;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get settingReminderTime;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Streak reminder'**
  String get settingStreakReminder;

  /// Settings row hint
  ///
  /// In en, this message translates to:
  /// **'At 20:00 if you haven\'t focused that day.'**
  String get settingStreakReminderHint;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingTheme;

  /// Theme option
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Theme option
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Theme option
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingLanguage;

  /// Language option
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// Language option (always in its own language)
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Language option (always in its own language)
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get languageTurkish;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get exportData;

  /// Settings row (red)
  ///
  /// In en, this message translates to:
  /// **'Delete all data'**
  String get deleteAllData;

  /// Delete confirmation title
  ///
  /// In en, this message translates to:
  /// **'Delete all data?'**
  String get deleteAllTitle;

  /// Delete confirmation text
  ///
  /// In en, this message translates to:
  /// **'Your farm, sessions, coins, badges and tags will be deleted from this device. This can\'t be undone.'**
  String get deleteAllBody;

  /// Delete confirmation field label
  ///
  /// In en, this message translates to:
  /// **'Type {word} to confirm'**
  String deleteAllPrompt(String word);

  /// Word the user must type to delete all data
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get deleteWord;

  /// Delete confirmation button
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get deleteAllConfirm;

  /// Snackbar after deleting
  ///
  /// In en, this message translates to:
  /// **'All data deleted'**
  String get deleteAllDone;

  /// Generic cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Stats: empty state (from spec)
  ///
  /// In en, this message translates to:
  /// **'Complete your first session to see your stats here.'**
  String get statsEmpty;

  /// Stats summary card
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statCompleted;

  /// Stats: change vs previous period (increase)
  ///
  /// In en, this message translates to:
  /// **'+{n}% vs before'**
  String changeUp(int n);

  /// Stats: change vs previous period (decrease)
  ///
  /// In en, this message translates to:
  /// **'−{n}% vs before'**
  String changeDown(int n);

  /// Stats: completion rate
  ///
  /// In en, this message translates to:
  /// **'{n}% finished'**
  String completionRate(int n);

  /// Stats: current streak under best streak
  ///
  /// In en, this message translates to:
  /// **'Now {days}'**
  String streakNow(String days);

  /// Stats: bar chart title
  ///
  /// In en, this message translates to:
  /// **'Focus over time'**
  String get statsTimeline;

  /// Stats: tag distribution title
  ///
  /// In en, this message translates to:
  /// **'By tag'**
  String get statsByTag;

  /// Stats: heatmap title
  ///
  /// In en, this message translates to:
  /// **'Most productive hours'**
  String get statsHours;

  /// Stats: heatmap subtitle
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get statsHoursHint;

  /// Stats: bar tooltip
  ///
  /// In en, this message translates to:
  /// **'{time} · {n, plural, =1{1 session} other{{n} sessions}}'**
  String barTooltip(int n, String time);

  /// Stats: tag row value
  ///
  /// In en, this message translates to:
  /// **'{time} · {percent}%'**
  String tagShare(int percent, String time);

  /// Stats: chart (screen reader)
  ///
  /// In en, this message translates to:
  /// **'{total} of focus in this period'**
  String statsChartA11y(String total);

  /// Stats: heatmap (screen reader)
  ///
  /// In en, this message translates to:
  /// **'Most focus on {day} around {hour}'**
  String statsHoursA11y(String day, String hour);

  /// Profile row, settings group and screen title
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// Account card (signed out), from spec
  ///
  /// In en, this message translates to:
  /// **'Back up your farm'**
  String get accountBackupTitle;

  /// Account card (signed out)
  ///
  /// In en, this message translates to:
  /// **'Sign in so your farm stays safe if you change or lose your phone.'**
  String get accountBackupBody;

  /// Sign in button
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get signInWithApple;

  /// Account name when Apple did not share a name
  ///
  /// In en, this message translates to:
  /// **'Apple account'**
  String get appleAccount;

  /// Account: last backup time
  ///
  /// In en, this message translates to:
  /// **'Last backup: {time}'**
  String lastBackup(String time);

  /// Account: no backup yet
  ///
  /// In en, this message translates to:
  /// **'Not backed up yet'**
  String get neverBackedUp;

  /// Account button
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupNow;

  /// Account: backup in progress
  ///
  /// In en, this message translates to:
  /// **'Backing up…'**
  String get backingUp;

  /// Snackbar
  ///
  /// In en, this message translates to:
  /// **'Backup complete'**
  String get backupDone;

  /// Backup error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t back up. Your data is safe on this phone; we\'ll try again later.'**
  String get backupFailed;

  /// Sign in error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in. Please try again.'**
  String get signInFailed;

  /// Account button
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// Account: sign out hint
  ///
  /// In en, this message translates to:
  /// **'Your data stays on this phone.'**
  String get signOutHint;

  /// Account button (red)
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// Delete account confirmation title
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// Delete account confirmation text
  ///
  /// In en, this message translates to:
  /// **'All your backups will be deleted from our server and Fidan\'s access to your Apple ID will be removed. This can\'t be undone.'**
  String get deleteAccountBody;

  /// Delete account option
  ///
  /// In en, this message translates to:
  /// **'Also delete data on this phone'**
  String get deleteAccountLocal;

  /// Snackbar
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted'**
  String get accountDeleted;

  /// Delete account error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete your account. Check your connection and try again.'**
  String get accountDeleteFailed;

  /// Sign-in suggestion after the 3rd session (from spec)
  ///
  /// In en, this message translates to:
  /// **'Don\'t lose your farm. Back it up.'**
  String get signInSuggestTitle;

  /// Pro tree name
  ///
  /// In en, this message translates to:
  /// **'Maple'**
  String get treeMaple;

  /// Pro tree name
  ///
  /// In en, this message translates to:
  /// **'Magnolia'**
  String get treeMagnolia;

  /// Pro tree name
  ///
  /// In en, this message translates to:
  /// **'Snow Pine'**
  String get treeSnowPine;

  /// Pro tree name
  ///
  /// In en, this message translates to:
  /// **'Wisteria'**
  String get treeWisteria;

  /// Small badge on Pro features
  ///
  /// In en, this message translates to:
  /// **'PRO'**
  String get proBadge;

  /// Collection: Pro tree unlocked
  ///
  /// In en, this message translates to:
  /// **'Included with Pro'**
  String get proIncluded;

  /// Paywall title
  ///
  /// In en, this message translates to:
  /// **'Fidan Pro'**
  String get proTitle;

  /// Paywall subtitle (EK D)
  ///
  /// In en, this message translates to:
  /// **'Grow a richer farm, focus deeper.'**
  String get proSubtitle;

  /// Paywall benefit
  ///
  /// In en, this message translates to:
  /// **'Focus Coach'**
  String get proBenefitCoach;

  /// Paywall benefit
  ///
  /// In en, this message translates to:
  /// **'Unlimited app blocking'**
  String get proBenefitBlocking;

  /// Paywall benefit
  ///
  /// In en, this message translates to:
  /// **'Exclusive trees & 2× coins'**
  String get proBenefitTrees;

  /// Paywall benefit
  ///
  /// In en, this message translates to:
  /// **'Full stats'**
  String get proBenefitStats;

  /// Plan card
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get planYearly;

  /// Plan card
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get planMonthly;

  /// Plan card
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get planLifetime;

  /// Yearly plan: price per month
  ///
  /// In en, this message translates to:
  /// **'{price} / month'**
  String planPerMonth(String price);

  /// Plan card trial note
  ///
  /// In en, this message translates to:
  /// **'{days}-day free trial'**
  String planTrial(int days);

  /// Lifetime plan note
  ///
  /// In en, this message translates to:
  /// **'One-time payment'**
  String get planOneTime;

  /// Yearly plan discount tag
  ///
  /// In en, this message translates to:
  /// **'Save {percent}%'**
  String planSave(int percent);

  /// Paywall main button with trial
  ///
  /// In en, this message translates to:
  /// **'Start {days}-day free trial'**
  String startTrial(int days);

  /// Paywall main button without trial
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get subscribeNow;

  /// Paywall main button for lifetime
  ///
  /// In en, this message translates to:
  /// **'Buy lifetime'**
  String get buyLifetime;

  /// Under the trial button
  ///
  /// In en, this message translates to:
  /// **'Free until {date}, then {price}/year. Cancel anytime in Settings.'**
  String trialTerms(String date, String price);

  /// Under the button (yearly, no trial)
  ///
  /// In en, this message translates to:
  /// **'{price}/year, renews automatically. Cancel anytime in Settings.'**
  String yearlyTerms(String price);

  /// Under the button (monthly)
  ///
  /// In en, this message translates to:
  /// **'{price}/month, renews automatically. Cancel anytime in Settings.'**
  String monthlyTerms(String price);

  /// Under the button (lifetime)
  ///
  /// In en, this message translates to:
  /// **'{price} once. Yours forever.'**
  String lifetimeTerms(String price);

  /// Paywall link
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// Paywall link
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get termsOfUse;

  /// Paywall link
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyPolicy;

  /// Purchase error (from spec)
  ///
  /// In en, this message translates to:
  /// **'Payment couldn\'t be completed. You haven\'t been charged.'**
  String get purchaseFailed;

  /// Paywall when store is unreachable
  ///
  /// In en, this message translates to:
  /// **'Purchases aren\'t available right now. Please try again later.'**
  String get purchasesUnavailable;

  /// Restore success
  ///
  /// In en, this message translates to:
  /// **'Your Pro is back.'**
  String get restoreDone;

  /// Restore: nothing found
  ///
  /// In en, this message translates to:
  /// **'No purchases found to restore.'**
  String get restoreNone;

  /// Restore error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore purchases. Check your connection and try again.'**
  String get restoreFailed;

  /// Thank-you screen title
  ///
  /// In en, this message translates to:
  /// **'Welcome to Fidan Pro!'**
  String get proThanksTitle;

  /// Thank-you screen body
  ///
  /// In en, this message translates to:
  /// **'Thanks for supporting Fidan. Your farm just got richer.'**
  String get proThanksBody;

  /// Thank-you screen button
  ///
  /// In en, this message translates to:
  /// **'Let\'s focus'**
  String get proThanksButton;

  /// Close button a11y label
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Profile card (not Pro)
  ///
  /// In en, this message translates to:
  /// **'Try Fidan Pro'**
  String get tryPro;

  /// Profile card (not Pro)
  ///
  /// In en, this message translates to:
  /// **'Exclusive trees, 2× coins and full stats.'**
  String get tryProBody;

  /// Profile card (Pro)
  ///
  /// In en, this message translates to:
  /// **'Fidan Pro · {plan}'**
  String proPlanLabel(String plan);

  /// Profile card (Pro)
  ///
  /// In en, this message translates to:
  /// **'Renews on {date}'**
  String proRenews(String date);

  /// Profile card (Pro, renewal off)
  ///
  /// In en, this message translates to:
  /// **'Ends on {date}'**
  String proEnds(String date);

  /// Profile card (lifetime)
  ///
  /// In en, this message translates to:
  /// **'Yours forever'**
  String get proForever;

  /// Stats: period older than 30 days
  ///
  /// In en, this message translates to:
  /// **'Free plan shows the last 30 days. Get Pro for your full history.'**
  String get statsProLocked;

  /// Stats heatmap locked
  ///
  /// In en, this message translates to:
  /// **'See your most productive hours with Pro.'**
  String get statsHoursLocked;

  /// Button opening paywall
  ///
  /// In en, this message translates to:
  /// **'Get Pro'**
  String get getPro;

  /// Stats: export sessions (Pro)
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// Tag limit reached
  ///
  /// In en, this message translates to:
  /// **'The free plan includes {n} tags. Get Pro for unlimited tags.'**
  String tagLimit(int n);

  /// Profile row and screen title
  ///
  /// In en, this message translates to:
  /// **'Focus Coach'**
  String get coachTitle;

  /// Coach card title
  ///
  /// In en, this message translates to:
  /// **'Split a task'**
  String get coachSplitTitle;

  /// Coach card hint
  ///
  /// In en, this message translates to:
  /// **'Write what you need to do. Your coach splits it into 25-minute steps.'**
  String get coachSplitBody;

  /// Task text field label
  ///
  /// In en, this message translates to:
  /// **'Your task'**
  String get coachTaskLabel;

  /// Task field format hint
  ///
  /// In en, this message translates to:
  /// **'e.g. Study for the optimization final, week 3 slides'**
  String get coachTaskHint;

  /// Coach button
  ///
  /// In en, this message translates to:
  /// **'Split into steps'**
  String get coachSplit;

  /// Coach loading
  ///
  /// In en, this message translates to:
  /// **'Your coach is thinking…'**
  String get coachThinking;

  /// Step field label
  ///
  /// In en, this message translates to:
  /// **'Step {n}'**
  String coachStepLabel(int n);

  /// Coach button: start 25-min session
  ///
  /// In en, this message translates to:
  /// **'Start the first step'**
  String get coachStartFirst;

  /// Coach button: clear plan
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get coachNewTask;

  /// Coach privacy line (from spec)
  ///
  /// In en, this message translates to:
  /// **'Only your task text and summary stats are sent to the coach.'**
  String get coachPrivacy;

  /// Coach error
  ///
  /// In en, this message translates to:
  /// **'Your coach couldn\'t answer. Please try again.'**
  String get coachFailed;

  /// Coach disabled or no server
  ///
  /// In en, this message translates to:
  /// **'The coach isn\'t available right now.'**
  String get coachUnavailable;

  /// Coach: needs sign in
  ///
  /// In en, this message translates to:
  /// **'Sign in to use your coach. It keeps your plans with your backup.'**
  String get coachSignIn;

  /// Weekly review card title
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get coachWeeklyTitle;

  /// Weekly review suggestion
  ///
  /// In en, this message translates to:
  /// **'Try this: {tip}'**
  String coachWeeklyTip(String tip);

  /// Weekly review: no data last week
  ///
  /// In en, this message translates to:
  /// **'Finish a few sessions this week and your coach will review them next Monday.'**
  String get coachWeeklyEmpty;

  /// Coach preview for non-Pro users
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get coachSample;

  /// Sample task (from spec)
  ///
  /// In en, this message translates to:
  /// **'Study for the optimization final, week 3 slides'**
  String get coachSampleTask;

  /// Sample step
  ///
  /// In en, this message translates to:
  /// **'Skim week 3 slides and mark key formulas'**
  String get coachSampleStep1;

  /// Sample step
  ///
  /// In en, this message translates to:
  /// **'Rewrite the formulas on one summary page'**
  String get coachSampleStep2;

  /// Sample step
  ///
  /// In en, this message translates to:
  /// **'Solve two practice problems from the slides'**
  String get coachSampleStep3;

  /// Sample weekly comment (from spec)
  ///
  /// In en, this message translates to:
  /// **'Your most productive hours were 10:00–12:00. Put your hardest topics there.'**
  String get coachSampleWeekly;

  /// Background sound
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get soundRain;

  /// Background sound
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get soundForest;

  /// Background sound
  ///
  /// In en, this message translates to:
  /// **'Cafe'**
  String get soundCafe;

  /// Background sound
  ///
  /// In en, this message translates to:
  /// **'Waves'**
  String get soundWaves;

  /// Background sound
  ///
  /// In en, this message translates to:
  /// **'Fireplace'**
  String get soundFireplace;

  /// Background sound
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get soundWind;

  /// Background sound
  ///
  /// In en, this message translates to:
  /// **'Brown noise'**
  String get soundBrownNoise;

  /// Background sound
  ///
  /// In en, this message translates to:
  /// **'Night insects'**
  String get soundNightInsects;

  /// Completion sound
  ///
  /// In en, this message translates to:
  /// **'Wind chimes'**
  String get soundChimes;

  /// Completion sound
  ///
  /// In en, this message translates to:
  /// **'Bird song'**
  String get soundBird;

  /// Completion sound
  ///
  /// In en, this message translates to:
  /// **'Soft gong'**
  String get soundGong;

  /// Sound off
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get soundOff;

  /// Active session sound pill (EK: ♪ Rain · On)
  ///
  /// In en, this message translates to:
  /// **'{name} · On'**
  String soundPillOn(String name);

  /// Active session sound pill when off
  ///
  /// In en, this message translates to:
  /// **'Sound · Off'**
  String get soundPillOff;

  /// Sound picker title
  ///
  /// In en, this message translates to:
  /// **'Background sound'**
  String get backgroundSound;

  /// Settings row (EK D settings)
  ///
  /// In en, this message translates to:
  /// **'Completion sound'**
  String get settingCompletionSound;

  /// Settings row (EK D settings)
  ///
  /// In en, this message translates to:
  /// **'Farm sounds'**
  String get settingForestSounds;

  /// Profile row and screen title
  ///
  /// In en, this message translates to:
  /// **'App blocking'**
  String get blockingTitle;

  /// Blocking intro before Screen Time permission
  ///
  /// In en, this message translates to:
  /// **'Block distracting apps while your farm is at work. iOS will ask for Screen Time permission. Apple never tells Fidan which apps you choose.'**
  String get blockingIntro;

  /// Button that opens iOS Screen Time permission
  ///
  /// In en, this message translates to:
  /// **'Allow Screen Time'**
  String get blockingAllow;

  /// Permission denied note
  ///
  /// In en, this message translates to:
  /// **'Screen Time permission is off. You can turn it on in iPhone Settings > Screen Time.'**
  String get blockingDenied;

  /// Blocking mode row
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get blockingMode;

  /// Blocking mode option
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get blockingModeOff;

  /// Blocking mode option (default)
  ///
  /// In en, this message translates to:
  /// **'During focus only'**
  String get blockingModeFocus;

  /// Row that opens the iOS app picker
  ///
  /// In en, this message translates to:
  /// **'Apps to block'**
  String get blockingChoose;

  /// No apps selected
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get blockingNone;

  /// Selected count
  ///
  /// In en, this message translates to:
  /// **'{apps, plural, =1{1 app} other{{apps} apps}} · {categories, plural, =1{1 category} other{{categories} categories}}'**
  String blockingCount(int apps, int categories);

  /// Free limit note
  ///
  /// In en, this message translates to:
  /// **'Free: up to 3 apps. Pro: unlimited apps and categories.'**
  String get blockingFreeNote;

  /// Dialog title when selection is over the free limit
  ///
  /// In en, this message translates to:
  /// **'Up to 3 apps on the free plan'**
  String get blockingLimitTitle;

  /// Dialog body
  ///
  /// In en, this message translates to:
  /// **'Fidan Pro blocks unlimited apps and whole categories like Social or Games.'**
  String get blockingLimitBody;

  /// iOS picker title
  ///
  /// In en, this message translates to:
  /// **'Choose apps'**
  String get blockingPickerTitle;

  /// Explanation under settings
  ///
  /// In en, this message translates to:
  /// **'When a session starts, the apps you chose won\'t open. They open again when the session ends or you give up.'**
  String get blockingHowItWorks;

  /// Picker confirm button
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneLabel;

  /// Settings group for development-only trials
  ///
  /// In en, this message translates to:
  /// **'Trial'**
  String get farmPreviewGroup;

  /// Opens the farm map prototype (not in store builds)
  ///
  /// In en, this message translates to:
  /// **'Farm map trial'**
  String get farmPreview;

  /// Sample farm: beginning
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get farmPreviewStart;

  /// Sample farm: halfway
  ///
  /// In en, this message translates to:
  /// **'Midway'**
  String get farmPreviewMiddle;

  /// Sample farm: everything unlocked
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get farmPreviewFull;

  /// Smoothness meter: frames per second and longest frame
  ///
  /// In en, this message translates to:
  /// **'{fps} fps · {worst} ms'**
  String farmPreviewFrames(int fps, int worst);

  /// Çiftlik düzenleme düğmesi
  ///
  /// In en, this message translates to:
  /// **'Arrange'**
  String get farmEdit;

  /// Düzenleme başlığı
  ///
  /// In en, this message translates to:
  /// **'Arrange your farm'**
  String get farmEditTitle;

  /// Düzenlemeyi bitirir
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get farmEditDone;

  /// Süs dükkânı başlığı ve düğmesi
  ///
  /// In en, this message translates to:
  /// **'Decorations'**
  String get farmDecor;

  /// Deponun üstündeki yazı
  ///
  /// In en, this message translates to:
  /// **'Tap an item in storage to place it'**
  String get farmStorage;

  /// Boş depo
  ///
  /// In en, this message translates to:
  /// **'Your storage is empty'**
  String get farmStorageEmpty;

  /// Yerini onaylar
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get farmPlaceHere;

  /// Nesneyi depoya kaldırır
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get farmStoreItem;

  /// Nesnenin yönünü değiştirir
  ///
  /// In en, this message translates to:
  /// **'Turn'**
  String get farmTurnItem;

  /// Nesne sığmıyor
  ///
  /// In en, this message translates to:
  /// **'There\'s no free spot nearby'**
  String get farmNoRoom;

  /// Bölge adı
  ///
  /// In en, this message translates to:
  /// **'Left Meadow'**
  String get farmRegionLeftMeadow;

  /// Bölge adı
  ///
  /// In en, this message translates to:
  /// **'Right Meadow'**
  String get farmRegionRightMeadow;

  /// Bölge adı
  ///
  /// In en, this message translates to:
  /// **'Upper Meadow'**
  String get farmRegionUpper;

  /// Bölge adı
  ///
  /// In en, this message translates to:
  /// **'Far Meadow'**
  String get farmRegionTop;

  /// Bölge adı
  ///
  /// In en, this message translates to:
  /// **'Far Bank'**
  String get farmRegionFarBank;

  /// Tabelada gereken seviye
  ///
  /// In en, this message translates to:
  /// **'Level {n}'**
  String farmRegionLevel(int n);

  /// Satılık parselin açıklaması; n kare sayısı
  ///
  /// In en, this message translates to:
  /// **'{n} tiles of land. It joins your farm and you can place anything on it.'**
  String farmRegionInfo(int n);

  /// Parseli satın alan düğme
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Buy for 1 coin} other{Buy for {n} coins}}'**
  String farmRegionOpen(int n);

  /// Seviye yetmiyor
  ///
  /// In en, this message translates to:
  /// **'Opens at level {n}'**
  String farmRegionNeedsLevel(int n);

  /// Coin yetmiyor
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{You need 1 more coin} other{You need {n} more coins}}'**
  String farmNeedsCoins(int n);

  /// Süs adı
  ///
  /// In en, this message translates to:
  /// **'Stone path'**
  String get farmDecorPath;

  /// Süs adı
  ///
  /// In en, this message translates to:
  /// **'Fence'**
  String get farmDecorFence;

  /// Süs adı
  ///
  /// In en, this message translates to:
  /// **'Flower bed'**
  String get farmDecorFlowerBed;

  /// Süs adı
  ///
  /// In en, this message translates to:
  /// **'Bench'**
  String get farmDecorBench;

  /// Süs adı
  ///
  /// In en, this message translates to:
  /// **'Lantern'**
  String get farmDecorLantern;

  /// Süs adı
  ///
  /// In en, this message translates to:
  /// **'Scarecrow'**
  String get farmDecorScarecrow;

  /// Süs adı
  ///
  /// In en, this message translates to:
  /// **'Well'**
  String get farmDecorWell;

  /// Süs adı
  ///
  /// In en, this message translates to:
  /// **'Fountain'**
  String get farmDecorFountain;

  /// Süs adı
  ///
  /// In en, this message translates to:
  /// **'Windmill'**
  String get farmDecorWindmill;

  /// Parsel kullanıcının arazisine bitişik değil
  ///
  /// In en, this message translates to:
  /// **'First buy the land next to yours'**
  String get farmParcelNeighbor;

  /// Karşı kıyı için yukarıdaki parsellerin tamamı gerekiyor
  ///
  /// In en, this message translates to:
  /// **'First buy all of the land above'**
  String get farmParcelUpper;

  /// Alt sekme: çiftlik
  ///
  /// In en, this message translates to:
  /// **'Farm'**
  String get tabFarm;

  /// Çiftlikte hazır olan her şeyi toplayan düğme
  ///
  /// In en, this message translates to:
  /// **'Collect all'**
  String get farmCollectAll;

  /// Orak seçiliyken alet kutusunun başlığı
  ///
  /// In en, this message translates to:
  /// **'Tap a ready field, or drag the sickle'**
  String get farmDragSickle;

  /// Tohum seçiliyken alet kutusunun başlığı
  ///
  /// In en, this message translates to:
  /// **'Pick a seed, then tap the field'**
  String get farmDragSeed;

  /// Orak düğmesinin adı
  ///
  /// In en, this message translates to:
  /// **'Harvest'**
  String get farmSickle;

  /// Ekin adı
  ///
  /// In en, this message translates to:
  /// **'Wheat'**
  String get farmCropWheat;

  /// Ekin adı
  ///
  /// In en, this message translates to:
  /// **'Sunflower'**
  String get farmCropSunflower;

  /// Ekin adı
  ///
  /// In en, this message translates to:
  /// **'Grapes'**
  String get farmCropGrape;

  /// Ürün adı
  ///
  /// In en, this message translates to:
  /// **'Milk'**
  String get farmMilk;

  /// Ürün adı
  ///
  /// In en, this message translates to:
  /// **'Eggs'**
  String get farmEggs;

  /// Ürün adı
  ///
  /// In en, this message translates to:
  /// **'Fruit'**
  String get farmFruit;

  /// Üründe biriken ve gereken odak süresi
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} min'**
  String farmProgress(int done, int total);

  /// Ürünün hazır olmasına kalan odak süresi
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Focus for 1 more minute and it will be ready.} other{Focus for {n} more minutes and it will be ready.}}'**
  String farmFocusMore(int n);

  /// Çiftlikte açık kutuyu kapatan düğme
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get farmClose;

  /// Ürünün kalan süresi kadar odak başlatan düğme
  ///
  /// In en, this message translates to:
  /// **'Focus for {n} min'**
  String farmFocusFor(int n);

  /// Çiftlik dükkânının adı
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get farmShop;

  /// Dükkân sekmesi
  ///
  /// In en, this message translates to:
  /// **'Animals'**
  String get farmShopAnimals;

  /// Dükkân sekmesi
  ///
  /// In en, this message translates to:
  /// **'Buildings'**
  String get farmShopBuildings;

  /// Dükkân sekmesi
  ///
  /// In en, this message translates to:
  /// **'Trees'**
  String get farmShopTrees;

  /// Hayvan adı
  ///
  /// In en, this message translates to:
  /// **'Hen'**
  String get farmHen;

  /// Hayvan adı
  ///
  /// In en, this message translates to:
  /// **'Cow'**
  String get farmCow;

  /// Ekin ekilen tarla
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get farmField;

  /// Tavukların evi
  ///
  /// In en, this message translates to:
  /// **'Coop'**
  String get farmCoop;

  /// İneklerin evi
  ///
  /// In en, this message translates to:
  /// **'Barn'**
  String get farmBarn;

  /// Kümesin sonraki katı
  ///
  /// In en, this message translates to:
  /// **'Bigger coop'**
  String get farmCoopBigger;

  /// Ahırın sonraki katı
  ///
  /// In en, this message translates to:
  /// **'Bigger barn'**
  String get farmBarnBigger;

  /// Alınan ve en fazla alınabilecek sayı
  ///
  /// In en, this message translates to:
  /// **'{have} / {max}'**
  String farmOwnedCount(int have, int max);

  /// Ürünün kazancı ve gereken odak süresi
  ///
  /// In en, this message translates to:
  /// **'{coins, plural, =1{1 coin every {n} min} other{{coins} coins every {n} min}}'**
  String farmYield(int coins, int n);

  /// Kümesin ilk katı
  ///
  /// In en, this message translates to:
  /// **'Comes with a hen'**
  String get farmComesWithHen;

  /// Ahırın ilk katı
  ///
  /// In en, this message translates to:
  /// **'Comes with a cow'**
  String get farmComesWithCow;

  /// Kümesin alabildiği tavuk
  ///
  /// In en, this message translates to:
  /// **'Room for {n} hens'**
  String farmHoldsHens(int n);

  /// Ahırın alabildiği inek
  ///
  /// In en, this message translates to:
  /// **'Room for {n} cows'**
  String farmHoldsCows(int n);

  /// Bedava alınan ağaç
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get farmFree;

  /// Dükkânda zaten alınmış ağaç
  ///
  /// In en, this message translates to:
  /// **'On your farm'**
  String get farmOnFarm;

  /// Bu türden alınacak bir şey kalmadı
  ///
  /// In en, this message translates to:
  /// **'You have them all'**
  String get farmAllBought;

  /// Tavuk almak için kümes gerekir
  ///
  /// In en, this message translates to:
  /// **'Get a coop first'**
  String get farmNeedsCoop;

  /// İnek almak için ahır gerekir
  ///
  /// In en, this message translates to:
  /// **'Get a barn first'**
  String get farmNeedsBarn;

  /// Kümes dolu
  ///
  /// In en, this message translates to:
  /// **'Upgrade the coop first'**
  String get farmNeedsBiggerCoop;

  /// Ahır dolu
  ///
  /// In en, this message translates to:
  /// **'Upgrade the barn first'**
  String get farmNeedsBiggerBarn;

  /// Seviye atlama kutlamasının başlığı
  ///
  /// In en, this message translates to:
  /// **'Level {n}!'**
  String farmLevelTitle(int n);

  /// Seviye kutlamasında açılanların başlığı
  ///
  /// In en, this message translates to:
  /// **'New on your farm'**
  String get farmLevelNew;

  /// Yeni bir şey açmayan seviyede gösterilir
  ///
  /// In en, this message translates to:
  /// **'Your farm keeps growing with every session.'**
  String get farmLevelNothing;

  /// Parsel almanın açıldığı seviye
  ///
  /// In en, this message translates to:
  /// **'New land'**
  String get farmNewLand;

  /// Seviye kutlamasındaki düğme
  ///
  /// In en, this message translates to:
  /// **'Open the shop'**
  String get farmOpenShop;

  /// Seanstan önceki listenin başlığı
  ///
  /// In en, this message translates to:
  /// **'On your farm in {n} min'**
  String focusPlanTitle(int n);

  /// Kronometrede listenin başlığı
  ///
  /// In en, this message translates to:
  /// **'Growing on your farm'**
  String get focusPlanStopwatch;

  /// Listede: bu seansla hazır olacak ürün
  ///
  /// In en, this message translates to:
  /// **'Will be ready'**
  String get focusWillBeReady;

  /// Listede: seanstan sonra kalan süre
  ///
  /// In en, this message translates to:
  /// **'{n} min to go'**
  String focusWillNeed(int n);

  /// Odak sırasında hazır olan ürün (sesli okuma)
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get focusReadyNow;

  /// Seanstan önce: ekilmemiş tarla
  ///
  /// In en, this message translates to:
  /// **'A field is empty. Plant seeds and they\'ll grow while you focus.'**
  String get focusEmptyField;

  /// Hiç seans yokken üstteki yazı
  ///
  /// In en, this message translates to:
  /// **'Ready for your first focus?'**
  String get focusFirstPrompt;

  /// Odak sırasında sürenin üstünde
  ///
  /// In en, this message translates to:
  /// **'Your farm is at work'**
  String get focusFarmWorking;

  /// Vazgeçme onayı
  ///
  /// In en, this message translates to:
  /// **'These minutes won\'t count for your farm. Are you sure?'**
  String get giveUpQuestion;

  /// Vazgeçilen seansın ekranı
  ///
  /// In en, this message translates to:
  /// **'Not this time. Your farm is just as you left it.'**
  String get focusMissed;

  /// Vazgeçilen seanstan sonra odak ekranına dönüş
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get focusTryAgain;

  /// Seans bitti, toplanacak ürün var
  ///
  /// In en, this message translates to:
  /// **'Harvest time!'**
  String get resultHarvest;

  /// Seans bitti, hazır ürün yok
  ///
  /// In en, this message translates to:
  /// **'Your farm grew!'**
  String get resultGrew;

  /// Kısa kronometre seansı
  ///
  /// In en, this message translates to:
  /// **'Your farm grows when you focus for at least 10 minutes.'**
  String get resultTooShort;

  /// Sonuç ekranında hazır ürünler
  ///
  /// In en, this message translates to:
  /// **'Ready to collect'**
  String get resultCollect;

  /// Sonuç ekranında büyüyen ürünler
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get resultOnTheWay;

  /// Yolda listesinin altı
  ///
  /// In en, this message translates to:
  /// **'Take a break anytime. The minutes you\'ve built up stay.'**
  String get resultKept;

  /// Hepsini topla sonrası
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Collected: +1 coin} other{Collected: +{n} coins}}'**
  String resultCollected(int n);

  /// Molada çiftliğe götüren düğme
  ///
  /// In en, this message translates to:
  /// **'You have produce to collect'**
  String get breakHarvest;

  /// Kilit ekranı kartı
  ///
  /// In en, this message translates to:
  /// **'Ready at the end: {names}'**
  String liveReadyAtEnd(String names);

  /// Caption under the shared farm picture
  ///
  /// In en, this message translates to:
  /// **'Level {level} · This week {time}'**
  String farmShareCaption(int level, String time);

  /// iPad'de odak ekranının yanındaki çiftlikten sekmeye geçiş
  ///
  /// In en, this message translates to:
  /// **'Open the farm'**
  String get openFarm;

  /// Aktif seans notu, iPad
  ///
  /// In en, this message translates to:
  /// **'You can lock your device or use other apps. Your focus keeps going.'**
  String get lockNoteTablet;

  /// Ekran okuyucu: haritanın özeti
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Farm map. Nothing to collect yet.} =1{Farm map. 1 product is ready to collect.} other{Farm map. {n} products are ready to collect.}}'**
  String farmMapA11y(int n);

  /// Ekran okuyucu açıkken haritanın yerine kullanılan liste
  ///
  /// In en, this message translates to:
  /// **'Farm list'**
  String get farmList;

  /// Listede tarlanın adı
  ///
  /// In en, this message translates to:
  /// **'Field {n}'**
  String farmFieldNumber(int n);

  /// Listede boş tarla
  ///
  /// In en, this message translates to:
  /// **'Empty, choose a seed'**
  String get farmFieldEmpty;

  /// Listede tek ürünü toplama düğmesi
  ///
  /// In en, this message translates to:
  /// **'Collect {name}'**
  String farmCollectOne(String name);

  /// Listede ekim düğmesi
  ///
  /// In en, this message translates to:
  /// **'Plant {name}'**
  String farmSow(String name);

  /// Listede alınabilecek parsellerin başlığı
  ///
  /// In en, this message translates to:
  /// **'Land for sale'**
  String get farmLandForSale;

  /// Mola süresi dolunca mola ekranının başlığı
  ///
  /// In en, this message translates to:
  /// **'Break\'s over'**
  String get breakOver;

  /// İlk seansın sonunda gelen ağaç
  ///
  /// In en, this message translates to:
  /// **'A gift for your farm: a pine tree!'**
  String get resultGift;

  /// Hediye ağacın ne işe yaradığı
  ///
  /// In en, this message translates to:
  /// **'Every {n} minutes of focus, it gives you fruit to collect.'**
  String resultGiftBody(int n);

  /// Geri sayım seansını süre dolmadan bitirme düğmesi
  ///
  /// In en, this message translates to:
  /// **'End early'**
  String get endEarly;

  /// Erken bitirme onayı
  ///
  /// In en, this message translates to:
  /// **'End this session early?'**
  String get endEarlyQuestion;

  /// Erken bitirme onayı: 10 dakika ve üstü
  ///
  /// In en, this message translates to:
  /// **'The {n} minutes you focused will count for your farm.'**
  String endEarlyCounts(int n);

  /// Erken bitirme onayı: 10 dakikanın altı
  ///
  /// In en, this message translates to:
  /// **'It hasn\'t been 10 minutes yet. Your time goes into your stats, but your farm won\'t grow.'**
  String get endEarlyShort;

  /// End early sheet: stop now, the focused minutes don't count
  ///
  /// In en, this message translates to:
  /// **'Give up, don\'t save'**
  String get giveUpUnsaved;

  /// Pro avantajı; yalnızca ses dosyaları varken görünür
  ///
  /// In en, this message translates to:
  /// **'All {n} background sounds'**
  String proBenefitSounds(int n);

  /// Etiket sınırı, Pro satışta değilken
  ///
  /// In en, this message translates to:
  /// **'You can have up to {n} tags.'**
  String tagLimitOnly(int n);

  /// İstatistik sınırı, Pro satışta değilken
  ///
  /// In en, this message translates to:
  /// **'Stats show the last {n} days.'**
  String statsWindow(int n);

  /// Ayarlar: günlük odak hedefi
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get settingDailyGoal;

  /// Pro satın alınamıyorken engelleme sınırı
  ///
  /// In en, this message translates to:
  /// **'You can block up to 3 apps. Categories can\'t be selected yet.'**
  String get blockingLimitOnly;

  /// Pro satın alınamıyorken sınır aşılınca çıkan pencerenin başlığı
  ///
  /// In en, this message translates to:
  /// **'Choose up to 3 apps'**
  String get blockingLimitOnlyTitle;

  /// Ayarlar: gizlilik ve koşullar grubunun başlığı
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get settingsLegal;

  /// Account title when Apple gave no name
  ///
  /// In en, this message translates to:
  /// **'Signed in with Apple'**
  String get signedInWithApple;

  /// Under the last backup time on the account screen
  ///
  /// In en, this message translates to:
  /// **'Your sessions and farm are backed up automatically.'**
  String get autoBackupHint;

  /// Backup button after a failed backup
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get backupRetry;

  /// Sign out dialog title
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// Sign out dialog body
  ///
  /// In en, this message translates to:
  /// **'Your farm stays on this phone, but it won\'t be backed up until you sign in again.'**
  String get signOutBody;

  /// End early sheet: stop now and keep the focused minutes
  ///
  /// In en, this message translates to:
  /// **'End and save'**
  String get endEarlySave;

  /// Focus screen button: app blocking not set up yet
  ///
  /// In en, this message translates to:
  /// **'Block apps'**
  String get focusBlockSetUp;

  /// Focus screen button: apps are chosen but blocking is turned off
  ///
  /// In en, this message translates to:
  /// **'Blocking off'**
  String get focusBlockOff;

  /// Focus screen button: a mix of apps, categories or sites will be blocked
  ///
  /// In en, this message translates to:
  /// **'Blocking on'**
  String get focusBlockOn;

  /// Focus screen button: number of apps blocked during focus
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 app blocked} other{{count} apps blocked}}'**
  String focusBlockApps(int count);

  /// Focus screen button: number of app categories blocked during focus
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 category blocked} other{{count} categories blocked}}'**
  String focusBlockCategories(int count);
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
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
