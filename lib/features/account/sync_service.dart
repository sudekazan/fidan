import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/api.dart';
import '../../core/settings/settings.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/farm_repository.dart';
import '../farm/farm_editing.dart';

/// Sunucuda `user_progress` tek kayıt: cihazlar arası aynı kimlik.
const progressRemoteId = 'progress';

const _cursorKey = 'sync.cursor';
const _lastBackupKey = 'sync.lastBackupAt';

/// En son yedeklemede bilinen tablolar.
const _tablesKey = 'sync.tables';

/// Çiftlikten önce yedeklenen tablolar; [_tablesKey] yazılmamış cihazlar için.
const _tablesBeforeFarm = [
  'tags',
  'species',
  'badges',
  'user_progress',
  'coach_plans',
  'sessions',
];
const _batch = 500;

/// Bir tablo için: satırları JSON'a ve JSON'dan satıra çevirme.
class _TableSync<T extends DataClass> {
  _TableSync(this.name, this.table, this.fromJson);

  final String name;
  final TableInfo<Table, T> table;
  final T Function(Map<String, dynamic>) fromJson;

  Map<String, dynamic> toJson(DataClass row) => row.toJson();
}

/// Çevrimdışı öncelikli yedekleme (belge "Hesap ve yedekleme"):
/// - Değişiklikler `sync_queue`'da birikir, internet olunca gönderilir.
/// - Çakışmada `updatedAt` yeni olan kazanır (sunucu da aynı kuralla yazar).
/// - İlk senkronda önce sunucudaki veri alınır; kullanıcının hiç
///   değiştirmediği kayıtlar (ilk kurulum değerleri) sunucudakine bırakılır,
///   sonra cihazdaki tüm veri yüklenir. İki tarafta da ilerleme varsa coin,
///   seviye ve çiftlikte puanı (XP) yüksek olan taraf kazanır: yeni telefonda
///   girişten önce yapılan bir seans büyük çiftliği ezmesin.
/// - Sonradan eklenen bir tablo, giriş yapmış cihazlardan bir kez baştan
///   gönderilir.
class SyncService {
  SyncService(this._db, this._api, this._prefs, this._now);

  final AppDatabase _db;
  final FidanApi _api;
  final SharedPreferences _prefs;
  final DateTime Function() _now;

  // Sıra önemli: seanslar etiketlere bağlı (yabancı anahtar), etiketler önce.
  late final _tables = <_TableSync>[
    _TableSync<Tag>('tags', _db.tags, Tag.fromJson),
    _TableSync<SpeciesData>('species', _db.species, SpeciesData.fromJson),
    _TableSync<Badge>('badges', _db.badges, Badge.fromJson),
    _TableSync<UserProgressData>(
      'user_progress',
      _db.userProgress,
      UserProgressData.fromJson,
    ),
    _TableSync<FarmItemRow>('farm_items', _db.farmItems, FarmItemRow.fromJson),
    _TableSync<CoachPlan>('coach_plans', _db.coachPlans, CoachPlan.fromJson),
    _TableSync<Session>('sessions', _db.sessions, Session.fromJson),
  ];

  int _order(Map<String, dynamic> c) {
    final i = _tables.indexWhere((t) => t.name == c['table']);
    return i < 0 ? _tables.length : i;
  }

  _TableSync? _table(String name) =>
      _tables.where((t) => t.name == name).firstOrNull;

  DateTime? get lastBackupAt {
    final ms = _prefs.getInt(_lastBackupKey);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// Çıkışta: imleç ve son yedek zamanı silinir; cihazdaki veri kalır.
  Future<void> forget() async {
    await _prefs.remove(_cursorKey);
    await _prefs.remove(_tablesKey);
    await _prefs.remove(_lastBackupKey);
  }

  /// Önce al, sonra gönder. Hata olursa sıra ve imleç korunur, sonra yeniden
  /// denenir. Bu cihazdaki ilerlemenin yerine sunucudaki geçtiyse true.
  Future<bool> sync() async {
    final cursor = _prefs.getInt(_cursorKey);
    final first = cursor == null;
    final known = first
        ? const <String>[]
        : _prefs.getStringList(_tablesKey) ?? _tablesBeforeFarm;
    // Bu cihazdan hiç gönderilmemiş tablolar.
    final fresh = {
      for (final t in _tables)
        if (!known.contains(t.name)) t.name,
    };

    // Kayıtlar birbirine bağlı (seans → etiket): hepsi gelince bir arada yazılır.
    final changes = <Map<String, dynamic>>[];
    var next = fresh.isEmpty ? cursor! : 0;
    while (true) {
      final page = await _api.pull(next);
      changes.addAll(page.changes);
      next = page.cursor;
      if (!page.hasMore) break;
    }
    final restored = await _db.transaction(
      () async => _applyAll(changes, first: first, queuedAt: await _queued()),
    );

    // İki cihazda aynı yere konan şeyler üst üste kalmasın.
    if (changes.any((c) => c['table'] == 'farm_items')) {
      await FarmRepository(_db, _now).change((farm) => farm.settled());
    }

    await _push(all: fresh);
    await _prefs.setInt(_cursorKey, next);
    await _prefs.setStringList(_tablesKey, [for (final t in _tables) t.name]);
    await _prefs.setInt(_lastBackupKey, _now().millisecondsSinceEpoch);
    return restored;
  }

  /// Sırada bekleyen kayıtların (`tablo/kimlik`) son değişme zamanı.
  Future<Map<String, DateTime>> _queued() async =>
      _queuedAt(await _db.select(_db.syncQueue).get());

  static Map<String, DateTime> _queuedAt(List<SyncQueueData> queue) {
    final at = <String, DateTime>{};
    for (final q in queue) {
      final key = '${q.targetTable}/${q.recordId}';
      final prev = at[key];
      if (prev == null || q.createdAt.isAfter(prev)) at[key] = q.createdAt;
    }
    return at;
  }

  Future<bool> _applyAll(
    List<Map<String, dynamic>> changes, {
    required bool first,
    required Map<String, DateTime> queuedAt,
  }) async {
    // İlk senkronda kim daha ileride? Pozitif: sunucu, negatif: bu cihaz.
    var lead = 0;
    final progress = changes
        .where((c) => c['table'] == 'user_progress')
        .lastOrNull;
    if (first && progress != null) {
      final here = await _db.select(_db.userProgress).getSingleOrNull();
      final xp = (progress['data'] as Map)['xp'] as num? ?? 0;
      lead = xp.toInt() - (here?.xp ?? 0);
    }

    final rows = <String, Map<String, DataClass>>{};
    final ordered = [...changes]
      ..sort((a, b) => _order(a).compareTo(_order(b)));
    for (final c in ordered) {
      final t = _table(c['table'] as String);
      if (t == null) continue;
      final local = rows[t.name] ??= {
        for (final r in await _db.select(t.table).get())
          t.toJson(r)['id'] as String: r,
      };
      await _apply(t, c, local, first: first, lead: lead, queuedAt: queuedAt);
    }
    return lead > 0;
  }

  Future<void> _apply(
    _TableSync t,
    Map<String, dynamic> change,
    Map<String, DataClass> rows, {
    required bool first,
    required int lead,
    required Map<String, DateTime> queuedAt,
  }) async {
    final remoteAt = DateTime.parse(change['updatedAt'] as String);
    final data = Map<String, dynamic>.from(change['data'] as Map)
      ..['updatedAt'] = remoteAt.millisecondsSinceEpoch;
    final deletedAt = change['deletedAt'] as String?;
    data['deletedAt'] = deletedAt == null
        ? null
        : DateTime.parse(deletedAt).millisecondsSinceEpoch;

    // İlerleme satırının kimliği her cihazda farklı: yereldekine yaz.
    var id = change['id'] as String;
    if (t.name == 'user_progress' && rows.isNotEmpty) id = rows.keys.first;
    data['id'] = id;

    final local = rows[id];
    if (local != null) {
      final changedHere = queuedAt['${t.name}/$id'];
      final localAt = _later(t.toJson(local)['updatedAt'], changedHere);
      // İlk senkronda dokunulmamış kayıt sunucudakine bırakılır.
      final untouched = first && changedHere == null;
      final game = t.name == 'user_progress' || t.name == 'farm_items';
      if (!untouched && game && lead < 0) {
        // Bu cihaz ileride: kaydı sunucudakinden yeni say ki orada da kazansın.
        if (!localAt.isAfter(remoteAt)) {
          final newer = remoteAt.add(const Duration(seconds: 1));
          final now = _now();
          final at = now.isAfter(newer) ? now : newer;
          data
            ..clear()
            ..addAll(t.toJson(local))
            ..['updatedAt'] = at.millisecondsSinceEpoch;
        } else {
          return;
        }
      } else if (!untouched &&
          !(game && lead > 0) &&
          !remoteAt.isAfter(localAt)) {
        return;
      }
    }
    final row = t.fromJson(data);
    rows[id] = row;
    await _db
        .into(t.table)
        .insertOnConflictUpdate(row as Insertable<DataClass>);
  }

  DateTime _later(Object? updatedAtMs, DateTime? queued) {
    final row = DateTime.fromMillisecondsSinceEpoch(
      (updatedAtMs as num?)?.toInt() ?? 0,
    );
    return queued != null && queued.isAfter(row) ? queued : row;
  }

  /// Sırada bekleyenleri ve [all] tablolarının tamamını gönderir.
  Future<void> _push({required Set<String> all}) async {
    final queue = await _db.select(_db.syncQueue).get();
    final queuedAt = _queuedAt(queue);
    final changes = <Map<String, dynamic>>[];
    for (final t in _tables) {
      final rows = await _db.select(t.table).get();
      for (final r in rows) {
        final json = t.toJson(r);
        final id = json['id'] as String;
        final key = '${t.name}/$id';
        if (!all.contains(t.name) && !queuedAt.containsKey(key)) continue;
        final at = _later(json['updatedAt'], queuedAt[key]);
        final deleted = json['deletedAt'] as num?;
        final remoteId = t.name == 'user_progress' ? progressRemoteId : id;
        changes.add({
          'table': t.name,
          'id': remoteId,
          'data': {...json, 'id': remoteId},
          'updatedAt': at.toUtc().toIso8601String(),
          'deletedAt': deleted == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(deleted.toInt())
                    .toUtc()
                    .toIso8601String(),
        });
      }
    }
    for (var i = 0; i < changes.length; i += _batch) {
      await _api.push(
        changes.sublist(i, (i + _batch).clamp(0, changes.length)),
      );
    }
    // Yalnızca gönderilenleri sıradan sil; arada gelen değişiklik kalır.
    final sent = queue.map((q) => q.id).toList();
    if (sent.isNotEmpty) {
      await (_db.delete(_db.syncQueue)..where((q) => q.id.isIn(sent))).go();
    }
  }
}

final syncServiceProvider = Provider<SyncService>(
  (ref) => SyncService(
    ref.watch(appDatabaseProvider),
    ref.watch(fidanApiProvider),
    ref.watch(sharedPreferencesProvider),
    DateTime.now,
  ),
);
