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
