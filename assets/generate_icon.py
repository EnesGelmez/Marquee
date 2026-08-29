"""
Marquee app icon generator — 1024x1024 px
Design: cinematic dark background + film strip + marquee lights + bold 'M'
"""
from PIL import Image, ImageDraw, ImageFont
import math, os

SIZE = 1024

BG          = (24, 24, 31)       # #18181F — app dark background
STRIP_BG    = (19, 19, 25)       # slightly darker film strip band
PERF        = (30, 30, 40)       # perforation holes
ACCENT      = (157, 141, 248)    # #9D8DF8 — lavender accent
ACCENT_DIM  = (90, 78, 160)      # dimmer bulbs
ACCENT_GLOW = (200, 190, 255)    # bright bulbs

img  = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
draw = ImageDraw.Draw(img)

# ── 1. Rounded background ─────────────────────────────────────────────────
CORNER = 230  # iOS-style ~22%
draw.rounded_rectangle([0, 0, SIZE-1, SIZE-1], radius=CORNER, fill=BG)

# ── 2. Horizontal film strip band ─────────────────────────────────────────
BAND_H = 310
band_y0 = SIZE // 2 - BAND_H // 2
band_y1 = SIZE // 2 + BAND_H // 2
draw.rectangle([0, band_y0, SIZE, band_y1], fill=STRIP_BG)

# Thin divider lines at top and bottom of band
LINE_COLOR = (40, 40, 55)
draw.rectangle([0, band_y0,     SIZE, band_y0 + 3],  fill=LINE_COLOR)
draw.rectangle([0, band_y1 - 3, SIZE, band_y1],      fill=LINE_COLOR)

# ── 3. Film perforations (left & right) ───────────────────────────────────
PERF_W, PERF_H = 42, 62
PERF_GAP       = 24
PERF_MARGIN    = 28
PERF_RADIUS    = 10

perf_count  = 3
total_perfs = perf_count * (PERF_H + PERF_GAP) - PERF_GAP
perf_start  = SIZE // 2 - total_perfs // 2

for i in range(perf_count):
    py = perf_start + i * (PERF_H + PERF_GAP)
    draw.rounded_rectangle(
        [PERF_MARGIN, py, PERF_MARGIN + PERF_W, py + PERF_H],
        radius=PERF_RADIUS, fill=PERF,
    )
    draw.rounded_rectangle(
        [SIZE - PERF_MARGIN - PERF_W, py, SIZE - PERF_MARGIN, py + PERF_H],
        radius=PERF_RADIUS, fill=PERF,
    )

# ── 4. Marquee bulb rows (above & below band) ─────────────────────────────
BULB_R     = 14
BULB_COUNT = 16
BULB_GAP   = (SIZE - 2 * 80) / (BULB_COUNT - 1)
BULB_ABOVE = band_y0 - 44
BULB_BELOW = band_y1 + 44

for i in range(BULB_COUNT):
    bx = 80 + int(i * BULB_GAP)
    for by in [BULB_ABOVE, BULB_BELOW]:
        # Alternate bright / dim for realistic marquee look
        color = ACCENT_GLOW if i % 2 == 0 else ACCENT_DIM
        # Glow halo
        halo_r = BULB_R + 8
        draw.ellipse(
            [bx - halo_r, by - halo_r, bx + halo_r, by + halo_r],
            fill=(*color[:3], 40),
        )
        # Bulb
        draw.ellipse(
            [bx - BULB_R, by - BULB_R, bx + BULB_R, by + BULB_R],
            fill=color,
        )

# ── 5. Letter 'M' ─────────────────────────────────────────────────────────
font_paths = [
    '/System/Library/Fonts/Helvetica.ttc',
    '/System/Library/Fonts/HelveticaNeue.ttc',
    '/Library/Fonts/Arial Bold.ttf',
]
font = None
for fp in font_paths:
    if os.path.exists(fp):
        try:
            font = ImageFont.truetype(fp, 520)
            break
        except Exception:
            pass

if font is None:
    font = ImageFont.load_default()

# Centre the glyph precisely
bbox = draw.textbbox((0, 0), 'M', font=font)
tw = bbox[2] - bbox[0]
th = bbox[3] - bbox[1]
tx = (SIZE - tw) // 2 - bbox[0]
ty = (SIZE - th) // 2 - bbox[1] + 10

# Subtle glow behind M
glow_layer = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
gd = ImageDraw.Draw(glow_layer)
for spread in range(40, 0, -8):
    alpha = int(80 * (1 - spread / 40))
    gd.text((tx, ty), 'M', fill=(*ACCENT, alpha), font=font)
img = Image.alpha_composite(img, glow_layer)
draw = ImageDraw.Draw(img)

# Main M in lavender
draw.text((tx, ty), 'M', fill=ACCENT, font=font)

# ── 6. Save ───────────────────────────────────────────────────────────────
out_path = os.path.join(os.path.dirname(__file__), 'icon_1024.png')
# Convert to RGB (iOS doesn't allow transparency in app icons)
final = Image.new('RGB', (SIZE, SIZE), BG)
final.paste(img, mask=img.split()[3])
final.save(out_path, 'PNG', optimize=True)
print(f'Saved → {out_path}')
