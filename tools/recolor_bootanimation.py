#!/usr/bin/env python3
"""
recolor_bootanimation.py - turns the stock Soyes boot animation into the XS15 one:

  part0  the stock build-up (logo draws in, shine sweeps across), with the
         logo slowly turning from white to LineageOS colour while it builds
  part1  finished Lineage-coloured logo + 3-dot progress, loops until boot ends

The panel shows only 360 of the 480 framebuffer columns, so every frame is
cropped to 360x640 around the logo; bootanimation centres the smaller frame,
which puts it exactly on the visible area.

Usage:
  recolor_bootanimation.py stock_bootanimation.zip out/bootanimation.zip
        [--color 167c80] [--width 360] [--fps 20] [--dots-gap 60]
"""
import argparse
import io
import math
import zipfile

from PIL import Image, ImageChops, ImageDraw


def read_stock(path):
    z = zipfile.ZipFile(path)
    desc = z.read("desc.txt").decode().replace("\r", "").strip().splitlines()
    w, h, fps = (int(x) for x in desc[0].split()[:3])
    frames = []
    for line in desc[1:]:
        t = line.split()
        if len(t) >= 4 and t[0] in ("p", "c"):
            names = sorted(n for n in z.namelist() if n.startswith(t[3] + "/")
                           and n.lower().endswith((".png", ".jpg", ".jpeg")))
            frames += [Image.open(io.BytesIO(z.read(n))).convert("RGB") for n in names]
    return (w, h, fps), frames


def tint(img, color, t):
    """Blend the logo from its own colour towards `color` by t (keeps shading/shine)."""
    lum = img.convert("L")
    solid = Image.new("RGB", img.size, color)
    col = ImageChops.multiply(solid, Image.merge("RGB", (lum, lum, lum)))
    return Image.blend(img, col, t)


def png(img):
    b = io.BytesIO()
    img.convert("P", palette=Image.ADAPTIVE, colors=128).save(b, "PNG", optimize=True)
    return b.getvalue()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("stock")
    ap.add_argument("out")
    ap.add_argument("--color", default="167c80", help="hex, default LineageOS teal-green")
    ap.add_argument("--width", type=int, default=360, help="visible panel width")
    ap.add_argument("--fps", type=int, default=20)
    ap.add_argument("--dots-gap", type=int, default=60, help="px from logo bottom to dots")
    a = ap.parse_args()

    color = tuple(int(a.color[i:i + 2], 16) for i in (0, 2, 4))
    (w, h, sfps), frames = read_stock(a.stock)
    last = frames[-1]
    bb = last.convert("L").point(lambda v: 255 if v > 40 else 0).getbbox()
    cx = (bb[0] + bb[2]) // 2
    x0 = max(0, min(w - a.width, cx - a.width // 2))
    crop = lambda im: im.crop((x0, 0, x0 + a.width, h))
    bg = last.getpixel((2, 2))

    # start colouring once the logo has appeared, finish on the last stock frame
    lit = [i for i, f in enumerate(frames) if f.convert("L").getextrema()[1] > 40]
    first = lit[0] if lit else 0
    rep = max(1, round(a.fps / sfps))           # keep stock speed at the new fps

    out = zipfile.ZipFile(a.out, "w", zipfile.ZIP_STORED)
    k = 0
    n = len(frames) - first
    for i, f in enumerate(frames):
        t = 0.0 if i < first else (i - first + 1) / n
        t = t * t * (3 - 2 * t)                 # smoothstep: slow start, slow finish
        data = png(crop(tint(f, color, t)))
        for _ in range(rep):
            out.writestr(f"part0/{k:03d}.png", data)
            k += 1

    final = crop(tint(last, color, 1.0))
    dy = min(h - 20, bb[3] + a.dots_gap)
    loop = a.fps                                # 1 s cycle
    for j in range(loop):
        img = final.copy()
        d = ImageDraw.Draw(img)
        for m in range(3):
            ph = (j / loop) * 2 * math.pi - m * (2 * math.pi / 3)
            s = 0.5 + 0.5 * math.sin(ph)
            r = 3.5 + 2.5 * s
            x = a.width // 2 + (m - 1) * 22
            c = tuple(int(bg[q] + (color[q] - bg[q]) * (0.25 + 0.75 * s)) for q in range(3))
            d.ellipse([x - r, dy - r, x + r, dy + r], fill=c)
        out.writestr(f"part1/{j:03d}.png", png(img))

    out.writestr("desc.txt", f"{a.width} {h} {a.fps}\np 1 0 part0\np 0 0 part1\n")
    out.close()
    final.save(a.out.rsplit(".", 1)[0] + "_final.png")
    print(f"{a.width}x{h}@{a.fps}: crop x{x0}, colour from frame {first}, "
          f"build {k}f + loop {loop}f -> {a.out}")


if __name__ == "__main__":
    main()
