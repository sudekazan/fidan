import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/notifications/reminder_plan.dart';
import '../../core/settings/settings.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/tag_repository.dart';
import '../../l10n/l10n.dart';
import '../account/account_controller.dart';

/// Cihazdaki tüm verileri siler ve ilk kurulum hâline döner; ayarlar kalır.
/// Başlangıç etiketleri yeniden eklenir, seçili etiket ilkine döner.
///
/// Girişliyse önce çıkış yapılır: sıfırlanan çiftlik sunucudaki yedeği ezmesin.
Future<void> resetLocalData(WidgetRef ref, AppLocalizations l10n) async {
  if (ref.read(accountProvider).signedIn) {
    await ref.read(accountProvider.notifier).signOut();
  }
  await ref.read(appDatabaseProvider).resetAll();
  final firstTag = await ref.read(tagRepositoryProvider).ensureDefaults([
    l10n.tagStudy,
    l10n.tagWork,
    l10n.tagReading,
  ]);
  final s = ref.read(settingsProvider);
  await ref
      .read(settingsProvider.notifier)
      .update(s.copyWith(tagId: () => firstTag, speciesId: starterSpeciesId));
  await ref.read(reminderServiceProvider).refresh();
}
