# Mermiler, patlamalar, dünya nesneleri, ışıklar. Düşmanın mermisi koyu dış çizgili, kor ya da lila; oyuncununki çizgisiz, ince uzun, camgöbeği: şekil de ayırır.
# Her çizim bir kare döndürür: Tuval (2,5B, malzemeli) ya da Alan (düz renk). Kök (0,0), y YUKARI. Sayfa: @cizim('atlas', 'ad', kare sayısı).
import functools, math, numpy as np
from iskelet import *
from efekt import Alan, renk
from dusmanlar import ayaklanan, okcu, b0, o0
for _a, _t in dict(kan=(0x3d0a1a, 0x7d1628, 0xc22f3a, 0xff8a66), mum=(0x7a4a34, 0xb98a5a, 0xe8cf98, 0xfff4cf), kayatas=(0x282338, 0x4a4358, 0x776f80, 0xaba3a8), su=(0x173a5e, 0x2c6a90, 0x5fa8c4, 0xd6f6fa), kul=(0x2a2634, 0x4c4654, 0x7a727e, 0xb2aab0)).items():
    MAL.setdefault(_a, _t); _a in AD or AD.append(_a)
R8 = lambda *k: [(*hx(c), 255) for c in k]   # 8 basamaklı ışık rampaları: koyu kenardan ak göbeğe
KOR8 = R8(0x3a1a22, 0x6e2c1e, 0xa84818, 0xd06a20, 0xe88828, 0xffb040, 0xffd870, 0xfff0b0); RUH8 = R8(0x1c2452, 0x235a80, 0x2aa6b4, 0x40c4cc, 0x58e0e0, 0x7aece6, 0x9af6ee, 0xe2fffa)
LIL8 = R8(0x24123e, 0x422868, 0x5a3a86, 0x764cac, 0x9060c8, 0xaa78de, 0xc494f0, 0xf0d8ff); BUZ8 = R8(0x1a3050, 0x28507a, 0x3e7aa4, 0x66a6c8, 0x9ad0e6, 0xccf0fa, 0xe6fbff, 0xf7ffff); DUM = R8(0x1b1526, 0x2c2236, 0x443548, 0x62505e)
CIZ = {}
def cizim(atlas, ad, n=1):
    def k(f): CIZ.setdefault(atlas, {}).update({f'{ad}_{i}': (f, i) for i in range(n)}); return f
    return k
def son(T, taban=-99): return T if isinstance(T, tuple) else (T.bitir(taban=getattr(T, 'taban', taban)), T.kx, T.h - T.ky) if isinstance(T, Tuval) else (T.a, T.kx, T.a.shape[0] - T.ky)
# --- Alan üstünde: çokgen, incelen kuyruk, alev dili, küçük leke temizliği
def cok(A, p):   # çokgen maskesi
    h, w = A.a.shape[:2]; im = Image.new('1', (w, h)); ImageDraw.Draw(im).polygon([(x + A.kx - .5, h - A.ky - y - .5) for x, y in p], fill=1); return np.array(im)
def kuyruk(A, nok, r, c):   # kalınlığı değişen kıvrık çizgi
    for i in range(len(nok) - 1): A.cizgi(nok[i], nok[i + 1], r[i], r[i + 1], c)
def dil(A, q, a, boy, gen, faz=0., T=KOR8[2:], kiv=0., dal=16., kat=((1., 1.), (.76, .84), (.52, .64), (.3, .42))):   # alev dili: iç içe tonlar, ucu kıvrılır
    for (w, u), c in zip(kat, T):
        if gen * w < .45: continue
        n = max(3, int(boy * u / 2.2)); l = kiv_cizgi(q, a, n, boy * u / n, kiv, dal, faz, .9); s, o = [], []
        for i, m in enumerate(l): g = gen * w * (1 - (i / n) ** 1.4) * (1.12 if i == 1 else 1); b = aci(l[max(0, i - 1)], l[min(n, i + 1)]) + 90; s.append(top(m, yon(b, g))); o.append(top(m, yon(b, -g)))
        A.boya(cok(A, s + o[::-1]), c)
def ates(A, L, T=KOR8[2:7], kat=((1., 1.), (.78, .86), (.56, .7), (.36, .52), (.2, .34)), us=1.4, kok=0.):   # dil demeti: bütün diller aynı ateşin parçası gibi ton ton üst üste. L = [(kök, açı, boy, genişlik, faz, dalga, kıvrım)]; us büyüdükçe gövde kalın kalır, ucu birden sivrilir; kok: dibi de sivrilen kopuk dil
    for (w, u), c in zip(kat, T):
        for q, a, boy, gen, faz, dal, kiv in L:
            if gen * w < .45: continue
            n = max(4, int(boy * u / 2.4)); l = kiv_cizgi(q, a, n, boy * u / n, kiv * 8 / n, dal, faz, 7.2 / n); s, o = [], []
            for i, m in enumerate(l): t = i / n; g = gen * w * (1 - t ** us) * (min(1, .12 + t / kok) if kok else .8 + .2 * min(1, t * 5)) * (1 + .13 * math.sin(faz * 1.7 + i * 1.9)); b = aci(l[max(0, i - 1)], l[min(n, i + 1)]) + 90; s.append(top(m, yon(b, g))); o.append(top(m, yon(b, -g)))
            A.boya(cok(A, s + o[::-1]), c)
def harita(satir, pal, kx, ky):   # elle dizilmiş piksel görsel: satır yukarıdan aşağı; kx soldan, ky alttan kök
    h, w = len(satir), max(map(len, satir)); A = Alan(w + 4, h + 4, kx + 2, ky + 2)
    for y, l in enumerate(satir):
        for x, c in enumerate(l):
            if c in pal: A.a[y + 2, x + 2] = pal[c]
    return A
def parca(d):   # bağlı parça numaraları (4 komşu)
    n = np.where(d, np.arange(1, d.size + 1).reshape(d.shape), 0)
    while True:
        p = np.pad(n, 1); y = np.where(d, np.maximum.reduce([n, p[:-2, 1:-1], p[2:, 1:-1], p[1:-1, :-2], p[1:-1, 2:]]), 0)
        if (y == n).all(): return n
        n = y
def ayikla(d, k):   # k pikselden küçük parçaları atar
    n = parca(d); u, s = np.unique(n[n > 0], return_counts=True); return d & np.isin(n, u[s >= k])
def tirtik(h, w, sey, dy=5, dx=4):   # iki yönde döngülü yumuşak gürültü 0…1 (dy, dx: hücre boyu)
    gh, gw = max(1, h // dy), max(1, w // dx); g = np.random.RandomState(sey).rand(gh, gw); y, x = np.arange(h) * gh / h, np.arange(w) * gw / w; yi, xi = y.astype(int), x.astype(int); f = lambda v: v * v * (3 - 2 * v); fy, fx = f(y - yi)[:, None], f(x - xi)[None]
    a, b, c, e = g[yi][:, xi], g[yi][:, (xi + 1) % gw], g[(yi + 1) % gh][:, xi], g[(yi + 1) % gh][:, (xi + 1) % gw]; return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + e * fx) * fy
# ============ MERMİLER ============
@cizim('mermi', 'ruhtopu', 4)
def _(i):   # lila küre: içinde dönen iki kollu girdap, üç telli kuyruk
    A = Alan(48, 32, 30, 16); f = i * math.pi / 2; h = np.hypot(A.X, A.Y); th = np.degrees(np.arctan2(A.Y, A.X))
    for y, L, w, q in ((3.6, 13, 3., .4), (-3.6, 11.5, 2.8, 2.6), (0, 18, 4., 1.5)):
        n = [(-L * k / 5 - 1, y * (1 - .1 * k) + (.3 + .36 * k) * math.sin(f + q - k * 1.15)) for k in range(6)]
        for c, u, e in ((LIL8[2], 1., 1.), (LIL8[4], .62, .84), (LIL8[6], .3, .62)): kuyruk(A, [lerp(n[0], p, e) for p in n], [w * u * (1 - k / 5.4) for k in range(6)], c)
    A.boya(h < 7.4, LIL8[2]); A.boya(h < 6.5, LIL8[4]); s = (th + h * 21 + i * 45) % 180
    A.boya((h < 6.4) & (s < 74), LIL8[6]); A.boya((h < 5.6) & (s < 34) & (h > 1.5), LIL8[7]); A.boya((h < 6.4) & (s > 128) & (h > 2.6), LIL8[3]); A.boya(h < 2.3, LIL8[7])
    return A.disla()
@cizim('mermi', 'alev', 4)
def _(i):   # kor topu: gövdesi yuvarlak, dilleri geriye ve yukarı; yerde yanan kor olarak da durur
    A = Alan(40, 40, 22, 12); f = i * math.pi / 2; q = (.4, -.8)
    for a, b, g, z in ((140, 13.5, 3.4, 0), (98, 12, 3., 1.8), (118, 18, 4.8, .9)): dil(A, (q[0] - .6, q[1] + 1.2), a + 5 * math.sin(f + z), b + 2.4 * math.sin(f * 1. + z * 2.3), g, f + z, KOR8[2:7:1], 3 * math.sin(f + z), 14)
    h = np.hypot(A.X - q[0], A.Y - q[1]); A.boya(h < 6.2, KOR8[2]); A.boya(h < 5.4, KOR8[4]); h2 = np.hypot(A.X - q[0] - .7, A.Y - q[1] + .5); A.boya(h2 < 4.2, KOR8[5]); A.boya(h2 < 3.1, KOR8[6]); A.boya(np.hypot(A.X - q[0] - 1.2, A.Y - q[1] + .9) < 1.7, KOR8[7])
    dil(A, (q[0] - 1.6, q[1] + 2.4), 116 + 8 * math.sin(f), 8.5 + math.sin(f), 1.9, f, KOR8[5:7]); x, y = ((-7, 13), (-10, 10), (-4, 15), (-11, 7))[i]; A.boya((A.i == x) & (A.j == y), KOR8[5]); return A.disla(KOR8[0][:3])
@cizim('mermi', 'korsutun', 4)
def _(i):   # yerden fışkıran kor sütunu: 0 kabarma, 1–3 döngü
    A = Alan(64, 92, 32, 12); f = i * 2.094
    if i == 0: L = [((0, -1), 90, 30, 9, 0, 10, 0), ((-6, -1), 108, 22, 6.5, 1, 12, 3), ((6, -1), 74, 24, 6.5, 2, 12, -3), ((-9, -1), 138, 15, 4.4, 2, 8, -6), ((9, -1), 44, 14, 4.4, 1, 8, 6)]; u = 1.7
    else: L = [((0, -1), 90, 62 + 3 * math.sin(f), 8.6, f, 11, 0), ((-6, -1), 93, 47 + 5 * math.sin(f + 2), 6.8, f + 2.1, 12, 1), ((6, -1), 87, 50 + 5 * math.sin(f + 4), 6.8, f + 4, 12, -1), ((-10, -1), 100, 19 + 4 * math.sin(f + 1), 4., f + 1, 12, -2), ((10, -1), 80, 22 + 4 * math.sin(f + 3), 4., f + 3, 12, 2)]; u = 3.
    ates(A, L, KOR8[2:8:1], ((1., 1.), (.8, .88), (.6, .74), (.42, .58), (.26, .42), (.14, .26)), u)
    for x, y, b in (((-9, 24, 4), (8, 30, 5), (13, 15, 3), (-14, 13, 3)), ((-8, 50, 5), (7, 57, 4), (3, 66, 5)), ((9, 52, 5), (-6, 58, 4), (-1, 68, 4)), ((-10, 47, 4), (6, 60, 5), (-3, 65, 4)))[i]: A.boya(cok(A, [(x, y), (x + 1.4, y + b * .4), (x + .4, y + b), (x - 1.2, y + b * .4)]), KOR8[3 + (x > 0)])
    return A.disla(KOR8[0][:3])
@cizim('mermi', 'tasatis', 4)
def _(i):   # taklalanan kaya; çatlağında kor
    T = Tuval(28, 28, 14, 14); R = yerel((0, 0), -90 * i); P = [(-6.4, -1.6), (-4.4, 4.6), (.6, 6.6), (5.6, 4), (6.6, -1.4), (3.4, -6.2), (-2.8, -6)]
    plaka(T, [R(*q) for q in P], 'kayatas', 0, 2.3, 2, 0, .8); leke(T, [R(-6, -1), R(-1, 1), R(-2, -7), R(-5, -6)]); cizik(T, R(-5, 4), R(-1, 1), R(-2, -6)); isik(T, R(5.4, 3), R(1.6, 1.4), R(.4, -2), R(2.4, -5.2), m='kor', t=1); isik(T, R(3, 1.8), R(1.4, 1), R(.6, -1.6), m='kor', t=2); return T
def kris(T, q, a, boy, gen, z, m='kan', kay=0, kes=None, fir=(0, 0, 0)):   # yerden çıkan kristal mızrak: koyu yüz, açık yüz, parlak sırt; kes: kırıldığı oran, fir: kopan ucun kayması ve dönüşü
    def g(F, x0, x1, dis):   # x0…x1 arası gövde; kırık ağızlar tırtıklı
        en = lambda x: gen * (.78 + .22 * min(1, x / (boy * .5))) * (1 if x < boy * .56 else max(0, (boy - x) / (boy * .44))) ; X = [x0] + [v for v in (boy * .3, boy * .56, boy * .8) if x0 < v < x1] + [x1]; s = gen * .16
        ust = [F(x, -en(x)) for x in X]; alt = [F(x, en(x)) for x in X]; ort = [F(x + (dis if i in (0, len(X) - 1) and 0 < x < boy else 0), s) for i, x in enumerate(X)]
        T.cokgen(ust + ort[::-1], m, max(0, 1 - kay), z, False); T.cokgen(alt + ort[::-1], m, 2 - kay, z, False); T.grup += 1; k = T.grup - 1
        cizik(T, F(X[0] + 2, s), F(X[-1] - 1, s * (X[-1] < boy)), d=1, g=k); leke(T, [F(x0 + 1, -gen * .5), F(min(x1, boy * .5), -gen * .62), F(min(x1, boy * .5), -gen), F(x0 + 1, -gen)], -1, k)
    F = sap(q, a)
    if kes is None: g(F, -3, boy, 0); return
    g(F, -3, boy * kes, 3); c = F(boy * kes, 0); R = sap(top(c, fir[:2]), a + fir[2]); g(lambda x, y=0: R(x - boy * kes, y), boy * kes + 1.5, boy, -3)
@cizim('mermi', 'kanmizragi', 4)
def _(i):   # yerden çıkan kan kırmızısı kristal demeti: 0 uçlar, 1 taşkın, 2 oturmuş, 3 kırılıp dökülür
    T = Tuval(72, 84, 36, 14); T.taban = -.5; d = (-32, 1.5, 0, 0)[i]
    for n, (x, a, b, g, z, k) in enumerate(((-7.6, 110, 19, 2.7, 2, 1), (7.8, 70, 22, 2.8, 3, 0), (-4.4, 98, 33, 3.6, 5, 1), (4.7, 82, 38, 3.9, 6, 0), (0, 90.6, 47, 4.8, 9, 0))):
        if i < 3: kris(T, (x, d * b / 47), a, b, g, z, 'kan', k)
        elif n > 1: kris(T, (x, 0), a, b, g, z, 'kan', k, *((.46, (-3.4, 3.6, 11)), (.44, (3.8, 3.4, -13)), (.5, (-1.4, 4.4, 6)))[n - 2])
        else: kris(T, (x * 1.05, -7), a, b, g, z, 'kan', k)
    for x, y, r in ((-11, 0, 2.), (-6.4, .4, 1.7), (-2.2, 0, 2.), (4, .3, 1.8), (8, 0, 2.), (11.6, .2, 1.6)): T.elips((x, y), r * 1.3, r, 'kayatas', 14, 10 * x)
    if i in (0, 3): [T.cokgen([(x, y), (x + b, y + b * .4), (x + b * .3, y + b)], m, 2, 20) for x, y, b, m in (((-9, 14, 2.6, 'kayatas'), (6, 19, 2.4, 'kan'), (-3, 21, 2, 'kan'), (10, 11, 2.6, 'kayatas')) if i == 0 else ((-14, 12, 2.6, 'kan'), (12, 9, 3, 'kan'), (15, 26, 2.2, 'kan'), (-15, 30, 2, 'kan')))]
    if i in (1, 2): T.nokta(*((-2, 36) if i == 1 else (5, 28)), 'kan', 3, 40, 1, 4); T.nokta(*((-1, 38) if i == 1 else (-6, 24)), 'kemik', 3, 41, 1, 2)
    return T
def sacak(T, x, y, b, g, z, e=0., m='buz'):   # sivri sarkan diken: ağzı geniş, ucu iğne; soldan koyu, sağdan ışıklı yüz
    u = (x + e, y - b); o = (x + e * .5 - g * .1, y - b * .46); T.cokgen([(x - g, y), (x - g * .72, y - b * .3), u, o, (x - g * .1, y)], m, 0, z, False); T.cokgen([(x - g * .1, y), o, u, (x + g * .66, y - b * .3), (x + g, y)], m, 1, z, False); T.grup += 1; k = T.grup - 1
    cizik(T, (x + g * .1, y - 1), (x + e * .4 + g * .1, y - b * .5), (u[0], u[1] + 1), d=2, g=k); leke(T, [(x + g * .4, y), (x + g, y), (x + g * .6, y - b * .4)], 1, k)
@cizim('mermi', 'buzdiken')
def _(i):   # tavandan inen sivri buz: kırık tepeli, ucu iğne
    T = Tuval(32, 46, 16, 23); sacak(T, -4, 10, 13, 2.3, 2, -.9); sacak(T, 4.2, 10, 11, 2.1, 3, .8); sacak(T, 0, 11, 24, 4., 6)
    plaka(T, [(-6.2, 8.6), (-5.4, 11), (-3, 13.4), (-1.4, 11.6), (1.4, 14), (3.6, 11.8), (6.4, 12.4), (6, 8.4), (2, 7), (-2.4, 7.4)], 'buz', 9, 1.3, 1, .22); return T
@cizim('mermi', 'canhalka', 2)
def _(i):   # yerde yürüyen çan sesi: üst üste altın yaylar, dibinde sıçrayan toz
    A = Alan(48, 40, 24, 8); al = [renk('altin', t) for t in range(4)]
    for x, h, k, t in ((-8.4 - i, 10.6 + i, 1.5, 1), (-2.4 - i * .8, 15.6 + i * .6, 2.2, 2), (5.4, 21, 3.6, 3)):
        c = (x - h * .62, h * .36); d = np.hypot(A.X - c[0], A.Y - c[1]); R = h * .74; q = np.degrees(np.arctan2(A.Y - c[1], A.X - c[0])); e = np.clip((64 - q) / 40, 0, 1) ** .6; m = (np.abs(d - R) < k * .5 * e) & (A.Y >= 0) & (A.X > c[0]); A.boya(m, al[t - 1])
        if t > 1: A.boya(m & (d > R - k * .2 * e), al[t])
        if t > 2: A.boya(m & (d > R + k * .16 * e) & (q < 44), MUM3)
    for x, y in (((9, 1), (12, 3), (1, 2)) if i else ((9, 2), (11, 1), (2, 1))): A.boya((A.i == x) & (A.j == y), al[3])
    return A.disla()
MUM3 = renk('kor', 3)
@cizim('mermi', 'zipkin')
def _(i):   # dövme demir zıpkın: geriye bakan iki kanca, kuyrukta halka, bağında kızıl çaput
    T = Tuval(60, 30, 30, 15); T.kapsul((-13, 0), (8, 0), 1.15, 1.15, 'demir', 4, kay=.22); T.kapsul((-1.4, 0), (1, 0), 1.7, 1.7, 'pas', 6); halka(T, (-15.4, 0), 2.6, 2.6, 1.2, 'demir', 6, kay=.25)
    T.cokgen([(18.8, 0), (11, 2.2), (2.6, 4.9), (5.4, 1.9), (7, 0)], 'celik', 3, 7); T.cokgen([(18.8, 0), (11, -2.2), (2.6, -4.9), (5.4, -1.9), (7, 0)], 'celik', 1, 7, False); T.cokgen([(16, .3), (8, .6), (8, -.6), (16, -.3)], 'celik', 2, 7.2, False)
    T.serit([(-.4, .6), (-3.6, 2.4), (-7, 2.2), (-10.4, 3.8)], [2.2, 2.2, 1.8, .7], 'kan', 8, (2, 1), .01); return T
@cizim('mermi', 'bicak')
def _(i):   # kralın hançeri: ucu aşağıda, taç balçak, kızıl taş
    T = Tuval(30, 44, 15, 22); T.cokgen([(-2.7, 4), (-2.7, -5.4), (0, -13), (0, 4)], 'celik', 1, 4); T.cokgen([(0, 4), (0, -13), (2.7, -5.4), (2.7, 4)], 'celik', 3, 4, False); T.cokgen([(-.7, 3), (-.7, -6), (.7, -6), (.7, 3)], 'celik', 0, 4.4, False)
    T.kapsul((0, 5), (0, 9.4), 1.3, 1.2, 'kan', 4); T.kapsul((-3.4, 4), (3.4, 4), 1.4, 1.4, 'altin', 7); [T.kapsul((x * 3.4, 4), (x * 5, 6.4), 1.3, .5, 'altin', 7) for x in (-1, 1)]
    T.cokgen([(-2.6, 9.6), (-3.2, 13), (-1.3, 11.4), (0, 14), (1.3, 11.4), (3.2, 13), (2.6, 9.6)], 'altin', 2, 8); T.nokta(0, 4, 'kan', 3, 40, 1, 2); T.nokta(-1, 4, 'kan', 2, 40, 1, 2); return T
MUM = ('.........k.......', '.......cddc......', '......cddddc.....', '..k...bcddcb.....', '.cdc..bcdcdb.....', 'cdddc.bcdccb...k.', 'bcddb.bccdcb..cdc', 'bcdcbabbcdcbacddd', 'bccdbabbcdcbabcdc', 'bbcdbabccccbabccd', 'bbccbabcdcbbabbcd', 'abbccbbcdcbbbbbcc', 'abbbcbbbcbbbbbbbc', '.abbbbbbbbbbbbbba', '..aabbbaabbbaaa..', '....aaa..aaa.....')
@cizim('mermi', 'mumalev', 4)
def _(i):   # birbirine erimiş üç mum: takla atar, alevleri geride kalır
    A = Alan(64, 64, 32, 30); M = harita(MUM, {a: renk('mum', t) for t, a in enumerate('abcd')} | dict(k=renk('gece', 0)), 8, 8); u = yon(90 - 90 * i); R = yerel((0, 0), -90 * i); uc = [R(1, 8.4), R(-6, 5.4), R(7, 3.4)]
    for k, c in enumerate(uc): v = (u[0] * .5 - .6, u[1] * .5 + .6); ates(A, [(c, math.degrees(math.atan2(v[1], v[0])), (15, 11, 11)[k] + 1.6 * math.sin(i * 2.2 + k * 1.7), (3.7, 3., 3.)[k], i * 1.6 + k, 12, 0)], KOR8[2:7], us=1.5)
    A.disla(KOR8[0][:3]); K = Alan(21, 21, 10, 10); K.a[:20, :21] = M.a[:20, :21]; d = np.rot90(K.disla().a, -i); y, x = np.where(d[..., 3] > 0); A.a[34 - 10 + y, 32 - 10 + x] = d[y, x]
    for c in uc: A.boya(np.hypot(A.X - c[0], A.Y - c[1] - .3) < 1.5, KOR8[7]); A.boya(np.hypot(A.X - c[0] + .5, A.Y - c[1] - 1.8) < 1.3, KOR8[6])
    return A
def yildirim(l, w, k=.5):   # sivri köşeli kırık çizgi çokgeni: köşede kenarlar makaslanır, uç incelir
    n = len(l) - 1; s, o = [], []
    for i, (x, y) in enumerate(l): g = w * (1 if 0 < i < n else .5 if i == 0 else .3); y_ = 1 if i % 2 else -1; s.append((x - g, y + g * k * y_ * 1.6)); o.append((x + g, y - g * k * y_ * 1.6))
    return s + o[::-1]
@cizim('mermi', 'simsek', 3)
def _(i):   # 0 ince öncü, 1 dallı dolu şimşek, 2 kopan parçalar
    A = Alan(72, 224, 36, 12); rg = np.random.RandomState(3); Y = [206, 187, 172, 151, 139, 118, 101, 82, 70, 49, 37, 16, 0]; X = [0, 6.5, -4.5, 7, -7.5, 3, -6, 7.5, -3.5, 6.5, -6, 4, 0]; P = list(zip(X, Y))
    D = [(1, 13, -14, -9), (2, -13, -20, 8), (3, 15, -24, -8), (4, -11, -13, 7), (6, -14, -23, 9), (7, 13, -17, -8), (10, -12, -15, 8)]; d = lambda k, x, y, e: [P[k], (P[k][0] + x * .5, P[k][1] + y * .26), (P[k][0] + x * .42, P[k][1] + y * .56), (P[k][0] + x, P[k][1] + y)]
    if i == 0: A.boya(cok(A, yildirim(P, 1.5)), LIL8[4]); kuyruk(A, P, [.5] * 13, LIL8[7]); [kuyruk(A, d(*q)[:3], [.9, .7, .4], LIL8[4]) for q in D[1::2]]; [A.cizgi((0, 0), yon(q, 6), 1.2, .3, LIL8[6]) for q in (40, 90, 140)]
    elif i == 1:
        for c, u in ((LIL8[3], 1.), (LIL8[5], .72), (LIL8[6], .5)): [A.boya(cok(A, yildirim(d(*q), 2.2 * u)), c) for q in D]; A.boya(cok(A, yildirim(P, 5. * u)), c)
        A.boya(cok(A, yildirim(P, 1.5, .8)), LIL8[7])
        for c, u in ((LIL8[3], 1.), (LIL8[6], .72), (LIL8[7], .44)): [A.boya(cok(A, [yon(q - 90, 2.4 * u), yon(q, b * (.4 + .6 * u)), yon(q + 90, 2.4 * u)]), c) for q, b in ((90, 12), (32, 19), (148, 18), (61, 14), (119, 15), (8, 16), (172, 16))]
    else:
        for c, u in ((LIL8[3], 1.), (LIL8[5], .66), (LIL8[7], .3)): A.boya(cok(A, yildirim(P, 3.4 * u)), c); [A.boya(cok(A, yildirim(d(*q), 1.7 * u)), c) for q in D]
        q = tirtik(224, 72, 12, 13, 9); m = (q > .43) & ((q < .9)); A.boya(~ayikla(m & (A.a[..., 3] > 0), 5), (0, 0, 0, 0))
        for x, y in zip(rg.uniform(-15, 15, 15), rg.uniform(4, 190, 15)): A.boya((np.abs(A.X - x) + np.abs(A.Y - y)) < 1.5, LIL8[5 + int(x) % 2])
        for q, b in ((20, 17), (160, 17), (58, 13), (122, 13)): A.cizgi(yon(q, b * .6), yon(q, b), 1.2, .3, LIL8[5])
    A.boya(A.Y < -1.5, (0, 0, 0, 0)); return A.disla(LIL8[0][:3])
@cizim('mermi', 'yerdalga', 4)
def _(i):   # yerde sağa koşan soğuk dalga: kıvrılan köpük, içinde akan çizgiler
    A = Alan(56, 44, 28, 10); f = i * math.pi / 2; s = math.sin(f); c = math.cos(f); S = [renk('su', t) for t in range(4)]
    G_ = [(-14, 0), (-10.6, 2.6 + .6 * s), (-7, 6.6 + .8 * c), (-3.4, 11.6 + .8 * s), (.6, 15.6 + .5 * s), (5, 17.4), (9, 17), (12, 14.4 + .6 * c), (12.6, 11.6 + .6 * c), (10.4, 12.6), (7.8, 12.4), (6.4, 9.6), (7.2, 5.8), (9.6, 2.6), (13, .6), (13, 0)]
    m = cok(A, G_); A.boya(m, S[1]); A.boya(m & (A.X > 3.2 - (A.Y - 9) * .12) & (A.Y < 13), S[0])
    for k in range(3): n = [(-12 + 4.6 * k + u * (9.5 - k), (u ** 1.35) * (13.5 - 1.2 * k) + .6 * math.sin(f + k * 2 + u * 3)) for u in np.linspace(.06, .92, 6)]; kuyruk(A, n, [.5, .9, 1.1, 1.1, .9, .5], S[2]) if (k + i) % 3 else kuyruk(A, n[1:5], [.4, .8, .8, .4], S[2])
    A.boya(~m & (A.a[..., 3] > 0), (0, 0, 0, 0))
    for x, y, r in ((-3.4, 11.4 + s, 2.), (0, 15 + .6 * c, 2.7), (4.2, 16.9 + .5 * s, 3.), (8.4, 16.4 - .5 * s, 2.9), (11.6, 13.4 + .7 * c, 2.3), (12.2, 10.4 + .7 * c, 1.4)): h = np.hypot(A.X - x, A.Y - y); A.boya(h < r, S[2]); A.boya(np.hypot(A.X - x - .4, A.Y - y - .7) < r * .74, S[3])
    for k in range(5): x = -13 + 6.4 * k + (i * 1.6) % 3; A.boya((np.abs(A.X - x) < 1.6) & (A.j == 0), S[3]); A.boya((np.abs(A.X - x) < .9) & (A.j == 1), S[2])
    for x, y in (((14, 17), (-7, 13), (3, 21)), ((15, 13), (-4, 16), (7, 22)), ((15, 9), (0, 19), (11, 21)), ((13, 19), (-8, 11), (-1, 20)))[i]: A.boya((A.i == x) & ((A.j == y) | (A.j == y - 1)), S[3])
    return A.disla()
@cizim('mermi', 'yersars', 4)
def _(i):   # ağır düşmanın yere vuruşundan koşan sarsıntı: aynı dalga, taş gövde ve kor ağız
    A = CIZ['mermi'][f'yerdalga_{i}'][0](i); K = np.array([renk('su', t)[:3] for t in range(4)]); Y = [renk('tas', 0), renk('tas', 1), renk('kor', 1), renk('kor', 3)]; a = A.a.copy()
    for k in range(4): A.a[(a[..., :3] == K[k]).all(-1) & (a[..., 3] > 0)] = Y[k]
    return A
# --- düşman savuruşunun izi (yalnız gri: rengini oyunda işaretinden alır). y yatay, u üstten, a yerden süpürme, s saplama; sayı: erişim
def _izd():
    import silahlar as si
    G = {si.MOR[:3]: 74, si.KOYU[:3]: 128, si.RUH[:3]: 196, si.ACIK[:3]: 236, si.BEYAZ[:3]: 255}; r = {}
    for R in (46, 62, 80, 100, 118):
        for t, ks in (('y', si.hilal(2, 0, R, R * .3, 156, -40, .56, 10)), ('u', si.hilal(-2, 0, R, R * .3, 132, -30, 1.02)), ('a', si.yerden(si.hilal(0, 11, R, R * .26, 196, -24, .2))), ('s', si.durt((6, 0), (R + 4, 0), R * .2 + 3, 1.5, 9))):
            for i, A in enumerate(ks):
                a = A.a; o = a.copy()
                for c, g in G.items(): a[(o[..., :3] == c).all(-1) & (o[..., 3] > 0)] = (g, g, g, 255)
                r[f'izd_{t}{R}_{i}'] = (a, A.kx, a.shape[0] - A.ky)
    return r
# --- oyuncunun mermileri: koyu çizgi yok; mor kenar, camgöbeği gövde, ak çekirdek (vuruş izleriyle aynı aile)
MORK, RT = renk('cuppe', 2), (RUH8[2], RUH8[4], RUH8[6], RUH8[7])
def ruhok(A, S, uz, bas, en, sap_, faz=0.):   # ruh oku: geniş kanatlı uç, ışık sap, geride iki telek ve kopan ışık
    uc = lambda k: [S(uz + k * 1.4, 0), S(uz - bas - k, en + k), S(uz - bas * .62, max(.2, en * .3 + k * .5)), S(uz - bas * .62, -max(.2, en * .3 + k * .5)), S(uz - bas - k, -en - k)]
    for k, c in ((1., MORK), (0, RT[0])): A.cizgi(S(-uz * .62, 0), S(uz - bas * .7, 0), max(.4, sap_ + k), sap_ + k, c); [A.cizgi(S(-uz * .3, y * .3), S(-uz * .96, y * (en * .78)), sap_ * .7 + k, .3, c) for y in (1, -1)]; A.boya(cok(A, uc(k)), c)
    A.cizgi(S(-uz * .5, 0), S(uz - bas * .6, 0), sap_ * .62, sap_ * .62, RT[2]); [A.cizgi(S(-uz * .34, y * .3), S(-uz * .8, y * en * .62), sap_ * .4, .2, RT[1]) for y in (1, -1)]
    A.boya(cok(A, uc(-.9)), RT[1]); A.boya(cok(A, [S(uz - .4, 0), S(uz - bas * .8, en * .5), S(uz - bas * .56, 0)]), RT[3]); A.boya(cok(A, [S(uz - .6, 0), S(uz - bas * .8, -en * .42), S(uz - bas * .56, 0)]), RT[2]); A.cizgi(S(-uz * .2, 0), S(uz - bas * .5, 0), .5, .5, RT[3])
@cizim('mermi', 'okb')
def _(i): A = Alan(44, 24, 22, 12); ruhok(A, sap((0, 0), 0), 11, 7, 3.6, .9); return A
@cizim('mermi', 'okagir')
def _(i): A = Alan(64, 30, 32, 15); ruhok(A, sap((0, 0), 0), 18.4, 11, 5.2, 1.5); [A.cizgi((x, y), (x - 7, y * 1.2), .7, .2, RT[1]) for x, y in ((3, 4.4), (3, -4.4))]; A.boya(cok(A, [(-6, 1.8), (-3.4, 0), (-6, -1.8), (-4.8, 0)]), RT[3]); A.boya(cok(A, [(-1, 2.2), (1.8, 0), (-1, -2.2), (.4, 0)]), RT[3]); return A
@cizim('mermi', 'okyagan')
def _(i): A = Alan(30, 48, 15, 24); ruhok(A, sap((0, 0), -90), 12.4, 8, 4.6, 1.1); return A
@cizim('mermi', 'delici', 2)
def _(i):   # dev delici: mızrak başı, çevresinde yarılan hava
    A = Alan(84, 44, 44, 22); ruhok(A, sap((0, 0), 0), 26, 17, 5.6, 2.2); f = i * math.pi
    for y in (1, -1):
        for c, u in ((MORK, 1.), (RT[0], .72), (RT[1], .42)):
            n = [(24 - 46 * t, y * (1.4 + 8.6 * t ** .62 + .7 * t * math.sin(f + 7 * t))) for t in np.linspace(.12, 1, 9)]; kuyruk(A, n, [u * w for w in (.7, 1.5, 1.9, 1.9, 1.7, 1.4, 1.1, .7, .3)], c)
        for x, b, h in (((-8, 12, 5.2), (4, 8, 8.6)) if i else ((-13, 11, 4.6), (-1, 9, 7.6))): A.cizgi((x, y * h), (x - b, y * h * 1.06), .7, .2, RT[1])
    for x in ((-4, -11) if i else (0, -7.6)): A.boya(cok(A, [(x - 2.4, 2.8), (x + 1.4, 0), (x - 2.4, -2.8), (x - .4, 0)]), RT[3])
    return A
@cizim('mermi', 'hilal', 3)
def _(i):   # uçan tırpan ağzı: önü keskin, sırtı alev gibi sökülür
    A = Alan(80, 76, 50, 38); y = A.Y; v = np.clip(np.abs(y + 2) / np.where(y > -2, 29., 25.), 0, 1); on = 16.6 - 25 * v ** 2. - np.where(y > 0, 4 * v ** 4, 0); kal = 13.5 * np.clip(1 - v ** 1.5, 0, 1); d = on - A.X; ic = (d >= 0) & (d < kal) & (v < 1); u = d / np.maximum(kal, .1)
    n = np.roll(tirtik(76, 1, 31, 4, 1)[:, 0], 9 * i); n2 = np.random.RandomState(40 + i).rand(76); sok = (1.5 + 11 * n ** 1.4)[:, None] * (.5 + .9 * v) * (v < .96); arka = (d >= kal * .7) & (d < kal + sok); A.boya(arka, RT[0]); A.boya((d >= kal * .7) & (d < kal + sok * .5), RT[1])
    for r in np.where(n2 > .74)[0]: A.a[r, (d[r] > kal[r] + sok[r] * .2) & (d[r] < kal[r] + sok[r])] = 0; w = int(4 + 9 * n2[r]); x = int(50 + on[r, 0] - kal[r, 0] - sok[r, 0]); 0 < v[r, 0] < .9 and A.a[r, max(0, x - w):max(0, x - 2)].__setitem__(slice(None), RT[0])
    p = np.pad(ic, 1); A.boya((p[1:-1, :-2] | p[:-2, 1:-1] | p[2:, 1:-1]) & ~ic & (d < 1.01) & (A.a[..., 3] == 0), MORK)
    A.boya(ic, RT[0]); A.boya(ic & (u < .8), RT[1]); A.boya(ic & (u < .54), RT[2]); A.boya(ic & (u < .28), RT[3]); return A
@cizim('mermi', 'cinlama', 3)
def _(i):   # çanın dalgası: ileri bakan üç yay; her karede biri parlar
    A = Alan(64, 64, 32, 32)
    for k, (cx, r, w, sy) in enumerate(((-26, 47, 3.6, .62), (-26, 38, 2.8, .6), (-26, 30, 2., .58))):
        X, Y = A.X - cx, A.Y / sy; h = np.hypot(X, Y); q = np.abs(np.degrees(np.arctan2(Y, X))); v = np.clip(q / 50, 0, 1); kal = w * (1 - v ** 2.4) ** .6 * (1.25 if k == i else 1); ic = (q < 50) & (h < r) & (h > r - np.maximum(kal, .9)); u = (r - h) / np.maximum(kal, .9)
        A.boya(ic, RT[0]); A.boya(ic & (u < .72), RT[1]); A.boya(ic & (u < .4), RT[3] if k == i else RT[2])
    return A
@cizim('mermi', 'cark', 4)
def _(i):   # savrulan tırpan: her kare çeyrek tur, ardında ruh halkası
    A = Alan(64, 64, 32, 32); q = 60 - 90 * i; h = np.hypot(A.X, A.Y); th = (np.degrees(np.arctan2(A.Y, A.X)) - q - 2) % 360; p = th / 318
    kal = 9.6 * np.clip(1 - p, 0, 1) ** .8 * np.clip(p / .07, 0, 1) ** .6; ic = (p < 1) & (h < 22.4) & (h > 22.4 - kal); u = (22.4 - h) / np.maximum(kal, .1); ser = (np.floor(22.4 - h).astype(int) * 7919 % 11) / 11.; ic &= ~((ser < .55) & (p > .45) & (u > .3)); A.boya(ic, MORK); A.boya(ic & (u < .8), RT[0]); A.boya(ic & (u < .6), RT[1]); A.boya(ic & (u < .34) & (p < .7), RT[2])
    T = Tuval(64, 64, 32, 32); S = sap((0, 0), q); T.kapsul(S(-19), S(15), 1.35, 1.35, 'ahsap', 0, kay=.12); T.kapsul(S(-20), S(-17.6), 1.9, 1.6, 'altin', 1); T.kapsul(S(11), S(16.4), 2., 2.1, 'altin', 3); T.elips((0, 0), 2.6, 2.6, 'altin', 4)
    dis = [(15.4, -3), (20, 2), (21, 8), (18, 14), (12.4, 18.6), (4.6, 20.6)]; ic_ = [(4.6, 20.6), (11, 15.6), (14.4, 11), (15.4, 6.4), (14, 1.4), (12.6, -1.4)]; T.cokgen([S(*c) for c in dis + ic_], 'celik', 2, 2); T.cokgen([S(x - 1.9, y - .5) for x, y in dis[1:5]] + [S(*c) for c in ic_[:5]], 'celik', 1, 2.1, False); [T.kapsul(S(*dis[k]), S(*dis[k + 1]), .8, .7, 'celik', 4, kay=.6) for k in range(1, 5)]
    d = T.bitir(taban=-99); k = d[..., 3] > 0; A.a[k] = d[k]; return A
@cizim('mermi', 'kazik', 4)
def _(i):   # yerden fışkıran kemik kazıklar: 0 uçlar, 1 taşkın, 2 oturmuş, 3 çatlar
    T = Tuval(72, 96, 36, 14); T.taban = -.5; d = (-42, 2, 0, -2)[i]; T.elips((0, -.6), 15.4, 3, 'ruh', -4, 0, -.12)
    for n, (x, a, b, g, z) in enumerate(((-8.4, 108, 28, 2.4, 0), (8.8, 73, 31, 2.5, 1), (-4.6, 97, 45, 3.1, 4), (5, 83, 49, 3.2, 5), (0, 90, 61, 3.9, 9))):
        S = sap((x, d * b / 61), a); w = lambda t: g * (1.06 - .24 * t) if t < .66 else g * .9 * (1 - t) / .34 * .96 + .12
        def govde(t0, t1, S=S, tr=0):
            X = [t0 + (t1 - t0) * k / 9 for k in range(10)]; l = [S(b * t + (tr if k in (0, 9) and 0 < t < 1 else 0), 0) for k, t in enumerate(X)]; T.cokgen([S(b * t, -w(t)) for t in X] + l[::-1], 'kemik', 1, z, False); T.cokgen([S(b * t, w(t)) for t in X] + l[::-1], 'kemik', 2, z, False)
            T.grup += 1; g_ = T.grup - 1; cizik(T, S(b * (t0 + .02), w(t0) * .5), S(b * min(t1, .72), w(.6) * .5), d=1, g=g_); cizik(T, S(b * .74 if t1 > .8 else b * t0, -.4), S(b * min(t1, .9), 0), d=-1, g=g_)
        if i == 3 and n > 1: k = (.52, .46, .56)[n - 2]; govde(-.05, k, tr=2); R = sap(top(S(b * k, 0), ((-3, 3.2), (3.4, 3), (-1.2, 4.6))[n - 2]), a + (9, -11, 5)[n - 2]); govde(k + .02, 1, lambda x_, y_=0, R=R, k=k: R(x_ - b * k, y_), tr=-2)
        else: govde(-.05, 1)
        T.kapsul(S(b * .27, -w(.27) - .3), S(b * .27, w(.27) + .3), 1.15, 1.15, 'altin', z + 2); T.kapsul(S(b * .33, -w(.33)), S(b * .33, w(.33)), .8, .8, 'pas', z + 2)
    for x, r in ((-13, 1.7), (-7, 2.1), (-2.6, 1.6), (3, 2.), (7.4, 1.7), (12.6, 2.)): T.elips((x, .2), r * 1.3, r, 'kayatas', 14, 14 * x)
    for x, y, h in (((-11, 6, 3), (4, 22, 3), (10, 9, 3), (-3, 24, 2)), ((-13, 9, 3), (13, 14, 3), (2, 3, 2)), ((-12, 20, 3), (12, 25, 3), (-1, 3, 2)), ((-13, 30, 2), (14, 33, 2), (8, 5, 2)))[i]: T.nokta(x, y, 'ruh', 2, 60, 1, h); T.nokta(x, y, 'ruh', 3, 61, 1, 1)
    if i == 3: [T.cokgen([(x, y), (x + b, y + b * .5), (x + b * .4, y + b)], 'kemik', 2, 20) for x, y, b in ((-13, 13, 2.6), (12, 17, 2.8), (9, 40, 2.2), (-11, 43, 2.2))]
    return T
@cizim('mermi', 'yarik', 4)
def _(i):   # koşan yer yarığı: öne yatan levhalar, altından vuran ruh ışığı, savrulan taş
    T = Tuval(80, 72, 42, 18); T.taban = -5; f = i * math.pi / 2; e = lambda k: 2.6 * math.sin(f + k)
    for x, a, b, g, z in ((-13, 101, 13 + e(1), 3.4, 0), (-8, 92, 21 + e(2.6), 4.4, 2), (-1.4, 84, 30 + e(4), 5., 4), (5.4, 70, 27 + e(5.4), 4.8, 6), (10.6, 53, 17 + e(.6), 4., 8)):
        S = sap((x, -4), a); plaka(T, [S(0, -g), S(b * .62, -g * .9), S(b * .84, -g * .3), S(b, g * .1), S(b * .78, g * .74), S(b * .5, g), S(0, g * .9)], 'kayatas', z, 1.6, 2, .04); cizik(T, S(b * .72, -g * .4), S(b * .46, g * .1), S(b * .2, -g * .3))
    for x, b, w in ((-10.6, 9, 1.4), (-4.8, 17, 1.8), (2, 21, 2.2), (8, 14, 1.8)):
        for t, u in ((0, 1.), (1, .7), (2, .42)): isikc(T, [(x - w * u * 1.4, -4), (x + w * u * 1.6, -4), (x + 1.2 + b * .24, -3 + (b + e(x)) * (.45 + .55 * u))], 'ruh', t, 30 + t)
    isik(T, (-16, -2.6), (-10, -1.4), (-5, -3), (1, -1.6), (7, -2.8), (13, -1.4), m='ruh', t=2, z=50); isik(T, (-12, -3.4), (-3, -2.6), (6, -3.4), (12, -2.4), m='ruh', t=3, z=51)
    for x, y, r in (((14, 22, 2.2), (-9, 25, 1.7), (6, 33, 1.5)), ((17, 17, 2.), (-6, 28, 1.6), (9, 34, 1.6)), ((15, 26, 1.8), (-12, 21, 1.9), (3, 34, 1.4)), ((18, 20, 1.6), (-10, 17, 2.), (11, 31, 2.)))[i]: R = yerel((x, y), 40 * i + 30 * x, r); plaka(T, [R(-1, -.6), R(-.4, .9), R(.8, .8), R(1.1, -.3), R(.2, -1.1)], 'kayatas', 12, .9, 2, .1)
    for x, y in (((3, 27), (10, 20)), ((-2, 24), (13, 13)), ((6, 29), (-7, 15)), ((1, 32), (15, 14)))[i]: T.nokta(x, y, 'ruh', 3, 60, 1, 2)
    return T
# ============ EFEKTLER ============
def yumak(A, P, c, k=1., ic=0.):   # daireler birliği: P = [(x, y, r)]; k yarıçap çarpanı, ic merkeze doğru kayma
    m = np.zeros(A.X.shape, bool)
    for x, y, r in P: m |= np.hypot(A.X - x * (1 - ic), A.Y - y * (1 - ic)) < r * k
    if c is not None: A.boya(m, c)
    return m
def yildiz(A, n, R, r, c, egim=0., oran=(1., .62, .84, .55)):   # sivri kollu yıldız
    A.boya(cok(A, [yon(egim + 180 * k / n, r if k % 2 else R * oran[k // 2 % len(oran)]) for k in range(2 * n)]), c)
@cizim('mermi', 'patlama', 6)
def _(i):   # kor patlaması: sivri doğar, lob lob kabarır, ortası oyulur, dumana ve kıvılcıma döner
    A = Alan(110, 110, 55, 55); rg = np.random.RandomState(6); n = 9; Q = [(360 / n * k + rg.uniform(-11, 11), rg.uniform(.78, 1.1), rg.uniform(.78, 1.22)) for k in range(n)]
    if i == 0: [yildiz(A, 9, 25 * u, 10 * u, c, 14) for u, c in ((1, KOR8[2]), (.8, KOR8[4]), (.58, KOR8[6]), (.3, KOR8[7]))]; return A.disla(KOR8[0][:3])
    if i < 4:   # loblar arasından fırlayan diller
        b0, b1, g = ((6, 27, 5.4), (17, 41, 5.6), (30, 44, 3.4))[i - 1]; L = [(yon(a + 18, b0), a + 18 + 7 * w, (b1 - b0) * u, g * w, k * 1.7, 9, 4 * (-1) ** k) for k, (a, u, w) in enumerate(Q) if i < 3 or k % 2]; ates(A, L, KOR8[2:7] if i < 3 else KOR8[2:5], us=1.3)
    if i == 1: lob(A, [(*yon(a, 11.5 * u), 7.6 * w) for a, u, w in Q], (KOR8[2], KOR8[4], KOR8[5], KOR8[6])); lob(A, [(*yon(a * 1.7 + 20, 4.6), 6.6 * w) for a, u, w in Q[::2]], (KOR8[4], KOR8[5], KOR8[6])); A.boya(cok(A, [yon(36 * k + 8, 6.4 if k % 2 else 3.8) for k in range(10)]), KOR8[7])
    if i == 2: lob(A, [(*yon(a, 22 * u), 9.4 * w) for a, u, w in Q], (KOR8[1], KOR8[2], KOR8[4], KOR8[5])); lob(A, [(*yon(a + 21, 12.6), 7.4 * w) for a, u, w in Q], (KOR8[2], KOR8[4], KOR8[5], KOR8[6])); lob(A, [(*yon(a * 1.3, 4.6), 5.6) for a, u, w in Q[::3]], (KOR8[1], KOR8[2], KOR8[4]))
    if i == 3: lob(A, [(*yon(a, 28.6 * u), 9.4 * w) for a, u, w in Q], (DUM[1], KOR8[1], KOR8[2], KOR8[4])); lob(A, [(*yon(a + 19, 24 * u), 5.6 * w) for a, u, w in Q[::2]], (DUM[1], KOR8[1], KOR8[2], KOR8[4])); h = np.random.RandomState(9); A.boya(yumak(A, [(*yon(40 * k + 12, 10.6), 17 * h.uniform(.4, .56)) for k in range(9)] + [(0, 0, 13)], None), (0, 0, 0, 0))
    if i > 3:
        d, r = ((32.5, 7.8), (36, 4.8))[i - 4]; P = [(*yon(a, d * u), r * w) for a, u, w in Q] + [(*yon(a + 17, d * u * .94), r * .62 * w) for a, u, w in Q[::2] if i < 5]
        for c, k, o in zip((DUM[0], DUM[1], DUM[2], KOR8[1]) if i == 4 else (DUM[0], DUM[1], DUM[2]), (1., .84, .62, .42), (0, .02, .05, .1)): yumak(A, P, c, k, o)
        A.boya(yumak(A, [(x * 1.02 - r * .5, y * 1.02 - r * .42, r * (.62 if i == 4 else .7)) for x, y, r in P], None), (0, 0, 0, 0))   # duman yer yer yenir
    A.a[~ayikla(A.a[..., 3] > 0, 7)] = 0; A.disla(KOR8[0][:3] if i < 3 else CIZGI)
    for k in range(12): a = 30 * k + rg.uniform(-9, 9); u = (27, 37, 41, 43, 45)[i - 1] * rg.uniform(.82, 1.); L = (3, 4, 4, 3, 1.4)[i - 1]; k % (1 if i < 4 else 2) == 0 and (A.cizgi(yon(a, u - L), yon(a, u), .3, 1.1 if i < 4 else .8, KOR8[4]), A.cizgi(yon(a, u - L * .4), yon(a, u), .2, .7, KOR8[6 if i < 4 else 5]))
    return A
def kemikparca(A, c, a, b, tur):   # savrulan kemik kırığı: uzun kemik, kaburga ya da kıymık
    T = Tuval(A.a.shape[1], A.a.shape[0], A.kx, A.ky); d = yon(a, b * .5)
    if tur == 0: kemik(T, (c[0] - d[0], c[1] - d[1]), (c[0] + d[0], c[1] + d[1]), 1.25)
    elif tur == 1: n = [top(c, yon(a + q, b * .55)) for q in (-70, -20, 30, 80)]; [T.kapsul(n[k], n[k + 1], 1.1, .9, 'kemik', 5) for k in range(3)]
    else: T.cokgen([(c[0] - d[0], c[1] - d[1]), top(c, yon(a + 90, 1.6)), (c[0] + d[0], c[1] + d[1]), top(c, yon(a - 90, 1.3))], 'kemik', 3, 5)
    r = T.bitir(taban=-999); k = r[..., 3] > 0; A.a[k] = r[k]
@cizim('mermi', 'patlama_ruh', 6)
def _(i):   # ruh patlaması: kıvrılan ruh dilleri çiçek gibi açılır, ortası boşalır, kemik kırıkları savrulur
    A = Alan(116, 116, 58, 58); rg = np.random.RandomState(3); n = 9; W = lambda c: (*RUH8[c][:3], 255)
    if i == 0: [yildiz(A, 7, 25 * u, 8 * u, c, 6, (1., .7, .86)) for u, c in ((1, MORK), (.86, RT[0]), (.64, RT[1]), (.42, RT[2]), (.22, RT[3]))]; return A
    b0, b1, g, kat = ((2, 27, 7., 5), (8, 38, 7.4, 5), (17, 43, 7.4, 4), (27, 45, 6., 3), (34, 46, 4., 2))[i - 1]
    L = [(yon(a, b0), a + 6 * i, (b1 - b0) * rg.uniform(.78, 1.06), g * rg.uniform(.85, 1.12), rg.uniform(0, 6), 10, 4 + i) for a in (360 / n * k + rg.uniform(-7, 7) for k in range(n))]
    ates(A, L, (MORK, RT[0], RT[1], RT[2], RT[3])[:kat], ((1., 1.), (.78, .9), (.55, .72), (.34, .52), (.2, .34)), 1.3, 0 if i < 3 else .42)
    if i < 3: h = np.hypot(A.X, A.Y); [A.boya(h < r, c) for r, c in zip(((14, 11.6, 8.4), (15.5, 13.5, 11.5))[i - 1], (RT[1], RT[2], RT[1] if i == 1 else RUH8[1]))]; i == 1 and yildiz(A, 8, 8, 3.4, RT[3], 11)
    if i == 2: A.boya(np.hypot(A.X, A.Y) < 9.6, (0, 0, 0, 0))
    for k in range(8): a = 45 * k + 20 + rg.uniform(-12, 12); u = (13, 25, 34, 40, 44)[i - 1] * rg.uniform(.8, 1.02); i < 5 and (k % 2 == 0 or i < 4) and kemikparca(A, yon(a, u), a * 2 + 50 * i, (6.4, 7, 6.4, 5)[i - 1] * rg.uniform(.8, 1.1), k % 3)
    for k in range(10): a = 36 * k + rg.uniform(-9, 9); u = (28, 38, 43, 46, 48)[i - 1] * rg.uniform(.86, 1.); x, y = yon(a, u); A.boya(np.abs(A.X - x) + np.abs(A.Y - y) < (1.9 if i < 4 else 1.2), RT[2 if k % 2 else 1])
    return A
def buzkama(A, c, a, b, g, t=0):   # iki yüzlü buz kaması (dış çizgisiz)
    F = sap(c, a); o = b * .4; A.boya(cok(A, [F(0, 0), F(o, -g), F(b, 0), F(o, g)]), BUZ8[2 - (t > 1)]); u = yon(a + 90); L = u[0] * .45 + u[1] * .9 > 0; A.boya(cok(A, [F(.6, 0), F(o, (g - .6) * (-1 if L else 1)), F(b - 1, 0)]), BUZ8[(5, 4, 3)[t]]); A.cizgi(F(b * .12, 0), F(b * .9, 0), .45, .3, BUZ8[(7, 6, 5)[t]])
@cizim('mermi', 'patlama_buz', 6)
def _(i):   # buz kırığı: diken diken açılır, kamalar kopup dışa savrulur, kırağı kalır
    A = Alan(116, 116, 58, 58); rg = np.random.RandomState(12); n = 12; Q = [(360 / n * k + rg.uniform(-9, 9), rg.uniform(.66, 1.05) * (1.1 if k % 3 == 0 else .9), rg.uniform(.8, 1.2)) for k in range(n)]
    if i == 0: [yildiz(A, 8, 23 * u, 9 * u, c, 11) for u, c in ((1, BUZ8[2]), (.8, BUZ8[4]), (.55, BUZ8[5]), (.3, BUZ8[7]))]; return A.disla(BUZ8[0][:3])
    b0, b1, g = ((0, 28, 4.4), (4, 38, 5.), (22, 42, 4.2), (32, 46, 3.2), (40, 48, 2.))[i - 1]
    for a, u, w in sorted(Q, key=lambda q: q[1]): buzkama(A, yon(a, b0 * u), a + (0 if i < 3 else rg.uniform(-34, 34)), (b1 - b0) * (u if i < 4 else 1) * (1 if i < 3 else .8), g * w, min(2, i // 2 if i > 1 else 0))
    if i == 1: [yildiz(A, 9, 15 * u, 10 * u, c, 20) for u, c in ((1, BUZ8[4]), (.72, BUZ8[5]), (.4, BUZ8[7]))]
    if i == 2: yildiz(A, 9, 13, 8, BUZ8[3], 4); A.boya(cok(A, [yon(40 * k + (9 if k % 2 else 0), 8 if k % 2 else 10) for k in range(9)]), (0, 0, 0, 0))
    if i > 2:
        for k in range(14): a = 25.7 * k + rg.uniform(-9, 9); u = (17, 26, 34)[i - 3] * rg.uniform(.6, 1.15); q = yon(a, u); A.boya(cok(A, [top(q, yon(a + z, 2.6 if i < 5 else 1.8)) for z in (0, 130, 215)]), BUZ8[4 + k % 3])
    A.disla(BUZ8[0][:3])
    for k in range(9): a = 40 * k + 13; x, y = yon(a, (24, 36, 41, 44, 40)[i - 1] * rg.uniform(.8, 1.1)); x, y = int(x), int(y); z = 2 if k % 3 == 0 and i in (2, 3, 4) else 1; A.boya(((np.abs(A.i - x) < z) & (A.j == y)) | ((np.abs(A.j - y) < z) & (A.i == x)), BUZ8[6])
    return A
@cizim('mermi', 'kalkanruh', 3)
def _(i):   # içi boş ruh kabuğu: yalnız kenar; üç parıltı ve dört rün döner
    A = Alan(60, 76, 30, 38); h = np.hypot(A.X / 22.4, A.Y / 29.4); th = np.degrees(np.arctan2(A.Y / 29.4, A.X / 22.4)); d = (1 - h) * 25; s = (th + 40 * i) % 120
    A.boya((d > 0) & (d < 1.1), RT[0]); A.boya((d >= 1.1) & (d < 2.1) & (s < 78), RT[1]); A.boya((d > 0) & (d < 2.6) & (s < 46), RT[1]); A.boya((d > .3) & (d < 2) & (s > 5) & (s < 36), RT[3]); A.boya((d >= 2.4) & (d < 4.2) & (s > 8) & (s < 34) & ((A.i + A.j) % 2 == 0), RT[0]); A.boya((d > 0) & (d < 1.4) & (s > 104) & (A.i % 3 > 0), (0, 0, 0, 0))
    for k in range(4): a = math.radians(90 * k + 45 - 30 * i); x, y = 22.4 * math.cos(a), 29.4 * math.sin(a); r = np.abs(A.X - x) + np.abs(A.Y - y); A.boya(r < 4., RT[0]); A.boya(r < 2.9, RT[2]); A.boya(r < 1.2, MORK)
    return A
KANT = [renk('kan', 0), renk('kan', 1), renk('kan', 2), renk('kemik', 2), renk('kemik', 3)]
@cizim('mermi', 'hasathalka', 5)
def _(i):   # Eski Çırak'ın tam dönüşü: yerde yatık dev hilal halka; önü kalın ve parlak, arkası ince ve koyu
    A = Alan(280, 110, 140, 10); R, sy, cx, cy = 125.5, .345, 0, 44.5; X, Y = A.X - cx, (A.Y - cy) / sy; r = np.hypot(X, Y); th = np.degrees(np.arctan2(Y, X)); on = np.clip(.5 - np.sin(np.radians(th)) * .5, 0, 1); bas, uz, kal, ciz = ((-20, 250, 1., .12), (-150, 350, .96, .26), (80, 356, .64, .5), (-40, 350, .5, .56), (180, 330, .34, .74))[i]
    p = ((bas - th) % 360) / uz; k = (17 + 25 * on) * kal * np.clip(1 - p, 0, 1) ** .55 * np.clip(p / .05 + .15, 0, 1); d = R - r; ic = (p < 1) & (d >= 0) & (d < k) & (k > .8); u = d / np.maximum(k, .01)
    q = np.floor(d).astype(int); ser = (q * 7919 % 13) / 13.; ic &= ~((ser < ciz) & (p > .55 - .5 * ciz) & (u > .16)); ic &= ~((((th + q * 37) % 47) < 47 * ciz * .42) & (i > 1))
    A.boya(ic, KANT[0]); A.boya(ic & (u < .84), KANT[1]); A.boya(ic & (u < .6), KANT[2]); A.boya(ic & (u < .34) & ((on > .3) | (u < .2)), KANT[3]); A.boya(ic & (u < .17) & (on > .34), KANT[4]); A.a[~ayikla(A.a[..., 3] > 0, 4 if i < 2 else 12)] = 0
    rg = np.random.RandomState(i); [A.boya(np.abs(A.X - x) + np.abs(A.Y - y) < 1.6, KANT[3 if k % 3 else 2]) for k, (x, y) in enumerate((math.cos(a) * 131 * v, cy + math.sin(a) * 131 * sy * v) for a, v in zip(rg.uniform(3.3, 6.1, 9), rg.uniform(.8, 1.03, 9))) if i > 0 and y > 1]; A.boya(A.Y < -1, (0, 0, 0, 0)); return A
@cizim('mermi', 'nefes', 4)
def _(i):   # Ocak Anası'nın nefesi: ağızda dar ve ak, uçta geniş; kor yumakları ağızdan uca akar, uçta kısa dillere ayrılır
    A = Alan(214, 90, 8, 45); s = 26.; f = i / 4; w = lambda x: 2. + .148 * x; T = lambda x: KOR8[4:8] if x < 44 else (KOR8[2],) + tuple(KOR8[4:7]) if x < 96 else (KOR8[1], KOR8[2], KOR8[4], KOR8[5])
    L = [(x, y * (w(x) - 2) * .76, (2.6 + .082 * x) * (1 + .12 * math.sin(x * .1 + y * 2)) * min(1, (190 - x) / 60)) for y, o in ((1, 0), (-1, .5), (0, .25), (.55, .75), (-.5, .1)) for x in ((j + o + f) * s for j in range(-1, 8)) if 5 < x < 156]
    ates(A, [((x, y * .148 * x), 10 * y + 4 * math.sin(1.57 * i + q), b * (1 + .2 * math.sin(1.57 * i + q)), g, 1.57 * i + q, 8, 2 * y) for x, y, b, g, q in ((122, .98, 46, 7, 0), (134, .38, 46, 7.6, 2.2), (134, -.32, 48, 7.6, 4.3), (122, -.96, 46, 7, 1.2), (82, 1.1, 34, 5, 3.3), (82, -1.08, 34, 5, 5.2))], KOR8[1:7], ((1., 1.), (.84, .9), (.66, .78), (.48, .64), (.3, .48), (.16, .3)), us=1.3)
    for l in sorted(L, key=lambda l: -l[0] - 12 * abs(l[1] / w(l[0]))): lob(A, [l], T(l[0]))
    for c, k, L_ in ((KOR8[5], 1., 104), (KOR8[6], .74, 88), (KOR8[7], .46, 66)):   # ak çekirdek
        X = np.linspace(0, L_, 16); g = [(2.2 + .06 * x) * k * (1 - (x / L_) ** 3) * (1 + .22 * math.sin(x * .24 - i * 1.57)) for x in X]; A.boya(cok(A, [(x, v + math.sin(x * .12 - i * 1.57) * x * .02) for x, v in zip(X, g)] + [(x, -v + math.sin(x * .12 - i * 1.57) * x * .02) for x, v in list(zip(X, g))[::-1]]), c)
    A.boya(A.X < -.5, (0, 0, 0, 0)); A.disla(KOR8[0][:3]); rg = np.random.RandomState(2)
    for k in range(12): x = 70 + (rg.uniform(0, 110) + 27.5 * i) % 110; y = rg.choice((-1, 1)) * (w(x) * rg.uniform(.9, 1.08) + 2); a = math.degrees(math.atan2(y, x)); A.cizgi((x, y), top((x, y), yon(a, 4.4)), 1., .3, KOR8[5]); A.cizgi((x, y), top((x, y), yon(a, 2)), .5, .3, KOR8[6])
    return A
def lob(A, L, T, kay=.3):   # patlama yumağı: her lobun kendi tonları var, ışık merkezden vurur; L = [(x, y, r)] arkadan öne
    for x, y, r in L:
        h = math.hypot(x, y) or 1
        for k, c in enumerate(T): s = r * (1 - k * .23); u = min(h, r * k * .2) * kay * 3; A.boya(np.hypot(A.X - x + x / h * u, A.Y - y + y / h * u) < s, c)
# ============ DÜNYA NESNELERİ (kök taban orta; başka yerdeyse çizimin yanında yazar) ============
SIS = R8(0x0d0b1c, 0x141430, 0x1b2450, 0x22466e, 0x2a7690, 0x3aa4b4)
def blok(T, x0, y0, x1, y1, m='tas', z=0, ic=1, kir=(), kal=1.5, pah=.7):   # yontma taş: köşeleri pahlı; kir: kopmuş köşeler (0 sol alt, 1 sağ alt, 2 sağ üst, 3 sol üst)
    p = []
    for k, (x, y, a, b) in enumerate(((x0, y0, 1, 1), (x1, y0, -1, 1), (x1, y1, -1, -1), (x0, y1, 1, -1))):
        q = 2.6 if k in kir else pah; c = [(x + a * q * 1.2, y), (x, y + b * q)] if k not in kir else [(x + a * q * 1.5, y), (x + a * q * .7, y + b * q * .8), (x, y + b * q * 1.3)]; p += c if k in (1, 3) else c[::-1]
    plaka(T, p, m, z, kal, ic); return T.grup - 1
def mumcuk(T, x, y, b, r=1.2, z=20): T.kapsul((x, y + r * .5), (x, y + b), r, r * .92, 'mum', z, kay=.1); T.elips((x + .2, y + .3), r * 1.7, .9, 'mum', z + .2, 0, -.25)
def mumalevi(T, x, y, i, b=5., z=60): alev(T, (x, y), 90 + 9 * math.sin(i * 1.57 + x), b + .9 * math.sin(i * 1.57 * 1 + x * 2), 1.25, i * 1.57 + x, z, 'kor', 10, 0, 1)
def tas_(T, taban=-1.4):   # Tuval -> Alan: üstüne ışık, sis ve elle piksel eklenebilsin
    A = Alan(T.w, T.h, T.kx, T.ky); A.a[:] = T.bitir(taban=taban); return A
def pal(*c): return {a: (*hx(MAL[m][t]), 255) for h, m in zip(c[::2], c[1::2]) for t, a in enumerate(h)} | {'k': (*CIZGI, 255), 'g': (*hx(MAL['gece'][0]), 255)}   # pal('0123', 'kemik', 'qrst', 'ruh'): harf -> ton
def koy(A, satir, p, x, y, ters=False):   # elle piksel parçayı A üstüne koyar: (x, y) üst orta
    h, w = A.a.shape[:2]; g = max(map(len, satir)); x0, y0 = int(round(A.kx + x - g / 2)), int(round(h - A.ky - y))
    for j, l in enumerate(satir):
        for i, c in enumerate(l[::-1] if ters else l):
            if c in p and 0 <= y0 + j < h and 0 <= x0 + i < w: A.a[y0 + j, x0 + i] = p[c]
KAFA = ('....kkkkk....', '..kk23333kk..', '.k122333332k.', 'k12233333332k', 'k12222333322k', 'k1kkk222kkk2k', 'k1kqk121kqk1k', 'k0kkk1k1kkk1k', '.k011kkk110k.', '..k0111110k..', '..k1k2k2k1k..', '..k1k2k2k1k..', '...kkkkkkk...')
KP = pal('0123', 'kemik', 'qrst', 'ruh')
KAFAB = ('...kk..kkkk.kk...', '..k23kk2233k33k..', '.k1223322333333k.', '.k1122233333333k.', 'k112222333333332k', 'k112222233333322k', 'k11kkk12223kkk22k', 'k1kkqkk122kkqkk2k', 'k1kqrqk121kqrqk2k', 'k0kkqkk1k1kkqkk1k', 'k00kkk11k11kkk10k', '.k00111kkk11100k.', '..kk011212110kk..', '...k1k2k3k2k1k...', '...k1k2k2k2k1k...', '....kkkkkkkkk....')
KAFAS = ('..kkkkk..', '.k23333k.', 'k1233332k', 'k1kk2kk2k', 'k0kk1kk1k', '.k01k10k.', '..k2k2k..', '..kkkkk..')
def orakcik(T, s, z, kir=None, m='celik'):   # sunağın arkasından yükselen tırpan ağzı; kir: kırık uç oranı
    D = [(12, 22), (19.4, 28), (22.6, 36), (21, 45), (15.6, 52.4), (6.4, 58)]; I = [(12, 22), (15.6, 29.6), (17, 36), (15.6, 43.4), (11.6, 50), (6.4, 58)]
    if kir: D, I = D[:kir] + [(18.4, 47.6)], I[:kir] + [(16.2, 45.4)]
    T.cokgen([(s * x, y) for x, y in D + I[::-1]], m, 1, z, False); g = T.grup; T.cokgen([(s * x, y) for x, y in D] + [(s * (x * .62 + a * .38), y * .62 + b * .38) for (x, y), (a, b) in list(zip(D, I))[::-1]], m, 2 if s > 0 else 1, z, False); T.grup += 1; cizik(T, *[(s * (x - .9), y) for x, y in D[1:]], d=1, g=g); return g
@cizim('nesne', 'kapi', 5)
def _(i):   # sivri kemerli taş geçit: kilit taşı kafatası; 0–3 içinde ağır dönen ruh sisi, 4 zincirli ve üç mühürlü
    T = Tuval(76, 92, 38, 14); ic = [(-13, -1), (-13, 37), (-11.6, 43), (-7.4, 49), (0, 55), (7.4, 49), (11.6, 43), (13, 37), (13, -1)]
    for s in (-1, 1):   # ayaklar: kaide, üç blok, başlık
        X = lambda a, b: (min(s * a, s * b), max(s * a, s * b))
        for y0, y1, a, b, kir in ((6, 15, 12.6, 21, ()), (15, 25, 13, 21.6, (0,) if s < 0 else ()), (25, 35, 12.6, 21, (2,) if s > 0 else ())): x0, x1 = X(a, b); blok(T, x0, y0, x1, y1, 'tas', 2, 1, kir)
        x0, x1 = X(11.4, 23.2); blok(T, x0, -1, x1, 6.4, 'tas', 4, 1, (3,) if s < 0 else (), 1.8); x0, x1 = X(11.2, 23); blok(T, x0, 35, x1, 39.6, 'tas', 4, 2, (2,) if s > 0 else (), 1.4)
        D = [(23, 39.6), (22.4, 47), (17.6, 54.6), (10.4, 60.6), (3, 64)]; I = [(13, 39.6), (11.6, 44), (8.4, 48.6), (4, 52.8), (1, 55)]   # kemer taşları
        for k in range(4): plaka(T, [(s * D[k][0], D[k][1]), (s * D[k + 1][0], D[k + 1][1]), (s * I[k + 1][0], I[k + 1][1]), (s * I[k][0], I[k][1])], 'tas', 2 + k * .4, 1.5, 1 + (k % 2 == 0 and s > 0))
    cizik(T, (-20, 33), (-17, 29), (-18, 26), (-15, 21), g=0); cizik(T, (17, 13), (16, 9), (19, 6), g=0); cizik(T, (15, 23), (18, 19), (17, 16), g=0); cizik(T, (-19, 48), (-15, 47), (-13, 50), g=0)
    yosun(T, [(-21.6, 35, 6), (-18.6, 35, 9), (-15.4, 35, 4), (19.4, 6, 3), (21.6, 6.4, 4)], z=12, sal=1.); [T.elips((x, y), a, b, 'curuk', 11, 0, -.1) for x, y, a, b in ((-18, 39.8, 4.6, 1.3), (20, 6.8, 3, 1.2), (-21, 6, 2, 1.1))]
    kemik(T, (15.4, .8), (21.6, 1.4), 1., 14)
    if i == 4:   # mühür: dört köşeye gergin zincir, ortada üç yuvalı kilit
        [zincir(T, [(s * 13.4, y), (0, 25)], 'demir', 10, 1.9, 3.5, .08) for s in (-1, 1) for y in (6, 44)]; T.elips((0, 25), 9.6, 9.6, 'demir', 14, 0, -.1); T.elips((0, 25), 7.8, 7.8, 'siyah', 16, 0, -.2)
        for k in range(3): q = top((0, 25), yon(90 + 120 * k, 4.3)); halka(T, q, 3., 3., 1.3, 'tunc', 24); T.elips(q, 1.8, 1.8, 'gece', 23); isikc(T, [top(q, d) for d in ((-1.2, 0), (0, 1.4), (1.2, 0), (0, -1.4))], 'lila', 1, 60); T.nokta(q[0] - .5, q[1] + .5, 'lila', 3, 61)
    r = tas_(T); A = Alan(76, 92, 38, 14); m = cok(A, ic) & (r.a[..., 3] == 0) & (A.Y > -1.4)
    u, v = A.X / 13.5, (A.Y - 25) / 29; h = np.hypot(u, v); th = np.arctan2(v, u); A.boya(m, SIS[0])
    if i < 4:
        s = np.sin(2 * th + 6.4 * h - i * math.pi / 2) + .35 * np.sin(4 * th - 9 * h + i * math.pi); g = s * .9 + (1 - h) * 1.5
        for t, e in ((1, -.35), (2, .3), (3, .92), (4, 1.62), (5, 2.2)): A.boya(m & (g > e) & (h < 1.06 - .1 * t), SIS[t])
        for x, y, f in ((-7, 8, 0), (6, 14, 1), (-4, 33, 2), (7, 36, 3), (1, 6, 2)): q = (i + f) % 4; q < 3 and A.boya(m & (A.i == x) & ((A.j == y + q * 3) | ((A.j == y + q * 3 + 1) & (q == 1))), SIS[5] if q == 1 else SIS[4])
    k = r.a[..., 3] > 0; A.a[k] = r.a[k]; koy(A, KAFA, KP | ({'q': KP['g']} if i == 4 else {}), 0, 67); return A
@cizim('nesne', 'kuyu', 4)
def _(i):   # dipsiz kuyu: kafatası kilitli taş bilezik, ağzında dönen ruh sisi; demir kemerden kuyuya inen zincir ağır ağır salınır
    T = Tuval(92, 96, 46, 14); f = i * math.pi / 2; q = 1.2 * math.sin(f)
    for s in (-1, 1): plaka(T, [(s * 25.4, 16), (s * 29.4, 16), (s * 28, 56), (s * 24.6, 56)], 'demir', 1, 1.3, 2); [plaka(T, [(s * 24, y - 1.4), (s * 30.4, y - 1.4), (s * 30.4, y + 1.4), (s * 24, y + 1.4)], 'demir', 2, 1., 2) for y in (30, 46)]; T.elips((s * 26.4, 58), 2.8, 2.8, 'demir', 3, 0, -.1)
    for p, r in (([(-26.4, 58), (-19, 65), (-9, 69), (0, 70), (9, 69), (19, 65), (26.4, 58)], 1.9),): [T.kapsul(u, v, r, r, 'demir', 1.6, kay=.1) for u, v in zip(p, p[1:])]
    [T.cokgen([(x - 1.6, y), (x + 1.6, y), (x + s * .8, y + 5.6)], 'demir', 2, 1.4) for x, y, s in ((-15, 67, -1), (15, 67, 1), (0, 71, 0))]
    zincir(T, [(0, 69), (q * .5, 45), (q, 21)], 'demir', 2.4, 1.9, 3.5, .08)
    halka(T, (0, 20), 27, 8, 5., 'tas', 6)      # bileziğin üst yüzü
    for k, (x0, x1) in enumerate(((-25.4, -15), (-15, -5.4), (5.4, 14.4), (14.4, 25.4))): blok(T, x0, 8.6 + abs(x0 + x1) * .02, x1, 16.4 + abs(x0 + x1) * .05, 'tas', 8, 1 + k % 2, (0,) if k == 1 else (), 1.7)
    for k, (x0, x1) in enumerate(((-23.6, -11.6), (-11.6, 1), (1, 12.4), (12.4, 23.6))): blok(T, x0, -1, x1, 8.6, 'tas', 8.4, 1 + (k + 1) % 2, (1,) if k == 2 else (), 1.7)
    yosun(T, [(-21, 16, 6), (-17.6, 14.6, 9), (17, 14.4, 5), (20.6, 15.6, 8), (-6, 7, 3)], z=14, sal=1.); [T.elips((x, y), b, 1.2, 'curuk', 13, 0, -.1) for x, y, b in ((-19, 17, 4.4), (19, 17, 3.6), (9, 8.6, 3))]
    kemik(T, (12, .4), (19, 1), 1., 16); A = tas_(T, -1.6); r = A.a[..., 3] > 0; h = np.hypot(A.X / 22.4, (A.Y - 20.4) / 4.9); m = h < 1; z = np.zeros_like(m); z[:, :] = (np.abs(A.X - q) < 2.6) & (A.Y > 17.4)
    th = np.arctan2((A.Y - 20.4) * 4, A.X); g = np.sin(2 * th + 6 * h - f) + (1 - h) * 1.6; A.boya(m & ~(z & r), SIS[0])
    for t, e in ((1, -.5), (2, .2), (3, .8), (4, 1.4), (5, 1.9)): A.boya(m & ~(z & r) & (g > e) & (h < 1.04 - .08 * t), SIS[t])
    for x, y, k in ((-14, 25, 0), (-7, 30, 2), (9, 27, 1), (15, 24, 3), (4, 36, 0)): u = (i + k) % 4; u < 3 and A.boya((A.i == x) & ((A.j == y + u * 4) | ((A.j == y + u * 4 + 1) & (u == 1))), SIS[5] if u == 1 else SIS[4])
    koy(A, KAFA, KP, 0, 18.4); return A
SAAT = ('ccccccccc', '.a.....c.', '..aqqqc..', '...aqc...', '....q....', '...aqc...', '..a...c..', '.a.qqq.c.', 'ccccccccc')
@cizim('nesne', 'sunak', 4)
def _(i):   # dinlenme sunağı: kırık basamaklar, kum saati kabartması, tepesi açık kafatasında ruh alevi, ardında biri kırık iki tırpan ağzı
    T = Tuval(84, 92, 42, 14); f = i * math.pi / 2
    orakcik(T, 1, -6); orakcik(T, -1, -6, 3)
    blok(T, -27, -1, 26, 4.6, 'tas', 8, 2, (2,), 1.6); g = T.grup - 1; cizik(T, (-9, 4.6), (-7, 2), (-10, -1), d=-2, g=g); cizik(T, (14, 4.6), (12, 1.6), (15, 0), d=-2, g=g)
    blok(T, -20.4, 4, 21, 9.6, 'tas', 6, 1, (3,), 1.5); g = T.grup - 1; cizik(T, (9, 9.6), (11, 7), (8, 4.6), g=g); cizik(T, (-15, 9), (-13, 6), g=g)
    blok(T, -12, 9, 12, 20.6, 'tas', 4, 1, (), 1.6); g = T.grup - 1; blok(T, -14.6, 19.6, 14.8, 24, 'tas', 7, 2, (1,), 1.4); cizik(T, (-9, 18), (-8, 14), (-10, 11), g=g); cizik(T, (9, 13), (8, 11), g=g)
    yosun(T, [(-19, 9.2, 4), (-16.6, 9.2, 6), (19, 4.4, 3), (16.4, 4.4, 2)], z=14, sal=1); [T.elips((x, y), a, 1.2, 'curuk', 13, 0, -.1) for x, y, a in ((-17.4, 9.8, 3.4), (18.4, 4.8, 4), (-25, 4.8, 2))]
    for x, y, b in ((-24, 4.4, 5), (-20.4, 4.4, 8), (17.4, 9.4, 6), (24, 4, 7), (20.8, 4.4, 4)): mumcuk(T, x, y, b, 1.25)
    for x, y in ((-24, 10.6), (-20.4, 13.6), (17.4, 16.6), (24, 12.2)): mumalevi(T, x, y, i, 5.)
    kemik(T, (3, .4), (10, 1), .95, 16)
    A = tas_(T, -1.6); B = Alan(84, 92, 42, 14); koy(A, SAAT, pal('abcd', 'tas') | {'q': RUH8[2]}, .5, 19)
    ates(B, [((0, 34), 90 + 5 * math.sin(f), 24 + 1.6 * math.sin(f * 1 + 1), 6.4, f, 11, 0), ((-3.6, 34), 100, 15 + 2.4 * math.sin(f + 2), 4., f + 2, 12, 2), ((3.8, 34), 80, 17 + 2.4 * math.sin(f + 4), 4., f + 4, 12, -2)], RUH8[1:8], ((1., 1.), (.84, .9), (.68, .78), (.5, .64), (.34, .48), (.2, .32)), 1.6)
    q = 54 + (i * 2) % 4; B.boya((B.i == (-4, 3, 5, -2)[i]) & ((B.j == q) | (B.j == q - 1)), RUH8[4]); B.disla(RUH8[0][:3]); k = B.a[..., 3] > 0; A.a[k] = B.a[k]
    p = KP | ({'q': KP['r'], 'r': KP['s']} if i % 2 else {'r': KP['t'], 'q': KP['q']}); koy(A, KAFAB, p, 0, 40); return A
@cizim('nesne', 'sandik', 3)
def _(i):   # tabut sandık: ayak ucu dar, omzu geniş kapak, üstünde kemik haç, önünde kafatası kilit; 1 aralık, ruh ışığı sızar; 2 boş, kapak arkaya dikili
    T = Tuval(60, 60, 30, 16); K = [(-14.4, 9.6), (-13, 14.2), (2.6, 20), (12, 17.4), (14.4, 11.4), (5.4, 7.2)]; o, m_, b = (-14.4, 9.6), (5.4, 7.2), (14.4, 11.4)
    plaka(T, [o, m_, (5.4, -1), (-13.8, 1)], 'ahsap', 4, 1.3, 1, -.04); g = T.grup - 1; cizik(T, (-14, 5.4), (5, 3), g=g); plaka(T, [m_, b, (13.8, 2.6), (5.4, -1)], 'ahsap', 4, 1.2, 2, 0); cizik(T, (6, 3.2), (14, 7), g=T.grup - 1)
    for x in (-10.6, 2.6): y = lambda x: 9.6 - (x + 14.4) * .121; plaka(T, [(x - 1.1, y(x - 1.1)), (x + 1.1, y(x + 1.1)), (x + 1.1, y(x) - 8.6), (x - 1.1, y(x) - 8.5)], 'demir', 6, .8, 2)
    def kapak(G, z, kal=2.):
        T.cokgen([G(*o), G(*m_), G(*b), G(b[0], b[1] - kal), G(m_[0], m_[1] - kal), G(o[0], o[1] - kal)], 'ahsap', 0, z - .5); plaka(T, [G(*p) for p in K], 'ahsap', z, 1.4, 2, 0); g = T.grup - 1
        [cizik(T, G(*p), G(*q), g=g) for p, q in (((-13.4, 11.4), (4.4, 11)), ((4.4, 11), (13.6, 13.4)), ((-12.6, 13), (3.4, 16)))]; return g
    if i < 2:
        R = yerel((-14.4, 9.6), 8 if i else 0); G = lambda x, y: top(R(x + 14.4, y - 9.6), (0, 1.4 if i else 0))
        if i: isikc(T, [o, m_, b, (14.2, 15.4), (5, 13)], 'ruh', 1, 5); isikc(T, [(-8, 9), (5.4, 7.6), (13.8, 11.4), (13, 13.4), (5, 10.6)], 'ruh', 3, 5.1)
        kapak(G, 10); [T.kapsul(G(*p), G(*q), 1.15, 1.15, 'kemik', 13) for p, q in (((-8.6, 11.6), (10.4, 14.2)), ((4.8, 10), (2.6, 17)))]; [T.elips(G(*p), 1.5, 1.5, 'kemik', 13.2) for p in ((-8.8, 11.6), (10.6, 14.2), (4.9, 9.8), (2.5, 17.2))]
        A = tas_(T, -1.6); koy(A, KAFAS, KP, -3.6, 12.6 if i == 0 else 15)
        if i: [A.boya((A.i == x) & ((A.j == y) | (A.j == y + 1)), RUH8[c]) for x, y, c in ((-3, 24, 5), (6, 27, 4), (12, 25, 6), (15, 20, 5), (1, 28, 6))]
        return A
    plaka(T, [(-13.2, 13), (-14, 18.4), (1.6, 28.6), (12.8, 23.4), (12.6, 16.6), (2.6, 18.6)], 'ahsap', 1, 1.5, 1); T.cokgen([(-11.8, 14.6), (-12.2, 17.8), (1.8, 26.4), (11, 22.2), (11, 17), (2.6, 18.6)], 'kadife', 1, 1.2); cizik(T, (-12, 16), (2, 22.4), (11, 19.4), d=-1); [T.nokta(x, y, 'altin', 2, 30) for x, y in ((-7, 17.6), (-1, 21.4), (4, 23.4), (8.6, 21))]
    plaka(T, K, 'ahsap', 3, 1.2, 2); T.cokgen([(-12.2, 10.4), (-11.4, 13.4), (2.6, 18), (11, 15.8), (12.6, 11.8), (5.4, 8.8)], 'siyah', 0, 3.4); T.cokgen([(-11.4, 13.4), (2.6, 18), (11, 15.8), (10.4, 14.2), (2.8, 16), (-10.6, 12)], 'kadife', 0, 3.5)
    A = tas_(T, -1.6); koy(A, ('.kkk..', 'k23kk.', 'kkk12k', '..kkk.'), KP, 7, 1.6); return A
@cizim('nesne', 'gecit', 4)
def _(i):   # demir parmaklık: 0 kapalı … 3 yukarı çekilmiş, yalnız uçları görünür (kare başına 19 piksel)
    T = Tuval(28, 90, 14, 8); d = 19 * i
    for x in (-5., 0, 5.): T.kapsul((x, d + 5), (x, 76), 1.35, 1.35, 'demir', 4, kay=.1); T.cokgen([(x - 1.5, d + 7), (x - 1.1, d + 3), (x, d - .6), (x + 1.2, d + 3), (x + 1.7, d + 7), (x, d + 8.4)], 'celik', 1, 7)
    for y in (12, 27, 42, 57)[:4 - i]: plaka(T, [(-5.9, d + y - 1.8), (6.4, d + y - 1.8), (6.4, d + y + 1.8), (-5.9, d + y + 1.8)], 'demir', 8, 1.2, 2); [T.nokta(x - .5, d + y + .4, 'pas', 3, 60) for x in (-4.5, .5, 5.5)]; leke(T, [(-7, d + y - 2), (-2, d + y - 2), (-4, d + y + .4), (-7, d + y)], g=T.grup - 1)
    A = tas_(T, -1); koy(A, KAFAS, KP, 0, d + 38.6); A.a[(A.Y > 64) | (np.abs(A.X) > 8)] = 0; return A
@cizim('nesne', 'fener', 3)
def _(i):   # ayaklı ruh feneri: 0–1 yanar, 2 kırık: başı yana düşmüş, camı yok, son bir is
    T = Tuval(48, 56, 24, 12); f = i * math.pi
    def kafes(G, cam):
        plaka(T, [G(-4.8, 0), G(4.8, 0), G(3.8, 2.6), G(-3.8, 2.6)], 'demir', 8, 1, 2); plaka(T, [G(-6, 10.4), G(6, 10.4), G(2.4, 14.6), G(-2.4, 14.6)], 'demir', 8, 1.3, 1, .1); T.kapsul(G(0, 14), G(0, 17), 1.1, .5, 'demir', 9)
        T.cokgen([G(-3.6, 2), G(3.6, 2), G(4.4, 11), G(-4.4, 11)], 'gece' if cam else 'siyah', 3 if cam else 0, 2); [T.kapsul(G(s * 3.8, 2), G(s * 4.8, 11), .75, .75, 'demir', 7) for s in (-1, 1)]
    plaka(T, [(-5.4, -1), (5.4, -1), (3.4, 2.4), (-3.4, 2.4)], 'demir', 5, 1.1, 2)
    if i < 2:
        T.kapsul((0, 2), (0, 17), 1.1, 1.1, 'demir', 4, kay=.1); T.elips((0, 9.6), 1.9, 1.4, 'tunc', 6); kafes(lambda x, y: (x, 16.6 + y), 1); A = tas_(T, -1.4)
        B = Alan(48, 56, 24, 12); ates(B, [((0, 19), 90 + 8 * math.sin(f + 1), 8.6 + .8 * math.cos(f), 2.9, f, 14, 0), ((-1.4 if i else 1.4, 19), 96 if i else 84, 6, 2, f + 2, 14, 0)], RUH8[2:8], ((1., 1.), (.8, .88), (.6, .72), (.4, .5)), 1.5); m = (B.a[..., 3] > 0) & (np.abs(B.X) < 4) & (B.Y > 18.8) & (B.Y < 27.4); A.a[m] = B.a[m]
        for y in (19, 26): A.boya((np.abs(A.X) < 3.4) & (A.j == y) & ((A.i + i) % 2 == 0) & (B.a[..., 3] == 0), RUH8[1])
        return A
    T.kapsul((0, 2), (0, 12), 1.1, 1.1, 'demir', 4, kay=.1); T.elips((0, 9.6), 1.9, 1.4, 'tunc', 6); T.kapsul((0, 12), (2.4, 15), 1., .8, 'demir', 4, kay=.1); R = yerel((3, 14.6), -128, .9); kafes(R, 0); [T.cokgen([(x, y), (x + b, y + .4), (x + b * .4, y + b * 1.1)], 'ruh', 1, 12) for x, y, b in ((7.6, -.4, 2.4), (11, 0, 1.6), (-7.4, 0, 1.6))]; isikc(T, [R(-2.6, 3), R(-.4, 3), R(-2.6, 7)], 'ruh', 0, 9)
    A = tas_(T, -1.4); [A.boya((A.i == x) & (A.j == y), RUH8[c]) for x, y, c in ((-1, 17, 4), (0, 19, 3), (-1, 20, 3), (-2, 22, 2), (-1, 24, 2))]; return A
@cizim('nesne', 'hac', 2)
def _(i):   # eğik mezar haçı: uçları genişleyen ince taş; kolunda unutulmuş tespih; 1 kırık: kütük, yanına devrilmiş baş
    T = Tuval(60, 60, 30, 14); G = yerel((0, 0), 5); BAS = [(2.2, 12), (2.2, 19), (6.4, 19), (9.8, 18), (9.8, 24.6), (6.4, 23.6), (2.2, 23.6), (2.4, 29.6), (3.6, 33.4), (-3.6, 33.4), (-2.4, 29.6), (-2.2, 23.6), (-6.4, 23.6), (-9.8, 24.6), (-9.8, 18), (-6.4, 19), (-2.2, 19), (-2.2, 12)]
    def bas(F, z, P=BAS): plaka(T, [F(*p) for p in P], 'tas', z, 1.3, 2); g = T.grup - 1; cizik(T, F(-1, 29), F(1, 27), F(0, 24), F(1, 21), g=g); cizik(T, F(6, 23.4), F(7, 21), F(5.6, 19), g=g); cizik(T, F(-9, 22), F(-6.6, 21), g=g)
    if i == 0:
        plaka(T, [G(-3.2, -1), G(3.2, -1), G(2.4, 13), G(-2.4, 13)], 'tas', 5, 1.3, 2); cizik(T, G(-2, 11), G(0, 8.6), G(-.6, 5), g=T.grup - 1); bas(G, 5.5); l = [G(-5.6, 19), G(-6.6, 14.6), G(-5.2, 11.6), G(-3.8, 14.6), G(-4.2, 19)]; [T.elips(lerp(a, b, t), .8, .8, 'pas', 14) for a, b in zip(l, l[1:]) for t in (0, .5)]; T.nokta(*G(-5.4, 10), 'altin', 2, 60, 1, 2)
        yosun(T, [(*G(7.4, 18.6), 4), (*G(9, 18.4), 2.4)], z=14, sal=.6)
    else:
        plaka(T, [G(-3.2, -1), G(3.2, -1), G(2.6, 9), G(1.2, 7.4), G(.2, 11), G(-1, 9.6), G(-2.6, 13.4)], 'tas', 5, 1.3, 2); cizik(T, G(-2, 8), G(0, 6), G(-.6, 3), g=T.grup - 1); R = yerel((11, 8.4), -62, .88); bas(lambda x, y: R(x, y - 21), 3)
        for x, y, r in ((-6.4, .4, 1.8), (-9.4, 0, 1.2)): plaka(T, [(x - r, y - r * .6), (x + r, y - r * .6), (x + r * .5, y + r * .8), (x - r * .6, y + r)], 'tas', 12, .8, 2)
    T.elips((-.4, -1), 7.6, 2.8, 'kayatas', 9, 0, -.25); yosun(T, [(-5.6, 2, 2)], z=20, sal=0); return tas_(T, -1.4)
@cizim('nesne', 'tabela')
def _(i):   # eğik ahşap tabela: ok biçimli, yazı çizgileri kazınmış, bir tahtası kopmuş
    T = Tuval(48, 48, 24, 12); G = yerel((-1, 0), -5); T.kapsul(G(0, -1), G(0, 28), 1.7, 1.4, 'ahsap', 4); cizik(T, G(.4, 3), G(-.2, 10), G(.6, 17), g=T.grup - 1); R = yerel((0, 19.4), -9); plaka(T, [R(-11.4, -5), R(8.6, -5.4), R(12.4, .2), R(8.6, 5.4), R(-9.6, 5), R(-11.8, 2), R(-10.4, .4)], 'ahsap', 8, 1.4, 2); g = T.grup - 1
    cizik(T, R(-10, .1), R(11, .1), g=g); [cizik(T, R(x0, y), R(x1, y), d=-2, g=g) for x0, x1, y in ((-7.6, -3.4, 2.6), (-1.6, 1.6, 2.6), (3.4, 6.4, 2.6), (-7.6, -5, -2.4), (-3, 2.6, -2.4), (4.6, 6.6, -2.4))]; [T.nokta(*R(0, y), 'demir', 3, 60) for y in (3.6, -3.4)]
    r = yerel((1.4, 9.6), 11); plaka(T, [r(-7, -2), r(5.4, -2.2), r(6.6, -.4), r(4.8, 1.8), r(-6.4, 2), r(-5.4, .4)], 'ahsap', 7, 1, 1); [cizik(T, r(x, 0), r(x + 2.4, 0), d=-1, g=T.grup - 1) for x in (-4, 0)]; yosun(T, [(*R(-9.6, -4.6), 4), (*R(-7.4, -5), 2.6)], z=14, sal=.8); T.elips((-1, -1), 5, 2.4, 'kayatas', 9, 0, -.25); return tas_(T, -1.4)
@cizim('nesne', 'alevagzi')
def _(i):   # yerdeki kor ızgarası: demir çerçeve, aralarından vuran kor
    T = Tuval(40, 28, 20, 12); plaka(T, [(-11, -2.4), (11, -2.4), (9.4, 4.2), (-9.4, 4.2)], 'demir', 4, 1.3, 1, .05); isikc(T, [(-9, -1), (9, -1), (7.8, 3.2), (-7.8, 3.2)], 'kor', 0, 20)
    for x in (-6.4, -2.2, 2.2, 6.4): isikc(T, [(x * 1.06 - 1.2, -1), (x * 1.06 + 1.2, -1), (x * .94 + 1, 3.2), (x * .94 - 1, 3.2)], 'kor', 1, 21); T.nokta(x - .5, 1, 'kor', 2, 22, 1, 2)
    for x in (-8.6, -4.3, 0, 4.3, 8.6): T.cokgen([(x * 1.04 - .8, -1.6), (x * 1.04 + .8, -1.6), (x * .92 + .7, 3.8), (x * .92 - .7, 3.8)], 'demir', 1 if x < 5 else 2, 30, True)
    A = tas_(T, -2.6); [A.boya((A.i == x) & (A.j == y), KOR8[c]) for x, y, c in ((-6, 5, 5), (3, 6, 4), (6, 5, 6), (-2, 5, 4))]; return A
ZINCIR = ('kbdck', 'kb.ck', 'kb.ck', 'ka.ck', 'ka.bk', 'kabbk', '.kck.', '.kdk.', '.kck.', '.kbk.', '.kbk.', '.kak.')
@cizim('nesne', 'baltazincir')
def _(i): p = pal('abcd', 'demir'); return np.array([[p.get(c, (0, 0, 0, 0)) for c in l] for l in ZINCIR], np.uint8), 2, 0   # 12 pikselde bir yinelenen halka: bir yüzden, bir yandan
@cizim('nesne', 'balta', 5)
def _(i):   # sarkaç balta: yarım ay ağız, kök ağzın ortası; sap zincire bakar
    T = Tuval(84, 84, 42, 42); S = sap((0, 0), 90 + 25 * (i - 2)); L = lambda x, y: S(y, x); D = [L(20 * math.sin(math.radians(t)), 6 - 18 * math.cos(math.radians(t))) for t in range(-76, 77, 12)]; I = [L(x, y) for x, y in ((12.6, 1.4), (7.4, .6), (4, 4.6), (-4, 4.6), (-7.4, .6), (-12.6, 1.4))]
    plaka(T, D + I, 'demir', 4, 2.6, 2, 0, .8); g = T.grup - 1; [cizik(T, D[k], D[k + 1], d=2, g=g) for k in range(len(D) - 1)]; O = [L(17.6 * math.sin(math.radians(t)), 5.4 - 14.6 * math.cos(math.radians(t))) for t in range(-66, 67, 12)]; [cizik(T, O[k], O[k + 1], d=-1, g=g) for k in range(len(O) - 1)]
    leke(T, [L(5, -13), L(12, -9), L(9, -4), L(6.6, -7.6), L(4, -6)], g=g); T.cokgen([L(5.6, -11), L(10.4, -8.6), L(8.8, -5.4), L(7.4, -8), L(6, -6.6)], 'pas', 1, 5); T.cokgen([L(-14, -4.6), L(-12, -7), L(-10.6, -3), L(-12.6, -1)], 'pas', 1, 5)
    T.kapsul(L(0, -2), L(0, 17), 1.7, 1.5, 'demir', 8, kay=.1); T.elips(L(0, 1), 3.4, 3.4, 'tunc', 10); T.elips(L(0, 1), 1.5, 1.5, 'demir', 13); halka(T, L(0, 19), 2.6, 2.6, 1.3, 'tunc', 9); return T
@cizim('nesne', 'sarkit')
def _(i):   # tavandan sarkan taş diş: dibi çatlak, ucu buz tutmuş; düşmeye hazır
    T = Tuval(32, 44, 16, 36); sacak(T, -4.6, 2, 13, 2.4, 3, -.5, 'tas'); sacak(T, 4.8, 2, 11, 2.2, 4, .5, 'tas'); sacak(T, 0, 2, 25, 5.2, 7, .2, 'tas'); g = T.grup - 1; cizik(T, (-5, -3), (-2, -5), (0, -3.4), (2.6, -6), (5, -4.4), d=-2, g=g)
    T.cokgen([(-1.9, -15), (-.2, -13.4), (1.7, -15.6), (.4, -23)], 'buz', 2, 12); A = tas_(T, -99); A.a[A.Y > 0] = 0; return A
@cizim('nesne', 'kulyigin', 4)
def _(i):   # külden tümsek: içine saplı kırık tırpan ağzı, üstünde ruh alevi
    T = Tuval(48, 56, 24, 12); f = i * math.pi / 2; T.cokgen([(-7.4, 1), (-11.6, 9), (-10.4, 15), (-5.4, 19), (-7.6, 14.4), (-7.4, 9.4), (-3.6, 1)], 'celik', 1, 0); cizik(T, (-11.4, 8), (-10.6, 14.6), (-6.4, 18.4), d=1); [T.elips((x, y), a, b, 'kul', z, 0, k) for x, y, a, b, z, k in ((0, 0, 13.4, 4.4, 4, -.12), (1.4, 2, 9, 4.6, 6, -.05), (-6, .4, 5.4, 3.2, 8, -.1), (7.6, 0, 4.6, 2.8, 8, -.1))]
    [T.nokta(x, y, 'kul', t, 40) for x, y, t in ((-9, 2, 3), (-3, 5, 0), (4, 5, 3), (9, 1, 3), (-5, 1, 0), (2, 2, 0), (6, 3, 0), (-1, 3, 3))]; kemik(T, (5, .6), (10.4, 1.8), .9, 20)
    A = tas_(T, -1.4); B = Alan(48, 56, 24, 12); ates(B, [((.6, 5), 90 + 7 * math.sin(f), 17.4 + 1.6 * math.sin(f + 1), 4.8, f, 14, 0), ((-2.4, 5), 104, 10 + 2 * math.sin(f + 2), 3.2, f + 2, 14, 2), ((3.6, 5), 76, 11 + 2 * math.sin(f + 4), 3.2, f + 4, 14, -2)], RUH8[1:8], ((1., 1.), (.84, .9), (.68, .78), (.5, .64), (.34, .48), (.2, .32)), 1.6)
    x, y = ((-4, 17), (5, 19), (-3, 22), (6, 15))[i]; B.boya((B.i == x) & ((B.j == y) | (B.j == y + 1)), RUH8[4]); B.disla(RUH8[0][:3]); k = (B.a[..., 3] > 0) & (B.Y > 5.6 - .05 * B.X ** 2); A.a[k] = B.a[k]; return A
CATLAK = (('................', '......x.........', '......xo........', '.....x..........', '.....xo.........', '......x.........', '......xx........', '.......ox.......', '.........x......', '.........xo.....', '........x.......', '................', '................', '................', '................', '................'),
          ('.....x..........', '......x......x..', '......xo....x...', '.....x.....xo...', '..xx.xo...x.....', '.x..xx.x.x......', 'x.....xoxx......', '.......x..x.....', '......xo...xx...', '......x......x..', '.....x.......xo.', '....xo........x.', '....x..........x', '...xo...........', '...x............', '...x............'),
          ('..xx.xx.....xx..', '...xxxx....xx...', '...oxxxo..xx....', '....xxxx.xxo....', 'xx.xx.xxxxx.....', '.xxxo..oxxxx....', 'xxo.....xxxxx...', '........oxx.xx..', '.......xxxo..xxx', '......xxxx....ox', '.x...xxoxx......', '..xxxxo..xx.....', '..oxxx....xxo...', '...xxxx....xxx..', '....oxx......xx.', '.....xx.......xx'))
@cizim('nesne', 'kirikduvar', 3)   # 'kirik_*' efekt atlasında gard kırılma halkasıdır: aynı ad basılırsa onu ezer
def _(i):   # çatlaklı duvar karosu, 16×16, kök sol üst: iki sıra tuğla, her yöne döşenir; 0 çizik, 1 yarık, 2 dağılmak üzere
    R = R8(0x100d1a, 0x2a2539, 0x3d3650, 0x524965, 0x74698a); a = np.zeros((16, 16, 4), np.uint8); a[:] = R[2]; g = np.random.RandomState(5)
    for y0, j in ((0, 11), (8, 3)):
        a[y0] = R[4 if y0 == 0 else 3]; a[y0 + 6] = R[1]; a[y0 + 7] = R[0]; a[y0:y0 + 7, j] = R[0]; a[y0 + 1:y0 + 6, (j + 1) % 16] = R[3]; a[y0 + 1:y0 + 6, (j - 1) % 16] = R[1]; a[y0, j] = R[0]
    for x, y in zip(g.randint(0, 16, 14), g.randint(0, 16, 14)): a[y, x] = R[1] if (a[y, x] == R[2]).all() else a[y, x]
    for y, l in enumerate(CATLAK[i]):
        for x, c in enumerate(l):
            if c == 'x': a[y, x] = R[0]
            elif c == 'o': a[y, x] = R[4]
    return a, 0, 0
RUNM = ('..qrrq..', '.rs..rq.', 'qr..sr..', '....sr..', '...qsr..', '..qrsrq.', '....sr..', '....sr..', '....rq..', '....q...')
@cizim('nesne', 'mezartasi')
def _(i):   # düşen mezar taşı: yuvarlak başlı kalın levha, ortasında parlayan tırpan rünü, dibinde toprak
    T = Tuval(44, 48, 22, 12); plaka(T, [(-9.6, 1), (7.4, 1), (7.4, 17), (5.6, 22), (1.4, 25), (-3.4, 25), (-7.6, 22), (-9.6, 17)], 'tas', 6, 2, 1); g = T.grup - 1; plaka(T, [(6, 1), (10.4, 2.4), (10.4, 17.4), (8.6, 22.4), (4.4, 25.4), (-.6, 25.4), (1.4, 25), (5.6, 22), (7.4, 17)], 'tas', 4, 1, 0)
    cizik(T, (-9, 13), (-6.6, 10), (-8, 7), g=g); cizik(T, (4, 24), (3, 21), (5.4, 19), g=g); T.cokgen([(7.6, 9), (4.6, 6.6), (7.6, 4.4)], 'tas', 0, 6.5, False)
    for x, y, a, b in ((-6, .4, 5, 2.4), (1, 0, 5.4, 2.8), (7, .6, 4.6, 2.4)): T.elips((x, y), a, b, 'kayatas', 12, 0, -.15)
    yosun(T, [(-8.4, 18, 4), (-6.4, 21.4, 3)], z=14, sal=.6); A = tas_(T, -1.6); koy(A, RUNM, {'q': RUH8[2], 'r': RUH8[4], 's': RUH8[7]}, -1, 19.4); return A
@cizim('nesne', 'perde', 4)
def _(i):   # ruh perdesi: dört kare tek 128 piksellik desenin dilimleri; üst üste dikişsiz döşenir, her adımda yukarı akar
    A = Alan(24, 32, 12, 0); Y = 32 * i + A.Y; w = lambda m, q=0.: np.sin(2 * np.pi * m * Y / 128 + q)   # m = 3 (mod 4): yukarı akış
    h = np.abs(A.X) / (6.2 + .9 * w(7, A.X * .2) + .8 * w(3, 1)); a = np.zeros((32, 24, 4), np.uint8)
    a[h < 1.] = (*RUH8[0][:3], 150); a[h < .82] = (*RUH8[1][:3], 160)
    for q, g, c in ((0., 1.5, 2), (2.1, 1.5, 2), (4.2, 1.5, 3)):
        x = 4.4 * w(3, q) + 1.3 * w(7, q * 2 + 1); k = g * (.75 + .45 * w(7, q * 3)); d = np.abs(A.X - x); a[d < k] = RUH8[c]; a[d < k * .45] = RUH8[c + 2]; a[(d < .55) & (w(11, q) > .72)] = RUH8[7]
    a[(np.abs(np.abs(A.X) - 7.4 - .8 * w(7, A.X)) < .5) & (w(11, 1.5) > .55)] = RUH8[3]; A.a[:] = a; return A
@cizim('nesne', 'kullan')
def _(i):   # "kullan" balonu: koyu yürek, kemik çerçeve, yukarı ok
    B = ('..kkkkkkkkk..', '.k233333332k.', 'k2ggggggggg2k', 'k2gggg3gggg3k', 'k2ggg333ggg3k', 'k2gg33333gg3k', 'k2gggg3gggg2k', 'k1gggg3gggg2k', 'k1ggggggggg2k', '.k111222221k.', '..kkk121kkk..', '....k121k....', '.....kkk.....'); p = KP; return np.array([[p.get(c, (0, 0, 0, 0)) for c in l] for l in B], np.uint8), 6, 6
# ============ EKSİK DÜŞMAN KARELERİ: karşılanınca dengesi bozulmuş, göğsü açık ============
def acik_(f, taban, **q): T = f(taban | q); T.taban = -4; return T
@cizim('acik', 'ayaklanan_acik', 2)
def _(i): return acik_(ayaklanan, b0, **(dict(k=(-4, 18), eg=-26, e1=(6, 48), e2=(-25, 27), bas=-20, on=(8, 3), ar=(-11, 0), ay=(24, 0), ger=4, bz=-60), dict(k=(-4, 15.6), eg=-20, e1=(8, 40), e2=(-23, 19), bas=4, on=(9, 0), ar=(-12, 0), ay=(10, 0), ger=3, bz=-80))[i])
@cizim('acik', 'okcu_acik', 2)
def _(i): return acik_(okcu, o0, **(dict(k=(-4, 18), eg=-24, e1=(6, 48), e2=(-26, 32), bas=-20, on=(8, 3), ar=(-11, 0), ay=(24, 0), sil=128, ger=0, ok=0), dict(k=(-4, 15.6), eg=-18, e1=(10, 39), e2=(-24, 20), bas=6, on=(9, 0), ar=(-12, 0), ay=(10, 0), sil=104, ger=0, ok=0))[i])
# ============ IŞIK VE KARANLIK ============
BAY2 = (np.array([[0, 2], [3, 1]]) + .5) / 4; BAY4 = (np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) + .5) / 16
def basamak(D, bay, sert):   # sürekli düzey -> tam basamak; yalnız sınır kuşağı titreşir (sert büyüdükçe kuşak daralır)
    h, w = D.shape; n = len(bay); y, x = np.mgrid[0:h, 0:w]; t = np.floor(D); f = np.clip((D - t - .5) * sert + .5, 0, 1); return (t + (f > bay[y % n, x % n])).astype(int)
@cizim('isik', 'isik', 3)
def _(i):   # yalnız ak: altı saydamlık basamağı, kenarda sert kesik yok
    R = (26, 58, 100)[i]; y, x = np.mgrid[0:2 * R, 0:2 * R]; h = np.hypot(x + .5 - R, y + .5 - R) / R; d = basamak(np.minimum(6.4 * np.maximum(1 - h * (.955, .93, .932)[i], 0) ** 1.12, 6), BAY2, (1.5, 2., 2.4)[i]); a = np.full((2 * R, 2 * R, 4), 255, np.uint8); a[..., 3] = np.array([0, 10, 26, 48, 76, 110, 150])[np.clip(d, 0, 6)]; a[a[..., 3] == 0] = 0; return a, R, R
@cizim('isik', 'sis')
def _(i):   # yatay kayan sis şeridi: 640 pikselde döner; üstü ve altı söner, ince ince titreşir (yalnız ak, tonu oyunda verilir)
    h, w = 84, 640; n = .55 * tirtik(h, w, 11, 21, 80) + .3 * tirtik(h, w, 12, 12, 40) + .15 * tirtik(h, w, 13, 6, 20); y = (np.arange(h) + .5)[:, None] / h; z = np.clip(np.sin(np.pi * y ** .8), 0, 1) ** .8
    d = basamak(np.clip((n - .3) * 2.1, 0, 1) * z * 6, BAY4, 1.7); a = np.full((h, w, 4), 255, np.uint8); a[..., 3] = np.array([0, 28, 60, 96, 134, 172, 206])[np.clip(d, 0, 6)]; a[a[..., 3] == 0] = 0; a[0, 0] = a[-1, -1] = (255, 255, 255, 2); return a, 0, h // 2
@cizim('isik', 'pus')
def _(i):   # hava perdesi: arka plan ile oyun katmanı arasına girer, yere doğru yoğunlaşır; kişiler arkadaki eşyadan ayrılsın (yalnız ak, tonu oyunda)
    h, w = 200, 560; y = (np.arange(h) + .5)[:, None] / h * np.ones((1, w)); d = np.roll(basamak(np.clip(y / .62, 0, 1) ** 1.25 * 8, BAY4, 1.3), 57, 1); a = np.full((h, w, 4), 255, np.uint8); a[..., 3] = np.clip(np.clip(d, 0, 8) * 32, 0, 255); a[a[..., 3] == 0] = 0; a[0, 0] = a[-1, -1] = (255, 255, 255, 2); return a, 0, 0
# ============ BOSS SAHNELERİ (atlas sahne): yalnız boss dövüşünde yüklenir ============
@cizim('sahne', 'basamak')
def _(i):   # manastırın su üstünde kalan basamağı: iki yontma taş, altında sarkan yosun; kök üst orta
    T = Tuval(76, 40, 38, 30); blok(T, -28, -9, -1, 0, 'tas', 4, 2, (0,), 1.5); blok(T, -1, -9, 28, 0, 'tas', 4.4, 1, (1,), 1.5); g = T.grup - 1; cizik(T, (8, 0), (10, -4), (7, -8), d=-2, g=g); cizik(T, (-18, -1), (-16, -5), g=g - 1); [T.cokgen([(x - 2, -8), (x + 2, -8), (x + .4, -8 - b)], 'curuk', 1, 3) for x, b in ((-22, 6), (-14, 4), (-3, 7), (9, 4), (19, 8), (24, 5))]; T.elips((-20, .2), 5, 1.2, 'curuk', 12, 0, -.1); T.elips((17, .2), 7, 1.2, 'curuk', 12, 0, -.1); return tas_(T, -99)
@cizim('sahne', 'raf')
def _(i):   # Ocak Anası'nın sırtına çıkan demir çıkıntı: perçinli levha, altında iki destek; kök üst orta
    T = Tuval(72, 40, 36, 30); plaka(T, [(-26, -6), (26, -6), (26, 0), (-26, 0)], 'demir', 6, 1.6, 2, .06); g = T.grup - 1; [T.nokta(x, -3, 'pas', 3, 40) for x in (-22, -11, 0, 11, 22)]; leke(T, [(-27, -7), (-12, -7), (-15, -3), (-27, -2)], -1, g); [T.kapsul((s * 20, -6), (s * 9, -16), 1.7, 1.5, 'demir', 2) for s in (-1, 1)]; isikc(T, [(-25, -5.6), (25, -5.6), (25, -6.4), (-25, -6.4)], 'kor', 1, 30); return tas_(T, -99)
@cizim('sahne', 'buzkat', 3)
def _(i):   # donan su: 16 piksellik parça; 0 sol uç, 1 orta, 2 sağ uç; kök sol üst
    A = Alan(16, 14, 0, 12); y = -A.Y; x = A.X; alt = np.array([7, 8, 6, 9, 7, 6, 8, 10, 7, 6, 8, 7, 9, 6, 7, 8])[np.clip(A.i, 0, 15)]; m = (y > -.5) & (y < alt)
    if i == 0: m &= x > 5 - y * .5
    if i == 2: m &= x < 11 + y * .5
    A.boya(m, BUZ8[3]); A.boya(m & (y < 3), BUZ8[5]); A.boya(m & (y < 1), BUZ8[7]); A.boya(m & (y > alt - 2), BUZ8[1]); [A.boya(m & (A.i == a) & (y > 2) & (y < b), BUZ8[4]) for a, b in ((3, 6), (9, 7), (12, 5))]; return A
@cizim('sahne', 'arenacan', 4)
def _(i):   # asılı tunç çan: 0 sola, 1 düz, 2 sağa sallanır, 3 sönük (bekliyor); kök asıldığı nokta
    q = (-12, 0, 12, 0)[i]; T = Tuval(64, 56, 32, 48); R = yerel((0, 0), q); M = 'tunc' if i < 3 else 'demir'; halka(T, R(0, -3), 2.8, 2.8, 1.2, 'demir', 12); T.cokgen([R(-12, -29), R(-9.4, -24), R(-8, -13), R(-4.4, -7.4), R(4.4, -7.4), R(8, -13), R(9.4, -24), R(12, -29)], M, 2, 6); g = T.grup; T.kapsul(R(-12, -29), R(12, -29), 1.8, 1.8, M, 10); T.kapsul(R(-9, -23), R(9, -23), .9, .9, M, 9, kay=.12); T.kapsul(R(-5, -9), R(5, -9), 1.4, 1.4, M, 9)
    leke(T, [R(-13, -30), R(-6, -30), R(-4, -8), R(-9, -10)], -1, g); T.cokgen([R(3, -21), R(5.4, -21), R(4, -11), R(2.4, -11)], M, 3, 10); T.elips(R(0 - q * .3, -32), 2.8, 3, 'demir', 4); return tas_(T, -99)
@cizim('sahne', 'baca', 2)
def _(i):   # yerdeki ocak ağzı: demir ızgaralı taş bilezik; 1 el kapatmış, taşla tıkalı
    T = Tuval(60, 36, 30, 12); blok(T, -19, -1, -10, 6, 'kayatas', 6, 1, (3,), 1.4); blok(T, 10, -1, 19, 6, 'kayatas', 6, 2, (2,), 1.4); plaka(T, [(-10, -1), (10, -1), (10, 4), (-10, 4)], 'demir', 4, 1.2, 1); isikc(T, [(-8, 0), (8, 0), (8, 3), (-8, 3)], 'kor', 0 if i else 2, 6); [T.kapsul((x, -.6), (x, 5), 1, 1, 'demir', 9) for x in (-6, -2, 2, 6)]
    if i: plaka(T, [(-14, 3), (-9, 8), (-1, 10), (8, 8.6), (13, 4), (6, 3)], 'kayatas', 12, 2, 2); g = T.grup - 1; cizik(T, (-6, 9), (-3, 6), (-5, 3), g=g); cizik(T, (4, 9), (6, 6), g=g)
    return tas_(T, -1.4)
@cizim('sahne', 'ors')
def _(i):   # abinin örsü: miras kalan silah
    T = Tuval(60, 48, 30, 12); plaka(T, [(-10, -1), (10, -1), (8, 3), (4.6, 6), (4.6, 11), (-4.6, 11), (-4.6, 6), (-8, 3)], 'demir', 4, 2, 1); plaka(T, [(-13, 11), (12, 11), (20, 15.6), (13, 19), (-14, 19), (-15, 14)], 'demir', 6, 2, 2, .1); g = T.grup - 1; leke(T, [(-16, 10), (-6, 10), (-8, 15), (-16, 16)], -1, g); isikc(T, [(-13, 18.6), (13, 18.6), (12, 17.6), (-13, 17.6)], 'kor', 2, 30); return tas_(T, -1.4)
@cizim('sahne', 'tac', 3)
def _(i):   # Ölümsüz Kral'ın tacı: 0–1 dönerek düşer, 2 can çubuğundaki küçüğü
    if i == 2: return harita(('k.kk.k', 'ykyyky', 'kyyyyk', 'kyryyk', 'kkkkkk'), {'k': (*CIZGI, 255), 'y': (*hx(MAL['altin'][2]), 255), 'r': (0xe0, 0x48, 0x68, 255)}, 0, 0)
    T = Tuval(40, 36, 20, 14); w = (9.6, 6)[i]; R = yerel((0, 0), (0, 34)[i]); T.cokgen([R(-w, 0), R(w, 0), R(w + 1.4, 11), R(w * .5, 6), R(0, 13), R(-w * .5, 6), R(-w - 1.4, 11)], 'altin', 2, 4); g = T.grup; T.kapsul(R(-w, 1), R(w, 1), 1.7, 1.7, 'altin', 6, kay=.1); leke(T, [R(-w - 2, -1), R(-w * .3, -1), R(-w * .4, 12), R(-w - 2, 12)], -1, g); T.nokta(*R(0, 4), 'kan', 3, 30, 2, 2); [T.nokta(*R(x, 1), 'kan', 2, 30) for x in (-w * .6, w * .6)]; return tas_(T, -99)
@cizim('sahne', 'akan')
def _(i):   # atlının altında akan yol: çakıl, ot ve iz çizgileri; 128 pikselde döner; kök sol üst
    rg = np.random.RandomState(8); A = Alan(128, 12, 0, 11); y = -A.Y; x = A.X; h = 4 + np.round(1.6 * np.sin(x * 2 * np.pi / 128 * 3) + 1.1 * np.sin(x * 2 * np.pi / 128 * 7 + 1)); t = [(*hx(c), 255) for c in (0x2a2440, 0x4a3e62, 0x74608a, 0xb090a8)]
    A.boya(y > h, t[0]); A.boya((y > h) & (y < h + 1.1), t[2])
    for k in range(26): a, b, w = rg.randint(0, 120), rg.randint(7, 11), rg.randint(2, 8); A.boya((A.i >= a) & (A.i < a + w) & (np.abs(y - b) < .6), t[1 + k % 2])
    for k in range(9): a = rg.randint(2, 124); A.boya((np.hypot((x - a) / 2.4, (y - 5) / 1.7) < 1), t[1]); A.boya((np.hypot((x - a) / 2, (y - 4.4) / 1) < 1), t[2])
    for k in range(12): a = rg.randint(2, 122); A.boya((A.i == a) & (y > 1) & (y < 6), t[2]); A.boya((A.i == a + 1) & (y > 2.4) & (y < 6), t[3])
    return A
@cizim('sahne', 'ayna', 5)
def _(i):   # Kral'ın aynası: insan boyundan uzun, karaaltın çerçeveli; 0 sağlam … 3 çatlak ağı, 4 boş çerçeve
    T = Tuval(120, 160, 60, 16); K = 'altin'; ic = [(-25, 12), (-25, 84), (-21, 98), (-12, 108), (0, 112), (12, 108), (21, 98), (25, 84), (25, 12)]
    blok(T, -36, -1, 36, 6, 'tas', 8, 2, (3,), 1.6); blok(T, -31, 6, 31, 12, 'tas', 6, 1, (), 1.6)
    dis = [(-32, 12), (-32, 85), (-27, 102), (-15.6, 114.6), (0, 119.4), (15.6, 114.6), (27, 102), (32, 85), (32, 12)]
    for k in range(8): plaka(T, [dis[k], dis[k + 1], ic[k + 1], ic[k]], K, 4 + k * .1, 2, 2 if k in (1, 2, 3) else 1, .02)
    for s in (-1, 1): [T.elips((s * 28.6, y), 3.4, 3.4, K, 9, kay=.1) for y in (22, 48, 74)]; [T.nokta(s * 28.6 - .5, y + .5, 'kan', 3, 40, 2, 2) for y in (22, 48, 74)]; T.cokgen([(s * 27, 100), (s * 36, 112), (s * 33, 122), (s * 24, 108)], K, 2, 3)
    A = tas_(T, -1.6); r = A.a[..., 3] > 0; m = cok(A, ic) & ~r; v = (A.Y - 12) / 100; e = A.X * .5 + A.Y * .8
    B = R8(0x0b1020, 0x14203a, 0x1e3458, 0x2e527e, 0x4a7ea6, 0x86bcd4, 0xc8ecf4)
    if i == 4: A.boya(m, B[0]); A.boya(m & (np.abs(A.X) < 18) & (v > .08) & (v < .84), (0x07, 0x07, 0x12, 255))
    else:
        for t in range(1, 4): A.boya(m, B[1]) if t == 1 else A.boya(m & (np.hypot(A.X / 22, (A.Y - 58) / 46) < (1.02, .72)[t - 2]), B[t])
        for c, w, t in ((48, 5, 4), (57, 2, 5), (84, 7, 3), (30, 2, 3)): A.boya(m & (np.abs(e - c) < w), B[t])
    L = [[(0, 60), (-9, 74), (-14, 92)], [(0, 60), (12, 70), (24, 74)], [(0, 60), (-12, 48), (-24, 44)], [(0, 60), (6, 40), (3, 22), (9, 12)], [(12, 70), (9, 88), (15, 102)], [(-12, 48), (-10, 30), (-18, 14)], [(6, 40), (18, 34), (25, 24)], [(-9, 74), (-22, 72)], [(9, 88), (-2, 96), (-4, 110)]][:(0, 2, 5, 9, 0)[i]]
    for l in L:
        for a, b in zip(l, l[1:]): A.cizgi(a, b, .7, .5, B[6]); A.cizgi((a[0] + 1, a[1] - 1), (b[0] + 1, b[1] - 1), .4, .3, B[1])
    if i == 4:
        for q in ([(-25, 12), (-25, 30), (-16, 12)], [(25, 84), (25, 62), (17, 80)], [(-21, 98), (-12, 108), (-13, 95)], [(9, 12), (25, 12), (25, 25)], [(-25, 60), (-25, 74), (-19, 66)]): k = cok(A, q) & m; A.boya(k, B[4]); A.boya(k & (np.abs(e - 40) % 9 < 2), B[6])
    A.a[r] = A.a[r]; return A
# ============ DÜŞMAN İMZALARI ============
ORS = [(-13, 6), (-8, 7.4), (9, 7.4), (9, 3.4), (5, 2), (3.6, -.6), (3.6, -3), (6.6, -5.4), (6.6, -8), (-6.6, -8), (-6.6, -5.4), (-3.6, -3), (-3.6, -.6), (-5, 2), (-9.4, 3.6)]
def ors_(T, F):
    plaka(T, [F(*q) for q in ORS], 'demir', 4, 1.9, 1, .08); g = T.grup - 1; leke(T, [F(-13, 6), F(-8, 8), F(9, 8), F(9, 5.2), F(-9, 5.2)], 1, g); cizik(T, F(-8, 5), F(8, 5), d=-2, g=g); cizik(T, F(2, 7), F(1, 4), F(2.6, 2), d=-1, g=g); return T
@cizim('mermi', 'orsucan', 4)
def _(i): T = Tuval(48, 48, 24, 24); ors_(T, yerel((0, 0), -90 * i - 20)); zincir(T, kiv_cizgi(yerel((0, 0), -90 * i - 20)(-9, 5), 160 - 40 * (i % 2), 4, 2.6, 12), 'celik', 3, 1.4, 2.8); return T   # takla atan örs, ardında kopuk zincir
@cizim('nesne', 'orsyer')
def _(i): T = Tuval(60, 40, 30, 8); ors_(T, yerel((0, 6.6), 7)); zincir(T, [(9, 6), (13, 1.6), (18, 1.2), (22, 1.4)], 'celik', 6, 1.4, 2.8); [T.elips((x, .4), 3.4, 1.8, 'kayatas', 6) for x in (-8, 7)]; T.taban = -1.2; return T   # yere saplanan örs
@cizim('mermi', 'kapan')
def _(i):   # havada uçan kapalı kapan
    T = Tuval(30, 30, 15, 15); T.elips((0, 0), 6.4, 6.4, 'gece', 0); halka(T, (0, 0), 7.4, 7.4, 1.8, 'demir', 6, kay=.2); [T.cokgen([(x - 1.4, 5 * y), (x + 1.4, 5 * y), (x, .6 * y)], 'celik', 2 if y > 0 else 1, 7, False) for x, y in ((-3.4, 1), (0, 1), (3.4, 1), (-1.7, -1), (1.7, -1))]; T.nokta(-7, 0, 'pas', 2, 20, 1, 2); T.nokta(6, 0, 'pas', 2, 20, 1, 2); return T
@cizim('nesne', 'kapanyer', 3)
def _(i):   # yerdeki kapan: 0 açılıyor, 1 kurulu (dişler yukarı), 2 kapandı
    T = Tuval(40, 30, 20, 8); T.taban = -1.4; w = (7, 12, 4.6)[i]; h = (5, 3.4, 9)[i]; T.kapsul((-w, .8), (w, .8), 1.3, 1.3, 'demir', 4, kay=.1); T.elips((0, 1.4), 3., 1.3, 'pas', 6)
    for s in (-1, 1):
        T.kapsul((s * w, .8), (s * w * (.96, 1., .5)[i], h), 1.2, .9, 'demir', 5, kay=.15)
        for k in range(3 if i == 1 else 2): x = s * w * (1 - .3 * k) if i < 2 else s * 1.6; y = 1 if i < 2 else 3 + k * 3.4; T.cokgen([(x - 1.5, y), (x + 1.5, y), (x - s * .8, y + 5)] if i < 2 else [(s * 3, y - 1.4), (s * 3, y + 1.4), (-s * 1.6, y)], 'celik', 2 + (s > 0), 7, False)
    if i == 2: T.kapsul((-3.6, 9), (3.6, 9), 1.2, 1.2, 'demir', 5, kay=.2)
    zincir(T, [(w, 1), (w + 4, .8), (w + 7, .8)], 'celik', 3, 1.1, 2.4); return T
@cizim('mermi', 'karahilal', 3)
def _(i):   # çırağın kara hilali: aynı biçim, kül kızılı tonlar
    A = CIZ['mermi'][f'hilal_{i}'][0](i); d = A.a[..., 3] > 0; y = A.a[..., :3].astype(int).sum(-1); S = sorted(set(y[d])); T = R8(0x2b1520, 0x5a2a36, 0x8c484a, 0xe88828, 0xffd870)
    for n, v in enumerate(S): A.a[d & (y == v)] = T[min(4, n * 5 // len(S))]
    return A.disla() if hasattr(A, 'disla') else A
@cizim('mermi', 'soybicak', 4)
def _(i):   # soytarının dönen bıçağı: her kare çeyrek tur, sapında çıngırak
    T = Tuval(32, 32, 16, 16); S = sap((0, 0), 20 - 90 * i); T.cokgen([S(0, -2), S(0, 2), S(10.4, 0)], 'celik', 3, 5); T.cokgen([S(0, 0), S(0, 2), S(10.4, 0)], 'celik', 1, 5.2, False); T.kapsul(S(-.6, -2.8), S(-.6, 2.8), .9, .9, 'altin', 6); T.kapsul(S(-1.4), S(-6), 1.2, 1.1, 'kadife', 5); T.elips(S(-7.4), 1.7, 1.7, 'altin', 6); return T
@cizim('nesne', 'cukur', 2)
def _(i):   # kazılmış çukur: yerin içine iner; iki yanda toprak yığını, içinde kökler. Kök: yer çizgisi
    A = Alan(64, 40, 32, 24); w = (12, 20)[i]; h = (6, 15)[i]; v = np.clip(-A.Y / h, 0, 1); en = w * (1 - .34 * v ** 1.6) + 1.2 * np.sin(A.Y * 1.7); ic = (A.Y <= 0) & (A.Y > -h) & (np.abs(A.X) < en)
    A.boya(ic, R8(0x4a4358)[0]); A.boya(ic & (np.abs(A.X) < en - 1.4), R8(0x1d1728)[0]); A.boya(ic & (np.abs(A.X) < en - 3.2) & (A.Y < -1), (0x07, 0x06, 0x0f, 255))
    for x, y in ((-.8, -4), (.74, -7), (-.6, -10)): A.boya(ic & (np.abs(A.X - x * w) < 2.4) & (np.abs(A.Y - y) < 1), R8(0x46303a)[0])
    for s, k in ((-1, 1.), (1, .8)):
        for dx, r in ((0, 5.), (4.4, 3.4), (-3.6, 3.)): c = (s * (w + 4 + dx * .8), 0); d = np.hypot(A.X - c[0], (A.Y - c[1]) * 1.25); m = (d < r * k * (.6 + .4 * i)) & (A.Y >= 0); A.boya(m, R8(0x46303a)[0]); A.boya(m & (A.Y > r * k * .3) & (A.X > c[0] - 1), R8(0x6c4a4c)[0])
    return A.disla()
@cizim('nesne', 'cubuk', 3)
def _(i):   # yere saplı demir çubuk: ucunda top; 1–2 üstünde kıvılcım
    T = Tuval(40, 90, 20, 8); T.taban = -1.4; T.kapsul((0, -1), (0, 52), 1.2, 1., 'demir', 4, kay=.15); [T.kapsul((-1.8, y), (1.8, y), .9, .9, 'tunc', 6) for y in (40, 43, 46)]; T.elips((0, 54), 2.6, 2.6, 'altin', 6); T.cokgen([(-1, 56), (1, 56), (0, 63)], 'celik', 3, 6); [T.elips((x, .2), 3., 1.6, 'kayatas', 6) for x in (-3.4, 3.6)]
    if i: l = ([(0, 63), (4, 59), (2, 55), (6, 50)], [(0, 63), (-4, 60), (-2.4, 54), (-6, 51)])[i - 1]; isik(T, *l, m='ruh', t=3, z=40); isik(T, *[(x, y - 10) for x, y in l[1:]], m='ruh', t=2, z=40)
    return T
@cizim('nesne', 'sancak', 4)
def _(i):   # dikili kızıl sancak: 0–2 dalgalanır, 3 devrilmiş
    T = Tuval(110, 100, 46, 10); T.taban = -1.4; S = sap((0, 0), 90 if i < 3 else 12); T.kapsul(S(-1), S(64), 1.4, 1.2, 'ahsap', 6); T.cokgen([S(64, -2.6), S(72, 0), S(64, 2.6)], 'altin', 2, 8); T.kapsul(S(63, -3), S(63, 3), 1.2, 1.2, 'altin', 8)
    l = kiv_cizgi(S(51), 178 if i < 3 else -168, 6, 5, 0, 15 if i < 3 else 6, i * 2.1, 1.); l = l if i < 3 else [(x, max(1.4, y)) for x, y in l]; uc = T.serit(l, [22, 21.4, 21, 20.4, 20, 19.4, 19] if i < 3 else [9, 8, 8, 7, 7, 6, 5], 'kadife', 4, (2, 1, 2, 1, 2), .02); d = yon(aci(l[-2], l[-1]), 1)
    [T.cokgen([uc(u - .17), uc(u + .17), top(uc(u), (d[0] * L, d[1] * L))], 'kadife', 1, 3.8, False) for u, L in ((.17, 9), (.5, 3), (.83, 10))]; T.grup += 1
    if i < 3: c = lerp(l[2], l[3], .6); halka(T, c, 5.4, 4., 1.3, 'altin', 9, 0, kay=.1); T.elips(c, 1.6, 1.6, 'altin', 9.4)
    [T.elips((x, .2), 3.4, 1.8, 'kayatas', 8) for x in (-4, 4)]; return T
IMZA = (('..kkk..', '.kcdck.', '.kccdk.', 'kbcccdk', 'kbbccck', 'kkkkkkk', '..kak..'), ('kkkkkk.', 'kcddck.', 'kccdk..', 'kbccck.', 'kkkkkk.', 'k......', 'k......'), ('kk.kk..', 'kckkck.', '.kckkck', '..kdkkd', '.kckkck', 'kckkck.', 'kk.kk..'))
@cizim('nesne', 'imza', 3)
def _(i): return harita(IMZA[i], pal('abcd', ('altin', 'kadife', 'kor')[i]), 3, 0)   # düşmanın üstündeki küçük simge: 0 çan zırhı, 1 sancak, 2 uluma
def karanlik_(ic=95, adim=20, ad='karanlik_0'):   # oyuncunun çevresini açık bırakan örtü: ortası tam saydam, yedi basamakta tam koyu, yatık elips
    y, x = np.mgrid[0:560, 0:940]; h = np.hypot((x + .5 - 470) / 1.12, (y + .5 - 280) / .92); d = basamak(np.clip((h - ic) / adim + .5, 0, 7), BAY4, 1.6); a = np.zeros((560, 940, 4), np.uint8); a[..., :3] = (0x07, 0x06, 0x0f); a[..., 3] = np.array([0, 22, 52, 90, 132, 176, 218, 255])[np.clip(d, 0, 7)]; return {ad: (a, 470, 280)}
DUZ = {'karanlik': karanlik_, 'karanlik2': lambda: karanlik_(44, 13, 'karanlik_1')}      # ikincisi kuyunun karanlık dalgası
ATLAS = {'izd': _izd} | {a: functools.partial(lambda a: {k: son(f(i)) for k, (f, i) in CIZ[a].items()}, a) for a in CIZ}
