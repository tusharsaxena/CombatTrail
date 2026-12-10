#!/usr/bin/env python3
"""tools/make_logo.py — regenerates Combat Trail's shipped logo textures (layout-§4).

The artwork is media/logos/combattrail.logo.png (2000x2000, the editable source; .pkgmeta keeps it,
and the .jpg render beside it, out of the package). This script only resizes it, with layout-§4's
fixed recipe (RGBA, LANCZOS, uncompressed TGA), into the two files the game loads:

- media/logos/combattrail.logo.tga      300x300, the settings landing page (options-ui-§5)
- media/logos/combattrail.logo.128.tga  128x128, the TOC IconTexture, the minimap button and the
                                        broker icon (uncompressed 32-bit, TGA type 2)

Run from the repo root after the .png changes: python3 tools/make_logo.py. Needs Pillow.
"""

import os

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
LOGOS = os.path.join(HERE, "..", "media", "logos")
SRC = os.path.join(LOGOS, "combattrail.logo.png")


def main():
    src = Image.open(SRC).convert("RGBA")
    for name, size in (("combattrail.logo.tga", 300), ("combattrail.logo.128.tga", 128)):
        src.resize((size, size), Image.LANCZOS).save(os.path.join(LOGOS, name), format="TGA")


if __name__ == "__main__":
    main()
