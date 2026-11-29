#!/usr/bin/env python3
"""
mtk_logo.py - unpack / repack MediaTek logo.bin (power-on logo, charging
screens) for the Soyes XS15 (480x640).

Layout of logo.bin:
  [512 B MTK header]  magic 88 16 88 58, u32 payload size, name "LOGO", 0xFF pad
  [payload]
     u32 count
     u32 payload_size
     u32 offset[count]        (relative to payload start)
     zlib blob[count]         (each = one raw framebuffer image)

Image 0 is the bootloader power-on logo, image 1 is usually the kernel logo
(shown before the boot animation); the rest are charging / battery frames.

Usage:
  mtk_logo.py unpack logo.bin outdir [--format bgra|rgba|rgb565] [--size 480x640]
  mtk_logo.py repack outdir new_logo.bin [--format ...] [--size ...]

Unpack writes NN.png plus NN.raw (originals). Repack takes NN.png if present,
otherwise NN.raw, so you can replace just the frames you care about.
Images whose size doesn't match WxH (small battery digits etc.) are kept raw.

If unpacked PNGs look scrambled: wrong --format. If they look sheared or
rotated: panel is drawn rotated, use --rotate 90/180/270.
"""
import argparse
import os
import struct
import sys
import zlib

from PIL import Image

MAGIC = b"\x88\x16\x88\x58"
HDR = 512
BPP = {"bgra": 4, "rgba": 4, "rgb565": 2}


def parse_size(s):
    w, h = s.lower().split("x")
    return int(w), int(h)


def raw_to_img(raw, fmt, w, h):
    if fmt == "rgb565":
        return Image.frombytes("RGB", (w, h), raw, "raw", "BGR;16")
    if fmt == "bgra":
        return Image.frombytes("RGBA", (w, h), raw, "raw", "BGRA").convert("RGB")
    return Image.frombytes("RGBA", (w, h), raw, "raw", "RGBA").convert("RGB")


def img_to_raw(img, fmt):
    img = img.convert("RGB")
    if fmt == "rgb565":
        return img.tobytes("raw", "BGR;16")
    rgba = img.convert("RGBA")
    if fmt == "bgra":
        return rgba.tobytes("raw", "BGRA")
    return rgba.tobytes("raw", "RGBA")


def unpack(args):
    data = open(args.logo, "rb").read()
    if data[:4] != MAGIC:
        sys.exit("Not an MTK image (bad magic). Is this really the logo partition?")
    name = data[8:40].split(b"\0")[0].decode(errors="replace")
    payload = data[HDR:]
    count, psize = struct.unpack_from("<II", payload, 0)
    offs = list(struct.unpack_from("<%dI" % count, payload, 8))
    ends = offs[1:] + [psize]
    w, h = parse_size(args.size)
    os.makedirs(args.outdir, exist_ok=True)
    print(f"header name={name!r}  images={count}")
    for i, (a, b) in enumerate(zip(offs, ends)):
        raw = zlib.decompress(payload[a:b])
        open(os.path.join(args.outdir, f"{i:02d}.raw"), "wb").write(raw)
        note = "raw only"
        if len(raw) == w * h * BPP[args.format]:
            img = raw_to_img(raw, args.format, w, h)
            if args.rotate:
                img = img.rotate(-args.rotate, expand=True)
            img.save(os.path.join(args.outdir, f"{i:02d}.png"))
            note = "png"
        print(f"  {i:02d}: {len(raw):>8} bytes  {note}")
    open(os.path.join(args.outdir, "header.bin"), "wb").write(data[:HDR])


def repack(args):
    hdr_path = os.path.join(args.outdir, "header.bin")
    raws = sorted(f for f in os.listdir(args.outdir) if f.endswith(".raw"))
    if not raws:
        sys.exit("No NN.raw files - unpack the stock logo.bin first.")
    w, h = parse_size(args.size)
    blobs = []
    for r in raws:
        idx = r[:-4]
        png = os.path.join(args.outdir, idx + ".png")
        raw = open(os.path.join(args.outdir, r), "rb").read()
        if os.path.exists(png):
            img = Image.open(png)
            if args.rotate:
                img = img.rotate(args.rotate, expand=True)
            if img.size != (w, h):
                img = img.resize((w, h), Image.LANCZOS)
            new = img_to_raw(img, args.format)
            if len(raw) == len(new) and img_to_raw(raw_to_img(raw, args.format, w, h), args.format) == new:
                pass  # PNG untouched since unpack -> keep original bytes exactly
            elif len(new) == len(raw):
                raw = new
            else:
                print(f"  {idx}: png size mismatch, keeping original")
        blobs.append(zlib.compress(raw, 9))

    count = len(blobs)
    table = 8 + 4 * count
    offs, pos = [], table
    for b in blobs:
        offs.append(pos)
        pos += len(b)
    payload = struct.pack("<II", count, pos) + struct.pack("<%dI" % count, *offs) + b"".join(blobs)

    if os.path.exists(hdr_path):
        hdr = bytearray(open(hdr_path, "rb").read())
    else:
        hdr = bytearray(b"\xff" * HDR)
        hdr[0:4] = MAGIC
        hdr[8:40] = b"LOGO".ljust(32, b"\0")
    struct.pack_into("<I", hdr, 4, len(payload))
    out = bytes(hdr) + payload
    open(args.out, "wb").write(out)
    print(f"wrote {args.out}: {count} images, {len(out)} bytes")
    print("Check it fits the logo partition size in the scatter file before flashing!")


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    for name, fn, a1, a2 in (("unpack", unpack, "logo", "outdir"), ("repack", repack, "outdir", "out")):
        s = sub.add_parser(name)
        s.add_argument(a1)
        s.add_argument(a2)
        s.add_argument("--format", choices=BPP, default="bgra")
        s.add_argument("--size", default="480x640")
        s.add_argument("--rotate", type=int, choices=(0, 90, 180, 270), default=0)
        s.set_defaults(fn=fn)
    a = p.parse_args()
    a.fn(a)


if __name__ == "__main__":
    main()
