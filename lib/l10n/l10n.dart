import 'dart:ui' show PlatformDispatcher;

import 'package:material_ui/material_ui.dart';

import 'generated/app_localizations.dart';

export 'generated/app_localizations.dart';

extension L10nX on BuildContext {
  /// Kullanıcıya görünen tüm metinler buradan okunur.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension UpperCase on AppLocalizations {
  /// Büyük harfli başlıklar. Dart'ın toUpperCase'i dile bakmaz; Türkçede
  /// "i" harfi "İ" olmalı.
  String upper(String text) =>
      (localeName.startsWith('tr') ? text.replaceAll('i', 'İ') : text)
          .toUpperCase();
}

/// Ekran dışında (bildirim, Live Activity) kullanılan metinler: ayarlardaki
/// dil, yoksa cihaz dili; desteklenmeyen dilde İngilizce.
AppLocalizations l10nFor(String? localeCode) {
  final code = localeCode ?? PlatformDispatcher.instance.locale.languageCode;
  return lookupAppLocalizations(Locale(code == 'tr' ? 'tr' : 'en'));
}
