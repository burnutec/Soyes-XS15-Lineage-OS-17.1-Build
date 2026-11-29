#!/usr/bin/env python3
"""
make_bootanimation.py - builds an original 360x640 boot animation for the XS15.

  part0 (plays once): a thin line draws across, the name fades in above it
  part1 (loops until boot finishes): three dots pulse under the name

Usage:
  make_bootanimation.py out/bootanimation.zip [--name XS15] [--sub "lineage"]
                        [--accent 3ddc84] [--fps 24]

Put the result in device/soyes/xs15/prebuilt/bootanimation.zip, or test it on
a running phone:
  adb root && adb remount
  adb push bootanimation.zip /system/media/bootanimation.zip
  adb shell bootanimation      (Ctrl+C to stop)

Frames are palette PNGs and the zip is STORE-only (required by Android).
"""
import argparse
import math
import os
import shutil
import tempfile
import zipfile

from PIL import Image, ImageDraw, ImageFont

# 360 = the visible panel width. The framebuffer is 480 wide, and bootanimation
# centres a smaller frame, so a 360-wide frame lands exactly on columns 60-419.
W, H = 360, 640
BG = (8, 8, 10)


def font(size):
    for f in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
              "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
              "/System/Library/Fonts/Helvetica.ttc",
              "C:/Windows/Fonts/arialbd.ttf"):
        if os.path.exists(f):
            return ImageFont.truetype(f, size)
    return ImageFont.load_default()


def mix(c1, c2, t):
    return tuple(int(a + (b - a) * t) for a, b in zip(c1, c2))


def ease(t):
    return 1 - (1 - t) ** 3


def draw_base(d, name, sub, accent, f_big, f_small, text_a, line_t):
    cy = H // 2
    # line
    half = int(150 * ease(line_t))
    if half:
        d.rectangle([W // 2 - half, cy + 6, W // 2 + half, cy + 8], fill=accent)
    # name
    if text_a > 0:
        col = mix(BG, (240, 240, 240), text_a)
        bb = d.textbbox((0, 0), name, font=f_big)
        d.text(((W - (bb[2] - bb[0])) // 2, cy - 14 - (bb[3] - bb[1])), name, font=f_big, fill=col)
        if sub:
            col2 = mix(BG, (140, 140, 140), text_a)
            bb = d.textbbox((0, 0), sub, font=f_small)
            d.text(((W - (bb[2] - bb[0])) // 2, cy + 22), sub, font=f_small, fill=col2)


def save(img, path):
    img.convert("P", palette=Image.ADAPTIVE, colors=64).save(path, optimize=True)


def build(a):
    accent = tuple(int(a.accent[i:i + 2], 16) for i in (0, 2, 4))
    f_big, f_small = font(64), font(20)
    tmp = tempfile.mkdtemp()
    p0, p1 = os.path.join(tmp, "part0"), os.path.join(tmp, "part1")
    os.makedirs(p0)
    os.makedirs(p1)

    intro = int(a.fps * 1.5)
    for i in range(intro):
        t = i / (intro - 1)
        img = Image.new("RGB", (W, H), BG)
        d = ImageDraw.Draw(img)
        draw_base(d, a.name, a.sub, accent, f_big, f_small,
                  text_a=max(0.0, (t - 0.35) / 0.65), line_t=min(1.0, t / 0.6))
        save(img, os.path.join(p0, f"{i:03d}.png"))

    loop = a.fps  # 1 s loop
    dy = H // 2 + 90
    for i in range(loop):
        img = Image.new("RGB", (W, H), BG)
        d = ImageDraw.Draw(img)
        draw_base(d, a.name, a.sub, accent, f_big, f_small, 1.0, 1.0)
        for k in range(3):
            ph = (i / loop) * 2 * math.pi - k * 0.9
            s = 0.5 + 0.5 * math.sin(ph)
            r = 4 + 3 * s
            x = W // 2 + (k - 1) * 26
            d.ellipse([x - r, dy - r, x + r, dy + r], fill=mix(BG, accent, 0.3 + 0.7 * s))
        save(img, os.path.join(p1, f"{i:03d}.png"))

    with open(os.path.join(tmp, "desc.txt"), "w", newline="\n") as f:
        f.write(f"{W} {H} {a.fps}\n")
        f.write("p 1 0 part0\n")
        f.write("p 0 0 part1\n")

    os.makedirs(os.path.dirname(os.path.abspath(a.out)), exist_ok=True)
    with zipfile.ZipFile(a.out, "w", zipfile.ZIP_STORED) as z:
        z.write(os.path.join(tmp, "desc.txt"), "desc.txt")
        for part in ("part0", "part1"):
            for fn in sorted(os.listdir(os.path.join(tmp, part))):
                z.write(os.path.join(tmp, part, fn), f"{part}/{fn}")
    # also export a preview of the final frame
    shutil.copy(os.path.join(p1, "000.png"), os.path.splitext(a.out)[0] + "_preview.png")
    shutil.rmtree(tmp)
    print(f"wrote {a.out}")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("out")
    ap.add_argument("--name", default="XS15")
    ap.add_argument("--sub", default="lineage")
    ap.add_argument("--accent", default="3ddc84")
    ap.add_argument("--fps", type=int, default=24)
    build(ap.parse_args())
