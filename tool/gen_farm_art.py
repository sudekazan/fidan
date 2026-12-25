"""Çiftlik SVG'lerini (tool/farm_art.md) Dart çizim verisine çevirir.

Kullanım (proje kökünden):
  python3 tool/gen_farm_art.py && dart format lib/features/farm/art
Çıktı: lib/features/farm/art/farm_art_data.g.dart
"""
import re
import xml.etree.ElementTree as ET

import gen_art
from gen_art import NS, fmt, num

SOURCE = "tool/farm_art.md"
TARGET = "lib/features/farm/art/farm_art_data.g.dart"


def color(hexstr):
    """#RGB, #RRGGBB ve #RRGGBBAA."""
    h = hexstr.lstrip("#")
    if len(h) == 3:
        h = "".join(c * 2 for c in h)
    alpha = h[6:8] if len(h) == 8 else "FF"
    return f"Color(0x{alpha}{h[:6]})".upper().replace("COLOR(0X", "Color(0x")


gen_art.color = color


def split_arcs(d):
    """Yayları ayırır: gen_art yalnızca doğru ve eğri bilir."""
    return re.split(r"(A[^A-Za-z]+)", d)


def path_ops(d):
    out, pos = [], None
    for part in split_arcs(d):
        if not part.strip():
            continue
        if part.startswith("A"):
            v = [float(x) for x in re.findall(r"-?\d*\.?\d+", part)]
            for k in range(0, len(v), 7):
                rx, ry, rot, large, sweep, x, y = v[k:k + 7]
                out.append(
                    f"..arcToPoint(const Offset({fmt(x)}, {fmt(y)}), "
                    f"radius: const Radius.elliptical({fmt(rx)}, {fmt(ry)}), "
                    f"rotation: {fmt(rot)}, largeArc: {'true' if large else 'false'}, "
                    f"clockwise: {'true' if sweep else 'false'})")
                pos = (x, y)
            continue
        if pos is None:
            out.append(BASE_OPS(part))
        else:
            # Yaydan sonra kaldığı yerden sürsün: geçici M eklenip atılır.
            ops = BASE_OPS(f"M{pos[0]} {pos[1]}{part}")
            out.append(ops.split(")", 1)[1])
    return "".join(out)


BASE_OPS = gen_art.path_ops
gen_art.path_ops = path_ops


def shape(el):
    if el.tag == NS + "circle":
        el.attrib.setdefault("cx", "0")
        el.attrib.setdefault("cy", "0")
    text = BASE_SHAPE(el)
    m = re.match(r"rotate\((\S+)(?: (\S+) (\S+))?\)", el.attrib.get("transform", ""))
    if m:
        a, cx, cy = (num(v or 0) for v in m.groups())
        # İlk argüman her zaman path'tir; dışına döndürme sarılır.
        body = text[len("ArtShape(path: "):]
        depth, end = 0, len(body) - 1
        for i, ch in enumerate(body):
            if ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
                if depth < 0:
                    end = i
                    break
            elif ch == "," and depth == 0:
                end = i
                break
        text = (f"ArtShape(path: rotatedPath({body[:end]}, {fmt(a)}, "
                f"{fmt(cx)}, {fmt(cy)}){body[end:]}")
    return text


BASE_SHAPE = gen_art.shape
gen_art.shape = shape


def main():
    src = open(SOURCE, encoding="utf-8").read()
    items = re.findall(r"### (\w+)\n\n```svg\n(.*?)```", src, re.S)
    out = [
        "// ÜRETİLDİ: tool/gen_farm_art.py, tool/farm_art.md'den. Elle düzenleme.",
        "// ignore_for_file: prefer_const_constructors, lines_longer_than_80_chars",
        "",
        "import 'package:material_ui/material_ui.dart';",
        "",
        "import '../../forest/art/art.dart';",
        "import 'farm_art.dart';",
        "",
        "final farmArt = <FarmArt, FarmDrawing>{",
    ]
    for name, svg in items:
        root = ET.fromstring(svg.strip())
        box = ", ".join(fmt(float(v)) for v in root.attrib["viewBox"].split())
        out.append(f"FarmArt.{name}: FarmDrawing(const Rect.fromLTWH({box}), {gen_art.group(root)}),")
    out.append("};")
    open(TARGET, "w", encoding="utf-8").write("\n".join(out) + "\n")
    print("yazıldı:", len(items), "çizim:", " ".join(n for n, _ in items))


if __name__ == "__main__":
    main()
