"""Make the white copies of the rounded border art, for Border Color.

The client tints a texture by multiplying it, and gold has almost no blue, so
a blue tint over the gold art comes out nearly black. The white copies keep
the same shape and shadow: the gold stroke becomes white, the dark shadow
stays dark, and the alpha is untouched. A tint then shows in its own colour.

The stroke is a single gold (red 232 or 248) over a near-black shadow, so the
red channel alone tells them apart. Each pixel's grey is its red over the
stroke's red.

Run from the repository root, with Pillow (used only to read the BLP files):
    python3 tools/grey-border.py
"""

import struct
import sys
from pathlib import Path

from PIL import Image

FOLDER = Path("FruitPlates/Media/Textures/Statusbars")
# The stroke's red in each file. If the art ever changes, this stops the
# script rather than scale the copies from a red that is not the stroke's.
STROKE_RED = {"RoundedHealthBorder": 232, "RoundedCastBorder": 248}


def white_copy(name, image):
    rgba = image.convert("RGBA")
    width, height = rgba.size
    pixels = [rgba.getpixel((x, y)) for y in range(height) for x in range(width)]

    stroke = max(r for r, _, _, a in pixels if a >= 250)
    if stroke != STROKE_RED[name]:
        raise SystemExit(f"{name}: the stroke's red is {stroke}, not {STROKE_RED[name]}; check the art")
    out = []
    for r, _, _, a in pixels:
        grey = min(255, round(r * 255 / stroke))
        out.append((grey, grey, grey, a))
    return width, height, out


def write_tga(path, width, height, pixels):
    # Same layout as the addon's other TGA: uncompressed, 32 bits, 8 alpha
    # bits, rows stored bottom to top.
    header = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, width, height, 32, 8)
    body = bytearray()
    for y in range(height - 1, -1, -1):
        for x in range(width):
            r, g, b, a = pixels[y * width + x]
            body += bytes((b, g, r, a))
    path.write_bytes(header + body)


def main():
    for name in STROKE_RED:
        source = FOLDER / (name + ".blp")
        target = FOLDER / (name + "White.tga")
        width, height, pixels = white_copy(name, Image.open(source))
        write_tga(target, width, height, pixels)
        print(target)
    return 0


if __name__ == "__main__":
    sys.exit(main())
