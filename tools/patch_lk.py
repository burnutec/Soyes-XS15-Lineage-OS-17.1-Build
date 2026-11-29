#!/usr/bin/env python3
"""
patch_lk.py - fixes the Soyes XS15 bootloader (lk.bin) text for the small panel.

The panel shows only columns 60-419 of the 480-wide framebuffer, so the stock
boot menu ("[Recovery    Mode]  <<==" etc.) is cut off at the left edge. This
rewrites those strings indented by 8 spaces so they land on the visible glass,
and blanks the "Orange State" unlocked-bootloader warning (first byte -> NUL,
so lk prints an empty string; the 5 s delay stays).

Only text is changed, every string keeps its exact length, code is untouched.
lk.bin has no signature on this phone (the preloader does not verify it).

Usage:
  patch_lk.py lk.bin lk_xs15.bin
Flash:
  fastboot flash lk lk_xs15.bin      (or SP Flash Tool, partition "lk")
Keep your stock lk.bin: SP Flash Tool can always put it back.
"""
import sys

PATCHES = [
    (b' => FASTBOOT mode...\n',
     b'        FASTBOOT    \n'),
    (b'Orange State\n\n',
     b'\x00range State\n\n'),
    (b"Your device has been unlocked and can't be trusted\n",
     b"\x00our device has been unlocked and can't be trusted\n"),
    (b'Your device will boot in 5 seconds\n',
     b'\x00our device will boot in 5 seconds\n'),
    (b'Select Boot Mode:\n[VOLUME_UP to select.  VOLUME_DOWN is OK.]\n\n',
     b'        Boot Mode\n        Vol+ = select   Vol- = OK         \n\n'),
    (b'[Recovery    Mode]         <<==\n',
     b'        Recovery          <==  \n'),
    (b'[Fastboot    Mode]             \n',
     b'        Fastboot               \n'),
    (b'[Normal      Boot]             \n',
     b'        Normal boot            \n'),
    (b'[Recovery    Mode]             \n',
     b'        Recovery               \n'),
    (b'[Fastboot    Mode]         <<==\n',
     b'        Fastboot          <==  \n'),
    (b'[Normal      Boot]         <<==\n',
     b'        Normal boot       <==  \n'),
]

# sha1 of the XS15 stock lk.bin this was made from, and of the result
STOCK_SHA1 = "3266ef35620367fbf756ce43beed959abb54bfb3"
PATCHED_SHA1 = "69326b5bb2749b1e0b42eef71de88a50e6639377"


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    import hashlib
    data = bytearray(open(sys.argv[1], "rb").read())
    sha = hashlib.sha1(data).hexdigest()
    if sha == PATCHED_SHA1:
        sys.exit("this lk.bin is already patched")
    if sha != STOCK_SHA1:
        print("note: not the exact XS15 stock lk.bin I know; patching by string match")

    done = 0
    for old, new in PATCHES:
        assert len(old) == len(new)
        # match the whole C string (preceded by NUL) so substrings can't hit
        pos = data.find(b"\x00" + old + b"\x00")
        if pos < 0:
            print(f"  not found, skipped: {old[:40]!r}")
            continue
        if data.find(b"\x00" + old + b"\x00", pos + 1) >= 0:
            sys.exit(f"found more than once, refusing: {old[:40]!r}")
        data[pos + 1:pos + 1 + len(old)] = new
        done += 1

    if done == 0:
        sys.exit("nothing patched - this does not look like an XS15 lk.bin")
    open(sys.argv[2], "wb").write(data)
    sha = hashlib.sha1(data).hexdigest()
    print(f"{done}/{len(PATCHES)} strings patched -> {sys.argv[2]}")
    print("matches the tested XS15 lk" if sha == PATCHED_SHA1 else "sha1 " + sha)


if __name__ == "__main__":
    main()
