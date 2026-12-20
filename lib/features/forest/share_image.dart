import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/repositories/forest_repository.dart';
import 'forest_scene.dart';

const shareSize = Size(1080, 1920);

/// Ormanın Instagram hikâyesi boyutunda (1080×1920) görseli: orman,
/// altında özet ve küçük Fidan logosu. Marka görünümü için hep açık tema.
Future<ui.Image> renderShareImage({
  required ForestData data,
  required int baseGrid,
  required String caption,
  required String wordmark,
}) {
  const c = FidanColors.light;
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec, Offset.zero & shareSize);
  canvas.drawRect(Offset.zero & shareSize, Paint()..color = c.background);

  const card = Rect.fromLTWH(60, 220, 960, 1160);
  final rr = RRect.fromRectAndRadius(card, const Radius.circular(64));
  canvas.drawRRect(rr, Paint()..color = c.scene);
  canvas.save();
  canvas.clipRRect(rr);
  canvas.translate(card.left, card.top);
  paintForestStill(
    canvas,
    card.size,
    data: data,
    baseGrid: baseGrid,
    night: false,
  );
  canvas.restore();

  final text = TextPainter(
    text: TextSpan(
      text: caption,
      style: AppTypography.titleLarge.copyWith(fontSize: 60, color: c.text),
    ),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: 960);
  text.paint(canvas, Offset((shareSize.width - text.width) / 2, 1460));

  // Logo + "fidan" yazısı.
  final word = TextPainter(
    text: TextSpan(
      text: wordmark,
      style: AppTypography.titleLarge.copyWith(
        fontSize: 64,
        color: c.primary,
        letterSpacing: -0.5 * 64 / 28,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  const logo = 104.0;
  final total = logo + 24 + word.width;
  final x = (shareSize.width - total) / 2;
  const y = 1700.0;
  paintLogo(canvas, Rect.fromLTWH(x, y, logo, logo), c);
  word.paint(canvas, Offset(x + logo + 24, y + (logo - word.height) / 2));

  return rec.endRecording().toImage(
    shareSize.width.toInt(),
    shareSize.height.toInt(),
  );
}

/// EK A.1 uygulama ikonu: yeşil zemin, %75 dolu krem halka, iki yapraklı fidan.
void paintLogo(Canvas canvas, Rect r, FidanColors c) {
  canvas.save();
  canvas.translate(r.left, r.top);
  canvas.scale(r.width / 200);
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, 200, 200),
      const Radius.circular(44),
    ),
    Paint()..color = c.primary,
  );
  final cream = c.background;
  final ring = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 10
    ..strokeCap = StrokeCap.round;
  const center = Offset(100, 100);
  canvas.drawCircle(center, 62, ring..color = cream.withValues(alpha: 0.22));
  canvas.drawArc(
    Rect.fromCircle(center: center, radius: 62),
    -math.pi / 2,
    1.5 * math.pi,
    false,
    ring..color = cream,
  );
  canvas.drawLine(
    const Offset(100, 134),
    const Offset(100, 92),
    Paint()
      ..color = cream
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round,
  );
  final leaf = Paint()..color = cream;
  canvas.drawPath(
    Path()
      ..moveTo(100, 104)
      ..cubicTo(84, 102, 72, 90, 72, 74)
      ..cubicTo(88, 74, 100, 86, 100, 104)
      ..close(),
    leaf,
  );
  canvas.drawPath(
    Path()
      ..moveTo(100, 94)
      ..cubicTo(116, 90, 128, 78, 128, 62)
      ..cubicTo(112, 62, 100, 74, 100, 94)
      ..close(),
    leaf,
  );
  canvas.restore();
}

/// Görseli çizip iOS paylaşım menüsünü açar. [origin]: iPad'de menünün
/// çıkacağı buton.
Future<void> shareForest({
  required ForestData data,
  required int baseGrid,
  required String caption,
  required String wordmark,
  Rect? origin,
}) async {
  final image = await renderShareImage(
    data: data,
    baseGrid: baseGrid,
    caption: caption,
    wordmark: wordmark,
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  await SharePlus.instance.share(
    ShareParams(
      files: [
        XFile.fromData(bytes!.buffer.asUint8List(), mimeType: 'image/png'),
      ],
      fileNameOverrides: const ['fidan-forest.png'],
      sharePositionOrigin: origin,
    ),
  );
}
