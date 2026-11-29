"""The Auras minimap icon: an aura tile with its time running out under a timer sweep.

Run from the addon folder: python -B .dev/make_icon.py media/Auras-Icon.tga [preview folder]
(Pillow). It writes a 64x64 32-bit TGA, as the 1.12 client reads; with a
preview folder, two enlarged PNGs to look at. The look is ActionBars': a dark
round backdrop and the addons' orange."""
import sys
from PIL import Image, ImageDraw, ImageFilter

S = 256  # drawn at 4x, saved at 64x64
img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
d = ImageDraw.Draw(img)
d.ellipse((6, 6, S - 6, S - 6), fill=(12, 10, 8, 235))

ORANGE, ORANGE_HI = (255, 158, 56), (255, 214, 150)
BOX = (62, 62, 194, 194)
d.rounded_rectangle((BOX[0] - 5, BOX[1] - 5, BOX[2] + 5, BOX[3] + 5), radius=16, fill=(0, 0, 0, 255))
d.rounded_rectangle(BOX, radius=12, fill=ORANGE)
d.rounded_rectangle((BOX[0] + 10, BOX[1] + 10, BOX[2] - 10, BOX[1] + 30), radius=8, fill=ORANGE_HI)  # top shine
# The timer: a dark sweep over the part of the time that has run (from twelve o'clock, clockwise).
sweep = Image.new("RGBA", (S, S), (0, 0, 0, 0))
ImageDraw.Draw(sweep).pieslice((BOX[0] - 40, BOX[1] - 40, BOX[2] + 40, BOX[3] + 40), -90, 30, fill=(0, 0, 0, 170))
clip = Image.new("L", (S, S), 0)
ImageDraw.Draw(clip).rounded_rectangle(BOX, radius=12, fill=255)
sweep.putalpha(Image.composite(sweep.getchannel("A"), Image.new("L", (S, S), 0), clip))
img = Image.alpha_composite(img, sweep)
# The sweep's bright edge, from the middle to twelve o'clock.
cx, cy = (BOX[0] + BOX[2]) // 2, (BOX[1] + BOX[3]) // 2
ImageDraw.Draw(img).line((cx, cy, cx, BOX[1] + 2), fill=ORANGE_HI, width=6)

# A soft glow round the tile, kept inside the round backdrop.
glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
ImageDraw.Draw(glow).rounded_rectangle((BOX[0] - 12, BOX[1] - 12, BOX[2] + 12, BOX[3] + 12), radius=20,
                                       fill=(255, 158, 56, 110))
out = Image.alpha_composite(glow.filter(ImageFilter.GaussianBlur(10)), img)
mask = Image.new("L", (S, S), 0)
ImageDraw.Draw(mask).ellipse((6, 6, S - 6, S - 6), fill=255)
out.putalpha(Image.composite(out.getchannel("A"), Image.new("L", (S, S), 0), mask))

small = out.resize((64, 64), Image.LANCZOS)
small.save(sys.argv[1])
if len(sys.argv) < 3:
    sys.exit()
from pathlib import Path
out_dir = Path(sys.argv[2])
small.resize((256, 256), Image.NEAREST).save(out_dir / "preview_big.png")
# What the minimap shows: 20x20 on a grey map.
bg = Image.new("RGBA", (40, 40), (90, 110, 80, 255))
bg.alpha_composite(small.resize((20, 20), Image.LANCZOS), (10, 10))
bg.resize((160, 160), Image.NEAREST).save(out_dir / "preview_minimap.png")
