"""EK A'daki SVG'leri Dart çizim verisine çevirir.

Kullanım (proje kökünden):  python3 tool/gen_art.py docs/fidan-yapim-belgesi.md
Çıktı: lib/features/forest/art/art_data.g.dart
"""
import re
import sys
import xml.etree.ElementTree as ET

NS = "{http://www.w3.org/2000/svg}"
NAMES = [
    None,  # A.1 ikon (uygulama ikonu ayrı üretilecek)
    "seed", "sapling", "planeYoung", "planeMature", "withered",
    "pine", "olive", "plane", "linden", "cedar", "oak", "cherry", "judas",
    "butterfly", "bee", "bird", "flower",
]

# Pro türleri belgede değil, repodaki tool/pro_trees.md içinde.
PRO_FILE = "tool/pro_trees.md"
PRO_NAMES = ["maple", "magnolia", "snowPine", "wisteria"]


def num(v):
    return float(v)


def fmt(x):
    s = f"{x:.3f}".rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def color(hexstr):
    h = hexstr.lstrip("#")
    if len(h) == 3:
        h = "".join(c * 2 for c in h)
    return f"Color(0xFF{h.upper()})"


def path_ops(d):
    """SVG path → Dart Path komutları (mutlak)."""
    tokens = re.findall(r"[A-Za-z]|-?\d*\.?\d+(?:e-?\d+)?", d)
    i, cmd = 0, None
    x = y = sx = sy = 0.0
    ops = []

    def take(n):
        nonlocal i
        vals = [float(t) for t in tokens[i:i + n]]
        i += n
        return vals

    while i < len(tokens):
        if re.match(r"[A-Za-z]", tokens[i]):
            cmd = tokens[i]
            i += 1
        if cmd in "Zz":
            ops.append("..close()")
            x, y = sx, sy
            continue
        if cmd == "M":
            x, y = take(2); sx, sy = x, y
            ops.append(f"..moveTo({fmt(x)}, {fmt(y)})"); cmd = "L"
        elif cmd == "m":
            dx, dy = take(2); x += dx; y += dy; sx, sy = x, y
            ops.append(f"..moveTo({fmt(x)}, {fmt(y)})"); cmd = "l"
        elif cmd == "L":
            x, y = take(2); ops.append(f"..lineTo({fmt(x)}, {fmt(y)})")
        elif cmd == "l":
            dx, dy = take(2); x += dx; y += dy; ops.append(f"..lineTo({fmt(x)}, {fmt(y)})")
        elif cmd == "V":
            (y,) = take(1); ops.append(f"..lineTo({fmt(x)}, {fmt(y)})")
        elif cmd == "v":
            (dy,) = take(1); y += dy; ops.append(f"..lineTo({fmt(x)}, {fmt(y)})")
        elif cmd == "H":
            (x,) = take(1); ops.append(f"..lineTo({fmt(x)}, {fmt(y)})")
        elif cmd == "h":
            (dx,) = take(1); x += dx; ops.append(f"..lineTo({fmt(x)}, {fmt(y)})")
        elif cmd in "Cc":
            a = take(6)
            if cmd == "c":
                a = [a[0] + x, a[1] + y, a[2] + x, a[3] + y, a[4] + x, a[5] + y]
            ops.append("..cubicTo(" + ", ".join(fmt(v) for v in a) + ")")
            x, y = a[4], a[5]
        elif cmd in "Qq":
            a = take(4)
            if cmd == "q":
                a = [a[0] + x, a[1] + y, a[2] + x, a[3] + y]
            ops.append("..quadraticBezierTo(" + ", ".join(fmt(v) for v in a) + ")")
            x, y = a[2], a[3]
        else:
            raise ValueError(f"desteklenmeyen komut {cmd} in {d}")
    return "".join(ops)


def shape(el):
    tag = el.tag.replace(NS, "")
    a = el.attrib
    if tag == "circle":
        p = f"Path()..addOval(Rect.fromCircle(center: const Offset({fmt(num(a['cx']))}, {fmt(num(a['cy']))}), radius: {fmt(num(a['r']))}))"
    elif tag == "ellipse":
        p = (f"Path()..addOval(Rect.fromCenter(center: const Offset({fmt(num(a.get('cx', 0)))}, {fmt(num(a.get('cy', 0)))}), "
             f"width: {fmt(2 * num(a['rx']))}, height: {fmt(2 * num(a['ry']))}))")
    elif tag == "rect":
        r = num(a.get("rx", 0))
        rect = f"Rect.fromLTWH({fmt(num(a.get('x', 0)))}, {fmt(num(a.get('y', 0)))}, {fmt(num(a['width']))}, {fmt(num(a['height']))})"
        p = f"Path()..addRRect(RRect.fromRectAndRadius({rect}, const Radius.circular({fmt(r)})))" if r else f"Path()..addRect({rect})"
    elif tag == "path":
        p = "Path()" + path_ops(a["d"])
    else:
        raise ValueError(tag)
    fill = a.get("fill", "#000000")
    args = [f"path: {p}"]
    if fill != "none":
        args.append(f"fill: {color(fill)}")
        if "fill-opacity" in a:
            args.append(f"fillOpacity: {fmt(num(a['fill-opacity']))}")
    if "stroke" in a and a["stroke"] != "none":
        args.append(f"stroke: {color(a['stroke'])}")
        args.append(f"strokeWidth: {fmt(num(a.get('stroke-width', 1)))}")
        if "stroke-opacity" in a:
            args.append(f"strokeOpacity: {fmt(num(a['stroke-opacity']))}")
        if a.get("stroke-linecap") == "round":
            args.append("roundCap: true")
    return "ArtShape(" + ", ".join(args) + ")"


def transform(t):
    out = []
    for name, vals in re.findall(r"(\w+)\(([^)]*)\)", t or ""):
        v = [float(x) for x in re.split(r"[ ,]+", vals.strip())]
        if name == "scale":
            out.append(f"scale: {fmt(v[0])}")
        elif name == "rotate":
            out.append(f"rotate: {fmt(v[0])}")
        elif name == "translate":
            out.append(f"dx: {fmt(v[0])}, dy: {fmt(v[1] if len(v) > 1 else 0)}")
    return out


def group(el, depth=1):
    a = el.attrib
    args = []
    cls = (a.get("class") or "").strip()
    if cls:
        args.append(f"anim: ArtAnim.{cls}")
    style = a.get("style", "")
    m = re.search(r"animation-delay:\s*(-?[\d.]+)s", style)
    if m and float(m.group(1)) != 0:
        args.append(f"delay: {fmt(float(m.group(1)))}")
    m = re.search(r"animation-duration:\s*([\d.]+)s", style)
    if m:
        args.append(f"duration: {fmt(float(m.group(1)))}")
    args += transform(a.get("transform"))
    kids = []
    for c in el:
        tag = c.tag.replace(NS, "")
        kids.append(group(c, depth + 1) if tag == "g" else shape(c))
    pad = "  " * (depth + 1)
    body = (",\n" + pad).join(kids)
    args.append(f"children: [\n{pad}{body},\n{'  ' * depth}]")
    return "ArtGroup(" + ", ".join(args) + ")"


def main(doc_path):
    doc = open(doc_path, encoding="utf-8").read()
    blocks = re.findall(r"```svg\n(.*?)```", doc, re.S)
    assert len(blocks) == len(NAMES), f"{len(blocks)} SVG bulundu, {len(NAMES)} bekleniyordu"
    out = [
        "// ÜRETİLDİ: tool/gen_art.py, belgenin EK A'sından. Elle düzenleme.",
        "// ignore_for_file: prefer_const_constructors, lines_longer_than_80_chars",
        "",
        "import 'package:material_ui/material_ui.dart';",
        "",
        "import 'art.dart';",
        "",
    ]
    pro = re.findall(r"```svg\n(.*?)```", open(PRO_FILE, encoding="utf-8").read(), re.S)
    assert len(pro) == len(PRO_NAMES), f"{len(pro)} Pro SVG bulundu"
    for name, svg in list(zip(NAMES, blocks)) + list(zip(PRO_NAMES, pro)):
        if name is None:
            continue
        root = ET.fromstring(svg.strip())
        vb = root.attrib.get("viewBox")
        out.append(f"/// viewBox {vb}")
        out.append(f"final art{name[0].upper()}{name[1:]} = " + group(root) + ";")
        out.append("")
    open("lib/features/forest/art/art_data.g.dart", "w", encoding="utf-8").write("\n".join(out))
    print("yazıldı:", len([n for n in NAMES if n]) + len(PRO_NAMES), "çizim")


if __name__ == "__main__":
    main(sys.argv[1])
