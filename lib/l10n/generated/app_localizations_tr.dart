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
  String get giveUpKeep => 'Devam et';

  @override
  String leaveWarning(int n) {
    return 'Ağacın kurumak üzere, $n saniye içinde geri dön.';
  }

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
  String leftAppReason(int n) {
    return 'Uygulamadan $n saniyeden uzun süre çıktın.';
  }

  @override
  String get leftAppReasonNow => 'Odak sırasında uygulamadan çıktın.';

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
  String streakFreezes(int n, int max) {
    return 'Koruyucu $n/$max';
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

  @override
  String get treeMaple => 'Akçaağaç';

  @override
  String get treeMagnolia => 'Manolya';

  @override
  String get treeSnowPine => 'Karlı Çam';

  @override
  String get treeWisteria => 'Mor Salkım';

  @override
  String get storyMaple =>
      'Anadolu akçaağaçları her sonbahar dağ yamaçlarını kızıla ve turuncuya boyar.';

  @override
  String get storyMagnolia =>
      'Manolyalar arılardan bile önce çiçek açtı; ilk ziyaretçileri böceklerdi.';

  @override
  String get storySnowPine =>
      'Kış zirvelerinde çamlar karı dallarında taşır, yıl boyu yeşil kalır.';

  @override
  String get storyWisteria =>
      'Mor salkım eski bahçe duvarlarına tırmanır, baharda sokakları mor salkımlarla doldurur.';

  @override
  String get proBadge => 'PRO';

  @override
  String get proIncluded => 'Pro ile gelir';

  @override
  String get proTitle => 'Fidan Pro';

  @override
  String get proSubtitle => 'Ormanını zenginleştir, daha derin odaklan.';

  @override
  String get proBenefitCoach => 'Odak koçu';

  @override
  String get proBenefitBlocking => 'Sınırsız uygulama engelleme';

  @override
  String get proBenefitTrees => 'Özel ağaçlar ve 2 kat coin';

  @override
  String get proBenefitStats => 'Tüm istatistikler ve 8 ses';

  @override
  String get planYearly => 'Yıllık';

  @override
  String get planMonthly => 'Aylık';

  @override
  String get planLifetime => 'Ömür boyu';

  @override
  String planPerMonth(String price) {
    return '$price / ay';
  }

  @override
  String planTrial(int days) {
    return '$days gün ücretsiz deneme';
  }

  @override
  String get planOneTime => 'Tek seferlik ödeme';

  @override
  String planSave(int percent) {
    return '%$percent indirim';
  }

  @override
  String startTrial(int days) {
    return '$days gün ücretsiz dene';
  }

  @override
  String get subscribeNow => 'Abone ol';

  @override
  String get buyLifetime => 'Ömür boyu satın al';

  @override
  String trialTerms(String date, String price) {
    return '$date tarihine kadar ücretsiz, sonra yılda $price. İstediğin zaman Ayarlar\'dan iptal edebilirsin.';
  }

  @override
  String yearlyTerms(String price) {
    return 'Yılda $price, kendiliğinden yenilenir. İstediğin zaman Ayarlar\'dan iptal edebilirsin.';
  }

  @override
  String monthlyTerms(String price) {
    return 'Ayda $price, kendiliğinden yenilenir. İstediğin zaman Ayarlar\'dan iptal edebilirsin.';
  }

  @override
  String lifetimeTerms(String price) {
    return 'Bir kez $price. Sonsuza kadar senin.';
  }

  @override
  String get restorePurchases => 'Satın alımları geri yükle';

  @override
  String get termsOfUse => 'Kullanım koşulları';

  @override
  String get privacyPolicy => 'Gizlilik politikası';

  @override
  String get purchaseFailed =>
      'Ödeme tamamlanamadı, hesabından ücret alınmadı.';

  @override
  String get purchasesUnavailable =>
      'Satın alma şu an kullanılamıyor. Lütfen daha sonra tekrar dene.';

  @override
  String get restoreDone => 'Pro\'n geri geldi.';

  @override
  String get restoreNone => 'Geri yüklenecek satın alım bulunamadı.';

  @override
  String get restoreFailed =>
      'Satın alımlar geri yüklenemedi. İnternet bağlantını kontrol edip tekrar dene.';

  @override
  String get proThanksTitle => 'Fidan Pro\'ya hoş geldin!';

  @override
  String get proThanksBody =>
      'Fidan\'ı desteklediğin için teşekkürler. Ormanın artık daha zengin.';

  @override
  String get proThanksButton => 'Hadi odaklanalım';

  @override
  String get close => 'Kapat';

  @override
  String get tryPro => 'Fidan Pro\'yu dene';

  @override
  String get tryProBody => 'Özel ağaçlar, tüm istatistikler, koç ve fazlası.';

  @override
  String proPlanLabel(String plan) {
    return 'Fidan Pro · $plan';
  }

  @override
  String proRenews(String date) {
    return '$date tarihinde yenilenir';
  }

  @override
  String proEnds(String date) {
    return '$date tarihinde biter';
  }

  @override
  String get proForever => 'Sonsuza kadar senin';

  @override
  String get statsProLocked =>
      'Ücretsiz sürüm son 30 günü gösterir. Tüm geçmişin için Pro\'ya geç.';

  @override
  String get statsHoursLocked => 'En verimli saatlerini Pro ile gör.';

  @override
  String get getPro => 'Pro\'ya geç';

  @override
  String get exportCsv => 'CSV olarak dışa aktar';

  @override
  String tagLimit(int n) {
    return 'Ücretsiz sürümde $n etiket var. Sınırsız etiket için Pro\'ya geç.';
  }

  @override
  String get coachTitle => 'Odak koçu';

  @override
  String get coachSplitTitle => 'Görevi böl';

  @override
  String get coachSplitBody =>
      'Yapman gerekeni yaz. Koçun onu 25 dakikalık adımlara bölsün.';

  @override
  String get coachTaskLabel => 'Görevin';

  @override
  String get coachTaskHint =>
      'örn. Optimizasyon finaline çalış, 3. haftanın slaytları';

  @override
  String get coachSplit => 'Adımlara böl';

  @override
  String get coachThinking => 'Koçun düşünüyor…';

  @override
  String coachStepLabel(int n) {
    return '$n. adım';
  }

  @override
  String get coachStartFirst => 'İlk adımı başlat';

  @override
  String get coachNewTask => 'Yeni görev';

  @override
  String get coachPrivacy =>
      'Koça yalnızca yazdığın görev ve özet istatistikler gönderilir.';

  @override
  String get coachFailed => 'Koç yanıt veremedi. Lütfen tekrar dene.';

  @override
  String get coachUnavailable => 'Koç şu an kullanılamıyor.';

  @override
  String get coachSignIn =>
      'Koçu kullanmak için giriş yap. Planların yedeğinle birlikte saklanır.';

  @override
  String get coachWeeklyTitle => 'Geçen hafta';

  @override
  String coachWeeklyTip(String tip) {
    return 'Şunu dene: $tip';
  }

  @override
  String get coachWeeklyEmpty =>
      'Bu hafta birkaç seans tamamla, koçun gelecek pazartesi onlara bakacak.';

  @override
  String get coachSample => 'Örnek';

  @override
  String get coachSampleTask =>
      'Optimizasyon finaline çalış, 3. haftanın slaytları';

  @override
  String get coachSampleStep1 =>
      '3. haftanın slaytlarına göz at, önemli formülleri işaretle';

  @override
  String get coachSampleStep2 =>
      'Formülleri tek sayfalık bir özete yeniden yaz';

  @override
  String get coachSampleStep3 => 'Slaytlardaki iki alıştırma sorusunu çöz';

  @override
  String get coachSampleWeekly =>
      'En verimli saatlerin 10:00–12:00. Zor dersleri bu saatlere koy.';

  @override
  String get soundRain => 'Yağmur';

  @override
  String get soundForest => 'Orman';

  @override
  String get soundCafe => 'Kafe';

  @override
  String get soundWaves => 'Dalga';

  @override
  String get soundFireplace => 'Şömine';

  @override
  String get soundWind => 'Rüzgâr';

  @override
  String get soundBrownNoise => 'Kahverengi gürültü';

  @override
  String get soundNightInsects => 'Gece böcekleri';

  @override
  String get soundChimes => 'Rüzgâr çanları';

  @override
  String get soundBird => 'Kuş sesi';

  @override
  String get soundGong => 'Yumuşak gong';

  @override
  String get soundOff => 'Kapalı';

  @override
  String soundPillOn(String name) {
    return '$name · Açık';
  }

  @override
  String get soundPillOff => 'Ses · Kapalı';

  @override
  String get backgroundSound => 'Arka plan sesi';

  @override
  String get settingCompletionSound => 'Bitiş sesi';

  @override
  String get settingForestSounds => 'Orman sesleri';

  @override
  String get blockingTitle => 'Uygulama engelleme';

  @override
  String get blockingIntro =>
      'Ağacın büyürken dikkatini dağıtan uygulamaları engelle. iOS, Ekran Süresi izni isteyecek. Apple seçtiğin uygulamaları Fidan\'a hiçbir zaman söylemez.';

  @override
  String get blockingAllow => 'Ekran Süresi\'ne izin ver';

  @override
  String get blockingDenied =>
      'Ekran Süresi izni kapalı. iPhone Ayarlar > Ekran Süresi\'nden açabilirsin.';

  @override
  String get blockingMode => 'Mod';

  @override
  String get blockingModeOff => 'Kapalı';

  @override
  String get blockingModeFocus => 'Yalnızca odak sırasında';

  @override
  String get blockingChoose => 'Engellenecekler';

  @override
  String get blockingNone => 'Yok';

  @override
  String blockingCount(int apps, int categories) {
    return '$apps uygulama · $categories kategori';
  }

  @override
  String get blockingFreeNote =>
      'Ücretsiz: en fazla 3 uygulama. Pro: sınırsız uygulama ve kategori.';

  @override
  String get blockingLimitTitle => 'Ücretsiz planda en fazla 3 uygulama';

  @override
  String get blockingLimitBody =>
      'Fidan Pro sınırsız uygulamayı ve Sosyal, Oyunlar gibi kategorilerin tamamını engeller.';

  @override
  String get blockingPickerTitle => 'Uygulama seç';

  @override
  String get blockingHowItWorks =>
      'Seans başlayınca seçtiğin uygulamalar açılmaz. Seans bitince ya da vazgeçince yeniden açılır.';

  @override
  String get doneLabel => 'Bitti';

  @override
  String get farmPreviewGroup => 'Deneme';

  @override
  String get farmPreview => 'Çiftlik haritası denemesi';

  @override
  String get farmPreviewStart => 'Başlangıç';

  @override
  String get farmPreviewMiddle => 'Orta';

  @override
  String get farmPreviewFull => 'Dolu';

  @override
  String farmPreviewFrames(int fps, int worst) {
    return '$fps kare/sn · $worst ms';
  }

  @override
  String get farmEdit => 'Düzenle';

  @override
  String get farmEditTitle => 'Çiftliğini düzenle';

  @override
  String get farmEditDone => 'Bitti';

  @override
  String get farmDecor => 'Süsler';

  @override
  String get farmStorage => 'Depodan birine dokun, yerini seç';

  @override
  String get farmStorageEmpty => 'Depon boş';

  @override
  String get farmPlaceHere => 'Buraya koy';

  @override
  String get farmStoreItem => 'Depoya kaldır';

  @override
  String get farmTurnItem => 'Çevir';

  @override
  String get farmNoRoom => 'Boş yer kalmadı';

  @override
  String get farmRegionLeftMeadow => 'Sol Çayır';

  @override
  String get farmRegionRightMeadow => 'Sağ Çayır';

  @override
  String get farmRegionUpper => 'Yukarı Çayır';

  @override
  String get farmRegionTop => 'Uzak Çayır';

  @override
  String get farmRegionFarBank => 'Karşı Kıyı';

  @override
  String farmRegionLevel(int n) {
    return 'Seviye $n';
  }

  @override
  String farmRegionInfo(int n) {
    return '$n karelik arazi. Çiftliğinle birleşir, üstüne istediğini koyarsın.';
  }

  @override
  String farmRegionOpen(int n) {
    return '$n coin ile satın al';
  }

  @override
  String farmRegionNeedsLevel(int n) {
    return '$n. seviyede açılır';
  }

  @override
  String farmNeedsCoins(int n) {
    return '$n coin daha gerekiyor';
  }

  @override
  String get farmDecorPath => 'Taş yol';

  @override
  String get farmDecorFence => 'Çit';

  @override
  String get farmDecorFlowerBed => 'Çiçek tarhı';

  @override
  String get farmDecorBench => 'Bank';

  @override
  String get farmDecorLantern => 'Fener';

  @override
  String get farmDecorScarecrow => 'Korkuluk';

  @override
  String get farmDecorWell => 'Kuyu';

  @override
  String get farmDecorFountain => 'Çeşme';

  @override
  String get farmDecorWindmill => 'Yel değirmeni';

  @override
  String get farmParcelNeighbor => 'Önce arazine bitişik parseli al';

  @override
  String get farmParcelUpper => 'Önce yukarıdaki parsellerin tamamını al';

  @override
  String get tabFarm => 'Çiftlik';

  @override
  String get farmCollectAll => 'Hepsini topla';

  @override
  String get farmDragSickle => 'Orağı tarlada sürükle';

  @override
  String get farmDragSeed => 'Tohumu tarlada sürükle';

  @override
  String get farmSickle => 'Biç';

  @override
  String get farmCropWheat => 'Buğday';

  @override
  String get farmCropSunflower => 'Ayçiçeği';

  @override
  String get farmCropGrape => 'Üzüm';

  @override
  String get farmMilk => 'Süt';

  @override
  String get farmEggs => 'Yumurta';

  @override
  String get farmFruit => 'Meyve';

  @override
  String farmProgress(int done, int total) {
    return '$done / $total dk';
  }

  @override
  String farmFocusMore(int n) {
    return '$n dakika daha odaklan, hazır olsun.';
  }

  @override
  String get farmClose => 'Kapat';

  @override
  String farmFocusFor(int n) {
    return '$n dk odaklan';
  }

  @override
  String get farmShop => 'Dükkân';

  @override
  String get farmShopAnimals => 'Hayvanlar';

  @override
  String get farmShopBuildings => 'Binalar';

  @override
  String get farmShopTrees => 'Ağaçlar';

  @override
  String get farmHen => 'Tavuk';

  @override
  String get farmCow => 'İnek';

  @override
  String get farmField => 'Tarla';

  @override
  String get farmCoop => 'Kümes';

  @override
  String get farmBarn => 'Ahır';

  @override
  String get farmCoopBigger => 'Daha büyük kümes';

  @override
  String get farmBarnBigger => 'Daha büyük ahır';

  @override
  String farmOwnedCount(int have, int max) {
    return '$have / $max';
  }

  @override
  String farmYield(int coins, int n) {
    return '$n dk\'da $coins coin';
  }

  @override
  String get farmComesWithHen => '1 tavukla gelir';

  @override
  String get farmComesWithCow => '1 inekle gelir';

  @override
  String farmHoldsHens(int n) {
    return '$n tavukluk yer';
  }

  @override
  String farmHoldsCows(int n) {
    return '$n ineklik yer';
  }

  @override
  String get farmFree => 'Ücretsiz';

  @override
  String get farmOnFarm => 'Çiftliğinde';

  @override
  String get farmAllBought => 'Hepsini aldın';

  @override
  String get farmNeedsCoop => 'Önce kümes al';

  @override
  String get farmNeedsBarn => 'Önce ahır al';

  @override
  String get farmNeedsBiggerCoop => 'Önce kümesi büyüt';

  @override
  String get farmNeedsBiggerBarn => 'Önce ahırı büyüt';

  @override
  String farmLevelTitle(int n) {
    return '$n. seviye!';
  }

  @override
  String get farmLevelNew => 'Çiftliğinde yeni açılanlar';

  @override
  String get farmLevelNothing => 'Her seansla çiftliğin büyümeye devam ediyor.';

  @override
  String get farmNewLand => 'Yeni arazi';

  @override
  String get farmOpenShop => 'Dükkânı aç';

  @override
  String focusPlanTitle(int n) {
    return '$n dakika sonra çiftlikte';
  }

  @override
  String get focusPlanStopwatch => 'Çiftliğinde büyüyenler';

  @override
  String get focusWillBeReady => 'Hazır olur';

  @override
  String focusWillNeed(int n) {
    return '$n dk kalır';
  }

  @override
  String get focusReadyNow => 'Hazır';

  @override
  String get focusWaiting =>
      'Toplanmayı bekleyen ürünlerin var. Toplarsan yenisi büyümeye başlar.';

  @override
  String get focusEmptyField =>
      'Boş tarlan var. Tohum ekersen sen odaklanırken büyür.';

  @override
  String get focusFirstPrompt => 'İlk odağına hazır mısın?';

  @override
  String get focusFarmWorking => 'Çiftlik çalışıyor';

  @override
  String get giveUpQuestion =>
      'Bu seansın dakikaları çiftliğine yazılmaz. Emin misin?';

  @override
  String get focusMissed =>
      'Bu sefer olmadı. Çiftliğin bıraktığın gibi duruyor.';

  @override
  String get focusTryAgain => 'Yeniden dene';

  @override
  String get resultHarvest => 'Hasat vakti!';

  @override
  String get resultGrew => 'Çiftliğin büyüdü!';

  @override
  String get resultTooShort =>
      'Kronometrede 10 dakikadan kısa seanslar çiftliği ilerletmez.';

  @override
  String get resultCollect => 'Toplanacaklar';

  @override
  String get resultOnTheWay => 'Yolda';

  @override
  String get resultKept => 'Ara versen de biriken dakikalar kaybolmaz.';

  @override
  String resultCollected(int n) {
    return 'Toplandı: +$n coin';
  }

  @override
  String get breakHarvest => 'Çiftliğinde toplanacak ürünler var';

  @override
  String liveReadyAtEnd(String names) {
    return 'Bitince hazır: $names';
  }
}
