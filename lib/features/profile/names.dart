import '../../core/rules/game_rules.dart';
import '../../l10n/l10n.dart';

String badgeName(AppLocalizations l10n, BadgeId id) => switch (id) {
  BadgeId.firstTree => l10n.badgeFirstTree,
  BadgeId.earlyBird => l10n.badgeEarlyBird,
  BadgeId.nightOwl => l10n.badgeNightOwl,
  BadgeId.streak3 => l10n.badgeStreak3,
  BadgeId.streak7 => l10n.badgeStreak7,
  BadgeId.streak30 => l10n.badgeStreak30,
  BadgeId.streak100 => l10n.badgeStreak100,
  BadgeId.marathon => l10n.badgeMarathon,
  BadgeId.fullCycle => l10n.badgeFullCycle,
  BadgeId.loyal => l10n.badgeLoyal,
  BadgeId.hours10 => l10n.badgeHours10,
  BadgeId.hours100 => l10n.badgeHours100,
  BadgeId.grove => l10n.badgeGrove,
  BadgeId.collector => l10n.badgeCollector,
};

String levelTitleName(AppLocalizations l10n, LevelTitle title) =>
    switch (title) {
      LevelTitle.seed => l10n.levelSeed,
      LevelTitle.sprout => l10n.levelSprout,
      LevelTitle.sapling => l10n.levelSapling,
      LevelTitle.field => l10n.levelField,
      LevelTitle.garden => l10n.levelGarden,
      LevelTitle.farm => l10n.levelFarm,
    };
