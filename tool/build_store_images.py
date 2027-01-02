"""Builds the Play Store pictures into build/store/.

First render the app screens:
  flutter test test/store_screenshots_test.dart --dart-define=CAPTURE=true
Then: python tool/build_store_images.py

The widget pictures in tool/store/ are crops of real Android captures.
"""
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'build' / 'store'
W, H = 1080, 1920
PAPER, INK, ORANGE = (232, 229, 220), (25, 25, 21), (217, 72, 15)
LIGHT = dict(top=(247, 242, 232), low=(240, 219, 198), ink=INK,
             muted=(88, 83, 74), dot=ORANGE)
DARK = dict(top=(30, 28, 24), low=(64, 42, 32), ink=(240, 237, 228),
            muted=(201, 193, 181), dot=(255, 122, 69))

SLIDES = [
    ('01-today', LIGHT, 'Today', 'Know your bike\nat a glance.',
     'Range, mileage and what needs doing,\nbefore you ride.', 'today'),
    ('02-log-fuel', DARK, 'Log fuel', 'Fill up.\nSee your mileage.',
     'Enter the odometer and the fuel.\nThe app does the maths.', 'fuel'),
    ('03-service', LIGHT, 'Service', 'Know what\nis due next.',
     'Plan jobs by distance or time,\nthen tick them off when done.', 'service'),
    ('04-insights', DARK, 'Insights', 'See what your\nbike costs.',
     'Mileage, cost per kilometre\nand where the money went.', 'insights'),
    ('05-widgets', LIGHT, 'Home screen widgets', 'The next service,\nin plain sight.',
     'Two widgets, and a + that opens\nLog fuel straight away.', None),
    ('06-month', DARK, 'Month in review', 'Your month,\non one page.',
     'Look back at any month,\nthen share it as a picture.', 'month'),
    ('07-papers', LIGHT, 'Papers', 'Expiry dates,\nall in one place.',
     'Track tax and insurance dates,\nand share a PDF service record.', 'papers'),
    ('08-private', DARK, 'Private by design', 'Private. Offline.\nYours.',
     'No account and no cloud.\nBack up to a file whenever you like.', 'data'),
]


def font(size, weight):
    f = ImageFont.truetype(str(ROOT / 'assets/fonts/inter/Inter-Variable.ttf'), size)
    f.set_variation_by_axes([
        weight if b'eight' in a['name']
        else min(a['maximum'], max(a['minimum'], size))
        for a in f.get_variation_axes()])
    return f


def mask(size, radius):
    big = Image.new('L', (size[0] * 4, size[1] * 4))
    ImageDraw.Draw(big).rounded_rectangle(
        (0, 0, big.width - 1, big.height - 1), radius * 4, fill=255)
    return big.resize(size, Image.LANCZOS)


def wash(size, theme):
    """A soft diagonal gradient, blended small and scaled up."""
    small = Image.new('RGB', (64, 64))
    small.putdata([
        tuple(round(a + (b - a) * (x * .35 + y * .65) / 63)
              for a, b in zip(theme['top'], theme['low']))
        for y in range(64) for x in range(64)])
    return small.resize(size, Image.BICUBIC)


def halftone(im, theme, cols, rows, step, edge=26):
    """Dots fading out from the top right corner, a few of them orange."""
    art = Image.new('RGBA', (im.width * 2, im.height * 2))
    d = ImageDraw.Draw(art)
    for r in range(rows):
        for c in range(cols):
            near = 1 - math.hypot(c / cols, r / rows)
            if near <= .04:
                continue
            x, y = (im.width - edge - c * step) * 2, (edge + r * step) * 2
            rad = step * (.09 + .24 * near) * 2
            hot = (r * 7 + c * 5) % 11 == 0
            d.ellipse((x - rad, y - rad, x + rad, y + rad),
                      fill=(theme['dot'] if hot else theme['ink']) + (255,))
    art = art.resize(im.size, Image.LANCZOS)
    im.paste(art, (0, 0), art)


def card(im, art, x, y, radius, shade=90):
    shadow = Image.new('L', im.size)
    ImageDraw.Draw(shadow).rounded_rectangle(
        (x + 4, y + 22, x + art.width - 4, y + art.height + 22), radius, fill=shade)
    im.paste((15, 11, 8), (0, 0), shadow.filter(ImageFilter.GaussianBlur(30)))
    im.paste(art, (x, y), mask(art.size, radius))


def phone(screen, width):
    """The screen in a plain phone frame with a 9:41 status bar."""
    s, b = width / 360, 16
    shot = Image.open(ROOT / f'build/screens/store_{screen}.png').convert('RGB')
    shot = shot.resize((width, width * 2), Image.LANCZOS)
    bg = shot.getpixel((3, 3))
    fg = INK if sum(bg) > 380 else (240, 237, 228)
    bar = round(36 * s)
    body = Image.new('RGB', (width, bar + shot.height), bg)
    body.paste(shot, (0, bar))
    up = Image.new('RGB', (width * 3, bar * 3), bg)
    d = ImageDraw.Draw(up)
    k, mid = 3 * s, bar * 3 / 2 + 6
    d.text((24 * k, mid), '9:41', font=font(round(13 * k), 620), fill=fg, anchor='lm')
    d.ellipse((180 * k - 6 * k, mid - 6 * k, 180 * k + 6 * k, mid + 6 * k), fill=(10, 10, 9))
    d.rounded_rectangle((316 * k, mid - 5 * k, 336 * k, mid + 5 * k), 3 * k, fill=fg)
    for i in range(4):
        x = (294 + i * 4.4) * k
        d.rounded_rectangle((x, mid + (2 - i * 2.3) * k, x + 3 * k, mid + 5 * k), k * .8, fill=fg)
    body.paste(up.resize((width, bar), Image.LANCZOS), (0, 0))
    frame = Image.new('RGB', (width + 2 * b, body.height + 2 * b), (18, 18, 16))
    ImageDraw.Draw(frame).rounded_rectangle(
        (1, 1, frame.width - 2, frame.height - 2), 84, outline=(84, 78, 70), width=3)
    frame.paste(body, (b, b), mask(body.size, 70))
    return frame


def widget(name, width):
    art = Image.open(ROOT / f'tool/store/widget-{name}.png').convert('RGB')
    return art.resize((width, round(art.height * width / art.width)), Image.LANCZOS)


def slide(name, theme, eyebrow, title, sub, screen):
    im = wash((W, H), theme)
    halftone(im, theme, 9, 5, 42)
    d = ImageDraw.Draw(im)
    dot = Image.new('RGB', (22, 22), theme['dot'])
    im.paste(dot, (80, 105), mask(dot.size, 11))
    d.text((116, 116), eyebrow.upper(), font=font(31, 700), fill=theme['ink'], anchor='lm')
    face = font(98, 800)
    for i, line in enumerate(title.split('\n')):
        d.text((74, 284 + i * 108), line, font=face, fill=theme['ink'], anchor='ls')
    for i, line in enumerate(sub.split('\n')):
        d.text((80, 470 + i * 56), line, font=font(41, 440), fill=theme['muted'], anchor='ls')
    if screen:
        art = phone(screen, 824)
        card(im, art, (W - art.width) // 2, 640, 84)
    else:
        top = widget('service', 940)
        card(im, top, (W - top.width) // 2, 680, 72)
        low = widget('mileage', 560)
        card(im, low, W - 70 - low.width, 680 + top.height + 56, 76)
    im.save(OUT / 'phone-screenshots' / f'{name}.png', optimize=True)


def feature():
    im = wash((2048, 1000), LIGHT)
    halftone(im, LIGHT, 14, 11, 62, 40)
    d = ImageDraw.Draw(im)
    import build_icons
    mark = build_icons.mark(150)
    im.paste(mark, (100, 150), mark)
    d.text((280, 226), 'Moto Mileage', font=font(56, 680), fill=INK, anchor='lm')
    for i, line in enumerate(('Know your bike,', 'mile after mile.')):
        d.text((98, 460 + i * 136), line, font=font(122, 800), fill=INK, anchor='ls')
    for i, line in enumerate(('Fuel, mileage, costs and service.', 'Private and offline.')):
        d.text((104, 730 + i * 62), line, font=font(46, 440), fill=LIGHT['muted'], anchor='ls')
    for screen, x, y in (('today', 1130, 130), ('service', 1590, 290)):
        art = phone(screen, 400)
        card(im, art, x, y, 60)
    im.resize((1024, 500), Image.LANCZOS).save(
        OUT / 'feature-graphic-1024x500.png', optimize=True)


if __name__ == '__main__':
    (OUT / 'phone-screenshots').mkdir(parents=True, exist_ok=True)
    for spec in SLIDES:
        slide(*spec)
    feature()
    Image.open(ROOT / 'assets/app_icon/motomileage-icon-512.png').save(
        OUT / 'app-icon-512.png', optimize=True)
