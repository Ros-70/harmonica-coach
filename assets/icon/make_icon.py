"""Draws an original, simple flat-icon-style harmonica, for the app's
launcher icon. Hand-drawn with PIL (no external artwork / no network
fetch), to sidestep any licensing uncertainty about a downloaded image —
see BUILD_LOG.md's decisions log for why.

Produces, at 1024x1024:
- foreground.png  (transparent background, for the Android adaptive icon)
- background.png  (solid color layer, for the Android adaptive icon)
- icon_flat.png   (harmonica on its background, flattened, for the
                   legacy/round icon and as a one-file fallback)
"""

from PIL import Image, ImageDraw

SIZE = 1024
OUT_DIR = "/tmp/claude-0/-home-user-harmonica-coach/1086d22c-f4d1-5e2d-90d1-410dc2bc8a66/scratchpad/icon"

# Palette matched to the app's own default "Brass" seed color
# (0xFF8A5A3B, see lib/app/color_palettes.dart) plus metallic greys.
BACKGROUND = (250, 240, 227, 255)  # warm cream, complements brass
BODY_MAIN = (138, 90, 59, 255)  # brass (same as the app's seed color)
BODY_LIGHT = (173, 123, 89, 255)  # highlight stripe on the body
PLATE = (214, 219, 223, 255)  # cool silver comb plate
PLATE_SHADOW = (168, 174, 180, 255)
HOLE = (46, 42, 40, 255)  # near-black hole openings
OUTLINE = (74, 48, 32, 255)


def rounded_rect(draw, box, radius, fill, outline=None, width=0):
    draw.rounded_rectangle(box, radius=radius, fill=fill, outline=outline, width=width)


def draw_harmonica(draw, cx, cy, w, h):
    """Draws a simple front-on harmonica centered at (cx, cy)."""
    left = cx - w / 2
    right = cx + w / 2
    top = cy - h / 2
    bottom = cy + h / 2
    body_radius = h * 0.22

    # Main brass body.
    rounded_rect(
        draw,
        [left, top, right, bottom],
        body_radius,
        fill=BODY_MAIN,
        outline=OUTLINE,
        width=max(4, int(h * 0.03)),
    )

    # A lighter horizontal highlight stripe through the middle, to read
    # as a metallic/rounded body rather than a flat block.
    stripe_h = h * 0.14
    draw.rounded_rectangle(
        [left + h * 0.1, cy - stripe_h / 2, right - h * 0.1, cy + stripe_h / 2],
        radius=stripe_h / 2,
        fill=BODY_LIGHT,
    )

    # Top comb plate (silver), inset slightly from the body's edges.
    plate_inset = w * 0.04
    plate_h = h * 0.30
    plate_top = top + h * 0.06
    rounded_rect(
        draw,
        [left + plate_inset, plate_top, right - plate_inset, plate_top + plate_h],
        plate_h * 0.3,
        fill=PLATE,
        outline=PLATE_SHADOW,
        width=max(3, int(h * 0.015)),
    )

    # The row of holes along the top plate — the harmonica's most
    # recognisable feature.
    hole_count = 10
    plate_left = left + plate_inset
    plate_right = right - plate_inset
    plate_width = plate_right - plate_left
    margin = plate_width * 0.045
    usable_width = plate_width - 2 * margin
    hole_w = usable_width / hole_count * 0.62
    gap = (usable_width - hole_w * hole_count) / (hole_count - 1)
    hole_h = plate_h * 0.62
    hole_top = plate_top + (plate_h - hole_h) / 2
    x = plate_left + margin
    for _ in range(hole_count):
        rounded_rect(
            draw,
            [x, hole_top, x + hole_w, hole_top + hole_h],
            hole_w * 0.3,
            fill=HOLE,
        )
        x += hole_w + gap

    # Bottom cover plate (silver), plain — mirrors the top plate's metal
    # look without repeating the holes (keeps the icon legible at small
    # sizes rather than busy).
    bottom_plate_top = bottom - h * 0.06 - plate_h
    rounded_rect(
        draw,
        [
            left + plate_inset,
            bottom_plate_top,
            right - plate_inset,
            bottom_plate_top + plate_h,
        ],
        plate_h * 0.3,
        fill=PLATE,
        outline=PLATE_SHADOW,
        width=max(3, int(h * 0.015)),
    )


def main():
    # --- Foreground (transparent background, for the adaptive icon) ---
    fg = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(fg)
    # Android's adaptive-icon XML additionally insets this drawable by
    # 16% per side on top of whatever padding is baked in here, so this
    # is drawn larger than it will ultimately appear — otherwise the two
    # paddings stack and the harmonica reads as too small/timid on a
    # real home screen.
    draw_harmonica(draw, SIZE / 2, SIZE / 2, w=SIZE * 0.86, h=SIZE * 0.42)
    fg.save(f"{OUT_DIR}/foreground.png")

    # --- Background (solid layer, for the adaptive icon) ---
    bg = Image.new("RGBA", (SIZE, SIZE), BACKGROUND)
    bg.save(f"{OUT_DIR}/background.png")

    # --- Flattened icon (for the legacy/round icon and as a fallback) ---
    flat = Image.new("RGBA", (SIZE, SIZE), BACKGROUND)
    draw = ImageDraw.Draw(flat)
    draw_harmonica(draw, SIZE / 2, SIZE / 2, w=SIZE * 0.78, h=SIZE * 0.38)
    flat.save(f"{OUT_DIR}/icon_flat.png")


if __name__ == "__main__":
    main()
