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
  String leaveWarning(int n) {
    return 'Ağacın kurumak üzere, $n saniye içinde geri dön.';
  }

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

  @override
  String get today => 'Bugün';

  @override
  String minutes(int n) {
    return '$n dk';
  }

  @override
  String hoursMinutes(int h, String m) {
    return '$h sa $m dk';
  }

  @override
  String get firstTreePrompt => 'İlk ağacını dikmeye hazır mısın?';

  @override
  String dailyGoal(int done, int goal) {
    return 'Günlük hedef $done / $goal dk';
  }

  @override
  String streakDays(int n) {
    return '$n günlük seri';
  }

  @override
  String coinsA11y(int n) {
    return '$n coin';
  }

  @override
  String get custom => 'Özel';

  @override
  String get modePomodoro => 'Pomodoro';

  @override
  String get modeStopwatch => 'Kronometre';

  @override
  String get chooseTree => 'Ağaç seç';

  @override
  String get randomTree => 'Rastgele';

  @override
  String unlockFor(int price) {
    return '$price coin\'e aç';
  }

  @override
  String notEnoughCoins(int n, String time) {
    return '$n coin daha, yaklaşık $time odak';
  }

  @override
  String get chooseTag => 'Etiket seç';

  @override
  String get noTag => 'Etiketsiz';

  @override
  String get newTag => 'Yeni etiket';

  @override
  String get editTag => 'Etiketi düzenle';

  @override
  String get tagName => 'İsim';

  @override
  String get tagColor => 'Renk';

  @override
  String get save => 'Kaydet';

  @override
  String get deleteTag => 'Etiketi sil';

  @override
  String get tagDeleted => 'Etiket silindi';

  @override
  String get undo => 'Geri al';

  @override
  String get tagStudy => 'Ders';

  @override
  String get tagWork => 'İş';

  @override
  String get tagReading => 'Okuma';

  @override
  String get focusDuration => 'Odak süresi';

  @override
  String setMinutes(int n) {
    return '$n dk ayarla';
  }

  @override
  String startA11y(int minutes, String tag) {
    return 'Odaklanmaya başla, $minutes dakika, $tag';
  }

  @override
  String focusOf(int n, int total) {
    return 'Odak $n/$total';
  }

  @override
  String treeGrowing(String tree) {
    return '$tree büyüyor';
  }

  @override
  String get lockNote =>
      'Telefonu kilitlemek sorun değil, uygulamadan çıkmak sorun.';

  @override
  String get finish => 'Bitir';

  @override
  String minutesLeftA11y(int n) {
    return '$n dakika kaldı';
  }

  @override
  String minutesElapsedA11y(int n) {
    return '$n dakika';
  }

  @override
  String focusMinutesDone(int n) {
    return '$n dakika odak';
  }

  @override
  String coinsEarned(int n) {
    return '+$n coin';
  }

  @override
  String newBadge(String name) {
    return 'Yeni rozet: $name';
  }

  @override
  String levelUp(int n, String title) {
    return '$n. seviyeye ulaştın: $title';
  }

  @override
  String startBreakMinutes(int n) {
    return '$n dk molaya başla';
  }

  @override
  String get skipBreak => 'Molayı atla';

  @override
  String breakStartsIn(int n) {
    return 'Mola $n sn sonra başlıyor';
  }

  @override
  String get noTreeTitle => 'İstatistiklerine eklendi';

  @override
  String get noTreeHint =>
      'Kronometrede 10 dakikadan kısa seanslar ağaç dikmez.';

  @override
  String leftAppReason(int n) {
    return 'Uygulamadan $n saniyeden uzun süre çıktın.';
  }

  @override
  String get leftAppReasonNow => 'Odak sırasında uygulamadan çıktın.';

  @override
  String get plantNewTree => 'Yeni bir ağaç dik';

  @override
  String get breakLong => 'Uzun mola';

  @override
  String get breathe => 'Nefes al';

  @override
  String upNext(int n, int total) {
    return 'Sıradaki: Odak $n/$total';
  }

  @override
  String get endBreak => 'Molayı bitir';

  @override
  String get startNextFocus => 'Sonraki odağa başla';

  @override
  String get comingSoon => 'Bu ekran yakında gelecek.';

  @override
  String get notNow => 'Şimdi değil';

  @override
  String get leaveWarningNow => 'Ağacın kurumak üzere, hemen geri dön.';

  @override
  String get notifPrimerTitle => 'Seans bitince haber verelim mi?';

  @override
  String get notifPrimerYes => 'Evet, haber ver';

  @override
  String get periodDay => 'Gün';

  @override
  String get periodWeek => 'Hafta';

  @override
  String get periodMonth => 'Ay';

  @override
  String get periodYear => 'Yıl';

  @override
  String get previousPeriod => 'Önceki dönem';

  @override
  String get nextPeriod => 'Sonraki dönem';

  @override
  String get statPlanted => 'Dikilen ağaç';

  @override
  String get statWithered => 'Kuruyan';

  @override
  String get statFocusTime => 'Odak süresi';

  @override
  String get treeCollection => 'Ağaç koleksiyonu';

  @override
  String get forestHint => 'Seansını görmek için bir ağaca dokun.';

  @override
  String get forestEmpty => 'Ormanın burada büyüyecek';

  @override
  String get plantFirstTree => 'İlk ağacı dik';

  @override
  String get witheredTree => 'Kuru ağaç';

  @override
  String clearFor(int n) {
    return '$n coin\'e temizle';
  }

  @override
  String get clearHint => 'İstatistiklerinde vazgeçilen seans olarak kalır.';

  @override
  String clearNotEnough(int n) {
    return 'Temizlemek için $n coin gerekiyor.';
  }

  @override
  String forestA11y(int planted, int withered) {
    return 'Orman: $planted ağaç, $withered kuru';
  }

  @override
  String get creatureFlowers => 'Ormanında çiçekler açtı!';

  @override
  String get creatureBee => 'Ormanına bir arı geldi!';

  @override
  String get creaturePond => 'Ormanında bir gölet belirdi!';

  @override
  String get creatureBirds => 'Ormanına kuşlar geldi!';

  @override
  String get share => 'Paylaş';

  @override
  String get shareToday => 'Bugün';

  @override
  String get shareThisWeek => 'Bu hafta';

  @override
  String get shareThisMonth => 'Bu ay';

  @override
  String shareCaption(int n, String period, String time) {
    return '$period $n ağaç · $time';
  }

  @override
  String get unlocked => 'Açık';

  @override
  String get storyPine =>
      'Çam ormanları Türkiye\'nin kıyılarını ve dağlarını kaplar, havayı reçine kokusuyla doldurur.';

  @override
  String get storyOlive =>
      'Zeytin ağaçları bin yıldan uzun yaşayabilir; dalı çok eskiden beri barışın simgesidir.';

  @override
  String get storyPlane =>
      'Anadolu\'da çınarlar köy meydanlarını yüzyıllarca gölgeler.';

  @override
  String get storyLinden =>
      'Ihlamur çiçekleri yaz başında sokakları kokutur, kurutulup sakinleştirici bir çay olur.';

  @override
  String get storyCedar =>
      'Toros sedirleri Toros Dağları\'nın yükseklerinde geniş, yassı dal katlarıyla büyür.';

  @override
  String get storyOak =>
      'Meşe yavaş büyür ve uzun yaşar; palamutları sincapları, alakargaları ve daha birçok hayvanı besler.';

  @override
  String get storyCherry =>
      'Kiraz baharda beyaz ve pembe çiçek açar; adı bugünkü Giresun olan Kerasus\'tan gelir.';

  @override
  String get storyJudas =>
      'Her nisan erguvanlar İstanbul Boğazı\'nın kıyılarını mora boyar.';

  @override
  String get liveFocusing => 'Odaklanıyor';

  @override
  String liveFocusingTag(String tag) {
    return 'Odaklanıyor · $tag';
  }

  @override
  String get liveBreak => 'Mola';

  @override
  String get liveTreePlanted => 'Ağaç dikildi!';

  @override
  String liveTreeStage(String stage, String tree) {
    return '$tree şu an $stage';
  }

  @override
  String get stageSeed => 'tohum';

  @override
  String get stageSapling => 'fidan';

  @override
  String get stageYoung => 'genç ağaç';

  @override
  String get stageMature => 'olgun ağaç';

  @override
  String get onboardingSkip => 'Geç';

  @override
  String get onboardingNext => 'İleri';

  @override
  String get onboardingStart => 'İlk ağacını dik';

  @override
  String get onboardingTitle1 => 'Odaklan, ağacın büyüsün.';

  @override
  String get onboardingBody1 =>
      'Her odak seansı bir ağaç diker. Odakta kal, büyümesini izle.';

  @override
  String get onboardingTitle2 => 'Uygulamadan çıkarsan ağacın kurur.';

  @override
  String get onboardingBody2 =>
      'Telefonu kilitlemek ya da aramaya bakmak sorun değil. Geri dönmek için birkaç saniyen var.';

  @override
  String get onboardingTitle3 => 'Her gün odaklan, ormanını büyüt.';

  @override
  String get onboardingBody3 =>
      'Ağaçların ormana dönüşür; çiçekler, kelebekler ve kuşlar gelir.';

  @override
  String onboardingPage(int n, int total) {
    return 'Sayfa $n/$total';
  }
}
