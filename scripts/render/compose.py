#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Compose the captioned images for the README from raw renders.

Called by render_images.mjs:  python3 compose.py BUILD_DIR OUT_DIR MODEL_REV
Writes OUT_DIR/poses.png and OUT_DIR/parts.png.
"""

import os
import sys

from PIL import Image, ImageDraw, ImageFont

BUILD, OUT, REV = sys.argv[1], sys.argv[2], sys.argv[3]
INK = (29, 31, 33)
MUTED = (93, 97, 102)
PAPER = (244, 242, 238, 255)  # matches BG in render_images.mjs


def font(size, bold=False):
    names = ["DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"]
    for d in ["/usr/share/fonts/truetype/dejavu", "/usr/share/fonts/dejavu", "C:/Windows/Fonts"]:
        for n in names:
            p = os.path.join(d, n)
            if os.path.exists(p):
                return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def crop(img, margin=28):
    """Crop to everything that is not the paper color, plus a margin."""
    rgb = img.convert("RGB")
    bg = Image.new("RGB", rgb.size, PAPER[:3])
    from PIL import ImageChops
    diff = ImageChops.difference(rgb, bg).convert("L").point(lambda v: 255 if v > 6 else 0)
    box = diff.getbbox()
    if not box:
        return img
    l, t, r, b = box
    return img.crop((max(0, l - margin), max(0, t - margin), min(img.width, r + margin), min(img.height, b + margin)))


def load(name):
    return Image.open(os.path.join(BUILD, name)).convert("RGBA")


def caption_block(img, title, sub, width):
    """Return img with a title and subtitle under it, on transparent ground."""
    pad = 18
    t_font, s_font = font(30, True), font(22)
    h = img.height + pad + 36 + 30 + pad
    out = Image.new("RGBA", (width, h), PAPER)
    out.paste(img, ((width - img.width) // 2, 0), img)
    d = ImageDraw.Draw(out)
    y = img.height + pad
    d.text((width // 2, y), title, font=t_font, fill=INK, anchor="ma")
    d.text((width // 2, y + 40), sub, font=s_font, fill=MUTED, anchor="ma")
    return out


# Hero and exploded: cropped to content
for name in ("hero", "exploded"):
    crop(load(name + "_raw.png"), 40).convert("RGB").save(os.path.join(OUT, name + ".png"), optimize=True)
    print("compose docs/images/%s.png" % name)

# Both resting poses side by side
a = crop(load("pose_a.png"))
b = crop(load("pose_b.png"))
w = max(a.width, b.width)
ca = caption_block(a, "Lands one way", "tail behind, paddle flat on one face", w)
cb = caption_block(b, "Lands the other way", "tail in front, paddle flat on its other face", w)
gap = 40
poses = Image.new("RGBA", (ca.width + cb.width + gap, max(ca.height, cb.height)), PAPER)
poses.paste(ca, (0, 0), ca)
poses.paste(cb, (ca.width + gap, 0), cb)
poses.convert("RGB").save(os.path.join(OUT, "poses.png"), optimize=True)
print("compose docs/images/poses.png")

# Parts gallery, 3 x 2
tiles = [
    ("wheel", "Wheel", "TPU 95A, print 2"),
    ("body_tube", "Body tube", "ASA"),
    ("end_cap", "End cap", "ASA, print 2"),
    ("tail_collar", "Tail collar", "ASA"),
    ("tail_boom", "Tail boom", "ASA"),
    ("paddle_half", "Coil paddle half", "ASA, print 2, bond face to face"),
]
raw = [crop(load("tile_%s.png" % k), 20) for k, _, _ in tiles]
tw = max(im.width for im in raw)
th = max(im.height for im in raw)
imgs = []
for im in raw:  # center each crop in a common cell so the grid lines up
    cell = Image.new("RGBA", (tw, th), PAPER)
    cell.paste(im, ((tw - im.width) // 2, (th - im.height) // 2), im)
    imgs.append(cell)
cells = [caption_block(im, t, s, tw) for im, (_, t, s) in zip(imgs, tiles)]
ch = max(c.height for c in cells)
gx, gy = 24, 28
grid = Image.new("RGBA", (3 * tw + 2 * gx, 2 * ch + gy), PAPER)
for n, c in enumerate(cells):
    grid.paste(c, ((n % 3) * (tw + gx), (n // 3) * (ch + gy)), c)
grid.convert("RGB").save(os.path.join(OUT, "parts.png"), optimize=True)
print("compose docs/images/parts.png (model %s)" % REV)
