#!/usr/bin/env python3
"""Generate the Folder app icon: minimal folder-with-medical-cross glyph,
mint on a porcelain gradient, glyph roughly 70% of the tile."""

from PIL import Image, ImageDraw

SIZE = 1024
SS = 4  # supersample for smooth edges
W = SIZE * SS

MINT = (95, 181, 154)
MINT_DEEP = (61, 139, 115)
PORCELAIN_TOP = (248, 250, 248)
PORCELAIN_BOTTOM = (225, 238, 231)
WHITE = (255, 255, 255)


def vertical_gradient(size, top, bottom):
    img = Image.new("RGB", (size, size))
    px = img.load()
    for y in range(size):
        t = y / (size - 1)
        r = int(top[0] + (bottom[0] - top[0]) * t)
        g = int(top[1] + (bottom[1] - top[1]) * t)
        b = int(top[2] + (bottom[2] - top[2]) * t)
        for x in range(size):
            px[x, y] = (r, g, b)
    return img


def rounded_rect(draw, box, radius, fill):
    draw.rounded_rectangle(box, radius=radius, fill=fill)


def main():
    img = vertical_gradient(W, PORCELAIN_TOP, PORCELAIN_BOTTOM).convert("RGBA")
    draw = ImageDraw.Draw(img)

    # Glyph occupies ~70% of the tile.
    glyph = 0.70 * W
    gx0 = (W - glyph) / 2
    gy0 = (W - glyph) / 2 + 0.015 * W  # slight optical lowering
    gx1 = gx0 + glyph
    gy1 = gy0 + glyph

    # Folder body proportions inside the glyph box.
    body_top = gy0 + glyph * 0.18
    tab_w = glyph * 0.42
    tab_h = glyph * 0.16
    radius = glyph * 0.10

    # Folder tab (drawn first, behind the body).
    mint_grad_tab = (max(MINT[0] - 12, 0), max(MINT[1] - 12, 0), max(MINT[2] - 12, 0))
    rounded_rect(draw,
                 (gx0, body_top - tab_h * 0.72, gx0 + tab_w, body_top + radius * 2),
                 radius=radius * 0.8, fill=mint_grad_tab)

    # Folder body: vertical mint gradient via layered rects.
    body_box = (gx0, body_top, gx1, gy1)
    body_h = gy1 - body_top
    steps = 200
    body = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    bdraw = ImageDraw.Draw(body)
    for i in range(steps):
        t = i / (steps - 1)
        r = int(MINT[0] + (MINT_DEEP[0] - MINT[0]) * t)
        g = int(MINT[1] + (MINT_DEEP[1] - MINT[1]) * t)
        b = int(MINT[2] + (MINT_DEEP[2] - MINT[2]) * t)
        y_a = body_top + body_h * i / steps
        y_b = body_top + body_h * (i + 1) / steps + 2
        bdraw.rectangle((gx0, y_a, gx1, y_b), fill=(r, g, b, 255))
    # Mask to rounded shape.
    mask = Image.new("L", (W, W), 0)
    mdraw = ImageDraw.Draw(mask)
    mdraw.rounded_rectangle(body_box, radius=radius, fill=255)
    img.paste(body, (0, 0), mask)

    # Subtle top highlight strip on the body.
    hi = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    hidraw = ImageDraw.Draw(hi)
    hidraw.rounded_rectangle(
        (gx0, body_top, gx1, body_top + body_h * 0.30),
        radius=radius, fill=(255, 255, 255, 26))
    img = Image.alpha_composite(img, hi)
    draw = ImageDraw.Draw(img)

    # Medical cross, centered in the folder body, in white.
    cx = (gx0 + gx1) / 2
    cy = body_top + body_h * 0.55
    cross_len = glyph * 0.40
    cross_thick = glyph * 0.14
    cr = cross_thick * 0.32
    rounded_rect(draw,
                 (cx - cross_len / 2, cy - cross_thick / 2,
                  cx + cross_len / 2, cy + cross_thick / 2),
                 radius=cr, fill=WHITE)
    rounded_rect(draw,
                 (cx - cross_thick / 2, cy - cross_len / 2,
                  cx + cross_thick / 2, cy + cross_len / 2),
                 radius=cr, fill=WHITE)

    out = img.convert("RGB").resize((SIZE, SIZE), Image.LANCZOS)
    out.save("Folder/Assets.xcassets/AppIcon.appiconset/AppIcon.png", "PNG")
    print("Wrote Folder/Assets.xcassets/AppIcon.appiconset/AppIcon.png")


if __name__ == "__main__":
    main()
