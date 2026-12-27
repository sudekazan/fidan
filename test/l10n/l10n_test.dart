import 'dart:convert';
import 'dart:io';

import 'package:fidan/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('İngilizce ve Türkçe dosyalarda aynı anahtarlar var', () {
    Set<String> keys(String path) =>
        (jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>).keys
            .where((k) => !k.startsWith('@'))
            .toSet();
    expect(keys('lib/l10n/app_tr.arb'), keys('lib/l10n/app_en.arb'));
  });

  test('İki dil de yüklenir', () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final tr = await AppLocalizations.delegate.load(const Locale('tr'));
    expect(en.start, 'Start focusing');
    expect(tr.start, 'Odaklanmaya başla');
    expect(
      tr.streakReminder(5),
      '5 günlük serin devam etsin mi? 25 dakika yeter.',
    );
  });

  test('büyük harfli başlıkta Türkçe i harfi İ olur', () {
    final tr = lookupAppLocalizations(const Locale('tr'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(tr.upper('Ses ve titreşim'), 'SES VE TİTREŞİM');
    expect(tr.upper('Zamanlayıcı'), 'ZAMANLAYICI');
    expect(en.upper('Notifications'), 'NOTIFICATIONS');
  });
}
