#!/usr/bin/env python3
"""يولّد صور الأيقونة وشاشة البداية من هندسة الشعار نفسها في
lib/ui/core/ornaments/brand_mark.dart. يحتاج Pillow فقط:

    python3 tool/generate_brand_images.py
    dart run flutter_launcher_icons
    dart run flutter_native_splash:create
"""
import math
from pathlib import Path

from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parent.parent / 'assets' / 'launcher'
SCALE = 4  # رسم مكبّر ثم تصغير لحواف ناعمة
CENTER = (128, 164)

TILE, SUN, PAGE = '#174d4a', '#e2ac4c', '#fbf6e8'
DAY = ('#d8922f', '#1f625e')
NIGHT = ('#e2ac4c', '#6cc0b4')


def half_star(radius):
    points = []
    for k in range(9):
        r = radius if k % 2 == 0 else radius * .7654
        a = -k * math.pi / 8
        points.append((CENTER[0] + r * math.cos(a), CENTER[1] + r * math.sin(a)))
    return points


def cubic(p0, p1, p2, p3, steps=60):
    for i in range(1, steps + 1):
        t = i / steps
        u = 1 - t
        yield tuple(
            u**3 * a + 3 * u * u * t * b + 3 * u * t * t * c + t**3 * d
            for a, b, c, d in zip(p0, p1, p2, p3)
        )


BAND = half_star(124) + half_star(88)[::-1]
DISC = [
    (CENTER[0] + 46 * math.cos(math.pi + i * math.pi / 90),
     CENTER[1] + 46 * math.sin(math.pi + i * math.pi / 90))
    for i in range(91)
]
BOOK = [
    (4, 182),
    *cubic((4, 182), (48, 168), (100, 170), (128, 194)),
    *cubic((128, 194), (156, 170), (208, 168), (252, 182)),
    (252, 210),
    *cubic((252, 210), (208, 196), (156, 198), (128, 224)),
    *cubic((128, 224), (100, 198), (48, 196), (4, 210)),
]


def render(name, size, share, sun, book, background=None):
    """share: عرض الشعار نسبةً إلى عرض الصورة."""
    big = size * SCALE
    image = Image.new('RGBA', (big, big), background or (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    k = big * share / 256
    left, top = (big - 256 * k) / 2, (big - 208 * k) / 2 - 20 * k

    def fill(points, color):
        draw.polygon([(left + x * k, top + y * k) for x, y in points], color)

    fill(BAND, sun)
    fill(DISC, sun)
    fill(BOOK, book)
    image = image.resize((size, size), Image.LANCZOS)
    if background:
        image = image.convert('RGB')
    image.save(OUT / name, optimize=True)


if __name__ == '__main__':
    OUT.mkdir(parents=True, exist_ok=True)
    render('icon.png', 1024, .60, SUN, PAGE, TILE)
    render('icon_foreground.png', 1024, .60, SUN, PAGE)
    render('icon_monochrome.png', 1024, .60, '#ffffff', '#ffffff')
    render('splash_day.png', 768, .72, *DAY)
    render('splash_night.png', 768, .72, *NIGHT)
    # أندرويد 12 يقصّ الصورة بدائرة قطرها ثلثا عرضها.
    render('splash12_day.png', 1152, .48, *DAY)
    render('splash12_night.png', 1152, .48, *NIGHT)
