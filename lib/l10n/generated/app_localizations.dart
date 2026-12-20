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
  /// **'Forest'**
  String get tabForest;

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

  /// Vazgeç onayı başlığı
  ///
  /// In en, this message translates to:
  /// **'Your tree will wither. Are you sure?'**
  String get giveUpTitle;

  /// Vazgeç onayı: devam
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get giveUpKeep;

  /// Vazgeç onayı: kurusun
  ///
  /// In en, this message translates to:
  /// **'Give up and let it wither'**
  String get giveUpConfirm;

  /// Uygulamadan çıkınca giden bildirim
  ///
  /// In en, this message translates to:
  /// **'Your tree is about to wither — come back within 10 seconds.'**
  String get leaveWarning;

  /// Seans tamamlandı başlığı
  ///
  /// In en, this message translates to:
  /// **'Your tree was planted!'**
  String get completeTitle;

  /// Kuruma sonrası
  ///
  /// In en, this message translates to:
  /// **'Not this time. Your next tree is waiting.'**
  String get withered;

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
  /// **'Your tree has grown! Time for a break?'**
  String get focusDoneNotif;

  /// Mola bitti bildirimi
  ///
  /// In en, this message translates to:
  /// **'Break\'s over. Plant another tree?'**
  String get breakDoneNotif;

  /// Günlük hatırlatma
  ///
  /// In en, this message translates to:
  /// **'How about adding a tree to your forest today?'**
  String get dailyReminder;

  /// Seri hatırlatması
  ///
  /// In en, this message translates to:
  /// **'Keep your {n}-day streak alive — 25 minutes is enough.'**
  String streakReminder(int n);

  /// Giriş önerisi
  ///
  /// In en, this message translates to:
  /// **'Don\'t lose your forest — back it up.'**
  String get backupPrompt;

  /// Yeni canlı baloncuğu
  ///
  /// In en, this message translates to:
  /// **'A butterfly joined your forest!'**
  String get creatureNew;

  /// Engel ekranı metni
  ///
  /// In en, this message translates to:
  /// **'Your tree is growing. See you soon.'**
  String get shieldText;

  /// Koç günlük sınırı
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
  /// **'Tree'**
  String get levelTree;

  /// Seviye 15–19
  ///
  /// In en, this message translates to:
  /// **'Grove'**
  String get levelGrove;

  /// Seviye 20+
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get levelForest;

  /// Rozet
  ///
  /// In en, this message translates to:
  /// **'First Sapling'**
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
  /// **'Grove'**
  String get badgeGrove;

  /// Rozet
  ///
  /// In en, this message translates to:
  /// **'Collector'**
  String get badgeCollector;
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
