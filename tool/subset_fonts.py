"""Makes the static pages' fonts: the app's faces (assets/fonts), cut to the
Latin characters the pages use, as WOFF2 (about a tenth of the size).

    python tool/subset_fonts.py

Needs fonttools and brotli (pip install fonttools brotli). Run it again when
the app's fonts change; the files are committed.
"""
import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, '..', 'assets', 'fonts')
OUT = os.path.join(HERE, '..', 'lib', 'site_builder', 'fonts')

# Google Fonts' "latin" range, plus the arrows, box drawing and symbols the
# guides use.
UNICODES = ','.join([
    'U+0000-00FF', 'U+0131', 'U+0152-0153', 'U+02BB-02BC', 'U+02C6', 'U+02DA',
    'U+02DC', 'U+0304', 'U+0308', 'U+0329', 'U+2000-206F', 'U+20AC',
    'U+2122', 'U+2190-21FF', 'U+2212', 'U+2215', 'U+2260-2265', 'U+2500-257F',
    'U+25A0-25FF', 'U+2713', 'U+2717', 'U+FEFF', 'U+FFFD',
])

FACES = [
    'Inter-Regular', 'Inter-SemiBold', 'SpaceGrotesk-Medium',
    'SpaceGrotesk-Bold', 'FiraCode-Regular', 'MajorMonoDisplay-Regular',
]

os.makedirs(OUT, exist_ok=True)
for face in FACES:
    subprocess.run([
        sys.executable, '-m', 'fontTools.subset',
        os.path.join(SRC, face + '.ttf'),
        '--unicodes=' + UNICODES,
        '--layout-features=*',
        '--flavor=woff2',
        '--output-file=' + os.path.join(OUT, face + '.woff2'),
    ], check=True)
    print(face, os.path.getsize(os.path.join(OUT, face + '.woff2')), 'bytes')
for family in ('Inter', 'SpaceGrotesk', 'FiraCode', 'MajorMonoDisplay'):
    name = 'OFL-' + family + '.txt'
    shutil.copyfile(os.path.join(SRC, name), os.path.join(OUT, name))
