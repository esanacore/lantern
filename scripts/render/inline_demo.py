#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Embed the rendered images in demo.html as data URIs.

demo.html has to work as a single file, even when someone downloads only that
file. Every image in it carries data-render="NAME.png"; this script rewrites
the src (or href, for SVG <image>) of each one with the current render from
docs/images/ as a base64 data URI.

Usage, from the repository root:
    python3 scripts/render/inline_demo.py           # rewrite demo.html
    python3 scripts/render/inline_demo.py --check   # exit 1 if it is stale

render_images.mjs runs this after every render.
"""

import base64
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEMO = os.path.join(ROOT, "demo.html")
IMAGES = os.path.join(ROOT, "docs", "images")

# A tag with data-render="X" followed (anywhere inside the same tag) by src= or href=
TAG = re.compile(r'(<(?:img|image)\b[^>]*?\bdata-render="([^"]+)"[^>]*?\b(?:src|href)=")([^"]*)(")', re.S)


def data_uri(name):
    path = os.path.join(IMAGES, name)
    if not os.path.isfile(path):
        sys.exit("demo.html wants docs/images/%s, which does not exist" % name)
    with open(path, "rb") as f:
        return "data:image/png;base64," + base64.b64encode(f.read()).decode("ascii")


def main():
    check = "--check" in sys.argv
    with open(DEMO, encoding="utf-8") as f:
        html = f.read()
    names = TAG.findall(html)
    if not names:
        sys.exit("demo.html has no data-render images")
    new = TAG.sub(lambda m: m.group(1) + data_uri(m.group(2)) + m.group(4), html)
    if check:
        if new != html:
            print("demo.html images are out of date; run python3 scripts/render/inline_demo.py")
            sys.exit(1)
        print("demo.html embeds the current renders (%d images)" % len(names))
        return
    with open(DEMO, "w", encoding="utf-8", newline="") as f:
        f.write(new)
    print("embedded %d renders in demo.html" % len(names))


if __name__ == "__main__":
    main()
