import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/rules/game_rules.dart';

/// Seans modu.
enum SessionMode { pomodoro, stopwatch }

/// Seans durumu.
enum SessionStatus { running, completed, withered }

/// Senkronize edilen tüm tablolarda ortak alanlar: UUID kimlik ve zaman damgaları.
mixin SyncColumns on Table {
  DateTimeColumn get createdAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get updatedAt => dateTime().clientDefault(DateTime.now)();

  /// Yumuşak silme: dolu ise kayıt silinmiş sayılır.
  DateTimeColumn get deletedAt => dateTime().nullable()();
}

/// Yeni UUID kimliği.
String newId() => const Uuid().v4();

class Sessions extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  TextColumn get mode => textEnum<SessionMode>()();

  /// Pomodoro'da planlanan süre; kronometrede boş.
  IntColumn get plannedSeconds => integer().nullable()();
  IntColumn get actualSeconds => integer().withDefault(const Constant(0))();
  TextColumn get status => textEnum<SessionStatus>()();
  TextColumn get tagId => text().nullable().references(Tags, #id)();
  TextColumn get speciesId => text().references(Species, #id)();
  IntColumn get coinsEarned => integer().withDefault(const Constant(0))();

  /// Pomodoro döngüsündeki sırası (örn. 4 odaktan 2.si).
  IntColumn get cycleIndex => integer().withDefault(const Constant(0))();
  BoolColumn get blockingUsed => boolean().withDefault(const Constant(false))();

  /// Kuru ağaç 20 coin'le ormandan temizlendiyse dolu. Seans istatistikte kalır.
  DateTimeColumn get clearedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Tags extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get name => text().withLength(min: 1, max: 20)();

  /// 8 renkten biri (0–7).
  // drift'in check kalıbı kendine başvurur; bilerek yapılıyor.
  IntColumn get colorIndex => integer().check(
    // ignore: recursive_getters
    colorIndex.isBetweenValues(0, 7),
  )();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Silinen etiket arşivlenir; eski seansların etiketi kaybolmaz.
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SpeciesData')
class Species extends Table with SyncColumns {
  /// Tür kimliği, örn. `cinar`.
  TextColumn get id => text()();
  BoolColumn get isUnlocked => boolean().withDefault(const Constant(false))();
  DateTimeColumn get unlockedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Badges extends Table with SyncColumns {
  /// Rozet kimliği, örn. `first_tree`. Yalnızca kazanılan rozetler yazılır.
  TextColumn get id => text()();
  DateTimeColumn get earnedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Tek satırlık tablo: kullanıcının ilerlemesi.
class UserProgress extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  IntColumn get coins => integer().withDefault(const Constant(0))();
  IntColumn get xp => integer().withDefault(const Constant(0))();
  IntColumn get currentStreak => integer().withDefault(const Constant(0))();
  IntColumn get bestStreak => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastFocusDate => dateTime().nullable()();
  IntColumn get streakFreezes => integer().withDefault(const Constant(0))();

  /// Günlük hedef. Yeni kayda [defaultDailyGoal] yazılır; buradaki 120 eski
  /// kurulumların tablosuyla aynı kalsın diye değişmez.
  IntColumn get dailyGoalMinutes =>
      integer().withDefault(const Constant(120))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Çiftlikteki ve depodaki her şey: tarlalar, hayvanlar, binalar, ağaçlar,
/// süsler ve alınan parseller.
@DataClassName('FarmItemRow')
class FarmItems extends Table with SyncColumns {
  /// Sabit kimlik: `field_1`, `cow_2`, `tree_cinar`, `parcel_left1`.
  /// İki cihazda aynı şey iki kez oluşmaz.
  TextColumn get id => text()();

  /// `FarmThing` adı ya da `cow`, `hen`, `parcel`.
  TextColumn get kind => text()();

  /// Kümes ve ahırda kat.
  IntColumn get tier => integer().withDefault(const Constant(1))();

  /// Tarlada ekili ürün; boşsa tarla boştur.
  TextColumn get crop => text().nullable()();

  /// Ağaçta tür kimliği.
  TextColumn get species => text().nullable()();

  /// Üründe biriken odak süresi. Yalnızca seans bitince artar.
  IntColumn get progressSeconds => integer().withDefault(const Constant(0))();

  /// Haritadaki karesi; ikisi de boşsa depodadır.
  IntColumn get cellI => integer().nullable()();
  IntColumn get cellJ => integer().nullable()();
  BoolColumn get flipped => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class CoachPlans extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get taskText => text()();

  /// Adımlar JSON olarak saklanır.
  TextColumn get steps => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Çevrimdışı yapılan değişiklikler; bağlantı gelince sunucuya gönderilir.
class SyncQueue extends Table {
  TextColumn get id => text().clientDefault(newId)();

  /// Değişen tablonun adı (belgedeki `table` alanı; `table` SQL'de ayrılmış kelime).
  TextColumn get targetTable => text().named('table_name')();
  TextColumn get recordId => text()();

  /// insert, update ya da delete.
  TextColumn get operation => text()();
  DateTimeColumn get createdAt => dateTime().clientDefault(DateTime.now)();

  @override
  Set<Column> get primaryKey => {id};
}
