# Düşman ve boss rig'lerinin ortak parçaları: pahlı plaka, yırtık kumaş, zincir, kafatası, uzuv, silah çerçevesi, poz türetme.
# Yerel çerçeve = (x, y) -> dünya işlevi: `yerel` (gövde, baş) ve `sap` (silah). Ayrıntı katı `leke`/`cizik` son parçanın yalnız tonunu değiştirir.
from cizer import *
from dusmanlar import D
for _a, _t in dict(tul=(0x352e50, 0x5f567c, 0x928aaa, 0xcfc9d6), demir=(0x20233a, 0x3c425c, 0x646d8a, 0xa3adc6), ten=(0x3f2c36, 0x725354, 0xa58272, 0xd6b89e),
                   islak=(0x14233c, 0x254462, 0x40698a, 0x7ea9b6), buz=(0x34709a, 0x69b0d4, 0xaee2f0, 0xf0ffff), tunc=(0x33282c, 0x68523a, 0xa4844a, 0xdec27e),
                   tuy=(0x15182a, 0x2b3450, 0x4e5c82, 0x8898ba), kadife=(0x300d1f, 0x631932, 0x9a2b3e, 0xd65e54), yildiz=(0x10163a, 0x203064, 0x3a5698, 0x7a9ad0),
                   kulkizil=(0x2b1520, 0x5a2a36, 0x8c484a, 0xbf8274), siyah=(0x15151f, 0x292a3c, 0x464a62, 0x737a94)).items():
    MAL.setdefault(_a, _t); _a in AD or AD.append(_a)
def yerel(o, q=0., s=1.):   # q derece saat yönünün TERSİNE döner, s ölçek
    c, n = math.cos(math.radians(q)) * s, math.sin(math.radians(q)) * s; return lambda x, y: (o[0] + x * c - y * n, o[1] + x * n + y * c)
def sap(h, a, ag=1):   # silah çerçevesi: x sap boyunca, y ağız tarafı (ag=1 saat yönü)
    u = yon(a); n = (u[1] * ag, -u[0] * ag); return lambda x, y=0: (h[0] + u[0] * x + n[0] * y, h[1] + u[1] * x + n[1] * y)
def aci(a, b): return math.degrees(math.atan2(b[1] - a[1], b[0] - a[0]))
def _maske(T, p, cizgi=False, kal=1):
    im = Image.new('1', (T.w, T.h)); q = [(x + T.kx - .5, T.h - T.ky - y - .5) for x, y in p]; d = ImageDraw.Draw(im); d.line(q, fill=1, width=kal) if cizgi else d.polygon(q, fill=1); return np.array(im)
def plaka(T, p, m, z=0., kal=2., ic=1, kay=0., egim=.72, yeni=True):   # pahlı çokgen: kenar eğimi ışığa göre açılır ya da koyulur, içi düz
    n = len(p); al = sum(p[i][0] * p[(i + 1) % n][1] - p[(i + 1) % n][0] * p[i][1] for i in range(n)); y = 1 if al > 0 else -1; en = np.full((T.h, T.w), 1e9); nx = np.zeros_like(en); ny = np.zeros_like(en)
    for i in range(n):
        a, b = p[i], p[(i + 1) % n]; dx, dy = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dy)
        if L < .05: continue
        t = np.clip(((T.X - a[0]) * dx + (T.Y - a[1]) * dy) / (L * L), 0, 1); d = np.hypot(T.X - a[0] - t * dx, T.Y - a[1] - t * dy); k = d < en - 1e-6; en[k] = d[k]; nx[k] = dy / L * y; ny[k] = -dx / L * y
    T._yaz(_maske(T, p), np.full((T.h, T.w), float(z)), m, np.where(en < kal, T._ton(nx * egim, ny * egim, math.sqrt(1 - egim * egim), kay), ic)); T.grup += yeni
def leke(T, p, d=-1, g=None):   # son parçanın (ya da g'den bu yana çizilenlerin) içinde bir bölgeyi d ton kaydırır
    g = T.grup - 1 if g is None else g; y = _maske(T, p) & (T.g >= g) & (T.g < 9999); T.t[y] = np.clip(T.t[y] + d, 0, 3)
def cizik(T, *p, d=-1, g=None):   # tek piksellik çatlak, dikiş, kat çizgisi
    g = T.grup - 1 if g is None else g; y = _maske(T, p, True) & (T.g >= g) & (T.g < 9999); T.t[y] = np.clip(T.t[y] + d, 0, 3)
def cizgi(T, *p, m='kemik', t=2, z=10., kal=1): T._yaz(_maske(T, p, True, kal), np.full((T.h, T.w), float(z)), m, t); T.grup += 1   # tek piksellik katı çizgi (kaburga, ip, diken)
def el(T, y, m, t, z=99):   # ışık pikseli: gölge ve kenar ışığı almaz
    y = y & (z >= T.z); T.z[y] = z; T.m[y] = AD.index(m); T.t[y] = t; T.g[y] = 9999
def isik(T, *p, m='ruh', t=3, z=99): el(T, _maske(T, p, True), m, t, z)
def isikc(T, p, m='ruh', t=3, z=99): el(T, _maske(T, p), m, t, z)
def halka(T, c, rx, ry, kal, m, z=0., a=0., ton=None, kay=0.):   # içi boş elips; ton verilirse ışık gibi düz
    q = math.radians(a); X, Y = T.X - c[0], T.Y - c[1]; u, v = X * math.cos(q) + Y * math.sin(q), -X * math.sin(q) + Y * math.cos(q); d = np.hypot(u / rx, v / ry); i = np.hypot(u / max(rx - kal, .01), v / max(ry - kal, .01)); y = (d <= 1) & (i > 1)
    if ton is not None: el(T, y, m, ton, z); return
    h = np.maximum(np.hypot(X, Y), .01); T._yaz(y, np.full((T.h, T.w), float(z)), m, T._ton(X / h * .7, Y / h * .7, .71, kay)); T.grup += 1
def zincir(T, nok, m='celik', z=10., r=1.9, adim=3.3, kay=0.):   # bir halka yüzden (delikli), bir halka yandan
    s = [0.]
    for a, b in zip(nok, nok[1:]): s.append(s[-1] + math.hypot(b[0] - a[0], b[1] - a[1]))
    i = 0; x = adim * .5; n = 0
    while x < s[-1]:
        while s[i + 1] < x: i += 1
        c = lerp(nok[i], nok[i + 1], (x - s[i]) / max(s[i + 1] - s[i], 1e-6)); a = aci(nok[i], nok[i + 1])
        if n % 2 == 0 and r > 1.3: halka(T, c, r + .7, r, 1.15, m, z, a, kay=kay)
        elif n % 2 == 0: T.elips(c, r + .5, r, m, z, a, kay)
        else: T.kapsul(top(c, yon(a, -adim * .42)), top(c, yon(a, adim * .42)), .75, .75, m, z + .6, kay=kay)
        x += adim; n += 1
def kiv_cizgi(q, a, n, boy, kiv=0., dal=0., faz=0., don=1.1):   # kumaş, zincir, kuyruk orta çizgisi: açı + kıvrım + dalga
    r = [q]
    for i in range(n): r.append(top(r[-1], yon(a + kiv * i + dal * math.sin(faz + i * don), boy)))
    return r
def etek(G, x, y0, boy, eg, n=3, sal=0., t=1., yer=1.6):   # gövdeye bağlı kumaşın orta çizgisi: gövde yattıkça yerçekimine döner; sal = uçta yatay savrulma
    q = G(x, y0); a = aci(q, G(x, y0 - 1)); w = min(1., abs(eg) / 80.) * t; a += ((-90 - a + 180) % 360 - 180) * w; return [(q[0] + yon(a, boy * i / n)[0] + sal * (i / n) ** 1.5, max(yer + .4 * i, q[1] + yon(a, boy * i / n)[1])) for i in range(n + 1)]
def sark(a, b, n=8, c=6.):   # iki nokta arası sarkan ip/zincir
    return [(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t - c * 4 * t * (1 - t)) for t in (i / n for i in range(n + 1))]
def kumas(T, nok, gen, m, z, tonlar=(0, 1, 2, 1, 2), dis=((.1, 4), (.36, 7), (.62, 3), (.88, 6)), kay=.02, g=.13):   # şerit + yırtık uç (u, uzunluk)
    uc = T.serit(nok, gen, m, z, tonlar, kay); d = yon(aci(nok[-2], nok[-1]), 1); k = len(tonlar)
    for u, b in dis: T.cokgen([uc(max(0, u - g)), uc(min(1, u + g)), top(uc(u + .03), (d[0] * b, d[1] * b))], m, tonlar[min(k - 1, max(0, int(u * k)))], z - kay * len(nok), False)
    T.grup += 1; return uc
def cuppe_(T, G, p, m, z=4., gen=(11, 14, 17, 20), tonlar=(0, 1, 2, 1, 2, 1, 0), dis=((.07, 3), (.24, 1.5), (.42, 4), (.6, 2), (.78, 4), (.94, 2)), ust=15, sal=0., ac=.5):   # ayaklara dek inen cüppe: omuz -> kalça -> ayak ortası; yatınca da bacakla gider
    o, r = p['on'], p['ar']; m_ = ((o[0] + r[0]) / 2 + sal, max(1.6, (o[1] + r[1]) / 2 + 1.4)); k = p['k']; n = [G(0, ust), G(0, ust * .35), lerp(k, m_, .5), m_]; w = list(gen); w[3] += abs(o[0] - r[0]) * ac; w[2] += abs(o[0] - r[0]) * ac * .4
    return kumas(T, n, w, m, z, tonlar, dis, g=.09)
def kristal(T, q, a, boy, gen, z=10., m='buz', t=(1, 2, 3)):   # iki yüzlü sivri kristal: koyu yüz, açık yüz, parlak sırt
    u, v = yon(a), yon(a - 90); f = lambda x, y: (q[0] + u[0] * x + v[0] * y, q[1] + u[1] * x + v[1] * y); o = boy * .58
    T.cokgen([f(-1, -gen), f(o, -gen * .8), f(boy, 0), f(o, gen * .15), f(-1, gen * .1)], m, t[0], z, False); T.cokgen([f(-1, gen * .1), f(o, gen * .15), f(boy, 0), f(o, gen * .85), f(-1, gen)], m, t[1], z, False); T.grup += 1; cizik(T, f(1, gen * .1), f(boy - .6, 0), d=1)
def yosun(T, l, m='curuk', z=30., faz=0., sal=2.):   # sarkan ince şeritler: (x, y, boy)
    for i, (x, y, b) in enumerate(l):
        d = sal * math.sin(faz + i * 1.7); T.kapsul((x, y), (x + d * .4, y - b * .55), 1., .85, m, z); T.kapsul((x + d * .4, y - b * .55), (x + d, y - b), .85, .4, m, z)
def seritler(T, a, b, boylar, aci0, m, z, gen=5., yay=5., kiv=0., dal=8., faz=0., tonlar=((0, 1, 0), (1, 2, 1)), yer=None, n=7, dz=-.12, uc=.18):   # a-b arasından çıkan ayrı ayrı yırtık şeritler: etek, duvak, pelerin
    k = len(boylar)
    for i, L in enumerate(boylar):
        u = i / max(1, k - 1); l = kiv_cizgi(lerp(a, b, u), aci0 + (u - .5) * yay * k, n, L / n, kiv, dal, faz + i * .8, .9)
        if yer is not None: l = [(x, max(yer + .5 * (i % 3), y)) for x, y in l]
        T.serit(l, [gen * (1. if j < n * .45 else 1 - (1 - uc) * (j / n - .45) / .55) for j in range(n + 1)], m, z + dz * (i if i % 2 else i + k), tonlar[i % len(tonlar)], .01)
def uzuv(T, a, b, l1, l2, r, m, z, z2=None, y=-1, m2=None):   # iki kemikli uzuv; r = (üst, orta, uç); dirsek ve uç döner
    d, b = ik(a, b, l1, l2, y); T.kapsul(a, d, r[0], r[1], m, z); g = T.grup; T.kapsul(d, b, r[1], r[2], m2 or m, z + .5, z if z2 is None else z2); return d, b
def sargi(T, a, b, r, n=3, egik=.8, d=-1, g=None):   # uzuv üstünde bez sargı çizgileri
    L = math.hypot(b[0] - a[0], b[1] - a[1]) or 1; u = ((b[0] - a[0]) / L, (b[1] - a[1]) / L)
    for i in range(n): c = lerp(a, b, (i + .6) / n); cizik(T, (c[0] - u[1] * r - u[0] * egik, c[1] + u[0] * r - u[1] * egik), (c[0] + u[1] * r + u[0] * egik, c[1] - u[0] * r + u[1] * egik), d=d, g=g)
def bacaklar(T, p, l, r, m, m2=None, ayak='deri', kl=2., h=-1., boy=4.5, ra=2.3, z=(3, -5), alt=None, ku=2.6):   # iki bacak: (kalça, diz, bilek) ön, arka
    c = {}
    for ad, a, x, zz, mm, ac in (('ar', p['ar'], -kl, z[1], m2 or m, p['ay'][1]), ('on', p['on'], kl, z[0], m, p['ay'][0])):
        ka = top(p['k'], (x, h)); dz, bi = ik(ka, (a[0], a[1] + ku), l, l, 1); T.kapsul(ka, dz, r, r * .82, mm, zz); T.kapsul(dz, bi, r * .8, r * .68, alt or mm, zz + .5)
        T.kapsul(top(bi, yon(ac, -1.4)), top(bi, yon(ac, boy)), ra, ra * .72, ayak, zz + 1); c[ad] = (ka, dz, bi)
    return c['on'], c['ar']
def alev(T, q, a, boy, gen, faz=0., z=30., m='kor', dal=16., kiv=0., t0=0):   # alev dili: iç içe tonlar, ucu kıvrılır
    for t, w, u in ((t0, 1., 1.), (t0 + 1, .7, .8), (t0 + 2, .42, .58), (t0 + 3, .2, .34)):
        if t > 3 or gen * w < .45: continue
        n = max(3, int(boy * u / 2.2)); l = kiv_cizgi(q, a, n, boy * u / n, kiv, dal, faz, .9); s, o = [], []
        for i, c in enumerate(l):
            g = gen * w * (1 - (i / n) ** 1.4) * (1.12 if i == 1 else 1); b = aci(l[max(0, i - 1)], l[min(n, i + 1)]) + 90; s.append(top(c, yon(b, g))); o.append(top(c, yon(b, -g)))
        isikc(T, s + o[::-1], m, t, z + t * .01)
def kure(T, c, r, m='ruh', z=40., kiv=0):   # ışık topu: iç içe tonlar; kiv > 0 ise çevresinde dönen kıvılcımlar
    for t, k in ((0, 1.), (1, .84), (2, .62), (3, .34)): el(T, np.hypot(T.X - c[0] - r * .1 * t * .4, T.Y - c[1] - r * .1 * t * .5) < r * k, m, t, z + t * .1)
    for i in range(int(kiv)): q = yon(i * 360 / kiv + r * 31, r + 2. + i % 2); T.nokta(c[0] + q[0], c[1] + q[1] + .5, m, 2 + i % 2, z)
def kafatasi(T, R, z=9., m='kemik', cene=0., goz=((1.7, .7, 1.9), (5.2, .7, 1.)), kay=0., dis=True):   # yüzü sağa bakan kafatası; R ölçeği taşır (yarıçap ~6,5 birim); cene: ağız açıklığı, None: çenesiz
    s = math.dist(R(1, 0), R(0, 0)); a = aci(R(0, 0), R(1, 0)); T.elips(R(-.4, 1.4), 6.8 * s, 5.9 * s, m, z, a, kay); g = T.grup - 1; T.kapsul(R(-.6, -1.6), R(2.4, -2.8), 1.7 * s, 1.5 * s, m, z + 2 * s, kay=kay)
    T.cokgen([R(1.2, -2.2), R(6.8, -1.8), R(7., -4.8), R(1.6, -5.4)], m, 2 if kay > -.05 else 1, z + 4 * s)
    if dis: [cizik(T, R(x, -3.4), R(x, -5.6), d=-2) for x in ((2.8, 4.2, 5.6) if s > .8 else (4.,))]
    if cene is not None:
        J = yerel(R(-1., -4.4), a - cene * 9, s); T.cokgen([R(-1, -4), R(6.4, -4.4), J(6.2, -.4), J(0, 0)], 'gece', 0, z - .2); T.cokgen([J(-1, 1.6), J(.8, .2), J(6.4, -.6), J(6.6, -2.4), J(4.8, -3.8), J(1, -3.4), J(-1.4, -1)], m, 1 if s < .8 else 2, z + 3.6 * s); cizik(T, J(-1, -1.2), J(1, -3.2), J(4.8, -3.6), d=-1)
        if dis: [cizik(T, J(x, 0), J(x, -1.6), d=-2) for x in ((2.6, 4., 5.4) if s > .8 else (3.6,))]
    for x, y, r in goz: T.elips(R(x, y), r * 1.08 * s, r * s, 'gece', z + 7 * s, a - 22)
    T.cokgen([R(3.9, -1.5), R(5.2, -1.3), R(4.8, -3.1)], 'gece', 0, z + 9 * s); return g
def kemik(T, a, b, r=1.2, z=8., m='kemik', kay=0.):   # iki ucu boğumlu uzun kemik
    d = yon(aci(a, b) + 90, r * .8); T.kapsul(a, b, r * .8, r * .8, m, z, kay=kay)
    for c in (a, b): [T.elips(top(c, (d[0] * k, d[1] * k)), r * 1.05, r * 1.05, m, z + .3, kay=kay) for k in (1, -1)]
# --- poz türetme
KES = {'iki', 'ag', 'ok', 'kal', 'el', 'bos', 'ka', 'zt', 'yer', 'sn', 'ca', 'kol', 'su', 'dm', 'pr', 'tas', 'tl', 'ar_', 'g2', 'es', 'hn', 'kb'}; KISA = {'bz', 'ta', 'sa'}   # ara değer almayanlar; kısa yoldan dönen kumaş açıları
def ara(a, b, t):
    r = dict(a)
    for q, y in b.items():
        x = a.get(q, y); r[q] = (x if t < .5 else y) if q in KES or x is None or y is None or isinstance(y, (str, bool)) else lerp(x, y, t) if isinstance(x, tuple) else x + ((y - x + 180) % 360 - 180) * t if q in KISA else x + (y - x) * t
    return r
def vur(b, h, v, s, ger=None, t0=.55, t5=.5, son=None):   # altı kare: kasılma, çekiliş, gergin bekleyiş, TEMAS, takip, toparlanma
    return [ara(b, h, t0), h, h | (ger or dict(k=(h['k'][0] - 1, h['k'][1] - .8))), v, s, son or ara(s, b, t5)]
def adim(f, n=6, hiz=8., kal=4., boy=18.5, sek=1.):   # yürüme: kök yüksekliği ve ayaklar (yerde geriye, havada öne)
    a = 2 * math.pi * f / n; c = lambda t: (hiz * math.cos(t), max(0, kal * math.sin(t))); return dict(k=(1, boy + sek * abs(math.cos(a))), on=c(-a), ar=c(-a + math.pi), ay=(-12 if c(-a)[1] > 1 else 0, -12 if c(-a + math.pi)[1] > 1 else 0))
def tepki(b, s=1., **ek):   # vuruş yönüne göre savruluş, havada, sersem, ölüm, çöküş, açık. s: kalça yüksekliği / 19. ek[ad] = dict ya da kare başına liste
    N = lambda **q: b | {a: (v[0] * s, v[1] * s) if a in ('k', 'e1', 'e2', 'on', 'ar') else v for a, v in q.items()}
    Q = dict(
        vyukari=[N(k=(-4, 21), eg=-32, e1=(9, 37), e2=(-13, 32), bas=-24, on=(5, 3), ar=(-8, 0), ay=(20, 0), ger=3, bz=-60, iki=0)],
        vorta=[N(k=(-6, 17), eg=32, e1=(15, 24), e2=(12, 21), bas=-6, on=(4, 0), ar=(-11, 0), ger=3, bz=-20)],
        vasagi=[N(k=(-1, 12), eg=52, e1=(14, 6), e2=(2, 4), bas=18, on=(7, 0), ar=(-9, 0), ger=1, bz=-170, iki=0)],
        havada=[N(k=(-2, 17), eg=-62, e1=(-14, 37), e2=(-22, 22), bas=-20, on=(13, 20), ar=(8, 12), ay=(40, 30), ger=3, bz=30, iki=0), N(k=(0, 15), eg=-84, e1=(-22, 27), e2=(-24, 11), bas=-14, on=(15, 16), ar=(15, 9), ay=(50, 40), ger=3, bz=70, iki=0)],
        sersem=[N(k=(-1, 14), eg=28, e1=(9, 8), e2=(0, 7), bas=24, on=(7, 0), ar=(-7, 0), ger=2, bz=-100, iki=0), N(k=(1, 13.4), eg=34, e1=(11, 7), e2=(3, 6), bas=32, on=(7, 0), ar=(-7, 0), ger=2, bz=-90, iki=0)],
        acik=[N(k=(-4, 17), eg=-26, e1=(-9, 36), e2=(-17, 24), bas=-16, on=(8, 0), ar=(-11, 0), ay=(16, 0), ger=3, bz=-70, iki=0), N(k=(-3, 15), eg=-16, e1=(-12, 27), e2=(-16, 13), bas=8, on=(9, 0), ar=(-11, 0), ay=(10, 0), ger=2, bz=-86, iki=0)])
    Q['yerde'] = [N(k=(-6, 4), eg=-88, e1=(-25, 5), e2=(-14, 3), bas=-4, on=(10, 1), ar=(6, 0), ay=(70, 60), ger=3, bz=0, iki=0)]
    Q['cokus'] = [{}, N(k=(0, 8), eg=48, e1=(13, 4), e2=(4, 3), bas=30, on=(8, 0), ar=(-10, 0), ay=(0, -50), iki=0), N(k=(0, 5), eg=78, e1=(20, 3), e2=(14, 2), bas=20, on=(4, 0), ar=(-14, 0), ay=(0, -70), iki=0), N(k=(0, 4), eg=90, e1=(21, 3), e2=(14, 2), bas=10, on=(2, 0), ar=(-14, 0), ay=(0, -80), iki=0)]
    def uy(a): e = ek.get(a, {}); Q[a] = [x | (e[min(i, len(e) - 1)] if isinstance(e, (list, tuple)) else e) for i, x in enumerate(Q[a])]
    for a in Q:
        if a != 'cokus': uy(a)
    v, y = Q['vyukari'][0], Q['yerde'][0]; Q['olum'] = [ara(v, y, .3), ara(v, y, .72), y, y | dict(k=(y['k'][0], y['k'][1] * .7))]; Q['cokus'][0] = Q['sersem'][1]
    if 'sn' in b:   # göz ışığı söner: 0 canlı … 3 yok
        for a, l in (('sersem', (1, 1)), ('yerde', (1,)), ('olum', (1, 1, 2, 3)), ('cokus', (1, 1, 2, 3))): Q[a] = [x | dict(sn=t) for x, t in zip(Q[a], l)]
    uy('olum'); uy('cokus'); return Q
