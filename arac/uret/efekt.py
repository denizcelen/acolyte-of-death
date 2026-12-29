# Vuruş izleri, kıvılcım, halka, toz, işaretler, mermi, arayüz parçaları. Hepsi tek pikselde, saydamlıksız.
import math, numpy as np
from PIL import Image
from cizer import MAL, hx, CIZGI, Tuval, yon, top
def renk(m, t): return (*hx(MAL[m][t]), 255)
BEYAZ, ACIK, RUH, KOYU, MOR = renk('kemik', 3), renk('ruh', 2), renk('ruh', 1), renk('ruh', 0), renk('cuppe', 2)
class Alan:
    def __init__(s, w, h, kx, ky): s.a = np.zeros((h, w, 4), np.uint8); s.kx, s.ky = kx, ky; yy, xx = np.mgrid[0:h, 0:w]; s.X = xx + .5 - kx; s.Y = (h - ky) - (yy + .5); s.i = np.floor(s.X).astype(int); s.j = np.floor(s.Y).astype(int)
    def boya(s, m, c): s.a[m] = c
    def cizgi(s, a, b, r0, r1, c):   # incelen çizgi
        dx, dy = b[0] - a[0], b[1] - a[1]; L = dx * dx + dy * dy or 1e-6; t = np.clip(((s.X - a[0]) * dx + (s.Y - a[1]) * dy) / L, 0, 1); d = np.hypot(s.X - a[0] - t * dx, s.Y - a[1] - t * dy); s.boya(d <= r0 + (r1 - r0) * t, c)
    def disla(s, c=CIZGI):
        d = s.a[..., 3] > 0; p = np.pad(d, 1); s.a[(p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]) & ~d] = (*c, 255); return s
def iz(cx, cy, R, T, a0, a1, sy=1., egim=0., sivri=.05):   # hilal: baş kenarda kalın, kuyruğa doğru incelir; 5 kare
    ks = []
    for kuy, kal, cizik in ((0, 1, .1), (.12, .92, .3), (.34, .6, .5), (.55, .34, .7), (.72, .16, .9)):
        A = Alan(260, 190, 120, 60); q = math.radians(egim); X, Y = A.X - cx, A.Y - cy; X, Y = X * math.cos(q) + Y * math.sin(q), (-X * math.sin(q) + Y * math.cos(q)) / sy
        r = np.hypot(X, Y); th = np.degrees(np.arctan2(Y, X)); d = a1 - a0; p = (((th - a0) * np.sign(d)) % 360) / abs(d)
        k = np.where(p < 1 - sivri, np.clip((p - kuy) / (1 - kuy), 0, 1) ** .75, np.clip((1 - p) / sivri, 0, 1)) * T * kal; ic = (p <= 1) & (p >= kuy) & (r <= R) & (r > R - k) & (k > .55); u = (R - r) / np.maximum(k, .01)
        ser = (np.floor(R - r).astype(int) * 7919 % 11) / 11.; ic &= ~((ser < cizik) & (p < kuy + .55 * (1 - kuy)) & (u > .25))   # kuyrukta çizgi çizgi dağılır
        A.boya(ic, MOR); A.boya(ic & (u < .86), KOYU); A.boya(ic & (u < .68), RUH); A.boya(ic & (u < .46), ACIK); A.boya(ic & (u < (.3 if kal > .5 else .12)), BEYAZ); ks.append(A)
    return ks
IZ = dict(hafif1=(6, 27, 47, 15, 130, -48, .84), hafif2=(6, 25, 47, 15, -75, 92, .9), hafif3=(12, 24, 57, 23, 152, -30, .84), agir=(12, 25, 66, 32, 146, -26, .92), kaldir=(5, 30, 50, 19, -62, 112, 1.05),
          hava1=(4, 27, 46, 15, 130, -52, .9), hava2=(4, 27, 46, 15, -80, 95, .9), hava3=(5, 26, 52, 22, 150, -62, .95), kosuv=(8, 19, 52, 17, 175, -58, .5), infaz=(16, 25, 74, 30, 172, -62, .42), hasat=(6, 22, 104, 38, 205, -118, .4))
def duz_iz():   # yere çakma: yukarıdan inen dik şerit
    ks = []
    for f, (g, b, u) in enumerate(((9, 0, 62), (8, 8, 64), (5, 18, 62), (3, 30, 60), (1.4, 42, 58))):
        A = Alan(260, 190, 120, 60); v = np.clip((A.Y - b) / max(u - b, 1), 0, 1); w = g * (1 - v) ** .8; ic = (A.Y >= b) & (A.Y <= u) & (np.abs(A.X - 13) <= w); q = np.abs(A.X - 13) / np.maximum(w, .1); A.boya(ic, KOYU); A.boya(ic & (q < .75), RUH); A.boya(ic & (q < .5), ACIK); A.boya(ic & (q < .28), BEYAZ); ks.append(A)
    return ks
def kivilcim(n, R, ic, kal, ton, egim=0, uzun=()):   # yıldız patlaması: uçları incelen ışınlar, sonra içi boşalır
    ks = []
    for f, (a, b, k) in enumerate(((0, .62, 1), (0, 1, .85), (.42, 1.1, .5), (.74, 1.16, .25))):
        A = Alan(150, 150, 75, 75)
        for i in range(n):
            q = egim + 360 * i / n; r = R * (1.55 if i in uzun else (1 if i % 2 == 0 else .55))
            for z, c in ((1, ton[0]), (.62, ton[1]), (.3, ton[2])): A.cizgi(yon(q, r * a), yon(q, r * b), kal * k * z, .2, c)
        if f < 2: h = np.hypot(A.X, A.Y); A.boya(h < ic * (1.1 if f == 0 else .8), ton[1]); A.boya(h < ic * (.8 if f == 0 else .4), ton[2])
        ks.append(A)
    return ks
SOG, SIC = (RUH, ACIK, BEYAZ), (renk('kor', 0), renk('kor', 2), renk('kor', 3)); LIL = (renk('lila', 0), renk('lila', 2), renk('lila', 3)); TOZ = [renk('tas', 1), renk('tas', 2)]
def halka(Rs, sy=1., ton=SOG, dis=0):
    ks = []
    for R, k in Rs:
        A = Alan(190, 190, 95, 95); h = np.hypot(A.X, A.Y / sy); A.boya((h < R) & (h > R - k), ton[0]); A.boya((h < R) & (h > R - k * .7), ton[1]); A.boya((h < R) & (h > R - k * .35), ton[2])
        for i in range(dis): q = 360 / dis * i + 15; A.cizgi(yon(q, R * 1.02), yon(q, R * 1.02 + k * 1.6), k * .3, .2, ton[1])
        ks.append(A)
    return ks
def toz(n, R, yay, sey):
    rg = np.random.RandomState(sey); P = [(rg.uniform(-yay, yay), rg.uniform(0, 3), rg.uniform(.6, 1)) for _ in range(n)]; ks = []
    for f, (y, r, k) in enumerate(((.5, .8, 0), (.85, 1, 0), (1.1, .9, .5), (1.25, .6, .6), (1.35, .35, .5))):
        A = Alan(150, 60, 75, 12)
        for x, z, o in P:
            c = (x * y, z * (1 + f) * .9 + 2); h = np.hypot(A.X - c[0], A.Y - c[1]) ; g = h < R * r * o; g &= ~(np.hypot(A.X - c[0] - 1, A.Y - c[1] - 1.2) < R * r * o * k); A.boya(g & (A.Y > 0), TOZ[0]); A.boya(g & (A.Y > 0) & (A.Y > c[1]), TOZ[1])
        ks.append(A)
    return ks
def dalga(ton=(renk('ruh', 0), RUH, ACIK)):   # ağır ve çakma: yer çatlağı ve fışkıran toprak; ton: koyu, orta, açık
    ks = []
    for f, (w, h) in enumerate(((16, 14), (30, 22), (42, 17), (50, 9), (54, 4))):
        A = Alan(150, 60, 75, 12)
        for i in range(9):
            x = w * (i / 4 - 1); b = h * (.45 + .55 * abs(math.sin(i * 2.4 + 1))) * (.5 + .5 * abs(i / 4 - 1)); A.cizgi((x, 0), (x * 1.12, b), 2.6 - f * .4, .3, ton[0] if f < 3 else TOZ[0]); 
            if f < 3: A.cizgi((x, 0), (x * 1.08, b * .7), 1.6 - f * .3, .2, ton[2] if f < 2 else ton[1])
        A.boya((A.Y < 0) & (A.Y > -2.2) & (np.abs(A.X) < w) & ((A.i * 7 % 5) > f - 1), ton[1 if f < 3 else 0]); ks.append(A)
    return ks
def isaret(tip):   # ◆ karşıla · ✖ kaç · ▼ zıpla · ◯ boz · ⛓ tut: şekil başlı başına anlatır; 3 kare (büyür, durur, söner)
    ks = []
    for R in (4.2, 8.2, 6.8):
        A = Alan(30, 30, 15, 15); X, Y = A.X, A.Y
        if tip == 'karsila': f = lambda r: np.abs(X) + np.abs(Y) < r * 1.08; T = SOG
        elif tip == 'kac': f = lambda r: ((np.abs(X - Y) < r * .5) | (np.abs(X + Y) < r * .5)) & (np.maximum(np.abs(X), np.abs(Y)) < r * .92); T = SIC
        elif tip == 'boz':      # içi boş kalın halka; çevresinde dolan noktaları oyun çizer
            r = np.hypot(X, Y); K = (renk('kemik', 1), renk('kemik', 2), BEYAZ); A.boya((r < R) & (r > R * .42), K[0]); A.boya((r < R - 1.2) & (r > R * .42 + 1), K[1]); A.boya((r < R - 1.2) & (r > R * .42 + 1) & (Y > R * .25), K[2]); ks.append(A.disla()); continue
        elif tip == 'tut':      # birbirine geçmiş iki bakla: soldaki üstten, sağdaki alttan
            G = [renk('gece', 0)]; C = ((renk('kemik', 1), BEYAZ), (renk('tas', 2), renk('tas', 3)))
            def bakla(m, yer=True):
                r = np.hypot(np.maximum(np.abs(X - (R * .52 if m else -R * .52)) - R * .22, 0), Y - (-R * .14 if m else R * .14)); A.boya((r < R * .56 + .9) & (r > R * .56 - 3) & yer, G[0]); h = (r < R * .56) & (r > R * .56 - 2.1) & yer; A.boya(h, C[m][0]); A.boya(h & (Y > (-R * .14 if m else R * .14)), C[m][1])
            bakla(0); bakla(1); bakla(0, (X < R * .5) & (X > -R * .1) & (Y < 0)); ks.append(A.disla()); continue
        else: f = lambda r: (Y < r * .7) & (Y > -r * 1.0) & (np.abs(X) < (Y + r) * .62); T = LIL
        A.boya(f(R), T[0]); A.boya(f(R - 1.6), T[1]); A.boya(f(R - 3.6), T[2])
        if tip == 'karsila' and R > 5: A.boya(np.abs(X) + np.abs(Y) < 2.2, renk('gece', 0))
        ks.append(A.disla())
    return ks
def ciz_metin(satirlar, pal, kx=None, ky=None):
    h, w = len(satirlar), max(map(len, satirlar)); A = Alan(w, h, w // 2 if kx is None else kx, h // 2 if ky is None else ky)
    for y, s in enumerate(satirlar):
        for x, c in enumerate(s):
            if c in pal: A.a[y, x] = pal[c]
    return A
def ok(ton, uz=22):
    A = Alan(40, 14, 20, 7); A.cizgi((-uz / 2, 0), (uz / 2 - 4, 0), .9, .9, renk('ahsap', 3)); A.cizgi((uz / 2 - 6, 0), (uz / 2, 0), 2.6, .3, ton[2]); A.cizgi((-uz / 2 - 1, 1.6), (-uz / 2 + 4, 0), 1, .5, ton[1]); A.cizgi((-uz / 2 - 1, -1.6), (-uz / 2 + 4, 0), 1, .5, ton[1]); return A.disla()
def parilti():
    ks = []
    for R in (3, 8, 11, 6, 2.5):
        A = Alan(30, 30, 15, 15)
        for q in (0, 90, 180, 270): A.cizgi((0, 0), yon(q, R), 1.5, .1, ACIK); A.cizgi((0, 0), yon(q, R * .7), .9, .1, BEYAZ)
        ks.append(A)
    return ks
def dugme(R, ic):   # yuvarlak taş düğme: 0 boş, 1 basılı
    ks = []
    for b in (0, 1):
        A = Alan(64, 64, 32, 32); h = np.hypot(A.X, A.Y); A.boya(h < R, renk('cuppe', 0)); A.boya(h < R - 1.2, renk('kemik', 1 if not b else 3)); A.boya(h < R - 2.6, renk('cuppe', 1 if not b else 2)); A.boya((h < R - 2.6) & (h > R - 4) & (A.Y > 0), renk('cuppe', 2 if not b else 3)); ic(A, b); ks.append(A)
    return ks
def _ic(ad):
    def f(A, b):
        c, k = (renk('kemik', 3), renk('kemik', 1)); d = renk('gece', 0)
        if ad == 'saldir':
            r = np.hypot(A.X + 1, A.Y + 1); r2 = np.hypot(A.X + 5, A.Y + 6); g = (r < 14) & (r2 > 13.2); A.boya(g, c); A.boya(g & (r2 < 15), k); A.cizgi((-11, -11), (6, 6), 1.3, 1.3, renk('ahsap', 3)); A.cizgi((3, 3), (7, 7), 2, 2, renk('altin', 2))
        elif ad == 'kacin':
            for x in (-7, 0, 7): m = (np.abs(A.Y) < 8) & (np.abs(A.X - x + np.abs(A.Y) * .7 - 2.5) < 1.7); A.boya(m, k if x < 0 else c)
        elif ad == 'karsila':
            m = (np.abs(A.X) < 8 - np.maximum(0, -A.Y) * .62) & (A.Y < 9) & (A.Y > -11); A.boya(m, k); A.boya(m & (A.X > 0), c); A.boya((np.abs(A.X) + np.abs(A.Y - 1)) < 4.6, d); A.boya((np.abs(A.X) + np.abs(A.Y - 1)) < 3, renk('ruh', 2))
        elif ad == 'zipla': A.boya((np.abs(A.X) < (10 - A.Y) * .75) & (A.Y > 0) & (A.Y < 10), c); A.boya((np.abs(A.X) < 2.6) & (A.Y <= 0) & (A.Y > -5), c); A.boya((np.abs(A.X) < 7) & (A.Y < -7) & (A.Y > -9.4), k)
        elif ad == 'ruh': h = np.hypot(A.X, (A.Y + 2) * 1.0); A.boya((h < 6) | ((np.abs(A.X + 1) < (10 - A.Y) * .42) & (A.Y > 0) & (A.Y < 10)), renk('ruh', 1)); A.boya((h < 3.8), renk('ruh', 3))
        elif ad == 'iksir': A.boya(np.hypot(A.X, A.Y + 2) < 5.6, c); A.boya((np.hypot(A.X, A.Y + 2) < 4.2) & (A.Y < 0), renk('kor', 1)); A.boya((np.abs(A.X) < 1.8) & (A.Y > 2) & (A.Y < 8), c); A.boya((np.abs(A.X) < 3) & (A.Y > 6.6) & (A.Y < 9), renk('ahsap', 3))
        elif ad == 'dur': A.boya((np.abs(np.abs(A.X) - 3) < 1.5) & (np.abs(A.Y) < 5), c)
    return f
def topla():
    r = {}
    def koy(ad, ks):
        for i, k in enumerate(ks if isinstance(ks, list) else [ks]): r[f'{ad}_{i}'] = (k.a, k.kx, k.ky)
    for a, v in IZ.items(): koy('iz_' + a, iz(*v))
    koy('iz_cakma', duz_iz()); koy('kiv_hafif', kivilcim(6, 15, 4, 2.4, SOG, 20)); koy('kiv_orta', kivilcim(8, 24, 6, 3.4, SOG, 12)); koy('kiv_agir', kivilcim(10, 36, 9, 4.6, SOG, 8, (0, 5)))
    koy('kiv_crit', kivilcim(8, 30, 7, 4.2, SIC, 45, (0, 4))); koy('kiv_engel', kivilcim(5, 15, 3, 2.2, SIC, 30)); koy('kiv_oyuncu', kivilcim(6, 22, 6, 3.4, LIL, 0)); koy('kiv_son', kivilcim(4, 46, 9, 5.4, SOG, 24, (0, 2)))
    koy('halka', halka(((10, 6), (22, 7), (33, 5), (41, 3), (46, 1.6)), dis=8)); koy('halka_yer', halka(((14, 7), (32, 8), (48, 6), (60, 4), (68, 2)), .3)); koy('kirik', halka(((8, 8), (17, 7), (25, 4), (31, 2)), 1, SIC, 6))
    koy('toz', toz(4, 5, 9, 1)); koy('toz_buyuk', toz(9, 7, 26, 2)); koy('dalga', dalga()); koy('dalga_kac', dalga(SIC)); koy('dalga_zipla', dalga(LIL)); koy('halka_kac', halka(((14, 7), (32, 8), (48, 6), (60, 4), (68, 2)), .3, SIC)); koy('ok', ok(LIL)); koy('ok_geri', ok(SOG)); koy('parilti', parilti())
    for t in ('karsila', 'kac', 'zipla', 'boz', 'tut'): koy('isaret_' + t, isaret(t))
    for a, R in (('saldir', 25), ('kacin', 20), ('karsila', 20), ('zipla', 20), ('ruh', 17), ('iksir', 14), ('dur', 12)): koy('dugme_' + a, dugme(R, _ic(a)))
    A = Alan(80, 80, 40, 40); h = np.hypot(A.X, A.Y); A.boya((h < 30) & (h > 28.4) & ((A.i + A.j) % 2 == 0), renk('kemik', 1)); koy('cubuk', A); A = Alan(32, 32, 16, 16); h = np.hypot(A.X, A.Y); A.boya(h < 12, renk('cuppe', 0)); A.boya(h < 11, renk('kemik', 2)); A.boya(h < 9.4, renk('cuppe', 2)); koy('cubuk_top', A)
    for i, t in enumerate((0, 1)):   # Ruh damlası: boş / dolu
        A = Alan(13, 15, 6, 7); m = (np.hypot(A.X, A.Y + 1.5) < 4.6) | ((np.abs(A.X) < (6.5 - A.Y) * .5) & (A.Y > 0) & (A.Y < 6)); A.boya(m, renk('ruh', 1) if t else renk('cuppe', 1)); 
        if t: A.boya(np.hypot(A.X - .5, A.Y + 1.5) < 2.4, renk('ruh', 3))
        A.disla(); r[f'ruh_{i}'] = (A.a, 6, 7)
    return r
