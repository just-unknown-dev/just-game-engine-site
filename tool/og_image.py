"""Makes web/og/default.png, the 1200x630 picture shared links show: the
3D third-person screenshot behind the logo, the wordmark and the tagline.

    python tool/og_image.py

Needs Pillow (pip install pillow). Run it again when the screenshot, the
logo or the tagline (SitePages.home.heading) changes; the file is committed.
"""
import os

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, '..')
SHOT = os.path.join(ROOT, 'assets', 'screenshots', 'jge_3d_third_person.webp')
LOGO = os.path.join(ROOT, 'web', 'icons', 'Icon-512.png')
FONTS = os.path.join(ROOT, 'assets', 'fonts')
OUT = os.path.join(ROOT, 'web', 'og', 'default.png')

W, H = 1200, 630
BG = (8, 11, 23)
CORAL = (245, 116, 111)
TEXT = (238, 240, 247)
MUTED = (166, 172, 194)

# The screenshot on the right, the hero in view.
shot = Image.open(SHOT).convert('RGB')
scale = H / shot.height
shot = shot.resize((round(shot.width * scale), H), Image.LANCZOS)
canvas = Image.new('RGB', (W, H), BG)
canvas.paste(shot, (560, 0))

# The page colour over the left side, fading out to the right.
fade = Image.new('L', (W, H))
px = fade.load()
for x in range(W):
    a = 255 if x < 680 else round(255 * max(0.0, 1 - (x - 680) / 260) ** 1.6)
    for y in range(H):
        px[x, y] = a
canvas.paste(Image.new('RGB', (W, H), BG), (0, 0), fade)

draw = ImageDraw.Draw(canvas)
logo = Image.open(LOGO).convert('RGBA').resize((76, 76), Image.LANCZOS)
canvas.paste(logo, (72, 72), logo)

mono = ImageFont.truetype(os.path.join(FONTS, 'MajorMonoDisplay-Regular.ttf'), 30)
head = ImageFont.truetype(os.path.join(FONTS, 'SpaceGrotesk-Bold.ttf'), 66)
body = ImageFont.truetype(os.path.join(FONTS, 'Inter-Medium.ttf'), 26)

draw.text((170, 110), 'Just Game Engine', font=mono, fill=CORAL, anchor='lm')
y = 250
for line in ('A Flutter game', 'engine that thinks', 'in systems.'):
    draw.text((72, y), line, font=head, fill=TEXT)
    y += 76
draw.text(
    (72, 510),
    'Engine 2.0  ·  Level editor  ·  just CLI  ·  Open source',
    font=body,
    fill=MUTED,
)

os.makedirs(os.path.dirname(OUT), exist_ok=True)
canvas.save(OUT, optimize=True)
print(OUT, os.path.getsize(OUT), 'bytes')
