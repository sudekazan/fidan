/// Oyunlaştırma kuralları: coin, XP ve seviye, seri, rozetler.
/// Hepsi saf fonksiyon; veritabanına dokunmaz, birim testleriyle korunur.
library;

/// Ağaç türü ve coin fiyatı (fiyat sırasıyla).
class SpeciesInfo {
  const SpeciesInfo(this.id, this.price, {this.pro = false});
  final String id;
  final int price;

  /// Pro'ya özel tür: coin'le açılmaz, Pro'yla gelir.
  final bool pro;
}

const speciesCatalog = [
  SpeciesInfo('cam', 0),
  SpeciesInfo('zeytin', 30),
  SpeciesInfo('cinar', 60),
  SpeciesInfo('ihlamur', 100),
  SpeciesInfo('sedir', 150),
  SpeciesInfo('mese', 220),
  SpeciesInfo('kiraz', 300),
  SpeciesInfo('erguvan', 400),
  // Pro'ya özel (EK A.3).
  SpeciesInfo('akcaagac', 0, pro: true),
  SpeciesInfo('manolya', 0, pro: true),
  SpeciesInfo('karlicam', 0, pro: true),
  SpeciesInfo('morsalkim', 0, pro: true),
];

/// Coin'le açılan 8 temel tür (Meyve Bahçesi rozeti bunlara bakar).
final baseSpecies = [
  for (final s in speciesCatalog)
    if (!s.pro) s,
];

/// Açık türlerden kaçı temel? Meyve Bahçesi rozetinde Pro türleri sayılmaz.
int openBaseSpecies(Iterable<String> open) =>
    baseSpecies.where((s) => open.contains(s.id)).length;

SpeciesInfo? speciesInfo(String id) =>
    speciesCatalog.where((s) => s.id == id).firstOrNull;

/// Kronometrede ve erken bitirilen seansta çiftliği ilerletmek için gereken
/// en kısa süre.
const minOpenFocus = Duration(minutes: 10);

// ---------------------------------------------------------------- Ağaç

/// Biten seans çiftliği ilerletir mi? [planned] süre dolduysa her zaman;
/// kronometrede (planned boş) ve erken bitirilende en az 10 dakikada.
bool plantsTree({required Duration? planned, required Duration focused}) =>
    focused >= minOpenFocus || planned != null && focused >= planned;

// ---------------------------------------------------------------- Coin

/// Tamamlanan bir seansın coin'i: döngü tamamlanınca +3, günün ilk seansı +1.
/// Pro'da 2 kat. Asıl coin çiftlikte toplanan ürünlerden gelir.
int coinsForSession({
  required bool plantedTree,
  required bool completesCycle,
  required bool firstTreeOfDay,
  bool isPro = false,
}) {
  if (!plantedTree) return 0;
  final coins = (completesCycle ? 3 : 0) + (firstTreeOfDay ? 1 : 0);
  return isPro ? coins * 2 : coins;
}

// ---------------------------------------------------------------- Günlük hedef

/// Yeni kullanıcının günlük hedefi (dk); ayarlardan değişir.
const defaultDailyGoal = 60;

// ---------------------------------------------------------------- XP ve seviye

/// Her odak dakikası 1 XP. Kuruyan seans XP vermez.
int xpForSession({required Duration focused, required bool withered}) =>
    withered ? 0 : focused.inMinutes;

/// [level] seviyesine ulaşmak için gereken toplam XP.
/// n'den n+1'e geçiş 60 × n XP: 2. seviye 60, 3. seviye 180, 10. seviye 2700.
int totalXpForLevel(int level) => 30 * level * (level - 1);

int levelForXp(int xp) {
  var level = 1;
  while (totalXpForLevel(level + 1) <= xp) {
    level++;
  }
  return level;
}

enum LevelTitle { seed, sprout, sapling, field, garden, farm }

LevelTitle titleForLevel(int level) {
  if (level >= 20) return LevelTitle.farm;
  if (level >= 15) return LevelTitle.garden;
  if (level >= 10) return LevelTitle.field;
  if (level >= 6) return LevelTitle.sapling;
  if (level >= 3) return LevelTitle.sprout;
  return LevelTitle.seed;
}

/// Seviye çubuğu için: bu seviyede toplanan ve gereken XP.
class LevelProgress {
  LevelProgress.fromXp(int xp)
    : level = levelForXp(xp),
      xpIntoLevel = xp - totalXpForLevel(levelForXp(xp)),
      xpForNext = 60 * levelForXp(xp);

  final int level;
  final int xpIntoLevel;
  final int xpForNext;

  double get fraction => xpIntoLevel / xpForNext;
}

// ---------------------------------------------------------------- Seri

/// Seri koruyucu kuralı: ücretsizde her 7 günde 1 (en fazla 2),
/// Pro'da her 5 günde 1 (en fazla 3).
class FreezeRule {
  const FreezeRule({required this.every, required this.max});
  static const free = FreezeRule(every: 7, max: 2);
  static const pro = FreezeRule(every: 5, max: 3);

  final int every;
  final int max;
}

class StreakState {
  const StreakState({
    this.current = 0,
    this.best = 0,
    this.freezes = 0,
    this.lastFocusDate,
  });

  final int current;
  final int best;
  final int freezes;

  /// Son ağaç dikilen gün (yerel tarih).
  final DateTime? lastFocusDate;

  @override
  bool operator ==(Object other) =>
      other is StreakState &&
      other.current == current &&
      other.best == best &&
      other.freezes == freezes &&
      other.lastFocusDate == lastFocusDate;

  @override
  int get hashCode => Object.hash(current, best, freezes, lastFocusDate);

  @override
  String toString() =>
      'StreakState(current: $current, best: $best, freezes: $freezes, last: $lastFocusDate)';
}

DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

/// İki yerel tarih arasındaki gün farkı (yaz saatinden etkilenmez).
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// [day] gününde bir ağaç dikildi: seriyi günceller.
/// Aynı gün: değişmez. Ertesi gün: +1. Tek gün kaçmışsa ve koruyucu varsa
/// koruyucu kullanılır, seri +1. Daha uzun aralıkta seri 1'den başlar.
StreakState onTreePlanted(
  StreakState s,
  DateTime day, {
  FreezeRule rule = FreezeRule.free,
}) {
  final today = _day(day);
  final last = s.lastFocusDate;
  var current = s.current;
  var freezes = s.freezes;

  if (last != null && daysBetween(last, today) <= 0) return s;

  final gap = last == null ? null : daysBetween(last, today);
  if (gap == 1) {
    current += 1;
  } else if (gap == 2 && freezes > 0) {
    freezes -= 1;
    current += 1;
  } else {
    current = 1;
  }

  if (current % rule.every == 0 && freezes < rule.max) freezes += 1;

  return StreakState(
    current: current,
    best: current > s.best ? current : s.best,
    freezes: freezes,
    lastFocusDate: today,
  );
}

/// Bugün ekranda gösterilecek seri. Seri bozulduysa 0.
int visibleStreak(StreakState s, DateTime now) {
  final last = s.lastFocusDate;
  if (last == null) return 0;
  final gap = daysBetween(last, now);
  if (gap <= 1) return s.current;
  if (gap == 2 && s.freezes > 0) return s.current;
  return 0;
}

/// Seri bozuldu mu? (Cesaretlendirici mesajı göstermek için.)
bool streakLost(StreakState s, DateTime now) =>
    s.current > 0 && visibleStreak(s, now) == 0;

// ---------------------------------------------------------------- Rozetler

enum BadgeId {
  firstTree('first_tree'),
  earlyBird('early_bird'),
  nightOwl('night_owl'),
  streak3('streak_3'),
  streak7('streak_7'),
  streak30('streak_30'),
  streak100('streak_100'),
  marathon('marathon'),
  fullCycle('full_cycle'),
  loyal('loyal'),
  hours10('hours_10'),
  hours100('hours_100'),
  grove('grove'),
  collector('collector');

  const BadgeId(this.id);

  /// Veritabanındaki kimlik.
  final String id;

  static BadgeId? fromId(String id) {
    for (final b in values) {
      if (b.id == id) return b;
    }
    return null;
  }
}

/// Erkenci: bitiş saati 04:00–08:59.
bool isEarlyBirdTime(DateTime endedAt) => endedAt.hour >= 4 && endedAt.hour < 9;

/// Gece Kuşu: bitiş saati 22:00–03:59.
bool isNightOwlTime(DateTime endedAt) => endedAt.hour >= 22 || endedAt.hour < 4;

/// Rozet hesabı için gereken özet sayılar.
class BadgeStats {
  const BadgeStats({
    this.treesPlanted = 0,
    this.earlyBirdSessions = 0,
    this.nightOwlSessions = 0,
    this.currentStreak = 0,
    this.longestSession = Duration.zero,
    this.fullCycleCompleted = false,
    this.consecutiveCompleted = 0,
    this.totalFocus = Duration.zero,
    this.unlockedSpecies = 1,
  });

  final int treesPlanted;
  final int earlyBirdSessions;
  final int nightOwlSessions;
  final int currentStreak;
  final Duration longestSession;

  /// 4 odaklık bir döngü kesintisiz tamamlandı mı?
  final bool fullCycleCompleted;

  /// Kurumadan arka arkaya tamamlanan seans sayısı.
  final int consecutiveCompleted;
  final Duration totalFocus;
  final int unlockedSpecies;
}

/// Özet sayılara göre kazanılmış tüm rozetler.
Set<BadgeId> earnedBadges(BadgeStats s) => {
  if (s.treesPlanted >= 1) BadgeId.firstTree,
  if (s.earlyBirdSessions >= 5) BadgeId.earlyBird,
  if (s.nightOwlSessions >= 5) BadgeId.nightOwl,
  if (s.currentStreak >= 3) BadgeId.streak3,
  if (s.currentStreak >= 7) BadgeId.streak7,
  if (s.currentStreak >= 30) BadgeId.streak30,
  if (s.currentStreak >= 100) BadgeId.streak100,
  if (s.longestSession >= const Duration(minutes: 90)) BadgeId.marathon,
  if (s.fullCycleCompleted) BadgeId.fullCycle,
  if (s.consecutiveCompleted >= 20) BadgeId.loyal,
  if (s.totalFocus >= const Duration(hours: 10)) BadgeId.hours10,
  if (s.totalFocus >= const Duration(hours: 100)) BadgeId.hours100,
  if (s.treesPlanted >= 100) BadgeId.grove,
  if (s.unlockedSpecies >= baseSpecies.length) BadgeId.collector,
};
