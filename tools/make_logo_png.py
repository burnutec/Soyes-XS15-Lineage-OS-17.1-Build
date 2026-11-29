#!/usr/bin/env python3
"""
make_logo_png.py - draws an original 480x640 power-on logo (static, shown by
the bootloader before the kernel starts). Feed the PNG to mtk_logo.py as
image 00 (and 01 if you want the kernel logo to match).

  make_logo_png.py 00.png [--name XS15] [--accent 3ddc84]
"""
import argparse
import os

from PIL import Image, ImageDraw, ImageFont

W, H = 480, 640


def font(size):
    for f in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
              "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
              "/System/Library/Fonts/Helvetica.ttc",
              "C:/Windows/Fonts/arialbd.ttf"):
        if os.path.exists(f):
            return ImageFont.truetype(f, size)
    return ImageFont.load_default()


ap = argparse.ArgumentParser()
ap.add_argument("out")
ap.add_argument("--name", default="XS15")
ap.add_argument("--accent", default="3ddc84")
a = ap.parse_args()
acc = tuple(int(a.accent[i:i + 2], 16) for i in (0, 2, 4))

img = Image.new("RGB", (W, H), (8, 8, 10))
d = ImageDraw.Draw(img)
f = font(64)
cy = H // 2
bb = d.textbbox((0, 0), a.name, font=f)
d.text(((W - (bb[2] - bb[0])) // 2, cy - 14 - (bb[3] - bb[1])), a.name, font=f, fill=(240, 240, 240))
d.rectangle([W // 2 - 150, cy + 6, W // 2 + 150, cy + 8], fill=acc)
img.save(a.out)
print(f"wrote {a.out}")
