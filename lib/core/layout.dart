import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'theme/app_spacing.dart';

/// Sol kenar çubuğunun genişliği (EK D 9).
const railWidth = 96.0;

/// iPad'de yan yana düzende zamanlayıcı sütununun genişliği (EK D 9).
const timerColumnWidth = 420.0;

/// Listeler geniş ekranda bundan fazla yayılmaz; satırlar okunur kalır.
const _pageWidth = 640.0;

/// Tek işi olan tam ekran sayfalar (tanıtım, Pro) daha dar kalır.
const _dialogWidth = 420.0;

/// Ekran boyutuna ve yazı büyüklüğüne göre düzen kararları.
extension LayoutX on BuildContext {
  /// iPad. Bölünmüş ekranda daralınca telefon düzenine döner.
  bool get isTablet => MediaQuery.sizeOf(this).shortestSide >= 600;

  /// Alt sekmeler yerine sol kenar çubuğu: iPad'de ve alt çubuğa yer
  /// kalmayan yan çevrilmiş telefonda.
  bool get usesRail => isTablet || MediaQuery.sizeOf(this).height < 500;

  /// Yatay iPad: solda zamanlayıcı, sağda çiftlik.
  bool get sideBySide {
    final size = MediaQuery.sizeOf(this);
    return isTablet && size.width > size.height;
  }

  /// Haritanın, üstündeki düğme sırasına bıraktığı yer. Tabelaların üstünde
  /// biraz çimen var; pay ona göre kısılır ki alttakiler de açıkta kalsın.
  double get mapTop =>
      math.max(MediaQuery.paddingOf(this).top, AppSpacing.l) +
      AppSpacing.minTouch -
      AppSpacing.m;

  /// Sistem yazısı, yan yana duran şeyleri sığdırmayacak kadar büyük.
  bool get bigText => MediaQuery.textScalerOf(this).scale(10) > 13;

  /// Kaydırılan sayfanın kenar boşluğu; geniş ekranda içerik ortada kalır.
  /// [fullScreen]: sekmelerin üstünde açılan, yanında çubuk olmayan sayfa.
  EdgeInsets pagePadding({
    double top = 0,
    double bottom = 0,
    bool fullScreen = false,
  }) {
    final media = MediaQuery.of(this);
    final width = media.size.width - (usesRail && !fullScreen ? railWidth : 0);
    final notch = math.max(media.padding.left, media.padding.right);
    final content = fullScreen ? _dialogWidth : _pageWidth;
    final side = math.max(AppSpacing.screen + notch, (width - content) / 2);
    return EdgeInsets.fromLTRB(side, top, side, bottom);
  }
}

/// Tek satırlık düğme yazısı: sığmazsa bölünmez, küçülür.
class FitText extends StatelessWidget {
  const FitText(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
}
