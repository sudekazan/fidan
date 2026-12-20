// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Fidan';

  @override
  String get slogan => 'Odağını büyüt.';

  @override
  String get tabFocus => 'Odak';

  @override
  String get tabForest => 'Orman';

  @override
  String get tabStats => 'İstatistik';

  @override
  String get tabProfile => 'Profil';

  @override
  String get start => 'Odaklanmaya başla';

  @override
  String get giveUp => 'Vazgeç';

  @override
  String get giveUpTitle => 'Ağacın kuruyacak. Emin misin?';

  @override
  String get giveUpKeep => 'Devam et';

  @override
  String get giveUpConfirm => 'Vazgeç ve kurusun';

  @override
  String get leaveWarning => 'Ağacın kurumak üzere, 10 saniye içinde geri dön.';

  @override
  String get completeTitle => 'Ağacın ormanına eklendi!';

  @override
  String get withered => 'Bu sefer olmadı. Bir sonraki ağaç seni bekliyor.';

  @override
  String get streakLost => 'Yeni bir seri başlatmak için en iyi gün bugün.';

  @override
  String get breakShort => 'Kısa mola';

  @override
  String get breakTitle => 'Esne, biraz su iç';

  @override
  String get focusDoneNotif => 'Ağacın büyüdü! Molaya ne dersin?';

  @override
  String get breakDoneNotif => 'Mola bitti. Bir ağaç daha dikelim mi?';

  @override
  String get dailyReminder => 'Bugün ormanına bir ağaç eklemeye ne dersin?';

  @override
  String streakReminder(int n) {
    return '$n günlük serin devam etsin mi? 25 dakika yeter.';
  }

  @override
  String get backupPrompt => 'Ormanın kaybolmasın, yedekle.';

  @override
  String get creatureNew => 'Ormanına bir kelebek geldi!';

  @override
  String get shieldText => 'Ağacın büyüyor, birazdan görüşürüz.';

  @override
  String get coachLimit => 'Koç yarın tekrar hazır.';

  @override
  String get saveError =>
      'Seansın kaydedilemedi. Tekrar deniyoruz, verilerin güvende.';

  @override
  String get treePine => 'Çam';

  @override
  String get treeOlive => 'Zeytin';

  @override
  String get treePlane => 'Çınar';

  @override
  String get treeLinden => 'Ihlamur';

  @override
  String get treeCedar => 'Sedir';

  @override
  String get treeOak => 'Meşe';

  @override
  String get treeCherry => 'Kiraz';

  @override
  String get treeJudas => 'Erguvan';

  @override
  String get levelSeed => 'Tohum';

  @override
  String get levelSprout => 'Filiz';

  @override
  String get levelSapling => 'Fidan';

  @override
  String get levelTree => 'Ağaç';

  @override
  String get levelGrove => 'Koru';

  @override
  String get levelForest => 'Orman';

  @override
  String get badgeFirstTree => 'İlk Fidan';

  @override
  String get badgeEarlyBird => 'Erkenci';

  @override
  String get badgeNightOwl => 'Gece Kuşu';

  @override
  String get badgeStreak3 => '3 Günlük Seri';

  @override
  String get badgeStreak7 => 'Haftalık Seri';

  @override
  String get badgeStreak30 => 'Aylık Seri';

  @override
  String get badgeStreak100 => 'Yüz Gün';

  @override
  String get badgeMarathon => 'Maraton';

  @override
  String get badgeFullCycle => 'Tam Döngü';

  @override
  String get badgeLoyal => 'Sadık';

  @override
  String get badgeHours10 => '10 Saat';

  @override
  String get badgeHours100 => '100 Saat';

  @override
  String get badgeGrove => 'Koru';

  @override
  String get badgeCollector => 'Koleksiyoncu';
}
