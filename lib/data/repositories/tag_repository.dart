import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';

/// Ücretsiz kullanıcının etiket sınırı.
const freeTagLimit = 5;

class TagRepository {
  TagRepository(this._db);

  final AppDatabase _db;

  /// Arşivlenmemiş etiketler, sıralı.
  Stream<List<Tag>> watchActive() =>
      (_db.select(_db.tags)
            ..where((t) => t.isArchived.not() & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .watch();

  /// Tüm etiketler (arşivliler dahil): eski seansların etiketi için.
  Stream<List<Tag>> watchAll() => _db.select(_db.tags).watch();

  Future<Tag> create(String name, int colorIndex) async {
    final count = (await _db.select(_db.tags).get()).length;
    final tag = await _db
        .into(_db.tags)
        .insertReturning(
          TagsCompanion.insert(
            name: name,
            colorIndex: colorIndex,
            sortOrder: Value(count),
          ),
        );
    await _db.enqueueSync('tags', tag.id, 'insert');
    return tag;
  }

  Future<void> rename(Tag tag, String name, int colorIndex) async {
    await _db
        .update(_db.tags)
        .replace(
          tag.copyWith(
            name: name,
            colorIndex: colorIndex,
            updatedAt: DateTime.now(),
          ),
        );
    await _db.enqueueSync('tags', tag.id, 'update');
  }

  /// Silinen etiket arşivlenir; [archived] false ise geri alınır.
  Future<void> setArchived(Tag tag, {required bool archived}) async {
    await _db
        .update(_db.tags)
        .replace(tag.copyWith(isArchived: archived, updatedAt: DateTime.now()));
    await _db.enqueueSync('tags', tag.id, 'update');
  }

  /// Hiç etiket yoksa başlangıç etiketlerini ekler (Study, Work, Reading).
  /// İsimler cihaz diline göre gelir. İlk etiketin kimliğini döner.
  Future<String?> ensureDefaults(List<String> names) async {
    final existing = await _db.select(_db.tags).get();
    if (existing.isNotEmpty) return null;
    String? firstId;
    for (var i = 0; i < names.length; i++) {
      final tag = await _db
          .into(_db.tags)
          .insertReturning(
            TagsCompanion.insert(
              name: names[i],
              colorIndex: i,
              sortOrder: Value(i),
            ),
          );
      firstId ??= tag.id;
      await _db.enqueueSync('tags', tag.id, 'insert');
    }
    return firstId;
  }
}

final tagRepositoryProvider = Provider<TagRepository>(
  (ref) => TagRepository(ref.watch(appDatabaseProvider)),
);

final activeTagsProvider = StreamProvider<List<Tag>>(
  (ref) => ref.watch(tagRepositoryProvider).watchActive(),
);

/// Arşivlenenler dahil tüm etiketler (eski seansların etiketi için).
final allTagsProvider = StreamProvider<List<Tag>>(
  (ref) => ref.watch(tagRepositoryProvider).watchAll(),
);
