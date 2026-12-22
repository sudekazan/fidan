// ÜRETİLDİ: tool/gen_art.py, belgenin EK A'sından. Elle düzenleme.
// ignore_for_file: prefer_const_constructors, lines_longer_than_80_chars

import 'package:material_ui/material_ui.dart';

import 'art.dart';

/// viewBox -65 -146 130 160
final artSeed = ArtGroup(
  children: [
    ArtShape(
      path: Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(0, 0), width: 48, height: 10),
        ),
      fill: Color(0xFF1C2621),
      fillOpacity: 0.1,
    ),
    ArtShape(
      path: Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(0, -3), width: 40, height: 14),
        ),
      fill: Color(0xFF9C7A55),
    ),
    ArtShape(
      path: Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(-6, -6), width: 12, height: 4),
        ),
      fill: Color(0xFFB8956C),
    ),
    ArtGroup(
      anim: ArtAnim.bob,
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(0, -12),
                width: 10,
                height: 14,
              ),
            ),
          fill: Color(0xFF7A5A3C),
        ),
        ArtShape(
          path: Path()
            ..moveTo(0, -19)
            ..quadraticBezierTo(2, -23, 5, -24),
          stroke: Color(0xFF74A85F),
          strokeWidth: 2,
          roundCap: true,
        ),
      ],
    ),
  ],
);

/// viewBox -65 -146 130 160
final artSapling = ArtGroup(
  children: [
    ArtShape(
      path: Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(0, 0), width: 48, height: 10),
        ),
      fill: Color(0xFF1C2621),
      fillOpacity: 0.1,
    ),
    ArtShape(
      path: Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(0, -3), width: 40, height: 14),
        ),
      fill: Color(0xFF9C7A55),
    ),
    ArtGroup(
      anim: ArtAnim.sw,
      children: [
        ArtShape(
          path: Path()
            ..moveTo(0, -4)
            ..lineTo(0, -34),
          fill: Color(0xFF000000),
          stroke: Color(0xFF4F8A4B),
          strokeWidth: 3,
          roundCap: true,
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(0, -28)
                ..cubicTo(-10, -30, -18, -38, -18, -48)
                ..cubicTo(-7, -48, 0, -40, 0, -28)
                ..close(),
              fill: Color(0xFF4F8A4B),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-2, -31)
                ..lineTo(-14, -44),
              fill: Color(0xFF000000),
              stroke: Color(0xFF74A85F),
              strokeWidth: 1.2,
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -1.3,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(0, -33)
                ..cubicTo(10, -35, 18, -43, 18, -53)
                ..cubicTo(7, -53, 0, -45, 0, -33)
                ..close(),
              fill: Color(0xFF74A85F),
            ),
            ArtShape(
              path: Path()
                ..moveTo(2, -36)
                ..lineTo(14, -49),
              fill: Color(0xFF000000),
              stroke: Color(0xFFA5CF7F),
              strokeWidth: 1.2,
            ),
          ],
        ),
      ],
    ),
  ],
);

/// viewBox -65 -146 130 160
final artPlaneYoung = ArtGroup(
  children: [
    ArtGroup(
      scale: 0.62,
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(0, 0),
                width: 68,
                height: 12,
              ),
            ),
          fill: Color(0xFF1C2621),
          fillOpacity: 0.12,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-6, 0)
            ..cubicTo(-5, -18, -4, -32, -3, -48)
            ..lineTo(3, -48)
            ..cubicTo(4, -32, 5, -18, 6, 0)
            ..close(),
          fill: Color(0xFF8C6B4C),
        ),
        ArtShape(
          path: Path()
            ..moveTo(1.5, 0)
            ..cubicTo(2.5, -18, 2.6, -32, 3, -48)
            ..lineTo(3, -48)
            ..cubicTo(4, -32, 5, -18, 6, 0)
            ..close(),
          fill: Color(0xFF6B4F37),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-2, -38)
            ..cubicTo(-9, -45, -14, -49, -19, -56),
          stroke: Color(0xFF8C6B4C),
          strokeWidth: 3,
          roundCap: true,
        ),
        ArtShape(
          path: Path()
            ..moveTo(2, -42)
            ..cubicTo(9, -49, 13, -55, 17, -62),
          stroke: Color(0xFF8C6B4C),
          strokeWidth: 3,
          roundCap: true,
        ),
        ArtGroup(
          anim: ArtAnim.sw,
          children: [
            ArtGroup(
              children: [
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-22, -66),
                        radius: 20,
                      ),
                    ),
                  fill: Color(0xFF2F6B3F),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(21, -70),
                        radius: 20,
                      ),
                    ),
                  fill: Color(0xFF2F6B3F),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(0, -92), radius: 24),
                    ),
                  fill: Color(0xFF2F6B3F),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-8, -56),
                        radius: 17,
                      ),
                    ),
                  fill: Color(0xFF2F6B3F),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(15, -55),
                        radius: 17,
                      ),
                    ),
                  fill: Color(0xFF2F6B3F),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-28, -84),
                        radius: 15,
                      ),
                    ),
                  fill: Color(0xFF2F6B3F),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(28, -88),
                        radius: 15,
                      ),
                    ),
                  fill: Color(0xFF2F6B3F),
                ),
              ],
            ),
            ArtGroup(
              anim: ArtAnim.bob,
              delay: -0.4,
              children: [
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-15, -77),
                        radius: 18,
                      ),
                    ),
                  fill: Color(0xFF4F8A4B),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(14, -82),
                        radius: 19,
                      ),
                    ),
                  fill: Color(0xFF4F8A4B),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(0, -63), radius: 19),
                    ),
                  fill: Color(0xFF4F8A4B),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-4, -100),
                        radius: 15,
                      ),
                    ),
                  fill: Color(0xFF4F8A4B),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(24, -70),
                        radius: 12,
                      ),
                    ),
                  fill: Color(0xFF4F8A4B),
                ),
              ],
            ),
            ArtGroup(
              anim: ArtAnim.bob,
              delay: -1.3,
              children: [
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-11, -90),
                        radius: 11,
                      ),
                    ),
                  fill: Color(0xFF74A85F),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(10, -96), radius: 9),
                    ),
                  fill: Color(0xFF74A85F),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-21, -73),
                        radius: 9,
                      ),
                    ),
                  fill: Color(0xFF74A85F),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(4, -74), radius: 10),
                    ),
                  fill: Color(0xFF74A85F),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(18, -82), radius: 7),
                    ),
                  fill: Color(0xFF74A85F),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-14, -96),
                        radius: 2.4,
                      ),
                    ),
                  fill: Color(0xFFA5CF7F),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(6, -104), radius: 2),
                    ),
                  fill: Color(0xFFA5CF7F),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-24, -80),
                        radius: 2,
                      ),
                    ),
                  fill: Color(0xFFA5CF7F),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(14, -88),
                        radius: 2.2,
                      ),
                    ),
                  fill: Color(0xFFA5CF7F),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(-2, -80), radius: 2),
                    ),
                  fill: Color(0xFFA5CF7F),
                ),
              ],
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.fall,
          duration: 6,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(18, -60)
                ..cubicTo(21, -63, 25, -62, 25, -60)
                ..cubicTo(23, -57, 20, -57, 18, -60)
                ..close(),
              fill: Color(0xFF74A85F),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.fall,
          delay: -3,
          duration: 8.5,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(-16, -68)
                ..cubicTo(-13, -71, -9, -70, -9, -68)
                ..cubicTo(-11, -65, -14, -65, -16, -68)
                ..close(),
              fill: Color(0xFF74A85F),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// viewBox -65 -146 130 160
final artPlaneMature = ArtGroup(
  children: [
    ArtShape(
      path: Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(0, 0), width: 68, height: 12),
        ),
      fill: Color(0xFF1C2621),
      fillOpacity: 0.12,
    ),
    ArtShape(
      path: Path()
        ..moveTo(-6, 0)
        ..cubicTo(-5, -18, -4, -32, -3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF8C6B4C),
    ),
    ArtShape(
      path: Path()
        ..moveTo(1.5, 0)
        ..cubicTo(2.5, -18, 2.6, -32, 3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF6B4F37),
    ),
    ArtShape(
      path: Path()
        ..moveTo(-2, -38)
        ..cubicTo(-9, -45, -14, -49, -19, -56),
      stroke: Color(0xFF8C6B4C),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtShape(
      path: Path()
        ..moveTo(2, -42)
        ..cubicTo(9, -49, 13, -55, 17, -62),
      stroke: Color(0xFF8C6B4C),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtGroup(
      anim: ArtAnim.sw,
      children: [
        ArtGroup(
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-22, -66), radius: 20),
                ),
              fill: Color(0xFF2F6B3F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(21, -70), radius: 20),
                ),
              fill: Color(0xFF2F6B3F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -92), radius: 24),
                ),
              fill: Color(0xFF2F6B3F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-8, -56), radius: 17),
                ),
              fill: Color(0xFF2F6B3F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(15, -55), radius: 17),
                ),
              fill: Color(0xFF2F6B3F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-28, -84), radius: 15),
                ),
              fill: Color(0xFF2F6B3F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(28, -88), radius: 15),
                ),
              fill: Color(0xFF2F6B3F),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -0.4,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-15, -77), radius: 18),
                ),
              fill: Color(0xFF4F8A4B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(14, -82), radius: 19),
                ),
              fill: Color(0xFF4F8A4B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -63), radius: 19),
                ),
              fill: Color(0xFF4F8A4B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-4, -100), radius: 15),
                ),
              fill: Color(0xFF4F8A4B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(24, -70), radius: 12),
                ),
              fill: Color(0xFF4F8A4B),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -1.3,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-11, -90), radius: 11),
                ),
              fill: Color(0xFF74A85F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(10, -96), radius: 9),
                ),
              fill: Color(0xFF74A85F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-21, -73), radius: 9),
                ),
              fill: Color(0xFF74A85F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(4, -74), radius: 10),
                ),
              fill: Color(0xFF74A85F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(18, -82), radius: 7),
                ),
              fill: Color(0xFF74A85F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-14, -96), radius: 2.4),
                ),
              fill: Color(0xFFA5CF7F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(6, -104), radius: 2),
                ),
              fill: Color(0xFFA5CF7F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-24, -80), radius: 2),
                ),
              fill: Color(0xFFA5CF7F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(14, -88), radius: 2.2),
                ),
              fill: Color(0xFFA5CF7F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-2, -80), radius: 2),
                ),
              fill: Color(0xFFA5CF7F),
            ),
          ],
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      duration: 6,
      children: [
        ArtShape(
          path: Path()
            ..moveTo(18, -60)
            ..cubicTo(21, -63, 25, -62, 25, -60)
            ..cubicTo(23, -57, 20, -57, 18, -60)
            ..close(),
          fill: Color(0xFF74A85F),
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      delay: -3,
      duration: 8.5,
      children: [
        ArtShape(
          path: Path()
            ..moveTo(-16, -68)
            ..cubicTo(-13, -71, -9, -70, -9, -68)
            ..cubicTo(-11, -65, -14, -65, -16, -68)
            ..close(),
          fill: Color(0xFF74A85F),
        ),
      ],
    ),
  ],
);

/// viewBox -65 -146 130 160
final artWithered = ArtGroup(
  children: [
    ArtGroup(
      rotate: 8,
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(0, 0),
                width: 68,
                height: 12,
              ),
            ),
          fill: Color(0xFF1C2621),
          fillOpacity: 0.12,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-6, 0)
            ..cubicTo(-5, -18, -4, -32, -3, -48)
            ..lineTo(3, -48)
            ..cubicTo(4, -32, 5, -18, 6, 0)
            ..close(),
          fill: Color(0xFF8A7F73),
        ),
        ArtShape(
          path: Path()
            ..moveTo(1.5, 0)
            ..cubicTo(2.5, -18, 2.6, -32, 3, -48)
            ..lineTo(3, -48)
            ..cubicTo(4, -32, 5, -18, 6, 0)
            ..close(),
          fill: Color(0xFF6E655B),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-2, -38)
            ..cubicTo(-9, -45, -14, -49, -19, -56),
          stroke: Color(0xFF8A7F73),
          strokeWidth: 3,
          roundCap: true,
        ),
        ArtShape(
          path: Path()
            ..moveTo(2, -42)
            ..cubicTo(9, -49, 13, -55, 17, -62),
          stroke: Color(0xFF8A7F73),
          strokeWidth: 3,
          roundCap: true,
        ),
        ArtGroup(
          children: [
            ArtGroup(
              children: [
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-22, -66),
                        radius: 20,
                      ),
                    ),
                  fill: Color(0xFF8F887E),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(21, -70),
                        radius: 20,
                      ),
                    ),
                  fill: Color(0xFF8F887E),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(0, -92), radius: 24),
                    ),
                  fill: Color(0xFF8F887E),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-8, -56),
                        radius: 17,
                      ),
                    ),
                  fill: Color(0xFF8F887E),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(15, -55),
                        radius: 17,
                      ),
                    ),
                  fill: Color(0xFF8F887E),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-28, -84),
                        radius: 15,
                      ),
                    ),
                  fill: Color(0xFF8F887E),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(28, -88),
                        radius: 15,
                      ),
                    ),
                  fill: Color(0xFF8F887E),
                ),
              ],
            ),
            ArtGroup(
              delay: -0.4,
              children: [
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-15, -77),
                        radius: 18,
                      ),
                    ),
                  fill: Color(0xFFA8A196),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(14, -82),
                        radius: 19,
                      ),
                    ),
                  fill: Color(0xFFA8A196),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(0, -63), radius: 19),
                    ),
                  fill: Color(0xFFA8A196),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-4, -100),
                        radius: 15,
                      ),
                    ),
                  fill: Color(0xFFA8A196),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(24, -70),
                        radius: 12,
                      ),
                    ),
                  fill: Color(0xFFA8A196),
                ),
              ],
            ),
            ArtGroup(
              delay: -1.3,
              children: [
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-11, -90),
                        radius: 11,
                      ),
                    ),
                  fill: Color(0xFFBDB6AB),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(10, -96), radius: 9),
                    ),
                  fill: Color(0xFFBDB6AB),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-21, -73),
                        radius: 9,
                      ),
                    ),
                  fill: Color(0xFFBDB6AB),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(4, -74), radius: 10),
                    ),
                  fill: Color(0xFFBDB6AB),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(18, -82), radius: 7),
                    ),
                  fill: Color(0xFFBDB6AB),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-14, -96),
                        radius: 2.4,
                      ),
                    ),
                  fill: Color(0xFFCFC9BF),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(6, -104), radius: 2),
                    ),
                  fill: Color(0xFFCFC9BF),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-24, -80),
                        radius: 2,
                      ),
                    ),
                  fill: Color(0xFFCFC9BF),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(14, -88),
                        radius: 2.2,
                      ),
                    ),
                  fill: Color(0xFFCFC9BF),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(-2, -80), radius: 2),
                    ),
                  fill: Color(0xFFCFC9BF),
                ),
              ],
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.fall,
          duration: 6,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(18, -60)
                ..cubicTo(21, -63, 25, -62, 25, -60)
                ..cubicTo(23, -57, 20, -57, 18, -60)
                ..close(),
              fill: Color(0xFFA8A196),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.fall,
          delay: -3,
          duration: 8.5,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(-16, -68)
                ..cubicTo(-13, -71, -9, -70, -9, -68)
                ..cubicTo(-11, -65, -14, -65, -16, -68)
                ..close(),
              fill: Color(0xFFA8A196),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// viewBox -65 -146 130 160
final artPine = ArtGroup(
  children: [
    ArtShape(
      path: Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(0, 0), width: 60, height: 12),
        ),
      fill: Color(0xFF1C2621),
      fillOpacity: 0.12,
    ),
    ArtShape(
      path: Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-4, -36, 8, 36),
            const Radius.circular(2),
          ),
        ),
      fill: Color(0xFF7A5A3C),
    ),
    ArtShape(
      path: Path()..addRect(Rect.fromLTWH(0, -36, 4, 36)),
      fill: Color(0xFF5C432C),
    ),
    ArtGroup(
      anim: ArtAnim.sw,
      children: [
        ArtGroup(
          anim: ArtAnim.bob,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(0, -74)
                ..lineTo(37, -34)
                ..quadraticBezierTo(0, -27, -37, -34)
                ..close(),
              fill: Color(0xFF24573F),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -74)
                ..lineTo(-37, -34)
                ..quadraticBezierTo(-17, -30, 0, -28)
                ..close(),
              fill: Color(0xFF3E7D5C),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -74)
                ..lineTo(-15, -56),
              fill: Color(0xFF000000),
              stroke: Color(0xFF5E9C78),
              strokeWidth: 2,
              roundCap: true,
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -0.5,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(0, -92)
                ..lineTo(29, -56)
                ..quadraticBezierTo(0, -49, -29, -56)
                ..close(),
              fill: Color(0xFF24573F),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -92)
                ..lineTo(-29, -56)
                ..quadraticBezierTo(-13, -52, 0, -50)
                ..close(),
              fill: Color(0xFF3E7D5C),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -92)
                ..lineTo(-12, -76),
              fill: Color(0xFF000000),
              stroke: Color(0xFF5E9C78),
              strokeWidth: 2,
              roundCap: true,
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -1,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(0, -108)
                ..lineTo(21, -76)
                ..quadraticBezierTo(0, -69, -21, -76)
                ..close(),
              fill: Color(0xFF24573F),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -108)
                ..lineTo(-21, -76)
                ..quadraticBezierTo(-9, -72, 0, -70)
                ..close(),
              fill: Color(0xFF3E7D5C),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -108)
                ..lineTo(-8, -94),
              fill: Color(0xFF000000),
              stroke: Color(0xFF5E9C78),
              strokeWidth: 2,
              roundCap: true,
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -1.5,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(0, -122)
                ..lineTo(13, -94)
                ..quadraticBezierTo(0, -87, -13, -94)
                ..close(),
              fill: Color(0xFF24573F),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -122)
                ..lineTo(-13, -94)
                ..quadraticBezierTo(-6, -90, 0, -88)
                ..close(),
              fill: Color(0xFF3E7D5C),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -122)
                ..lineTo(-5, -109),
              fill: Color(0xFF000000),
              stroke: Color(0xFF5E9C78),
              strokeWidth: 2,
              roundCap: true,
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.tw,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(9, -62), radius: 2.4),
                ),
              fill: Color(0xFF9C6B3A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-14, -44), radius: 2.4),
                ),
              fill: Color(0xFF9C6B3A),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// viewBox -65 -146 130 160
final artOlive = ArtGroup(
  children: [
    ArtShape(
      path: Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(0, 0), width: 82, height: 12),
        ),
      fill: Color(0xFF1C2621),
      fillOpacity: 0.12,
    ),
    ArtShape(
      path: Path()
        ..moveTo(-6, 0)
        ..cubicTo(-5, -18, -4, -32, -3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF7A5A3C),
    ),
    ArtShape(
      path: Path()
        ..moveTo(1.5, 0)
        ..cubicTo(2.5, -18, 2.6, -32, 3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF5C432C),
    ),
    ArtShape(
      path: Path()
        ..moveTo(-2, -38)
        ..cubicTo(-9, -45, -14, -49, -19, -56),
      stroke: Color(0xFF7A5A3C),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtShape(
      path: Path()
        ..moveTo(2, -42)
        ..cubicTo(9, -49, 13, -55, 17, -62),
      stroke: Color(0xFF7A5A3C),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtGroup(
      anim: ArtAnim.sw,
      children: [
        ArtGroup(
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-26.4, -52.8),
                    radius: 24,
                  ),
                ),
              fill: Color(0xFF5D6E4A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(25.2, -56), radius: 24),
                ),
              fill: Color(0xFF5D6E4A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -73.6), radius: 28.8),
                ),
              fill: Color(0xFF5D6E4A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-9.6, -44.8),
                    radius: 20.4,
                  ),
                ),
              fill: Color(0xFF5D6E4A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(18, -44), radius: 20.4),
                ),
              fill: Color(0xFF5D6E4A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-33.6, -67.2),
                    radius: 18,
                  ),
                ),
              fill: Color(0xFF5D6E4A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(33.6, -70.4),
                    radius: 18,
                  ),
                ),
              fill: Color(0xFF5D6E4A),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -0.4,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-18, -61.6),
                    radius: 21.6,
                  ),
                ),
              fill: Color(0xFF8A9B6E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(16.8, -65.6),
                    radius: 22.8,
                  ),
                ),
              fill: Color(0xFF8A9B6E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -50.4), radius: 22.8),
                ),
              fill: Color(0xFF8A9B6E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-4.8, -80), radius: 18),
                ),
              fill: Color(0xFF8A9B6E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(28.8, -56),
                    radius: 14.4,
                  ),
                ),
              fill: Color(0xFF8A9B6E),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -1.3,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-13.2, -72),
                    radius: 13.2,
                  ),
                ),
              fill: Color(0xFFA9B78E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(12, -76.8),
                    radius: 10.8,
                  ),
                ),
              fill: Color(0xFFA9B78E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-25.2, -58.4),
                    radius: 10.8,
                  ),
                ),
              fill: Color(0xFFA9B78E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(4.8, -59.2), radius: 12),
                ),
              fill: Color(0xFFA9B78E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(21.6, -65.6),
                    radius: 8.4,
                  ),
                ),
              fill: Color(0xFFA9B78E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-16.8, -76.8),
                    radius: 2.9,
                  ),
                ),
              fill: Color(0xFFCBD5B4),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(7.2, -83.2),
                    radius: 2.4,
                  ),
                ),
              fill: Color(0xFFCBD5B4),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-28.8, -64),
                    radius: 2.4,
                  ),
                ),
              fill: Color(0xFFCBD5B4),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(16.8, -70.4),
                    radius: 2.6,
                  ),
                ),
              fill: Color(0xFFCBD5B4),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-2.4, -64), radius: 2.4),
                ),
              fill: Color(0xFFCBD5B4),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.tw,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-21.6, -56),
                    radius: 3.6,
                  ),
                ),
              fill: Color(0xFF3E4A2F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(14.4, -51.2),
                    radius: 3.6,
                  ),
                ),
              fill: Color(0xFF3E4A2F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(24, -72), radius: 3.1),
                ),
              fill: Color(0xFF3E4A2F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-7.2, -68.8),
                    radius: 3.1,
                  ),
                ),
              fill: Color(0xFF3E4A2F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(2.4, -46.4),
                    radius: 3.1,
                  ),
                ),
              fill: Color(0xFF3E4A2F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-31.2, -48),
                    radius: 2.9,
                  ),
                ),
              fill: Color(0xFF3E4A2F),
            ),
          ],
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      duration: 6,
      children: [
        ArtShape(
          path: Path()
            ..moveTo(21.6, -48)
            ..cubicTo(24.6, -51, 28.6, -50, 28.6, -48)
            ..cubicTo(26.6, -45, 23.6, -45, 21.6, -48)
            ..close(),
          fill: Color(0xFFA9B78E),
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      delay: -3,
      duration: 8.5,
      children: [
        ArtShape(
          path: Path()
            ..moveTo(-19.2, -54.4)
            ..cubicTo(-16.2, -57.4, -12.2, -56.4, -12.2, -54.4)
            ..cubicTo(-14.2, -51.4, -17.2, -51.4, -19.2, -54.4)
            ..close(),
          fill: Color(0xFFA9B78E),
        ),
      ],
    ),
  ],
);

/// viewBox -65 -146 130 160
final artPlane = ArtGroup(
  children: [
    ArtShape(
      path: Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(0, 0), width: 68, height: 12),
        ),
      fill: Color(0xFF1C2621),
      fillOpacity: 0.12,
    ),
    ArtShape(
      path: Path()
        ..moveTo(-6, 0)
        ..cubicTo(-5, -18, -4, -32, -3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF8C6B4C),
    ),
    ArtShape(
      path: Path()
        ..moveTo(1.5, 0)
        ..cubicTo(2.5, -18, 2.6, -32, 3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF6B4F37),
    ),
    ArtShape(
      path: Path()
        ..moveTo(-2, -38)
        ..cubicTo(-9, -45, -14, -49, -19, -56),
      stroke: Color(0xFF8C6B4C),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtShape(
      path: Path()
        ..moveTo(2, -42)
        ..cubicTo(9, -49, 13, -55, 17, -62),
      stroke: Color(0xFF8C6B4C),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtGroup(
      anim: ArtAnim.sw,
      children: [
        ArtGroup(
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-22, -66), radius: 20),
                ),
              fill: Color(0xFF2F6B3F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(21, -70), radius: 20),
                ),
              fill: Color(0xFF2F6B3F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -92), radius: 24),
                ),
              fill: Color(0xFF2F6B3F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-8, -56), radius: 17),
                ),
              fill: Color(0xFF2F6B3F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(15, -55), radius: 17),
                ),
              fill: Color(0xFF2F6B3F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-28, -84), radius: 15),
                ),
              fill: Color(0xFF2F6B3F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(28, -88), radius: 15),
                ),
              fill: Color(0xFF2F6B3F),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -0.4,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-15, -77), radius: 18),
                ),
              fill: Color(0xFF4F8A4B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(14, -82), radius: 19),
                ),
              fill: Color(0xFF4F8A4B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -63), radius: 19),
                ),
              fill: Color(0xFF4F8A4B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-4, -100), radius: 15),
                ),
              fill: Color(0xFF4F8A4B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(24, -70), radius: 12),
                ),
              fill: Color(0xFF4F8A4B),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -1.3,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-11, -90), radius: 11),
                ),
              fill: Color(0xFF74A85F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(10, -96), radius: 9),
                ),
              fill: Color(0xFF74A85F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-21, -73), radius: 9),
                ),
              fill: Color(0xFF74A85F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(4, -74), radius: 10),
                ),
              fill: Color(0xFF74A85F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(18, -82), radius: 7),
                ),
              fill: Color(0xFF74A85F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-14, -96), radius: 2.4),
                ),
              fill: Color(0xFFA5CF7F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(6, -104), radius: 2),
                ),
              fill: Color(0xFFA5CF7F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-24, -80), radius: 2),
                ),
              fill: Color(0xFFA5CF7F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(14, -88), radius: 2.2),
                ),
              fill: Color(0xFFA5CF7F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-2, -80), radius: 2),
                ),
              fill: Color(0xFFA5CF7F),
            ),
          ],
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      duration: 6,
      children: [
        ArtShape(
          path: Path()
            ..moveTo(18, -60)
            ..cubicTo(21, -63, 25, -62, 25, -60)
            ..cubicTo(23, -57, 20, -57, 18, -60)
            ..close(),
          fill: Color(0xFF74A85F),
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      delay: -3,
      duration: 8.5,
      children: [
        ArtShape(
          path: Path()
            ..moveTo(-16, -68)
            ..cubicTo(-13, -71, -9, -70, -9, -68)
            ..cubicTo(-11, -65, -14, -65, -16, -68)
            ..close(),
          fill: Color(0xFF74A85F),
        ),
      ],
    ),
  ],
);

/// viewBox -65 -146 130 160
final artLinden = ArtGroup(
  children: [
    ArtShape(
      path: Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(0, 0), width: 68, height: 12),
        ),
      fill: Color(0xFF1C2621),
      fillOpacity: 0.12,
    ),
    ArtShape(
      path: Path()
        ..moveTo(-6, 0)
        ..cubicTo(-5, -18, -4, -32, -3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF7A5A3C),
    ),
    ArtShape(
      path: Path()
        ..moveTo(1.5, 0)
        ..cubicTo(2.5, -18, 2.6, -32, 3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF5C432C),
    ),
    ArtShape(
      path: Path()
        ..moveTo(-2, -38)
        ..cubicTo(-9, -45, -14, -49, -19, -56),
      stroke: Color(0xFF7A5A3C),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtShape(
      path: Path()
        ..moveTo(2, -42)
        ..cubicTo(9, -49, 13, -55, 17, -62),
      stroke: Color(0xFF7A5A3C),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtGroup(
      anim: ArtAnim.sw,
      children: [
        ArtGroup(
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-22, -73.9), radius: 20),
                ),
              fill: Color(0xFF4F7F3A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(21, -78.4), radius: 20),
                ),
              fill: Color(0xFF4F7F3A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -103), radius: 24),
                ),
              fill: Color(0xFF4F7F3A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-8, -62.7), radius: 17),
                ),
              fill: Color(0xFF4F7F3A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(15, -61.6), radius: 17),
                ),
              fill: Color(0xFF4F7F3A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-28, -94.1), radius: 15),
                ),
              fill: Color(0xFF4F7F3A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(28, -98.6), radius: 15),
                ),
              fill: Color(0xFF4F7F3A),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -0.4,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-15, -86.2), radius: 18),
                ),
              fill: Color(0xFF6E9F4E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(14, -91.8), radius: 19),
                ),
              fill: Color(0xFF6E9F4E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -70.6), radius: 19),
                ),
              fill: Color(0xFF6E9F4E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-4, -112), radius: 15),
                ),
              fill: Color(0xFF6E9F4E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(24, -78.4), radius: 12),
                ),
              fill: Color(0xFF6E9F4E),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -1.3,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-11, -100.8),
                    radius: 11,
                  ),
                ),
              fill: Color(0xFF8DBA62),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(10, -107.5), radius: 9),
                ),
              fill: Color(0xFF8DBA62),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-21, -81.8), radius: 9),
                ),
              fill: Color(0xFF8DBA62),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(4, -82.9), radius: 10),
                ),
              fill: Color(0xFF8DBA62),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(18, -91.8), radius: 7),
                ),
              fill: Color(0xFF8DBA62),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-14, -107.5),
                    radius: 2.4,
                  ),
                ),
              fill: Color(0xFFC2DC8A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(6, -116.5), radius: 2),
                ),
              fill: Color(0xFFC2DC8A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-24, -89.6), radius: 2),
                ),
              fill: Color(0xFFC2DC8A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(14, -98.6), radius: 2.2),
                ),
              fill: Color(0xFFC2DC8A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-2, -89.6), radius: 2),
                ),
              fill: Color(0xFFC2DC8A),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.tw,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-18, -78.4), radius: 3),
                ),
              fill: Color(0xFFF0DC82),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(12, -71.7), radius: 3),
                ),
              fill: Color(0xFFF0DC82),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(20, -100.8),
                    radius: 2.6,
                  ),
                ),
              fill: Color(0xFFF0DC82),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-6, -96.3), radius: 2.6),
                ),
              fill: Color(0xFFF0DC82),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(2, -65), radius: 2.6),
                ),
              fill: Color(0xFFF0DC82),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-26, -67.2),
                    radius: 2.4,
                  ),
                ),
              fill: Color(0xFFF0DC82),
            ),
          ],
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      duration: 6,
      children: [
        ArtShape(
          path: Path()
            ..moveTo(18, -67.2)
            ..cubicTo(21, -70.2, 25, -69.2, 25, -67.2)
            ..cubicTo(23, -64.2, 20, -64.2, 18, -67.2)
            ..close(),
          fill: Color(0xFF8DBA62),
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      delay: -3,
      duration: 8.5,
      children: [
        ArtShape(
          path: Path()
            ..moveTo(-16, -76.2)
            ..cubicTo(-13, -79.2, -9, -78.2, -9, -76.2)
            ..cubicTo(-11, -73.2, -14, -73.2, -16, -76.2)
            ..close(),
          fill: Color(0xFF8DBA62),
        ),
      ],
    ),
  ],
);

/// viewBox -65 -146 130 160
final artCedar = ArtGroup(
  children: [
    ArtShape(
      path: Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(0, 0), width: 68, height: 12),
        ),
      fill: Color(0xFF1C2621),
      fillOpacity: 0.12,
    ),
    ArtShape(
      path: Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-4, -112, 8, 112),
            const Radius.circular(2),
          ),
        ),
      fill: Color(0xFF6B4A34),
    ),
    ArtShape(
      path: Path()..addRect(Rect.fromLTWH(0, -112, 4, 112)),
      fill: Color(0xFF4F3626),
    ),
    ArtGroup(
      anim: ArtAnim.sw,
      children: [
        ArtGroup(
          anim: ArtAnim.bob,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(0, -40),
                    width: 92,
                    height: 18,
                  ),
                ),
              fill: Color(0xFF234C3C),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(-7, -44),
                    width: 74,
                    height: 10,
                  ),
                ),
              fill: Color(0xFF3B6F58),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(-14, -46),
                    width: 32,
                    height: 4.8,
                  ),
                ),
              fill: Color(0xFF5A8C74),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -0.6,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(0, -58),
                    width: 112,
                    height: 18,
                  ),
                ),
              fill: Color(0xFF234C3C),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(-8, -62),
                    width: 90,
                    height: 10,
                  ),
                ),
              fill: Color(0xFF3B6F58),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(-17, -64),
                    width: 40,
                    height: 4.8,
                  ),
                ),
              fill: Color(0xFF5A8C74),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -1.2,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(0, -76),
                    width: 96,
                    height: 18,
                  ),
                ),
              fill: Color(0xFF234C3C),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(-7, -80),
                    width: 76,
                    height: 10,
                  ),
                ),
              fill: Color(0xFF3B6F58),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(-14, -82),
                    width: 34,
                    height: 4.8,
                  ),
                ),
              fill: Color(0xFF5A8C74),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -1.8,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(0, -94),
                    width: 72,
                    height: 18,
                  ),
                ),
              fill: Color(0xFF234C3C),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(-5, -98),
                    width: 58,
                    height: 10,
                  ),
                ),
              fill: Color(0xFF3B6F58),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(-11, -100),
                    width: 26,
                    height: 4.8,
                  ),
                ),
              fill: Color(0xFF5A8C74),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -2.4,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(0, -110),
                    width: 44,
                    height: 18,
                  ),
                ),
              fill: Color(0xFF234C3C),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(-3, -114),
                    width: 36,
                    height: 10,
                  ),
                ),
              fill: Color(0xFF3B6F58),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(-7, -116),
                    width: 16,
                    height: 4.8,
                  ),
                ),
              fill: Color(0xFF5A8C74),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// viewBox -65 -146 130 160
final artOak = ArtGroup(
  children: [
    ArtShape(
      path: Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(0, 0), width: 78, height: 12),
        ),
      fill: Color(0xFF1C2621),
      fillOpacity: 0.12,
    ),
    ArtShape(
      path: Path()
        ..moveTo(-6, 0)
        ..cubicTo(-5, -18, -4, -32, -3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF6E5038),
    ),
    ArtShape(
      path: Path()
        ..moveTo(1.5, 0)
        ..cubicTo(2.5, -18, 2.6, -32, 3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF523A28),
    ),
    ArtShape(
      path: Path()
        ..moveTo(-2, -38)
        ..cubicTo(-9, -45, -14, -49, -19, -56),
      stroke: Color(0xFF6E5038),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtShape(
      path: Path()
        ..moveTo(2, -42)
        ..cubicTo(9, -49, 13, -55, 17, -62),
      stroke: Color(0xFF6E5038),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtGroup(
      anim: ArtAnim.sw,
      children: [
        ArtGroup(
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-25.3, -66), radius: 23),
                ),
              fill: Color(0xFF3E5E2A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(24.1, -70), radius: 23),
                ),
              fill: Color(0xFF3E5E2A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -92), radius: 27.6),
                ),
              fill: Color(0xFF3E5E2A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-9.2, -56),
                    radius: 19.5,
                  ),
                ),
              fill: Color(0xFF3E5E2A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(17.2, -55),
                    radius: 19.5,
                  ),
                ),
              fill: Color(0xFF3E5E2A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-32.2, -84),
                    radius: 17.2,
                  ),
                ),
              fill: Color(0xFF3E5E2A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(32.2, -88),
                    radius: 17.2,
                  ),
                ),
              fill: Color(0xFF3E5E2A),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -0.4,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-17.2, -77),
                    radius: 20.7,
                  ),
                ),
              fill: Color(0xFF5B7F3A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(16.1, -82),
                    radius: 21.8,
                  ),
                ),
              fill: Color(0xFF5B7F3A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -63), radius: 21.8),
                ),
              fill: Color(0xFF5B7F3A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-4.6, -100),
                    radius: 17.2,
                  ),
                ),
              fill: Color(0xFF5B7F3A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(27.6, -70),
                    radius: 13.8,
                  ),
                ),
              fill: Color(0xFF5B7F3A),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -1.3,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-12.6, -90),
                    radius: 12.6,
                  ),
                ),
              fill: Color(0xFF7C9E4E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(11.5, -96),
                    radius: 10.3,
                  ),
                ),
              fill: Color(0xFF7C9E4E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-24.1, -73),
                    radius: 10.3,
                  ),
                ),
              fill: Color(0xFF7C9E4E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(4.6, -74), radius: 11.5),
                ),
              fill: Color(0xFF7C9E4E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(20.7, -82), radius: 8),
                ),
              fill: Color(0xFF7C9E4E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-16.1, -96),
                    radius: 2.8,
                  ),
                ),
              fill: Color(0xFFA9C46F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(6.9, -104), radius: 2.3),
                ),
              fill: Color(0xFFA9C46F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-27.6, -80),
                    radius: 2.3,
                  ),
                ),
              fill: Color(0xFFA9C46F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(16.1, -88), radius: 2.5),
                ),
              fill: Color(0xFFA9C46F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-2.3, -80), radius: 2.3),
                ),
              fill: Color(0xFFA9C46F),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.tw,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-20.7, -70),
                    radius: 3.4,
                  ),
                ),
              fill: Color(0xFF8C5A2B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(13.8, -64), radius: 3.4),
                ),
              fill: Color(0xFF8C5A2B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(23, -90), radius: 3),
                ),
              fill: Color(0xFF8C5A2B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-6.9, -86), radius: 3),
                ),
              fill: Color(0xFF8C5A2B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(2.3, -58), radius: 3),
                ),
              fill: Color(0xFF8C5A2B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-29.9, -60),
                    radius: 2.8,
                  ),
                ),
              fill: Color(0xFF8C5A2B),
            ),
          ],
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      duration: 6,
      children: [
        ArtShape(
          path: Path()
            ..moveTo(20.7, -60)
            ..cubicTo(23.7, -63, 27.7, -62, 27.7, -60)
            ..cubicTo(25.7, -57, 22.7, -57, 20.7, -60)
            ..close(),
          fill: Color(0xFF7C9E4E),
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      delay: -3,
      duration: 8.5,
      children: [
        ArtShape(
          path: Path()
            ..moveTo(-18.4, -68)
            ..cubicTo(-15.4, -71, -11.4, -70, -11.4, -68)
            ..cubicTo(-13.4, -65, -16.4, -65, -18.4, -68)
            ..close(),
          fill: Color(0xFF7C9E4E),
        ),
      ],
    ),
  ],
);

/// viewBox -65 -146 130 160
final artCherry = ArtGroup(
  children: [
    ArtShape(
      path: Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(0, 0), width: 68, height: 12),
        ),
      fill: Color(0xFF1C2621),
      fillOpacity: 0.12,
    ),
    ArtShape(
      path: Path()
        ..moveTo(-6, 0)
        ..cubicTo(-5, -18, -4, -32, -3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF6B4A34),
    ),
    ArtShape(
      path: Path()
        ..moveTo(1.5, 0)
        ..cubicTo(2.5, -18, 2.6, -32, 3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF4F3626),
    ),
    ArtShape(
      path: Path()
        ..moveTo(-2, -38)
        ..cubicTo(-9, -45, -14, -49, -19, -56),
      stroke: Color(0xFF6B4A34),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtShape(
      path: Path()
        ..moveTo(2, -42)
        ..cubicTo(9, -49, 13, -55, 17, -62),
      stroke: Color(0xFF6B4A34),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtGroup(
      anim: ArtAnim.sw,
      children: [
        ArtGroup(
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-22, -66), radius: 20),
                ),
              fill: Color(0xFFE58FA6),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(21, -70), radius: 20),
                ),
              fill: Color(0xFFE58FA6),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -92), radius: 24),
                ),
              fill: Color(0xFFE58FA6),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-8, -56), radius: 17),
                ),
              fill: Color(0xFFE58FA6),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(15, -55), radius: 17),
                ),
              fill: Color(0xFFE58FA6),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-28, -84), radius: 15),
                ),
              fill: Color(0xFFE58FA6),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(28, -88), radius: 15),
                ),
              fill: Color(0xFFE58FA6),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -0.4,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-15, -77), radius: 18),
                ),
              fill: Color(0xFFF2B8C6),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(14, -82), radius: 19),
                ),
              fill: Color(0xFFF2B8C6),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -63), radius: 19),
                ),
              fill: Color(0xFFF2B8C6),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-4, -100), radius: 15),
                ),
              fill: Color(0xFFF2B8C6),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(24, -70), radius: 12),
                ),
              fill: Color(0xFFF2B8C6),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -1.3,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-11, -90), radius: 11),
                ),
              fill: Color(0xFFF8D3DC),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(10, -96), radius: 9),
                ),
              fill: Color(0xFFF8D3DC),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-21, -73), radius: 9),
                ),
              fill: Color(0xFFF8D3DC),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(4, -74), radius: 10),
                ),
              fill: Color(0xFFF8D3DC),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(18, -82), radius: 7),
                ),
              fill: Color(0xFFF8D3DC),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-14, -96), radius: 2.4),
                ),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(6, -104), radius: 2),
                ),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-24, -80), radius: 2),
                ),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(14, -88), radius: 2.2),
                ),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-2, -80), radius: 2),
                ),
              fill: Color(0xFFFFFFFF),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.tw,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-18, -70), radius: 3),
                ),
              fill: Color(0xFFD9607E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(12, -64), radius: 3),
                ),
              fill: Color(0xFFD9607E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(20, -90), radius: 2.6),
                ),
              fill: Color(0xFFD9607E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-6, -86), radius: 2.6),
                ),
              fill: Color(0xFFD9607E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(2, -58), radius: 2.6),
                ),
              fill: Color(0xFFD9607E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-26, -60), radius: 2.4),
                ),
              fill: Color(0xFFD9607E),
            ),
          ],
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      duration: 6,
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(18, -60),
                width: 6,
                height: 4,
              ),
            ),
          fill: Color(0xFFF8C9D4),
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      delay: -3,
      duration: 8.5,
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(-16, -68),
                width: 6,
                height: 4,
              ),
            ),
          fill: Color(0xFFF8C9D4),
        ),
      ],
    ),
  ],
);

/// viewBox -65 -146 130 160
final artJudas = ArtGroup(
  children: [
    ArtShape(
      path: Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(0, 0), width: 68, height: 12),
        ),
      fill: Color(0xFF1C2621),
      fillOpacity: 0.12,
    ),
    ArtShape(
      path: Path()
        ..moveTo(-6, 0)
        ..cubicTo(-5, -18, -4, -32, -3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF6B4A34),
    ),
    ArtShape(
      path: Path()
        ..moveTo(1.5, 0)
        ..cubicTo(2.5, -18, 2.6, -32, 3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF4F3626),
    ),
    ArtShape(
      path: Path()
        ..moveTo(-2, -38)
        ..cubicTo(-9, -45, -14, -49, -19, -56),
      stroke: Color(0xFF6B4A34),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtShape(
      path: Path()
        ..moveTo(2, -42)
        ..cubicTo(9, -49, 13, -55, 17, -62),
      stroke: Color(0xFF6B4A34),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtGroup(
      anim: ArtAnim.sw,
      children: [
        ArtGroup(
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-22, -66), radius: 20),
                ),
              fill: Color(0xFF8E3B66),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(21, -70), radius: 20),
                ),
              fill: Color(0xFF8E3B66),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -92), radius: 24),
                ),
              fill: Color(0xFF8E3B66),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-8, -56), radius: 17),
                ),
              fill: Color(0xFF8E3B66),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(15, -55), radius: 17),
                ),
              fill: Color(0xFF8E3B66),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-28, -84), radius: 15),
                ),
              fill: Color(0xFF8E3B66),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(28, -88), radius: 15),
                ),
              fill: Color(0xFF8E3B66),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -0.4,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-15, -77), radius: 18),
                ),
              fill: Color(0xFFB4507F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(14, -82), radius: 19),
                ),
              fill: Color(0xFFB4507F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -63), radius: 19),
                ),
              fill: Color(0xFFB4507F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-4, -100), radius: 15),
                ),
              fill: Color(0xFFB4507F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(24, -70), radius: 12),
                ),
              fill: Color(0xFFB4507F),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -1.3,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-11, -90), radius: 11),
                ),
              fill: Color(0xFFCE6F9B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(10, -96), radius: 9),
                ),
              fill: Color(0xFFCE6F9B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-21, -73), radius: 9),
                ),
              fill: Color(0xFFCE6F9B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(4, -74), radius: 10),
                ),
              fill: Color(0xFFCE6F9B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(18, -82), radius: 7),
                ),
              fill: Color(0xFFCE6F9B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-14, -96), radius: 2.4),
                ),
              fill: Color(0xFFE7A3C3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(6, -104), radius: 2),
                ),
              fill: Color(0xFFE7A3C3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-24, -80), radius: 2),
                ),
              fill: Color(0xFFE7A3C3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(14, -88), radius: 2.2),
                ),
              fill: Color(0xFFE7A3C3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-2, -80), radius: 2),
                ),
              fill: Color(0xFFE7A3C3),
            ),
          ],
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      duration: 6,
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(18, -60),
                width: 6,
                height: 4,
              ),
            ),
          fill: Color(0xFFCE6F9B),
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      delay: -3,
      duration: 8.5,
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(-16, -68),
                width: 6,
                height: 4,
              ),
            ),
          fill: Color(0xFFCE6F9B),
        ),
      ],
    ),
  ],
);

/// viewBox -20 -20 40 40
final artButterfly = ArtGroup(
  children: [
    ArtGroup(
      duration: 1,
      children: [
        ArtGroup(
          anim: ArtAnim.hover,
          children: [
            ArtGroup(
              anim: ArtAnim.flap,
              children: [
                ArtShape(
                  path: Path()
                    ..moveTo(0, 0)
                    ..cubicTo(-7, -10, -14, -6, -11, 1)
                    ..cubicTo(-9, 4, -4, 3, 0, 0)
                    ..close(),
                  fill: Color(0xFFE58A3A),
                ),
                ArtShape(
                  path: Path()
                    ..moveTo(0, 0)
                    ..cubicTo(7, -10, 14, -6, 11, 1)
                    ..cubicTo(9, 4, 4, 3, 0, 0)
                    ..close(),
                  fill: Color(0xFFE58A3A),
                ),
                ArtShape(
                  path: Path()
                    ..moveTo(0, 1)
                    ..cubicTo(-6, 3, -8, 9, -3, 9)
                    ..cubicTo(-1, 8, 0, 5, 0, 1)
                    ..close(),
                  fill: Color(0xFFF2B56B),
                ),
                ArtShape(
                  path: Path()
                    ..moveTo(0, 1)
                    ..cubicTo(6, 3, 8, 9, 3, 9)
                    ..cubicTo(1, 8, 0, 5, 0, 1)
                    ..close(),
                  fill: Color(0xFFF2B56B),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-7, -3),
                        radius: 1.4,
                      ),
                    ),
                  fill: Color(0xFFFFFFFF),
                  fillOpacity: 0.8,
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(7, -3), radius: 1.4),
                    ),
                  fill: Color(0xFFFFFFFF),
                  fillOpacity: 0.8,
                ),
              ],
            ),
            ArtShape(
              path: Path()
                ..addRRect(
                  RRect.fromRectAndRadius(
                    Rect.fromLTWH(-0.9, -4, 1.8, 11),
                    const Radius.circular(0.9),
                  ),
                ),
              fill: Color(0xFF2B2B2B),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-0.5, -4)
                ..quadraticBezierTo(-2.5, -8, -4.5, -9)
                ..moveTo(0.5, -4)
                ..quadraticBezierTo(2.5, -8, 4.5, -9),
              stroke: Color(0xFF2B2B2B),
              strokeWidth: 0.7,
            ),
          ],
        ),
      ],
    ),
  ],
);

/// viewBox -12 -12 24 20
final artBee = ArtGroup(
  children: [
    ArtGroup(
      duration: 1,
      children: [
        ArtGroup(
          anim: ArtAnim.hover,
          duration: 0.9,
          children: [
            ArtGroup(
              anim: ArtAnim.buzz,
              children: [
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCenter(
                        center: const Offset(-2, -5),
                        width: 6.8,
                        height: 4.8,
                      ),
                    ),
                  fill: Color(0xFFFFFFFF),
                  fillOpacity: 0.85,
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCenter(
                        center: const Offset(2.5, -5),
                        width: 6,
                        height: 4.4,
                      ),
                    ),
                  fill: Color(0xFFFFFFFF),
                  fillOpacity: 0.85,
                ),
              ],
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(0, 0),
                    width: 10.4,
                    height: 7.2,
                  ),
                ),
              fill: Color(0xFFF2C230),
            ),
            ArtShape(
              path: Path()..addRect(Rect.fromLTWH(-1.6, -3.4, 1.6, 6.8)),
              fill: Color(0xFF2B2B2B),
            ),
            ArtShape(
              path: Path()..addRect(Rect.fromLTWH(1.6, -3.2, 1.4, 6.4)),
              fill: Color(0xFF2B2B2B),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-4.6, -0.6),
                    radius: 1.8,
                  ),
                ),
              fill: Color(0xFF2B2B2B),
            ),
            ArtShape(
              path: Path()
                ..moveTo(5, 0)
                ..lineTo(7, 0),
              fill: Color(0xFF000000),
              stroke: Color(0xFF2B2B2B),
              strokeWidth: 1,
            ),
          ],
        ),
      ],
    ),
  ],
);

/// viewBox -12 -12 24 20
final artBird = ArtGroup(
  children: [
    ArtGroup(
      duration: 12,
      children: [
        ArtGroup(
          anim: ArtAnim.flap,
          duration: 0.18,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(-7, -2)
                ..quadraticBezierTo(-3, -9, 0, -2)
                ..quadraticBezierTo(3, -9, 7, -2),
              stroke: Color(0xFF3B3F3D),
              strokeWidth: 2,
              roundCap: true,
            ),
          ],
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(0, 0),
                width: 10,
                height: 7.2,
              ),
            ),
          fill: Color(0xFFE07A4F),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(4, -2), radius: 2.6),
            ),
          fill: Color(0xFFE07A4F),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(5, -2.6), radius: 0.7),
            ),
          fill: Color(0xFF1C2621),
        ),
        ArtShape(
          path: Path()
            ..moveTo(6.6, -1.8)
            ..lineTo(9, -1.2)
            ..lineTo(6.6, -0.6)
            ..close(),
          fill: Color(0xFFF2C230),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-5, 0)
            ..lineTo(-9, -2)
            ..lineTo(-8, 1)
            ..close(),
          fill: Color(0xFFB85A35),
        ),
      ],
    ),
  ],
);

/// viewBox -10 -18 34 22
final artFlower = ArtGroup(
  children: [
    ArtGroup(
      anim: ArtAnim.sw,
      duration: 2.4,
      children: [
        ArtShape(
          path: Path()
            ..moveTo(0, 0)
            ..lineTo(0, -9),
          fill: Color(0xFF000000),
          stroke: Color(0xFF5E9A58),
          strokeWidth: 1.4,
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(-2.4, -11), radius: 2.4),
            ),
          fill: Color(0xFFF2B8C6),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(2.4, -11), radius: 2.4),
            ),
          fill: Color(0xFFF2B8C6),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(0, -13.4), radius: 2.4),
            ),
          fill: Color(0xFFF2B8C6),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(0, -9.6), radius: 2.4),
            ),
          fill: Color(0xFFF2B8C6),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(0, -11.4), radius: 1.6),
            ),
          fill: Color(0xFFF2C230),
        ),
      ],
    ),
    ArtGroup(
      dx: 14,
      dy: 0,
      children: [
        ArtGroup(
          anim: ArtAnim.sw,
          duration: 2.8,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(-4, 0)
                ..quadraticBezierTo(-3, -6, -5, -9)
                ..moveTo(0, 0)
                ..quadraticBezierTo(0, -8, 1, -11)
                ..moveTo(4, 0)
                ..quadraticBezierTo(3, -6, 6, -8),
              stroke: Color(0xFF6E9F4E),
              strokeWidth: 1.6,
              roundCap: true,
            ),
          ],
        ),
      ],
    ),
  ],
);

/// viewBox -65 -146 130 160
final artMaple = ArtGroup(
  children: [
    ArtShape(
      path: Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(0, 0), width: 76, height: 12),
        ),
      fill: Color(0xFF1C2621),
      fillOpacity: 0.12,
    ),
    ArtShape(
      path: Path()
        ..moveTo(-6, 0)
        ..cubicTo(-5, -18, -4, -32, -3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF6E5038),
    ),
    ArtShape(
      path: Path()
        ..moveTo(1.5, 0)
        ..cubicTo(2.5, -18, 2.6, -32, 3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF523A28),
    ),
    ArtShape(
      path: Path()
        ..moveTo(-2, -38)
        ..cubicTo(-9, -45, -14, -49, -19, -56),
      stroke: Color(0xFF6E5038),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtShape(
      path: Path()
        ..moveTo(2, -42)
        ..cubicTo(9, -49, 13, -55, 17, -62),
      stroke: Color(0xFF6E5038),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtGroup(
      anim: ArtAnim.sw,
      children: [
        ArtGroup(
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-22, -66), radius: 20),
                ),
              fill: Color(0xFFC2502E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(21, -70), radius: 20),
                ),
              fill: Color(0xFFC2502E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -92), radius: 24),
                ),
              fill: Color(0xFFC2502E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-8, -56), radius: 17),
                ),
              fill: Color(0xFFC2502E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(15, -55), radius: 17),
                ),
              fill: Color(0xFFC2502E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-28, -84), radius: 15),
                ),
              fill: Color(0xFFC2502E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(28, -88), radius: 15),
                ),
              fill: Color(0xFFC2502E),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -0.4,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-15, -77), radius: 18),
                ),
              fill: Color(0xFFE07A4F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(14, -82), radius: 19),
                ),
              fill: Color(0xFFE07A4F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -63), radius: 19),
                ),
              fill: Color(0xFFE07A4F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-4, -100), radius: 15),
                ),
              fill: Color(0xFFE07A4F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(24, -70), radius: 12),
                ),
              fill: Color(0xFFE07A4F),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -1.3,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-11, -90), radius: 11),
                ),
              fill: Color(0xFFF2A15F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(10, -96), radius: 9),
                ),
              fill: Color(0xFFF2A15F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-21, -73), radius: 9),
                ),
              fill: Color(0xFFF2A15F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(4, -74), radius: 10),
                ),
              fill: Color(0xFFF2A15F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(18, -82), radius: 7),
                ),
              fill: Color(0xFFF2A15F),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-14, -96), radius: 2.4),
                ),
              fill: Color(0xFFF8C98A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(6, -104), radius: 2),
                ),
              fill: Color(0xFFF8C98A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-24, -80), radius: 2),
                ),
              fill: Color(0xFFF8C98A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(14, -88), radius: 2.2),
                ),
              fill: Color(0xFFF8C98A),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-2, -80), radius: 2),
                ),
              fill: Color(0xFFF8C98A),
            ),
          ],
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      duration: 6,
      children: [
        ArtShape(
          path: Path()
            ..moveTo(18, -60)
            ..cubicTo(21, -63, 25, -62, 25, -60)
            ..cubicTo(23, -57, 20, -57, 18, -60)
            ..close(),
          fill: Color(0xFFF2A15F),
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      delay: -3,
      duration: 8.5,
      children: [
        ArtShape(
          path: Path()
            ..moveTo(-16, -68)
            ..cubicTo(-13, -71, -9, -70, -9, -68)
            ..cubicTo(-11, -65, -14, -65, -16, -68)
            ..close(),
          fill: Color(0xFFF2A15F),
        ),
      ],
    ),
  ],
);

/// viewBox -65 -146 130 160
final artMagnolia = ArtGroup(
  children: [
    ArtShape(
      path: Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(0, 0), width: 68, height: 12),
        ),
      fill: Color(0xFF1C2621),
      fillOpacity: 0.12,
    ),
    ArtShape(
      path: Path()
        ..moveTo(-6, 0)
        ..cubicTo(-5, -18, -4, -32, -3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF7A5A3C),
    ),
    ArtShape(
      path: Path()
        ..moveTo(1.5, 0)
        ..cubicTo(2.5, -18, 2.6, -32, 3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF5C432C),
    ),
    ArtShape(
      path: Path()
        ..moveTo(-2, -38)
        ..cubicTo(-9, -45, -14, -49, -19, -56),
      stroke: Color(0xFF7A5A3C),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtShape(
      path: Path()
        ..moveTo(2, -42)
        ..cubicTo(9, -49, 13, -55, 17, -62),
      stroke: Color(0xFF7A5A3C),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtGroup(
      anim: ArtAnim.sw,
      children: [
        ArtGroup(
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-22, -73.9), radius: 20),
                ),
              fill: Color(0xFFD9A3C8),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(21, -78.4), radius: 20),
                ),
              fill: Color(0xFFD9A3C8),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -103), radius: 24),
                ),
              fill: Color(0xFFD9A3C8),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-8, -62.7), radius: 17),
                ),
              fill: Color(0xFFD9A3C8),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(15, -61.6), radius: 17),
                ),
              fill: Color(0xFFD9A3C8),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-28, -94.1), radius: 15),
                ),
              fill: Color(0xFFD9A3C8),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(28, -98.6), radius: 15),
                ),
              fill: Color(0xFFD9A3C8),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -0.4,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-15, -86.2), radius: 18),
                ),
              fill: Color(0xFFEBC1DC),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(14, -91.8), radius: 19),
                ),
              fill: Color(0xFFEBC1DC),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -70.6), radius: 19),
                ),
              fill: Color(0xFFEBC1DC),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-4, -112), radius: 15),
                ),
              fill: Color(0xFFEBC1DC),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(24, -78.4), radius: 12),
                ),
              fill: Color(0xFFEBC1DC),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -1.3,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-11, -100.8),
                    radius: 11,
                  ),
                ),
              fill: Color(0xFFF6DDEB),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(10, -107.5), radius: 9),
                ),
              fill: Color(0xFFF6DDEB),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-21, -81.8), radius: 9),
                ),
              fill: Color(0xFFF6DDEB),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(4, -82.9), radius: 10),
                ),
              fill: Color(0xFFF6DDEB),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(18, -91.8), radius: 7),
                ),
              fill: Color(0xFFF6DDEB),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-14, -107.5),
                    radius: 2.4,
                  ),
                ),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(6, -116.5), radius: 2),
                ),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-24, -89.6), radius: 2),
                ),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(14, -98.6), radius: 2.2),
                ),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-2, -89.6), radius: 2),
                ),
              fill: Color(0xFFFFFFFF),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.tw,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(-18, -75)
                ..cubicTo(-24, -77, -24, -83, -21, -85)
                ..cubicTo(-19, -82, -17, -82, -15, -85)
                ..cubicTo(-12, -83, -12, -77, -18, -75)
                ..close(),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-18, -79), radius: 1.6),
                ),
              fill: Color(0xFFD9A3C8),
            ),
            ArtShape(
              path: Path()
                ..moveTo(12, -69)
                ..cubicTo(6, -71, 6, -77, 9, -79)
                ..cubicTo(11, -76, 13, -76, 15, -79)
                ..cubicTo(18, -77, 18, -71, 12, -69)
                ..close(),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(12, -73), radius: 1.6),
                ),
              fill: Color(0xFFD9A3C8),
            ),
            ArtShape(
              path: Path()
                ..moveTo(20, -98)
                ..cubicTo(14, -100, 14, -106, 17, -108)
                ..cubicTo(19, -105, 21, -105, 23, -108)
                ..cubicTo(26, -106, 26, -100, 20, -98)
                ..close(),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(20, -102), radius: 1.6),
                ),
              fill: Color(0xFFD9A3C8),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-6, -93)
                ..cubicTo(-12, -95, -12, -101, -9, -103)
                ..cubicTo(-7, -100, -5, -100, -3, -103)
                ..cubicTo(0, -101, 0, -95, -6, -93)
                ..close(),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-6, -97), radius: 1.6),
                ),
              fill: Color(0xFFD9A3C8),
            ),
            ArtShape(
              path: Path()
                ..moveTo(2, -62)
                ..cubicTo(-4, -64, -4, -70, -1, -72)
                ..cubicTo(1, -69, 3, -69, 5, -72)
                ..cubicTo(8, -70, 8, -64, 2, -62)
                ..close(),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(2, -66), radius: 1.6),
                ),
              fill: Color(0xFFD9A3C8),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-26, -64)
                ..cubicTo(-32, -66, -32, -72, -29, -74)
                ..cubicTo(-27, -71, -25, -71, -23, -74)
                ..cubicTo(-20, -72, -20, -66, -26, -64)
                ..close(),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-26, -68), radius: 1.6),
                ),
              fill: Color(0xFFD9A3C8),
            ),
            ArtShape(
              path: Path()
                ..moveTo(8, -109)
                ..cubicTo(2, -111, 2, -117, 5, -119)
                ..cubicTo(7, -116, 9, -116, 11, -119)
                ..cubicTo(14, -117, 14, -111, 8, -109)
                ..close(),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(8, -113), radius: 1.6),
                ),
              fill: Color(0xFFD9A3C8),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-30, -89)
                ..cubicTo(-36, -91, -36, -97, -33, -99)
                ..cubicTo(-31, -96, -29, -96, -27, -99)
                ..cubicTo(-24, -97, -24, -91, -30, -89)
                ..close(),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-30, -93), radius: 1.6),
                ),
              fill: Color(0xFFD9A3C8),
            ),
          ],
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      duration: 6,
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(18, -67.2),
                width: 6,
                height: 4,
              ),
            ),
          fill: Color(0xFFF6DDEB),
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      delay: -3,
      duration: 8.5,
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(-16, -76.2),
                width: 6,
                height: 4,
              ),
            ),
          fill: Color(0xFFF6DDEB),
        ),
      ],
    ),
  ],
);

/// viewBox -65 -146 130 160
final artSnowPine = ArtGroup(
  children: [
    ArtShape(
      path: Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(0, 0), width: 60, height: 12),
        ),
      fill: Color(0xFF1C2621),
      fillOpacity: 0.12,
    ),
    ArtShape(
      path: Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-4, -36, 8, 36),
            const Radius.circular(2),
          ),
        ),
      fill: Color(0xFF7A5A3C),
    ),
    ArtShape(
      path: Path()..addRect(Rect.fromLTWH(0, -36, 4, 36)),
      fill: Color(0xFF5C432C),
    ),
    ArtGroup(
      anim: ArtAnim.sw,
      children: [
        ArtGroup(
          anim: ArtAnim.bob,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(0, -74)
                ..lineTo(37, -34)
                ..quadraticBezierTo(0, -27, -37, -34)
                ..close(),
              fill: Color(0xFF24573F),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -74)
                ..lineTo(-37, -34)
                ..quadraticBezierTo(-17, -30, 0, -28)
                ..close(),
              fill: Color(0xFF3E7D5C),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -74)
                ..lineTo(-15, -56),
              fill: Color(0xFF000000),
              stroke: Color(0xFF5E9C78),
              strokeWidth: 2,
              roundCap: true,
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -74)
                ..lineTo(11.1, -62)
                ..quadraticBezierTo(0, -65.2, -11.1, -62)
                ..close(),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-37, -34)
                ..quadraticBezierTo(0, -27, 37, -34)
                ..quadraticBezierTo(18.5, -32, 0, -25)
                ..quadraticBezierTo(-18.5, -32, -37, -34)
                ..close(),
              fill: Color(0xFFFFFFFF),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -0.5,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(0, -92)
                ..lineTo(29, -56)
                ..quadraticBezierTo(0, -49, -29, -56)
                ..close(),
              fill: Color(0xFF24573F),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -92)
                ..lineTo(-29, -56)
                ..quadraticBezierTo(-13, -52, 0, -50)
                ..close(),
              fill: Color(0xFF3E7D5C),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -92)
                ..lineTo(-12, -76),
              fill: Color(0xFF000000),
              stroke: Color(0xFF5E9C78),
              strokeWidth: 2,
              roundCap: true,
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -92)
                ..lineTo(8.7, -81.2)
                ..quadraticBezierTo(0, -84.1, -8.7, -81.2)
                ..close(),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-29, -56)
                ..quadraticBezierTo(0, -49, 29, -56)
                ..quadraticBezierTo(14.5, -54, 0, -47)
                ..quadraticBezierTo(-14.5, -54, -29, -56)
                ..close(),
              fill: Color(0xFFFFFFFF),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -1,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(0, -108)
                ..lineTo(21, -76)
                ..quadraticBezierTo(0, -69, -21, -76)
                ..close(),
              fill: Color(0xFF24573F),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -108)
                ..lineTo(-21, -76)
                ..quadraticBezierTo(-9, -72, 0, -70)
                ..close(),
              fill: Color(0xFF3E7D5C),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -108)
                ..lineTo(-8, -94),
              fill: Color(0xFF000000),
              stroke: Color(0xFF5E9C78),
              strokeWidth: 2,
              roundCap: true,
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -108)
                ..lineTo(6.3, -98.4)
                ..quadraticBezierTo(0, -101, -6.3, -98.4)
                ..close(),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-21, -76)
                ..quadraticBezierTo(0, -69, 21, -76)
                ..quadraticBezierTo(10.5, -74, 0, -67)
                ..quadraticBezierTo(-10.5, -74, -21, -76)
                ..close(),
              fill: Color(0xFFFFFFFF),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -1.5,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(0, -122)
                ..lineTo(13, -94)
                ..quadraticBezierTo(0, -87, -13, -94)
                ..close(),
              fill: Color(0xFF24573F),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -122)
                ..lineTo(-13, -94)
                ..quadraticBezierTo(-6, -90, 0, -88)
                ..close(),
              fill: Color(0xFF3E7D5C),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -122)
                ..lineTo(-5, -109),
              fill: Color(0xFF000000),
              stroke: Color(0xFF5E9C78),
              strokeWidth: 2,
              roundCap: true,
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -122)
                ..lineTo(3.9, -113.6)
                ..quadraticBezierTo(0, -115.8, -3.9, -113.6)
                ..close(),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-13, -94)
                ..quadraticBezierTo(0, -87, 13, -94)
                ..quadraticBezierTo(6.5, -92, 0, -85)
                ..quadraticBezierTo(-6.5, -92, -13, -94)
                ..close(),
              fill: Color(0xFFFFFFFF),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.fall,
          duration: 7,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(14, -70), radius: 1.6),
                ),
              fill: Color(0xFFFFFFFF),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.fall,
          delay: -3.5,
          duration: 9,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-18, -88), radius: 1.4),
                ),
              fill: Color(0xFFFFFFFF),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// viewBox -65 -146 130 160
final artWisteria = ArtGroup(
  children: [
    ArtShape(
      path: Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(0, 0), width: 68, height: 12),
        ),
      fill: Color(0xFF1C2621),
      fillOpacity: 0.12,
    ),
    ArtShape(
      path: Path()
        ..moveTo(-6, 0)
        ..cubicTo(-5, -18, -4, -32, -3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF6B4A34),
    ),
    ArtShape(
      path: Path()
        ..moveTo(1.5, 0)
        ..cubicTo(2.5, -18, 2.6, -32, 3, -48)
        ..lineTo(3, -48)
        ..cubicTo(4, -32, 5, -18, 6, 0)
        ..close(),
      fill: Color(0xFF4F3626),
    ),
    ArtShape(
      path: Path()
        ..moveTo(-2, -38)
        ..cubicTo(-9, -45, -14, -49, -19, -56),
      stroke: Color(0xFF6B4A34),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtShape(
      path: Path()
        ..moveTo(2, -42)
        ..cubicTo(9, -49, 13, -55, 17, -62),
      stroke: Color(0xFF6B4A34),
      strokeWidth: 3,
      roundCap: true,
    ),
    ArtGroup(
      anim: ArtAnim.sw,
      children: [
        ArtGroup(
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-22, -58.1), radius: 20),
                ),
              fill: Color(0xFF7E6BB5),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(21, -61.6), radius: 20),
                ),
              fill: Color(0xFF7E6BB5),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -81), radius: 24),
                ),
              fill: Color(0xFF7E6BB5),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-8, -49.3), radius: 17),
                ),
              fill: Color(0xFF7E6BB5),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(15, -48.4), radius: 17),
                ),
              fill: Color(0xFF7E6BB5),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-28, -73.9), radius: 15),
                ),
              fill: Color(0xFF7E6BB5),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(28, -77.4), radius: 15),
                ),
              fill: Color(0xFF7E6BB5),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -0.4,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-15, -67.8), radius: 18),
                ),
              fill: Color(0xFF9C8BD0),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(14, -72.2), radius: 19),
                ),
              fill: Color(0xFF9C8BD0),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -55.4), radius: 19),
                ),
              fill: Color(0xFF9C8BD0),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-4, -88), radius: 15),
                ),
              fill: Color(0xFF9C8BD0),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(24, -61.6), radius: 12),
                ),
              fill: Color(0xFF9C8BD0),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -1.3,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-11, -79.2), radius: 11),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(10, -84.5), radius: 9),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-21, -64.2), radius: 9),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(4, -65.1), radius: 10),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(18, -72.2), radius: 7),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-14, -84.5),
                    radius: 2.4,
                  ),
                ),
              fill: Color(0xFFDDD5F4),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(6, -91.5), radius: 2),
                ),
              fill: Color(0xFFDDD5F4),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-24, -70.4), radius: 2),
                ),
              fill: Color(0xFFDDD5F4),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(14, -77.4), radius: 2.2),
                ),
              fill: Color(0xFFDDD5F4),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-2, -70.4), radius: 2),
                ),
              fill: Color(0xFFDDD5F4),
            ),
          ],
        ),
        ArtGroup(
          anim: ArtAnim.bob,
          delay: -0.8,
          children: [
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-34, -58), radius: 4.2),
                ),
              fill: Color(0xFF9C8BD0),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-33.2, -52.8),
                    radius: 3.5,
                  ),
                ),
              fill: Color(0xFF9C8BD0),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-34, -47.6),
                    radius: 2.8,
                  ),
                ),
              fill: Color(0xFF9C8BD0),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-33.2, -42.4),
                    radius: 2.1,
                  ),
                ),
              fill: Color(0xFF9C8BD0),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-35.2, -58.8),
                    radius: 1.3,
                  ),
                ),
              fill: Color(0xFFDDD5F4),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-22, -46), radius: 4.2),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-21.2, -40.8),
                    radius: 3.5,
                  ),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-22, -35.6),
                    radius: 2.8,
                  ),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-21.2, -30.4),
                    radius: 2.1,
                  ),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-22, -25.2),
                    radius: 1.4,
                  ),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-23.2, -46.8),
                    radius: 1.3,
                  ),
                ),
              fill: Color(0xFFDDD5F4),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-8, -42), radius: 4.2),
                ),
              fill: Color(0xFF9C8BD0),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-7.2, -36.8),
                    radius: 3.5,
                  ),
                ),
              fill: Color(0xFF9C8BD0),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-8, -31.6), radius: 2.8),
                ),
              fill: Color(0xFF9C8BD0),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-7.2, -26.4),
                    radius: 2.1,
                  ),
                ),
              fill: Color(0xFF9C8BD0),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(-9.2, -42.8),
                    radius: 1.3,
                  ),
                ),
              fill: Color(0xFFDDD5F4),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(8, -42), radius: 4.2),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(8.8, -36.8),
                    radius: 3.5,
                  ),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(8, -31.6), radius: 2.8),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(8.8, -26.4),
                    radius: 2.1,
                  ),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(8, -21.2), radius: 1.4),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(6.8, -42.8),
                    radius: 1.3,
                  ),
                ),
              fill: Color(0xFFDDD5F4),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(22, -47), radius: 4.2),
                ),
              fill: Color(0xFF9C8BD0),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(22.8, -41.8),
                    radius: 3.5,
                  ),
                ),
              fill: Color(0xFF9C8BD0),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(22, -36.6), radius: 2.8),
                ),
              fill: Color(0xFF9C8BD0),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(22.8, -31.4),
                    radius: 2.1,
                  ),
                ),
              fill: Color(0xFF9C8BD0),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(20.8, -47.8),
                    radius: 1.3,
                  ),
                ),
              fill: Color(0xFFDDD5F4),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(35, -58), radius: 4.2),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(35.8, -52.8),
                    radius: 3.5,
                  ),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(35, -47.6), radius: 2.8),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(35.8, -42.4),
                    radius: 2.1,
                  ),
                ),
              fill: Color(0xFFBBAEE3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(
                    center: const Offset(33.8, -58.8),
                    radius: 1.3,
                  ),
                ),
              fill: Color(0xFFDDD5F4),
            ),
          ],
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      duration: 6,
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(18, -40),
                width: 4.8,
                height: 3.2,
              ),
            ),
          fill: Color(0xFFBBAEE3),
        ),
      ],
    ),
    ArtGroup(
      anim: ArtAnim.fall,
      delay: -3,
      duration: 8.5,
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(-16, -44),
                width: 4.8,
                height: 3.2,
              ),
            ),
          fill: Color(0xFFBBAEE3),
        ),
      ],
    ),
  ],
);
