// ÜRETİLDİ: tool/gen_farm_art.py, tool/farm_art.md'den. Elle düzenleme.
// ignore_for_file: prefer_const_constructors, lines_longer_than_80_chars

import 'package:material_ui/material_ui.dart';

import '../../forest/art/art.dart';
import 'farm_art.dart';

final farmArt = <FarmArt, FarmDrawing>{
  FarmArt.cowTail: FarmDrawing(
    const Rect.fromLTWH(-6, -4, 18, 32),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(9, 6, 6, 22),
          stroke: Color(0xFF8A5A3C),
          strokeWidth: 2.6,
          roundCap: true,
        ),
        ArtShape(
          path: Path()
            ..moveTo(6, 20)
            ..quadraticBezierTo(2, 25, 6, 28)
            ..quadraticBezierTo(10, 25, 6, 20),
          fill: Color(0xFF5E3B26),
        ),
      ],
    ),
  ),
  FarmArt.cowLegFar: FarmDrawing(
    const Rect.fromLTWH(-5, -5, 10, 24),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..moveTo(0, 0)
            ..lineTo(0, 14),
          fill: Color(0xFF000000),
          stroke: Color(0xFFD9CDBB),
          strokeWidth: 7,
          roundCap: true,
        ),
      ],
    ),
  ),
  FarmArt.cowLegNear: FarmDrawing(
    const Rect.fromLTWH(-5, -5, 10, 24),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..moveTo(0, 0)
            ..lineTo(0, 14),
          fill: Color(0xFF000000),
          stroke: Color(0xFFFBF6EC),
          strokeWidth: 7,
          roundCap: true,
        ),
      ],
    ),
  ),
  FarmArt.cowBody: FarmDrawing(
    const Rect.fromLTWH(-27, -43, 60, 42),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(13, -11),
                width: 16,
                height: 12,
              ),
            ),
          fill: Color(0xFFF0A9A0),
        ),
        ArtShape(
          path: Path()
            ..addRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(-24, -40, 54, 30),
                const Radius.circular(14),
              ),
            ),
          fill: Color(0xFFFBF6EC),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-4, -40)
            ..lineTo(12, -40)
            ..quadraticBezierTo(16, -28, 5, -25)
            ..quadraticBezierTo(-6, -26, -4, -40)
            ..close()
            ..moveTo(30, -28)
            ..quadraticBezierTo(18, -30, 19, -20)
            ..quadraticBezierTo(24, -11, 28, -18)
            ..quadraticBezierTo(30, -22, 30, -28)
            ..close()
            ..moveTo(-20, -22)
            ..quadraticBezierTo(-10, -24, -9, -15)
            ..quadraticBezierTo(-13, -10, -18, -13)
            ..quadraticBezierTo(-22, -17, -20, -22)
            ..close(),
          fill: Color(0xFF8A5A3C),
        ),
      ],
    ),
  ),
  FarmArt.cowHead: FarmDrawing(
    const Rect.fromLTWH(-52, -62, 46, 44),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..moveTo(-38, -50)
            ..quadraticBezierTo(-42, -57, -37, -59)
            ..moveTo(-22, -50)
            ..quadraticBezierTo(-18, -57, -23, -59),
          stroke: Color(0xFFE4C88F),
          strokeWidth: 3.4,
          roundCap: true,
        ),
        ArtShape(
          path: rotatedPath(
            Path()..addOval(
              Rect.fromCenter(
                center: const Offset(-43, -45),
                width: 12,
                height: 6.8,
              ),
            ),
            14,
            -43,
            -45,
          ),
          fill: Color(0xFF8A5A3C),
        ),
        ArtShape(
          path: rotatedPath(
            Path()..addOval(
              Rect.fromCenter(
                center: const Offset(-17, -45),
                width: 12,
                height: 6.8,
              ),
            ),
            -14,
            -17,
            -45,
          ),
          fill: Color(0xFF8A5A3C),
        ),
        ArtShape(
          path: Path()
            ..addRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(-40, -52, 20, 28),
                const Radius.circular(9),
              ),
            ),
          fill: Color(0xFFFBF6EC),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-40, -42)
            ..quadraticBezierTo(-40, -52, -31, -52)
            ..lineTo(-31, -38)
            ..quadraticBezierTo(-38, -36, -40, -42)
            ..close(),
          fill: Color(0xFF8A5A3C),
        ),
        ArtShape(
          path: Path()
            ..addRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(-42, -35, 24, 14),
                const Radius.circular(7),
              ),
            ),
          fill: Color(0xFFF3B9AE),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(-35, -28), radius: 1.6),
            ),
          fill: Color(0xFFA8665B),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(-25, -28), radius: 1.6),
            ),
          fill: Color(0xFFA8665B),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(-35, -41), radius: 2),
            ),
          fill: Color(0xFFFBF6EC),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(-35, -41), radius: 1.5),
            ),
          fill: Color(0xFF1C2621),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(-25, -41), radius: 1.8),
            ),
          fill: Color(0xFF1C2621),
        ),
      ],
    ),
  ),
  FarmArt.henLeg: FarmDrawing(
    const Rect.fromLTWH(-3, -2, 6, 10),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..moveTo(0, 0)
            ..lineTo(0, 6),
          fill: Color(0xFF000000),
          stroke: Color(0xFFDE9A3C),
          strokeWidth: 2,
          roundCap: true,
        ),
      ],
    ),
  ),
  FarmArt.henWhite: FarmDrawing(
    const Rect.fromLTWH(-22, -40, 42, 38),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..moveTo(-13, -24)
            ..quadraticBezierTo(-13, -5, 2, -5)
            ..quadraticBezierTo(15, -6, 16, -24)
            ..quadraticBezierTo(9, -16, 0, -18)
            ..quadraticBezierTo(-3, -30, -9, -30)
            ..quadraticBezierTo(-14, -30, -13, -24)
            ..close(),
          fill: Color(0xFFFBF6EC),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-1, -15)
            ..quadraticBezierTo(9, -17, 10, -11)
            ..quadraticBezierTo(4, -7, -1, -15)
            ..close(),
          fill: Color(0x16000000),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-13, -30)
            ..quadraticBezierTo(-13, -35, -10, -33)
            ..quadraticBezierTo(-9, -38, -6, -34)
            ..quadraticBezierTo(-3, -36, -4, -31),
          fill: Color(0xFFCF4B3C),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-13, -25)
            ..lineTo(-19, -22)
            ..lineTo(-13, -21)
            ..close(),
          fill: Color(0xFFDE9A3C),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(-9.5, -25), radius: 1.5),
            ),
          fill: Color(0xFF1C2621),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-13, -20)
            ..quadraticBezierTo(-15, -15, -12, -15)
            ..quadraticBezierTo(-10, -16, -11, -20),
          fill: Color(0xFFCF4B3C),
        ),
      ],
    ),
  ),
  FarmArt.henBrown: FarmDrawing(
    const Rect.fromLTWH(-22, -40, 42, 38),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..moveTo(-13, -24)
            ..quadraticBezierTo(-13, -5, 2, -5)
            ..quadraticBezierTo(15, -6, 16, -24)
            ..quadraticBezierTo(9, -16, 0, -18)
            ..quadraticBezierTo(-3, -30, -9, -30)
            ..quadraticBezierTo(-14, -30, -13, -24)
            ..close(),
          fill: Color(0xFFD9905A),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-1, -15)
            ..quadraticBezierTo(9, -17, 10, -11)
            ..quadraticBezierTo(4, -7, -1, -15)
            ..close(),
          fill: Color(0x16000000),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-13, -30)
            ..quadraticBezierTo(-13, -35, -10, -33)
            ..quadraticBezierTo(-9, -38, -6, -34)
            ..quadraticBezierTo(-3, -36, -4, -31),
          fill: Color(0xFFCF4B3C),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-13, -25)
            ..lineTo(-19, -22)
            ..lineTo(-13, -21)
            ..close(),
          fill: Color(0xFFDE9A3C),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(-9.5, -25), radius: 1.5),
            ),
          fill: Color(0xFF1C2621),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-13, -20)
            ..quadraticBezierTo(-15, -15, -12, -15)
            ..quadraticBezierTo(-10, -16, -11, -20),
          fill: Color(0xFFCF4B3C),
        ),
      ],
    ),
  ),
  FarmArt.barn: FarmDrawing(
    const Rect.fromLTWH(-60, -118, 118, 138),
    ArtGroup(
      children: [
        ArtGroup(
          dx: 0,
          dy: 0,
          scale: 1,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(-46, -8)
                ..lineTo(0, 15)
                ..lineTo(0, -32)
                ..lineTo(-46, -55)
                ..close(),
              fill: Color(0xFFB9583F),
            ),
            ArtShape(
              path: Path()
                ..moveTo(46, -8)
                ..lineTo(0, 15)
                ..lineTo(0, -32)
                ..lineTo(46, -55)
                ..close(),
              fill: Color(0xFFCF6E50),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -32)
                ..lineTo(46, -55)
                ..lineTo(23, -88)
                ..close(),
              fill: Color(0xFFCF6E50),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -32)
                ..lineTo(23, -88)
                ..lineTo(-24, -111)
                ..lineTo(-46, -55)
                ..close(),
              fill: Color(0xFF7A4632),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-50, -53)
                ..lineTo(-24, -111)
                ..lineTo(-27, -114)
                ..lineTo(-55, -55)
                ..close()
                ..moveTo(0, -28)
                ..lineTo(23, -84)
                ..lineTo(50, -53)
                ..lineTo(52, -58)
                ..lineTo(23, -92)
                ..lineTo(-3, -30)
                ..close(),
              fill: Color(0xFFF4E7D3),
            ),
            ArtShape(
              path: Path()
                ..moveTo(12, 9)
                ..lineTo(12, -22)
                ..lineTo(34, -33)
                ..lineTo(34, -2)
                ..close(),
              fill: Color(0xFFF4E7D3),
            ),
            ArtShape(
              path: Path()
                ..moveTo(15, 5)
                ..lineTo(15, -19)
                ..lineTo(31, -27)
                ..lineTo(31, -3)
                ..close(),
              fill: Color(0xFF8F4633),
            ),
            ArtShape(
              path: Path()
                ..moveTo(15, 5)
                ..lineTo(31, -27)
                ..moveTo(15, -19)
                ..lineTo(31, -3),
              fill: Color(0xFF000000),
              stroke: Color(0xFFF4E7D3),
              strokeWidth: 2,
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(23, -58), radius: 6),
                ),
              fill: Color(0xFFF4E7D3),
            ),
          ],
        ),
      ],
    ),
  ),
  FarmArt.house: FarmDrawing(
    const Rect.fromLTWH(-62, -130, 124, 152),
    ArtGroup(
      children: [
        ArtGroup(
          dx: 0,
          dy: 0,
          scale: 1,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(-50, -10)
                ..lineTo(0, 15)
                ..lineTo(0, -30)
                ..lineTo(-50, -55)
                ..close(),
              fill: Color(0xFFE9D3AC),
            ),
            ArtShape(
              path: Path()
                ..moveTo(50, -10)
                ..lineTo(0, 15)
                ..lineTo(0, -30)
                ..lineTo(50, -55)
                ..close(),
              fill: Color(0xFFF8EBCF),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -30)
                ..lineTo(50, -55)
                ..lineTo(25, -92)
                ..close(),
              fill: Color(0xFFF8EBCF),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-57, -52)
                ..lineTo(-27, -112)
                ..lineTo(30, -90)
                ..lineTo(2, -24)
                ..close(),
              fill: Color(0xFF3F7A5C),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-50, -66)
                ..lineTo(6, -38)
                ..moveTo(-43, -80)
                ..lineTo(13, -52)
                ..moveTo(-36, -94)
                ..lineTo(20, -66),
              fill: Color(0xFF000000),
              stroke: Color(0xFF35694E),
              strokeWidth: 2.4,
            ),
            ArtShape(
              path: Path()
                ..moveTo(2, -24)
                ..lineTo(30, -90)
                ..lineTo(57, -56)
                ..lineTo(52, -51)
                ..lineTo(29, -80)
                ..lineTo(7, -23)
                ..close(),
              fill: Color(0xFFFFFFFF),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-22, -98)
                ..lineTo(-22, -126)
                ..lineTo(-10, -121)
                ..lineTo(-10, -93)
                ..close(),
              fill: Color(0xFFB9583F),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-10, -93)
                ..lineTo(-10, -121)
                ..lineTo(-2, -125)
                ..lineTo(-2, -97)
                ..close(),
              fill: Color(0xFFCF6E50),
            ),
            ArtShape(
              path: Path()
                ..moveTo(12, 9)
                ..lineTo(12, -20)
                ..lineTo(30, -29)
                ..lineTo(30, 0)
                ..close(),
              fill: Color(0xFF9C5A38),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(26, -13), radius: 1.8),
                ),
              fill: Color(0xFFF0BE48),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-40, -18)
                ..lineTo(-40, -38)
                ..lineTo(-24, -30)
                ..lineTo(-24, -10)
                ..close()
                ..moveTo(-18, -7)
                ..lineTo(-18, -27)
                ..lineTo(-7, -21.5)
                ..lineTo(-7, -1.5)
                ..close(),
              fill: Color(0xFF9CCBD6),
              stroke: Color(0xFFFFFFFF),
              strokeWidth: 3,
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(25, -57), radius: 7),
                ),
              fill: Color(0xFF9CCBD6),
              stroke: Color(0xFFFFFFFF),
              strokeWidth: 3,
            ),
            ArtShape(
              path: Path()
                ..moveTo(8, 13)
                ..lineTo(32, 1)
                ..lineTo(40, 5)
                ..lineTo(16, 18)
                ..close(),
              fill: Color(0xFFD8BE91),
            ),
          ],
        ),
      ],
    ),
  ),
  FarmArt.silo: FarmDrawing(
    const Rect.fromLTWH(-22, -102, 44, 112),
    ArtGroup(
      children: [
        ArtGroup(
          dx: 0,
          dy: 0,
          scale: 1,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(-16, -78)
                ..lineTo(-16, -2)
                ..arcToPoint(
                  const Offset(16, -2),
                  radius: const Radius.elliptical(16, 7),
                  rotation: 0,
                  largeArc: false,
                  clockwise: false,
                )
                ..lineTo(16, -78)
                ..close(),
              fill: Color(0xFFDCE4E0),
            ),
            ArtShape(
              path: Path()
                ..moveTo(4, -78)
                ..lineTo(4, 5)
                ..arcToPoint(
                  const Offset(16, -2),
                  radius: const Radius.elliptical(16, 7),
                  rotation: 0,
                  largeArc: false,
                  clockwise: false,
                )
                ..lineTo(16, -78)
                ..close(),
              fill: Color(0xFFBFCBC5),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-16, -55)
                ..arcToPoint(
                  const Offset(16, -55),
                  radius: const Radius.elliptical(16, 7),
                  rotation: 0,
                  largeArc: false,
                  clockwise: false,
                )
                ..moveTo(-16, -30)
                ..arcToPoint(
                  const Offset(16, -30),
                  radius: const Radius.elliptical(16, 7),
                  rotation: 0,
                  largeArc: false,
                  clockwise: false,
                ),
              stroke: Color(0xFFA9B8B0),
              strokeWidth: 2,
            ),
            ArtShape(
              path: Path()
                ..moveTo(-18, -76)
                ..quadraticBezierTo(0, -112, 18, -76)
                ..arcToPoint(
                  const Offset(-18, -76),
                  radius: const Radius.elliptical(18, 8),
                  rotation: 0,
                  largeArc: false,
                  clockwise: true,
                )
                ..close(),
              fill: Color(0xFFCF6E50),
            ),
          ],
        ),
      ],
    ),
  ),
  FarmArt.coop: FarmDrawing(
    const Rect.fromLTWH(-38, -76, 76, 98),
    ArtGroup(
      children: [
        ArtGroup(
          dx: 0,
          dy: 0,
          scale: 1,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(-24, -4)
                ..lineTo(-24, 6)
                ..moveTo(24, -4)
                ..lineTo(24, 6)
                ..moveTo(0, 7)
                ..lineTo(0, 17),
              fill: Color(0xFF000000),
              stroke: Color(0xFF7A5233),
              strokeWidth: 5,
            ),
            ArtShape(
              path: Path()
                ..moveTo(-28, -6)
                ..lineTo(0, 8)
                ..lineTo(0, -22)
                ..lineTo(-28, -36)
                ..close(),
              fill: Color(0xFFC98F4E),
            ),
            ArtShape(
              path: Path()
                ..moveTo(28, -6)
                ..lineTo(0, 8)
                ..lineTo(0, -22)
                ..lineTo(28, -36)
                ..close(),
              fill: Color(0xFFDDA964),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -22)
                ..lineTo(28, -36)
                ..lineTo(14, -56)
                ..close(),
              fill: Color(0xFFDDA964),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-34, -36)
                ..lineTo(-16, -72)
                ..lineTo(16, -58)
                ..lineTo(-2, -20)
                ..close(),
              fill: Color(0xFF4F7F64),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-2, -20)
                ..lineTo(16, -58)
                ..lineTo(33, -36)
                ..lineTo(30, -33)
                ..lineTo(15, -52)
                ..lineTo(2, -19)
                ..close(),
              fill: Color(0xFFF4E7D3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(14, -15),
                    width: 14,
                    height: 20,
                  ),
                ),
              fill: Color(0xFF6B4427),
            ),
            ArtShape(
              path: Path()
                ..moveTo(14, -5)
                ..lineTo(30, 12),
              fill: Color(0xFF000000),
              stroke: Color(0xFF7A5233),
              strokeWidth: 6,
            ),
          ],
        ),
      ],
    ),
  ),
  FarmArt.bale: FarmDrawing(
    const Rect.fromLTWH(-20, -30, 40, 38),
    ArtGroup(
      children: [
        ArtGroup(
          dx: 0,
          dy: 0,
          scale: 1,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(-16, -4)
                ..lineTo(0, 4)
                ..lineTo(0, -10)
                ..lineTo(-16, -18)
                ..close(),
              fill: Color(0xFFCF9B40),
            ),
            ArtShape(
              path: Path()
                ..moveTo(16, -4)
                ..lineTo(0, 4)
                ..lineTo(0, -10)
                ..lineTo(16, -18)
                ..close(),
              fill: Color(0xFFE3B354),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -26)
                ..lineTo(16, -18)
                ..lineTo(0, -10)
                ..lineTo(-16, -18)
                ..close(),
              fill: Color(0xFFF0CB74),
            ),
            ArtShape(
              path: Path()
                ..moveTo(-10, -1)
                ..lineTo(-10, -15)
                ..lineTo(6, -23)
                ..moveTo(10, -1)
                ..lineTo(10, -15)
                ..lineTo(-6, -23),
              stroke: Color(0xFFB4802F),
              strokeWidth: 1.6,
            ),
          ],
        ),
      ],
    ),
  ),
  FarmArt.board: FarmDrawing(
    const Rect.fromLTWH(-32, -56, 64, 60),
    ArtGroup(
      children: [
        ArtGroup(
          dx: 0,
          dy: 0,
          scale: 1,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(-18, 0)
                ..lineTo(-18, -34)
                ..moveTo(18, 0)
                ..lineTo(18, -34),
              fill: Color(0xFF000000),
              stroke: Color(0xFF7A5233),
              strokeWidth: 5,
              roundCap: true,
            ),
            ArtShape(
              path: Path()
                ..addRRect(
                  RRect.fromRectAndRadius(
                    Rect.fromLTWH(-26, -50, 52, 32),
                    const Radius.circular(4),
                  ),
                ),
              fill: Color(0xFFA9754A),
              stroke: Color(0xFF7A5233),
              strokeWidth: 3,
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addRect(Rect.fromLTWH(-20, -45, 12, 14)),
                -4,
                -14,
                -38,
              ),
              fill: Color(0xFFFFF7E4),
            ),
            ArtShape(
              path: Path()..addRect(Rect.fromLTWH(-5, -44, 12, 16)),
              fill: Color(0xFFFFE9B8),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addRect(Rect.fromLTWH(10, -45, 11, 13)),
                5,
                15,
                -38,
              ),
              fill: Color(0xFFFFF7E4),
            ),
          ],
        ),
      ],
    ),
  ),
  FarmArt.wheatSprout: FarmDrawing(
    const Rect.fromLTWH(-10, -16, 20, 20),
    ArtGroup(
      children: [
        ArtGroup(
          dx: 0,
          dy: 0,
          scale: 1,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(0, 0)
                ..lineTo(0, -9)
                ..moveTo(0, -4)
                ..quadraticBezierTo(-6, -6, -7, -11)
                ..moveTo(0, -5)
                ..quadraticBezierTo(6, -7, 7, -12),
              stroke: Color(0xFF5E9A5B),
              strokeWidth: 2.4,
              roundCap: true,
            ),
          ],
        ),
      ],
    ),
  ),
  FarmArt.wheatGreen: FarmDrawing(
    const Rect.fromLTWH(-16, -48, 32, 52),
    ArtGroup(
      children: [
        ArtGroup(
          dx: 0,
          dy: 0,
          scale: 1,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(-2, 0)
                ..quadraticBezierTo(-3, -14, -10, -23.4),
              stroke: Color(0xFF6FA55E),
              strokeWidth: 2,
              roundCap: true,
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-12.4, -17.4),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -12.4,
                -17.4,
              ),
              fill: Color(0xFF7FAE63),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-7.6, -17.4),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                -7.6,
                -17.4,
              ),
              fill: Color(0xFF9CC277),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-12.4, -21.4),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -12.4,
                -21.4,
              ),
              fill: Color(0xFF7FAE63),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-7.6, -21.4),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                -7.6,
                -21.4,
              ),
              fill: Color(0xFF9CC277),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-12.4, -25.4),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -12.4,
                -25.4,
              ),
              fill: Color(0xFF7FAE63),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-7.6, -25.4),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                -7.6,
                -25.4,
              ),
              fill: Color(0xFF9CC277),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-12.4, -29.4),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -12.4,
                -29.4,
              ),
              fill: Color(0xFF7FAE63),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-7.6, -29.4),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                -7.6,
                -29.4,
              ),
              fill: Color(0xFF9CC277),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(-10, -33.4),
                    width: 4,
                    height: 7.2,
                  ),
                ),
              fill: Color(0xFF9CC277),
            ),
            ArtShape(
              path: Path()
                ..moveTo(2, 0)
                ..quadraticBezierTo(3, -15, 10, -25),
              stroke: Color(0xFF6FA55E),
              strokeWidth: 2,
              roundCap: true,
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(7.6, -19),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                7.6,
                -19,
              ),
              fill: Color(0xFF7FAE63),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(12.4, -19),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                12.4,
                -19,
              ),
              fill: Color(0xFF9CC277),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(7.6, -23),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                7.6,
                -23,
              ),
              fill: Color(0xFF7FAE63),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(12.4, -23),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                12.4,
                -23,
              ),
              fill: Color(0xFF9CC277),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(7.6, -27),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                7.6,
                -27,
              ),
              fill: Color(0xFF7FAE63),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(12.4, -27),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                12.4,
                -27,
              ),
              fill: Color(0xFF9CC277),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(7.6, -31),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                7.6,
                -31,
              ),
              fill: Color(0xFF7FAE63),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(12.4, -31),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                12.4,
                -31,
              ),
              fill: Color(0xFF9CC277),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(10, -35),
                    width: 4,
                    height: 7.2,
                  ),
                ),
              fill: Color(0xFF9CC277),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, 0)
                ..quadraticBezierTo(0, -17.8, 0, -29.6),
              stroke: Color(0xFF6FA55E),
              strokeWidth: 2,
              roundCap: true,
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-2.4, -23.6),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -2.4,
                -23.6,
              ),
              fill: Color(0xFF7FAE63),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(2.4, -23.6),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                2.4,
                -23.6,
              ),
              fill: Color(0xFF9CC277),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-2.4, -27.6),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -2.4,
                -27.6,
              ),
              fill: Color(0xFF7FAE63),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(2.4, -27.6),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                2.4,
                -27.6,
              ),
              fill: Color(0xFF9CC277),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-2.4, -31.6),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -2.4,
                -31.6,
              ),
              fill: Color(0xFF7FAE63),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(2.4, -31.6),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                2.4,
                -31.6,
              ),
              fill: Color(0xFF9CC277),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-2.4, -35.6),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -2.4,
                -35.6,
              ),
              fill: Color(0xFF7FAE63),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(2.4, -35.6),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                2.4,
                -35.6,
              ),
              fill: Color(0xFF9CC277),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(0, -39.6),
                    width: 4,
                    height: 7.2,
                  ),
                ),
              fill: Color(0xFF9CC277),
            ),
          ],
        ),
      ],
    ),
  ),
  FarmArt.wheatRipe: FarmDrawing(
    const Rect.fromLTWH(-16, -58, 32, 62),
    ArtGroup(
      children: [
        ArtGroup(
          dx: 0,
          dy: 0,
          scale: 1,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(-2, 0)
                ..quadraticBezierTo(-3, -18, -10, -30),
              stroke: Color(0xFFC99A3A),
              strokeWidth: 2,
              roundCap: true,
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-12.4, -24),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -12.4,
                -24,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-7.6, -24),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                -7.6,
                -24,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-12.4, -28),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -12.4,
                -28,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-7.6, -28),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                -7.6,
                -28,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-12.4, -32),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -12.4,
                -32,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-7.6, -32),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                -7.6,
                -32,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-12.4, -36),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -12.4,
                -36,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-7.6, -36),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                -7.6,
                -36,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(-10, -40),
                    width: 4,
                    height: 7.2,
                  ),
                ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: Path()
                ..moveTo(2, 0)
                ..quadraticBezierTo(3, -19.2, 10, -32),
              stroke: Color(0xFFC99A3A),
              strokeWidth: 2,
              roundCap: true,
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(7.6, -26),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                7.6,
                -26,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(12.4, -26),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                12.4,
                -26,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(7.6, -30),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                7.6,
                -30,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(12.4, -30),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                12.4,
                -30,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(7.6, -34),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                7.6,
                -34,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(12.4, -34),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                12.4,
                -34,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(7.6, -38),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                7.6,
                -38,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(12.4, -38),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                12.4,
                -38,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(10, -42),
                    width: 4,
                    height: 7.2,
                  ),
                ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, 0)
                ..quadraticBezierTo(0, -22.8, 0, -38),
              stroke: Color(0xFFC99A3A),
              strokeWidth: 2,
              roundCap: true,
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-2.4, -32),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -2.4,
                -32,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(2.4, -32),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                2.4,
                -32,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-2.4, -36),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -2.4,
                -36,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(2.4, -36),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                2.4,
                -36,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-2.4, -40),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -2.4,
                -40,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(2.4, -40),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                2.4,
                -40,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-2.4, -44),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -2.4,
                -44,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(2.4, -44),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                2.4,
                -44,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(0, -48),
                    width: 4,
                    height: 7.2,
                  ),
                ),
              fill: Color(0xFFE9BC55),
            ),
          ],
        ),
      ],
    ),
  ),
  FarmArt.sunflower: FarmDrawing(
    const Rect.fromLTWH(-18, -56, 36, 60),
    ArtGroup(
      children: [
        ArtGroup(
          dx: 0,
          dy: 0,
          scale: 1,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(0, 0)
                ..lineTo(0, -32),
              fill: Color(0xFF000000),
              stroke: Color(0xFF4F8A50),
              strokeWidth: 3,
              roundCap: true,
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, -10)
                ..quadraticBezierTo(-12, -11, -13, -20)
                ..quadraticBezierTo(-3, -20, 0, -10)
                ..moveTo(0, -14)
                ..quadraticBezierTo(11, -14, 13, -23)
                ..quadraticBezierTo(3, -23, 0, -14),
              fill: Color(0xFF62A05E),
            ),
            ArtGroup(
              dx: 0,
              dy: -38,
              children: [
                ArtShape(
                  path: rotatedPath(
                    Path()..addOval(
                      Rect.fromCenter(
                        center: const Offset(0, -8.5),
                        width: 6.2,
                        height: 11.2,
                      ),
                    ),
                    0,
                    0,
                    0,
                  ),
                  fill: Color(0xFFE3A631),
                ),
                ArtShape(
                  path: rotatedPath(
                    Path()..addOval(
                      Rect.fromCenter(
                        center: const Offset(0, -8.5),
                        width: 6.2,
                        height: 11.2,
                      ),
                    ),
                    30,
                    0,
                    0,
                  ),
                  fill: Color(0xFFF0BE48),
                ),
                ArtShape(
                  path: rotatedPath(
                    Path()..addOval(
                      Rect.fromCenter(
                        center: const Offset(0, -8.5),
                        width: 6.2,
                        height: 11.2,
                      ),
                    ),
                    60,
                    0,
                    0,
                  ),
                  fill: Color(0xFFE3A631),
                ),
                ArtShape(
                  path: rotatedPath(
                    Path()..addOval(
                      Rect.fromCenter(
                        center: const Offset(0, -8.5),
                        width: 6.2,
                        height: 11.2,
                      ),
                    ),
                    90,
                    0,
                    0,
                  ),
                  fill: Color(0xFFF0BE48),
                ),
                ArtShape(
                  path: rotatedPath(
                    Path()..addOval(
                      Rect.fromCenter(
                        center: const Offset(0, -8.5),
                        width: 6.2,
                        height: 11.2,
                      ),
                    ),
                    120,
                    0,
                    0,
                  ),
                  fill: Color(0xFFE3A631),
                ),
                ArtShape(
                  path: rotatedPath(
                    Path()..addOval(
                      Rect.fromCenter(
                        center: const Offset(0, -8.5),
                        width: 6.2,
                        height: 11.2,
                      ),
                    ),
                    150,
                    0,
                    0,
                  ),
                  fill: Color(0xFFF0BE48),
                ),
                ArtShape(
                  path: rotatedPath(
                    Path()..addOval(
                      Rect.fromCenter(
                        center: const Offset(0, -8.5),
                        width: 6.2,
                        height: 11.2,
                      ),
                    ),
                    180,
                    0,
                    0,
                  ),
                  fill: Color(0xFFE3A631),
                ),
                ArtShape(
                  path: rotatedPath(
                    Path()..addOval(
                      Rect.fromCenter(
                        center: const Offset(0, -8.5),
                        width: 6.2,
                        height: 11.2,
                      ),
                    ),
                    210,
                    0,
                    0,
                  ),
                  fill: Color(0xFFF0BE48),
                ),
                ArtShape(
                  path: rotatedPath(
                    Path()..addOval(
                      Rect.fromCenter(
                        center: const Offset(0, -8.5),
                        width: 6.2,
                        height: 11.2,
                      ),
                    ),
                    240,
                    0,
                    0,
                  ),
                  fill: Color(0xFFE3A631),
                ),
                ArtShape(
                  path: rotatedPath(
                    Path()..addOval(
                      Rect.fromCenter(
                        center: const Offset(0, -8.5),
                        width: 6.2,
                        height: 11.2,
                      ),
                    ),
                    270,
                    0,
                    0,
                  ),
                  fill: Color(0xFFF0BE48),
                ),
                ArtShape(
                  path: rotatedPath(
                    Path()..addOval(
                      Rect.fromCenter(
                        center: const Offset(0, -8.5),
                        width: 6.2,
                        height: 11.2,
                      ),
                    ),
                    300,
                    0,
                    0,
                  ),
                  fill: Color(0xFFE3A631),
                ),
                ArtShape(
                  path: rotatedPath(
                    Path()..addOval(
                      Rect.fromCenter(
                        center: const Offset(0, -8.5),
                        width: 6.2,
                        height: 11.2,
                      ),
                    ),
                    330,
                    0,
                    0,
                  ),
                  fill: Color(0xFFF0BE48),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(0, 0), radius: 6),
                    ),
                  fill: Color(0xFF6B4427),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(0, 0), radius: 3.4),
                    ),
                  fill: Color(0xFF845936),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ),
  FarmArt.vine: FarmDrawing(
    const Rect.fromLTWH(-20, -46, 40, 50),
    ArtGroup(
      children: [
        ArtGroup(
          dx: 0,
          dy: 0,
          scale: 1,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(0, 0)
                ..lineTo(0, -32),
              fill: Color(0xFF000000),
              stroke: Color(0xFF8A6240),
              strokeWidth: 3.4,
              roundCap: true,
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-7, -25), radius: 9),
                ),
              fill: Color(0xFF4F8F55),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(7, -28), radius: 10),
                ),
              fill: Color(0xFF62A262),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, -33), radius: 8),
                ),
              fill: Color(0xFF74B270),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-6, -15), radius: 3),
                ),
              fill: Color(0xFF7C5AA0),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-1, -15), radius: 3),
                ),
              fill: Color(0xFF8F6CB3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(-3.5, -10.5), radius: 3),
                ),
              fill: Color(0xFF6B4A8E),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(6, -19), radius: 3),
                ),
              fill: Color(0xFF8F6CB3),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(10.5, -19), radius: 3),
                ),
              fill: Color(0xFF7C5AA0),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(8, -14.5), radius: 3),
                ),
              fill: Color(0xFF6B4A8E),
            ),
          ],
        ),
      ],
    ),
  ),
  FarmArt.iconMilk: FarmDrawing(
    const Rect.fromLTWH(-20, -20, 40, 40),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..moveTo(-4, -12)
            ..lineTo(4, -12)
            ..lineTo(4, -7)
            ..quadraticBezierTo(9, -3, 9, 2)
            ..lineTo(9, 11)
            ..quadraticBezierTo(9, 13, 7, 13)
            ..lineTo(-7, 13)
            ..quadraticBezierTo(-9, 13, -9, 11)
            ..lineTo(-9, 2)
            ..quadraticBezierTo(-9, -3, -4, -7)
            ..close(),
          fill: Color(0xFFFFFFFF),
          stroke: Color(0xFFAFC4D2),
          strokeWidth: 1.6,
        ),
        ArtShape(
          path: Path()
            ..addRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(-5, -15, 10, 5),
                const Radius.circular(2),
              ),
            ),
          fill: Color(0xFF5C93B8),
        ),
        ArtShape(
          path: Path()..addRect(Rect.fromLTWH(-9, 1, 18, 6)),
          fill: Color(0xFFCFE2EE),
        ),
      ],
    ),
  ),
  FarmArt.iconEgg: FarmDrawing(
    const Rect.fromLTWH(-20, -20, 40, 40),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(-4, 2),
                width: 14,
                height: 18,
              ),
            ),
          fill: Color(0xFFEFD3AE),
          stroke: Color(0xFFD2AC7C),
          strokeWidth: 1,
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(5, 4),
                width: 14,
                height: 18,
              ),
            ),
          fill: Color(0xFFFBF1E0),
          stroke: Color(0xFFD2AC7C),
          strokeWidth: 1,
        ),
      ],
    ),
  ),
  FarmArt.iconWheat: FarmDrawing(
    const Rect.fromLTWH(-20, -22, 40, 42),
    ArtGroup(
      children: [
        ArtGroup(
          dx: 0,
          dy: 13,
          scale: 0.6,
          children: [
            ArtShape(
              path: Path()
                ..moveTo(-2, 0)
                ..quadraticBezierTo(-3, -18, -10, -30),
              stroke: Color(0xFFC99A3A),
              strokeWidth: 2,
              roundCap: true,
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-12.4, -24),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -12.4,
                -24,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-7.6, -24),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                -7.6,
                -24,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-12.4, -28),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -12.4,
                -28,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-7.6, -28),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                -7.6,
                -28,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-12.4, -32),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -12.4,
                -32,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-7.6, -32),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                -7.6,
                -32,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-12.4, -36),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -12.4,
                -36,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-7.6, -36),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                -7.6,
                -36,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(-10, -40),
                    width: 4,
                    height: 7.2,
                  ),
                ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: Path()
                ..moveTo(2, 0)
                ..quadraticBezierTo(3, -19.2, 10, -32),
              stroke: Color(0xFFC99A3A),
              strokeWidth: 2,
              roundCap: true,
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(7.6, -26),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                7.6,
                -26,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(12.4, -26),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                12.4,
                -26,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(7.6, -30),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                7.6,
                -30,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(12.4, -30),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                12.4,
                -30,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(7.6, -34),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                7.6,
                -34,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(12.4, -34),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                12.4,
                -34,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(7.6, -38),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                7.6,
                -38,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(12.4, -38),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                12.4,
                -38,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(10, -42),
                    width: 4,
                    height: 7.2,
                  ),
                ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: Path()
                ..moveTo(0, 0)
                ..quadraticBezierTo(0, -22.8, 0, -38),
              stroke: Color(0xFFC99A3A),
              strokeWidth: 2,
              roundCap: true,
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-2.4, -32),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -2.4,
                -32,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(2.4, -32),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                2.4,
                -32,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-2.4, -36),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -2.4,
                -36,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(2.4, -36),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                2.4,
                -36,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-2.4, -40),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -2.4,
                -40,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(2.4, -40),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                2.4,
                -40,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(-2.4, -44),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                -24,
                -2.4,
                -44,
              ),
              fill: Color(0xFFCB9334),
            ),
            ArtShape(
              path: rotatedPath(
                Path()..addOval(
                  Rect.fromCenter(
                    center: const Offset(2.4, -44),
                    width: 4,
                    height: 6.8,
                  ),
                ),
                24,
                2.4,
                -44,
              ),
              fill: Color(0xFFE9BC55),
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCenter(
                    center: const Offset(0, -48),
                    width: 4,
                    height: 7.2,
                  ),
                ),
              fill: Color(0xFFE9BC55),
            ),
          ],
        ),
      ],
    ),
  ),
  FarmArt.iconSunflower: FarmDrawing(
    const Rect.fromLTWH(-20, -20, 40, 40),
    ArtGroup(
      children: [
        ArtGroup(
          dx: 0,
          dy: 0,
          scale: 0.95,
          children: [
            ArtGroup(
              dx: 0,
              dy: 38,
              scale: 1,
              children: [
                ArtShape(
                  path: Path()
                    ..moveTo(0, 0)
                    ..lineTo(0, -32),
                  fill: Color(0xFF000000),
                  stroke: Color(0xFF4F8A50),
                  strokeWidth: 3,
                  roundCap: true,
                ),
                ArtShape(
                  path: Path()
                    ..moveTo(0, -10)
                    ..quadraticBezierTo(-12, -11, -13, -20)
                    ..quadraticBezierTo(-3, -20, 0, -10)
                    ..moveTo(0, -14)
                    ..quadraticBezierTo(11, -14, 13, -23)
                    ..quadraticBezierTo(3, -23, 0, -14),
                  fill: Color(0xFF62A05E),
                ),
                ArtGroup(
                  dx: 0,
                  dy: -38,
                  children: [
                    ArtShape(
                      path: rotatedPath(
                        Path()..addOval(
                          Rect.fromCenter(
                            center: const Offset(0, -8.5),
                            width: 6.2,
                            height: 11.2,
                          ),
                        ),
                        0,
                        0,
                        0,
                      ),
                      fill: Color(0xFFE3A631),
                    ),
                    ArtShape(
                      path: rotatedPath(
                        Path()..addOval(
                          Rect.fromCenter(
                            center: const Offset(0, -8.5),
                            width: 6.2,
                            height: 11.2,
                          ),
                        ),
                        30,
                        0,
                        0,
                      ),
                      fill: Color(0xFFF0BE48),
                    ),
                    ArtShape(
                      path: rotatedPath(
                        Path()..addOval(
                          Rect.fromCenter(
                            center: const Offset(0, -8.5),
                            width: 6.2,
                            height: 11.2,
                          ),
                        ),
                        60,
                        0,
                        0,
                      ),
                      fill: Color(0xFFE3A631),
                    ),
                    ArtShape(
                      path: rotatedPath(
                        Path()..addOval(
                          Rect.fromCenter(
                            center: const Offset(0, -8.5),
                            width: 6.2,
                            height: 11.2,
                          ),
                        ),
                        90,
                        0,
                        0,
                      ),
                      fill: Color(0xFFF0BE48),
                    ),
                    ArtShape(
                      path: rotatedPath(
                        Path()..addOval(
                          Rect.fromCenter(
                            center: const Offset(0, -8.5),
                            width: 6.2,
                            height: 11.2,
                          ),
                        ),
                        120,
                        0,
                        0,
                      ),
                      fill: Color(0xFFE3A631),
                    ),
                    ArtShape(
                      path: rotatedPath(
                        Path()..addOval(
                          Rect.fromCenter(
                            center: const Offset(0, -8.5),
                            width: 6.2,
                            height: 11.2,
                          ),
                        ),
                        150,
                        0,
                        0,
                      ),
                      fill: Color(0xFFF0BE48),
                    ),
                    ArtShape(
                      path: rotatedPath(
                        Path()..addOval(
                          Rect.fromCenter(
                            center: const Offset(0, -8.5),
                            width: 6.2,
                            height: 11.2,
                          ),
                        ),
                        180,
                        0,
                        0,
                      ),
                      fill: Color(0xFFE3A631),
                    ),
                    ArtShape(
                      path: rotatedPath(
                        Path()..addOval(
                          Rect.fromCenter(
                            center: const Offset(0, -8.5),
                            width: 6.2,
                            height: 11.2,
                          ),
                        ),
                        210,
                        0,
                        0,
                      ),
                      fill: Color(0xFFF0BE48),
                    ),
                    ArtShape(
                      path: rotatedPath(
                        Path()..addOval(
                          Rect.fromCenter(
                            center: const Offset(0, -8.5),
                            width: 6.2,
                            height: 11.2,
                          ),
                        ),
                        240,
                        0,
                        0,
                      ),
                      fill: Color(0xFFE3A631),
                    ),
                    ArtShape(
                      path: rotatedPath(
                        Path()..addOval(
                          Rect.fromCenter(
                            center: const Offset(0, -8.5),
                            width: 6.2,
                            height: 11.2,
                          ),
                        ),
                        270,
                        0,
                        0,
                      ),
                      fill: Color(0xFFF0BE48),
                    ),
                    ArtShape(
                      path: rotatedPath(
                        Path()..addOval(
                          Rect.fromCenter(
                            center: const Offset(0, -8.5),
                            width: 6.2,
                            height: 11.2,
                          ),
                        ),
                        300,
                        0,
                        0,
                      ),
                      fill: Color(0xFFE3A631),
                    ),
                    ArtShape(
                      path: rotatedPath(
                        Path()..addOval(
                          Rect.fromCenter(
                            center: const Offset(0, -8.5),
                            width: 6.2,
                            height: 11.2,
                          ),
                        ),
                        330,
                        0,
                        0,
                      ),
                      fill: Color(0xFFF0BE48),
                    ),
                    ArtShape(
                      path: Path()
                        ..addOval(
                          Rect.fromCircle(
                            center: const Offset(0, 0),
                            radius: 6,
                          ),
                        ),
                      fill: Color(0xFF6B4427),
                    ),
                    ArtShape(
                      path: Path()
                        ..addOval(
                          Rect.fromCircle(
                            center: const Offset(0, 0),
                            radius: 3.4,
                          ),
                        ),
                      fill: Color(0xFF845936),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ),
  FarmArt.iconGrapes: FarmDrawing(
    const Rect.fromLTWH(-20, -20, 40, 40),
    ArtGroup(
      children: [
        ArtGroup(
          dx: 0,
          dy: 16,
          scale: 0.8,
          children: [
            ArtGroup(
              dx: 0,
              dy: 0,
              scale: 1,
              children: [
                ArtShape(
                  path: Path()
                    ..moveTo(0, 0)
                    ..lineTo(0, -32),
                  fill: Color(0xFF000000),
                  stroke: Color(0xFF8A6240),
                  strokeWidth: 3.4,
                  roundCap: true,
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(-7, -25), radius: 9),
                    ),
                  fill: Color(0xFF4F8F55),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(7, -28), radius: 10),
                    ),
                  fill: Color(0xFF62A262),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(0, -33), radius: 8),
                    ),
                  fill: Color(0xFF74B270),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(-6, -15), radius: 3),
                    ),
                  fill: Color(0xFF7C5AA0),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(-1, -15), radius: 3),
                    ),
                  fill: Color(0xFF8F6CB3),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(-3.5, -10.5),
                        radius: 3,
                      ),
                    ),
                  fill: Color(0xFF6B4A8E),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(center: const Offset(6, -19), radius: 3),
                    ),
                  fill: Color(0xFF8F6CB3),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(10.5, -19),
                        radius: 3,
                      ),
                    ),
                  fill: Color(0xFF7C5AA0),
                ),
                ArtShape(
                  path: Path()
                    ..addOval(
                      Rect.fromCircle(
                        center: const Offset(8, -14.5),
                        radius: 3,
                      ),
                    ),
                  fill: Color(0xFF6B4A8E),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ),
  FarmArt.iconFruit: FarmDrawing(
    const Rect.fromLTWH(-20, -20, 40, 40),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(-6, -3), radius: 6.5),
            ),
          fill: Color(0xFFD9604A),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(6, -3), radius: 6.5),
            ),
          fill: Color(0xFFE58A4A),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(0, -8), radius: 6.5),
            ),
          fill: Color(0xFFC94F3D),
        ),
        ArtShape(
          path: Path()
            ..moveTo(0, -13)
            ..quadraticBezierTo(1, -18, 7, -17),
          stroke: Color(0xFF5E9A5B),
          strokeWidth: 2.4,
          roundCap: true,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-14, 1)
            ..lineTo(14, 1)
            ..lineTo(10, 15)
            ..lineTo(-10, 15)
            ..close(),
          fill: Color(0xFFC08A52),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-12, 8)
            ..lineTo(12, 8),
          fill: Color(0xFF000000),
          stroke: Color(0xFFA9754A),
          strokeWidth: 2,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-15, 1)
            ..lineTo(15, 1),
          fill: Color(0xFF000000),
          stroke: Color(0xFF8C6038),
          strokeWidth: 3.4,
          roundCap: true,
        ),
      ],
    ),
  ),
  FarmArt.sickle: FarmDrawing(
    const Rect.fromLTWH(-20, -22, 40, 42),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..moveTo(-12, 14)
            ..lineTo(-3, 5),
          fill: Color(0xFF000000),
          stroke: Color(0xFF8A5A3C),
          strokeWidth: 6,
          roundCap: true,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-4, 6)
            ..quadraticBezierTo(-14, -8, 0, -16)
            ..quadraticBezierTo(14, -20, 17, -6)
            ..quadraticBezierTo(10, -13, 3, -9)
            ..quadraticBezierTo(-5, -5, -1, 5)
            ..close(),
          fill: Color(0xFFDCE6E8),
          stroke: Color(0xFF8FA3A8),
          strokeWidth: 1.5,
        ),
      ],
    ),
  ),
  FarmArt.path: FarmDrawing(
    const Rect.fromLTWH(-24, -14, 48, 28),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..moveTo(0, -12.5)
            ..lineTo(23, 0)
            ..lineTo(0, 12.5)
            ..lineTo(-23, 0)
            ..close(),
          fill: Color(0xFFCDB98E),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(-10, -1),
                width: 15,
                height: 8,
              ),
            ),
          fill: Color(0xFFA9A79C),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(-10, -2),
                width: 12.6,
                height: 6,
              ),
            ),
          fill: Color(0xFFCFCDC2),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(3, -6),
                width: 14,
                height: 7.2,
              ),
            ),
          fill: Color(0xFFA3A196),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(3, -7),
                width: 11.6,
                height: 5.2,
              ),
            ),
          fill: Color(0xFFC5C3B8),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(12, 1),
                width: 13,
                height: 7.2,
              ),
            ),
          fill: Color(0xFFA9A79C),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(12, 0),
                width: 10.6,
                height: 5.2,
              ),
            ),
          fill: Color(0xFFD6D4CA),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(0, 5),
                width: 16,
                height: 7.6,
              ),
            ),
          fill: Color(0xFFA3A196),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(0, 4),
                width: 13.6,
                height: 5.6,
              ),
            ),
          fill: Color(0xFFCCCABF),
        ),
      ],
    ),
  ),
  FarmArt.fence: FarmDrawing(
    const Rect.fromLTWH(-18, -34, 36, 46),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(center: const Offset(0, 0), width: 30, height: 8),
            ),
          fill: Color(0xFF2B4A2A),
          fillOpacity: 0.16,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-12, -14)
            ..lineTo(12, -1)
            ..moveTo(-12, -21)
            ..lineTo(12, -8),
          fill: Color(0xFF000000),
          stroke: Color(0xFFE9D9B8),
          strokeWidth: 3.4,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-11.5, -6)
            ..lineTo(-11.5, -26),
          fill: Color(0xFF000000),
          stroke: Color(0xFFCDB588),
          strokeWidth: 4.4,
          roundCap: true,
        ),
        ArtShape(
          path: Path()
            ..moveTo(0, 0)
            ..lineTo(0, -20),
          fill: Color(0xFF000000),
          stroke: Color(0xFFCDB588),
          strokeWidth: 4.4,
          roundCap: true,
        ),
        ArtShape(
          path: Path()
            ..moveTo(11.5, 6)
            ..lineTo(11.5, -14),
          fill: Color(0xFF000000),
          stroke: Color(0xFFCDB588),
          strokeWidth: 4.4,
          roundCap: true,
        ),
      ],
    ),
  ),
  FarmArt.flowerBed: FarmDrawing(
    const Rect.fromLTWH(-26, -16, 52, 36),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..moveTo(-24, 0)
            ..lineTo(0, 13)
            ..lineTo(0, 17)
            ..lineTo(-24, 4)
            ..close(),
          fill: Color(0xFFA9A79C),
        ),
        ArtShape(
          path: Path()
            ..moveTo(24, 0)
            ..lineTo(0, 13)
            ..lineTo(0, 17)
            ..lineTo(24, 4)
            ..close(),
          fill: Color(0xFFC5C3B8),
        ),
        ArtShape(
          path: Path()
            ..moveTo(0, -13)
            ..lineTo(24, 0)
            ..lineTo(0, 13)
            ..lineTo(-24, 0)
            ..close(),
          fill: Color(0xFFD6D4CA),
        ),
        ArtShape(
          path: Path()
            ..moveTo(0, -9.5)
            ..lineTo(17.5, 0)
            ..lineTo(0, 9.5)
            ..lineTo(-17.5, 0)
            ..close(),
          fill: Color(0xFF8A5F3F),
        ),
        ArtShape(
          path: Path()
            ..moveTo(0, -3)
            ..lineTo(0, -9),
          fill: Color(0xFF000000),
          stroke: Color(0xFF5E9A5B),
          strokeWidth: 1.8,
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(0, -11), radius: 3.8),
            ),
          fill: Color(0xFFF2A0B0),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(0, -11), radius: 1.5),
            ),
          fill: Color(0xFFF0BE48),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-8, 0)
            ..lineTo(-8, -6),
          fill: Color(0xFF000000),
          stroke: Color(0xFF5E9A5B),
          strokeWidth: 1.8,
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(-8, -8), radius: 3.8),
            ),
          fill: Color(0xFFFFFFFF),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(-8, -8), radius: 1.5),
            ),
          fill: Color(0xFFF0BE48),
        ),
        ArtShape(
          path: Path()
            ..moveTo(8, 0)
            ..lineTo(8, -6),
          fill: Color(0xFF000000),
          stroke: Color(0xFF5E9A5B),
          strokeWidth: 1.8,
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(8, -8), radius: 3.8),
            ),
          fill: Color(0xFFF0C75A),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(8, -8), radius: 1.5),
            ),
          fill: Color(0xFFF0BE48),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-1, 3)
            ..lineTo(-1, -3),
          fill: Color(0xFF000000),
          stroke: Color(0xFF5E9A5B),
          strokeWidth: 1.8,
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(-1, -5), radius: 3.8),
            ),
          fill: Color(0xFFCF6E50),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(-1, -5), radius: 1.5),
            ),
          fill: Color(0xFFF0BE48),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-12, 2)
            ..lineTo(-12, -4),
          fill: Color(0xFF000000),
          stroke: Color(0xFF5E9A5B),
          strokeWidth: 1.8,
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(-12, -6), radius: 3.8),
            ),
          fill: Color(0xFFF2A0B0),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(-12, -6), radius: 1.5),
            ),
          fill: Color(0xFFF0BE48),
        ),
        ArtShape(
          path: Path()
            ..moveTo(12, 2)
            ..lineTo(12, -4),
          fill: Color(0xFF000000),
          stroke: Color(0xFF5E9A5B),
          strokeWidth: 1.8,
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(12, -6), radius: 3.8),
            ),
          fill: Color(0xFFB79AD9),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(12, -6), radius: 1.5),
            ),
          fill: Color(0xFFF0BE48),
        ),
        ArtShape(
          path: Path()
            ..moveTo(5, 6)
            ..lineTo(5, 0),
          fill: Color(0xFF000000),
          stroke: Color(0xFF5E9A5B),
          strokeWidth: 1.8,
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(5, -2), radius: 3.8),
            ),
          fill: Color(0xFFF2A0B0),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(5, -2), radius: 1.5),
            ),
          fill: Color(0xFFF0BE48),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-5, 7)
            ..lineTo(-5, 1),
          fill: Color(0xFF000000),
          stroke: Color(0xFF5E9A5B),
          strokeWidth: 1.8,
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(-5, -1), radius: 3.8),
            ),
          fill: Color(0xFFF0C75A),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(-5, -1), radius: 1.5),
            ),
          fill: Color(0xFFF0BE48),
        ),
      ],
    ),
  ),
  FarmArt.bench: FarmDrawing(
    const Rect.fromLTWH(-28, -36, 58, 48),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(2, 2),
                width: 48,
                height: 16,
              ),
            ),
          fill: Color(0xFF2B4A2A),
          fillOpacity: 0.16,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-18, 4)
            ..lineTo(-18, -8)
            ..moveTo(16, 6)
            ..lineTo(16, -6)
            ..moveTo(-11, -2)
            ..lineTo(-11, -12)
            ..moveTo(22, 0)
            ..lineTo(22, -12),
          fill: Color(0xFF000000),
          stroke: Color(0xFF5B6660),
          strokeWidth: 3.4,
          roundCap: true,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-22, -9)
            ..lineTo(14, -4)
            ..lineTo(24, -11)
            ..lineTo(-12, -16)
            ..close(),
          fill: Color(0xFFC98F4E),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-22, -9)
            ..lineTo(14, -4)
            ..lineTo(14, 0)
            ..lineTo(-22, -5)
            ..close(),
          fill: Color(0xFFA9754A),
        ),
        ArtShape(
          path: Path()
            ..moveTo(14, -4)
            ..lineTo(24, -11)
            ..lineTo(24, -7)
            ..lineTo(14, 0)
            ..close(),
          fill: Color(0xFF8C6038),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-12, -30)
            ..lineTo(24, -25)
            ..lineTo(24, -19)
            ..lineTo(-12, -24)
            ..close(),
          fill: Color(0xFFDDA964),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-12, -22)
            ..lineTo(24, -17)
            ..lineTo(24, -12)
            ..lineTo(-12, -17)
            ..close(),
          fill: Color(0xFFC98F4E),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-9, -13)
            ..lineTo(-9, -31)
            ..moveTo(21, -9)
            ..lineTo(21, -26),
          fill: Color(0xFF000000),
          stroke: Color(0xFF5B6660),
          strokeWidth: 2.6,
        ),
      ],
    ),
  ),
  FarmArt.lantern: FarmDrawing(
    const Rect.fromLTWH(-14, -68, 28, 76),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(center: const Offset(0, 0), width: 18, height: 8),
            ),
          fill: Color(0xFF2B4A2A),
          fillOpacity: 0.16,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-6, 0)
            ..quadraticBezierTo(0, 4, 6, 0)
            ..lineTo(4, -5)
            ..lineTo(-4, -5)
            ..close(),
          fill: Color(0xFF3E4A44),
        ),
        ArtShape(
          path: Path()
            ..moveTo(0, -3)
            ..lineTo(0, -38),
          fill: Color(0xFF000000),
          stroke: Color(0xFF4F5C55),
          strokeWidth: 4,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-6, -38)
            ..lineTo(6, -38)
            ..lineTo(8, -54)
            ..lineTo(-8, -54)
            ..close(),
          fill: Color(0xFFFBE9A9),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-6, -38)
            ..lineTo(6, -38)
            ..lineTo(8, -54)
            ..lineTo(-8, -54)
            ..close()
            ..moveTo(0, -38)
            ..lineTo(0, -54),
          stroke: Color(0xFF3E4A44),
          strokeWidth: 2,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-11, -54)
            ..lineTo(11, -54)
            ..lineTo(0, -64)
            ..close(),
          fill: Color(0xFF3E4A44),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(0, -46), radius: 3.4),
            ),
          fill: Color(0xFFF0BE48),
        ),
      ],
    ),
  ),
  FarmArt.scarecrow: FarmDrawing(
    const Rect.fromLTWH(-32, -70, 64, 78),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(0, 0),
                width: 26,
                height: 10,
              ),
            ),
          fill: Color(0xFF2B4A2A),
          fillOpacity: 0.16,
        ),
        ArtShape(
          path: Path()
            ..moveTo(0, 0)
            ..lineTo(0, -34),
          fill: Color(0xFF000000),
          stroke: Color(0xFF7A5233),
          strokeWidth: 4.5,
          roundCap: true,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-24, -33)
            ..lineTo(24, -33),
          fill: Color(0xFF000000),
          stroke: Color(0xFF7A5233),
          strokeWidth: 4,
          roundCap: true,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-20, -38)
            ..lineTo(20, -38)
            ..lineTo(19, -27)
            ..lineTo(10, -28)
            ..lineTo(12, -10)
            ..lineTo(-12, -10)
            ..lineTo(-10, -28)
            ..lineTo(-19, -27)
            ..close(),
          fill: Color(0xFF5C93B8),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-12, -10)
            ..lineTo(-10, -28)
            ..lineTo(-19, -27)
            ..lineTo(-20, -38)
            ..lineTo(-4, -38)
            ..lineTo(-3, -10)
            ..close(),
          fill: Color(0xFF4C80A3),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-20, -33)
            ..lineTo(-27, -37)
            ..moveTo(-20, -33)
            ..lineTo(-28, -32)
            ..moveTo(-20, -31)
            ..lineTo(-26, -26)
            ..moveTo(20, -33)
            ..lineTo(27, -37)
            ..moveTo(20, -33)
            ..lineTo(28, -32)
            ..moveTo(20, -31)
            ..lineTo(26, -26)
            ..moveTo(-8, -10)
            ..lineTo(-10, -4)
            ..moveTo(-2, -10)
            ..lineTo(-2, -4)
            ..moveTo(4, -10)
            ..lineTo(5, -4)
            ..moveTo(9, -10)
            ..lineTo(12, -5),
          fill: Color(0xFF000000),
          stroke: Color(0xFFE3B354),
          strokeWidth: 2.2,
          roundCap: true,
        ),
        ArtShape(
          path: Path()..addRect(Rect.fromLTWH(2, -22, 7, 7)),
          fill: Color(0xFFCF6E50),
        ),
        ArtShape(
          path: Path()
            ..addOval(Rect.fromCircle(center: const Offset(0, -46), radius: 9)),
          fill: Color(0xFFF3DDB0),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(-3, -47), radius: 1.4),
            ),
          fill: Color(0xFF1C2621),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCircle(center: const Offset(4, -47), radius: 1.4),
            ),
          fill: Color(0xFF1C2621),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-3, -42)
            ..quadraticBezierTo(0, -40, 4, -42),
          stroke: Color(0xFF9C5A38),
          strokeWidth: 1.4,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-15, -51)
            ..quadraticBezierTo(0, -46, 15, -51)
            ..lineTo(8, -54)
            ..quadraticBezierTo(6, -66, 0, -66)
            ..quadraticBezierTo(-6, -66, -8, -54)
            ..close(),
          fill: Color(0xFFD9A441),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-8, -54)
            ..quadraticBezierTo(0, -51, 8, -54),
          stroke: Color(0xFFB4433A),
          strokeWidth: 2.6,
        ),
      ],
    ),
  ),
  FarmArt.well: FarmDrawing(
    const Rect.fromLTWH(-28, -68, 58, 84),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(2, 2),
                width: 50,
                height: 20,
              ),
            ),
          fill: Color(0xFF2B4A2A),
          fillOpacity: 0.16,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-19, -14)
            ..lineTo(-19, 0)
            ..arcToPoint(
              const Offset(19, 0),
              radius: const Radius.elliptical(19, 9),
              rotation: 0,
              largeArc: false,
              clockwise: false,
            )
            ..lineTo(19, -14)
            ..close(),
          fill: Color(0xFFB9B7AC),
        ),
        ArtShape(
          path: Path()
            ..moveTo(4, -14)
            ..lineTo(4, 9)
            ..arcToPoint(
              const Offset(19, 0),
              radius: const Radius.elliptical(19, 9),
              rotation: 0,
              largeArc: false,
              clockwise: false,
            )
            ..lineTo(19, -14)
            ..close(),
          fill: Color(0xFFCFCDC2),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-19, -7)
            ..arcToPoint(
              const Offset(19, -7),
              radius: const Radius.elliptical(19, 9),
              rotation: 0,
              largeArc: false,
              clockwise: false,
            )
            ..moveTo(-10, 1)
            ..lineTo(-10, 7)
            ..moveTo(-2, -5)
            ..lineTo(-2, 2)
            ..moveTo(8, 1)
            ..lineTo(8, 7)
            ..moveTo(-14, -11)
            ..lineTo(-14, -3)
            ..moveTo(14, -11)
            ..lineTo(14, -4),
          stroke: Color(0xFF96948A),
          strokeWidth: 1.6,
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(0, -14),
                width: 38,
                height: 18,
              ),
            ),
          fill: Color(0xFFDEDCD2),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(0, -14),
                width: 27,
                height: 12,
              ),
            ),
          fill: Color(0xFF4E93A6),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-16, -13)
            ..lineTo(-16, -46)
            ..moveTo(16, -13)
            ..lineTo(16, -46),
          fill: Color(0xFF000000),
          stroke: Color(0xFF7A5233),
          strokeWidth: 4,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-16, -36)
            ..lineTo(16, -36),
          fill: Color(0xFF000000),
          stroke: Color(0xFF8C6038),
          strokeWidth: 4,
        ),
        ArtShape(
          path: Path()
            ..moveTo(0, -36)
            ..lineTo(0, -25),
          fill: Color(0xFF000000),
          stroke: Color(0xFFE9D9B8),
          strokeWidth: 1.6,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-5, -26)
            ..lineTo(5, -26)
            ..lineTo(4, -17)
            ..lineTo(-4, -17)
            ..close(),
          fill: Color(0xFFA9754A),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-25, -42)
            ..lineTo(-8, -64)
            ..lineTo(22, -58)
            ..lineTo(6, -36)
            ..close(),
          fill: Color(0xFFCF6E50),
        ),
        ArtShape(
          path: Path()
            ..moveTo(22, -58)
            ..lineTo(6, -36)
            ..lineTo(9, -35)
            ..lineTo(25, -46)
            ..close(),
          fill: Color(0xFFFFFFFF),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-19, -49)
            ..lineTo(11, -43)
            ..moveTo(-14, -56)
            ..lineTo(17, -50),
          fill: Color(0xFF000000),
          stroke: Color(0xFFB9583F),
          strokeWidth: 1.8,
        ),
      ],
    ),
  ),
  FarmArt.fountain: FarmDrawing(
    const Rect.fromLTWH(-40, -46, 82, 70),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(1, 4),
                width: 76,
                height: 32,
              ),
            ),
          fill: Color(0xFF2B4A2A),
          fillOpacity: 0.16,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-34, -8)
            ..lineTo(-34, 2)
            ..arcToPoint(
              const Offset(34, 2),
              radius: const Radius.elliptical(34, 15),
              rotation: 0,
              largeArc: false,
              clockwise: false,
            )
            ..lineTo(34, -8)
            ..close(),
          fill: Color(0xFFB9B7AC),
        ),
        ArtShape(
          path: Path()
            ..moveTo(8, -8)
            ..lineTo(8, 17)
            ..arcToPoint(
              const Offset(34, 2),
              radius: const Radius.elliptical(34, 15),
              rotation: 0,
              largeArc: false,
              clockwise: false,
            )
            ..lineTo(34, -8)
            ..close(),
          fill: Color(0xFFCFCDC2),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(0, -8),
                width: 68,
                height: 30,
              ),
            ),
          fill: Color(0xFFE4E2D9),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(0, -8),
                width: 56,
                height: 23,
              ),
            ),
          fill: Color(0xFF7FC4D3),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(0, -7),
                width: 44,
                height: 16,
              ),
            ),
          fill: Color(0xFFA5DCE6),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-5, -6)
            ..lineTo(-5, -30)
            ..lineTo(5, -30)
            ..lineTo(5, -6)
            ..close(),
          fill: Color(0xFFCFCDC2),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-16, -36)
            ..quadraticBezierTo(-14, -26, 0, -26)
            ..quadraticBezierTo(14, -26, 16, -36)
            ..close(),
          fill: Color(0xFFC5C3B8),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(0, -36),
                width: 32,
                height: 12,
              ),
            ),
          fill: Color(0xFFE4E2D9),
        ),
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(0, -36),
                width: 24,
                height: 8,
              ),
            ),
          fill: Color(0xFF93D2DE),
        ),
      ],
    ),
  ),
  FarmArt.fountainJets: FarmDrawing(
    const Rect.fromLTWH(-26, -56, 52, 48),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..moveTo(0, -36)
            ..lineTo(0, -52)
            ..moveTo(0, -52)
            ..quadraticBezierTo(-8, -56, -10, -38)
            ..moveTo(0, -52)
            ..quadraticBezierTo(8, -56, 10, -38)
            ..moveTo(-15, -35)
            ..quadraticBezierTo(-22, -32, -22, -12)
            ..moveTo(15, -35)
            ..quadraticBezierTo(22, -32, 22, -12),
          stroke: Color(0xFFFFFFFF),
          strokeWidth: 2.6,
          strokeOpacity: 0.9,
          roundCap: true,
        ),
      ],
    ),
  ),
  FarmArt.windmill: FarmDrawing(
    const Rect.fromLTWH(-32, -100, 68, 118),
    ArtGroup(
      children: [
        ArtShape(
          path: Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(2, 3),
                width: 64,
                height: 26,
              ),
            ),
          fill: Color(0xFF2B4A2A),
          fillOpacity: 0.16,
        ),
        ArtShape(
          path: Path()
            ..moveTo(-22, 0)
            ..arcToPoint(
              const Offset(0, 9),
              radius: const Radius.elliptical(22, 9),
              rotation: 0,
              largeArc: false,
              clockwise: false,
            )
            ..lineTo(0, -70)
            ..lineTo(-14, -66)
            ..close(),
          fill: Color(0xFFE9D3AC),
        ),
        ArtShape(
          path: Path()
            ..moveTo(22, 0)
            ..arcToPoint(
              const Offset(0, 9),
              radius: const Radius.elliptical(22, 9),
              rotation: 0,
              largeArc: false,
              clockwise: true,
            )
            ..lineTo(0, -70)
            ..lineTo(14, -66)
            ..close(),
          fill: Color(0xFFF8EBCF),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-18, -66)
            ..lineTo(0, -98)
            ..lineTo(18, -66)
            ..arcToPoint(
              const Offset(-18, -66),
              radius: const Radius.elliptical(18, 7),
              rotation: 0,
              largeArc: false,
              clockwise: true,
            )
            ..close(),
          fill: Color(0xFFCF6E50),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-18, -66)
            ..lineTo(0, -98)
            ..lineTo(0, -59)
            ..arcToPoint(
              const Offset(-18, -66),
              radius: const Radius.elliptical(18, 7),
              rotation: 0,
              largeArc: false,
              clockwise: true,
            )
            ..close(),
          fill: Color(0xFFB9583F),
        ),
        ArtShape(
          path: Path()
            ..moveTo(-6, 8)
            ..lineTo(-6, -10)
            ..quadraticBezierTo(0, -17, 6, -10)
            ..lineTo(6, 8)
            ..close(),
          fill: Color(0xFF9C5A38),
        ),
        ArtShape(
          path: Path()
            ..addOval(Rect.fromCircle(center: const Offset(0, -34), radius: 5)),
          fill: Color(0xFF9CCBD6),
          stroke: Color(0xFFFFFFFF),
          strokeWidth: 2.4,
        ),
      ],
    ),
  ),
  FarmArt.windmillSail: FarmDrawing(
    const Rect.fromLTWH(-50, -50, 100, 100),
    ArtGroup(
      children: [
        ArtGroup(
          children: [
            ArtGroup(
              rotate: 0,
              children: [
                ArtShape(
                  path: Path()
                    ..moveTo(0, 0)
                    ..lineTo(0, -46),
                  fill: Color(0xFF000000),
                  stroke: Color(0xFF7A5233),
                  strokeWidth: 3.4,
                ),
                ArtShape(
                  path: Path()
                    ..moveTo(2, -12)
                    ..lineTo(14, -12)
                    ..lineTo(14, -46)
                    ..lineTo(2, -46)
                    ..close(),
                  fill: Color(0xFFFFFDF6),
                  stroke: Color(0xFFCDB588),
                  strokeWidth: 1.6,
                ),
                ArtShape(
                  path: Path()
                    ..moveTo(8, -12)
                    ..lineTo(8, -46)
                    ..moveTo(2, -23)
                    ..lineTo(14, -23)
                    ..moveTo(2, -34)
                    ..lineTo(14, -34),
                  fill: Color(0xFF000000),
                  stroke: Color(0xFFCDB588),
                  strokeWidth: 1.3,
                ),
              ],
            ),
            ArtGroup(
              rotate: 90,
              children: [
                ArtShape(
                  path: Path()
                    ..moveTo(0, 0)
                    ..lineTo(0, -46),
                  fill: Color(0xFF000000),
                  stroke: Color(0xFF7A5233),
                  strokeWidth: 3.4,
                ),
                ArtShape(
                  path: Path()
                    ..moveTo(2, -12)
                    ..lineTo(14, -12)
                    ..lineTo(14, -46)
                    ..lineTo(2, -46)
                    ..close(),
                  fill: Color(0xFFFFFDF6),
                  stroke: Color(0xFFCDB588),
                  strokeWidth: 1.6,
                ),
                ArtShape(
                  path: Path()
                    ..moveTo(8, -12)
                    ..lineTo(8, -46)
                    ..moveTo(2, -23)
                    ..lineTo(14, -23)
                    ..moveTo(2, -34)
                    ..lineTo(14, -34),
                  fill: Color(0xFF000000),
                  stroke: Color(0xFFCDB588),
                  strokeWidth: 1.3,
                ),
              ],
            ),
            ArtGroup(
              rotate: 180,
              children: [
                ArtShape(
                  path: Path()
                    ..moveTo(0, 0)
                    ..lineTo(0, -46),
                  fill: Color(0xFF000000),
                  stroke: Color(0xFF7A5233),
                  strokeWidth: 3.4,
                ),
                ArtShape(
                  path: Path()
                    ..moveTo(2, -12)
                    ..lineTo(14, -12)
                    ..lineTo(14, -46)
                    ..lineTo(2, -46)
                    ..close(),
                  fill: Color(0xFFFFFDF6),
                  stroke: Color(0xFFCDB588),
                  strokeWidth: 1.6,
                ),
                ArtShape(
                  path: Path()
                    ..moveTo(8, -12)
                    ..lineTo(8, -46)
                    ..moveTo(2, -23)
                    ..lineTo(14, -23)
                    ..moveTo(2, -34)
                    ..lineTo(14, -34),
                  fill: Color(0xFF000000),
                  stroke: Color(0xFFCDB588),
                  strokeWidth: 1.3,
                ),
              ],
            ),
            ArtGroup(
              rotate: 270,
              children: [
                ArtShape(
                  path: Path()
                    ..moveTo(0, 0)
                    ..lineTo(0, -46),
                  fill: Color(0xFF000000),
                  stroke: Color(0xFF7A5233),
                  strokeWidth: 3.4,
                ),
                ArtShape(
                  path: Path()
                    ..moveTo(2, -12)
                    ..lineTo(14, -12)
                    ..lineTo(14, -46)
                    ..lineTo(2, -46)
                    ..close(),
                  fill: Color(0xFFFFFDF6),
                  stroke: Color(0xFFCDB588),
                  strokeWidth: 1.6,
                ),
                ArtShape(
                  path: Path()
                    ..moveTo(8, -12)
                    ..lineTo(8, -46)
                    ..moveTo(2, -23)
                    ..lineTo(14, -23)
                    ..moveTo(2, -34)
                    ..lineTo(14, -34),
                  fill: Color(0xFF000000),
                  stroke: Color(0xFFCDB588),
                  strokeWidth: 1.3,
                ),
              ],
            ),
            ArtShape(
              path: Path()
                ..addOval(
                  Rect.fromCircle(center: const Offset(0, 0), radius: 5),
                ),
              fill: Color(0xFF7A5233),
            ),
          ],
        ),
      ],
    ),
  ),
};
