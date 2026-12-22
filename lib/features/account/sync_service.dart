import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/api.dart';
import '../../core/settings/settings.dart';
import '../../data/database/app_database.dart';

/// Sunucuda `user_progress` tek kayıt: cihazlar arası aynı kimlik.
const progressRemoteId = 'progress';

const _cursorKey = 'sync.cursor';
const _lastBackupKey = 'sync.lastBackupAt';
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
///   sonra cihazdaki tüm veri yüklenir.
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
    await _prefs.remove(_lastBackupKey);
  }

  /// Önce al, sonra gönder. Hata olursa sıra korunur, sonra yeniden denenir.
  Future<void> sync() async {
    final first = _prefs.getInt(_cursorKey) == null;
    final queue = await _db.select(_db.syncQueue).get();
    final queuedAt = <String, DateTime>{};
    for (final q in queue) {
      final key = '${q.targetTable}/${q.recordId}';
      final prev = queuedAt[key];
      if (prev == null || q.createdAt.isAfter(prev)) {
        queuedAt[key] = q.createdAt;
      }
    }

    await _pull(first: first, queuedAt: queuedAt);
    await _push(queue: queue, queuedAt: queuedAt, all: first);
    await _prefs.setInt(_lastBackupKey, _now().millisecondsSinceEpoch);
  }

  Future<void> _pull({
    required bool first,
    required Map<String, DateTime> queuedAt,
  }) async {
    var cursor = _prefs.getInt(_cursorKey) ?? 0;
    while (true) {
      final page = await _api.pull(cursor);
      await _db.transaction(() async {
        final ordered = [...page.changes]
          ..sort((a, b) => _order(a).compareTo(_order(b)));
        for (final c in ordered) {
          await _apply(c, first: first, queuedAt: queuedAt);
        }
      });
      cursor = page.cursor;
      await _prefs.setInt(_cursorKey, cursor);
      if (!page.hasMore) break;
    }
  }

  Future<void> _apply(
    Map<String, dynamic> change, {
    required bool first,
    required Map<String, DateTime> queuedAt,
  }) async {
    final t = _table(change['table'] as String);
    if (t == null) return;
    final remoteAt = DateTime.parse(change['updatedAt'] as String);
    final data = Map<String, dynamic>.from(change['data'] as Map)
      ..['updatedAt'] = remoteAt.millisecondsSinceEpoch;
    final deletedAt = change['deletedAt'] as String?;
    data['deletedAt'] = deletedAt == null
        ? null
        : DateTime.parse(deletedAt).millisecondsSinceEpoch;

    // İlerleme satırının kimliği her cihazda farklı: yereldekine yaz.
    String id = change['id'] as String;
    if (t.name == 'user_progress') {
      final local = await _db.select(_db.userProgress).getSingleOrNull();
      if (local != null) id = local.id;
    }
    data['id'] = id;

    final local = await _localRow(t, id);
    if (local != null) {
      final key = '${t.name}/$id';
      final changedHere = queuedAt[key];
      final localAt = _later(t.toJson(local)['updatedAt'], changedHere);
      // İlk senkronda dokunulmamış kayıt sunucudakine bırakılır.
      final untouched = first && changedHere == null;
      if (!untouched && !remoteAt.isAfter(localAt)) return;
    }
    await _db
        .into(t.table)
        .insertOnConflictUpdate(t.fromJson(data) as Insertable<DataClass>);
  }

  Future<DataClass?> _localRow(_TableSync t, String id) async {
    final rows = await _db.select(t.table).get();
    for (final r in rows) {
      if (t.toJson(r)['id'] == id) return r;
    }
    return null;
  }

  DateTime _later(Object? updatedAtMs, DateTime? queued) {
    final row = DateTime.fromMillisecondsSinceEpoch(
      (updatedAtMs as num?)?.toInt() ?? 0,
    );
    return queued != null && queued.isAfter(row) ? queued : row;
  }

  Future<void> _push({
    required List<SyncQueueData> queue,
    required Map<String, DateTime> queuedAt,
    required bool all,
  }) async {
    final changes = <Map<String, dynamic>>[];
    for (final t in _tables) {
      final rows = await _db.select(t.table).get();
      for (final r in rows) {
        final json = t.toJson(r);
        final id = json['id'] as String;
        final key = '${t.name}/$id';
        if (!all && !queuedAt.containsKey(key)) continue;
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
