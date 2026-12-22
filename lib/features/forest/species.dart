import '../../l10n/l10n.dart';

/// Ağaç türünün kullanıcıya görünen adı.
String speciesName(AppLocalizations l10n, String id) => switch (id) {
  'cam' => l10n.treePine,
  'zeytin' => l10n.treeOlive,
  'cinar' => l10n.treePlane,
  'ihlamur' => l10n.treeLinden,
  'sedir' => l10n.treeCedar,
  'mese' => l10n.treeOak,
  'kiraz' => l10n.treeCherry,
  'erguvan' => l10n.treeJudas,
  'akcaagac' => l10n.treeMaple,
  'manolya' => l10n.treeMagnolia,
  'karlicam' => l10n.treeSnowPine,
  'morsalkim' => l10n.treeWisteria,
  _ => id,
};

/// Koleksiyondaki kısa hikâye.
String speciesStory(AppLocalizations l10n, String id) => switch (id) {
  'cam' => l10n.storyPine,
  'zeytin' => l10n.storyOlive,
  'cinar' => l10n.storyPlane,
  'ihlamur' => l10n.storyLinden,
  'sedir' => l10n.storyCedar,
  'mese' => l10n.storyOak,
  'kiraz' => l10n.storyCherry,
  'erguvan' => l10n.storyJudas,
  'akcaagac' => l10n.storyMaple,
  'manolya' => l10n.storyMagnolia,
  'karlicam' => l10n.storySnowPine,
  'morsalkim' => l10n.storyWisteria,
  _ => '',
};
