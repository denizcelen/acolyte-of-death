# 1. bölge: Ayaklanan Mezarlık. Gök + 3 paralaks katman + zemin + ön çalı. Arka plan karakterden düşük karşıtlıkta tutulur.
import math, numpy as np
from PIL import Image, ImageDraw
from cizer import hx
BAY = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.
def rgba(h): return (*hx(h), 255)
def gok(w=445, h=250):
    pal = [0x14122a, 0x1a1838, 0x232047, 0x2e2a58, 0x3b3468, 0x4b3f76, 0x5b4a80]; yy, xx = np.mgrid[0:h, 0:w]; v = np.clip((yy - 6) / 185, 0, 1) ** 1.2 * (len(pal) - 1); i = np.clip((v + (BAY[yy % 4, xx % 4] - .5) * .55).round().astype(int), 0, len(pal) - 1)
    a = np.array([hx(p) for p in pal], np.uint8)[i]; rg = np.random.RandomState(4)
    for _ in range(80): x, y = rg.randint(w), int(rg.rand() ** 1.6 * 130); a[y, x] = hx(0x8e88b8 if rg.rand() < .3 else 0x5e588c)
    mx, my, R = 306, 62, 27; d = np.hypot(xx - mx, yy - my); a[(d < R + 13) & (BAY[yy % 4, xx % 4] > .72)] = hx(0x3b3468); a[(d < R + 6) & (BAY[yy % 4, xx % 4] > .45)] = hx(0x4b3f76); a[d < R] = hx(0xb4a9bf); a[(d < R) & (np.hypot(xx - mx + 6, yy - my + 5) < R - 4)] = hx(0xc6bcc8)
    for cx, cy, r in ((-9, -4, 6), (6, 8, 8), (9, -10, 4), (-6, 13, 4), (-1, -15, 3)): a[(np.hypot(xx - mx - cx, yy - my - cy) < r) & (d < R)] = hx(0xa297b2)
    for y0, x0, L in ((66, 262, 70), (72, 280, 78), (52, 300, 44), (112, 40, 90), (118, 70, 60), (98, 370, 60)):
        for k in range(3): a[y0 + k, x0 + k * 5:min(w, x0 + L - k * 7)] = hx(0x342e60 if y0 > 90 else 0x443a70)
    return np.dstack([a, np.full((h, w), 255, np.uint8)])
class K:   # dikişsiz tekrarlanan katman
    def __init__(s, w, h): s.w, s.h = w, h; s.im = Image.new('RGBA', (w, h)); s.d = ImageDraw.Draw(s.im)
    def cok(s, p, c):
        for o in (-s.w, 0, s.w): s.d.polygon([(round(x) + o, round(y)) for x, y in p], fill=rgba(c))
    def kut(s, x, y, w, h, c): 
        for o in (-s.w, 0, s.w): s.d.rectangle((x + o, y, x + o + w - 1, y + h - 1), fill=rgba(c))
    def el(s, x, y, rx, ry, c):
        for o in (-s.w, 0, s.w): s.d.ellipse((x - rx + o, y - ry, x + rx + o, y + ry), fill=rgba(c))
    def ciz(s, a, b, g, c):
        for o in (-s.w, 0, s.w): s.d.line((a[0] + o, a[1], b[0] + o, b[1]), fill=rgba(c), width=g)
def agac(k, x, y, b, c, rg, c2=None):
    def dal(p, a, L, g):
        q = (p[0] + math.cos(a) * L, p[1] - math.sin(a) * L); k.ciz(p, q, max(1, int(g)), c)
        if c2 and g > 2: k.ciz((p[0] + g / 2 - 1, p[1]), (q[0] + g / 2 - 1, q[1]), 1, c2)
        if L > 6:
            for s in ((-.55, .5) if g > 1.4 else (rg.choice([-.5, .5]),)): dal(q, a + s + rg.uniform(-.25, .25), L * rg.uniform(.62, .8), g * .66)
    dal((x, y), 1.57 + rg.uniform(-.15, .15), b, b / 5.)
def tas(k, x, y, w, h, tip, c, a, g):   # mezar taşı: gövde, aydınlık kenar, gölge
    if tip == 0: k.el(x + w / 2, y - h, w / 2, w / 2, c); k.kut(x, y - h, w, h, c); k.kut(x + w - 2, y - h + 1, 2, h - 1, a); k.kut(x + 2, y - h + 4, w - 6, 1, g); k.kut(x + 3, y - h + 7, w - 8, 1, g)
    elif tip == 1: m = x + w // 2; k.kut(m - 2, y - h - 6, 5, h + 6, c); k.kut(m - w // 2, y - h, w, 5, c); k.kut(m + 2, y - h - 6, 1, h + 6, a); k.kut(m - w // 2, y - h, w, 1, a)
    else: k.cok([(x, y), (x + 2, y - h), (x + w - 4, y - h - 4), (x + w, y)], c); k.cok([(x + w - 6, y - h - 4), (x + w - 4, y - h - 4), (x + w, y), (x + w - 3, y)], a); k.kut(x + 4, y - h + 6, w - 10, 1, g)
def uzak():
    k = K(640, 190); rg = np.random.RandomState(7); c, c2, isik = 0x2f2a58, 0x373164, 0x6d5c86
    k.cok([(0, 190)] + [(x, 150 - 14 * math.sin(x / 640 * 2 * math.pi) - 7 * math.sin(x / 640 * 6 * math.pi + 1)) for x in range(0, 641, 8)] + [(640, 190)], c)
    for x, w, h, t in ((30, 34, 58, 0), (150, 52, 40, 1), (236, 22, 76, 0), (330, 60, 48, 1), (430, 26, 66, 0), (520, 44, 38, 1), (590, 20, 52, 0)):
        y = 152; k.kut(x, y - h, w, h + 30, c); k.kut(x + w - 3, y - h, 3, h + 20, c2)
        if t == 0: k.cok([(x - 3, y - h), (x + w / 2, y - h - 26), (x + w + 3, y - h)], c); k.kut(x + w // 2, y - h - 33, 1, 10, c); k.kut(x + w // 2 - 2, y - h - 30, 5, 1, c); k.kut(x + w // 2 - 1, y - h + 10, 3, 8, isik)
        else: k.cok([(x - 4, y - h), (x + w / 2, y - h - 15), (x + w + 4, y - h)], c); [k.kut(x + 6 + i * 10, y - h + 8, 3, 18, c2) for i in range((w - 8) // 10)]
    return np.array(k.im)
def orta():
    k = K(640, 190); rg = np.random.RandomState(3); c, a, g = 0x292450, 0x342e60, 0x211d42
    for x, b in ((70, 30), (290, 36), (500, 28)): agac(k, x, 160, b, c, rg)
    k.cok([(0, 190)] + [(x, 158 - 6 * math.sin(x / 640 * 4 * math.pi + 2) - 3 * math.sin(x / 640 * 10 * math.pi)) for x in range(0, 641, 8)] + [(640, 190)], c)
    for i in range(20): x = i * 32 + rg.randint(12); tas(k, x, 164 + rg.randint(4), 11 + rg.randint(5), 10 + rg.randint(10), rg.randint(3), a, 0x403a70, g)
    for x in range(360, 470, 9): k.kut(x, 138, 1, 26, a); k.kut(x - 1, 136, 3, 2, a)
    k.kut(356, 143, 112, 1, a); k.kut(356, 157, 112, 1, a); return np.array(k.im)
def yakin():
    k = K(800, 190); rg = np.random.RandomState(11); c, a, g = 0x35305c, 0x4b4474, 0x28244a
    agac(k, 120, 180, 44, 0x231f40, rg, 0x35305c); agac(k, 610, 180, 38, 0x231f40, rg, 0x35305c)
    for x, y, w, h, t in ((24, 180, 20, 24, 0), (66, 181, 18, 20, 1), (178, 180, 22, 30, 0), (222, 181, 18, 16, 2), (268, 180, 16, 26, 1), (440, 180, 20, 20, 2), (474, 181, 20, 28, 0), (520, 180, 18, 22, 1), (668, 180, 22, 26, 0), (706, 181, 18, 18, 2), (760, 180, 18, 24, 1)): tas(k, x, y, w, h, t, c, a, g)
    x, y = 322, 180; k.kut(x, y - 56, 78, 56, c); k.cok([(x - 6, y - 56), (x + 39, y - 80), (x + 84, y - 56)], a); k.cok([(x + 2, y - 57), (x + 39, y - 76), (x + 76, y - 57)], c); k.kut(x - 4, y - 56, 86, 4, a)   # türbe
    for i in (4, 66): k.kut(x + i, y - 52, 8, 52, a); k.kut(x + i, y - 52, 2, 52, c)
    k.kut(x + 26, y - 38, 26, 38, g); k.el(x + 39, y - 38, 13, 11, g); k.kut(x + 38, y - 44, 1, 44, 0x1d1a38); k.kut(x + 33, y - 66, 12, 2, g); k.kut(x + 38, y - 71, 2, 12, g)
    for x in range(0, 800, 5): h = rg.randint(2, 7); k.ciz((x, 184), (x + rg.randint(-2, 3), 184 - h), 1, 0x2d2950)
    k.kut(0, 181, 800, 9, 0x28244a); return np.array(k.im)
def zemin():
    w, h = 384, 84; rg = np.random.RandomState(5); a = np.zeros((h, w, 4), np.uint8); yy, xx = np.mgrid[0:h, 0:w]; per = lambda f, p: np.sin(xx / w * 2 * math.pi * f + p)
    ust = 6 + np.round(.7 * per(5, 0) + .6 * per(13, 2)).astype(int); a[yy >= ust] = rgba(0x3a3052); a[yy >= ust + 9 + np.round(2 * per(4, 1) + 1.5 * per(9, 3))] = rgba(0x2c2542); a[yy >= ust + 30 + np.round(4 * per(3, 2) + 2 * per(8, 0))] = rgba(0x211c34)
    for _ in range(120):
        x, y = rg.randint(w), rg.randint(15, h - 6); n = rg.randint(2, 8); c = (0x453a5e, 0x372e4e, 0x2a2440)[min(2, (y - 8) // 22)]
        for i in range(n): a[y, (x + i) % w] = rgba(c); a[y + 1, (x + i) % w] = rgba(0x1b172c)
    for x, y in ((40, 34), (150, 26), (236, 44), (330, 30)):   # gömülü kemik ve kafatası
        for i in range(-5, 6):
            for j in range(-4, 5):
                if i * i / 25 + j * j / 16 <= 1: a[y + j, x + i] = rgba(0x6b6078 if j < 0 else 0x524864)
        a[y, x - 2] = a[y, x + 2] = a[y + 1, x - 2] = a[y + 1, x + 2] = rgba(0x211c34); a[y + 4, x - 2:x + 3] = rgba(0x524864)
    for x in range(w):   # çimen: açık kenar, tek tük uzun sap; ayak çizgisi 6. satır
        u = ust[0, x]; a[u, x] = rgba(0x8178a8); a[u + 1, x] = rgba(0x5f5688); a[u + 2, x] = rgba(0x4a4070)
        if rg.rand() < .5: a[u + 3, x] = rgba(0x4a4070)
        if rg.rand() < .2: b = rg.randint(1, 5); a[u - b:u, x] = rgba(0x5f5688)
    return a
def on():
    k = K(700, 40); rg = np.random.RandomState(9); c = 0x100e20
    for x0 in (60, 250, 480, 640):
        for _ in range(26): x = x0 + rg.randint(-46, 46); h = rg.randint(8, 30) * (1 - abs(x - x0) / 60); k.cok([(x - 2, 40), (x + rg.randint(-7, 8), 40 - h), (x + 2, 40)], c)
    k.kut(0, 36, 700, 4, c); return np.array(k.im)
KATMAN = dict(gok=gok, uzak=uzak, orta=orta, yakin=yakin, zemin=zemin, on=on)
