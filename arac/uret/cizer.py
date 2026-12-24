# 2,5 boyutlu piksel çizer: her parça (kapsül, elips, çokgen) kendi derinliği ve yüzey yönüyle basılır, 4 tona iner, dış çizgi alır.
# Blender gerekmez; kenar yumuşatma yok, her piksel tek renk. Koordinat: x sağa, y YUKARI, kök (0,0) = ayakların ortası.
import math, numpy as np
from PIL import Image, ImageDraw
ISIK = np.array([.38, .74, .55]); ISIK = ISIK / np.linalg.norm(ISIK)
def hx(h): return ((h >> 16) & 255, (h >> 8) & 255, h & 255)
# malzeme: koyu -> açık 4 ton
MAL = dict(
    cuppe=(0x1b1636, 0x33285f, 0x54448f, 0x8a78c8), cuppe2=(0x120f28, 0x231c46, 0x3a2f6b, 0x5a4b98),
    pelerin=(0x17122e, 0x2a2052, 0x443579, 0x6a58a8), kemik=(0x5d5670, 0x9c93a4, 0xd3c9bd, 0xf7f0dc),
    gece=(0x07060f, 0x07060f, 0x0c0a1a, 0x141028), ruh=(0x2aa6b4, 0x58e0e0, 0x9af6ee, 0xe2fffa),
    celik=(0x414a6b, 0x7e8cb0, 0xc3d2e8, 0xffffff), ahsap=(0x2b1d22, 0x523533, 0x7e5444, 0xab7c58),
    altin=(0x5c3a1c, 0x9a6a2a, 0xd8a243, 0xffe08c), curuk=(0x24313a, 0x3f5a5c, 0x6a8a7e, 0xa4bea0),
    bez=(0x2a2028, 0x4c3a40, 0x77605a, 0xa28c78), tas=(0x2b2f45, 0x4a506c, 0x737b98, 0xa4adc4),
    pas=(0x33222c, 0x643c3a, 0x9a6148, 0xd0966a), kor=(0xa84818, 0xe88828, 0xffc850, 0xfff0b0),
    saman=(0x4a3626, 0x86663a, 0xc09a56, 0xeace88), deri=(0x261a24, 0x46303a, 0x6c4a4c, 0x946c62),
    lila=(0x5a3a86, 0x9060c8, 0xc494f0, 0xf0d8ff))
AD = list(MAL); CIZGI = (13, 11, 24)
class Tuval:
    def __init__(s, w=176, h=136, kx=80, ky=24):   # kök pikseli: soldan kx, alttan ky
        s.w, s.h, s.kx, s.ky = w, h, kx, ky
        s.z = np.full((h, w), -1e9); s.m = np.full((h, w), -1); s.t = np.zeros((h, w), int); s.g = np.zeros((h, w), int); s.no = 0
        yy, xx = np.mgrid[0:h, 0:w]; s.X = xx + .5 - kx; s.Y = (h - ky) - (yy + .5); s.grup = 0
    def _yaz(s, maske, z, m, t):
        y = maske & (z > s.z); s.z[y] = z[y] if isinstance(z, np.ndarray) else z; s.m[y] = AD.index(m); s.t[y] = t[y] if isinstance(t, np.ndarray) else t; s.g[y] = s.grup
    def _ton(s, nx, ny, nz, kay=0):
        d = nx * ISIK[0] + ny * ISIK[1] + nz * ISIK[2] + kay
        return np.where(d > .86, 3, np.where(d > .5, 2, np.where(d > .08, 1, 0)))
    def kapsul(s, a, b, ra, rb, m, z=0., zb=None, kay=0.):
        zb = z if zb is None else zb; ax, ay = a; dx, dy = b[0] - ax, b[1] - ay; L = dx * dx + dy * dy or 1e-6
        t = np.clip(((s.X - ax) * dx + (s.Y - ay) * dy) / L, 0, 1); r = ra + (rb - ra) * t
        ex, ey = s.X - ax - t * dx, s.Y - ay - t * dy; d2 = ex * ex + ey * ey; ic = d2 <= r * r; nz = np.sqrt(np.maximum(r * r - d2, 0)); r = np.maximum(r, .3)
        s._yaz(ic, z + (zb - z) * t + nz, m, s._ton(ex / r, ey / r, nz / r, kay)); s.grup += 1
    def elips(s, c, rx, ry, m, z=0., aci=0., kay=0.):
        q = math.radians(aci); X, Y = s.X - c[0], s.Y - c[1]; u = (X * math.cos(q) + Y * math.sin(q)) / rx; v = (-X * math.sin(q) + Y * math.cos(q)) / ry
        d = u * u + v * v; nz = np.sqrt(np.maximum(1 - d, 0)); nx = u * math.cos(q) - v * math.sin(q); ny = u * math.sin(q) + v * math.cos(q)
        s._yaz(d <= 1, z + nz * min(rx, ry), m, s._ton(nx, ny, nz, kay)); s.grup += 1
    def cokgen(s, p, m, ton, z=0., yeni=True):
        im = Image.new('1', (s.w, s.h)); ImageDraw.Draw(im).polygon([(x + s.kx - .5, s.h - s.ky - y - .5) for x, y in p], fill=1)
        s._yaz(np.array(im), np.full((s.h, s.w), float(z)), m, ton); s.grup += yeni
    def serit(s, nok, gen, m, z, tonlar=(1, 2, 1, 0), kay=.02):   # kumaş: orta çizgi + genişlik, boyuna kıvrımlar
        n = len(nok); yan = []
        for i in range(n):
            a, b = nok[max(i - 1, 0)], nok[min(i + 1, n - 1)]; dx, dy = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dy) or 1; yan.append((-dy / L, dx / L))
        k = len(tonlar); f = lambda i, u: (nok[i][0] + yan[i][0] * gen[i] * (u - .5), nok[i][1] + yan[i][1] * gen[i] * (u - .5))
        for i in range(n - 1):
            for j, t in enumerate(tonlar): s.cokgen([f(i, j / k), f(i, (j + 1) / k), f(i + 1, (j + 1) / k), f(i + 1, j / k)], m, t, z - kay * i, False)
        s.grup += 1; return lambda u: f(n - 1, u)
    def nokta(s, x, y, m, t=3, z=99, w=1, h=1):
        c, r = int(math.floor(x + s.kx)), int(math.floor(s.h - s.ky - y)); s.z[r:r + h, c:c + w] = z; s.m[r:r + h, c:c + w] = AD.index(m); s.t[r:r + h, c:c + w] = t; s.g[r:r + h, c:c + w] = 9999
    def bitir(s, cizgi=CIZGI, taban=-5):   # taban altı kesilir: ağız toprağa gömülür
        s.m[s.Y < taban] = -1; d = s.m >= 0; P = np.array([[hx(c) for c in MAL[a]] for a in AD], np.uint8); t = s.t.copy(); el = s.g == 9999
        kay = lambda a, dy, dx, b: np.pad(a, 3, constant_values=b)[3 + dy:3 + dy + s.h, 3 + dx:3 + dx + s.w]      # (dy,dx) ötesindeki değer; y aşağı
        for dy, dx, e in ((-1, 0, 4.), (-2, 1, 5.), (-3, 1, 7.)):   # öndeki parçanın gölgesi arkadakine düşer (ışık sağ üstten)
            t[d & ~el & (kay(s.g, dy, dx, -1) != s.g) & (kay(s.z, dy, dx, -1e9) - s.z > e) & (t > 0)] -= 1
        t = np.maximum(t, 0); t[el] = s.t[el]
        for ax, k in ((0, 1), (0, -1), (1, 1), (1, -1)):   # iç çizgi: başka parça belirgin öndeyse arkadaki kararır
            z2, g2 = np.roll(s.z, k, ax), np.roll(s.g, k, ax); t[d & (g2 != s.g) & (z2 - s.z > 2.6) & ~el] = 0
        bos = ~d; ust = kay(bos, -1, 0, True); sag = kay(bos, 0, 1, True); sagust = kay(bos, -1, 1, True)
        t[d & ~el & (ust | (sag & sagust)) & (t < 3)] += 1   # kenar ışığı: üst ve sağ sınır bir ton açık
        gece = s.m == AD.index('gece'); t[gece] = s.t[gece]
        t[d & ~el & (s.Y < 5) & (t > 1) & ~(ust | sag)] -= 1   # ayak dibi koyulaşır: yere basar
        r = np.zeros((s.h, s.w, 4), np.uint8); r[d, :3] = P[s.m[d], t[d]]; r[d, 3] = 255
        p = np.pad(d, 1); o = (p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]) & ~d; r[o] = (*cizgi, 255)
        # ışık yönündeki dış çizgi malzemenin kendi koyusundan: siyah tel çerçeve gibi durmaz
        for dy, dx in ((1, 0), (0, -1)):
            m2 = kay(s.m, dy, dx, -1); k = o & (m2 >= 0); c = P[m2[k], 0].astype(int); r[k, :3] = (c * 45 + np.array(cizgi) * 55) // 100
        return r
def ik(a, b, l1, l2, yon):   # iki kemik: a'dan b'ye, dirsek/diz yönü ±1
    dx, dy = b[0] - a[0], b[1] - a[1]; d = max(math.hypot(dx, dy), 1e-3); e = min(d, (l1 + l2) * .999); ux, uy = dx / d, dy / d
    x = (l1 * l1 - l2 * l2 + e * e) / (2 * e); y = math.sqrt(max(l1 * l1 - x * x, 0)) * yon
    return (a[0] + ux * x - uy * y, a[1] + uy * x + ux * y), (a[0] + ux * e, a[1] + uy * e)
def yon(a, boy=1.): a = math.radians(a); return (math.cos(a) * boy, math.sin(a) * boy)
def top(a, b): return (a[0] + b[0], a[1] + b[1])
def lerp(a, b, t): return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
