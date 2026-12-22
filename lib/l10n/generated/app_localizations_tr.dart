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

  @override
  String levelLabel(int n, String title) {
    return 'Seviye $n · $title';
  }

  @override
  String xpToNext(int level, int xp) {
    return '$level. seviyeye $xp XP kaldı';
  }

  @override
  String xpProgressA11y(int done, int need) {
    return '$need XP\'nin $done XP\'si';
  }

  @override
  String get statCoins => 'Coin';

  @override
  String get statStreak => 'Seri';

  @override
  String get statBestStreak => 'En uzun seri';

  @override
  String daysCount(int n) {
    return '$n gün';
  }

  @override
  String streakFreezes(int n) {
    return 'Koruyucu $n/2';
  }

  @override
  String get badgesTitle => 'Rozetler';

  @override
  String badgesCount(int n, int total) {
    return '$n/$total';
  }

  @override
  String get myTags => 'Etiketlerim';

  @override
  String get settings => 'Ayarlar';

  @override
  String get badgeHowFirstTree => 'İlk ağacını dik';

  @override
  String get badgeHowEarlyBird => 'Saat 09:00\'dan önce 5 seans tamamla';

  @override
  String get badgeHowNightOwl => 'Saat 22:00\'den sonra 5 seans tamamla';

  @override
  String get badgeHowStreak3 => '3 günlük seriye ulaş';

  @override
  String get badgeHowStreak7 => '7 günlük seriye ulaş';

  @override
  String get badgeHowStreak30 => '30 günlük seriye ulaş';

  @override
  String get badgeHowStreak100 => '100 günlük seriye ulaş';

  @override
  String get badgeHowMarathon => 'Tek seferde 90 dk odaklan';

  @override
  String get badgeHowFullCycle =>
      '4 odaklık bir Pomodoro döngüsünü kesintisiz tamamla';

  @override
  String get badgeHowLoyal =>
      'Hiç ağaç kurutmadan arka arkaya 20 seans tamamla';

  @override
  String get badgeHowHours10 => 'Toplam 10 saat odaklan';

  @override
  String get badgeHowHours100 => 'Toplam 100 saat odaklan';

  @override
  String get badgeHowGrove => '100 ağaç dik';

  @override
  String get badgeHowCollector => '8 ağaç türünün hepsini aç';

  @override
  String badgeEarnedOn(String date) {
    return '$date tarihinde kazanıldı';
  }

  @override
  String get badgeNotEarned => 'Henüz kazanılmadı';

  @override
  String badgeLockedA11y(String name) {
    return '$name, kilitli';
  }

  @override
  String badgeEarnedA11y(String name) {
    return '$name, kazanıldı';
  }

  @override
  String get tagsEmpty => 'Henüz etiket yok';

  @override
  String get settingsTimer => 'Zamanlayıcı';

  @override
  String get settingsFocusRules => 'Odak kuralı';

  @override
  String get settingsSoundHaptics => 'Ses ve titreşim';

  @override
  String get settingsNotifications => 'Bildirimler';

  @override
  String get settingsAppearance => 'Görünüm';

  @override
  String get settingsData => 'Veriler';

  @override
  String get settingFocus => 'Odak süresi';

  @override
  String get settingShortBreak => 'Kısa mola';

  @override
  String get settingLongBreak => 'Uzun mola';

  @override
  String get settingLongBreakEvery => 'Uzun mola aralığı';

  @override
  String focusesCount(int n) {
    return '$n odakta bir';
  }

  @override
  String get settingAutoBreak => 'Molayı otomatik başlat';

  @override
  String get settingAutoFocus => 'Sonraki odağı otomatik başlat';

  @override
  String get settingGrace => 'Tanınan süre';

  @override
  String get settingGraceHint =>
      'Uygulamadan çıkınca ağacın kurumadan önce tanınan süre.';

  @override
  String secondsShort(int n) {
    return '$n sn';
  }

  @override
  String get settingHaptics => 'Titreşim';

  @override
  String get settingDailyReminder => 'Günlük hatırlatma';

  @override
  String get settingReminderTime => 'Hatırlatma saati';

  @override
  String get settingStreakReminder => 'Seri hatırlatması';

  @override
  String get settingStreakReminderHint =>
      'O gün odaklanmadıysan saat 20:00\'de.';

  @override
  String get settingTheme => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get settingLanguage => 'Dil';

  @override
  String get languageSystem => 'Sistem';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get exportData => 'Verileri dışa aktar';

  @override
  String get deleteAllData => 'Tüm verileri sil';

  @override
  String get deleteAllTitle => 'Tüm veriler silinsin mi?';

  @override
  String get deleteAllBody =>
      'Ağaçların, seansların, coin\'lerin, rozetlerin ve etiketlerin bu cihazdan silinir. Bu işlem geri alınamaz.';

  @override
  String deleteAllPrompt(String word) {
    return 'Onaylamak için $word yaz';
  }

  @override
  String get deleteWord => 'SİL';

  @override
  String get deleteAllConfirm => 'Her şeyi sil';

  @override
  String get deleteAllDone => 'Tüm veriler silindi';

  @override
  String get cancel => 'İptal';

  @override
  String get statsEmpty =>
      'İlk seansını tamamlayınca istatistiklerin burada görünecek.';

  @override
  String get statCompleted => 'Tamamlanan seans';

  @override
  String changeUp(int n) {
    return 'Öncekine göre +%$n';
  }

  @override
  String changeDown(int n) {
    return 'Öncekine göre −%$n';
  }

  @override
  String completionRate(int n) {
    return '%$n tamamlandı';
  }

  @override
  String streakNow(String days) {
    return 'Şu an $days';
  }

  @override
  String get statsTimeline => 'Odak zaman çizelgesi';

  @override
  String get statsByTag => 'Etiketlere göre';

  @override
  String get statsHours => 'En verimli saatler';

  @override
  String get statsHoursHint => 'Son 30 gün';

  @override
  String barTooltip(int n, String time) {
    return '$time · $n seans';
  }

  @override
  String tagShare(int percent, String time) {
    return '$time · %$percent';
  }

  @override
  String statsChartA11y(String total) {
    return 'Bu dönemde $total odak';
  }

  @override
  String statsHoursA11y(String day, String hour) {
    return 'En çok $day günü saat $hour civarında odaklandın';
  }

  @override
  String get account => 'Hesap';

  @override
  String get accountBackupTitle => 'Ormanını yedekle';

  @override
  String get accountBackupBody =>
      'Telefonunu değiştirir ya da kaybedersen ağaçların kaybolmasın diye giriş yap.';

  @override
  String get signInWithApple => 'Apple ile giriş yap';

  @override
  String get appleAccount => 'Apple hesabı';

  @override
  String lastBackup(String time) {
    return 'Son yedekleme: $time';
  }

  @override
  String get neverBackedUp => 'Henüz yedeklenmedi';

  @override
  String get backupNow => 'Şimdi yedekle';

  @override
  String get backingUp => 'Yedekleniyor…';

  @override
  String get backupDone => 'Yedekleme tamamlandı';

  @override
  String get backupFailed =>
      'Yedeklenemedi. Verilerin bu telefonda güvende, sonra yeniden deneriz.';

  @override
  String get signInFailed => 'Giriş yapılamadı. Lütfen tekrar dene.';

  @override
  String get signOut => 'Çıkış yap';

  @override
  String get signOutHint => 'Verilerin bu telefonda kalır.';

  @override
  String get deleteAccount => 'Hesabı sil';

  @override
  String get deleteAccountTitle => 'Hesabın silinsin mi?';

  @override
  String get deleteAccountBody =>
      'Sunucudaki tüm yedeklerin silinir ve Fidan\'ın Apple hesabına erişimi kaldırılır. Bu işlem geri alınamaz.';

  @override
  String get deleteAccountLocal => 'Bu telefondaki verileri de sil';

  @override
  String get accountDeleted => 'Hesabın silindi';

  @override
  String get accountDeleteFailed =>
      'Hesap silinemedi. İnternet bağlantını kontrol edip tekrar dene.';

  @override
  String get signInSuggestTitle => 'Ormanın kaybolmasın, yedekle.';
}
