# On boss'un (Örs Kardeşler iki kişi: 11 atlas) bütün animasyonları. Her boss: kendi silüeti, baskın malzemesi ve ışığı. Ortak parçalar iskelet.py'de.
import copy
from iskelet import *
from iskelet import _maske
for _a, _t in dict(mum=(0x7a4a34, 0xb98a5a, 0xe8cf98, 0xfff4cf), toprak=(0x211c26, 0x423b38, 0x6b644e, 0xa09a70), yarasa=(0x15101f, 0x2c2342, 0x4a3d6b, 0x7d70a4), kan=(0x3d0a1a, 0x7d1628, 0xc22f3a, 0xff8a66), solgun=(0x4a5266, 0x8e9aa0, 0xc9d2c4, 0xf2f6e4),
                   kavruk=(0x3c1f26, 0x77392f, 0xb46c44, 0xeab06c), ocak=(0x191722, 0x34313f, 0x5c5766, 0x958f9a), ocaktas=(0x231a26, 0x46333c, 0x735250, 0xa98070), cantunc=(0x1c3438, 0x3f6b62, 0x77a389, 0xd4e4ac), kece=(0x2b2030, 0x553f4c, 0x8a6a68, 0xc4a58e), kulbez=(0x4b475c, 0x918b98, 0xcac2bb, 0xf4ecd8), kulbez2=(0x2a283b, 0x545068, 0x85808f, 0xb8b1b3), karaaltin=(0x14101c, 0x2d2638, 0x5a4c5c, 0xeac474), kurk=(0x4c4858, 0x938c94, 0xd2cac4, 0xfcf6ea), kok=(0x1e1719, 0x46342d, 0x7a5a46, 0xb08e70), bulut=(0x161a30, 0x2c3558, 0x50608c, 0x93a8cc), simsek=(0x3a5fd0, 0x6fb0ff, 0xbfeaff, 0xffffff), golge=(0x07060f, 0x160e2b, 0x32205e, 0x7450b8), abis=(0x10243c, 0x1f4a63, 0x3b7c86, 0x86c6b4), su=(0x1f6d8e, 0x46a9bd, 0x93dcd4, 0xeafff2), keten=(0x4a5560, 0x84918c, 0xc2c6a8, 0xf4eccb), cam=(0x1f4fb0, 0x3f86e0, 0x8fc4ff, 0xe4f4ff), kulten=(0x3b3447, 0x766a74, 0xb8aa9e, 0xe9ddc6)).items():
    MAL.setdefault(_a, _t); _a in AD or AD.append(_a)
KES.update(('dus', 'mu', 'sol', 'sar', 'yg', 'kz', 'on_')); KISA.update(('pa',)); TUR = {}   # önek -> (çizim, pozlar, tabanı kesilmeyen kareler)
class Genis(Tuval):   # boss tuvali büyük: her parça yalnız kendi penceresinde hesaplanır, sonuç aynıdır
    def pen(s, p, r=1.):
        x = [q[0] for q in p]; y = [q[1] for q in p]; k = lambda v, u: min(max(0, int(v)), u); a, c = k(min(x) - r + s.kx - 1, s.w - 1), k(s.h - s.ky - max(y) - r - 1, s.h - 1); b, d = max(a + 1, k(max(x) + r + s.kx + 2, s.w)), max(c + 1, k(s.h - s.ky - min(y) + r + 2, s.h))
        v = copy.copy(s); v.w, v.h, v.kx, v.ky = b - a, d - c, s.kx - a, d - s.h + s.ky; [setattr(v, n, getattr(s, n)[c:d, a:b]) for n in 'zmtgXY']; return v
    def kapsul(s, a, b, ra, rb, *q, **o): v = s.pen((a, b), max(ra, rb)); Tuval.kapsul(v, a, b, ra, rb, *q, **o); s.grup = v.grup
    def elips(s, c, rx, ry, *q, **o): v = s.pen((c,), max(rx, ry)); Tuval.elips(v, c, rx, ry, *q, **o); s.grup = v.grup
    def cokgen(s, p, *q, **o): v = s.pen(p); Tuval.cokgen(v, p, *q, **o); s.grup = v.grup
def _dar(f, cok):   # iskelet çizimi parçanın penceresinde
    def g(T, *q, **o): v = T.pen(q if cok else q[0], 3); r = f(v, *q, **o); T.grup = v.grup; return r
    return g
plaka, leke, isikc = (_dar(f, 0) for f in (plaka, leke, isikc)); cizgi, cizik, isik = (_dar(f, 1) for f in (cizgi, cizik, isik))
# ============ ORTAK ============
def agir_(b, s, **ek):   # ağır gövde tepkileri: savruluş küçük ama okunur, sersem tek diz üstünde. s: kalça yüksekliği / 19. ek[ad] = dict ya da kare başına liste
    e = b['eg']; N = lambda **q: b | {a: (v[0] * s, v[1] * s) if a in ('k', 'e1', 'e2', 'on', 'ar') else v for a, v in q.items()}; Y = dict(iki=0)
    Q = dict(
        vyukari=[N(k=(-3, 19), eg=e - 20, e1=(9, 29), e2=(-12, 24), bas=-22, on=(7, 0), ar=(-8, 0), ay=(12, 0), **Y)],
        vorta=[N(k=(-4, 17), eg=e + 14, e1=(12, 20), e2=(9, 18), bas=6, on=(6, 0), ar=(-10, 0), **Y)],
        vasagi=[N(k=(-1, 14), eg=e + 24, e1=(14, 9), e2=(2, 7), bas=18, on=(8, 0), ar=(-9, 0), **Y)],
        havada=[N(k=(-1, 18), eg=-44, e1=(-3, 35), e2=(-18, 22), bas=-20, on=(12, 15), ar=(6, 7), ay=(40, 30), **Y), N(k=(2, 15), eg=-72, e1=(-13, 27), e2=(-19, 11), bas=-14, on=(16, 14), ar=(15, 6), ay=(50, 40), **Y)],
        sersem=[N(k=(-2, 11), eg=e + 18, e1=(11, 8), e2=(-3, 6), bas=24, on=(9, 0), ar=(-12, 0), ay=(0, -62), **Y), N(k=(-1.4, 10.4), eg=e + 23, e1=(11.6, 7), e2=(-2, 5), bas=32, on=(9, 0), ar=(-12, 0), ay=(0, -62), **Y)],
        acik=[N(k=(-4, 17.4), eg=e - 26, e1=(-6, 33), e2=(-16, 22), bas=-16, on=(8, 0), ar=(-11, 0), ay=(16, 0), **Y), N(k=(-3, 15.6), eg=e - 14, e1=(-10, 23), e2=(-14, 11), bas=8, on=(9, 0), ar=(-11, 0), ay=(8, 0), **Y)],
        yerde=[N(k=(5, 6), eg=-84, e1=(-14, 4), e2=(-18, 3), bas=-14, on=(17, 9), ar=(19, 3), ay=(70, 50), **Y)])
    Q['cokus'] = [{}, N(k=(-1, 9), eg=e + 34, e1=(13, 4), e2=(0, 3), bas=34, on=(9, 0), ar=(-12, 0), ay=(0, -66), **Y), N(k=(-3, 6), eg=66, e1=(18, 3), e2=(9, 2), bas=26, on=(8, 0), ar=(-13, 0), ay=(0, -72), **Y), N(k=(-4, 4.6), eg=80, e1=(19, 2.4), e2=(10, 2), bas=16, on=(6, 0), ar=(-14, 0), ay=(0, -80), **Y)]
    Q['olum'] = [N(k=(-4, 18), eg=e - 34, e1=(4, 33), e2=(-15, 28), bas=-34, on=(6, 0), ar=(-9, 0), ay=(14, 0), **Y)]
    def uy(a): o = ek.get(a, {}); Q[a] = [x | (o[min(i, len(o) - 1)] if isinstance(o, (list, tuple)) else o) for i, x in enumerate(Q[a])]
    for a in Q:
        if a not in ('cokus', 'olum'): uy(a)
    Q['cokus'][0] = Q['sersem'][1]; d = Q['yerde'][0]; Q['olum'] += [ara(Q['sersem'][0], Q['olum'][0], .3), ara(Q['sersem'][1], d, .62), d | dict(k=(d['k'][0], d['k'][1] * .86))]
    if 'sn' in b:   # ışık söner: 0 canlı … 3 yok
        for a, l in (('sersem', (1, 1)), ('yerde', (1,)), ('olum', (0, 1, 2, 3)), ('cokus', (1, 1, 2, 3))): Q[a] = [x | dict(sn=t) for x, t in zip(Q[a], l)]
    uy('olum'); uy('cokus'); return Q
def yumruk(T, h, a, r, m, z, kay=0., n=3):   # kavrayan el: a kavranan sapın açısı; parmak araları koyu
    T.elips(h, r * 1.08, r, m, z, a, kay); g = T.grup - 1; u, v = yon(a), yon(a + 90)
    for i in range(n - 1): t = (i + 1) / n * 2 - 1; c = top(h, (u[0] * r * t, u[1] * r * t)); cizik(T, top(c, (v[0] * r * .15, v[1] * r * .15)), top(c, (-v[0] * r, -v[1] * r)), d=-1, g=g)
def silah_(p):   # silah elde ya da bırakılmış: dus = (x, y, açı, yassılık) yerde yatan, düşen silah
    if not p['dus']: return sap(p['e1'], p['sil'], p['ag'])
    x, y, a, u = p['dus']; S = sap((x, y), a, p['ag']); return lambda i, j=0: S(i, j * u)
def kanat(T, a, b, aci_, boy, m, z, ton=(1, 2, 1, 0), faz=0., kiv=0., dal=3., n=6, yer=1.4, oyuk=.85, kemik_=None, dz=-.02):   # yarasa kanadı kesimli kumaş: a-b arasından çıkan parmaklar, aralarda oyuk kavisli zar
    P = []; k = len(aci_)
    for i, w in enumerate(aci_): L = boy[i] if isinstance(boy, (list, tuple)) else boy; P.append([(x, max(yer, y)) for x, y in kiv_cizgi(lerp(a, b, i / (k - 1)), w, n, L / n, kiv, dal, faz + i * .7, .8)])
    for i in range(k - 1):
        p, q = P[i], P[i + 1]; u, v = p[n], q[n]; c = lerp(lerp(u, v, .5), lerp(p[n - 2], q[n - 2], .5), oyuk); T.cokgen(p + [lerp(lerp(u, c, t), lerp(c, v, t), t) for t in (.2, .4, .6, .8)] + q[::-1], m, ton[i % len(ton)], z + dz * i, False)
    T.grup += 1
    if kemik_ is not None: [cizgi(T, *l, m=m, t=kemik_, z=z + .6) for l in P[1:-1]]
    return P
def cozul(T, s, tohum=3, yuk=20., en=3, sac=1.):   # ışınlanma ve küle dönüş: silüet dikey şeritlere ayrılır, şeritler alttan eriyip yukarı sıyrılır. s: 0 sağlam … 1 yok
    if s <= 0: return
    rg = np.random.RandomState(tohum); d = T.m >= 0; x = np.where(d.any(0))[0]; y = np.where(d.any(1))[0]; a, b, c, e = x[0], x[-1] + 1, y[0], y[-1] + 1; h = e - c; E = {n: getattr(T, n).copy() for n in 'zmtg'}; T.m[:] = -1; T.z[:] = -1e9; i = a
    while i < b:
        w = int(rg.randint(2, en + 2)); u = rg.rand(); k = int(s * yuk * (u * 1.5 - .25)); alt = int(e - h * s * (.15 + .75 * rg.rand())); ust = c + int(h * max(0, s - .5) * rg.rand()); j = min(b, i + w - (rg.rand() < s * 1.4))
        for n in 'zmtg': A = getattr(T, n); o = max(0, ust - k); q = max(o, alt - k); A[o:q, i:j] = E[n][o + k:q + k, i:j]
        for r in range(int(2 + 5 * s * sac)):   # kopan küller
            X = i + rg.randint(0, w); Y = int(c + (e - c) * rg.rand()); Z = Y - int(rg.randint(2, 18) * (.4 + s))
            if X < b and Y < e and Z > 1 and E['m'][Y, X] >= 0: T.m[Z, X] = E['m'][Y, X]; T.t[Z, X] = max(1, E['t'][Y, X]); T.z[Z, X] = 98; T.g[Z, X] = 9999
        i += w
def yigin_(T, x0, x1, h, m, z=0., tohum=1, kay=.04, ic=1, kat=5):   # yere çökmüş kumaş/zırh yığını
    n = 11; rg = np.random.RandomState(tohum); u = [i / (n - 1) for i in range(n)]; ust = [(x0 + (x1 - x0) * t, h * math.sin(math.pi * min(1, max(0, t))) ** .75 * (.72 + .36 * rg.rand()) + 1.4) for t in u]
    plaka(T, [(x0 - 1, -3)] + ust + [(x1 + 1, -3)], m, z, 2., ic, kay); g = T.grup - 1
    for i in range(kat): a = ust[1 + int(rg.randint(0, n - 2))]; cizik(T, a, (a[0] + rg.uniform(-4, 4), a[1] * .5), (a[0] + rg.uniform(-9, 9), 0), d=-1 if i % 3 else 1, g=g)
    return ust
def ton_(t): return int(min(3, max(0, t)))
def don(f, a, faz=0.): return a * math.sin(f * 1.0472 + faz)   # altı karelik döngü
# ============ MEZARLIK ============
# --- Mezar Bekçisi: omuzları mum dolu dev mezarcı; mum sakalına ve pelerinine akıp donmuş, yüzü yok: şapka kenarında üç alev. Hilal ağızlı uzun kürek.
def mum_(T, R, x, y, b, r, z, yan=1., faz=0., egik=0., bs=8.):   # mum gövdesi çerçeveyle eğilir, alev hep göğe
    a, c = R(x, y), R(x, y + b); T.kapsul(a, c, r * 1.06, r * .9, 'mum', z); T.kapsul(R(x + r * .7, y + b * .92), R(x + r * .9, y + b * .3), .8, 1.1, 'mum', z + r); T.elips(c, r * .8, r * .55, 'mum', z + r + 1, 0, .4)
    q = top(c, (0, r * .5))
    if yan > .1: alev(T, q, 90 + egik + 9 * math.sin(faz), bs * yan * (1 + .14 * math.sin(faz * 1.7)), 2.3 * yan ** .5, faz, z + 26, t0=0 if bs > 7 else 1)
    else: T.nokta(q[0], q[1] + 1, 'gece', 0, z + 20, 1, 2)
def akinti(T, R, l, m, z, kay=0.):   # donmuş akıntılar: (x, y, boy, r), ucu damla
    for i, (x, y, b, r) in enumerate(l): u = R(x, y - b); T.kapsul(R(x, y), u, r, r * .72, m, z + .1 * i, kay=kay); T.elips(u, r * .92, r * 1.15, m, z + .1 * i + .3, kay=kay)
def bekci(p):
    T = Genis(340, 200, 130, 34); k, e, f, sn = p['k'], p['eg'], p['fn'], p['sn']; G = yerel(k, -e); C = 'toprak'; W = 'mum'; F = p['faz']; eA = p['ea']; H_ = 'siyah'
    bacaklar(T, p, 11.6, 6, 'bez', None, 'deri', 5, -1, 8, 4.4, z=(0, -14), ku=4.4)
    kumas(T, etek(G, -9, 24, 45, e, 5, f * .16 - 3), [22, 27, 30, 31, 32, 31], C, -16, (0, 1, 0, 1, 2, 1, 0), ((.08, 5), (.24, 2), (.4, 6), (.58, 3), (.76, 7), (.93, 3)))
    o1, o2 = G(0, 19), G(-6, 23); S = silah_(p | dict(e1=p['e2']) if p['sol'] else p); h2 = S(p['iki']) if p['iki'] else p['e2']; al = p['al']; tu = p['iki'] or p['sol']
    d2, h2 = uzuv(T, o2, h2, 17, 17, (7, 5.6, 4.8), C, -14, 12 if tu else -8); T.kapsul(lerp(d2, h2, .62), lerp(d2, h2, .9), 5.4, 5.6, 'bez', 12 if tu else -7); yumruk(T, h2, p['sil'] if tu else aci(d2, h2) + 90, 4.6, 'deri', 28 if tu else -4)
    T.kapsul(G(0, 2), G(-1, 18), 12, 14, C, -4)
    kumas(T, etek(G, 2, 9, 27, e, 4, f * .1), [20, 22, 23, 23, 22], C, 10, (1, 2, 1, 2, 1, 0), ((.1, 4), (.34, 2), (.6, 5), (.88, 3))); T.kapsul(G(-10, 5), G(12.4, 3.6), 2.2, 2.2, 'saman', 12); g = T.grup - 1; [cizik(T, G(x, 7), G(x + 2.4, 2), g=g) for x in range(-9, 13, 4)]
    # kambur ve üstünde donmuş mum
    T.elips(G(-6, 25), 19, 13, C, 0, -e + 10); plaka(T, [G(*q) for q in ((-25, 20), (-23, 29), (-17, 36), (-8, 39), (1, 37.6), (9, 33), (14, 27), (13, 20), (9, 23), (5, 17), (1, 22), (-3, 16), (-7, 23), (-11, 17), (-15, 22), (-19, 15), (-22, 21))], W, 13, 3, 1, .04); g = T.grup - 1
    leke(T, [G(-20, 33), G(-9, 40), G(3, 38), G(-2, 33), G(-13, 30)], 1, g); akinti(T, G, ((-23, 22, 7, 1.9), (-17, 24, 14, 2.3), (-11.4, 24, 8, 1.8), (-6, 25, 17, 2.4), (-.6, 24, 9, 1.8), (10.6, 25, 8, 2)), W, 13.4)
    for x, y, b, r, o in ((-21, 29, 7, 2.5, .8), (-15, 34, 14, 3.1, 1.), (-8, 38, 6, 2.5, .7), (-1.6, 36, 3, 2.4, 0)): mum_(T, G, x, y, b, r, 6, o * max(0, 1 - sn * .4) * al ** .6, F + x, eA, 6.4 * al)
    # baş: karanlık yüz, mum sakal, geniş kenarlı şapka
    R = yerel(G(17.6, 33), -e * .4 - p['bas']); T.elips(R(.6, -2.4), 8.2, 8.4, 'gece', 14)
    plaka(T, [R(*q) for q in ((-6, -4), (-2.6, -7.6), (3, -8.4), (8, -6), (9.8, -11), (8.4, -20), (6.6, -16), (4.8, -31), (2, -20), (-.4, -27), (-2.6, -17), (-5, -21), (-7.4, -11))], W, 22, 2., 2, .02); g = T.grup - 1; cizik(T, R(0, -9), R(1, -18), g=g); cizik(T, R(5, -9), R(4.8, -20), g=g); cizik(T, R(-3.6, -8), R(-3, -16), g=g); leke(T, [R(-7, -4), R(-3, -6), R(-3, -26), R(-8, -20)], -1, g)
    plaka(T, [R(*q) for q in ((-19, -3), (-14.6, 2), (-7, 4.6), (8, 4.4), (16, 1.4), (20, -4.4), (13.6, -2.6), (6, -.4), (-7, -.4), (-13, -2.4))], H_, 26, 1.6, 2, .3); plaka(T, [R(*q) for q in ((-8, 3), (-8.6, 9), (-12.6, 17.4), (-5, 16), (1.6, 18.4), (6.4, 11), (8, 3.4))], H_, 25, 2.4, 2, .24); g = T.grup - 1; leke(T, [R(-13, 18), R(-9, 9), R(-8, 3), R(-4, 3), R(-5, 10), R(-7, 16)], -1, g); cizik(T, R(-1, 16), R(-2, 10), R(1, 6), g=g); T.kapsul(R(-7.6, 5.4), R(7.4, 5.4), 1.3, 1.3, 'saman', 25.4)
    for i, (x, y, b) in enumerate(((-14.6, 1.4, 4), (.4, 4, 5), (15, .8, 4))): mum_(T, R, x, y, b, 2.2, 28, 1 if sn == 0 else (.7 if sn == 1 else (.6 if i == 1 and sn == 2 else 0)), F * 1.3 + i * 2, eA, 9 * al)
    # silah: yarım ay ağızlı kürek
    T.kapsul(S(-28), S(31), 1.8, 1.7, 'ahsap', 24); [cizik(T, S(x, -1.6), S(x + 2.4, 1.6)) for x in (-21, -12, 7, 14, 21)]; T.kapsul(S(-29.4), S(-26), 2.3, 2.1, 'demir', 24.4)
    plaka(T, [S(*q) for q in ((29, -3), (33, -4.6), (34.6, -9), (31, -15), (38, -15), (45, -10.6), (48.6, -4), (49, 3), (46, 10.6), (40, 16.6), (31, 21), (34.6, 13), (35, 8), (33, 4.6), (29, 3))], 'celik', 25, 2.4, 1, .06); g = T.grup - 1
    cizik(T, S(36, -13), S(42, -9), S(45.4, -3), S(45.6, 3), S(43, 9), S(38, 14), d=1, g=g); cizik(T, S(37, -4), S(40, -1), S(38.6, 2.6), d=-1, g=g); cizik(T, S(33, 0), S(44, 0), d=-1, g=g); T.kapsul(S(27.6), S(35), 2.7, 2., 'demir', 25.4)
    # ön kol
    d1, h = uzuv(T, o1, p['e1'], 17, 17, (7.4, 6, 5), C, 20, 25); T.kapsul(lerp(d1, h, .34), lerp(d1, h, .86), 5.2, 5., 'bez', 27); sargi(T, lerp(d1, h, .34), lerp(d1, h, .86), 5.4, 4, 1.2); a = aci(d1, h); q = lerp(d1, h, .3); [T.cokgen([top(q, yon(a + 90, w)), top(q, yon(a + 90, w - 4)), top(lerp(d1, h, .3 + b), yon(a + 90, w - 2.4))], C, t, 32.6, False) for w, b, t in ((6.4, .26, 2), (3, .16, 1), (-.4, .3, 1), (-3, .18, 0))]; T.grup += 1; yumruk(T, h, p['mu'] or (aci(d1, h) + 90 if p['sol'] or p['dus'] else p['sil']), 4.9, 'deri', 32)
    if p['mu']: mum_(T, yerel(h, p['mu'] - 90), 0, -5, 15, 2.9, 31, 1, F, eA, 13)
    P_ = yerel(o1, -e * .6 + min(0, aci(o1, d1) + 60) * .3); plaka(T, [P_(*q) for q in ((-9, -3), (-8, 4), (-3, 7.4), (3, 7), (7.4, 2.4), (7, -4), (3.6, -1), (0, -6), (-4, -1), (-6.6, -6))], W, 29, 2.4, 1, .06); g = T.grup - 1; leke(T, [P_(-6, 4), P_(-2, 8), P_(4, 6), P_(1, 3)], 1, g); akinti(T, P_, ((-7, -1, 6, 1.7), (-1, 0, 10, 2.), (5.8, -1, 5, 1.6)), W, 29.4)
    return T
I_ = lambda **q: D(**{a: v for a, v in q.items() if a in D()}) | dict(ag=1, iki=0, fn=0, sn=0) | {a: v for a, v in q.items() if a not in D()}
B_ = lambda **q: I_(**q) | dict(faz=0, ea=0, al=1., dus=None, mu=0, sol=0) | {a: v for a, v in q.items() if a in ('faz', 'ea', 'al', 'dus', 'mu', 'sol')}
b0 = B_(k=(0, 25), eg=12, e1=(38, 27.6), e2=(-10, 20), on=(9, 0), ar=(-9, 0), sil=80); H = {}
H['bekle'] = [b0 | dict(k=(0, 25 - d * .7), eg=12 + d * 1.4, e1=(38, 27.6 - d * .3), e2=(-10, 20 - d), bas=d * 2, fn=(8, 0, -8, 0)[i], faz=i * 1.7) for i, d in enumerate((0, .8, 1.6, .8))]
H['yuru'] = [b0 | adim(f, hiz=8, kal=4, boy=23.6, sek=1.8) | dict(eg=16 + don(2 * f, 1.4), e1=(37 + don(f, 2, 1.6), 28 + don(f, 1.4)), e2=(-9 + don(f, 5, -1.6), 20), sil=78 + don(f, 5, .6), fn=don(f, 12, 1), faz=f * 1.0472, ea=14) for f in range(6)]
H |= agir_(b0, 1.32, vyukari=dict(e1=(30, 36), sil=100, ea=-20, al=1.2, fn=-14), vorta=dict(e1=(35, 27), sil=86, ea=24, fn=16), vasagi=dict(e1=(36, 23), sil=74, ea=-10, fn=8, al=.8),
           havada=[dict(sil=120, ea=-30), dict(sil=150, ea=-60)], sersem=[dict(k=(-7, 14.4), eg=46, e1=(25, 6), e2=(11, 5), dus=(33, 3, 0, .3), bas=4, al=.55), dict(k=(-6.4, 13.6), eg=50, e1=(25, 6), e2=(11, 5), dus=(33, 3, 0, .3), bas=12, al=.45, faz=2)],
           acik=[dict(e1=(-8, 48), sil=136, ea=-24, al=1.2), dict(e1=(-16, 32), sil=170, ea=-8)], yerde=dict(e1=(-20, 5), sil=178, ea=0, dus=(-38, 3, 176, .3)),
           olum=[dict(e1=(20, 48), sil=70, al=1.5, ea=-26), dict(e1=(20, 16), e2=(-10, 10), dus=(40, 22, 62, 1), eg=20, bas=30, al=.7), dict(dus=(30, 5, 12, .5), al=.5), dict(dus=(30, 3, 0, .3))], cokus=[{}, dict(k=(-5, 11), eg=58, e1=(27, 4), dus=(33, 3, 0, .3), al=.4), dict(dus=(33, 3, 0, .3), al=.35), dict(dus=(33, 3, 0, .3))])
H['kukre'] = [b0 | dict(k=(-1, 20), eg=34, e1=(33, 24), sil=92, e2=(4, 14), bas=26, al=.45, on=(11, 0), ar=(-11, 0)), b0 | dict(k=(-1, 27), eg=-12, e1=(35, 56), sil=58, e2=(-37, 54), bas=-24, al=1.8, on=(12, 0), ar=(-12, 0), faz=1, fn=-14), b0 | dict(k=(-2, 27.4), eg=-16, e1=(36, 58), sil=54, e2=(-39, 57), bas=-28, al=2.1, on=(12, 0), ar=(-12, 0), faz=3, fn=-20)]
h = b0 | dict(k=(-7, 22), eg=-2, e1=(-16, 30), sil=194, iki=-15, on=(7, 0), ar=(-15, 0), ay=(6, 0), bas=2, fn=-10, ea=-16); v = b0 | dict(k=(10, 20), eg=32, e1=(36.5, 28), sil=-2, iki=-16, on=(21, 0), ar=(-12, 0), ay=(0, -22), bas=-10, fn=24, ea=44)
H['savur'] = vur(b0, h, v, v | dict(k=(9, 22), eg=20, e1=(33, 41), sil=48, bas=2, fn=-6, ea=-14), dict(k=(-8.4, 21), e1=(-19, 31), sil=201, fn=-14, ea=-6))
h = b0 | dict(k=(-4, 27), eg=-14, e1=(2, 68), sil=104, iki=-15, on=(9, 1), ar=(-12, 0), ay=(14, 0), bas=0, fn=-14, ea=-10); v = b0 | dict(k=(9, 19), eg=36, e1=(29, 31), sil=-39, iki=-16, on=(21, 0), ar=(-12, 0), ay=(0, -24), bas=-8, fn=22, ea=70, al=1.3)
H['cak'] = vur(b0, h, v, v | dict(k=(9, 17.6), eg=40, e1=(28, 28.6), sil=-40, bas=0, fn=-8, ea=10, al=1), dict(k=(-5, 27.6), eg=-18, e1=(-1, 69), sil=112, fn=-20))
h = b0 | dict(k=(-6, 25), eg=-12, e1=(-13, 56), sil=148, iki=-15, on=(9, 0), ar=(-13, 0), ay=(12, 0), bas=2, fn=-12, ea=-14); v = b0 | dict(k=(11, 20), eg=34, e1=(35, 35), sil=-14, iki=-16, on=(22, 0), ar=(-12, 0), ay=(0, -22), bas=-10, fn=24, ea=50)
H['uclu'] = vur(b0, h, v, v | dict(k=(10, 18.6), eg=42, e1=(29, 21), sil=-32, bas=-2, fn=-4, ea=10), dict(k=(-7.4, 24.4), eg=-16, e1=(-17, 55), sil=156, fn=-18))
y = b0 | dict(sol=1, e2=(27, 29), sil=76); h = y | dict(k=(-4, 25), eg=-8, e1=(-34, 53), mu=98, bas=-6, on=(10, 0), ar=(-11, 0), ay=(8, 0), fn=-10, ea=-20); v = y | dict(k=(8, 21), eg=30, e2=(37, 27), sil=70, e1=(47, 44), on=(19, 0), ar=(-11, 0), ay=(0, -20), bas=-14, fn=22, ea=46)
H['firlat'] = [y | dict(k=(-1, 24), eg=6, e1=(-17, 61), bas=-4, fn=6), h, h | dict(k=(-5.4, 24.4), eg=-12, e1=(-36, 49), mu=106, fn=-16, al=1.15, faz=2), v, v | dict(k=(7, 21), eg=34, e1=(39, 20), fn=0, ea=10, bas=-4), ara(v, b0, .55)]
h = b0 | dict(k=(-9, 19), eg=16, e1=(17, 30), sil=104, iki=13, on=(7, 0), ar=(-17, 0), ay=(0, -26), bas=-8, fn=-8, ea=-10); v = b0 | dict(k=(5, 19), eg=42, e1=(41, 28), sil=112, iki=14, on=(20, 0), ar=(-19, 1), ay=(0, -34), bas=-20, fn=30, ea=66, al=1.2)
H['atil'] = vur(b0, h, v, v | dict(k=(6, 21), eg=28, e1=(42, 37), sil=92, bas=-6, fn=-4, ea=10), dict(k=(-11, 18), eg=20, e1=(15, 28.6), fn=-12))
TUR['bekci'] = (bekci, H, ('havada',))
# --- Ölmeyen Kont: başından yüksek kan astarlı yaka, yere inen yarasa kanadı pelerin, solgun uzun yüz, tek dikey yarık göz, ince eğri kılıç
def kont_kilic(T, S, z):   # ince eğri kılıç, altın parmaklık
    T.kapsul(S(-5), S(3), 1.2, 1.2, 'siyah', z); T.elips(S(-6), 1.7, 1.7, 'altin', z + .4); b = [(4, 1.5), (12, 2.4), (22, 2.3), (31, .9), (39, -1.8), (45, -5.4), (38, -3.6), (30, -1.1), (21, .3), (12, .5), (4, -.5)]
    T.cokgen([S(*x) for x in b], 'celik', 2, z + 1); g = T.grup - 1; cizik(T, *[S(x, y - .3) for x, y in b[:6]], d=1, g=g); cizik(T, S(5, 0), S(20, .6), S(30, -.8), d=-1, g=g)
    T.kapsul(S(4, -4.6), S(4, 4.6), 1.1, 1.1, 'altin', z + 2); T.kapsul(S(4, 4.6), S(-3, 4.4), .9, .8, 'altin', z + 2); T.elips(S(4, -4.8), 1.3, 1.3, 'altin', z + 2.2)
def kont(p):
    T = Genis(330, 200, 140, 34); k, e, f, sn = p['k'], p['eg'], p['fn'] * .1, p['sn']; G = yerel(k, -e); C, K, N = 'yarasa', 'kan', 'siyah'; yy = lambda m, s, n: [m + s * (i / (n - 1) - .5) for i in range(n)]
    o1, o2 = G(3.4, 16), G(-3, 16.6); S = silah_(p)
    if p['yg']:   # boş pelerin yere serilir, yakası yana devrilir, kılıç toprağa saplı kalır
        yigin_(T, -27, 19, 11, K, 0, 4); yigin_(T, -31, 13, 9, C, 6, 7, .1); Y = yerel((-10, 5), 58); plaka(T, [Y(*x) for x in ((-3, 0), (-8, 8), (-11, 17), (-8, 22), (0, 18), (6, 10), (5, 0))], K, 8, 1.6, 1, .04); plaka(T, [Y(*x) for x in ((-5, -2), (-10, 5), (-13, 16), (-11, 22), (-7, 14), (-2, 6), (5, 2))], C, 9, 1.6, 1, .1)
        kont_kilic(T, S, 12); return T
    bacaklar(T, p, 13.6, 3.1, N, None, N, 2., -1, 5.6, 2.3, z=(3, -6), ku=3, alt=C)
    # uzak kanat: kan kırmızısı astar
    P = kanat(T, G(-3, 17), G(5, 16), yy(p['fa'], p['fs'], 5), 47 * p['pl'], K, -16, (0, 1, 0, 1), f + 2, p['pk'] * .5, 3)
    cizgi(T, *P[-1], m=C, t=2, z=-15); cizgi(T, *P[0], m=C, t=1, z=-15)
    d2, h2 = uzuv(T, o2, p['e2'], 12.4, 12.4, (3.2, 2.7, 2.6), C, -8, -5); a = aci(d2, h2); T.kapsul(top(h2, yon(a, -3)), top(h2, yon(a, -1)), 3., 3.6, K, -4); pence(T, h2, a, p['p2'], 'solgun', -1)
    # gövde: dar redingot, kan yelek
    T.kapsul(G(0, 0), G(-.4, 8), 4.2, 4.4, N, 0); T.kapsul(G(-.4, 8), G(-.6, 14.6), 4.8, 6.2, N, .4); T.cokgen([G(1, 18), G(6, 14), G(4.6, 5), G(3.4, -1), G(1.6, -1), G(.6, 8)], K, 1, 8); g = T.grup - 1; leke(T, [G(3.6, 17), G(6.6, 14), G(5, 5), G(4, -1), G(3, 6)], 1, g); [T.nokta(*G(2.8 - i * .3, 12 - i * 3.4), 'altin', 3, 12) for i in range(4)]
    T.cokgen([G(2, 18), G(6.6, 18.4), G(7, 12), G(5, 13.6), G(4.4, 10), G(2.8, 14)], 'solgun', 2, 9)
    # yakın kanat: dışı gece moru, ön kenarı astar
    if p['sar']: P = kanat(T, G(-4, 18), G(6, 17), yy(-91, 26, 5), 46, C, 34, (1, 0, 2, 1), f, 0, 2, kemik_=2)
    else: P = kanat(T, G(-6.6, 16), G(1, 17.6), yy(p['pa'], p['ps'], 5), 47 * p['pl'], C, 9.6, (1, 0, 2, 1), f, p['pk'], 3, kemik_=2)
    cizgi(T, *P[-1], m=K, t=2, z=35 if p['sar'] else 10.4, kal=2)
    # yaka: iki taçyaprağı
    q = p['bas']; Y = yerel(G(0, 16), -e - q * .4); plaka(T, [Y(*x) for x in ((-3, 0), (-8, 8), (-11, 17), (-11.6, 26), (-5, 22.6), (2, 19.4), (8, 13), (8.4, 4), (5, 0))], K, 11, 1.6, 1, .04)
    plaka(T, [Y(*x) for x in ((-6, -2), (-10, 5), (-13, 14), (-14.6, 25), (-9.6, 19), (-6, 12), (-1.6, 6.4), (4, 3), (6.6, -.6), (2, -2.6))], C, 24, 1.8, 1, .1); cizgi(T, Y(-14, 24), Y(-9.4, 18.4), Y(-5.8, 11.6), Y(-1.4, 6), Y(4, 2.8), m=K, t=3, z=24.6)
    T.elips(Y(5, .6), 1.9, 1.9, 'altin', 26); T.nokta(*Y(5, 1.2), K, 3, 40)
    # baş: solgun uzun yüz, arkaya taranmış saç
    R = yerel(G(2.6, 27.4), -e * .4 - q); T.kapsul(G(1, 16), R(0, -5), 2.6, 2.6, 'solgun', 12)
    plaka(T, [R(*x) for x in ((-4.6, 5), (1, 7), (6, 5.6), (7., 1.6), (9.2, -1.6), (7, -2.8), (6.8, -5), (4.4, -9.4), (.8, -8), (-2.2, -4), (-4.4, 0))], 'solgun', 17, 1.7, 2, .08); g = T.grup - 1; leke(T, [R(-5, 3), R(-1.2, 2), R(0, -3.4), R(2, -10), R(-4, -6)], -1, g); cizik(T, R(3.4, -5), R(6.6, -4.6), d=-2, g=g); T.nokta(*R(4.6, -5.6), 'kemik', 3, 40)
    T.cokgen([R(-5.4, -4), R(-6.4, 2), R(-5, 7), R(-.6, 9.8), R(4.4, 9), R(6.8, 5.8), R(4, 6.4), R(2.2, 4), R(.2, 6), R(-2.2, 2.6), R(-3.2, -2)], N, 1, 18); g = T.grup - 1; cizik(T, R(-5, 4), R(-1, 7.4), R(4, 7), d=1, g=g); cizik(T, R(-4.6, 1), R(-2, 4.6), d=1, g=g)
    T.elips(R(4.4, .6), 1.8, 3.2, 'gece', 20, -e * .4 - q - 6)
    if sn < 3: isik(T, R(4.5, 2.8 - sn), R(4.3, -1.6 + sn * .6), m=K, t=3 - sn, z=50); T.nokta(*R(4.5, .8), 'kemik' if sn == 0 else K, 3 - sn, 51)
    if not p['dus']: kont_kilic(T, S, 22)
    # ön kol
    d1, h = uzuv(T, o1, p['e1'], 12.4, 12.4, (3.6, 2.9, 2.6), C, 28 if p['sar'] else 16, 24); a = aci(d1, h); T.kapsul(top(h, yon(a, -4)), top(h, yon(a, -1.8)), 3.1, 3.9, K, 25)
    if p['ac_']: pence(T, h, a, p['ac_'], 'solgun', 29)
    else: yumruk(T, h, p['sil'], 2.7, 'solgun', 28)
    T.elips(top(o1, (-.6, .8)), 4.4, 3.6, C, 18, -20 - e); cozul(T, p['coz'])
    if p['dus']: kont_kilic(T, S, 32)
    return T
def pence(T, h, a, ac, m, z):   # uzun parmaklı el; ac: parmakların açıklığı (derece)
    T.elips(h, 2.4, 2.1, m, z, a)
    for i, j in enumerate((-1.2, -.4, .4, 1.1)): b = top(h, yon(a + j * ac, 2)); c = top(b, yon(a + j * ac, 3.4)); T.kapsul(b, c, .9, .8, m, z + .4); T.kapsul(c, top(c, yon(a + j * ac * .5 - 14, 3)), .75, .35, m, z + .5)
K_ = lambda **q: I_(**q) | dict(pa=-98, ps=26, fa=-86, fs=30, pl=1., pk=0, sar=0, p2=16, ac_=0, dus=None, coz=0, yg=0) | {a: v for a, v in q.items() if a in ('pa', 'ps', 'fa', 'fs', 'pl', 'pk', 'sar', 'p2', 'ac_', 'dus', 'coz', 'yg')}
k0 = K_(k=(0, 28.6), eg=-2, e1=(17, 31), e2=(9, 34), on=(7, 0), ar=(-6, 0), sil=-56); H = {}
H['bekle'] = [k0 | dict(k=(0, 28.6 - d * .6), eg=-2 + d * .6, e1=(17 + d * .4, 31 - d * .4), sil=-56 - 2 * d, bas=d * 1.4, fn=(6, 0, -6, 0)[i], pa=-98 - 2 * d, ps=26 + 2 * d) for i, d in enumerate((0, .8, 1.5, .8))]
H['yuru'] = [k0 | adim(f, hiz=9, kal=3.4, boy=28, sek=1.2) | dict(eg=4 + don(2 * f, .8), e1=(18 + don(f, 1.6, 1), 31 + don(2 * f, .6)), e2=(8, 33), sil=-50 + don(f, 4), fn=don(f, 10), pa=-112 + don(2 * f, 3), ps=30, fa=-92) for f in range(6)]
H |= agir_(k0, 1.5, vyukari=dict(e1=(15, 42), sil=36, e2=(-14, 44), pa=-74, ps=34, fn=12), vorta=dict(e1=(16, 29), sil=-34, e2=(10, 27), pa=-72, ps=40, fa=-70, fn=-12), vasagi=dict(e1=(20, 17), sil=-16, pa=-132, ps=36),
           havada=[dict(e1=(6, 54), sil=80, pa=-30, ps=60, fa=-50), dict(e1=(-10, 46), sil=120, pa=10, ps=60, fa=-20)], sersem=[dict(k=(-3, 16.4), eg=30, e1=(16, 6), e2=(6, 5), dus=(26, 2.6, 0, .4), pa=-140, ps=54, fa=-110, bas=16), dict(k=(-2.6, 15.6), eg=35, e1=(16.4, 6), e2=(6, 5), dus=(26, 2.6, 0, .4), pa=-142, ps=56, fa=-110, bas=26)],
           acik=[dict(e1=(-8, 54), sil=128, e2=(-20, 40), pa=-66, ps=50, fn=14), dict(e1=(-17, 38), sil=172, e2=(-16, 24), pa=-84, ps=36)], yerde=dict(e1=(-22, 5), dus=(-34, 2.6, 184, .4), e2=(-20, 4), pa=-172, ps=60, fa=-170, fs=40),
           olum=[dict(e1=(6, 54), e2=(-18, 44), dus=(26, 56, 40, 1), pa=-70, ps=70, fa=-40, fs=50), dict(e1=(14, 22), e2=(-10, 24), dus=(33, 34, -60, 1), coz=.16, pa=-120, ps=50, eg=8, bas=-20), dict(k=(-2, 11), eg=20, e1=(13, 6), dus=(36, 42, -84, 1), coz=.42, pa=-140, ps=60), dict(yg=1, dus=(36, 41, -84, 1))],
           cokus=[{}, dict(dus=(28, 2.6, 0, .4), pa=-146, ps=60, coz=.12), dict(dus=(28, 2.6, 0, .4), pa=-156, ps=60, coz=.36), dict(yg=1, dus=(28, 2.6, 0, .4))])
H['kukre'] = [k0 | dict(k=(0, 21), eg=16, sar=1, bas=20, e1=(6, 26), sil=-70, on=(9, 0), ar=(-9, 0)), k0 | dict(k=(0, 29), eg=-10, bas=-18, e1=(25, 52), sil=48, e2=(-24, 52), p2=30, pa=178, ps=88, fa=0, fs=84, pl=.98, on=(10, 0), ar=(-10, 0), fn=0), k0 | dict(k=(0, 29.6), eg=-14, bas=-24, e1=(26, 55), sil=52, e2=(-25, 55), p2=36, pa=172, ps=100, fa=6, fs=96, pl=1.06, on=(11, 0), ar=(-11, 0), fn=16)]
h = k0 | dict(k=(-5, 28), eg=-12, e1=(-13, 52), sil=146, e2=(20, 41), p2=20, bas=0, on=(8, 0), ar=(-11, 0), ay=(10, 0), pa=-82, ps=30, fa=-74); v = k0 | dict(k=(4, 25), eg=20, e1=(29, 35), sil=-4, e2=(-13, 36), on=(18, 0), ar=(-13, 0), ay=(0, -24), bas=-8, pa=-158, ps=46, pk=3, fa=-140, fs=34, fn=10)
H['uclu'] = vur(k0, h, v, v | dict(k=(5, 24), eg=26, e1=(24, 21), sil=-40, bas=0, pa=-136, ps=40, fa=-118), dict(k=(-6.6, 27.4), e1=(-15, 51), sil=153, eg=-15, pa=-76))
h = k0 | dict(k=(-10, 19), eg=2, e1=(-15, 33), sil=1, e2=(13, 37), p2=14, bas=2, on=(6, 0), ar=(-21, 0), ay=(0, -20), pa=-92, ps=24, fa=-84); v = k0 | dict(k=(-6, 19), eg=40, e1=(25, 30), sil=0, e2=(-24, 32), on=(17, 0), ar=(-31, 1), ay=(0, -52), bas=-28, pa=176, ps=40, pk=2, pl=1.08, fa=-174, fs=26, fn=8)
H['atilma'] = vur(k0, h, v, v | dict(k=(-5, 20), eg=33, e1=(22, 29), sil=-4, pa=-160, ps=44, fn=-10, bas=-18), dict(k=(-12, 18), e1=(-18, 33), sil=2, pa=-86, ps=22))
h = k0 | dict(k=(-5, 20), eg=16, e1=(-17, 21), sil=190, ag=-1, e2=(17, 25), p2=22, on=(9, 0), ar=(-13, 0), ay=(0, -30), bas=-8, pa=-62, ps=54, fa=-70, fn=-8); v = k0 | dict(k=(6, 22), eg=24, e1=(33, 32), sil=4, ag=-1, e2=(-12, 30), on=(21, 0), ar=(-13, 0), ay=(0, -26), bas=-10, pa=-178, ps=50, fa=-160, fs=30, fn=12)
H['geri'] = [k0 | dict(k=(-6, 27), eg=-18, e1=(12, 27), sil=-66, e2=(8, 38), on=(9, 1), ar=(-10, 0), ay=(24, 0), bas=8, pa=-66, ps=34, fa=-60, fn=8), h, h | dict(k=(-6.6, 19), e1=(-19, 21), sil=184, pa=-54, ps=64, fn=2), v, v | dict(k=(5, 24), eg=8, e1=(24, 47), sil=56, bas=0, pa=-150, ps=46, fa=-128), ara(v, k0, .5) | dict(ag=1, sil=-20)]
h = k0 | dict(k=(-2, 28.6), eg=-8, e1=(4, 67), sil=112, e2=(-24, 46), p2=30, bas=4, on=(8, 0), ar=(-9, 0), pa=170, ps=84, fa=8, fs=70, fn=4); v = k0 | dict(k=(5, 23), eg=24, e1=(27, 32), sil=-8, e2=(-14, 34), on=(19, 0), ar=(-13, 0), ay=(0, -24), bas=-8, pa=-166, ps=54, fa=-150, fs=34, fn=10)
H['kaybol'] = [k0 | dict(k=(0, 27), sar=1, coz=.5, bas=10, e1=(6, 30), sil=-84), h | dict(coz=.14, pl=.9), h | dict(k=(-3, 29), e1=(2, 68), sil=120, eg=-12, pl=1.04, fn=12), v, v | dict(k=(5, 22), eg=30, e1=(22, 19), sil=-42, bas=0, pa=-140, ps=44), ara(v, k0, .5)]
h = k0 | dict(k=(-3, 17), eg=30, e1=(-14, 30), sil=202, e2=(18, 7), p2=26, on=(9, 0), ar=(-12, 0), ay=(0, -50), bas=4, pa=-128, ps=40); v = k0 | dict(k=(0, 29.6), eg=-12, e1=(-15, 34), sil=214, e2=(17, 65), p2=38, on=(9, 0), ar=(-9, 0), bas=-20, pa=-168, ps=80, fa=-30, fs=60, fn=8)
H['mizrak'] = [ara(k0, h, .55), h, h | dict(k=(-3.6, 16), eg=34, e2=(17, 5), p2=14, bas=10, fn=8), v, v | dict(k=(0, 29), eg=-8, e2=(16, 63), p2=26, fn=-8, pa=-150, ps=66, fa=-50), ara(v, k0, .6)]
h = k0 | dict(k=(-3, 29.4), eg=-7, e1=(6, 68), sil=94, e2=(9, 40), p2=12, bas=2, on=(7, 0), ar=(-9, 0), pa=-94, ps=20, fa=-84, fs=20); v = k0 | dict(k=(5, 21), eg=32, e1=(29, 32), sil=-6, e2=(-16, 30), on=(21, 0), ar=(-16, 0), ay=(0, -34), bas=-14, pa=-172, ps=56, fa=-156, fs=30, fn=12)
H['sahte'] = vur(k0, h, v, v | dict(k=(6, 20), eg=38, e1=(25, 17), sil=-34, bas=-4, pa=-146, ps=46), dict(k=(-4.6, 30), eg=-11, e1=(3, 69), sil=104, pa=-84, ps=26, fa=-76, on=(7, 0), ay=(0, 0)))
TUR['kont'] = (kont, H, ('havada',))
# ============ OCAK ============
# --- Örs Abi: dev demirci; ocak kapağından maske (ızgara arkasında kor), ensesinde soba borusu, çıplak göğsünde kor çatlakları, tek kolu zırhlı, örs başlı balyoz
def ocakmaske(T, R, z, kz=0, sn=0, yari=0):   # dökme demir ocak kapağı; yari: kırık yarısı
    M = 'ocak'; v = [(-7.4, -8), (-8, 3), (-5.4, 8), (0, 9.6), (5.4, 8.4), (8.6, 3), (8.2, -8.4), (0, -9.4)] if not yari else [(-7.4, -8), (-8, 3), (-5.4, 8), (0, 9.8), (2.4, 9.4), (.8, 5.6), (2.8, 2.6), (.8, -1), (2.6, -5), (1, -9.4)]
    plaka(T, [R(*q) for q in v], M, z, 2.2, 2, .1); g = T.grup - 1; x0, x1 = -4.2, .8 if yari else 5.8; T.cokgen([R(x0, -5.6), R(x0, 2.6), R(x0 + 1.6, 5), R(x1 - 1.8 + yari, 5), R(x1, 2.6), R(x1, -5.8)], 'gece', 0, z + 1)
    if sn < 3:
        isikc(T, [R(x0, -5.4), R(x0, 1.4 - sn), R(x1 - .2, 1.4 - sn), R(x1 - .2, -5.6)], 'kor', ton_(min(2, kz) - sn), z + 1.4); isikc(T, [R(x0, -5.4), R(x0, -2.4), R((x0 + x1) / 2, -1.2), R(x1 - .2, -2.8), R(x1 - .2, -5.6)], 'kor', ton_(1 + min(2, kz) - sn), z + 1.6)
        if kz > 1: isikc(T, [R(x0 + 1, -5.4), R(x0 + 2, -3.6), R(x1 - 1.6, -4), R(x1 - 1, -5.6)], 'kor', 3, z + 1.8)
    for x in ((-1.6,) if yari else (-2, .8, 3.6)): isik(T, R(x, 5), R(x, -6), m=M, t=1, z=z + 2.4)
    isik(T, R(x0, -.4), R(x1, -.6), m=M, t=1, z=z + 2.4); isik(T, R(x0, .4), R(x1, .2), m=M, t=2, z=z + 2.5)
    for x, y in (((-6, 5.4), (-6.2, -6.4)) + (() if yari else ((6.8, -6.6), (6.6, 4.8)))): T.nokta(*R(x, y), 'celik', 2, z + 3)
    return g
def orsabi(p):
    T = Genis(340, 200, 130, 34); k, e, f, sn, kz = p['k'], p['eg'], p['fn'] * .1, p['sn'], p['kz']; G = yerel(k, -e); C, M, L = 'kavruk', 'ocak', 'deri'; S = silah_(p); o1, o2 = G(0, 20.6), G(-7, 23.6)
    n = bacaklar(T, p, 12.4, 6.6, L, None, M, 5.4, -1, 8.4, 4.8, z=(1, -14), ku=4.6)
    for (a, b, c), z in zip(n, (8, -8)): T.kapsul(lerp(b, c, .1), lerp(b, c, .8), 5.6, 4.8, M, z); T.elips(b, 4.6, 4.6, M, z + 1.4, kay=.1); T.nokta(*top(b, (1, .6)), 'celik', 3, z + 12)
    h2 = S(p['iki']) if p['iki'] else p['e2']; tu = p['iki']; d2, h2 = uzuv(T, o2, h2, 17, 17, (7.4, 5.8, 5), C, -14, 14 if tu else -8); T.kapsul(lerp(d2, h2, .45), lerp(d2, h2, .86), 5.8, 5.4, L, 14.6 if tu else -7); sargi(T, lerp(d2, h2, .45), lerp(d2, h2, .86), 5.8, 3); yumruk(T, h2, p['sil'] if tu else aci(d2, h2) + 90, 5, C, 30 if tu else -3)
    # gövde: ters üçgen; göğüste kaynak izleri ve kor çatlakları
    T.kapsul(G(0, 0), G(0, 9), 10.6, 11.4, C, -3); T.elips(G(-2, 19.6), 18, 12, C, 0, -e); T.elips(G(6.6, 16), 9.4, 7, C, 5, -e - 12); g = T.grup - 3; T.elips(G(-6, 25), 11, 6.6, C, 1, -e + 14)
    cizik(T, G(-3, 13), G(3, 10.6), G(10, 11), G(14, 13.4), d=-1, g=g); cizik(T, G(6, 20), G(5, 13), G(6.6, 4), d=-1, g=g); [cizik(T, G(2, y), G(10, y - 1), d=-1, g=g) for y in (7, 3.6)]
    for l in ([(-3, 23), (0, 19), (-2, 15.6), (2, 12)], [(12, 20), (9.4, 17), (11, 14), (8.6, 10)], [(1, 6), (4, 4.4), (3, 1)], [(-10, 20), (-8, 16), (-10.4, 12)]):   # çatlaklar
        for i in (0, 1): isik(T, *[G(x + i * .9, y) for x, y in l], m='kor' if sn < 3 else M, t=ton_(i + kz - sn) if sn < 3 else 0, z=16)
    for x, y in ((6, 22), (-5, 10.4), (9, 7)): cizik(T, G(x - 2, y + 1), G(x + 2, y - 1), d=1, g=g); cizik(T, G(x - 1.4, y - 1), G(x + .4, y + 1.6), d=1, g=g)   # kaynak dikişi
    # önlük ve zincir kemer
    kumas(T, etek(G, 2.6, 4, 24, e, 4, f), [20, 21, 21, 20, 18], L, 12, (0, 1, 2, 1, 2, 1), ((.1, 3), (.32, 5), (.55, 2), (.8, 5))); g = T.grup - 2; [T.nokta(*G(x, y), 'kor', 0, 40) for x, y in ((4, -6), (8, -11), (-1, -13))]; cizik(T, G(-4, -4), G(1, -6), g=g)
    zincir(T, [G(-10.4, 4.6), G(0, 1.6), G(12, 3.4)], 'celik', 15, 2.1, 3.8); T.elips(G(6, 1.6), 3.6, 3.6, M, 18, kay=.14); T.nokta(*G(6, 2), 'kor', 1 if sn < 2 else 0, 40, 2, 2)
    # örs balyoz
    T.kapsul(S(-24), S(31), 2.3, 2.1, 'ahsap', 24); [cizik(T, S(x, -2), S(x + 2.6, 2)) for x in (-18, -9, 9, 17, 25)]; T.kapsul(S(-26), S(-22), 2.9, 2.7, M, 24.4)
    v = [(27.6, -7.4), (31, -7.4), (34, -4.2), (36.6, -4.6), (38, -11.6), (46.4, -11.6), (46.4, 8), (45.4, 15), (42.6, 21.6), (40.4, 14), (37.6, 7), (34, 4.4), (31, 7.4), (27.6, 7.4)]
    plaka(T, [S(*q) for q in v], 'demir', 26, 2.8, 2, .12); g = T.grup - 1; leke(T, [S(43.4, -12), S(48, -12), S(48, 9), S(43, 22), S(43.4, 8)], 1, g); leke(T, [S(26, -8), S(34, -5), S(34, 5), S(26, 8)], -1, g); cizik(T, S(43.4, -10), S(43.4, 9), S(41.6, 17), d=-2, g=g); cizik(T, S(33, -4), S(38, -1), S(36.6, 3), d=-1, g=g); T.kapsul(S(27.4, -4), S(27.4, 4), 1.8, 1.8, 'celik', 27)
    if kz and sn < 2: isik(T, S(47.2, -10), S(47.2, 6), m='kor', t=min(3, kz), z=60); isik(T, S(40, -8), S(41.4, -3), S(39.8, 1), S(41.2, 6), m='kor', t=min(2, kz), z=60)
    # zırhlı ön kol: kat kat omuzluk, perçinli plakalar
    d1, h = uzuv(T, o1, p['e1'], 17, 17, (7.6, 6, 5.2), C, 21, 28); a, b = aci(o1, d1), aci(d1, h); U = yerel(d1, b); plaka(T, [U(*q) for q in ((-1, -6.4), (0, 6.4), (6, 6.8), (13, 5.6), (13, -5), (6, -6.2))], M, 36, 2.2, 1, .12); g = T.grup - 1; [cizik(T, U(x, -6), U(x, 6), g=g) for x in (4, 8.6)]; [T.nokta(*U(x, 2.6), 'celik', 3, 40) for x in (2, 6.4, 11)]; T.elips(d1, 5.6, 5.4, M, 34, kay=.1)
    yumruk(T, h, p['sil'] if not p['dus'] else b + 90, 5.4, M, 37, .1); P_ = yerel(o1, (a + 90) * .45 - e * .4)
    for i, q in enumerate((((-7.4, -7), (-8, -2), (7, -2), (7.6, -7), (4, -9.6), (-3, -9.6)), ((-9, -3), (-9, 2), (8, 2), (8.8, -3), (0, -5.4)), ((-9.6, 1.4), (-8.4, 6.4), (-3.4, 10.4), (3, 10.4), (7.8, 6.8), (9, 1.4), (0, -.8)))): plaka(T, [P_(*x) for x in q], M, 38 + i, 2.4, 2 - (i == 0), .14); g = T.grup - 1; leke(T, [P_(-11, 12), P_(-4, 12), P_(-5, -10), P_(-11, -10)], -1, g); T.nokta(*P_(5, q[0][1] + 3 - i * .6), 'celik', 3, 46)
    cizik(T, P_(-3, 9), P_(-1, 5.6), P_(-2.4, 3), d=-2)
    # baş
    R = yerel(G(14.6, 32), -e * .35 - p['bas']); T.kapsul(G(4, 24), R(-2, -4), 7.4, 6.6, C, 4); b = [R(-6, 2), R(-10.4, 6), R(-11.6, 15)]; T.kapsul(b[0], b[1], 2.8, 2.8, M, 13); T.kapsul(b[1], b[2], 2.8, 2.8, M, 13.4); T.kapsul(R(-14.4, 15.6), R(-8.8, 16), 1.6, 1.6, M, 14, kay=.2)
    if sn < 3 and p['al']: alev(T, R(-11.6, 16.6), 100 - e * .5 + p['fn'], 9 * p['al'], 2.6, p['faz'], 13, t0=0)
    T.elips(R(-1.6, 0), 8, 9, L, 14); ocakmaske(T, R, 25, kz, sn)
    return T
O_ = lambda **q: I_(**q) | dict(kz=1, al=.6, faz=0, dus=None) | {a: v for a, v in q.items() if a in ('kz', 'al', 'faz', 'dus')}
o0 = O_(k=(0, 27), eg=10, e1=(27, 25), e2=(-13, 20), on=(9, 0), ar=(-9, 0), sil=64, iki=0); H = {}
H['bekle'] = [o0 | dict(k=(0, 27 - d * .7), eg=10 + d * 1.3, e1=(27, 25 - d * .3), e2=(-13, 20 - d), bas=d * 2, fn=(7, 0, -7, 0)[i], faz=i * 1.6, kz=(1, 1, 2, 1)[i], al=(.5, .7, 1, .7)[i]) for i, d in enumerate((0, .8, 1.6, .8))]
H['yuru'] = [o0 | adim(f, hiz=9, kal=4.4, boy=25.4, sek=2.) | dict(eg=15 + don(2 * f, 1.6), e1=(27 + don(f, 2, 1.6), 26 + don(2 * f, 1)), e2=(-10 + don(f, 7, -1.6), 20), sil=60 + don(f, 5, .6), fn=don(f, 12, 1), faz=f, al=.7, kz=1 + (f % 3 == 1)) for f in range(6)]
H |= agir_(o0, 1.42, vyukari=dict(e1=(24, 38), sil=78, al=1.2), vorta=dict(e1=(26, 24), sil=70, e2=(9, 26)), vasagi=dict(e1=(28, 15), sil=38, al=.4), havada=[dict(e1=(-2, 52), sil=112), dict(e1=(-16, 40), sil=140)],
           sersem=[dict(k=(-6, 15), eg=38, e1=(24, 7), e2=(8, 5), dus=(25, 5, 4, .55), bas=6, kz=0, al=.3), dict(k=(-5.4, 14.4), eg=42, e1=(24.4, 7), e2=(8, 5), dus=(25, 5, 4, .55), bas=14, kz=0, al=.2)],
           acik=[dict(e1=(-6, 50), sil=130, e2=(-24, 32), al=1.1, kz=2), dict(e1=(-16, 34), sil=168)], yerde=dict(k=(9, 9), e1=(-18, 6), dus=(-30, 6, 176, .55), al=0, kz=0),
           olum=[dict(e1=(16, 50), e2=(-24, 40), sil=76, al=1.8, kz=3), dict(e1=(20, 18), e2=(-12, 12), dus=(38, 24, 48, 1), eg=16, bas=30, kz=1, al=.5), dict(dus=(24, 6, 6, .55), al=0, kz=0), dict(k=(9, 8), dus=(24, 5, 4, .55), al=0, kz=0)],
           cokus=[{}, dict(k=(-4, 12), eg=52, e1=(27, 5), dus=(25, 5, 4, .55), al=0, kz=0), dict(k=(-5, 9), dus=(25, 5, 4, .55), al=0, kz=0), dict(k=(-6, 7.6), dus=(25, 5, 4, .55), al=0, kz=0)])
H['kukre'] = [o0 | dict(k=(-1, 21), eg=32, e1=(24, 20), sil=80, e2=(6, 16), bas=24, al=.3, kz=0, on=(12, 0), ar=(-12, 0)), o0 | dict(k=(-1, 28), eg=-10, e1=(33, 54), sil=56, e2=(-36, 50), bas=-20, al=2.2, kz=3, on=(13, 0), ar=(-13, 0), faz=1), o0 | dict(k=(-2, 28.6), eg=-14, e1=(34, 57), sil=52, e2=(-38, 53), bas=-26, al=2.8, kz=3, on=(13, 0), ar=(-13, 0), faz=3, fn=10)]
h = o0 | dict(k=(-6, 28), eg=-14, e1=(-1, 72), sil=122, iki=-13, on=(10, 1), ar=(-13, 0), ay=(14, 0), bas=0, fn=-14, al=1.2, kz=2); v = o0 | dict(k=(8, 20), eg=38, e1=(31, 33), sil=-34, iki=-14, on=(22, 0), ar=(-13, 0), ay=(0, -24), bas=-10, fn=20, al=.7, kz=3)
H['indir'] = vur(o0, h, v, v | dict(k=(8, 18.6), eg=42, e1=(30, 30.6), bas=-2, fn=-8, kz=2), dict(k=(-7.6, 28.4), eg=-18, e1=(-4, 72), sil=130, fn=-20, al=1.6, kz=3))
h = o0 | dict(k=(-8, 24), eg=0, e1=(-19, 31), sil=192, iki=-13, on=(8, 0), ar=(-16, 0), ay=(6, 0), bas=0, fn=-12, kz=2, al=1); v = o0 | dict(k=(9, 22), eg=32, e1=(33.6, 32), sil=-1, iki=-14, on=(21, 0), ar=(-13, 0), ay=(0, -22), bas=-10, fn=22, kz=3, al=.8)
H['savur'] = vur(o0, h, v, v | dict(k=(9, 20.6), eg=38, e1=(28, 21), sil=-32, bas=0, fn=-6, kz=2), dict(k=(-9.6, 23), eg=-3, e1=(-22, 32), sil=199, fn=-18, kz=3))
hv = dict(on=(10, 10), ar=(-8, 6), ay=(-14, -40)); h = o0 | dict(k=(-1, 27), eg=-16, e1=(2, 71), sil=126, iki=-13, bas=4, fn=-14, al=1.6, kz=2, **hv); v = o0 | dict(k=(-5, 18), eg=36, e1=(29, 46), sil=-83, iki=-12, on=(13, 0), ar=(-18, 0), ay=(0, -30), bas=-14, fn=16, al=1, kz=3)
H['atla'] = [o0 | dict(k=(-3, 17), eg=34, e1=(-11, 17), sil=190, iki=0, e2=(16, 12), on=(9, 0), ar=(-12, 0), ay=(0, -20), bas=-14, kz=1, al=.4), h, h | dict(k=(0, 26), eg=8, e1=(9, 68), sil=108, fn=8, on=(12, 6), ar=(-9, 9), bas=-6, kz=3, al=2), v, v | dict(k=(-5, 16.4), eg=40, e1=(29, 45), bas=-4, fn=-10, kz=2), ara(v, o0, .5)]
TUR['orsabi'] = (orsabi, H, ('havada', ('atla', 1), ('atla', 2)))
# --- Örs Kardeş: abisinin sıska eşi; aynı maskenin kırık yarısı, sırtında açılıp kapanan körük, akkor kancalı uzun zincir ve maşa
def orskardes(p):
    T = Genis(430, 170, 130, 32); k, e, f, sn, kz = p['k'], p['eg'], p['fn'] * .1, p['sn'], p['kz']; G = yerel(k, -e); C, M, L = 'kulten', 'ocak', 'deri'; o1, o2 = G(2.6, 14.6), G(-2.4, 15.4)
    n = bacaklar(T, p, 11.6, 2.9, C, None, M, 2.4, -1, 5.8, 2.6, z=(3, -6), ku=3.2)
    for (a, b, c), z in zip(n, (6, -3)): T.elips(b, 2.8, 2.6, C, z); T.kapsul(lerp(b, c, .5), lerp(b, c, .95), 2.9, 2.7, M, z); sargi(T, lerp(b, c, .05), lerp(b, c, .5), 2.4, 2)
    # körük: tepedeki memeden açılan yelpaze
    q = G(-5, 23); ko = p['ko']; a0 = -96 - e * .6; a1 = a0 - 22 - 22 * ko; Q = lambda i, r: top(q, yon(a0 + (a1 - a0) * i, r)); m = 8
    for i in range(m): u = i / m; T.cokgen([q, Q(u, 25 if i % 2 else 20), Q(u + 1 / m, 20 if i % 2 else 25)], 'pas', (2, 0)[i % 2], -9 + i * .02, False)
    T.grup += 1; [T.cokgen([Q(i, -1), Q(i + .1 * w, 25), Q(i - .1 * w, 27), Q(i - .12 * w, 1)], 'ahsap', t, -8 + z) for i, w, t, z in ((0, 1.2, 2, 0), (1, 1.2, 2, .2))]; [T.kapsul(Q(i, 25), Q(i, 29.6), 1.2, 1.2, 'ahsap', -7.6) for i in (0, 1)]; T.kapsul(Q(-.06, 13), Q(1.06, 13), .8, .8, 'saman', -7)
    v = yon(90 - e * .5 + 8); b = top(q, (v[0] * 8, v[1] * 8)); T.kapsul(top(q, (v[0] * -2, v[1] * -2)), b, 2.6, 1.8, M, -7, kay=.15); T.kapsul(lerp(q, b, .86), b, 2.4, 2.4, 'altin', -6.6, kay=-.1)
    if sn < 3 and p['al']: alev(T, top(b, (0, .6)), 96 - e * .3 + p['fn'], 7 * p['al'], 2., p['faz'], -6, t0=0)
    d2, h2 = uzuv(T, o2, p['e2'], 12.6, 13, (2.9, 2.2, 1.9), C, -5, 6 if p['on_'] else -3); sargi(T, d2, h2, 2, 3); z2 = 8 if p['on_'] else -1
    if p['ma'] is not None:   # maşa: iki kollu, ağzında kor
        S = sap(h2, p['ma']); w = p['mw']; [T.kapsul(S(x0, y0 * w), S(x1, y1 * w), .9, .8, 'demir', z2 + 1, kay=.2) for x0, y0, x1, y1 in ((-8, 2.4, 6, -.4), (-8, -2.4, 6, .4), (6, .4, 13, 3), (6, -.4, 13, -3), (13, 3, 18, .8), (13, -3, 18, -.8))]; T.nokta(*S(6), 'celik', 3, z2 + 4)
        if sn < 2: kure(T, S(18.4), 2.5, 'kor', z2 + 5)
    T.elips(h2, 2.5, 2.3, C, z2 + 3)
    # gövde: sayılan kaburgalar, çapraz körük kayışı
    T.kapsul(G(0, 0), G(0, 7), 3.6, 4.2, C, 0); T.kapsul(G(0, 7), G(-.6, 13.6), 5., 6., C, .4); g = T.grup - 2; [cizik(T, G(-1, y + .8), G(5.6, y - .8), d=-1, g=g) for y in (5, 7.8, 10.6, 13)]
    isik(T, G(3.4, 14), G(2, 11), G(3.6, 9), G(2.4, 6), m='kor', t=ton_(kz - sn), z=12) if sn < 3 else None
    T.kapsul(G(-6, 12), G(5, 4), 1.3, 1.3, L, 7.4); T.kapsul(G(-4, 18), G(5.4, 13), 1.3, 1.3, L, 7.6); T.nokta(*G(2.6, 6), 'altin', 2, 14, 2, 2)
    kumas(T, etek(G, .4, 2, 12, e, 3, f), [8, 8.6, 8.4, 7], L, 7, (1, 2, 1, 0), ((.12, 4), (.42, 1.4), (.7, 5), (.94, 2))); T.kapsul(G(-4.4, 1.6), G(5, .8), 1.5, 1.5, 'saman', 9.4)
    # baş: yanık yüz + yarım ocak kapağı
    R = yerel(G(8.4, 22.4), -e * .3 - p['bas'], 1.); T.kapsul(G(1, 14), R(-1, -4), 2.6, 2.6, C, 4); seritler(T, R(-4, 7), R(-6.4, -1), (7, 10, 7), 210 - e * .4 + p['fn'], 'siyah', 9, 3.2, 9, 4, 7, f, ((0, 1), (1, 2)))
    T.elips(R(-.6, .4), 7., 7.8, C, 10); T.cokgen([R(2, 7), R(6.4, 5.6), R(7.4, 2), R(9, -1), R(7.2, -2), R(7.4, -6.4), R(4, -9.6), R(0, -8)], C, 2, 15); g = T.grup - 1; T.elips(R(5, 1.6), 1.7, 2.1, 'gece', 20); T.nokta(*R(5.4, 1.8), 'kor' if sn < 2 else 'gece', ton_(2 - sn), 40)
    T.cokgen([R(2.6, -3.4), R(7.8, -2.8), R(7.2, -6), R(3, -6.6)], 'gece', 0, 19); [T.nokta(*R(x, -4), 'kemik', 2, 40) for x in (3.6, 5.4, 7)]; [T.nokta(*R(x, -5.8), 'kemik', 1, 40) for x in (4.4, 6.2)]; ocakmaske(T, R, 22, kz, sn, 1)
    # zincir, kanca, ön kol
    d1, h = uzuv(T, o1, p['e1'], 12.6, 13, (3.2, 2.4, 2.1), C, 14, 24); T.kapsul(lerp(d1, h, .3), lerp(d1, h, .82), 3., 3., L, 25); sargi(T, lerp(d1, h, .3), lerp(d1, h, .82), 3, 3)
    z = [(x, max(1.5, y)) for x, y in sark(G(-3, 2), h, 9, p['z2'])]; zincir(T, z, 'celik', 20, 1.9, 3.4, -.1)
    if p['kp']:
        l = [(x, max(1.6, y)) for x, y in sark(h, p['kp'], 14, p['ks'])]
        if p['kd']: l = [(x, y + p['kd'] * math.sin(i * 1.3 + 1) * math.sin(math.pi * i / 14)) for i, (x, y) in enumerate(l)]
        zincir(T, l, 'celik', 22, 2.1, 3.6); a = aci(l[-2], l[-1]) if p['ka'] is None else p['ka']; S = sap(p['kp'], a, p['ag']); c = [S(*q) for q in ((-1, 0), (6, -1), (12, .6), (15, 5), (13.6, 10.6), (9, 13), (4.6, 11.8), (3, 8))]
        for i in range(7): T.kapsul(c[i], c[i + 1], (2.1, 2.2, 2.2, 2.1, 1.9, 1.4, 1.)[i], (2.2, 2.2, 2.1, 1.9, 1.4, 1., .4)[i], 'demir' if i < 1 or sn > 1 else 'kor', 26, kay=.1 if i < 1 else (.05, .2, .4, .5, .6, .7)[i - 1]); 
        T.elips(S(-1, 0), 2.6, 2.6, M, 27, kay=.2)
    T.elips(h, 2.8, 2.6, C, 30)
    return T
R_ = lambda **q: I_(**q) | dict(kz=1, al=.6, faz=0, ko=.5, ma=-60, mw=1., on_=0, kp=(24, 8), ks=0, kd=0, ka=None, z2=8) | {a: v for a, v in q.items() if a in ('kz', 'al', 'faz', 'ko', 'ma', 'mw', 'on_', 'kp', 'ks', 'kd', 'ka', 'z2')}
r0 = R_(k=(0, 23.6), eg=20, e1=(15, 25), e2=(22, 33), on=(8, 0), ar=(-7, 0), kp=(21, 17), ma=52, on_=1); H = {}
H['bekle'] = [r0 | dict(k=(0, 23.6 - d * .6), eg=20 + d * 1.6, e1=(15, 25 - d * .5), e2=(22, 33 - d), kp=(21 + (2, 0, -2, 0)[i], 17 - d * .4), bas=d * 3, fn=(8, 0, -8, 0)[i], faz=i * 1.6, ko=(.1, .5, 1, .6)[i], kz=(1, 1, 2, 1)[i], al=(1.1, .8, .4, .8)[i], ma=52 - 2 * d) for i, d in enumerate((0, .8, 1.5, .8))]
H['yuru'] = [r0 | adim(f, hiz=9, kal=4.6, boy=22.6, sek=1.4) | dict(eg=27 + don(2 * f, 1.4), e1=(14 + don(f, 2, 1.6), 24), e2=(22 + don(f, 1.6), 31 + don(2 * f, .8)), ma=48 + don(f, 5), kp=(18 + don(f, 5, 2), 17 + don(2 * f, 1)), fn=don(f, 14, 1), faz=f, ko=.5 + don(f, .5), al=.7 - don(f, .4)) for f in range(6)]
H |= agir_(r0, 1.24, vyukari=dict(e1=(14, 38), kp=(24, 48), ks=2, e2=(-13, 34), on_=0, ma=130, al=1.4, ko=1), vorta=dict(e1=(17, 24), kp=(28, 17), e2=(14, 24), ma=30, ko=0), vasagi=dict(e1=(18, 9), kp=(28, 6), ka=-20, ag=-1, e2=(8, 8), ma=-10, ko=.2, al=.3),
           havada=[dict(e1=(-4, 46), kp=(-20, 58), ks=-3, on_=0, ma=150, ko=1.2), dict(e1=(-16, 36), kp=(-36, 34), ks=3, on_=0, ma=190, ko=1.2)], sersem=[dict(k=(-4, 13), eg=40, e1=(18, 5), kp=(29, 3), ka=0, ag=-1, e2=(8, 4), on_=0, ma=2, bas=8, kz=0, al=.2, ko=-.5, z2=2), dict(k=(-3.4, 12.4), eg=45, e1=(18.4, 5), kp=(29, 3), ka=0, ag=-1, e2=(8, 4), on_=0, ma=2, bas=18, kz=0, al=.15, ko=-.6, z2=2)],
           acik=[dict(e1=(-6, 46), kp=(-22, 58), ks=2, e2=(-19, 30), on_=0, ma=140, ko=1.2, al=1.2), dict(e1=(-13, 32), kp=(-26, 16), ks=2, e2=(-15, 16), on_=0, ma=200, ko=.6)], yerde=dict(k=(5, 6), e1=(-20, 4), kp=(-32, 3), ka=180, ks=0, e2=(-14, 3), on_=0, ma=178, z2=1, ko=-.6, al=0, kz=0),
           olum=[dict(e1=(10, 48), kp=(26, 58), ks=2, e2=(-18, 40), on_=0, ma=120, kz=3, al=2, ko=1.4), dict(e1=(12, 12), kp=(26, 4), ka=-10, ag=-1, e2=(-10, 10), on_=0, ma=210, al=.6, ko=0), dict(ko=-.6, al=0, kz=0), dict(ko=-.8, al=0, kz=0)],
           cokus=[{}, dict(eg=56, e1=(20, 4), kp=(30, 3), ka=0, ag=-1, on_=0, ma=2, ko=-.6, al=0, kz=0, z2=1), dict(e1=(22, 3), kp=(32, 3), ka=0, ag=-1, on_=0, ma=0, ko=-.7, al=0, kz=0, z2=1), dict(e1=(22, 3), kp=(32, 3), ka=0, ag=-1, on_=0, ma=0, ko=-.8, al=0, kz=0, z2=1)])
H['kukre'] = [r0 | dict(k=(-1, 18), eg=44, e1=(12, 16), kp=(18, 17), e2=(14, 14), ma=-10, bas=20, ko=-.6, al=.2, kz=0, on=(10, 0), ar=(-10, 0)), r0 | dict(k=(0, 25), eg=-4, e1=(9, 57), kp=(34, 68), ks=1, e2=(-20, 48), on_=0, ma=120, bas=-24, ko=1.7, al=2.4, kz=3, on=(11, 0), ar=(-11, 0), faz=1), r0 | dict(k=(0, 25.6), eg=-8, e1=(8, 58), kp=(-18, 72), ks=1, ag=-1, e2=(-21, 50), on_=0, ma=114, bas=-28, ko=2, al=3, kz=3, on=(11, 0), ar=(-11, 0), faz=3)]
h = r0 | dict(k=(-6, 20), eg=0, e1=(-15, 35), kp=(-33, 29), ks=3, e2=(18, 32), ma=16, on=(7, 0), ar=(-14, 0), ay=(8, 0), bas=2, fn=-12, ko=1.2, kz=2); v = r0 | dict(k=(9, 18), eg=36, e1=(30, 27), kp=(174, 25), ks=0, ka=0, ag=1, e2=(-10, 24), on_=0, ma=190, on=(20, 0), ar=(-13, 0), ay=(0, -30), bas=-12, fn=26, ko=-.2, kz=3, al=1.6)
H['cek'] = [ara(r0, h, .55) | dict(ks=3, ka=None), h, h | dict(k=(-7.4, 19), eg=-4, e1=(-17, 36), kp=(-36, 34), fn=-20, ko=1.5, al=1), v, r0 | dict(k=(-4, 19), eg=-6, e1=(14, 28), kp=(98, 19), ks=6, kd=3, ka=-4, e2=(18, 31), ma=20, on=(11, 0), ar=(-13, 0), ay=(16, 0), bas=4, fn=-14, ko=.8), r0 | dict(k=(-3, 21), eg=12, e1=(13, 25), kp=(42, 4), ks=4, ka=-6, ag=-1, on=(9, 0), ar=(-9, 0))]
h = r0 | dict(k=(-5, 22), eg=0, e1=(-9, 47), kp=(-22, 55), ks=1, e2=(18, 32), ma=20, on=(8, 0), ar=(-12, 0), ay=(12, 0), bas=2, fn=-14, ko=1.2, kz=2); v = r0 | dict(k=(7, 18), eg=38, e1=(28, 28), kp=(45, 27), ks=0, ka=-4, e2=(-9, 22), on_=0, ma=200, on=(19, 0), ar=(-13, 0), ay=(0, -28), bas=-14, fn=24, ko=-.2, kz=3)
H['kes'] = vur(r0, h, v, v | dict(k=(7, 17), eg=44, e1=(23, 12), kp=(34, 7), ka=-14, ag=-1, bas=-4), dict(k=(-6.4, 21.4), eg=-5, e1=(-12, 47), kp=(-27, 52), fn=-22, ko=1.5)); H['kes'][5] |= dict(ag=1, ka=None, kp=(26, 14))
h = r0 | dict(k=(-3, 24.6), eg=-10, e1=(4, 24), kp=(6, 17), e2=(3, 62), ma=106, mw=1.3, on=(9, 0), ar=(-10, 0), ay=(12, 0), bas=0, fn=-12, ko=1.5, kz=2, al=1.4); v = r0 | dict(k=(5, 15), eg=44, e1=(4, 16), kp=(0, 17), e2=(29, 19), ma=-50, mw=1.2, on=(16, 0), ar=(-13, 0), ay=(0, -40), bas=-6, fn=20, ko=-.5, kz=3, al=2)
H['kor'] = vur(r0, h, v, v | dict(k=(5, 14), eg=47, e2=(28.4, 17.6), ma=-52, bas=4, kz=2, al=1), dict(k=(-4, 25.4), eg=-14, e2=(0, 62.6), ma=114, fn=-20, ko=1.9, kz=3, al=1.8))
TUR['orskardes'] = (orskardes, H, ('havada',))
# --- Ocak Anası: eteği toprağa gömülü taş yığını, karnı kemerli fırın (kaburgalar ızgara), kapalı göz kapakları altından kor sızan kemik yüz, saç örgüleri, kafataslarından taç
def dev_el(T, h, a, z, ac=9., kv=0., ag=1, s=1., yum=0):   # dev avuç: taş avuç, boğum boğum kemik parmaklar. ac: açıklık, kv: içe kıvrılma, ag: avuç yönü, yum: yumruk
    W = lambda x, y: top(h, (yon(a)[0] * x * s + yon(a - 90 * ag)[0] * y * s, yon(a)[1] * x * s + yon(a - 90 * ag)[1] * y * s)); M, K = 'ocaktas', 'kemik'
    if yum:
        plaka(T, [W(*q) for q in ((-3, -7), (-3, 7), (4, 10), (13, 9), (16, 3), (15.4, -6), (9, -9.4), (2, -9))], M, z, 2.6, 1, .06); g = T.grup - 1; [cizik(T, W(7, y), W(16, y - .6), d=-1, g=g) for y in (-4.6, 0, 4.6)]; cizik(T, W(1, -6), W(4, 1), W(2, 7), g=g)
        for y in (-6.6, -2.2, 2.4, 6.6): T.elips(W(14.4 - abs(y) * .22, y), 2.9 * s, 2.3 * s, K, z + 1, a)
        T.kapsul(W(5, 7), W(11.6, 7.4), 2.5 * s, 2.1 * s, K, z + 2.4); return
    for i, (y, l) in enumerate(((6.4, 6), (2.4, 7.4), (-1.8, 7.2), (-5.8, 6))):
        b = a - ag * (i - 1.5) * -ac; q = W(11 - abs(i - 1.5) * .8, y); r = top(q, yon(b, l * s)); T.kapsul(q, r, 2.7 * s, 2.3 * s, K, z - .4 - i * .1); T.elips(r, 2.6 * s, 2.4 * s, K, z + .2); T.kapsul(r, top(r, yon(b - ag * kv, l * .95 * s)), 2.2 * s, .7, K, z + .1)
    u = W(3, 7.6); r = top(u, yon(a - ag * 38, 6.4 * s)); T.kapsul(u, r, 2.8 * s, 2.2 * s, K, z + 1.6); T.kapsul(r, top(r, yon(a - ag * (30 + kv * .8), 5.4 * s)), 2. * s, .7, K, z + 1.8)
    plaka(T, [W(*q) for q in ((-3, -5.6), (-3, 5.6), (3, 8.4), (11, 8), (13, 3), (12.6, -4.4), (10, -8), (3, -8))], M, z, 2.6, 1, .06); g = T.grup - 1; cizik(T, W(0, -4), W(5, -1), W(4, 4), g=g); cizik(T, W(8, -6), W(9, 5), d=1, g=g)
def orgu(T, l, r, m, z):   # saç örgüsü: iki yana yatan boğumlar, ucu bağlı
    n = len(l) - 1
    for i in range(n): a = aci(l[i], l[i + 1]); k = r * (1 - .45 * i / n); T.elips(lerp(l[i], l[i + 1], .5), k * 1.25, k * .8, m, z + .1 * (i % 2), a + (34 if i % 2 else -34))
    T.kapsul(l[-1], top(l[-1], yon(aci(l[-2], l[-1]), 4)), r * .5, .5, m, z)
def ana(p):
    T = Genis(480, 230, 170, 40); k, e, sn, F, is_ = p['k'], p['eg'], p['sn'], p['faz'], p['is_']; G = yerel(k, -e); M, K, S_ = 'ocaktas', 'kemik', 'siyah'; o1, o2 = G(12, 36), G(-15, 35); ac, et, yk = p['ac'], p['et'], p['yk']; canli = sn < 3
    def kol(o, h, z, z2, a, y, kn, tk):   # taş üst kol, çift kemikli ön kol, tuğla bileklik
        d, h = ik(o, h, 47, 47, y); T.kapsul(o, d, 9, 6.6, M, z); g = T.grup - 1; u = yerel(o, aci(o, d)); cizik(T, u(10, 8), u(16, 1), u(13, -4), u(19, -9), g=g); cizik(T, u(29, 7), u(33, 0), u(31, -7), g=g); q = yerel(d, aci(d, h))
        for s in (-1, 1): T.kapsul(q(2, 3.4 * s), q(36, 2.6 * s), 2.6, 2.2, K, z + (z2 - z) * .4 + (s < 0), z2)
        T.elips(d, 7.4, 7, M, z + 2, kay=.05); plaka(T, [q(-3, 7 * y), q(-14, 5.4 * y), q(-7, -1 * y), q(2, 3 * y)], K, z + 9, 1.6, 2)
        for i, x in enumerate((27, 33.6)): plaka(T, [q(x, -7.4 + i), q(x - .6, 7 - i), q(x + 6.4, 6.6 - i * .6), q(x + 6.8, -6.8 + i * .6)], M, z2 + 5 + i, 2, 2 - i, .04); g = T.grup - 1; cizik(T, q(x, 1 - 3 * i), q(x + 6, .6 - 3 * i), g=g)
        dev_el(T, h, a, z2 + 8, p[kn], p[tk], p['av' + kn[-1]], 1.1, p['yu' + kn[-1]]); return d
    kol(o1, p['e1'], -12, p['z1'], p['a1'], p['d1'], 'pa1', 'pk1')
    # etek: toprağa gömülü taş yığını; sürünürken alt sıralar geride kalır
    tb = p['tb']; H0 = k[1] + 3 - tb; ge = 38 + max(0, 34 - k[1]) * .7 if not tb else 25; rg = np.random.RandomState(5)
    plaka(T, [(et - ge, tb - 4), (et * .8 - ge * .9, tb + H0 * .3), (et * .4 + k[0] * .5 - ge * .66, tb + H0 * .66), (k[0] - 18, tb + H0), (k[0] + 18, tb + H0), (et * .4 + k[0] * .5 + ge * .66, tb + H0 * .66), (et * .8 + ge * .9, tb + H0 * .3), (et + ge, tb - 4)], M, -4, 3, 0, 0); n = (6, 5, 5, 4)
    for r in range(4):
        u = r / 3.4; cx = lerp((et, 0), (k[0], 0), u ** .8)[0]; w = ge * (1 - u) + 17 * u; y0 = tb + H0 * u * .96 - 2; hh = H0 * .3
        for i in range(n[r]):
            x0 = cx - w + 2 * w * i / n[r]; x1 = cx - w + 2 * w * (i + 1) / n[r]; j = lambda s: float(rg.uniform(-s, s)); f = 1 - abs((x0 + x1) / 2 - cx) / w; b = (x0 + x1) / 2; a_ = 2.4 if tb and r == 0 else 1
            plaka(T, [(x0 + j(1) + .6, y0 - 1 + j(1.4) * a_), (x0 + 1.6 + j(1), y0 + hh * .72 + j(1.4)), (b + j(3), y0 + hh * 1.12 + j(1.6)), (x1 - 1.6 + j(1), y0 + hh * .74 + j(1.4)), (x1 + j(1) - .6, y0 - 1 + j(1.4) * a_), (b + j(3), y0 - 3 - j(1.4) * a_ - (3 if tb else 0))], M, 1 + r * .8 + f * 5, 2.2, 1 + ((i * 3 + r) % 3 == 0), -.12 + .06 * r + f * .1); g = T.grup - 1
            if (i + r) % 2: cizik(T, (b + j(4), y0 + hh), (b + j(3), y0 + hh * .5), (b + j(5), y0), g=g)
            if canli and r and (i + r) % 3 == 0: isik(T, (x0 + .4, y0 + hh * .1), (x0 + 2, y0 + hh * .34), (x0 + .2, y0 + hh * .62), m='kor', t=ton_(is_ - 1 - sn), z=9)
    if not tb:   # yığından çıkan kemikler
        for x, y, a, l in ((-26, 5, 128, 13), (21, 3, 38, 11), (-9, 9, 68, 8)): q = (et * .8 + x * ge / 38, y); kemik(T, q, top(q, yon(a, l)), 1.7, 9)
    # gövde: karın fırını
    T.kapsul(G(-2, 2), G(-4, 30), 19, 17, M, -2); T.elips(G(-3, 34), 24, 11, M, -1, -e + 4); T.elips(G(1, 15), 20, 19, M, 0, -e); g = T.grup - 1; cizik(T, G(-17, 22), G(-12, 18), G(-14, 10), G(-9, 4), g=g); cizik(T, G(-15, 30), G(-9, 33), d=1, g=g)
    O = yerel(G(5, 14.6), -e); T.elips(O(0, 0), 12.6, 12.6, 'gece', 14, 0)
    if canli:
        t0 = 0 if is_ < 2 else 1; v = min(1.25, .5 + is_ * .24 - sn * .16); isikc(T, [O(12 * math.cos(math.radians(a)), min(12 * math.sin(math.radians(a)), -12 + 18 * v)) for a in range(0, 360, 15)], 'kor', ton_(t0 - (sn > 0) + 0), 27.2)
        isikc(T, [O(9.6 * math.cos(math.radians(a)), min(9.6 * math.sin(math.radians(a)) - 1.6, -11 + 13 * v)) for a in range(0, 360, 15)], 'kor', ton_(t0 + 1 - sn), 27.4)
        for i, (x, b) in enumerate(((-6, 11), (-1, 15), (4.4, 12.6), (8, 8))): alev(T, O(x, -9), 90 - e * .3 + 8 * math.sin(F + i * 2), b * v * (1 + .16 * math.sin(F * 1.7 + i * 1.9)), 3.6, F + i, 27.6, t0=ton_(1 + (is_ > 2) - sn), dal=12)
        if sn < 1: isikc(T, [O(-7, -10.4), O(-3, -8.4), O(3, -7.8), O(8, -9.6), O(3, -11.8), O(-3, -11.8)], 'kor', 3, 28)
    for i in range(9):   # kemer taşları
        a = -24 + i * 26.4; q = [yon(a + 1.4, 12), yon(a + 25, 12), yon(a + 26, 18.6 + (i % 2)), yon(a + .4, 18.6 + (i % 2))]; plaka(T, [O(x * 1.02, y) for x, y in q], M, 35.6 + .05 * i, 1.4, 2, .16)
    plaka(T, [O(-17, -15), O(-15.4, -10.4), O(16.6, -10.4), O(18.6, -15)], M, 31, 1.8, 2, .1); cizik(T, O(-5, -11), O(-6, -15)); cizik(T, O(7, -11), O(8, -15))
    for i, (y, l) in enumerate(((7.6, 8.6), (3, 11), (-1.8, 11.4), (-6.4, 10))):   # kaburga ızgara: ortadan açılan iki kanat
        for s in (-1, 1): q = O(s * (l + 1), y); w = ac * (74 + 16 * (i < 2)) * (1 if i < 2 else -1) + (3 - i) * 2 - 6; b = yon((w if s > 0 else 180 - w) + (180 if ac < .02 else 0) - e, 1); w = 180 - (1 - i * .66) * 58 * ac - 176 * max(0, ac - .1) ** .5 * 0; r = l * (.92 - .1 * ac); t = (i - 1.5) * -24 * min(1, ac * 1.6); c = O(s * (l + 1 - r * (1 - 2.1 * min(1, ac))), y + (1.6 if ac < .3 else 0) + math.sin(math.radians(t)) * r); m = lerp(q, c, .5); m = top(m, yon(90 - e, 2.2 + 2.6 * ac)); T.kapsul(q, m, 1.9, 1.7, K, 33 + ac * 3); T.kapsul(m, c, 1.7, .7 if ac > .1 else 1.2, K, 33.2 + ac * 3)
    # baca omuz: şömine rafı, altında sarkan kemikler
    plaka(T, [G(-27, 35), G(-25, 41.6), (G(-8, 44)), G(8, 43.4), G(18, 40), G(19, 34.4), G(8, 36.4), G(-10, 37)], M, 13, 2.4, 2, .06); g = T.grup - 1; [cizik(T, G(x, 35), G(x + 1.4, 43), g=g) for x in (-17, -6, 5, 13)]
    # baş
    R = yerel(G(13, 47), -e * .45 - p['bas'], 1.12); T.kapsul(G(4, 36), R(-3, -4), 9, 7, M, 6); q = p['fn'] * .5; Z = 26
    ag_ = p['ag_']; J = yerel(R(-3, -4), aci(R(0, 0), R(1, 0)) - ag_ * 24, 1.12); T.elips(R(-2.6, 2.4), 11.4, 11, S_, 14)
    if ag_ > .05: T.cokgen([R(-2, -2), R(9.4, -2.4), J(11.6, -4.4), J(3, -5)], 'gece', 0, Z - 1); canli and (isikc(T, [R(0, -3), R(9, -3), J(11, -4), J(3, -4.6)], 'kor', ton_(2 - sn), Z - .8), isikc(T, [R(3, -3.6), R(8.6, -3.4), J(9.6, -3.4), J(5, -4)], 'kor', ton_(3 - sn), Z - .6))
    plaka(T, [J(-1.4, -2), J(-2, -7), J(3, -11), J(9.4, -10.4), J(12.6, -6), J(12, -3), J(7, -4), J(2, -3.6)], K, Z - 2, 1.8, 2, .04); g = T.grup - 1; [cizik(T, J(x, -3), J(x + .2, -6), d=-2, g=g) for x in (4, 6.6, 9.2)]
    plaka(T, [R(-5.6, 4.6), R(-2.4, 9), R(4, 10.6), R(9.6, 8.4), R(11.6, 3), R(14, -1), R(12, -3.8), R(5, -4), R(0, -3.6), R(-4.6, -1)], K, Z, 2., 2, .08); g = T.grup - 1; [cizik(T, R(x, -2), R(x + .2, -4.4), d=-2, g=g) for x in (3, 5.6, 8.2, 10.6)]; leke(T, [R(-6, 1), R(-1.4, 0), R(-1, -4), R(-6, -3)], -1, g); T.cokgen([R(6.4, .6), R(7.8, .4), R(7.6, -1.4)], 'gece', 0, Z + 2)
    for x, y, w in ((1.6, 3.2, 3.2), (10, 3.2, 1.9)):   # kapalı kapak: aşağı kavisli yarık; öfkede yuvarlak açılır
        if p['gz'] and canli: T.elips(R(x, y - .4), w * 1.12, w * 1.1, 'gece', Z + 1 - w, 0); isikc(T, [R(x - w * .7, y - .8), R(x, y + w * .6), R(x + w * .7, y - .6), R(x, y - w * .8)], 'kor', 3, Z + 2.5)
        else: l = [R(x - w, y + 1.4), R(x - w * .5, y - .8), R(x + w * .4, y - .8), R(x + w, y + 1.2)]; isikc(T, l, 'gece', 0, Z + 2); isik(T, *l, m='kor' if canli else 'gece', t=ton_(3 - sn) if canli else 0, z=Z + 2.2)
    if canli and sn < 2: isik(T, R(1.8, 1.4), R(1.4, -1.6), R(2, -3), m='kor', t=1, z=Z + 2.3)   # kor gözyaşı
    orgu(T, kiv_cizgi(R(-8, 1), -112 - e * .3 - q * .8, 6, 5, 1.4, 5, F * .5 + 1), 4.6, S_, 37)
    # kafatası taç
    a = aci(R(0, 0), R(1, 0)); [T.cokgen([R(x - 1.6, 11), R(x + d, 11 + b), R(x + 1.6, 11)], K, t, 20) for x, d, b, t in ((-11, -4, 9, 1), (-3.6, -1.4, 17, 1), (6, 1.6, 18, 2), (11.6, 3.6, 10, 2))]
    for x, y, s, z in ((-7, 13, .78, 21), (10, 12.4, .7, 22), (2, 15.4, .98, 23)): kafatasi(T, yerel(R(x, y), a, s), z, K, None, kay=0)
    plaka(T, [R(-11, 6.6), R(-10.6, 9), R(1, 11), R(12.6, 8.6), R(12.6, 6.2), R(1, 8.4)], M, Z + 2.4, 1.2, 2, .1)
    if p['nf']:   # nefesin ağızdan çıkan kökü: yayılan alev dili
        o = lerp(R(12, -4), J(12, -4), .5); u = p['na']; L = p['nf']
        for t, w, l in ((0, 1., 1.), (1, .76, .88), (2, .5, .72), (3, .26, .5)):
            s, r = [], []; m = 9
            for i in range(m + 1): x = i / m; c = top(o, yon(u, L * l * x)); c = top(c, yon(u + 90, 2.4 * x * math.sin(F * 2 + i * 1.3))); b = w * (3 + 14 * x ** .8) * (1 if x < .82 else (1.2 - (x - .82) * 6)); s.append(top(c, yon(u + 90, b * (1 + .2 * math.sin(i * 2.1 + F * 3))))); r.append(top(c, yon(u - 90, b * (1 + .2 * math.sin(i * 1.7 + F * 2 + 1)))))
            isikc(T, s + r[::-1], 'kor', t, 50 + t)
            for i in range(3): c = top(o, yon(u + (i - 1) * 9 * w, L * l * (.98 + .1 * ((i + int(F)) % 2)))); isikc(T, [top(c, yon(u + 90, 3.4 * w)), top(c, yon(u, 10 * w + 3)), top(c, yon(u - 90, 3.4 * w))], 'kor', t, 50 + t)
    for x, y, t in p['kv'] or (): T.nokta(*R(x, y), 'kor', t, 60, 2, 2)
    kol(o2, p['e2'], 34, p['z2'], p['a2'], p['d2'], 'pa2', 'pk2')
    P_ = yerel(o2, -e * .5); plaka(T, [P_(*q) for q in ((-12, -4), (-12, 5), (-6, 10.4), (4, 11), (11, 6), (12, -3), (6, -7.4), (-1, -9), (-8, -8))], M, 46, 3, 2, .02); g = T.grup - 1; cizik(T, P_(-8, 9), P_(-4, 4), P_(-7, -1), P_(-3, -7), g=g); cizik(T, P_(-4, 4), P_(4, 2), P_(7, -5), g=g); kemik(T, P_(-6, 9), P_(-13, 17), 1.6, 45); kemik(T, P_(1, 10), P_(-1, 19), 1.6, 45)
    return T
_an = dict(is_=1, ac=0, et=0, yk=0, tb=0, faz=0, ag_=0, gz=0, nf=0, na=-18, kv=None, a1=-20, a2=-30, d1=1, d2=-1, pa1=7, pa2=7, pk1=22, pk2=22, av1=1, av2=1, yu1=0, yu2=0, z1=32, z2=42)
A_ = lambda **q: I_(**q) | _an | {a: v for a, v in q.items() if a in _an}; KES.update(('av1', 'av2', 'yu1', 'yu2', 'gz', 'd1', 'd2', 'tb', 'kv', 'nf'))
a0 = A_(k=(0, 35), eg=8, e1=(46, 13), e2=(-33, 14), a1=-14, a2=206, av2=-1); H = {}
H['bekle'] = [a0 | dict(k=(0, 35 - d * .9), eg=8 + d * 1.2, bas=d * 2.4, is_=(1, 1.4, 2, 1.4)[i], faz=i * 1.6, fn=(5, 0, -5, 0)[i], ac=(0, .02, .06, .02)[i], pk1=22 + 4 * d) for i, d in enumerate((0, .8, 1.6, .8))]
H['yuru'] = []
for f in range(6):
    c = lambda t: (17 * math.cos(t), max(0, 15 * math.sin(t))); w = f * 1.0472; u, v = c(-w), c(math.pi - w)
    H['yuru'].append(a0 | dict(k=(don(f, 1.6, .6), 34.4 + don(2 * f, 1)), eg=17 + don(f, 3), e1=(48 + u[0], 12 + u[1]), a1=-14 + u[1] * 1.6, e2=(-29 + v[0], 13 + v[1]), a2=206 - v[1] * 1.4, bas=6 - don(f, 3), et=don(f, 3.4, 2.2), is_=1.3 + don(f, .4), faz=f, fn=don(f, 7, 1), pk1=22 + u[1]))
H |= dict(
    vyukari=[a0 | dict(k=(-3, 36.4), eg=-8, bas=-22, e1=(45, 24), a1=10, e2=(-40, 20), ag_=.6, is_=1.6, fn=10, ac=.12, faz=1)], vorta=[a0 | dict(k=(-5, 33.4), eg=20, bas=10, e1=(42, 14), e2=(-40, 12), et=2, is_=.7, fn=-10, faz=2, ag_=.3)], vasagi=[a0 | dict(k=(-2, 30), eg=28, bas=20, e1=(47, 10), e2=(-32, 10), is_=.6, faz=3)],
    havada=[a0 | dict(tb=14, k=(-2, 47), eg=-22, bas=-20, e1=(47, 98), a1=64, e2=(-60, 90), a2=140, ag_=1, ac=.4, z1=-8, faz=1), a0 | dict(tb=11, k=(-2, 42), eg=-46, bas=-10, e1=(22, 104), a1=90, e2=(-84, 62), a2=170, ag_=.8, ac=.5, z1=-8, faz=2)],
    sersem=[a0 | dict(sn=1, k=(-3, 24), eg=36, bas=26, e1=(68, 9), d1=-1, a1=0, pk1=4, e2=(-68, 8), a2=182, pk2=4, ac=.95, is_=.8, ag_=.7, faz=1), a0 | dict(sn=1, k=(-2.6, 23), eg=40, bas=35, e1=(68, 9), d1=-1, a1=0, pk1=4, e2=(-68, 8), a2=182, pk2=4, ac=1, is_=.6, ag_=.8, faz=2.6)],
    acik=[a0 | dict(k=(-5, 36), eg=-20, bas=-18, e1=(32, 112), a1=100, e2=(-68, 86), a2=150, ac=.6, ag_=1, is_=2, z1=-8, faz=1), a0 | dict(k=(-4, 33), eg=-8, bas=6, e1=(52, 42), a1=-40, e2=(-60, 40), a2=230, ac=.4, ag_=.5, faz=2)],
    yerde=[a0 | dict(sn=1, k=(6, 15), eg=-52, bas=-8, e1=(58, 11), a1=0, pk1=6, e2=(-66, 9), a2=184, ac=.6, ag_=.7, is_=.7)],
    olum=[a0 | dict(k=(-3, 38), eg=-20, bas=-26, ag_=1.5, gz=1, is_=3.4, ac=1, e1=(48, 106), a1=66, pa1=16, e2=(-62, 98), a2=124, pa2=16, z1=-8, faz=1, kv=((14, 4, 3), (20, 9, 2), (17, 15, 3), (25, 16, 2), (11, 13, 1))), a0 | dict(sn=1, k=(-2, 30), eg=16, bas=20, ag_=.9, is_=1.2, ac=.8, e1=(56, 26), a1=-50, e2=(-46, 22), a2=230, faz=2), a0 | dict(sn=2, k=(-4, 19), eg=46, bas=26, ag_=.8, is_=.5, ac=1, e1=(94, 8), a1=-2, pk1=3, e2=(-68, 8), a2=184, pk2=4, faz=3), a0 | dict(sn=3, k=(-6, 11), eg=64, bas=10, ag_=.9, is_=0, ac=1, e1=(110, 7), a1=-2, pk1=0, e2=(-66, 7), a2=184, pk2=0)],
    kukre=[a0 | dict(k=(0, 28), eg=30, bas=26, is_=.5, e1=(33, 34), a1=190, e2=(-14, 32), a2=10, av1=-1, av2=1, z2=44, yu1=1, yu2=1), a0 | dict(k=(0, 38.6), eg=-12, bas=-22, ag_=1.4, gz=1, ac=1, is_=3.2, e1=(70, 108), a1=66, pa1=16, pk1=30, e2=(-68, 110), a2=114, pa2=16, pk2=30, d1=-1, d2=1, faz=1, fn=8), a0 | dict(k=(0, 39.4), eg=-15, bas=-26, ag_=1.6, gz=1, ac=1.1, is_=3.8, e1=(71, 114), a1=70, pa1=19, pk1=34, e2=(-69, 116), a2=110, pa2=19, pk2=34, d1=-1, d2=1, faz=3, fn=-8)])
H['cokus'] = [H['sersem'][1], a0 | dict(sn=1, k=(-3, 20), eg=48, bas=30, e1=(88, 8), a1=0, pk1=4, e2=(-68, 8), a2=184, pk2=4, ac=1, is_=.5, ag_=.8, faz=3), a0 | dict(sn=2, k=(-4, 15), eg=57, bas=20, e1=(102, 8), a1=0, pk1=2, e2=(-68, 8), a2=184, pk2=2, ac=1, is_=.3, ag_=.9, faz=4), H['olum'][3]]
h = a0 | dict(k=(-4, 37), eg=-16, bas=6, e1=(-24, 142), d1=-1, a1=112, pa1=12, pk1=30, z1=-8, e2=(-36, 13), is_=2, ac=.1, fn=-6); v = a0 | dict(k=(8, 30), eg=36, bas=-14, e1=(93, 14), a1=-7, pa1=8, pk1=2, z1=36, e2=(-34, 12), is_=2.4, ag_=.5, fn=10, et=-2, faz=1)
H['el'] = vur(a0, h, v, v | dict(k=(8, 28), eg=39, e1=(92, 13), a1=-8, bas=-4, pa1=10, is_=1.6, faz=2), dict(k=(-5, 37.8), eg=-20, e1=(-32, 139), a1=122, is_=2.6, gz=1)); H['el'][0] |= dict(e1=(66, 92), d1=1, a1=62, pa1=9, z1=30, bas=-6)
h = a0 | dict(k=(-6, 30), eg=2, bas=2, e1=(48, 12), e2=(-76, 20), a2=176, av2=1, pa2=10, pk2=30, is_=1.8, fn=6); v = a0 | dict(k=(11, 26), eg=42, bas=-18, e1=(42, 11), e2=(84, 11), a2=-2, av2=1, pa2=8, pk2=10, z2=44, is_=2.2, ag_=.5, fn=-12, et=-3, faz=1)
H['supur'] = vur(a0, h, v, v | dict(k=(9, 28), eg=33, bas=-8, e2=(86, 42), a2=50, is_=1.4, faz=2), dict(k=(-7, 28.8), e2=(-79, 24), a2=170, pk2=36, is_=2.4)); H['supur'][5] |= dict(d2=-1, e2=(10, 14), a2=-20, z2=46)
h = a0 | dict(k=(-2, 29), eg=26, bas=18, is_=2.6, e1=(47, 11), e2=(-33, 12), ac=.05); v = a0 | dict(k=(0, 38.6), eg=-14, bas=-30, ag_=1.7, gz=1, is_=3.4, e1=(50, 15), e2=(-37, 15), nf=30, na=52, faz=1, fn=10, ac=.16)
H['kus'] = vur(a0, h, v, v | dict(k=(0, 37.6), eg=-9, bas=-22, ag_=1.3, nf=15, faz=2.4, is_=2.2), dict(k=(-3, 27.6), eg=30, bas=24, is_=3.4, gz=1, ac=.12))
h = a0 | dict(k=(-5, 37), eg=-14, bas=-18, ag_=.5, is_=2.4, e1=(44, 14), e2=(-37, 14), ac=.1); v = a0 | dict(k=(8, 28), eg=36, bas=0, ag_=1.6, gz=1, is_=3.4, e1=(56, 11), e2=(-31, 11), nf=66, na=-16, faz=1, fn=8, ac=.2)
H['nefes'] = vur(a0, h, v, v | dict(k=(7, 28.6), eg=33, nf=30, ag_=1.2, faz=2.7, is_=2), dict(k=(-6, 38), eg=-18, bas=-22, ag_=.8, gz=1, is_=3.4, ac=.24))
h = a0 | dict(k=(-1, 30), eg=20, bas=20, is_=2, e1=(34, 40), a1=186, av1=-1, e2=(-15, 38), a2=4, av2=1, z2=46, pk1=30, pk2=30); v = a0 | dict(k=(0, 38.4), eg=-10, bas=-14, gz=1, ag_=.8, is_=3.8, ac=1.1, e1=(76, 62), a1=20, pa1=14, e2=(-72, 64), a2=160, pa2=14, faz=1, fn=8)
H['cagir'] = [ara(a0, h, .55), h, h | dict(k=(-1, 28.8), eg=24, bas=26, is_=3), v, v | dict(k=(0, 37.4), eg=-6, bas=-8, is_=3, ac=.9, e1=(74, 56), a1=8, e2=(-70, 58), a2=172, faz=2.6), ara(v, a0, .55)]
h = a0 | dict(k=(-3, 38), eg=-14, bas=-4, yu1=1, yu2=1, e1=(30, 146), a1=100, e2=(-34, 144), a2=82, av2=1, z1=-8, is_=2.4, d1=-1, d2=1); v = a0 | dict(k=(5, 28), eg=34, bas=-8, yu1=1, yu2=1, e1=(70, 17), a1=-84, e2=(39, 17), a2=-90, av2=1, z1=36, z2=46, is_=3, gz=1, ag_=.9, faz=1)
H['kor'] = vur(a0, h, v, v | dict(k=(5, 26), eg=38, e1=(70, 15.6), e2=(39, 15.6), bas=0, is_=2.2, faz=2), dict(k=(-4, 39), eg=-18, e1=(26, 148), e2=(-40, 144), is_=3.2, gz=1))
TUR['ana'] = (ana, H, ('havada',))
# ============ ÇAN KULESİ ============
# --- Zangoç: başından yüksek kamburu iplerle sarılı yaşlı çancı, kulakları bezle bağlı, ağır kapaklı yarım ay gözü; zincirin ucunda küf yeşili dev çan
def torna(T, S, prof, m, z, n=9, kay=0., cat=0):   # yuvarlak döküm (çan, buhurdan, sütun): kesit (x, yarıçap); ton silindirin ışığa dönüklüğünden
    v = (S(0, 1)[0] - S(0, 0)[0], S(0, 1)[1] - S(0, 0)[1]); L = math.hypot(*v) or 1
    for j in range(n):
        a, b = j / n * 2 - 1, (j + 1) / n * 2 - 1; u = (a + b) / 2; t = int(T._ton(np.array(v[0] / L * u), np.array(v[1] / L * u), math.sqrt(1 - u * u), kay)); T.cokgen([S(x, w * a) for x, w in prof] + [S(x, w * b) for x, w in prof[::-1]], m, t, z + math.sqrt(1 - u * u) * 3, False)
    T.grup += 1; return T.grup - 1
def can_(T, q, a, tok=0., z=30, s=1., ag=1, ic=1):   # dev çan: tepe halkası q'da, ağzı a yönünde; tok: tokmağın sallanışı
    S0 = sap(q, a, ag); S = lambda x, y=0: S0(x * s, y * s); g = torna(T, S, [(-1, 2.4), (.6, 5), (3, 7.4), (7, 8.4), (13, 8.8), (18, 10), (22, 12.2), (25.4, 14.4), (27, 14)], 'cantunc', z, 11 if s > .6 else 5)
    if s > .6:
        for x, w, t in ((4.6, 7.8, 1), (5.8, 8.2, -1), (18.6, 10.2, 1), (19.8, 10.8, -1), (24.6, 14, -1)): cizik(T, S(x, -w), S(x + .5, 0), S(x, w), d=t, g=g)
        for y in (-5.4, -1.8, 1.8, 5.4): cizik(T, S(9, y - 1), S(12, y), S(9, y + 1), d=1, g=g)
        cizik(T, S(27, 7), S(22, 5.4), S(20, 7.4), S(15, 5), S(13, 6.6), d=-2, g=g); halka(T, S(-3.4), 3.4 * s, 3 * s, 1.5, 'demir', z + 1)
    if ic: T.elips(S(26.4), 13 * s, 3. * s, 'gece', z + 1, a + 90); g = T.grup - 1; T.kapsul(S(21), S(27.4, tok * 6), 1.3 * s, 1.5 * s, 'demir', z + 4); T.elips(S(28.6, tok * 7), 3. * s, 3 * s, 'demir', z + 5, kay=.1); halka(T, S(26.2), 14.2 * s, 3.8 * s, 1.1, 'cantunc', z + 3.6, a + 90, kay=.2)
def ip_(T, q, boy, faz=0., z=10, egik=0., puskul=1, yer=1.6, r=1.15):   # çan ipi: bükümlü halat, ucunda yün püskül
    n = 8; l = [(x, max(yer, y)) for x, y in kiv_cizgi(q, -90 + egik, n, boy / n, 0, 5, faz, .7)]
    for i in range(n): T.kapsul(l[i], l[i + 1], r, r, 'saman', z); cizik(T, top(l[i], (-1.4, 0)), top(l[i], (1.4, 1.6)))
    if puskul: a = aci(l[-2], l[-1]); u = [(x, max(yer, y)) for x, y in (top(l[-1], yon(a, k)) for k in (-7, 0, 6))]; T.kapsul(u[0], u[1], 2.1, 2.5, 'kadife', z + 1, kay=.1); cizik(T, top(u[0], (-2, 1)), top(u[0], (2, 0)), d=1); T.kapsul(u[1], u[2], 1.8, .8, 'saman', z + .8)
    return l
def zangoc(p):
    T = Genis(400, 230, 150, 36); k, e, sn, F, fn = p['k'], p['eg'], p['sn'], p['faz'], p['fn']; G = yerel(k, -e); C, D_, B = 'kece', 'deri', 'solgun'; o1, o2 = G(2, 18), G(-6, 22); cn, ca = p['cn'], p['ca']; canon = sn < 3
    if p['ort']:   # ölüm: kendi çanı üstüne kapanır, altından kolu ve ipleri çıkar
        yigin_(T, -25, 27, 13, C, 0, 6, 0, 0); [ip_(T, (x, 9), b, F + i, 6 + i, g) for i, (x, b, g) in enumerate(((-15, 24, -64), (13, 27, 70)))]; T.kapsul((16, 8), (33, 3.6), 4.6, 3.8, C, 8); pence(T, (37, 3), -4, 16, B, 12); can_(T, cn, ca, 0, 20, p['cs'], ic=0); zincir(T, [(x, max(1.8, y)) for x, y in sark((cn[0], cn[1] + 5), (-34, 2), 12, 3)], 'demir', 26, 2.3, 4., .12); return T
    n = bacaklar(T, p, 11.6, 5.6, C, None, D_, 5, -1, 8, 4.4, z=(p['zb'], -14), alt='bez', ku=4.2); hs = p['hs']; ipa = lambda i, k: (fn * k if p['ipa'] is None else p['ipa'] + 13 * i) - 3; [sargi(T, b, c, 4.6, 3, g=T.grup - 6) for a, b, c in n[:1]]
    h2 = p['e2']; tu = p['iki']; d2, h2 = uzuv(T, o2, h2, 17, 17.4, (6.4, 5, 4.4), C, -12, 14 if tu else -7); T.kapsul(lerp(d2, h2, .5), lerp(d2, h2, .84), 5., 5.2, C, 15 if tu else -6, kay=-.14); yumruk(T, h2, aci(d2, h2) + 90, 4, B, 34 if tu else -3)
    for i, (x, y, b) in enumerate(((-24, 25, 34), (-19, 18, 25), (-15, 14, 33))): ip_(T, G(x, y), b, F + i * 1.9, -9 + i, ipa(i, 1 + .3 * i), 1, p['yr'])
    # gövde ve kambur
    T.kapsul(G(0, 0), G(0, 15), 11, 13, C, -2); kumas(T, etek(G, 0, 6, 24, e, 4, fn * .1), [24, 27, 28, 28, 26], C, 7, (0, 1, 2, 1, 2, 1, 0), ((.08, 4), (.26, 1.6), (.44, 5), (.62, 2), (.8, 5), (.94, 2)))
    H_ = yerel(G(-8, 30), -e * .8, hs); T.elips(H_(0, 0), 20 * hs, 16 * hs, C, 2, -e * .8 + 16); g = T.grup - 1
    for l in (((-19, 2), (-9, 9), (3, 12), (13, 9)), ((-17, -6), (-6, 1), (6, 3), (16, 0)), ((-12, -12), (0, -6), (10, -6))): cizik(T, *[H_(*q) for q in l], d=-1, g=g)
    plaka(T, [H_(-15, 7), H_(-13, 13), H_(-4, 15), H_(-3, 8), H_(-9, 5)], 'bez', 18, 1.4, 1); g = T.grup - 1; [cizik(T, H_(x, y), H_(x + 2, y + 2.4), d=1, g=T.grup - 2) for x, y in ((-16, 9), (-12, 13), (-6, 14), (-3, 10), (-8, 4), (-12, 5))]
    for l in (((-20, -5), (-12, 7), (0, 15.6), (9, 13)), ((-10, -14), (-7, 0), (2, 11), (15, 12)), ((-2, -15), (1, -4), (9, 5), (18, 5))):   # kamburu saran halatlar
        c = [H_(*q) for q in l]; c = [lerp(lerp(c[i], c[i + 1], t), lerp(c[i], c[i + 1], t), 0) for i in range(3) for t in (0, .5)] + [c[-1]]; [T.kapsul(a, b, 1.3, 1.3, 'saman', 17.6) for a, b in zip(c, c[1:])]; [cizik(T, top(c[i], (-1, -1)), top(c[i], (1, 1.6)), g=T.grup - 6) for i in range(1, 6)]
    # boyun halkası: ipte küçük çanlar
    T.kapsul(G(-7, 5.4), G(12.6, 3.4), 1.8, 1.8, 'saman', 13); g = T.grup - 1; [cizik(T, G(x, 6.4), G(x + 1.6, 2.6), g=g) for x in range(-6, 13, 3)]
    R = yerel(G(17, 25), -e * .35 - p['bas'] + 4); l = sark(G(-3, 24), R(3, -9), 6, 9); [T.kapsul(a, b, 1.2, 1.2, 'saman', 18.6) for a, b in zip(l, l[1:])]
    for i in (2, 4): can_(T, top(l[i], (0, -1)), -90 + 12 * math.sin(F * 1.6 + i) + fn * .6, 0, 19, .3, ic=0); T.nokta(*top(l[i], (0, -10)), 'demir', 3, 26)
    ip_(T, G(5, 15), 23, F + 4, 12, ipa(1, .8), 1, p['yr'])
    # baş: bezle sarılı kulaklar, kemerli burun, ağır kapaklı tek göz
    T.kapsul(G(4, 21), R(-2, -2), 8, 6.6, C, 6); T.elips(R(0, 0), 9.4, 9, B, 16); J = yerel(R(-1, -4), aci(R(0, 0), R(1, 0)) - p['ag_'] * 14)
    plaka(T, [J(0, -1), J(1, -6), J(5, -8.6), J(9.6, -6.6), J(10, -3.6), J(5, -2.6)], B, 20, 1.6, 1, .04); [T.cokgen([J(x, -7), J(x + 2.6, -7), J(x + d, -7 - b)], 'tul', t, 20.4) for x, d, b, t in ((3, 0, 7, 1), (5, 2.4, 9, 2), (7.4, 4, 6, 3))]
    p['ag_'] > .1 and T.cokgen([R(1, -3), R(9, -3.4), J(9, -3.8), J(3, -3.4)], 'gece', 0, 21)
    plaka(T, [R(-6, 7), R(2, 9.4), R(8, 7.4), R(10.4, 3), R(14.6, -1.4), R(14, -4.4), R(10.4, -3.8), R(6, -4.4), R(-2, -4.6), R(-7, 0)], B, 22, 1.8, 2, .06); g = T.grup - 1; leke(T, [R(-7, 1), R(0, -1), R(1, -5), R(-7, -5)], -1, g); cizik(T, R(9, -1), R(12, -2.6), d=-1, g=g); cizik(T, R(4, -3.4), R(7.6, -2.8), d=-2, g=g)
    w = p['gz']; T.elips(R(5, 2.4), 4.4, 4.2, 'gece', 20.4)
    if canon:   # yarım ay: alt yarısı ışık, üstü ağır kapak
        ay = [R(5 + 3.9 * math.cos(math.radians(a)), 2.4 + 3.7 * math.sin(math.radians(a))) for a in range(180, 361, 20)]; isikc(T, ay + [R(8.7, 2.4 + 2.4 * w), R(5, 2.6 + 3.4 * w), R(1.3, 2.4 + 2.4 * w)], 'altin', ton_(3 - sn), 24.4); isikc(T, [R(5.4, .2), R(7.6, .4), R(7.4, 1.6 + w * 1.6), R(5.4, 1.7 + w * 1.6)], 'gece', 0, 24.6) if sn < 2 else None
        isik(T, R(2, -.6), R(4.6, -1.8), R(7.4, -1), m='altin', t=ton_(1 - sn), z=24.6)
    for i, l in enumerate((((-8, -6), (-9, 2), (-6, 8), (0, 10.6), (-1, 5), (-3, -1), (-3, -7)), ((-7, 5), (-2, 10.6), (5, 10.4), (10.4, 6.4), (10, 4.4), (4, 7), (-3, 5)))): plaka(T, [R(*q) for q in l], 'kemik', 24.4 + i, 1.6, 2, -.06); g = T.grup - 1; cizik(T, *[R(*q) for q in (((-7, 6), (-5.6, 0), (-6, -6)), ((-4, 7.6), (3, 9), (9, 6.4)))[i]], g=g)
    q = R(-8, 3); T.elips(q, 2.4, 2.2, 'kemik', 27); [T.kapsul(q, top(q, yon(a + fn, b)), 1.2, .7, 'kemik', 26) for a, b in ((196, 8), (232, 9))]
    # dev çan, zincir, ön kol
    d1, h = uzuv(T, o1, p['e1'], 17, 17.4, (6.8, 5.2, 4.6), C, 20, 27); T.kapsul(lerp(d1, h, .46), lerp(d1, h, .82), 5.4, 5.8, C, 29, kay=-.1); g = T.grup - 1; cizik(T, *[top(lerp(d1, h, .8), yon(aci(d1, h) + 90, y)) for y in (-6, 6)], g=g)
    zz = p['cz']; can_(T, cn, ca, p['tok'], zz, p['cs'], p['ag'], p['ic']); b = sap(cn, ca)(-6 * p['cs'])
    l = sark(h, b, 10, p['ks']); zincir(T, l, 'demir', zz + 6, 2.3, 4., .12)
    if tu: zincir(T, sark(h2, h, 6, 2), 'demir', 30, 2.3, 4., .12)
    else: zincir(T, [(x, max(2, y)) for x, y in sark(G(-13, 20), h, 8, p['z2'])], 'demir', 25.4, 2.1, 4., .12)
    yumruk(T, h, p['ea'] if p['ea'] is not None else aci(h, l[2]) + 90, 4.4, B, 38); T.elips(top(o1, (-.6, 1)), 8, 6.6, C, 25, -20 - e * .5); g = T.grup - 1; cizik(T, top(o1, (-6, -2)), top(o1, (0, -4.6)), top(o1, (6, -3)), g=g)
    return T
_za = dict(faz=0, cn=(27, 34), ca=-90, tok=0, ks=0, gz=.12, ag_=0, cz=30, ic=1, ort=0, z2=5, ea=None, yr=1.6, ipa=None, zb=0, cs=1., hs=1.)
Z_ = lambda **q: I_(**q) | _za | {a: v for a, v in q.items() if a in _za}; KES.update(('ort', 'ic', 'cz', 'ea', 'yr', 'ipa', 'zb', 'cs', 'hs'))
z0 = Z_(k=(0, 23), eg=18, bas=-4, e1=(41, 35.6), e2=(-14, 20), on=(8, 0), ar=(-9, 0), cn=(45, 29.6)); H = {}
H['bekle'] = [z0 | dict(k=(0, 23 - d * .7), eg=18 + d * 1.4, e1=(41, 35.6 - d * .4), e2=(-14, 20 - d), cn=(45 + (1.8, 0, -1.8, 0)[i], 29.6 - d * .3), ca=-90 + (8, 0, -8, 0)[i], tok=(-.7, .5, .7, -.5)[i], bas=-4 + d * 2.4, fn=(7, 0, -7, 0)[i], faz=i * 1.6, gz=(.12, .06, -.1, .06)[i]) for i, d in enumerate((0, .8, 1.6, .8))]
H['yuru'] = [z0 | adim(f, hiz=7, kal=4, boy=21.8, sek=1.8) | dict(eg=22 + don(2 * f, 1.6), bas=-7, e1=(41.4 + don(f, 1.4, 1.6), 35.4 + don(2 * f, 1)), e2=(-12 + don(f, 6, -1.6), 21), cn=(45 + don(f, 4, 1.2), 30.4 + don(2 * f, .8)), ca=-90 + don(f, 15, .8), tok=don(f, 1., -.6), fn=don(f, 14, 1), faz=f * 1.0472) for f in range(6)]
H |= agir_(z0, 1.21, vyukari=dict(e1=(28, 52), cn=(38, 56), ca=24, ks=2, ag_=1, gz=.5, fn=-16, tok=1), vorta=dict(e1=(30, 32), cn=(44, 28), ca=-52, ks=1, ag_=.7, fn=16), vasagi=dict(e1=(30, 20), cn=(40, 14.4), ca=-6, ks=1, ag_=.3, fn=10, gz=-.2),
           havada=[dict(yr=-50, e1=(10, 58), cn=(24, 66), ca=30, ks=2, ag_=1, gz=.6, fn=-24), dict(yr=-50, e1=(-10, 48), cn=(-6, 62), ca=80, ks=3, ag_=1, gz=.5, ipa=60)],
           sersem=[dict(k=(-3, 14.4), eg=36, bas=14, e1=(25, 6), e2=(12, 5), cn=(-34, 14.6), ca=184, cz=-12, ks=2, gz=-.5, ag_=.5, z2=2, tok=.2), dict(k=(-2.4, 13.6), eg=41, bas=24, e1=(25.4, 6), e2=(12, 5), cn=(-34, 14.6), ca=184, cz=-12, ks=2, gz=-.6, ag_=.7, z2=2, faz=2, tok=.3)],
           acik=[dict(e1=(-8, 58), cn=(-24, 66), ca=158, ks=1, e2=(-24, 26), ag_=1, gz=.6, cz=-4, fn=-20), dict(e1=(-18, 40), cn=(-30, 30), ca=-100, ks=1, e2=(-20, 16), cz=-4, ag_=.4, fn=-8)],
           yerde=dict(k=(12, 13), eg=-76, bas=-6, e1=(-2, 7), e2=(-16, 6), on=(30, 24), ar=(32, 12), ay=(76, 60), cn=(-34, 14.6), ca=176, cz=34, ks=3, ag_=.8, gz=.2, fn=-30))
H['olum'] = [z0 | dict(k=(-3, 23), eg=-6, bas=-20, e1=(12, 67), e2=(-16, 48), cn=(16, 78), ca=64, tok=1, ks=1, ag_=1.3, gz=.8, on=(10, 0), ar=(-10, 0), fn=-18, cz=40), z0 | dict(sn=1, k=(-2, 18), eg=12, bas=-10, e1=(16, 47), e2=(2, 49), cn=(3, 98), ca=-86, tok=-1, ks=-8, ag_=1.4, gz=.9, on=(12, 0), ar=(-11, 0), fn=20, cz=44, cs=1.25, hs=.9),
             z0 | dict(sn=2, k=(1, 5), eg=20, bas=24, e1=(30, 5), e2=(-24, 5), cn=(1, 56), ca=-91, tok=.4, ks=-20, ag_=.9, gz=.4, on=(17, 0), ar=(-17, 0), ay=(0, -50), cz=60, cs=1.5, hs=.5, ipa=50), z0 | dict(sn=3, ort=1, cn=(1, 39.4), ca=-88, faz=1, cs=1.5)]
H['cokus'] = [H['sersem'][1], z0 | dict(sn=1, k=(-2, 11), eg=56, bas=20, e1=(33, 5), e2=(19, 4), on=(9, 0), ar=(-14, 0), ay=(0, -60), cn=(-36, 14.6), ca=182, cz=-12, ks=2, gz=-.7, ag_=.6, z2=1), z0 | dict(sn=2, k=(-3, 8), eg=70, bas=16, e1=(40, 4), e2=(24, 3), on=(8, 0), ar=(-18, 0), ay=(0, -70), cn=(-38, 14.6), ca=180, cz=-12, ks=1, gz=-.8, ag_=.7, z2=1, fn=8), z0 | dict(sn=3, k=(-4, 6.4), eg=79, bas=12, e1=(43, 3), e2=(26, 3), on=(6, 0), ar=(-20, 0), ay=(0, -76), cn=(-39, 14.6), ca=180, cz=-12, ks=1, gz=-1, ag_=.7, z2=1)]
H['kukre'] = [z0 | dict(k=(-1, 17), eg=36, bas=16, e1=(24, 23), e2=(16, 17), cn=(38, 14.6), ca=-6, ks=4, gz=-.4, on=(11, 0), ar=(-11, 0), fn=10, z2=3), z0 | dict(k=(0, 24), eg=-4, bas=-20, e1=(18, 68), e2=(-26, 50), cn=(24, 76), ca=50, tok=-1.2, ag_=1.5, gz=.9, on=(11, 0), ar=(-11, 0), fn=-24, faz=1, ks=1), z0 | dict(k=(-1, 24.6), eg=-8, bas=-26, e1=(10, 70), e2=(-28, 54), cn=(4, 78), ca=128, tok=1.2, ag_=1.7, gz=1, on=(11, 0), ar=(-11, 0), fn=24, faz=3, ks=1)]
# çan: iki eliyle çanı kaldırır, ağzı yere bakar biçimde önüne çakar
h = z0 | dict(k=(-3, 24), eg=-8, bas=-4, iki=1, e1=(7, 66), e2=(-4, 65), cn=(3, 76), ca=96, on=(10, 0), ar=(-11, 0), ay=(12, 0), tok=-.6, ks=0, gz=.5, ag_=.4, fn=-14, cz=30); v = z0 | dict(k=(-2, 17), eg=40, bas=-14, iki=1, e1=(23, 31), e2=(14, 29), cn=(20, 27.4), ca=-90, on=(13, 0), ar=(-14, 0), ay=(0, -24), ic=1, tok=1, gz=1, ag_=1.2, fn=26, cz=30)
H['can'] = vur(z0, h, v, v | dict(k=(-1, 20), eg=28, bas=-6, e1=(24, 42), e2=(15, 40), cn=(22, 38), ca=-84, tok=-1, ag_=.6, gz=.4, fn=-10), dict(k=(-4, 24.8), eg=-12, e1=(5, 67), e2=(-6, 66), cn=(0, 77.4), ca=104, tok=.8, gz=.8, fn=-20))
# savur: çan arkadan alçaktan gelir, zincir boyunca uzar
h = z0 | dict(k=(-6, 21), eg=8, bas=-2, e1=(-18, 30), e2=(18, 30), cn=(-33, 24), ca=196, ks=1, on=(8, 0), ar=(-15, 0), ay=(8, 0), cz=34, tok=.4, fn=-14, gz=.3, z2=3); v = z0 | dict(k=(9, 19), eg=36, bas=-16, e1=(43, 32), e2=(-10, 26), cn=(60, 31), ca=0, on=(22, 0), ar=(-13, 0), ay=(0, -26), tok=.6, gz=.9, ag_=1, fn=26)
H['savur'] = vur(z0, h, v, v | dict(k=(9, 20), eg=26, bas=-8, e1=(38, 46), cn=(49, 58), ca=52, tok=-.6, ag_=.5, fn=-8), dict(k=(-7.6, 20), eg=4, e1=(-20, 31), cn=(-36, 27), ca=188, fn=-20, gz=.6, tok=-.4))
# ikili: zincir iki elde, çan başın üstünden iner
h = z0 | dict(k=(-5, 24), eg=-10, bas=-2, iki=1, e1=(2, 64), e2=(-10, 58), cn=(-17, 72), ca=150, ks=1, on=(9, 0), ar=(-12, 0), ay=(12, 0), cz=-4, tok=-.4, fn=-16, gz=.4); v = z0 | dict(k=(10, 18), eg=40, bas=-18, iki=1, e1=(41, 34), e2=(33, 34), cn=(57, 28), ca=-14, on=(23, 0), ar=(-13, 0), ay=(0, -28), tok=.8, gz=1, ag_=1.1, fn=26)
H['ikili'] = vur(z0, h, v, v | dict(k=(10, 17), eg=44, bas=-8, e1=(36, 20), e2=(28, 22), cn=(50, 14.6), ca=-4, tok=-.4, ag_=.6, fn=-6), dict(k=(-6.4, 23.6), eg=-13, e1=(-1, 64.6), e2=(-13, 58), cn=(-21, 70), ca=162, fn=-22, gz=.7, tok=.5))
# atla: çana biner, damga gibi üstünden iner; ipler yukarı savrulur
hv = dict(iki=1, on=(12, 24), ar=(-15, 20), ay=(-30, -60), yr=-50, zb=34, ca=-90, cz=30); h = z0 | dict(k=(-8, 45), eg=20, bas=-8, e1=(6, 38), e2=(-2, 37), cn=(2, 29), tok=.9, gz=.7, ag_=.8, ipa=-40, fn=-20, **hv); v = z0 | dict(k=(-7, 34), eg=44, bas=-20, e1=(6, 33), e2=(-3, 32), cn=(2, 27.4), tok=-1, gz=1, ag_=1.5, ipa=-150, fn=20, **(hv | dict(on=(15, 14), ar=(-18, 12), ay=(-10, -30))))
H['atla'] = [z0 | dict(k=(-6, 16), eg=30, bas=-10, e1=(21, 34), e2=(10, 34), iki=1, cn=(21, 28), ca=-90, on=(9, 0), ar=(-15, 0), ay=(0, -26), gz=-.1, fn=12), h, h | dict(k=(-9, 46), eg=12, bas=-14, e2=(-3, 38), on=(14, 27), ar=(-17, 23), tok=-.8, ipa=-160, gz=1, ag_=1.2, fn=10), v, v | dict(k=(-8, 38), eg=34, bas=-8, e1=(5, 35), e2=(-4, 34), tok=.8, ag_=.7, ipa=-60, gz=.5), z0 | dict(k=(-6, 20), eg=30, bas=-4, e1=(18, 34), e2=(8, 34), iki=1, cn=(16, 28), on=(10, 0), ar=(-14, 0), ay=(0, -20), tok=-.4, fn=10)]
TUR['zangoc'] = (zangoc, H, ('havada', ('atla', 1), ('atla', 2)))
# ============ BATIK MANASTIR ============
# --- Boğulmuş Başrahip: ayaksız, su dolu ağır cüppe yere su ipleriyle bağlı; ortadan yarılmış yüksek taç-külah, ıslak örtüye gömülü vitray maske, balık iğnesi kancalı uzun asa
def su_ipi(T, q, y1, r, z, faz=0., lag=0., kay=.16, iz_=1):   # düşen su ipi: dalgalanır, incelir, içinde parıltı akar, yere değince sıçrar
    n = max(2, int((q[1] - y1) / 4)); l = [(q[0] + lag * (i / n) ** 1.5 + .7 * math.sin(faz + i * 1.2), q[1] + (y1 - q[1]) * i / n) for i in range(n + 1)]
    for i in range(n): T.kapsul(l[i], l[i + 1], r * (1 - .4 * i / n), r * (1 - .4 * (i + 1) / n), 'su', z, kay=kay)
    for j in range(1 + n // 3): t = (faz * .19 + j / (1 + n // 3)) % 1 * n; i = min(n - 1, int(t)); c = lerp(l[i], l[i + 1], t - i); T.nokta(c[0], c[1], 'su', 3, z + r + 3, 1, 2)
    if iz_ and y1 < 3: c = l[-1]; [T.nokta(c[0] + x, y1 + y + 1, 'su', t, z + 8) for x, y, t in ((-2 - int(faz) % 2, 1, 2), (2 + int(faz * 1.7) % 2, 1 + int(faz) % 2, 3), (-1, 0, 2), (1, 0, 2))]
def golcuk(T, x, w, z=8., faz=0., h=2.6):   # yerde su birikintisi: yassı, açık halkalı
    T.elips((x, -.4), w, h, 'su', z, kay=-.2); g = T.grup - 1
    for i, u in enumerate((.86, .5)): v = u + .1 * math.sin(faz + i * 2); cizik(T, *[(x + w * v * math.cos(math.radians(a)), -.4 + h * v * math.sin(math.radians(a))) for a in range(0, 361, 30)], d=1, g=g)
def fiskir(T, q, l, z, faz=0.):   # kavisle sıçrayan su: (yatay hız, dikey hız, boy, yarıçap)
    for i, (vx, vy, n, r) in enumerate(l):
        c = [(q[0] + vx * t, q[1] + vy * t - .62 * t * t) for t in range(n + 1)]
        for j in range(n): c[j + 1][1] > -3 and T.kapsul(c[j], c[j + 1], r * (1 - .7 * j / n), r * (1 - .7 * (j + 1) / n), 'su', z, kay=.2)
        t = n + .5 + (faz + i) % 1.4; T.nokta(q[0] + vx * t, max(0, q[1] + vy * t - .62 * t * t), 'su', 3, z + 4, 2 if r > 1.4 else 1, 2)
def vitray(T, R, z, sn=0, eksik=()):   # beş cam parçalı yüz; araları kurşun. eksik: düşmüş parçalar
    plaka(T, [R(*q) for q in ((-3.4, 5.6), (2.8, 7.6), (8.8, 5.6), (10.6, -.6), (8.6, -7), (4, -11.6), (-.8, -8), (-4, -1))], 'gece', z, 1, 0)
    for i, (m, t, q, b) in enumerate((('kan', 2, ((-2.6, 5), (3, 6.4), (1.4, 1.4), (-3, -.6)), ((-1.8, 4), (1.8, 5))), ('kor', 2, ((4.4, 6.4), (8.2, 4.6), (9.4, 1.6), (2.8, .8)), ((5, 5.4), (7.4, 4.2))), ('cam', 2, ((-3, -2), (1.8, .2), (3, -3.4), (-.6, -7)), ((-2, -2.6), (1.2, -.8))),
                                          ('ruh', 1, ((3.4, -.4), (9.2, .2), (8, -5.6), (4.4, -4)), ((4.4, -1.2), (8, -.8))), ('lila', 2, ((.4, -7.2), (4, -5), (7.4, -6.8), (4, -10.4)), ((2, -7.4), (4.4, -6.4))))):
        if i in eksik: continue
        isikc(T, [R(*x) for x in q], m if sn < 3 else 'demir', ton_(t - sn) if sn < 3 else 1, z + 8); isik(T, *[R(*x) for x in b], m=m if sn < 3 else 'demir', t=ton_(3 - sn) if sn < 3 else 2, z=z + 8.2)
def basasa(T, S, z, sn=0, kr=0, faz=0.):   # uzun asa: ıslak tunç sap, kancası içe kıvrılan balık iğnesi; kr: kancada büyüyen ruh topu
    T.kapsul(S(-44), S(40), 1.6, 1.5, 'tunc', z); [T.elips(S(x), 2.3, 1.7, 'altin', z + .5, aci(S(0), S(1)) + 90) for x in (-24, 14, 34)]; T.kapsul(S(-46), S(-42), 1.9, 1.2, 'altin', z + .4); [T.elips(S(x, y), 1.4, 1.2, 'keten', z + .8) for x, y in ((-33, 1), (-30, -1.2), (23, 1.2), (25, 0))]
    c = [S(*q) for q in ((38, 0), (43, -.6), (49, .6), (53, 4.6), (54, 10), (51, 15.4), (45.6, 17), (41, 14.4), (40.4, 9.6), (43.6, 7.4))]
    for i in range(9): T.kapsul(c[i], c[i + 1], 2.3 - i * .13, 2.3 - (i + 1) * .13, 'altin', z + 1, kay=.08)
    T.cokgen([c[7], S(36, 17), S(41.6, 11)], 'altin', 2, z + 1.4); T.cokgen([S(48, -1), S(53.6, -6.4), S(52, 2.4)], 'altin', 3, z + .9)
    kr and sn < 3 and kure(T, S(47, 8.4), kr, 'ruh', z + 14, 4 if kr > 3.4 else 0)
def basrahip(p):
    T = Genis(420, 260, 170, 40); k, e, sn, F, fn = p['k'], p['eg'], p['sn'], p['faz'], p['fn']; G = yerel(k, -e); C, S_, A, B, L = 'abis', 'su', 'altin', 'keten', 'solgun'; o1, o2 = G(5, 16), G(-6, 17.4); S = silah_(p); yr = p['yr']
    for x, w in p['gol']: golcuk(T, x, w, -20, F)
    if p['bos']:   # ölüm: su boşalmış, cüppe yerde serili; külah iki parça, maske suda
        golcuk(T, 2, 48, -20, F, 3.4); u = yigin_(T, -33, 25, 15, C, 0, 9, .08, 1, 7); g = T.grup - 1; cizgi(T, *[(x, max(1, y * .42)) for x, y in u[1:-1]], m=A, t=2, z=6); cizgi(T, *[(x, max(0, y * .24)) for x, y in u[1:-1]], m=A, t=1, z=6); cizgi(T, (3, 14), (6, 8), (4, 2), (7, -1), m=A, t=2, z=6)
        T.cokgen([(5, 9), (8, 1), (18, -2), (12, 3)], S_, 1, 6.4); T.elips((-6, 13), 2.4, 2, A, 7); basasa(T, S, 12); M = yerel((33, 7.6), 28); vitray(T, M, 14, p['bos'] + 1, (3,))
        for q, a_, l in (((-24, 9), 58, ((-7, -3), (-8, 5), (-4, 14), (3, 20), (1, 12), (5, 8), (2, 3), (4, -2))), ((-4, 15), -24, ((-4, -3), (-1, 3), (-5, 8), (-1, 13), (4, 17), (7, 8), (6, -2)))): Q = yerel(q, a_); plaka(T, [Q(*x) for x in l], B, 9, 2, 2, .06); cizik(T, Q(-3, 9), Q(0, 3), g=T.grup - 1); cizgi(T, Q(-6, 0), Q(4, 0), m=A, t=2, z=10, kal=2)
        return T
    # arka kol
    tu = p['iki']; h2 = S(tu) if tu else p['e2']; d2, h2 = uzuv(T, o2, h2, 15, 15, (5.4, 4.4, 3.4), C, -10, 16 if tu else -7); yen(T, d2, h2, C, 17 if tu else -6, F + 2, yr, p['yt']); (yumruk(T, h2, p['sil'], 3, L, 30) if tu else pence(T, h2, aci(d2, h2), p['p2'], L, -1))
    # cüppe: su dolu torba; W(t, u) = etek üstünde nokta
    hx, hy = p['et']; a, b = G(-1, 19), G(0, 3); w = p['tor']; n = [a, lerp(a, b, .5), b, lerp(b, (hx, hy), .38), lerp(b, (hx, hy), .72), (hx, hy)]; n[3] = top(n[3], (-fn * .05, 0)); n[4] = top(n[4], (-fn * .04, 0)); gen = [13, 19, 24, 29 * w, 33 * w, 29 * w]
    def W(t, u):
        i = min(4, int(t * 5)); f = t * 5 - i; c = lerp(n[i], n[i + 1], f); q = aci(n[i], n[i + 1]) + 90; return top(c, yon(q, (gen[i] + (gen[i + 1] - gen[i]) * f) * u))
    T.kapsul(G(0, 2), G(-.6, 14), 11, 9.6, C, -4); u_ = kumas(T, n, gen, C, 2, (0, 1, 0, 1, 2, 1, 2, 1, 0), ((.06, 3), (.2, 1), (.34, 4), (.5, 1.4), (.66, 4), (.8, 2), (.94, 3)), g=.08)
    T.cokgen([W(.3, .16), W(.62, .1), W(1, .08), W(1, .33), W(.8, .37), W(.5, .3)], S_, 0, 8); g = T.grup - 1; T.cokgen([W(.62, .14), W(1, .12), W(1, .29), W(.8, .33)], S_, 1, 8.2)   # yırtmacın içinde duran su
    for i in range(4): t = 1 - ((F * .13 + i * .27) % 1) * .62; c = W(t, .22 + .06 * math.sin(i * 2.4 + F)); T.nokta(c[0], c[1], S_, 2 + i % 2, 12, 1 + (i == 1), 1 + (i == 1))
    for u in (.1, .345): cizgi(T, *[W(t, u + .03 * math.sin(t * 5) * (1 if u > .2 else -1)) for t in (.24, .4, .6, .8, 1)], m=A, t=2 if u < .2 else 1, z=9)
    cizgi(T, *[W(.93, x / 10 - .5) for x in range(11)], m=A, t=2, z=7); cizgi(T, *[W(.87, x / 10 - .5) for x in range(11)], m=A, t=1, z=7)
    for u in (-.36, -.16): c = W(.74, u); cizgi(T, top(c, (0, 4)), top(c, (0, -3)), m=A, t=1, z=7); cizgi(T, top(c, (-2, 1)), top(c, (2, 1)), m=A, t=1, z=7)   # işlemeli haçlar
    for i, (u, r) in enumerate(((-.42, 1.3), (-.2, 2.1), (.02, 1.3), (.21, 2.8), (.42, 1.6))):   # etekten yere inen su ipleri
        c = W(1, u); sn < 3 and c[1] > yr + 1.5 and su_ipi(T, top(c, (0, 1)), yr if yr > -9 else c[1] - 15 - 5 * (i % 3), r * p['sel'], -2 + (i % 2) * 4, F * 1.9 + i * 1.7, p['lag'] - (hx - k[0]) * .1 * 0)
    # pelerin yakası, tek taşlı toka
    plaka(T, [G(-12.6, 9), G(-12, 17), G(-6, 23.4), G(4, 23.4), G(10, 18), G(11.4, 10), G(5.4, 12), G(3, 6.4), G(-4, 11), G(-8, 6)], C, 13, 2.4, 1, .1); g = T.grup - 1; cizgi(T, G(-12.4, 10), G(-8, 7), G(-4, 12), G(3, 7.4), G(5.6, 13), G(11, 11), m=A, t=2, z=14); cizik(T, G(-8, 20), G(-7, 11), g=g); cizik(T, G(2, 21), G(1, 11), g=g); T.elips(G(6, 17), 2.4, 2.4, A, 18); T.nokta(*G(6, 17.6), S_, 3, 40)
    # baş: ıslak örtü, maske, yarık taç-külah
    R = yerel(G(3.4, 28), -e * .4 - p['bas']); a = aci(R(0, 0), R(1, 0)); T.kapsul(G(0, 18), R(-2, -4), 6, 6.4, B, 9, kay=-.12); T.elips(R(-.6, .4), 9, 9.6, B, 12, a, -.06); g = T.grup - 1; cizik(T, R(-8, 5), R(-6, -1), R(-7, -8), g=g); cizik(T, R(-5, 7), R(-4, 0), g=g)
    kumas(T, kiv_cizgi(R(-6, 0), -96 - e * .5 + fn * .5, 5, 4.6, 0, 6, F), [10, 11, 10.6, 9, 7, 5], B, 8, (0, 1, 2, 1), ((.12, 4), (.5, 2), (.86, 5)))
    vitray(T, R, 22, sn, p['kirik']); plaka(T, [R(*q) for q in ((-5, 7), (-6.6, -1), (-5, -8), (-.6, -12), (-1.6, -8), (-4, -1), (-2.6, 5.6))], B, 24, 1.4, 1, -.04)
    v = p['yarik']; Q1, Q2 = yerel(R(-9, 6), a + 5 * v), yerel(R(9.4, 6), a - 9 * v); T.cokgen([Q1(2, 0), Q1(3, 12), Q1(7, 19), Q2(-6, 15), Q2(-3, 10), Q2(-2, 0)], 'gece', 0, 19)   # tek külah, tepeden alta çatlamış; sağ yarısı kaymış
    plaka(T, [Q1(*q) for q in ((-.6, -1), (-2.6, 7), (-.4, 15), (4, 21), (8.6, 26), (8, 20), (5.6, 17), (8.8, 13), (6.4, 9), (9.4, 5), (8, -.6))], B, 25, 2.2, 2, .02); g = T.grup - 1; cizik(T, Q1(.6, 14), Q1(2, 8), Q1(1, 3), g=g); cizgi(T, Q1(4, 3), Q1(4, 17), m=A, t=1, z=26); cizgi(T, Q1(.4, 10), Q1(6, 10), m=A, t=1, z=26)
    plaka(T, [Q2(*q) for q in ((.6, -.6), (2.4, 6), (1, 13), (-3, 18), (-6.4, 22), (-6.6, 17), (-9, 14), (-5.8, 10), (-8.4, 6), (-6.6, -.6))], B, 25.4, 2, 2, .1); g = T.grup - 1; cizik(T, Q2(-1.6, 14), Q2(-3, 9), Q2(-2, 4), g=g); cizik(T, Q2(-7, 13), Q2(-3, 12), g=g)
    plaka(T, [R(-9.8, 3.6), R(-9.8, 7), R(0, 9.8), R(9.6, 7.6), R(9.8, 4.4), R(0, 6.4)], A, 28, 1.2, 2, .06); g = T.grup - 1; [cizik(T, R(x, 9), R(x, 4), g=g) for x in (-6, -2, 6)]; T.elips(R(2.4, 7.8), 1.9, 1.9, S_, 30, kay=.2)
    if sn < 3:   # maskenin altından ve külahın yarığından akan su
        for x, l, r in ((1, 13, 1.1), (4.4, 17, 1.6), (6.6, 9, .9)): c = R(x, -10 + (x > 5) * 2); su_ipi(T, c, max(yr, c[1] - l * p['sel'] ** .5), r, 24.6, F * 2.1 + x, p['lag'] * .3, iz_=0)
        p['fis'] and fiskir(T, R(.4, 19), [(vx * p['fis'], vy * p['fis'] ** .5, n_, r) for vx, vy, n_, r in ((-2.4, 4.6, 11, 2.4), (-1.1, 5.8, 12, 2.9), (.5, 6.2, 12, 3.1), (2, 5, 11, 2.5), (3.4, 3.6, 10, 1.9), (-3.7, 3.2, 10, 1.8))], 21, F)
    basasa(T, S, 23, sn, p['kr'], F)
    # ön kol
    d1, h = uzuv(T, o1, p['e1'], 15, 15, (5.8, 4.6, 3.6), C, 19, 29); yen(T, d1, h, C, 31, F, yr, p['yt']); T.elips(top(o1, (-.6, .8)), 6.6, 5.4, C, 22, -20 - e); g = T.grup - 1; cizik(T, top(o1, (-5, -2)), top(o1, (0, -4)), top(o1, (5, -2.6)), g=g)
    if p['acel']: pence(T, h, aci(d1, h), p['acel'], L, 36)
    else: yumruk(T, h, p['sil'] if not p['dus'] else aci(d1, h) + 90, 3.2, L, 36)
    cozul(T, p['coz'], 5); return T
def yen(T, d, h, m, z, faz=0., yr=1.4, su=1):   # ıslak geniş yen: yerçekimi tarafına sarkar, ağzından su damlar
    a = aci(d, h); y = 1 if math.cos(math.radians(a)) >= 0 else -1; U = yerel(d, a); s = abs(math.cos(math.radians(a))); L = math.dist(d, h); v = 4 + 8.4 * s
    plaka(T, [U(-2, 4.4 * y), U(L * .5, 4.8 * y), U(L - 1.4, 5 * y), U(L - .6, -4 * y), U(L - 1.4, (-4 - v) * y), U(L * .62, (-4.4 - v * .5) * y), U(1, -4.6 * y)], m, z, 2, 1, .06); g = T.grup - 1; cizik(T, U(L * .3, 3 * y), U(L * .74, (-4 - v * .5) * y), g=g); cizgi(T, U(L - 1.2, 5 * y), U(L - .4, -4 * y), U(L - 1.2, (-4 - v) * y), m='altin', t=2, z=z + 1)
    if su: c = U(L - 1.6, (-4 - v) * y); c[1] > yr + 3 and su_ipi(T, c, max(yr, c[1] - 10 - 16 * su), 1.1 * su ** .5, z - 1, faz * 1.7, iz_=0)
_ba = dict(faz=0, et=(0, 13), tor=1., yr=0, sel=1., lag=0, gol=(), kr=0, p2=14, acel=0, kirik=(), yarik=1., fis=0, bos=0, coz=0, dus=None, yt=1.)
BA_ = lambda **q: I_(**q) | _ba | {a: v for a, v in q.items() if a in _ba}; KES.update(('gol', 'kirik', 'yr', 'acel', 'fis', 'coz'))
ba0 = BA_(k=(0, 39), eg=4, e1=(25, 46), e2=(-15, 36), sil=86, bas=2); H = {}
H['bekle'] = [ba0 | dict(k=(0, 39 + d), eg=4 + d * .5, e1=(25, 46 + d * .5), e2=(-15 - d * .6, 36 + d * 1.2), sil=86 - d, bas=2 + d * 1.6, et=(0, 13 + d * .7), fn=(8, 0, -8, 0)[i], faz=i * 1.55, tor=1 + (0, .03, .07, .03)[i]) for i, d in enumerate((0, .9, 1.8, .9))]
H['yuru'] = [ba0 | dict(k=(2, 39.6 + don(2 * f, 1.4)), eg=12 + don(2 * f, 1.4), bas=-3, e1=(27 + don(f, 3), 46 + don(f, 2, 1.6)), e2=(-13 + don(f, 3), 34), sil=80 + don(f, 5, .6), et=(-5 + don(f, 3), 13 + don(2 * f, 1, 1)), lag=-7, fn=don(f, 14, 1), faz=f * 1.0472) for f in range(6)]
H |= dict(
    vyukari=[ba0 | dict(k=(-4, 41), eg=-16, bas=-24, e1=(20, 62), e2=(-22, 50), sil=66, et=(3, 14), fis=.6, sel=1.2, fn=-14, faz=1)], vorta=[ba0 | dict(k=(-6, 36), eg=26, bas=10, e1=(20, 42), e2=(16, 38), sil=70, et=(4, 12), sel=1.5, tor=1.1, fn=16, faz=2)], vasagi=[ba0 | dict(k=(-2, 29), eg=38, bas=22, e1=(27, 30), e2=(6, 20), sil=52, et=(-3, 9), tor=1.12, sel=1.5, faz=3)],
    havada=[ba0 | dict(yr=-60, k=(-3, 36), eg=-44, bas=-22, e1=(4, 68), e2=(-30, 48), sil=62, et=(16, 19), sel=1.2, lag=4, fn=-10, faz=1), ba0 | dict(yr=-60, k=(-2, 32), eg=-68, bas=-16, e1=(-8, 62), e2=(-34, 34), sil=96, et=(24, 24), sel=1.2, lag=2, faz=2)],
    sersem=[ba0 | dict(sn=1, k=(-3, 21), eg=38, bas=20, e1=(24, 6), e2=(11, 5), acel=24, p2=22, dus=(20, 2.4, 178, .4), et=(-8, 2), tor=1.28, yt=.5, gol=((4, 40),), faz=1), ba0 | dict(sn=1, k=(-2.4, 20), eg=43, bas=30, e1=(24.6, 5.6), e2=(11.4, 4.6), acel=20, p2=18, dus=(20, 2.4, 178, .4), et=(-8, 2), tor=1.32, yt=.5, gol=((4, 42),), faz=2.6)],
    acik=[ba0 | dict(k=(-5, 40), eg=-22, bas=-18, e1=(-10, 64), sil=128, e2=(-27, 44), p2=26, et=(6, 14), sel=1.3, fis=.5, fn=-18, faz=1), ba0 | dict(k=(-4, 37), eg=-12, bas=6, e1=(-16, 47), sil=160, e2=(-22, 29), et=(5, 12), sel=1.2, fn=-10, faz=2.4)],
    yerde=[ba0 | dict(sn=1, k=(4, 10), eg=-80, bas=-10, e1=(-20, 7), dus=(-20, 3, 176, .4), e2=(-32, 6), acel=20, et=(33, 5), tor=.72, yt=.3, gol=((2, 44),), faz=1)],
    olum=[ba0 | dict(k=(-3, 42), eg=-18, bas=-30, e1=(16, 66), sil=70, e2=(-27, 58), p2=34, et=(4, 14), tor=1.4, sel=1.9, fis=1.15, yarik=1.9, fn=-10, faz=1), ba0 | dict(sn=1, k=(-2, 32), eg=16, bas=16, e1=(22, 28), dus=(32, 24, 58, 1), e2=(-19, 26), acel=26, p2=26, kirik=(3,), et=(0, 7), tor=1.05, sel=2.4, fis=.6, yarik=2.6, gol=((2, 30),), faz=2),
          ba0 | dict(sn=2, k=(-2, 17), eg=34, bas=28, e1=(20, 7), dus=(18, 5, 14, .7), e2=(-15, 7), acel=22, p2=20, kirik=(3, 4), et=(-6, 1), tor=1., yt=0, sel=1.6, yarik=3.4, gol=((2, 42),), faz=3), ba0 | dict(bos=1, dus=(14, 3, 4, .4), faz=4)],
    kukre=[ba0 | dict(k=(-1, 31), eg=32, bas=24, e1=(18, 40), sil=98, e2=(12, 48), p2=20, et=(-3, 8), tor=1.18, sel=.5, fn=8, faz=0), ba0 | dict(k=(0, 43), eg=-12, bas=-22, e1=(29, 58), sil=74, e2=(-30, 56), p2=32, et=(2, 16), tor=1.12, sel=1.5, fis=1., yarik=1.8, fn=-12, faz=1, gol=((0, 30),)), ba0 | dict(k=(0, 44), eg=-15, bas=-26, e1=(30, 60), sil=70, e2=(-31, 60), p2=38, et=(2, 17), tor=1.06, sel=1.8, fis=1.25, yarik=2.2, fn=12, faz=2.6, gol=((0, 38),))])
H['cokus'] = [H['sersem'][1], ba0 | dict(sn=1, k=(-3, 15), eg=54, bas=26, e1=(29, 4), e2=(18, 4), acel=20, p2=18, dus=(20, 2.4, 178, .4), et=(-14, 2), tor=1.1, yt=.2, gol=((2, 43),), faz=3), ba0 | dict(sn=2, k=(-4, 11), eg=68, bas=18, e1=(33, 4), e2=(24, 3), acel=18, p2=16, dus=(20, 2.4, 178, .4), kirik=(3,), et=(-20, 1), tor=.9, yt=0, gol=((0, 46),), faz=4), ba0 | dict(bos=1, dus=(20, 2.4, 178, .4), faz=5)]
# asa: kanca omuz üstünden gelir, iki elle uzanır
h = ba0 | dict(k=(-6, 40), eg=-12, bas=-2, e1=(-12, 54), sil=152, e2=(17, 48), p2=18, et=(3, 13), fn=-14, lag=4, faz=1); v = ba0 | dict(k=(9, 34), eg=28, bas=-14, e1=(38, 34), sil=-3, iki=-17, et=(-5, 12), lag=-9, fn=22, sel=1.3, faz=2)
H['asa'] = vur(ba0, h, v, v | dict(k=(9, 32), eg=33, e1=(32, 24), sil=-30, bas=-4, lag=6, fn=-6, faz=3), dict(k=(-7.4, 39.4), eg=-15, e1=(-15, 54), sil=159, fn=-20, faz=2.6))
# dalga: asayı iki eliyle kaldırıp dibini yere vurur
h = ba0 | dict(k=(-2, 43), eg=-8, bas=-4, e1=(14, 68), sil=90, iki=-17, et=(1, 17), fn=-10, sel=.7, tor=1.1, faz=1); v = ba0 | dict(k=(3, 30), eg=28, bas=-6, e1=(28, 45), sil=90, iki=-14, et=(-3, 7), tor=1.2, sel=1.8, fn=16, gol=((26, 26),), faz=2)
H['dalga'] = vur(ba0, h, v, v | dict(k=(3, 32), eg=22, bas=0, sel=1.3, tor=1.08, gol=((26, 36),), fn=-8, faz=3.4), dict(k=(-3, 44.4), eg=-11, e1=(13, 72), sil=93, fn=-14, bas=-8, faz=2.4))
# buz: boş eli göğe açar, sonra emri yere indirir
h = ba0 | dict(k=(-3, 42), eg=-10, bas=-10, e1=(27, 50), sil=78, e2=(-23, 85), p2=30, et=(2, 15), fn=-10, faz=1, yt=.4); v = ba0 | dict(k=(5, 34), eg=26, bas=-12, e1=(18, 42), sil=104, e2=(35, 34), p2=34, et=(-4, 11), fn=18, sel=1.4, lag=-6, faz=2)
H['buz'] = vur(ba0, h, v, v | dict(k=(5, 33), eg=30, e2=(31, 26), p2=22, bas=-2, lag=3, fn=-6, faz=3), dict(k=(-3.6, 43), eg=-13, e2=(-25, 85.6), p2=42, bas=-13, fn=-16, faz=2.6))
# kaybol: suya çöker, arkadan su sütunuyla yükselir
h = ba0 | dict(k=(-4, 41), eg=-12, bas=-6, e1=(-4, 66), sil=132, e2=(-24, 42), p2=28, et=(2, 14), sel=2.2, fis=.8, gol=((0, 30),), fn=-12, faz=1); v = ba0 | dict(k=(8, 33), eg=32, bas=-16, e1=(34, 34), sil=-6, iki=-17, et=(-5, 11), sel=1.4, lag=-8, fn=22, faz=2)
H['kaybol'] = [ba0 | dict(k=(0, 9), eg=6, bas=20, e1=(15, 22), sil=90, e2=(-12, 14), p2=20, et=(0, -14), tor=1.1, sel=.2, yt=0, gol=((0, 36),), faz=2), h | dict(k=(-2, 24), eg=-4, e1=(4, 48), sil=112, e2=(-22, 30), et=(0, 0), tor=.95, gol=((0, 36),)), h | dict(k=(-5, 42), eg=-15, e1=(-7, 67), sil=140, sel=1.6, fis=.4, faz=2.6), v, v | dict(k=(8, 32), eg=36, e1=(29, 23), sil=-32, bas=-4, lag=5, fn=-6, faz=3), ara(v, ba0, .5)]
# top: kancasında ruh ışığı toplar, asayı uzatıp bırakır
h = ba0 | dict(k=(-5, 40), eg=-10, bas=0, e1=(-2, 50), sil=74, iki=-17, et=(2, 14), kr=4.4, fn=-12, faz=1); v = ba0 | dict(k=(6, 35), eg=22, bas=-14, e1=(31, 45), sil=22, iki=-17, et=(-4, 12), fn=18, lag=-6, sel=1.2, faz=2)
H['top'] = vur(ba0, h, v, v | dict(k=(5, 36), eg=16, e1=(28, 44), sil=30, bas=-6, lag=3, fn=-6, faz=3), dict(k=(-6, 39.4), eg=-13, e1=(-4, 50), sil=80, kr=6.2, fn=-16, faz=2.6)); H['top'][0] |= dict(kr=2.2)
# asaikili: alçaktan, ters elle biçer; üç kez
h = ba0 | dict(k=(-5, 35), eg=10, bas=-6, e1=(-17, 32), sil=196, ag=-1, e2=(17, 40), p2=20, et=(1, 11), fn=-12, lag=3, faz=1); v = ba0 | dict(k=(9, 34), eg=24, bas=-10, e1=(37, 36), sil=2, ag=-1, iki=-17, et=(-5, 12), lag=-9, fn=20, sel=1.3, faz=2)
H['asaikili'] = vur(ba0, h, v, v | dict(k=(8, 38), eg=8, e1=(29, 54), sil=54, bas=0, lag=5, fn=-10, faz=3), dict(k=(-6.4, 34), eg=8, e1=(-20, 33), sil=189, fn=-18, faz=2.6)); H['asaikili'][5] |= dict(ag=1, sil=70)
TUR['basrahip'] = (basrahip, H, ('havada',))
# ============ KANLI AVLU ============
# --- Celladın Gölgesi: geniş omuzlu, kenarları duman duman sökülen kapkara cellat; başlığında tek yatay yarık. Katı ve parlak olan yalnız elleri, ilmekli ipi ve dev baltası
def balta_(T, S, z, y=1.):   # dev cellat baltası: hilal ağız, arkada kanca diken; y: yassılık (yerde yatarken)
    T.kapsul(S(-19), S(40), 1.9, 1.8, 'ahsap', z); [cizik(T, S(x, -2), S(x + 2.6, 2)) for x in (-13, -5, 9, 17)]; T.kapsul(S(-21), S(-18), 2.7, 2.3, 'demir', z + .4)
    for x in (4, 22, 25.4): T.kapsul(S(x, -2 * y), S(x + .4, 2 * y), 1.2, 1.2, 'demir', z + .5)
    plaka(T, [S(a, b * y) for a, b in ((28, -1), (26.6, -6), (21, -11.6), (31, -9), (38, -6), (39.4, -1))], 'demir', z + .6, 1.8, 2, .1)
    v = ((27.4, 1), (28, 7), (25, 13), (17, 19), (19.6, 24), (26, 27.6), (34, 29.4), (42, 28.4), (49, 24), (52.6, 17.4), (45, 14), (41, 8), (40, 1)); plaka(T, [S(a, b * y) for a, b in v], 'celik', z + 1, 2.4, 1, .1); g = T.grup - 1
    leke(T, [S(a, b * y) for a, b in ((15, 18), (18, 26), (34, 32), (50, 27), (55, 17), (50, 16.4), (46, 21), (40, 24.6), (33, 25.2), (25, 23.4), (20, 19))], 1, g); cizik(T, *[S(a, b * y) for a, b in ((20, 19), (25, 23), (33, 25), (40, 24.4), (46, 21), (50, 16.4))], d=-1, g=g)
    cizik(T, S(30, 29 * y), S(31, 25.4 * y), d=-2, g=g); cizik(T, S(43, 28 * y), S(42, 24 * y), S(40, 22 * y), d=-2, g=g); cizik(T, S(33, 8 * y), S(33.6, 17 * y), d=-1, g=g); cizik(T, S(30.6, 13 * y), S(36.6, 12.4 * y), d=-1, g=g)
    plaka(T, [S(26.6, -2.8 * y), S(26.6, 3.4 * y), S(41, 3.4 * y), S(41, -2.8 * y)], 'demir', z + 1.6, 1.4, 2, .1); [T.nokta(*S(x, .4 * y), 'celik', 3, z + 6) for x in (30, 37)]
def ilmek(T, q, a, b, r, z, faz=0., yer=1.4, dal=5.):   # ucunda asma ilmeği sallanan ip: halat, sarmal düğüm, halka
    n = max(2, int(b / 3)); l = [(x, max(yer, y)) for x, y in kiv_cizgi(q, a, n, b / n, 0, dal, faz, .8)]
    for i in range(n): T.kapsul(l[i], l[i + 1], 1.25, 1.25, 'saman', z); cizik(T, top(l[i], (-1.4, .4)), top(l[i], (1.4, 2)))
    d = aci(l[-2], l[-1]); D_ = sap(l[-1], d); T.kapsul(D_(-1), D_(6.4), 2.5, 2.3, 'saman', z + .6); g = T.grup - 1; [cizik(T, D_(x, -3), D_(x + 1, 3), g=g) for x in (0, 2.4, 4.8)]; c = D_(6 + r * 1.2); c = (c[0], max(yer + r * .8 if abs(math.sin(math.radians(d))) < .4 else yer + r * 1.1, c[1])); halka(T, c, r * 1.3, r, 1.9, 'saman', z + .3, d); return c
def dil(T, q, a, boy, gen, z, faz=0., m='golge', t=1, kiv=0., dal=16., yer=-99):   # tek duman dili: ucu kıvrılıp incelir
    n = max(3, int(boy / 4)); l = [(x, max(yer, y)) for x, y in kiv_cizgi(q, a, n, boy / n, kiv, dal, faz, .9)]; T.serit(l, [gen * (1 - (i / n) ** 1.5) + .5 for i in range(n + 1)], m, z, (max(0, t - 1), t), .01)
def golge(p):
    T = Genis(420, 250, 170, 42); k, e, sn, F, fn, du, dl = p['k'], p['eg'], p['sn'], p['faz'], p['fn'], p['du'], p['dl']; G = yerel(k, -e); M, E = 'golge', 'solgun'; o1, o2 = G(3, 20), G(-7, 21.4); S0 = silah_(p); S = lambda x, y=0: S0(x - p['kav'], y); tu = p['iki']; yr = p['yr']
    if p['bos']:   # ölüm: gölge söner; toprağa saplı balta, sapında ilmek, yerde iki eldiven
        T.elips((0, 0), 40, 2.6, M, -20, kay=-.3); [dil(T, (x, 1), a, b * dl, 6, -18, F + x, t=1 + (i == 1)) for i, (x, a, b) in enumerate(((-26, 104, 13), (-8, 84, 19), (20, 96, 11)))]; balta_(T, S, 10); T.elips((-24, 3), 5, 3.4, E, 6, 12); g = T.grup - 1; [cizik(T, (-24 + x, 0), (-23 + x, 6), g=g) for x in (0, 2.4, 4.6)]; T.elips((-14, 2.4), 4.6, 2.8, E, 7, -20); ilmek(T, p['il'], p['ia'], p['ib'], 7, 16, F); return T
    # bacaklar ve sırt dumanı
    n = bacaklar(T, p, 13.2, 6, M, None, M, 4.8, -1, 8, 4.4, z=(1, -14), ku=4.4)
    for (a, b, c), z, i in zip(n, (.4, -15), (0, 1)): dil(T, top(c, (-2, 1)), du * .4 + 104, 15 * dl, 7, z, F * 1.4 + i * 2, t=1, yer=yr); dil(T, top(b, (-3, 0)), du * .7 + 46, 12 * dl, 6, z - .2, F * 1.2 + i * 3 + 1, t=2, yer=yr)
    for i, (x, y, b, g, t) in enumerate(((-11, 23, 25, 11, 1), (-13, 17, 36, 12, 2), (-12, 10, 33, 11, 1), (-10, 3, 28, 10, 2), (-8, -3, 20, 9, 1))): dil(T, G(x, y), du + (i - 2) * 9 + fn * .4, b * dl, g, -16 + i * .1, F + i * 1.7, t=t, kiv=-1.4, yer=yr)
    # arka kol
    h2 = S(tu) if tu else p['e2']; d2, h2 = uzuv(T, o2, h2, 15, 15.4, (7.4, 6, 5.2), M, -10, 14 if tu else -7); dil(T, d2, du + 10, 15 * dl, 7, -11, F + 4, t=2); el_(T, d2, h2, p['sil'] if tu else aci(d2, h2) + 90, E, 30 if tu else -2)
    # gövde: geniş sırt, dar bel, yırtık etek dumanı
    T.kapsul(G(0, 0), G(0, 9), 9.6, 11, M, -3, kay=-.16); T.elips(G(-2, 18), 17.4, 11, M, -1, -e, -.14); T.elips(G(5, 15), 9, 8, M, 3, -e - 10, -.2); g = T.grup - 1; cizik(T, G(8, 17), G(6, 10), d=1, g=g)
    for i, (x, b, t) in enumerate(((-10, 17, 1), (-5.4, 23, 2), (0, 18, 1), (5, 24, 2), (9.6, 15, 1))): dil(T, G(x, 1), -92 - e * .5 + (x * 1.2) - fn * .5, b * (.7 + .3 * dl), 9.6, 5 + i % 2, F * 1.1 + i * 1.3, t=t, dal=9, yer=yr)
    # göğsünden dolanan ip, belinde kangal
    if p['ipli']:
        l = [G(*q) for q in ((-9, 25), (-3, 20), (3.4, 13), (8, 5.6), (9.6, 1))]; [T.kapsul(a, b, 1.6, 1.6, 'saman', 12) for a, b in zip(l, l[1:])]; g = T.grup - 4; [cizik(T, top(lerp(a, b, t), (-1.6, -.6)), top(lerp(a, b, t), (1.6, 1.4)), g=g) for a, b in zip(l, l[1:]) for t in (.15, .6)]
        T.kapsul(G(-10, 3.4), G(10.6, 1.4), 1.8, 1.8, 'saman', 12.4); g = T.grup - 1; [cizik(T, G(x, 5), G(x + 2, 0), g=g) for x in range(-9, 11, 3)]
    # başlık: omuzlara dökülen sivri külah, tek yarık
    R = yerel(G(5.4, 29), -e * .45 - p['bas'], 1.08); a = aci(R(0, 0), R(1, 0)); plaka(T, [R(*q) for q in ((-10, -4), (-14, -11), (-8.6, -9), (-6, -14), (-1.6, -9.6), (2.6, -14.6), (5, -9), (10.4, -11.4), (8.6, -4))], M, 14, 2, 1, -.1)
    plaka(T, [R(*q) for q in ((-8.6, -7), (-9.4, 1), (-7.4, 8), (-3, 13), (-6.4, 19), (1, 15), (6.4, 9.4), (9.4, 3), (10, -2), (8, -8), (2, -10))], M, 18, 2.6, 1, -.04); g = T.grup - 1; cizik(T, R(-3, 12), R(-1, 6), R(-3, 0), d=1, g=g); cizik(T, R(3, 12), R(5, 6), d=-1, g=g); dil(T, R(-4.4, 17), a + 150 + fn * .4, 13 * dl ** .5, 6, 17.4, F * 1.3, t=2)
    T.cokgen([R(-2.6, 2.6), R(9.8, 2.2), R(9.8, -.8), R(-1.6, -.2)], 'gece', 0, 21)
    if sn < 3: w = p['ya']; l = (R(-1, 1.1), R(9.6, .8)); w > .9 and isik(T, R(1.6, 2), R(8.6, 1.8), m='lila', t=ton_(w - sn), z=60); isik(T, *l, m='lila', t=ton_(3 - sn), z=61); isik(T, R(-2.4, 1.2), l[0], m='lila', t=ton_(1 - sn), z=61); w < .6 and isik(T, lerp(*l, .6), l[1], m='lila', t=ton_(2 - sn), z=62)
    y = (T.m == AD.index(M)) & (T.t > 1); T.t[y] -= 1; cozul(T, p['coz'], 7, 24., 3, .8)   # gövde karanlık kalır; yalnız gölge çözülür: balta, eller, ip katı
    if p['coz'] > .25:
        d2 and el_(T, d2, h2, p['sil'] if tu else aci(d2, h2) + 90, E, 30 if tu else -2)
    if p['kol_'] or p['coz'] < .7:
        T.elips(top(o1, (-1, 1)), 8, 6.8, M, 22, -18 - e * .6, -.3); g = T.grup - 1; cizik(T, top(o1, (-6, -3)), top(o1, (0, -5)), top(o1, (6, -3)), g=g); d1, h = uzuv(T, o1, p['e1'], 15, 15.4, (7.4, 6, 5), M, 21, 27); dil(T, d1, du - 6, 14 * dl, 7, 20.6, F + 2, t=2); dil(T, top(o1, (-4, 4)), du - 22, 15 * dl, 8, 21, F + 3, t=1)
    else: d1, h = ik(o1, p['e1'], 15, 15.4, -1)
    not p['dus'] and balta_(T, S, 24)
    el_(T, d1, h, p['sil'] if not p['dus'] and not p['bosel'] else aci(d1, h) + 90, E, 36)
    p['dus'] and balta_(T, S, 24)
    if p['ib']: c = p['il'] if isinstance(p['il'], tuple) else (h2 if p['il'] == 2 else G(-9, 2)); ilmek(T, c, p['ia'] + 6 * math.sin(F * 1.57), p['ib'], p['ir'], 13 if p['il'] == 0 else (3 if not tu else 32), F * 1.2, yr if yr > -9 else -60)
    d = T.m >= 0; q = T.m == AD.index(M); k = lambda y, x: ~np.roll(d, (y, x), (0, 1)); y = q & (k(1, 0) | k(0, -1) & k(1, -1)) & (T.t < 2) & (T.Y > 3); T.t[y] = 2; y = q & k(0, 1) & ~k(1, 0) & (T.Y > 3) & (T.t < 2) & (T.z < 16); T.t[y] = 2; return T   # ışığa bakan kenar mor yanar: kara gövde kara zeminde de seçilir
def el_(T, d, h, a, m, z):   # gölgeden çıkan katı el: bileğinde ip sargısı, duman kol ağzı
    b = aci(d, h); q = yerel(h, b); T.kapsul(q(-6.4, 0), q(-3, 0), 3.6, 3.8, m, z - 1); g = T.grup - 1; T.kapsul(q(-6.8, -3.4), q(-6.2, 3.4), 1.5, 1.5, 'saman', z + 1.4); T.kapsul(q(-4.4, -3.6), q(-4, 3.6), 1.3, 1.3, 'saman', z + 1.2); yumruk(T, h, a, 4.8, m, z)
_go = dict(faz=0, du=158, dl=1., bos=0, ipli=1, il=0, ia=-90, ib=9, ir=5.4, dus=None, ya=1., coz=0, yr=1., kav=0, kol_=0, bosel=0)
GO = lambda **q: I_(**q) | _go | {a: v for a, v in q.items() if a in _go}; KES.update(('bos', 'ipli', 'il', 'coz', 'yr', 'kol_', 'bosel'))
go0 = GO(k=(0, 27), eg=10, e1=(16, 42), sil=134, ag=-1, e2=(27, 40), on=(9, 0), ar=(-9, 0), bas=2, il=2, ib=12, ir=6.4); H = {}
H['bekle'] = [go0 | dict(k=(0, 27 - d * .7), eg=10 + d * 1.2, e1=(16, 42 - d * .6), e2=(27, 40 - d * .5), sil=134 + d, bas=2 + d * 2, fn=(10, 0, -10, 0)[i], faz=i * 1.57, dl=(1, 1.06, 1.14, 1.06)[i], ya=(1, .7, .4, .7)[i], ia=-90 + (10, 0, -10, 0)[i]) for i, d in enumerate((0, .8, 1.6, .8))]
H['yuru'] = [go0 | adim(f, hiz=10, kal=4.4, boy=25.6, sek=1.8) | dict(eg=16 + don(2 * f, 1.6), bas=-3, e1=(17 + don(f, 1.6, 1.6), 41.6 + don(2 * f, .8)), e2=(26 + don(f, 3, -1.6), 39), sil=137 + don(2 * f, 2), du=172 + don(f, 4), dl=1.2 + don(2 * f, .1), fn=don(f, 10, 1), faz=f * 1.0472, ia=-96 + don(f, 16, .6)) for f in range(6)]
b_ = dict(il=0, ib=9, ir=5.4)   # ilmek belde
H |= agir_(go0, 1.42, vyukari=dict(e1=(14, 52), sil=70, ag=1, e2=(-18, 42), du=205, dl=1.2, ib=10, ia=-60, ya=1.3), vorta=dict(e1=(18, 32), sil=42, ag=1, e2=(10, 28), du=196, dl=1.3, ia=-60), vasagi=dict(e1=(21, 24), sil=20, ag=1, du=120, dl=1.2, e2=(6, 14), ia=-100),
           havada=[dict(yr=-60, e1=(-2, 54), sil=96, ag=1, du=235, dl=1.4, **b_), dict(yr=-60, e1=(-16, 42), sil=140, ag=1, du=262, dl=1.4, **b_)],
           sersem=[dict(k=(-3, 16), eg=40, bas=16, e1=(23, 8), e2=(8, 6), bosel=1, ag=-1, dus=(27, 2.4, 2, .6), du=104, dl=.62, ya=.2, ib=0), dict(k=(-2.4, 15), eg=45, bas=26, e1=(23.4, 7.4), e2=(8, 5.6), bosel=1, ag=-1, dus=(27, 2.4, 2, .6), du=98, dl=.55, ya=.2, ib=0, faz=2)],
           acik=[dict(e1=(-9, 54), sil=122, ag=1, e2=(-24, 36), du=212, dl=1.2, ib=10, ia=-130, ya=1.3), dict(e1=(-19, 38), sil=168, ag=1, e2=(-19, 20), du=190, ia=-90)],
           yerde=dict(k=(6, 9), e1=(-22, 6), e2=(-30, 5), bosel=1, ag=1, dus=(-34, 2.4, 178, .6), du=80, dl=.7, ya=.3, ib=0))
H['olum'] = [go0 | dict(k=(-3, 27), eg=-16, bas=-24, e1=(15, 62), sil=62, ag=1, e2=(-26, 52), on=(9, 0), ar=(-10, 0), du=120, dl=1.8, ya=1.6, coz=.12, faz=1, ib=10, ia=-110), go0 | dict(sn=1, k=(-2, 22), eg=12, bas=14, e1=(19, 30), bosel=1, dus=(37, 48, -84, 1), e2=(-20, 28), on=(11, 0), ar=(-12, 0), ay=(0, -40), du=104, dl=2.1, coz=.4, faz=2, il=(37, 49), ib=7, ia=-60),
             go0 | dict(sn=2, k=(-3, 15), eg=26, bas=20, e1=(12, 15), kol_=0, bosel=1, dus=(38, 45, -86, 1), e2=(-20, 12), on=(11, 0), ar=(-13, 0), ay=(0, -50), du=94, dl=2.2, coz=.78, faz=3, il=(38, 47), ib=8, ia=-104, ipli=0), go0 | dict(bos=1, dus=(38, 45, -86, 1), faz=4, dl=1, il=(38, 47), ib=8, ia=-92)]
H['cokus'] = [H['sersem'][1], go0 | dict(sn=1, k=(-2, 11), eg=60, bas=24, e1=(28, 5), e2=(15, 4), on=(9, 0), ar=(-14, 0), ay=(0, -60), bosel=1, ag=-1, dus=(27, 2.4, 1, .6), du=96, dl=1., ya=.2, coz=.2, ib=0, faz=3), go0 | dict(sn=2, k=(-3, 8), eg=74, bas=18, e1=(30, 4), e2=(20, 3), on=(8, 0), ar=(-16, 0), ay=(0, -70), bosel=1, ag=-1, dus=(27, 2.4, 0, .6), du=92, dl=1.5, coz=.62, kol_=1, ib=0, faz=4), go0 | dict(bos=1, ag=-1, dus=(24, 2.4, 0, .6), faz=5, dl=.8, il=(-3, 6), ib=8, ia=-20)]
H['kukre'] = [go0 | dict(k=(-1, 21), eg=34, bas=22, e1=(22, 34), sil=-58, ag=1, iki=-13, kav=6, on=(12, 0), ar=(-12, 0), du=150, dl=.6, ya=.2, **b_), go0 | dict(k=(0, 28), eg=-10, bas=-18, e1=(28, 58), sil=62, ag=1, e2=(-30, 52), on=(13, 0), ar=(-13, 0), du=136, dl=1.9, ya=2, faz=1, ib=12, ia=-60), go0 | dict(k=(-1, 28.6), eg=-14, bas=-22, e1=(29, 60), sil=58, ag=1, e2=(-32, 55), on=(13, 0), ar=(-13, 0), du=128, dl=2.4, ya=2, faz=2.7, fn=12, ib=12, ia=-124)]
# balta: arkadan bel hizası biçiş
h = go0 | dict(k=(-7, 24), eg=-4, bas=0, e1=(-16, 38), sil=190, ag=1, e2=(18, 40), on=(8, 0), ar=(-15, 0), ay=(8, 0), du=146, dl=1.1, fn=-14, faz=1, ib=11, ia=-80); v = go0 | dict(k=(9, 22), eg=32, bas=-14, e1=(34, 34), sil=-7, ag=1, iki=-13, on=(22, 0), ar=(-13, 0), ay=(0, -26), du=178, dl=1.5, fn=16, faz=2, ya=1.4, ia=-150, **b_)
H['balta'] = vur(go0, h, v, v | dict(k=(9, 21), eg=36, e1=(29, 23), sil=-36, bas=-4, du=166, fn=-8, dl=1.2, ia=-110, faz=3), dict(k=(-8.4, 23), eg=-7, e1=(-18, 39), sil=197, du=138, fn=-20, faz=2.6)); H['balta'][0] |= dict(ag=1, sil=158, e1=(-1, 42))
# sahte: ilmeği uzatır, baltayı tek elle tepede tutar ve BEKLER
h = go0 | dict(k=(-3, 28.4), eg=-9, bas=4, e1=(-7, 66), sil=118, ag=1, e2=(25, 50), on=(9, 0), ar=(-10, 0), ay=(0, 0), du=112, dl=.8, fn=-6, faz=1, ya=.4, ib=16, ir=7.4); v = go0 | dict(k=(10, 21), eg=36, bas=-16, e1=(35, 36), sil=-12, ag=1, e2=(-12, 32), on=(24, 0), ar=(-14, 0), ay=(0, -30), du=180, dl=1.7, fn=18, faz=2, ya=1.6, ib=10, ia=-172)
H['sahte'] = vur(go0, h, v, v | dict(k=(10, 20), eg=41, e1=(28, 22), sil=-42, bas=-4, du=168, dl=1.3, ia=-120, faz=3), dict(k=(-3.4, 28.8), eg=-11, e1=(-9, 66.4), sil=123, dl=.55, ya=.2, faz=2.6, ia=-97)); H['sahte'][0] |= dict(ag=1, sil=112, e1=(6, 56))
# ikili: iki elle, sol omuzdan çapraz
h = go0 | dict(k=(-6, 26), eg=-10, bas=-2, e1=(-9, 54), sil=150, ag=1, iki=-13, on=(8, 0), ar=(-14, 0), ay=(10, 0), du=150, dl=1.1, fn=-12, faz=1, **b_); v = go0 | dict(k=(9, 22), eg=30, bas=-12, e1=(33, 36), sil=-14, ag=1, iki=-13, on=(22, 0), ar=(-13, 0), ay=(0, -26), du=176, dl=1.5, fn=16, faz=2, ya=1.4, ia=-150, **b_)
H['ikili'] = vur(go0, h, v, v | dict(k=(8, 23), eg=18, e1=(26, 26), sil=-58, bas=-2, du=160, dl=1.2, ia=-110, faz=3), dict(k=(-7.4, 25), eg=-13, e1=(-12, 53), sil=158, du=142, fn=-18, faz=2.6)); H['ikili'][0] |= dict(ag=1, sil=128, e1=(4, 48))
# indir: baltayı göğe diker, toprağa gömer
h = go0 | dict(k=(-3, 28.6), eg=-14, bas=-4, e1=(3, 68), sil=98, ag=1, iki=-13, on=(10, 1), ar=(-12, 0), ay=(14, 0), du=118, dl=1.2, fn=-12, faz=1, ya=1.3, **b_); v = go0 | dict(k=(8, 18), eg=44, bas=-14, e1=(41, 31), sil=-31, ag=1, iki=-13, on=(23, 0), ar=(-14, 0), ay=(0, -32), du=164, dl=1.8, fn=16, faz=2, ya=1.8, ia=-150, **b_)
H['indir'] = vur(go0, h, v, v | dict(k=(8, 16.6), eg=48, e1=(40.6, 29.4), sil=-32, bas=-4, du=130, dl=1.3, ia=-100, faz=3), dict(k=(-4, 29), eg=-18, e1=(0, 68.4), sil=107, du=108, dl=1.4, fn=-18, faz=2.6)); H['indir'][0] |= dict(ag=1, sil=96, e1=(9, 56))
# kaybol: gölge erir, balta ve eller havada kalır; arkadan önce balta, sonra gövde belirir
h = h | dict(k=(-2, 27), e1=(2, 66), sil=106, bas=0, faz=1); v = go0 | dict(k=(9, 18), eg=42, bas=-14, e1=(40, 32), sil=-29, ag=1, iki=-13, on=(24, 0), ar=(-13, 0), ay=(0, -32), du=170, dl=1.9, fn=16, faz=2, ya=1.8, ia=-150, **b_)
H['kaybol'] = [go0 | dict(k=(0, 24), eg=16, bas=14, e1=(13, 40), sil=122, coz=.8, du=96, dl=2, ya=.3, faz=2, ipli=0), h | dict(k=(-2, 20), eg=0, ib=0, e1=(3, 60), coz=.66, du=94, dl=1.9, kol_=0, ipli=0), h | dict(k=(-4, 28.6), eg=-16, sil=112, e1=(0, 68), dl=1.5, coz=.06, faz=2.6), v, v | dict(k=(9, 16.6), eg=46, e1=(39.6, 30), sil=-31, bas=-4, du=134, dl=1.3, ia=-100, faz=3), ara(v, go0, .5)]
for a in ('balta', 'sahte', 'ikili', 'indir', 'kaybol'): H[a][5] |= dict(ag=1, sil=40, e1=(24, 36), iki=0, e2=(8, 30), il=0, ib=9, ir=5.4)
TUR['golge'] = (golge, H, ('havada',))
# ============ FIRTINA UÇURUMU ============
# --- Fırtına Atlısı: miğferinde kırık rüzgâr gülü dönen ağır zırhlı mızrakçı; atının iskeletini et yerine fırtına bulutu tutar, yelesi şimşek, nalları kıvılcım. Gözü: vizör yarığında çakan küçük şimşek
def simsek_(T, a, b, faz=0., sap_=3.4, z=40., t=3, n=5, kal=1):   # iki nokta arası kırık şimşek çizgisi
    q = aci(a, b) + 90; l = [a] + [top(lerp(a, b, i / n), yon(q, sap_ * (.62 + .5 * math.sin(faz * 2.7 + i * 2.3)) * (1 if (i + int(faz)) % 2 else -1))) for i in range(1, n)] + [b]
    if kal > 1: isik(T, *[(x + 1, y) for x, y in l], m='simsek', t=max(0, t - 2), z=z - .2); isik(T, *[(x, y - 1) for x, y in l], m='simsek', t=max(0, t - 1), z=z - .1)
    isik(T, *l, m='simsek', t=t, z=z); return l
def at_bacak(T, u, a, l, y, z, arka=0, kiv=1., faz=0., on_=1, bu=1.):   # at bacağı: üst kemik, incik, bilek, nal; toynağında bulut püskülü ve kıvılcım
    yerde = a[1] < 1.4; b = (a[0] - (1.6 if yerde else 3.4 * kiv), a[1] + (5 if yerde else 4)); d, b = ik(u, b, l[0], l[1], y); k = -.16 if arka else 0
    bu > .2 and T.kapsul(u, lerp(u, d, .7), (5.4 if on_ else 6.4) * bu, 3 * bu, 'bulut', z - .6, kay=k); kemik(T, u, d, 1.9, z + 1, kay=k); T.kapsul(lerp(d, b, .1), b, 1.8, 1.5, 'kemik', z + 1.4, kay=k); T.elips(d, 2.7, 2.5, 'kemik', z + 2, kay=k); T.kapsul(b, top(b, (a[0] - b[0], (a[1] - b[1]) * .5)), 1.6, 1.5, 'kemik', z + 1.6, kay=k)
    e = 0 if yerde else -34 * kiv; N = yerel(top(b, (a[0] - b[0] + .2, a[1] - b[1] + 2.2)), e); plaka(T, [N(-2.6, 2), N(1.6, 2.2), N(4, -2.2), N(-3, -2.2)], 'demir', z + 3, 1.2, 1, .1 + k); [T.elips(top(b, (x - 1.4, y_)), r, r * .8, 'bulut', z + 2.4, kay=k + .1) for x, y_, r in ((-1.6, .6, 2.2), (.6, -.4, 1.8))]
    if yerde and faz is not None: [isik(T, (a[0] + x, .4), (a[0] + x * 1.7, 1.4 + (i + int(faz)) % 3), m='simsek', t=3 - i % 2, z=z + 9) for i, x in enumerate((-4, 5))]
def ruzgargulu(T, R, z, faz=0., kirik=1):   # miğfer tepesinde dönen kırık rüzgâr gülü: çapraz kollar, ok; bir kolu kopmuş
    M = 'tunc'; T.kapsul(R(-1, 8), R(-1.4, 20), .9, .8, M, z); c, s = math.cos(faz), math.sin(faz * 1.3 + .6); q = R(-1.2, 13.4)
    for i, (x, b) in enumerate(((6.4 * c, 1), (-3 * c if kirik else -6.4 * c, 1))): u = top(q, (x, -.6 * i)); T.kapsul(q, u, .8, .7, M, z + .2); b and abs(x) > 3.4 and T.nokta(u[0] - 1, u[1] + 1, M, 3, z + 4, 2, 2)
    w = R(-1.4, 20); a, b = top(w, (-7.6 * s, 0)), top(w, (9 * s, 1.4)); T.kapsul(a, b, .95, .8, M, z + 1, kay=.2); T.cokgen([top(b, (3.4 * s, .2)), top(b, (-1.6 * s, 3)), top(b, (-1.6 * s, -2.8))], M, 3, z + 1.4); T.cokgen([top(a, (-2.6 * s, 3)), top(a, (1.6 * s, .4)), top(a, (-2.6 * s, -2.6))], M, 2, z + 1.4)
def mizrak_(T, S, z, yu=0, faz=0., sn=0):   # turnuva mızrağı: elliği, burgulu uzun gövdesi, yıldız ucu; yu: üstünde gezen şimşek
    T.kapsul(S(-19), S(4), 2.4, 2., 'demir', z); T.kapsul(S(-21), S(-18), 3, 2.6, 'tunc', z + .3); T.kapsul(S(7), S(82), 3.3, 1.4, 'celik', z + .4, kay=-.1); g = T.grup - 1
    for i in range(11): x = 13 + i * 6.3; r = 3.2 - x * .024; cizik(T, S(x, -r), S(x + 3.2, r), g=g); cizik(T, S(x + 1, -r), S(x + 4.2, r), g=g)
    plaka(T, [S(2, -7.4), S(1, 0), S(2, 7.4), S(8, 5), S(12, 2.8), S(12, -2.8), S(8, -5)], 'demir', z + 5, 2, 2, .14); g = T.grup - 1; cizik(T, S(5, -6), S(5, 6), d=1, g=g); T.kapsul(S(12.4, -2.4), S(12.4, 2.4), 1.3, 1.3, 'tunc', z + 5.4)
    plaka(T, [S(79, -1.8), S(81.4, -4.6), S(83.6, -1.8), S(93, 0), S(83.6, 1.8), S(81.4, 4.6), S(79, 1.8)], 'celik', z + 2, 1.2, 2, .24)
    if yu and sn < 2:
        for i in range(int(2 + yu)): a = 14 + (faz * 11 + i * 27) % 58; simsek_(T, S(a, -3.4 if i % 2 else 3.4), S(a + 17, 3 if i % 2 else -3), faz + i, 2.4, z + 12, 3 if i % 2 else 2, 4)
        for i in range(4 if yu >= 2 else 0): b = yon(aci(S(0), S(1)) + (-70, 64, -24, 20)[i] + 14 * math.sin(faz + i), 7 + 3 * (i % 2) + yu * 2); simsek_(T, S(92), top(S(92), b), faz + i, 1.6, z + 13, 3, 3)
def at_basi(T, H, c, z, sn):   # at kafatası: ayrı çene (c derece açık), alın zırhı, göz çukurunda tek kıvılcım
    K = 'kemik'; ha = aci(H(0, 0), H(1, 0)); u = math.dist(H(0, 0), H(1, 0)); J = yerel(H(0, -4), ha - c, u); T.kapsul(J(1, -1), J(13, -2), 2.5 * u, 1.5 * u, K, z); g = T.grup - 1; [cizik(T, J(x, 1), J(x, -1), d=-2, g=g) for x in (8, 10, 12)]; c > 5 and T.cokgen([H(2, -3), H(15, -5), J(14, -.4), J(3, 0)], 'gece', 0, z - 1)
    T.elips(H(-.6, .6), 6.6 * u, 6 * u, K, z + 1, ha); T.kapsul(H(3, 0), H(16, -3.6), 4.6 * u, 3 * u, K, z + 1.4); g = T.grup - 1; [cizik(T, H(x, -5), H(x + .2, -7), d=-2, g=g) for x in (11, 13.4, 15.8)]; T.elips(H(2.4, .8), 2.4, 2., 'gece', z + 9, ha - 16); T.elips(H(17, -3), 1.4, 1.1, 'gece', z + 7, ha - 30); cizik(T, H(6, -1), H(13, -3.4), d=-1, g=g)
    sn < 3 and [T.nokta(*H(3 + i, 1 - i * .6), 'simsek', ton_(3 - sn - i), 60) for i in (0, 1)]
    plaka(T, [H(-4, 4.4), H(-1, 7.6), H(4.6, 5.6), H(12, 1.4), H(15, -1), H(9, .8), H(5, 2.6), H(0, 4)], 'demir', z + 10, 1.4, 2, .1); [T.cokgen([H(x, 5), H(x + 2, 5.6), H(x - 2, 11)], K, t, z + 3) for x, t in ((-3, 2), (-5.6, 1))]
def migfer_(T, R, z, sn, F):   # kurbağa ağızlı miğfer; yarığında şimşek göz, tepesinde rüzgâr gülü
    D_ = 'demir'; plaka(T, [R(*q) for q in ((-8, -5.4), (-8.8, 2), (-6.4, 7.4), (-.4, 9.8), (6, 7.4), (12.4, 1.6), (8, 1), (2, 2.4), (-2, 1), (-3, -6))], D_, z + 1, 2.2, 2, .06); g = T.grup - 1; leke(T, [R(-10, 3), R(-4, 2), R(-2, -7), R(-9, -7)], -1, g); cizik(T, R(-3, 9), R(-3.4, 2), g=g); T.nokta(*R(-5, 0), 'tunc', 3, 40)
    plaka(T, [R(*q) for q in ((-3, -.6), (3, .6), (11.4, -.6), (10, -5), (4, -9.4), (-3, -8))], D_, z, 2, 1, .02); g = T.grup - 1; [cizik(T, R(x, -3), R(x + .4, -6), d=-2, g=g) for x in (4, 6, 8)]; T.cokgen([R(-2, 2.6), R(3, 3), R(11.4, 1.2), R(11, -.8), R(3, .2), R(-2, 0)], 'gece', 0, z + .5)
    if sn < 3: v = 1 + .3 * math.sin(F * 2); isik(T, R(.6, 1.2), R(3, 2.4), R(4.2, .6), R(6.8, 1.8 * v), R(8, .2), R(10.6, .6), m='simsek', t=ton_(3 - sn), z=60); sn < 1 and isik(T, R(3, 1.6), R(4.4, 0), R(7, 1), m='simsek', t=1, z=59)
    ruzgargulu(T, R, z, F * 1.05 if sn < 3 else 1.2)
def atli_son(T, p):   # kalan: yere sinmiş bulut, kemik ve zırh yığını, yatan mızrak; rüzgâr gülü durmuş
    K = 'kemik'; [T.elips((x, .6), r * 1.7, r * .5, 'bulut', -12 + i % 2, kay=-.1) for i, (x, r) in enumerate(((-36, 6), (-18, 8), (4, 7), (23, 8), (40, 5)))]; mizrak_(T, silah_(p), -4)
    for i in range(10): T.elips((-24 + i * 4.4, 3 + 1.4 * math.sin(i)), 2.4, 2.3, K, 3)
    for i in range(6): x = -17 + i * 6; q = [(x, 1), (x - 2.6, 7 + (i % 3)), (x, 12 + i % 2 * 2), (x + 5, 15 - i * .8)]; [T.kapsul(q[j], q[j + 1], 1.6 - j * .3, 1.3 - j * .3, K, 6 + i * .2) for j in range(3)]
    for a, b, z in (((14, 2), (30, 4), 9), ((-32, 2), (-19, 5), 8), ((2, 2), (12, 7), 10), ((36, 2), (47, 3), 4)): kemik(T, a, b, 1.9, z)
    U = yerel((-6, 8), 34); plaka(T, [U(-7, -5), U(-8, 5), U(-3, 10), U(5, 9.6), U(9.4, 4), U(7, -4), U(2, -7)], 'demir', 16, 2.6, 1, .06); cizik(T, U(4, 9), U(5.4, 1), U(3.6, -6), g=T.grup - 1); T.kapsul(U(-7, -4.4), U(7.4, -5), 1.1, 1.1, 'tunc', 18); T.elips((9, 4), 5.4, 4, 'demir', 18, 20); at_basi(T, yerel((30, 8), -12, 1.14), 14, 20, 3); migfer_(T, yerel((-27, 8.6), 24), 22, 3, 0); return T
def atli(p):
    T = Genis(560, 330, 230, 50); k, e, sn, F, fn = p['k'], p['eg'], p['sn'], p['faz'], p['fn']; G = yerel(k, -e); K, B, D_ = 'kemik', 'bulut', 'demir'; canli = sn < 3; du = p['du']; yr = p['yr']
    if p['bos']: return atli_son(T, p)
    bu = p['bu']; bl = lambda q, r, z, y=.84, kay=0.: r * bu > 1.4 and T.elips(q, r * bu, r * y * bu, B, z, 0, kay)
    if p['yk']:   # kemiklerden sökülen fırtına göğe çekilir
        x, y, r = p['yk']; [dil(T, (x + u * r, y - r * .5), 176 + 30 * u, r * 1.5, r * .7, -21, F + u, B, 1) for u in (-.8, .6)]
        for i in range(13): u = i / 6 - 1; v = (1 - u * u) ** .5; q = r * (.36 + .3 * v + .1 * math.sin(i * 2.6)); T.elips((x + u * r * 2, y + v * r * (.5 if i % 2 else -.1) + .1 * r * math.sin(i * 1.7)), q, q * .84, B, -20 + (i * 5 % 13) * .1 - (i % 2) * 2, 0, -.04); simsek_(T, (x - r, y - 2), (x + r * .8, y + 3), F, 3, 4, 3, 5); simsek_(T, (x + 2, y - r * .5), (k[0] + 6, k[1] + 6), F + 1, 5, -8, 2, 7, 2)
    # uzak bacaklar
    at_bacak(T, G(14, -3), p['b2'], (15, 15.4), 1, -16, 1, p['kv'][1], F if canli else None, bu=bu); at_bacak(T, G(-19, 0), p['b4'], (16.4, 17), -1, -17, 1, p['kv'][3], F + 1 if canli else None, 0, bu=bu)
    # kuyruk: fırtına bulutu, içinde şimşek
    l = [(x, max(yr, y)) for x, y in kiv_cizgi(G(-25, 5), du, 7, 6. * p['ku'], p['kk'], 11, F * .9, .8)]
    for i, r in enumerate((4.2, 5.8, 7, 7.6, 7, 5.4, 3.4)): bl(top(l[i], (0, .8 * math.sin(F + i * 2))), r, -13 + (i % 2) * .6)
    bu > .2 and dil(T, l[5], aci(l[4], l[6]) + 12, 17 * p['ku'], 8, -14, F, B, 1, yer=yr); bu > .2 and dil(T, l[4], aci(l[3], l[5]) - 20, 16 * p['ku'], 8, -14.2, F + 2, B, 2, yer=yr); canli and bu > .5 and simsek_(T, l[1], l[5], F, 3.4, 4, 2 if sn else 3, 5)
    # gövde: kaburga kafesinde bulut
    for x, y, r, z in ((-19, 1, 11, -3), (-9, -1, 11, -3.6), (3, -1.6, 11.4, -3.4), (13, .6, 11, -3), (-4, 4, 9, -4), (8, 5, 9, -4)): bl(G(x, y + .5 * math.sin(F + x)), r, z)
    if canli and bu > .3: simsek_(T, G(-17, 3 + 2 * math.sin(F * 2)), G(8, -2 + 3 * math.sin(F * 3 + 1)), F + 2, 4.4, 20, 2 if sn else 3, 6, 2)
    for i in range(6):   # kaburgalar
        x = -8.6 + i * 4; b = 9.4 - abs(i - 2.6) * .8; q = [G(x - 1, 7.4), G(x - 2.6, 1), G(x - 1.2, -5), G(x + 2, -b)]; [T.kapsul(q[j], q[j + 1], 1.5 - j * .2, 1.3 - j * .2, K, 7 - j * .3) for j in range(3)]
    for i in range(10): x = -22 + i * 4.1; T.elips(G(x, 8.4 + 1.6 * math.sin(i * .7 - .6)), 2.3, 2.5, K, 8 + (i % 2) * .4, -e)
    plaka(T, [G(-28, 5), G(-24, 9.4), G(-16, 8), G(-14, 2), G(-18, -4), G(-24, -3)], K, 9, 2.2, 1, .04); T.elips(G(-20, 1.6), 2.8, 2.4, 'gece', 11); plaka(T, [G(9, 9), G(17, 7), G(19, 0), G(15, -5.4), G(11, -2)], K, 9, 2, 2, .04); cizik(T, G(14, 7), G(15, -3), g=T.grup - 1)
    # yakın bacaklar
    at_bacak(T, G(15, -3), p['b1'], (15, 15.4), 1, 12, 0, p['kv'][0], F + 2 if canli else None, bu=bu); at_bacak(T, G(-19, 0), p['b3'], (16.4, 17), -1, 11, 0, p['kv'][2], F + 3 if canli else None, 0, bu=bu)
    # boyun, kafatası, şimşek yele
    n0, a = G(19, 5), p['bo'] - e * .7; m = kiv_cizgi(n0, a - 16, 4, 6.8, 9); [bl(q, 7.4 - i * .7, -1 + i * .4) for i, q in enumerate(m)]
    for i in range(6): q = lerp(m[min(3, int(i * .7))], m[min(4, int(i * .7) + 1)], (i * .7) % 1); T.elips(q, 3.4, 2.6, K, 8 + i * .2, a + 90 - i * 5)
    H = yerel(m[4], p['ba'] - e * .5, 1.14); at_basi(T, H, p['ce'], 14, sn)
    if canli and p['yb'] > .1:   # yele: enseden geriye kırılan şimşekler
        for i in range(7): q = lerp(m[min(3, i // 2)], m[min(4, i // 2 + 1)], (i % 2) * .5); q = top(q, yon(a + 90, 4)); w = a + 96 + p['ya_'] + (i - 3) * 7 + 9 * math.sin(F * 1.9 + i * 2.2); simsek_(T, q, top(q, yon(w, (15 + 5 * math.sin(F * 2.3 + i * 1.7)) * p['yb'])), F + i, 3., 12 + (i % 2), (3, 2, 3, 1)[i % 4] if sn < 1 else 1, 4, 2 if i % 3 == 0 else 1)
    # binici
    r0 = G(-8, 11); Q = yerel(top(r0, (0, p['ry'])), -(e * .35 + p['re'])); o1, o2 = Q(3, 14.4), Q(-3, 15.4); S = silah_(p)
    seritler(T, Q(-7, 15.4), Q(-5, 7), (28 * p['pe'], 34 * p['pe'], 31 * p['pe'], 25 * p['pe']), du - 10 + fn * .5, B, -10, 8, 7, -1.4, 12, F, ((0, 1, 0), (1, 2, 1)), yr)   # bulut pelerin
    l = [G(*q) for q in ((-19, 9.4), (-17, 13), (3, 13), (6, 9.6), (5, 2), (1, 4), (-3, -1), (-8, 3), (-13, -2), (-17, 4))]; plaka(T, l, 'yildiz', 13, 1.8, 1, .04); cizgi(T, *l[4:], m='tunc', t=2, z=13.4)   # eyer örtüsü
    d2, h2 = uzuv(T, o2, p['e2'] if p['e2'] else H(3, -7) if p['diz'] else top(m[2], (0, 5)), 12, 12.4, (4.4, 3.6, 3.2), D_, -6, 9); yumruk(T, h2, 60, 3.2, D_, 15)
    if p['diz']: cizgi(T, h2, lerp(h2, H(8, -5), .5), H(9, -5), m='tunc', t=1, z=16)
    T.kapsul(Q(0, 1), Q(.4, 13), 6.4, 8.6, D_, 6); plaka(T, [Q(-6, 3), Q(-7.6, 13), Q(-3, 18), Q(5, 17.4), Q(9.4, 12), Q(7, 4), Q(2, 1.4)], D_, 14.6, 2.6, 1, .06); g = T.grup - 1; cizik(T, Q(4, 17), Q(5.4, 9), Q(3.6, 2), g=g); cizik(T, Q(4.8, 17), Q(6.2, 9), Q(4.4, 2), d=1, g=g); [T.kapsul(Q(-6 + i * .4, 3.4 - i * 3.2), Q(7.4 + i * .3, 2.6 - i * 3), 2, 2, D_, 15 + i, kay=.08) for i in (0, 1)]; T.kapsul(Q(-6, 4.4), Q(7.4, 3.8), 1.1, 1.1, 'tunc', 17)
    bi = G(4, -7); dz, bi = ik(Q(1, -1), bi, 12, 12.6, 1); T.kapsul(Q(1, -1), dz, 5, 4, D_, 21); T.kapsul(dz, bi, 3.8, 3, D_, 22); T.elips(dz, 4, 3.8, D_, 24, kay=.12); T.nokta(*top(dz, (.6, .6)), 'tunc', 3, 34, 2, 2); T.kapsul(top(bi, (-1.6, -1)), top(bi, (6, -1.6)), 2.4, 1.3, D_, 23); g = T.grup - 1; cizik(T, top(bi, (1, 1)), top(bi, (2, -4)), g=g)
    # miğfer: kurbağa ağızlı, yarığında şimşek göz
    R = yerel(Q(2.6, 23.4), -(e * .2 + p['re'] * .5) - p['bas'], .9); T.kapsul(Q(0, 15), R(-1, -5), 5, 5, D_, 13); migfer_(T, R, 26, sn, F)
    # mızrak, ön kol
    not p['dus'] and mizrak_(T, S, 29, p['yu'], F, sn)
    d1, h = uzuv(T, o1, p['e1'], 12, 12.4, (4.8, 4, 3.6), D_, 31 if not p['kz_'] else 25, 36); T.elips(d1, 4, 3.8, D_, 38, kay=.12); T.kapsul(lerp(d1, h, .3), lerp(d1, h, .8), 4, 3.6, D_, 38); g = T.grup - 1; cizik(T, lerp(d1, h, .2), lerp(d1, h, .9), d=1, g=g); yumruk(T, h, p['sil'] if not p['dus'] else aci(d1, h) + 90, 3.7, D_, 42, .1)
    P_ = yerel(o1, -(e * .3 + p['re'] * .5) + min(0, aci(o1, d1) + 50) * .3); [plaka(T, [P_(*q) for q in l], D_, 40 + i, 2, 2 - i % 2, .1) for i, l in enumerate((((-7, -5), (-7.4, 0), (6.4, 0), (7, -5), (0, -7.6)), ((-7.8, -1), (-7, 4), (-2, 7.4), (3, 7), (7.4, 2.6), (7, -2), (0, -3))))]; cizgi(T, P_(-7.4, -1), P_(0, -3), P_(6.8, -2), m='tunc', t=2, z=42)
    p['dus'] and mizrak_(T, S, 30, 0, F, sn); cozul(T, p['coz'], 9, 26); return T
_at = dict(faz=0, du=176, ku=1., kk=6, kv=(1, 1, 1, 1), b1=(20, 0), b2=(13, 0), b3=(-16, 0), b4=(-23, 0), bo=54, ba=-32, ce=0, ya_=0, yb=1., ry=0, re=3, pe=1., diz=1, yu=0, kz_=0, dus=None, coz=0, bos=0, yr=.8, bu=1., yk=None)
AT_ = lambda **q: I_(**(dict(e2=None) | q)) | _at | {a: v for a, v in q.items() if a in _at}; KES.update(('diz', 'yu', 'kz_', 'bos', 'yr', 'yk'))
at0 = AT_(k=(0, 36), eg=0, e1=(12, 53), sil=68); H = {}
H['bekle'] = [at0 | dict(k=(0, 36 - d * .6), eg=d * .4, e1=(12, 53 - d * .7), sil=68 - d, re=3 + d, bas=d * 1.6, bo=54 - d * 2, ba=-32 - d * 2, b1=(20, 0) if i != 2 else (22, 2.6), faz=i * 1.55, du=176 + (5, 0, -5, 0)[i], fn=(6, 0, -6, 0)[i], yb=(1, .8, 1.15, .9)[i]) for i, d in enumerate((0, .8, 1.6, .8))]
def tiris(f, h=11., y=7.): c = lambda x, t: (x + h * math.cos(t), max(0, y * math.sin(t))); w = f * 1.0472; return dict(b1=c(18, -w), b4=c(-20, -w), b2=c(15, math.pi - w), b3=c(-18, math.pi - w))   # çapraz ayaklar birlikte
H['yuru'] = [at0 | tiris(f) | dict(k=(1, 36 + 1.8 * abs(math.sin(f * 1.0472 + .5))), eg=don(2 * f, 1.4), ry=1.6 * abs(math.sin(f * 1.0472 + 1.2)), re=9, e1=(13, 53 + don(2 * f, 1.4)), sil=62 + don(2 * f, 3), bo=50 + don(2 * f, 4), ba=-30 - don(2 * f, 4), faz=f * 1.0472, du=180 + don(f, 7), fn=don(f, 10), yb=1.1) for f in range(6)]
H |= dict(
    vyukari=[at0 | dict(k=(-3, 38), eg=-15, b1=(22, 12), b2=(15, 3), re=-20, bas=-18, e1=(1, 62), sil=88, bo=70, ba=2, ce=24, du=196, yb=1.3, faz=1)], vorta=[at0 | dict(k=(-6, 34), eg=-3, b1=(16, 0), b2=(8, 0), b3=(-20, 0), b4=(-28, 0), re=26, bas=10, e1=(2, 46), sil=54, bo=70, ba=-52, ce=12, du=186, yb=1.2, faz=2)], vasagi=[at0 | dict(k=(-2, 30), eg=8, re=38, bas=18, e1=(11, 40), sil=34, bo=24, ba=-40, ce=10, du=168, faz=3)],
    havada=[at0 | dict(yr=-90, k=(-2, 38), eg=-36, b1=(34, 42), b2=(28, 31), b3=(2, 8), b4=(-8, 2), re=-26, bas=-14, e1=(-8, 74), sil=112, bo=66, ba=6, ce=24, du=216, yb=1.4, diz=0, e2=(-34, 62), faz=1), at0 | dict(yr=-90, k=(-2, 36), eg=-56, b1=(26, 56), b2=(20, 46), b3=(16, 14), b4=(8, 8), re=-30, bas=-10, e1=(-20, 68), sil=146, bo=70, ba=10, ce=20, du=232, yb=1.3, diz=0, e2=(-44, 46), faz=2)],
    sersem=[at0 | dict(sn=1, k=(-3, 24), eg=22, b1=(5, 2), b2=(-1, 2), b3=(-15, 0), b4=(-24, 0), re=46, bas=20, e1=(27, 14), dus=(-22, 2.2, 1, .5), diz=0, e2=(20, 20), bo=16, ba=-34, ce=16, ku=.9, du=206, kk=12, yb=.5, pe=.8, faz=1), at0 | dict(sn=1, k=(-3, 23), eg=24, b1=(5, 2), b2=(-1, 2), b3=(-15, 0), b4=(-24, 0), re=52, bas=28, e1=(27, 12), dus=(-22, 2.2, 1, .5), diz=0, e2=(20, 18), bo=12, ba=-36, ce=20, ku=.9, du=210, kk=12, yb=.4, pe=.76, faz=2.6)],
    acik=[at0 | dict(k=(-7, 39), eg=-24, b1=(18, 20), b2=(12, 9), b3=(-17, 0), b4=(-26, 0), re=-14, bas=-14, e1=(-30, 66), sil=136, bo=72, ba=-10, ce=22, du=198, yb=1.3, faz=1), at0 | dict(k=(-6, 35), eg=-8, b1=(13, 0), b2=(6, 4), b3=(-20, 0), b4=(-28, 0), re=-10, bas=4, e1=(-33, 50), sil=166, bo=62, ba=-30, ce=8, du=188, faz=2.4)],
    yerde=[at0 | dict(sn=1, k=(-2, 13), eg=-8, b1=(33, 9), b2=(28, 2), b3=(8, 6), b4=(-1, 2), re=-58, bas=-10, e1=(-36, 8), dus=(-52, 2.2, 2, .5), diz=0, e2=(-40, 14), bo=14, ba=-8, ce=18, ku=.8, du=176, kk=0, yb=.5, pe=.7, faz=1)],
    olum=[at0 | dict(k=(-7, 43), eg=-46, bu=1.15, b1=(24, 60), b2=(26, 44), b3=(-14, 0), b4=(-23, 0), re=-6, bas=-26, e1=(-10, 71), sil=82, yu=3, bo=70, ba=6, ce=30, du=204, yb=2.4, faz=1), at0 | dict(sn=1, k=(-4, 28), eg=14, b1=(9, 2), b2=(1, 2), b3=(-14, 0), b4=(-24, 0), re=-48, bas=-24, e1=(-22, 60), dus=(14, 34, 34, 1), diz=0, e2=(-46, 42), bo=34, ba=-8, ce=30, bu=.55, yk=(-8, 98, 15), yb=1.2, pe=.8, faz=2),
          at0 | dict(sn=2, k=(-4, 15), eg=9, b1=(12, 2), b2=(4, 2), b3=(-8, 2), b4=(-18, 2), re=-84, bas=-6, e1=(-40, 12), dus=(-40, 5, 4, .8), diz=0, e2=(-46, 8), bo=12, ba=-16, ce=24, bu=0, yk=(-4, 122, 10), yb=0, pe=.4, faz=3), at0 | dict(bos=1, sn=3, dus=(-46, 3, 2, .6))],
    kukre=[at0 | dict(k=(-3, 31), eg=10, b1=(12, 0), b2=(4, 0), b3=(-18, 0), b4=(-27, 0), re=30, bas=20, e1=(8, 42), sil=24, bo=18, ba=-44, du=186, yb=.5, faz=0), at0 | dict(k=(-8, 43), eg=-44, b1=(24, 56), b2=(26, 38), b3=(-15, 0), b4=(-24, 0), re=2, bas=-22, e1=(-10, 70), sil=80, yu=2, bo=64, ba=-12, ce=28, du=198, yb=1.7, fn=10, faz=1), at0 | dict(k=(-9, 43.6), eg=-48, b1=(26, 46), b2=(18, 56), b3=(-15, 0), b4=(-24, 0), re=6, bas=-26, e1=(-12, 70), sil=84, yu=3, bo=68, ba=-6, ce=32, du=202, yb=2.2, fn=-10, faz=2.7)])
H['cokus'] = [H['sersem'][1], at0 | dict(sn=1, k=(-3, 17), eg=14, b1=(6, 2), b2=(0, 2), b3=(-7, 2), b4=(-15, 2), re=62, bas=30, e1=(29, 6), dus=(-22, 2.2, 1, .5), diz=0, e2=(24, 8), bo=8, ba=-26, ce=22, ku=.8, du=200, kk=6, yb=.4, pe=.6, faz=3), at0 | dict(sn=2, k=(-3, 13), eg=8, b1=(10, 2), b2=(3, 2), b3=(-4, 2), b4=(-12, 2), re=72, bas=24, e1=(26, 4), dus=(-22, 2.2, 1, .5), diz=0, e2=(20, 5), bo=2, ba=-14, ce=24, ku=.7, du=170, kk=0, yb=0, pe=.4, bu=0, yk=(0, 74, 11), faz=4), at0 | dict(bos=1, sn=3, dus=(-46, 3, 2, .6))]
# mizrak: at geri çöker, mızrak koltuk altına çekilir; tek atılım
h = at0 | dict(k=(-9, 35), eg=-9, b1=(9, 0), b2=(2, 5), b3=(-22, 0), b4=(-31, 0), re=-10, bas=6, e1=(-35, 49), sil=3, bo=66, ba=-44, du=172, yb=.8, faz=1, kz_=1); v = at0 | dict(k=(6, 33), eg=9, b1=(37, 0), b2=(27, 0), b3=(-22, 0), b4=(-31, 0), re=26, bas=-14, e1=(21, 39), sil=-4, bo=36, ba=-20, ce=12, du=183, ku=1.15, pe=1.15, yb=1.3, yu=1, faz=2)
H['mizrak'] = vur(at0, h, v, v | dict(k=(8, 33.6), eg=6, e1=(22, 42), sil=6, b1=(35, 0), re=18, bas=-6, yu=0, yb=1, faz=3, fn=8), dict(k=(-10.4, 34), eg=-12, e1=(-37, 48), sil=1, bo=70, ba=-52, b2=(0, 9), yu=1, faz=2.6)); H['mizrak'][0] |= dict(sil=30, e1=(-10, 50))
# hucum: yeri eşer, gerilir; 3 açık dörtnala, 4 toplanmış dörtnala (sürerken yineler)
h = at0 | dict(k=(-7, 38), eg=-21, b1=(15, 21), b2=(8, 13), b3=(-18, 0), b4=(-28, 0), re=6, e1=(-24, 55), sil=8, kz_=1, bo=66, ba=-34, ce=16, du=184, yb=1.2, yu=1, faz=1); v = at0 | dict(k=(2, 37), eg=4, b1=(40, 9), b2=(31, 14), b3=(-41, 7), b4=(-35, 14), kv=(.2, .3, 1.4, 1.5), re=30, bas=-18, e1=(-11, 46), sil=-9, kz_=1, bo=30, ba=-14, ce=10, du=182, ku=1.25, kk=2, pe=1.3, yb=1.6, yu=1.6, faz=2)
H['hucum'] = [at0 | dict(k=(-3, 33), eg=9, b1=(24, 5), b2=(9, 0), re=16, e1=(-8, 48), sil=18, bo=22, ba=-40, du=180, faz=0), h, h | dict(k=(-9, 31), eg=2, b1=(14, 0), b2=(3, 0), b3=(-13, 0), b4=(-24, 0), re=30, bas=-8, e1=(-26, 42), sil=-3, bo=40, ba=-36, ce=0, yu=2, yb=1.4, faz=2.4), v, v | dict(k=(3, 40), eg=-7, b1=(13, 13), b2=(23, 9), b3=(9, 5), b4=(-1, 9), kv=(1.8, 1.4, .3, .5), re=24, e1=(-12, 49), sil=-11, bo=42, ba=-26, du=176, yb=1.3, faz=3.6, fn=10), at0 | dict(k=(-6, 34), eg=-13, b1=(29, 0), b2=(21, 0), b3=(-9, 0), b4=(-17, 0), re=-6, e1=(4, 56), sil=36, bo=64, ba=-46, du=168, faz=4)]
# simsek: şaha kalkar, mızrağı göğe diker; sonra yere buyurur
h = at0 | dict(k=(-7, 42), eg=-36, b1=(26, 48), b2=(22, 34), b3=(-14, 0), b4=(-23, 0), re=6, bas=-20, e1=(-10, 69), sil=82, bo=64, ba=-24, ce=16, du=194, yb=1.3, yu=2, faz=1); v = at0 | dict(k=(5, 33), eg=11, b1=(34, 0), b2=(25, 0), b3=(-20, 0), b4=(-29, 0), re=22, bas=-8, e1=(19, 50), sil=-22, bo=52, ba=-10, ce=26, du=182, yb=1.5, yu=3, faz=2)
H['simsek'] = vur(at0, h, v, v | dict(k=(5, 32), eg=9, e1=(18, 48), sil=-18, yu=1, yb=1, ce=8, faz=3), dict(k=(-7.6, 42.8), eg=-40, b1=(27, 42), b2=(20, 43), e1=(-11, 69), sil=85, yu=3, yb=1.7, ce=28, faz=2.6))
# atla: çöker, sıçrar, ön toynaklarıyla iner
hv = dict(yr=-90, kv=(1.5, 1.5, 1.2, 1.2)); h = at0 | dict(k=(-2, 40), eg=-34, b1=(27, 36), b2=(20, 27), b3=(-20, 6), b4=(-29, 2), re=16, bas=-12, e1=(-8, 72), sil=104, bo=58, ba=-22, ce=14, du=214, yb=1.3, faz=1, **hv); v = at0 | dict(k=(1, 35), eg=27, b1=(35, 0), b2=(26, 0), b3=(-35, 27), b4=(-44, 33), kv=(1, 1, 1.6, 1.6), re=8, bas=-10, e1=(8, 66), sil=112, bo=56, ba=-12, ce=26, du=150, ku=1.1, yb=1.7, yu=2, faz=2, fn=-14)
H['atla'] = [at0 | dict(k=(-4, 28), eg=-3, b1=(16, 0), b2=(8, 0), b3=(-14, 0), b4=(-23, 0), re=22, bas=8, e1=(4, 46), sil=58, bo=38, ba=-46, du=180, yb=.6, faz=0), h, h | dict(k=(1, 42), eg=2, b1=(26, 20), b2=(17, 17), b3=(-9, 17), b4=(-18, 14), re=20, e1=(4, 72), sil=118, bo=44, ba=-28, du=156, yb=1.6, yu=1, faz=2.6), v, v | dict(k=(1, 31), eg=6, b3=(-18, 0), b4=(-27, 0), kv=(1, 1, 1, 1), re=22, bas=4, e1=(8, 52), sil=84, bo=42, ba=-34, ce=10, yu=0, yb=.8, du=196, faz=3), ara(v | dict(b3=(-17, 0), b4=(-25, 0), eg=2, yu=0), at0, .6)]
# firtina: mızrağı başının üstünde çevirir, göğe saplar
h = at0 | dict(k=(-4, 38), eg=-12, b1=(20, 12), b2=(12, 3), re=0, bas=-14, e1=(-6, 79), sil=168, bo=62, ba=-30, ce=10, du=200, ku=1.15, pe=1.2, yb=1.4, yu=2, faz=1, fn=-10); v = at0 | dict(k=(-9, 43), eg=-46, b1=(26, 54), b2=(24, 38), b3=(-15, 0), b4=(-24, 0), re=2, bas=-26, e1=(-11, 70), sil=84, bo=68, ba=-8, ce=32, du=200, ku=1.2, pe=1.25, yb=2.1, yu=3, faz=2)
H['firtina'] = [ara(at0, h, .5) | dict(sil=118, e1=(0, 74)), h, h | dict(k=(-5, 39), eg=-16, sil=18, e1=(0, 78), b1=(20, 4), b2=(14, 14), yu=3, yb=1.7, du=170, fn=14, faz=2.6), v, v | dict(k=(-8, 42), eg=-38, b1=(28, 44), b2=(20, 48), e1=(-10, 68), sil=80, yu=2, yb=1.5, ce=14, faz=3.6), ara(v, at0, .6) | dict(b1=(23, 6), b2=(14, 0), yu=0)]
TUR['atli'] = (atli, H, ('havada', ('atla', 1), ('atla', 2), ('hucum', 3), ('hucum', 4)))
# --- Atından düşen Fırtına Atlısı: aynı zırh, aynı mızrak, bu kez iki ayağının üstünde; pelerini attan kalan bulut
def atliyaya(p):
    T = Genis(440, 230, 190, 44); k, e, sn, F, D_ = p['k'], p['eg'], p['sn'], p['faz'], 'demir'; Q = yerel(k, -e); S = silah_(p); o1, o2 = Q(3, 18.4), Q(-4, 19.4)
    seritler(T, Q(-8, 20), Q(-6, 8), (30 * p['pe'], 37 * p['pe'], 34 * p['pe'], 27 * p['pe']), p['du'] + p['fn'] * .5, 'bulut', -10, 9, 7, -1.4, 12, F, ((0, 1, 0), (1, 2, 1)), .8)
    n = bacaklar(T, p, 12.6, 5., D_, None, D_, 4.4, -1, 7.6, 3.8, z=(1, -14), ku=3.8)
    for (a, b, c), z in zip(n, (8, -8)): T.kapsul(lerp(b, c, .1), lerp(b, c, .85), 4.2, 3.4, D_, z, kay=.04); T.elips(b, 4.2, 4, D_, z + 2, kay=.14); T.nokta(*top(b, (.6, .6)), 'tunc', 3, z + 12, 2, 2)
    tu = p['iki']; d2, h2 = uzuv(T, o2, S(tu) if tu else p['e2'], 14.4, 14.6, (5, 4.2, 3.8), D_, -6, 26 if tu else 4); yumruk(T, h2, p['sil'] if tu else 60, 3.8, D_, 33 if tu else 6)
    T.kapsul(Q(0, 1), Q(.4, 16), 7.4, 9.8, D_, 6); plaka(T, [Q(-7, 4), Q(-8.8, 16), Q(-3.4, 22), Q(6, 21), Q(11, 14.6), Q(8, 5), Q(2.4, 2)], D_, 14.6, 2.8, 1, .06); g = T.grup - 1; cizik(T, Q(4.8, 20.4), Q(6.4, 11), Q(4.2, 2.6), g=g); cizik(T, Q(5.6, 20.4), Q(7.2, 11), Q(5, 2.6), d=1, g=g); leke(T, [Q(-10, 18), Q(-5, 22), Q(-4, 3), Q(-9, 3)], -1, g)
    [T.kapsul(Q(-7 + i * .4, 3.6 - i * 3.6), Q(8.6 + i * .3, 2.8 - i * 3.4), 2.4, 2.4, D_, 15 + i, kay=.08) for i in (0, 1, 2)]; T.kapsul(Q(-7, 5), Q(8.8, 4.2), 1.3, 1.3, 'tunc', 19)
    sn < 2 and simsek_(T, Q(-3, 17), Q(7, 8), F, 2.6, 24, 2 - sn, 4)      # göğsündeki çatlakta fırtına
    R = yerel(Q(3, 28.4), -(e * .3) - p['bas'], 1.04); T.kapsul(Q(0, 18), R(-1, -5), 5.6, 5.4, D_, 13); migfer_(T, R, 26, sn, F)
    mizrak_(T, S, 29, p['yu'], F, sn)
    d1, h = uzuv(T, o1, p['e1'], 14.4, 14.6, (5.4, 4.6, 4), D_, 31, 36); T.elips(d1, 4.6, 4.4, D_, 38, kay=.12); T.kapsul(lerp(d1, h, .3), lerp(d1, h, .8), 4.6, 4, D_, 38); g = T.grup - 1; cizik(T, lerp(d1, h, .2), lerp(d1, h, .9), d=1, g=g); yumruk(T, h, p['sil'] if not p['dus'] else aci(d1, h) + 90, 4.2, D_, 42, .1)
    P_ = yerel(o1, -(e * .4) + min(0, aci(o1, d1) + 50) * .3, 1.16); [plaka(T, [P_(*q) for q in l], D_, 40 + i, 2, 2 - i % 2, .1) for i, l in enumerate((((-7, -5), (-7.4, 0), (6.4, 0), (7, -5), (0, -7.6)), ((-7.8, -1), (-7, 4), (-2, 7.4), (3, 7), (7.4, 2.6), (7, -2), (0, -3))))]; cizgi(T, P_(-7.4, -1), P_(0, -3), P_(6.8, -2), m='tunc', t=2, z=42)
    cozul(T, p['coz'], 11, 26); return T
_ay = dict(faz=0, du=186, pe=1., yu=0, coz=0, dus=None)
AY_ = lambda **q: I_(**q) | _ay | {a: v for a, v in q.items() if a in _ay}
ay0 = AY_(k=(0, 25), eg=6, e1=(15, 30), e2=(-10, 22), on=(9, 0), ar=(-9, 0), sil=66, iki=0); H = {}
H['bekle'] = [ay0 | dict(k=(0, 25 - d * .7), eg=6 + d, e1=(15, 30 - d * .7), sil=66 - d, bas=d * 2, faz=i * 1.55, du=186 + (5, 0, -5, 0)[i], fn=(6, 0, -6, 0)[i]) for i, d in enumerate((0, .8, 1.6, .8))]
H['yuru'] = [ay0 | adim(f, hiz=9, kal=4.4, boy=23.6, sek=1.8) | dict(eg=12 + don(2 * f, 1.4), e1=(14 + don(f, 1.6, 1.6), 29 + don(2 * f, 1)), e2=(-9 + don(f, 6, -1.6), 20), sil=40 + don(f, 4, .6), du=190 + don(f, 6), fn=don(f, 12, 1), faz=f * 1.0472) for f in range(6)]
y_ = dict(dus=(20, 3, 2, .6), iki=0)
H |= agir_(ay0, 1.3, vyukari=dict(sil=88, du=204), vorta=dict(sil=58, du=196), vasagi=dict(sil=36), havada=[dict(e1=(-4, 48), sil=112, du=230), dict(e1=(-16, 36), sil=146, du=250)],
           sersem=[dict(k=(-4, 15), eg=36, e1=(17, 7), e2=(5, 5), bas=14, faz=1, du=200, **y_), dict(k=(-3.4, 14.4), eg=40, e1=(17.4, 6.6), e2=(5, 5), bas=22, faz=2, du=202, **y_)],
           acik=[dict(e1=(-12, 46), sil=134, du=206), dict(e1=(-20, 32), sil=164, du=196)], yerde=dict(k=(7, 8), e1=(-20, 6), dus=(-40, 3, 176, .6), du=176, pe=.8),
           olum=[dict(e1=(6, 52), e2=(-20, 42), sil=82, yu=3, du=216, pe=1.2, faz=1), dict(e1=(14, 18), e2=(-10, 14), dus=(26, 22, 40, 1), eg=18, bas=30, faz=2), dict(dus=(18, 4, 4, .6), coz=.25, pe=.8, faz=3), dict(k=(7, 7), dus=(18, 3, 2, .6), coz=.6, pe=.6, faz=4)],
           cokus=[{}, dict(k=(-3, 11), eg=52, e1=(22, 5), dus=(20, 3, 2, .6), faz=3), dict(k=(-4, 8.4), dus=(20, 3, 2, .6), coz=.3, pe=.8, faz=4), dict(k=(-5, 7), dus=(20, 3, 2, .6), coz=.62, pe=.6, faz=5)])
H['kukre'] = [ay0 | dict(k=(-1, 18), eg=34, e1=(14, 18), sil=80, e2=(2, 14), bas=26, on=(12, 0), ar=(-12, 0), pe=.8), ay0 | dict(k=(-1, 26), eg=-12, e1=(12, 54), sil=84, e2=(-26, 44), bas=-20, on=(12, 0), ar=(-13, 0), yu=2, du=200, pe=1.2, faz=1, fn=8), ay0 | dict(k=(-1.6, 26.6), eg=-16, e1=(12, 56), sil=82, e2=(-28, 46), bas=-26, on=(12, 0), ar=(-13, 0), yu=3, du=206, pe=1.3, faz=2.7, fn=14)]
# durt: mızrak koltuk altında geri çekilir, tek saplama
h = ay0 | dict(k=(-6, 23), eg=-4, e1=(-17, 29), sil=2, iki=17, on=(9, 0), ar=(-15, 0), ay=(6, 0), bas=0, du=178, fn=-10, faz=1); v = ay0 | dict(k=(9, 20.6), eg=26, e1=(13, 32), sil=-3, iki=-13, on=(23, 0), ar=(-14, 0), ay=(0, -28), bas=-12, du=184, pe=1.15, yu=1, fn=16, faz=2)
H['durt'] = vur(ay0, h, v, v | dict(k=(8, 21), eg=20, e1=(9, 31), sil=2, bas=-4, yu=0, fn=-6, faz=3), dict(k=(-7.4, 22), eg=-7, e1=(-20, 29), fn=-16, faz=2.6))
# savur: mızrağın gövdesiyle geniş süpürüş
h = ay0 | dict(k=(-7, 23), eg=-6, e1=(-12, 36), sil=168, iki=-13, on=(9, 0), ar=(-15, 0), ay=(8, 0), bas=0, du=164, fn=-14, faz=1); v = ay0 | dict(k=(8, 21), eg=26, e1=(19, 31), sil=-7, iki=-14, on=(21, 0), ar=(-13, 0), ay=(0, -24), bas=-12, du=192, pe=1.2, fn=18, faz=2)
H['savur'] = vur(ay0, h, v, v | dict(k=(8, 20), eg=32, e1=(16, 22), sil=-24, bas=-2, fn=-8, faz=3), dict(k=(-8.4, 22), eg=-9, e1=(-15, 37), sil=176, fn=-20, faz=2.6))
# atil: yere çöker, bütün gövdesiyle uçar
h = ay0 | dict(k=(-6, 16), eg=26, e1=(-17, 19), sil=6, iki=16, on=(12, 0), ar=(-15, 0), ay=(0, -24), bas=-16, du=172, yu=1, fn=-8, faz=1); v = ay0 | dict(k=(11, 19), eg=46, e1=(15, 28), sil=-4, iki=-14, on=(26, 3), ar=(-20, 2), ay=(10, -50), bas=-30, du=178, pe=1.35, yu=2, fn=12, faz=2)
H['atil'] = vur(ay0, h, v, v | dict(k=(10, 17), eg=40, e1=(12, 25), on=(24, 0), ar=(-17, 0), bas=-14, yu=0, faz=3), dict(k=(-7.4, 14.6), eg=30, e1=(-20, 18), yu=2, fn=-14, faz=2.6))
# cagri: mızrağı göğe diker, dibini yere vurur; şimşek iner
h = ay0 | dict(k=(-2, 26), eg=-12, e1=(8, 54), sil=86, e2=(-22, 36), on=(9, 0), ar=(-11, 0), bas=-16, du=198, yu=2, faz=1, fn=-8); v = ay0 | dict(k=(3, 19), eg=22, e1=(17, 26), sil=88, e2=(-18, 26), on=(14, 0), ar=(-12, 0), ay=(0, -20), bas=2, du=196, pe=1.2, yu=3, faz=2, fn=14)
H['cagri'] = vur(ay0, h, v, v | dict(k=(3, 18.4), eg=25, yu=2, faz=3, fn=-6), dict(k=(-2.6, 26.6), eg=-16, e1=(7, 56), yu=3, faz=2.6, fn=-14))
TUR['atliyaya'] = (atliyaya, H, ('havada',))
# ============ SARAY ============
# --- Eski Çırak: oyuncunun ustası ve aynası; onun pozlarıyla dövüşür ama daha uzun, dik ve sakin. Kemik-gri cüppe, geriye düşmüş başlık, çatlak maske (bir göz ruh, bir göz kor), yarısı yanmış uzun kan kırmızısı atkı, S biçimli iki ağızlı tırpan
import oyuncu
OY = 1.2   # oyuncu pozlarının büyütmesi: yalnız iskelet ölçeklenir, piksel tek boy
def tirpan2(T, S, z, isi=0, sn=0, faz=0.):   # iki ağızlı tırpan: üstte büyük, altta ters yöne kıvrılan küçük hilal; isi: ağızda ruh ışığı
    T.kapsul(S(-28), S(33), 1.5, 1.5, 'siyah', z, kay=.1); T.kapsul(S(-5), S(5), 1.9, 1.9, 'kan', z + .3, kay=-.1); g = T.grup - 1; [cizik(T, S(x, -2), S(x + 1.6, 2), g=g) for x in (-4, -.6, 2.8)]
    for x in (26.6, -23): T.kapsul(S(x), S(x + (6 if x > 0 else -5)), 2.3, 2.5, 'pas', z + .6); T.elips(S(x - (1 if x > 0 else -1)), 1.6, 2.6, 'kemik', z + .8, aci(S(0), S(1)))
    for m, w in ((1, 1.), (-1, .78)):
        c = 33 if m > 0 else 28; f = lambda x, y: S(m * (c + (x - 33) * w), m * y * w); dis = [f(*q) for q in ((32, -5), (38, 2.6), (39.4, 10.6), (37.4, 19), (31.4, 26.4), (21, 31.6))]; ic = [f(*q) for q in ((21, 31.6), (28.6, 23.6), (32, 17), (32.6, 10.6), (30.6, 3.4), (28.6, -2))]
        T.cokgen(dis + ic, 'celik', 2, z + 1.5); g = T.grup - 1; T.cokgen([lerp(a, b, .42) for a, b in zip(dis, ic[::-1])] + ic, 'celik', 1, z + 1.6, False); T.cokgen([f(27.6, -2.6), f(34, 1), f(33.4, 5), f(29, 3.4)], 'demir', 1, z + 2)
        [T.kapsul(dis[i], dis[i + 1], .8, .6, 'celik', z + 3, kay=.6) for i in range(1, 5)]; T.cokgen([f(30, -4), f(37, 1), f(41, -5)], 'demir', 2, z + 1.4)
        for i, (a, b) in enumerate((((36.6, 14.6), (33, 13.4)), ((33, 22.6), (30.8, 20)))): cizik(T, f(*a), f(*b), d=-2, g=g)
        if isi and sn < 2: isik(T, *dis[1:], m='ruh', t=min(3, 1 + isi), z=z + 12); isi > 1 and [T.nokta(*top(lerp(dis[i], dis[i + 1], .5), (2 * math.sin(faz + i * 2), 2 + (int(faz) + i) % 3)), 'ruh', 2 + i % 2, z + 12) for i in range(1, 5)]
def yuz_(T, o, q, satir, renk, x0, y0, z=40):   # elle dizilmiş piksel yüz: başla döner, delik kalmaz. satir yukarıdan aşağı, renk = harf: (malzeme, ton)
    c, n = math.cos(math.radians(q)), math.sin(math.radians(q)); u, v = (T.X - o[0]) * c + (T.Y - o[1]) * n, -(T.X - o[0]) * n + (T.Y - o[1]) * c; i, j = np.floor(u - x0 + .5).astype(int), np.floor(y0 - v + .5).astype(int); w = max(map(len, satir)); a = np.array([list(r.ljust(w, '.')) for r in satir]); y = (i >= 0) & (i < w) & (j >= 0) & (j < len(satir)); h = np.full(T.m.shape, '.'); h[y] = a[j[y], i[y]]
    for k, (m, t) in renk.items(): el(T, h == k, m, t, z)
MASKE = ('...bkkk..', '..bbkknk.', '.gbbkknkk', '.gbbkkenk', 'ggbbkkknk', 'gnnnbkknk', 'gnrrnkbnon', 'ggnsnkbnan', '.gggbbkenk', '.gbbbbnakk', '..gbgbbnk.', '..gbbbbkk.', '...gnnnk..', '...ggbb...')
def eskicirak(p):
    T = Genis(400, 260, 170, 40); u = lambda a: (a[0] * OY, a[1] * OY)
    if p.get('son'):   # geriye kalan: boş cüppe, maske; tırpan ya mezar taşı gibi saplı (1), sapında atkı dalgalanır, ya yerde (2)
        F = p['faz']; dik_ = p['son'] == 1; S = sap((9, 28), 86) if dik_ else silah_(dict(dus=(26, 3.2, 1, .5), ag=-1)); tirpan2(T, S, 2 if dik_ else 24); yigin_(T, -25, 17, 6.4, 'kulbez2', 6, 5, 0, 1, 4); [T.serit([(max(-34, min(24, x)), max(1.2 + .3 * i, y)) for i, (x, y) in enumerate(kiv_cizgi(q, a, 5, 4.6, k_, 4, i_))], [6, 7.4, 7, 6, 4, 1.4], 'kulbez', 9 + i_ * .3, t, .01) for i_, (q, a, k_, t) in enumerate((((-9, 9), 192, 9, (1, 2)), ((-2, 9.4), 236, -12, (2, 1, 2)), ((1, 9), -44, 9, (1, 2)), ((-4, 9), -100, 20, (2, 1))))]; T.elips((-5, 7.6), 7.6, 4, 'kulbez', 10, 6); g = T.grup - 1; cizik(T, (-10, 8), (-5, 6.4), (1, 8), g=g)
        l = [S(13)] if dik_ else [(-2, 9)]; T.kapsul(*((S(13, -2), S(13, 2.4)) if dik_ else ((-6, 8), (3, 7))), 2.6, 2.4, 'kan', 14)
        for i in range(12): l.append(top(l[-1], yon(172 + 13 * math.sin(F * 1.4 + i * .8) * (.4 + .09 * i), 4.6) if dik_ else yon((-24, -40, -14)[min(i, 2)] + 9 * math.sin(i), 4)))
        l = [(x, max(1.6, y)) for x, y in l]; z = 12 if dik_ else 30; T.serit(l[:7], [4.2 - .1 * i for i in range(7)], 'kan', z, (1, 2), .01); T.serit(l[6:], [3.6 - .3 * i + (.8 if i % 2 else 0) for i in range(7)], 'siyah', z - .2, (0, 1), .01)
        if dik_: [T.nokta(l[6][0], l[6][1] + v, 'kor', t, 50) for v, t in ((-1.6, 1), (-.5, 3), (.6, 2), (1.7, 1))]; [T.nokta(*top(l[7 + i * 2], (0, i - 1)), 'kor', 1 + (i + int(F)) % 2, 50) for i in range(3)]
        yuz_(T, (-15, 6.4), 58, MASKE, dict(k=('kemik', 3), b=('kemik', 2), g=('kemik', 1), n=('gece', 0), r=('gece', 0), s=('gece', 0), o=('gece', 0), a=('gece', 0), e=('gece', 0)), -4.4, 6.6); return T
    k, e, sn, F = u(p['k']), p['eg'], p['sn'], p['faz']; G = yerel(k, -e); om = G(0, 16.6); ba = top(om, yon(90 - e - p['bas'], 10.8)); R = yerel(ba, -e - p['bas']); C, C2, N, K = 'kulbez', 'kulbez2', 'siyah', 'kemik'; yr = p['yr']; canli = sn < 3
    # bacaklar: koyu pantolon, bez sargılı incik
    for a, x, z, ac in ((p['ar'], -2.4, -6, p['ay'][1]), (p['on'], 2.4, 3, p['ay'][0])):
        a = u(a); q = G(x, -1); d, b = ik(q, (a[0], a[1] + 3.4), 12.4, 12.4, 1); T.kapsul(q, d, 4.6, 3.8, N, z); T.kapsul(d, b, 3.7, 2.8, C2, z + .6); sargi(T, d, b, 3.6, 3); T.kapsul(top(b, yon(ac, -1.8)), top(b, yon(ac, 5)), 2.9, 1.9, 'deri', z + 1); T.elips(d, 3.4, 3.2, K, z + 2, kay=-.05)
    # pelerin: uzun, delik deşik
    n = [top(om, (-3, 1))]
    for i in range(7): n.append(top(n[-1], yon(p['pel'] + p['kiv'] * i, 5.6 * p['pb'])))
    n = [(x, max(yr + .3 * i, y)) for i, (x, y) in enumerate(n)]; kumas(T, n, [7, 11, 14, 16, 17.6, 18.6, 18.6, 17], C2, -8, (0, 1, 2, 1, 2, 1), ((.07, 5), (.24, 9), (.42, 3), (.6, 8), (.78, 4), (.93, 9)), g=.1)
    # gövde: çaprazlama kapanan cüppe, yırtık etek
    T.kapsul(G(0, 0), G(0, 13), 5.8, 7.2, C, 0, None, .1); g = T.grup - 1; plaka(T, [G(-6, 2), G(-7, 12), G(-4, 18), G(3, 18), G(7, 12), G(5.8, 2)], C, 6, 1.6, 2, .2); g = T.grup - 1; leke(T, [G(-8, 19), G(-3.4, 18), G(-3, 8), G(-1.4, 1), G(-8, 1)], -1, g); cizik(T, G(5, 15), G(1, 9), G(-1.6, 2), d=-2, g=g); T.cokgen([G(2.6, 18), G(6, 14.4), G(3.6, 11.4), G(1, 15)], N, 1, 7)
    sw = p['fn']; [T.serit([(x, max(yr, y)) for x, y in kiv_cizgi(G(q, 1), -90 - e * .55 + w * .8 + sw * (.6 + .1 * i), 4, l / 4, 0, 8, F + i, 1)], [6.4, 7, 6.6, 5, 1.6], C if i != 3 else C2, 1.2 + (i % 3) * .5, ((1, 2, 1), (0, 1), (2, 2, 1), (1, 2), (1, 2, 2))[i], .01) for i, (q, l, w) in enumerate(((-6, 24, -16), (-3, 20, -7), (.4, 25, 1), (3.4, 19, 7), (6, 23, 14)))]
    T.kapsul(G(-6, 2), G(6, .8), 1.9, 1.9, 'pas', 8); g = T.grup - 1; [cizik(T, G(x, 3.6), G(x + 1, -1), g=g) for x in (-4, -1, 2)]; T.elips(G(4, 1), 2.8, 3, K, 9); T.nokta(*G(3.6, 1.4), 'gece', 0, 20, 1, 1); T.nokta(*G(5.6, 1.4), 'gece', 0, 20, 1, 1)
    # silah ve arka kol
    h1 = u(p['el']); S0 = sap(h1, p['sil'], p['ag']) if not p['dus'] else silah_(p); S = lambda x, y=0: S0(x + p['kav'], y); zs = 11 if p['tut'] == 0 else -5; o1, o2 = G(1.8, 14), G(-2, 14.6); tu = not isinstance(p['el2'], tuple); h2 = S0(p['el2'] * OY) if tu else u(p['el2'])
    d2, h2 = uzuv(T, o2, h2, 10.6, 10.4, (4, 3.4, 3.4), C2, -4, zs - 1 if tu else -2); T.kapsul(lerp(d2, h2, .5), lerp(d2, h2, .86), 3.4, 3.2, N, zs - .8 if tu else -1.6); (yumruk(T, h2, p['sil'], 2.8, K, zs + 1.4) if tu else pence(T, h2, aci(d2, h2), p['p2'], K, 0))
    p['dus'] or p['tk'] or tirpan2(T, S, zs, p['isi'], sn, F)
    # ön kol: yırtık yen, kemik omuzluk
    d1, h = uzuv(T, o1, h1, 10.6, 10.4, (4.4, 3.8, 3.6), C, 9, zs + 2); a = aci(d1, h); U = yerel(d1, a); y = 1 if math.cos(math.radians(a)) > 0 else -1; T.cokgen([U(3, 3.4), U(7, 3.6), U(6, -3 * y), U(4, -9 * y), U(1.6, -3.4 * y)], C, 1, zs + 2.4); T.kapsul(U(5, 0), U(8.4, 0), 3.3, 3., N, zs + 3); g = T.grup - 1; cizik(T, U(6, -3), U(6.6, 3), d=1, g=g); yumruk(T, h, p['sil'] if not p['dus'] else a + 90, 3, K, zs + 5)
    P_ = yerel(o1, -e * .6 + min(0, aci(o1, d1) + 60) * .35); [T.cokgen([P_(*q) for q in l], K, t, 12.6) for l, t in (([(-5, 1), (-9, 8), (-1.6, 4.6)], 1), ([(-1.4, 3.6), (-2.4, 9.6), (2.6, 4)], 2))]; T.elips(P_(-.6, .4), 6.4, 4.6, K, 13, -e * .6 - 14, .22); g = T.grup - 1; cizik(T, P_(-6, -1.4), P_(-1, 1), P_(5, -1.6), d=-1, g=g); cizik(T, P_(1, 4), P_(2.4, 1.6), P_(1.4, 0), d=-2, g=g)
    # başlık: enseye yığılmış; saç: arkaya bağlı kara tutam
    T.kapsul(G(0, 15), R(0, -5), 3.2, 3, N, 9); w = kiv_cizgi(R(-9, -5.4), p['pel'] + 10, 3, 4.4, 8); kumas(T, w, [9, 8, 6, 3], C, 9.4, (0, 1, 2), ((.3, 3), (.8, 4))); T.elips(R(-6, -5.4), 7.4, 4.8, C, 10, -e - p['bas'] + 30, .1); g = T.grup - 1; cizik(T, R(-12, -5), R(-7, -3), R(-1, -7), g=g); cizik(T, R(-11, -8), R(-6, -6.4), R(-3, -8), g=g)
    a_ = p['atki']; T.elips(R(-1.4, .8), 6.8, 7, N, 13); g = T.grup - 1; cizik(T, R(-8, 2), R(-4, 5.6), R(1, 6.8), d=1, g=g); cizik(T, R(-8, -1), R(-4, 2.4), d=1, g=g); w = kiv_cizgi(R(-7.4, 2.4), a_ + 4, 6, 3.6, -3, p['atk2'] * .8, F * .5 + .6, 1); T.serit(w, [2.6, 4.2, 4.6, 4.2, 3.4, 2.2, .8], N, 9, (1, 2), .01); T.kapsul(R(-7, 2), R(-8.4, 2.6), 1.9, 1.8, 'kan', 14)
    # çatlak maske: bir göz ruh, bir göz kor; çatlağın içinde köz
    l = lambda t: ton_(t - sn); yuz_(T, ba, -e - p['bas'], MASKE, dict(k=(K, 3), b=(K, 2), g=(K, 1), n=('gece', 0), r=('ruh', l(3)) if canli else ('gece', 0), s=('ruh', l(2)) if sn < 2 else ('gece', 0), o=('kor', l(3)) if canli else ('gece', 0), a=('kor', l(2)) if canli else ('gece', 0), e=('kor', l(1 + int(F) % 2)) if canli else ('gece', 0)), -1.4, 6.6)
    # atkı: yarısı kan kırmızısı, yarısı kömür; sınırında köz
    T.kapsul(R(-5.4, -7.4), R(4.6, -9), 3.1, 2.7, 'kan', 20); g = T.grup - 1; cizik(T, R(-5, -9), R(1, -8), R(6, -10), g=g); q = R(-5, -7.6)
    for j, (m_, da, z) in enumerate(((13, 0, 16.4), (8, 24, 7.4))):
        l = [q]
        for i in range(m_): l.append(top(l[-1], yon(a_ + da + p['atk2'] * math.sin(F * .7 + i * .85 + j * 2) * (.35 + .09 * i), 4.7 * p['ab'])))
        l = [(x, max(yr + .8, y)) for x, y in l]; y = m_ * 5 // 9; T.serit(l[:y + 1], [4.4 - .1 * i for i in range(y + 1)], 'kan', z, (1, 2), .01); T.serit(l[y:], [3.9 - .28 * i + (.8 if i % 2 else 0) for i in range(m_ - y + 1)], N, z - .2, (0, 1), .01)
        if canli: b = yon(aci(l[y - 1], l[y]) + 90, 1); [T.nokta(l[y][0] + b[0] * v, l[y][1] + b[1] * v, 'kor', ton_(t - sn), 50) for v, t in ((-1.6, 1), (-.5, 3), (.6, 2), (1.7, 1))]; [T.nokta(*top(l[min(m_, y + 1 + i * 2)], (b[0] * (i - 1), b[1] * (i - 1))), 'kor', ton_(1 + (i + int(F)) % 2 - sn), 50) for i in range(3)]
    p['dus'] and not p['tk'] and tirpan2(T, S, 24, 0, sn, F); cozul(T, p['coz'], 11, 26., 2, .7); p['tk'] and tirpan2(T, S, 24, 0, sn, F); return T
_es = dict(faz=0, sn=0, kav=0, isi=0, dus=None, coz=0, yr=.8, fn=0, p2=14, pb=1., ab=1., son=0, tk=0); KES.update(('tut', 'el2', 'isi', 'yr', 'coz', 'son', 'tk')); KISA.update(('pel', 'atki'))
E_ = lambda a=None, **q: _es | (a or oyuncu.P()) | q; OA = oyuncu.A
def oa_(a, b, t, **q):   # oyuncu pozu ara değeri: arka el ya sapta ya serbest
    x, y = a['el2'], b['el2']; k = isinstance(x, tuple); return ara(a, b, t) | (dict(el2=lerp(x, y, t) if k else x + (y - x) * t) if k == isinstance(y, tuple) else {}) | q
def ile_(p, b, y=0, **q): return p | dict(k=(p['k'][0] + b, p['k'][1] + y), el=(p['el'][0] + b, p['el'][1] + y), on=(p['on'][0] + b, p['on'][1])) | q   # ucu kutuya vardıran kayma
es0 = E_(k=(0, 21.4), eg=1, el=(13, 27), sil=78, el2=(-10, 21), on=(5, 0), ar=(-5, 0), bas=2, pel=-98, kiv=-5, atki=-164, atk2=10, p2=10, pb=.86); H = {}
H['bekle'] = [es0 | dict(k=(0, 21.4 - d * .4), eg=1 + d * .5, el=(13, 27 - d * .5), sil=78 - d, bas=2 + d * 1.4, pel=-98 - 2 * d, kiv=-5 + 2 * d, atki=-164 + 5 * (1, 0, -1, 0)[i], faz=i * 1.55, fn=(5, 0, -5, 0)[i]) for i, d in enumerate((0, .8, 1.6, .8))]
H['yuru'] = [es0 | adim(f, 6, 8.2, 3.6, 20.2, 1.) | dict(eg=7 + don(f, 1), el=(8 + don(f, .8), 26 + don(2 * f, .5)), sil=136 + don(f, 2), ag=-1, el2=(-8 - don(f, 5), 20), bas=-2, pel=-124 + don(f, 6), kiv=-4 + don(f, 4, 1.2), atki=-176 + don(f, 5, .6), faz=f * 1.05, fn=-10 + don(f, 12), pb=.9) for f in range(6)]
# tepkiler
H['vyukari'] = [E_(OA['vuruldu'][0], el=(10, 31), sil=36, faz=1, sn=0)]; H['vorta'] = [E_(OA['siper'][0], k=(-4, 17), eg=9, bas=8, el=(11, 25), sil=104, faz=2, pel=-130, atki=-176)]; H['vasagi'] = [E_(OA['vuruldu'][1], k=(-1, 14), eg=36, el=(14, 13), sil=-14, ag=-1, el2=(3, 7), on=(8, 0), faz=3)]
_h = dict(on=(13, 20), ar=(8, 12), ay=(40, 30), yr=-30.); H['havada'] = [E_(k=(-2, 17), eg=-62, el=(-9, 35), sil=106, el2=(-22, 23), bas=-20, pel=-30, kiv=14, atki=30, faz=1, **_h), E_(k=(0, 15), eg=-84, el=(-15, 30), sil=140, el2=(-23, 11), bas=-14, pel=10, kiv=10, atki=70, faz=2, **(_h | dict(on=(15, 16), ar=(15, 9))))]
dz = E_(k=(-2, 9.6), eg=16, el=(9, 7.4), el2=(-6, 8), on=(8, 0), ar=(-10, 0), ay=(0, -64), bas=14, pel=-100, kiv=-9, atki=-106, atk2=5, pb=.7, sn=1, dus=(26, 3.2, 1, .5), ag=-1); da = dz | dict(dus=None, ag=1, el=(12, 22), el2=-8, sil=87, sn=0)   # diz çökmüş, tırpan elinden düşmüş · ölümde tırpana yaslanır
H['sersem'] = [dz, dz | dict(k=(-2.2, 9), eg=21, bas=21, el=(10, 6.4), el2=(-5, 7), atki=-101, faz=1.6)]; yt = E_(k=(-5, 5), eg=-84, el=(-4, 11), sil=6, ag=-1, el2=(-22, 5), on=(12, 2), ar=(8, 0), ay=(70, 60), bas=-12, pel=176, kiv=0, atki=176, atk2=4, sn=1); H['yerde'] = [yt]
v0 = E_(OA['olum'][0], el=(10, 33), sil=70, faz=1, atki=-150)
H['olum'] = [v0, da | dict(k=(-3, 11), eg=6, bas=-14, atki=-168, faz=2, sn=1), da | dict(k=(-3, 12), eg=-6, bas=-26, el2=(-13, 25), atki=170, coz=.3, sn=2, faz=3, tk=1), dict(son=1, faz=1)]
H['cokus'] = [H['sersem'][1], dz | dict(k=(-2.4, 8.4), eg=34, el=(13, 4.4), el2=(-2, 5), bas=24, atki=-98, faz=2), dz | dict(k=(-2, 8), eg=46, el=(16, 3.6), el2=(4, 3.6), bas=20, coz=.3, sn=2, faz=3, tk=1), dict(son=2, faz=2.4)]
H['acik'] = [E_(k=(-4, 19), eg=-24, el=(-6, 36), sil=126, el2=(-18, 26), on=(9, 0), ar=(-10, 0), ay=(16, 0), bas=-16, pel=-64, kiv=10, atki=-20, faz=1), E_(k=(-3, 17), eg=-12, el=(-12, 26), sil=170, el2=(-16, 13), on=(9, 0), ar=(-11, 0), ay=(10, 0), bas=8, pel=-84, atki=-80, faz=2)]
H['kukre'] = [E_(k=(0, 14), eg=30, el=(10, 15), sil=96, el2=-8, on=(9, 0), ar=(-9, 0), bas=20, pel=-112, atki=-130, faz=1), E_(k=(0, 21), eg=-10, el=(6, 41), sil=30, el2=(-14, 32), on=(8, 0), ar=(-8, 0), bas=-10, pel=-64, kiv=-14, atki=150, atk2=16, faz=2, isi=2), E_(k=(0, 22), eg=-16, el=(3, 45), sil=2, el2=(-17, 31), on=(9, 0), ar=(-9, 0), bas=-18, pel=-38, kiv=-20, atki=128, atk2=20, faz=3.4, isi=3, pb=1.1)]
# saldırılar: oyuncunun hamleleri, ustasının elinde
hk, h1, h2 = E_(OA['hafif3'][1], faz=1), E_(OA['hafif1'][2], kav=4, faz=2), E_(OA['hafif1'][3], kav=2, faz=3)
H['uclu'] = [oa_(es0, hk, .5, sil=130, el=(3, 33), el2=-12), hk, hk | dict(k=(-6, 22.4), sil=174, el=(-9, 38.6), atki=-70, faz=2), h1, h2, oa_(h2, es0, .55, sil=24, el=(15, 24), faz=1)]
kk = [E_(q, faz=i) for i, q in enumerate(OA['kosuv'])]
H['kosu'] = [oa_(es0, kk[0], .6, sil=-172, ag=1, el2=-10), kk[0], kk[1] | dict(k=(3, 13.4), sil=184), kk[2] | dict(kav=2, k=(11, 13)), kk[3], oa_(kk[3], es0, .5, faz=1)]
g1 = E_(OA['agir'][3], k=(-3, 23), eg=-16, el=(-3, 45), sil=134, on=(7, 1), ar=(-8, 0), ay=(16, 0), pel=-74, kiv=16, faz=1); g3 = ile_(E_(OA['agir'][4], faz=2), 6, kav=6, ar=(-10, 0))
H['agir'] = [oa_(es0, E_(OA['agir'][1]), .7, faz=0), g1, g1 | dict(k=(-4, 23.4), eg=-20, el=(-6, 45), sil=146, pel=-60, faz=2, isi=1), g3 | dict(isi=1), g3 | dict(k=(20, 11), el=(35, 17), sil=-10, pel=172, atki=165, faz=3), oa_(g3, es0, .5, sil=34, el=(24, 25), kav=2)]
kc, kv_, ks_ = [E_(OA['kaldir'][i], faz=i) for i in (1, 2, 3)]
kc = kc | dict(k=(-1, 14.6), eg=22, el=(-6, 24), sil=171, el2=-10, isi=1); H['hilal'] = [oa_(es0, kc, .6, sil=150, ag=-1, el2=-10, isi=0), kc, kc | dict(k=(-2, 14), eg=25, el=(-8, 23.6), sil=175, isi=3, faz=2), kv_ | dict(isi=3, k=(6, 23)), ks_ | dict(isi=1, k=(4, 23)), oa_(ks_, es0, .55, el2=-12)]
c1 = E_(OA['cakma'][1], faz=1, yr=-30.)
H['cakma'] = [E_(k=(0, 13), eg=28, el=(9, 14), sil=170, ag=-1, el2=-9, on=(8, 0), ar=(-8, 0), bas=-10, pel=-130, atki=-150), c1, c1 | dict(eg=-22, el=(-3, 45), sil=136, pel=-60, atki=-70, faz=2, isi=1), E_(OA['cakma'][4], k=(3, 11.4), el=(20, 17), sil=-50, on=(14, 0), faz=3, isi=1), E_(OA['cakma'][5], k=(3, 11), el=(20, 16), sil=-52, on=(14, 0), faz=4), oa_(E_(OA['cakma'][5]), es0, .55, faz=1)]
g_ = E_(OA['hafif2'][1], k=(1, 14), eg=30, el=(-3, 21), sil=-179, el2=-9, faz=1); gv = E_(OA['hafif2'][2], kav=6, faz=2)
H['golge'] = [es0 | dict(k=(0, 18), eg=14, bas=14, el=(11, 22), coz=.36, faz=1), g_ | dict(coz=.13), g_ | dict(k=(0, 13.4), sil=-176, el=(-4, 21), isi=1, faz=2), gv | dict(isi=1), E_(OA['hafif2'][3], faz=3), oa_(E_(OA['hafif2'][3]), es0, .5, faz=1)]
s1 = E_(OA['hasat'][0], k=(0, 21), on=(7, 0), ar=(-7, 0), ay=(0, 0), el=(5, 43), sil=88, isi=1, faz=1); s2 = E_(OA['hasat'][2], isi=2, faz=2); s3 = E_(OA['hasat'][4], kav=8, isi=3, faz=3)
H['hasat'] = [oa_(es0, s1, .75, el2=-12), s2, s2 | dict(k=(-7, 12), sil=190, isi=3, faz=3), s3, E_(k=(2, 13), eg=-14, el=(-13, 25), sil=176, ag=-1, el2=9, on=(13, 0), ar=(-13, 0), bas=30, pel=-14, kiv=6, atki=-6, atk2=12, isi=2, faz=4, tut=1), oa_(s2, es0, .5, isi=0)]
TUR['eskicirak'] = (eskicirak, H, ('havada', ('cakma', 1), ('cakma', 2)))
# ============ TAHT ============
# --- Ölümsüz Kral: her ömründen bir taç; üçü de kırık, üst üste. Yüz yok: taçların arasında üç ayrı yükseklikte ince ışık. Kara altın zırhı kaburgaları yarıp açmış, göğüs oyuğunda küçük bir ruh döner; kürklü kan kırmızısı pelerin, çentikli iki elli kılıç
def kilic_(T, S, z, y=1., isi=0, sn=0, faz=0.):   # iki elli dev kılıç: namlu 66 px, çentikli; balçağı kırık taç; isi: olukta yürüyen ruh ışığı
    T.kapsul(S(-13), S(8), 2., 1.9, 'deri', z); g = T.grup - 1; [cizik(T, S(x, -2.4), S(x + 2.4, 2.4), g=g) for x in (-11, -7, -3, 1, 5)]; T.elips(S(-15.4), 3.4, 3.2, 'karaaltin', z + .5); T.nokta(*S(-15.4), 'gece', 0, z + 8)
    P = lambda l: [S(a, b * y) for a, b in l]
    plaka(T, P(((10, -5), (24, -5.2), (27, -3), (29.4, -5.4), (46, -5), (49, -2.6), (51.6, -4.8), (64, -4.2), (72, -1.4), (76, 1.6), (69, 4.4), (58, 5), (55.4, 2.8), (53, 5.2), (37, 5.6), (34.6, 3.2), (32, 5.6), (18, 5.6), (10, 5))), 'celik', z + 1, 1.5, 2, .06); g = T.grup - 1
    leke(T, P(((9, -2), (62, -1.8), (68, .6), (62, 2.4), (9, 2.4))), -1, g); cizik(T, S(12, .2), S(62, .4), d=-1, g=g); cizik(T, S(40, 5 * y), S(43, 1 * y), S(42, -1.6 * y), d=-1, g=g); cizik(T, S(20, -5 * y), S(21.6, -1.4 * y), d=-1, g=g)
    plaka(T, P(((7, -3), (4.4, -9), (7.6, -14.6), (9.4, -9.6), (12.6, -12), (12.4, -5), (16.6, 0), (12.4, 5), (12.6, 12), (9.4, 9.6), (7.6, 14.6), (4.4, 9), (7, 3))), 'altin', z + 3, 1.7, 1, .04); T.elips(S(10), 2.2, 2.2, 'gece', z + 5); isi and sn < 3 and T.nokta(*S(10), 'ruh', 3, z + 30, 2, 2)
    if isi and sn < 2: isik(T, S(15, .3), S(15 + 16 * min(3, isi), .3), m='ruh', t=min(3, 1 + isi), z=z + 20); [T.nokta(*top(S(20 + 15 * i, 0), (2 * math.sin(faz + i * 2), 3 + (int(faz) + i) % 4)), 'ruh', 2 + i % 2, z + 20) for i in range(int(isi) + 1)]
def tac_(T, Q, w, h, dis, z, m='altin'):   # kırık taç: yay biçimli çember, eğri dişler (x, boy, yatış), ortada taş yuvası
    for x, b, e in dis: v = Q(x, h * .4); plaka(T, [Q(x - 2.1, h * .3), Q(x - 1 + e * .5, h * .5 + b * .55), Q(x + e, h * .5 + b), Q(x + 1.4 + e * .4, h * .5 + b * .5), Q(x + 2.1, h * .3)], m, z - .4 + abs(x) * -.05, .8, 2, .02)
    plaka(T, [Q(-w, h * .5), Q(-w * .5, h * .36), Q(w * .5, h * .36), Q(w, h * .5), Q(w * .95, -h * .5), Q(w * .45, -h * .74), Q(-w * .45, -h * .74), Q(-w * .95, -h * .5)], m, z, 1.2, 2, .02); g = T.grup - 1; cizik(T, Q(-w, -h * .1), Q(-w * .45, -h * .3), Q(w * .45, -h * .3), Q(w, -h * .1), g=g)
    leke(T, [Q(-w * 1.1, h), Q(-w * .4, h), Q(-w * .4, -h), Q(-w * 1.1, -h)], -1, g)
TACLAR = ((0, 8, 0, 9.6, 4.4, ((-8, 5.4, -1.8), (-4, 4, -.6), (.2, 6, 0), (4.4, 1.6, .6), (8.2, 5.6, 1.8))), (-.8, 18.6, 9, 7.6, 3.8, ((-6.2, 4.6, -1.4), (-2.6, 5.4, -.4), (1.6, 1.4, 0), (6, 5, 1.4))), (1, 28.4, -13, 5.8, 3.6, ((-4.4, 5, -1), (0, 8.4, 0), (4.4, 3, 1))))
def ruhlar_(T, c, a, n, boy, F, z=46, yay=34):   # oyuktan kaçan ruhlar: göğe süzülen damla alevler; yuvarlak baş önde, kuyruk çıktığı yere bakar
    for i in range(n):
        b = a + (i - (n - 1) / 2) * yay + 7 * math.sin(F + i * 2.1); r = boy * (.62, 1.1, .8, 1.25, .7, .95)[(i + int(F)) % 6]; q = top(c, yon(b, r)); u = min(r * .72, 9 + 2.4 * (i % 3)); alev(T, q, b + 180 + 16 * (1 if i % 2 else -1), u, 2.9 + .5 * (i % 2), F * 1.3 + i * 2, z + i * .2, 'ruh', 20, 5 if i % 2 else -5); kure(T, top(q, yon(b, .4)), 3 + .5 * (i % 2), 'ruh', z + i * .2 + .05)
        for k in (.46, .22): v = top(c, yon(b + 9 * math.sin(i + k * 9), r * k)); r * k > 6 and T.nokta(v[0], v[1], 'ruh', 2 if k > .3 else 1, z + 5)
def kral_son(T, p):   # kalan: toprağa saplı kılıç, balçağında ilk taç ve yırtık pelerin; yığında boş göğüslük, yanda iki taç; son ruh göğe çekilir
    F = p['faz']; dik_ = p['bos'] == 1; M, A, K = 'karaaltin', 'kan', 'kemik'; S = sap((9, 45), -87) if dik_ else silah_(dict(dus=(-14, 5, 2, .72), ag=-1)); yigin_(T, -36, 25, 9, A, 0, 4, -.06, 1, 6); [T.serit([(max(-44, min(33, x)), max(1.2 + .3 * i, y)) for i, (x, y) in enumerate(kiv_cizgi(q, a, 5, 5, w, 5, j))], [9, 10, 9, 7, 5, 1.6], A, 6 + j * .3, t, .01) for j, (q, a, w, t) in enumerate((((-18, 9), 196, 8, (0, 1, 2)), ((-6, 10), 236, -14, (1, 2, 1)), ((8, 9), -40, 10, (1, 2, 0))))]
    kilic_(T, S, 12 if dik_ else 22, 1 if dik_ else .72, 0, 3)
    U = yerel((-17, 9), 24); plaka(T, [U(-10, -5), U(-12, 4), U(-7, 11), U(4, 12), U(11, 6), U(10, -4), U(0, -8)], M, 14, 2.4, 1, .06); T.cokgen([U(*top((1, 2.4), (5.6 * math.cos(t * .449), 6 * math.sin(t * .449)))) for t in range(14)], 'gece', 0, 17)
    for i, y in enumerate((7, 2, -3)): q = [U(5.4, y), U(9.4, y + 2.6), U(13, y + 1), U(13.6, y - 3)]; [T.kapsul(q[j], q[j + 1], 1.6 - j * .3, 1.3 - j * .3, K, 20 - i * .2) for j in range(3)]
    plaka(T, [(-31, 5), (-34, 10), (-29, 13), (-26, 16), (-21, 14), (-15, 15.6), (-14, 11), (-20, 9), (-24, 11), (-27, 7)], 'kurk', 21, 2, 2)
    if dik_:   # rüzgârda pelerin parçası
        l = [S(6)]
        for i in range(10): l.append(top(l[-1], yon(190 + 15 * math.sin(F * 1.4 + i * .8) * (.4 + .1 * i), 5)))
        kumas(T, l, [5, 9, 12, 13, 13.4, 13, 12, 11, 10, 9, 8], A, 11, (0, 1, 2, 1), ((.1, 4), (.42, 7), (.8, 5)), .01, .16); Q = [yerel(S(2), 9), yerel((27, 5), -24), yerel((-41, 5), 30)]
    else: Q = [yerel((12, 13.6), -9), yerel((-50, 5), 26), yerel((41, 6.4), -20)]
    [tac_(T, q, w, h, d, 34) for q, (_, _, _, w, h, d) in zip(Q, TACLAR)]; r = p['ruh']; r > 0 and (ruhlar_(T, U(1, 3), 88, 3, 21 * r, F, 40, 30), [T.nokta(-16 + 9 * math.sin(F * 2 + i * 1.7), 22 + i * 7 + (int(F * 3) + i) % 4, 'ruh', 3 - i % 2, 45) for i in range(5)]); return T
def kral(p):
    T = Genis(480, 280, 200, 46); k, e, sn, F = p['k'], p['eg'], p['sn'], p['faz']; G = yerel(k, -e); M, D_, K, A = 'karaaltin', 'demir', 'kemik', 'kan'; S0 = silah_(p); S = lambda x, y=0: S0(x - p['kav'], y); tu = p['iki']; yr = p['yr']; o1, o2 = G(-5, 22), G(9, 23)
    if p['bos']: return kral_son(T, p)
    # pelerin: ağır, uzun; eteği kürklü ve delik deşik
    n = [(x, max(yr + .5 * i, y)) for i, (x, y) in enumerate(kiv_cizgi(G(-5, 27), p['pel'], 7, 8.4 * p['pb'], p['kiv'], 4, F))]; w = [18, 27, 32, 35, 37, 38, 38, 36]; kumas(T, n, w, A, -20, (0, 1, 2, 1, 0, 1, 2, 1, 0), ((.05, 4), (.2, 7), (.36, 3), (.52, 8), (.7, 4), (.88, 7)), .02, .09)
    # bacaklar: kara altın baldırlık, dizde dilimli plaka, sivri burun
    for (a, b, c), z, y in zip(bacaklar(T, p, 15.4, 6, M, None, M, 5.2, -1, 7.4, 3.6, z=(1, -14), ku=4.4)[::-1], (-14, 1), (p['ay'][1], p['ay'][0])):
        Q = yerel(b, aci(b, c) + 90); plaka(T, [Q(-4, -4), Q(-4.8, -13), Q(3, -13.6), Q(5.2, -8), Q(4.6, -3)], M, z + 4, 1.5, 1, 0); cizik(T, Q(1.4, -4), Q(2, -14), d=1, g=T.grup - 1); plaka(T, [Q(-3.6, 3), Q(0, 6.4), Q(5, 5), Q(9, 1.6), Q(5.4, -3.6), Q(1, -4.8), Q(-3, -2.6)], M, z + 6, 1.6, 2, .1); cizik(T, Q(-3, 4), Q(2, 1.4), Q(8, 1.4), d=-1, g=T.grup - 1); V = yerel(c, y); plaka(T, [V(-4.2, -4.2), V(-3.8, 2.4), V(1.4, 2.8), V(5.6, -.4), V(11.4, -4), V(7, -4.4)], M, z + 3, 1.6, 2, .1); cizik(T, V(2.4, 2), V(3, -4), g=T.grup - 1)
    # önlük ve etek plakaları
    fn = p['fn']; l = etek(G, 2, 2, 27, e, 4, fn * .14); T.serit(l, [12, 13, 14, 13, 10], A, 8, (1, 2, 1, 0), .01); T.serit([(x + .4, y) for x, y in l], [3, 3, 3.4, 3, 1], 'altin', 8.4, (1, 2), .01)
    for x, a, z in ((-9, 13, 6), (9.4, -12, 9), (-2.6, 3, 10)): Q = yerel(G(x, 3), -e * .5 + a + fn * .2); plaka(T, [Q(-5.4, 1.6), Q(-6.2, -7), Q(-3, -14), Q(3.4, -12.6), Q(6, -6), Q(5.2, 1.6)], M, z, 2, 1, .06); g = T.grup - 1; cizik(T, Q(-6, -4.6), Q(0, -6), Q(6, -4), g=g); cizik(T, Q(-5, -9), Q(0, -10.4), Q(5, -8.4), g=g)
    # arka kol
    h2 = S(tu) if tu else p['e2']; d2, h2 = uzuv(T, o2, h2, 16, 16, (6.6, 5.6, 4.8), M, -11, 14 if tu else -8); T.kapsul(lerp(d2, h2, .3), lerp(d2, h2, .88), 5, 5.2, M, 13 if tu else -7); yumruk(T, h2, p['sil'], 4.6, M, 31, .16) if tu else pence(T, h2, aci(d2, h2), p['p2'], M, -3)
    # gövde: kara altın göğüslük; ortası oyuk, kaburgalar dışa açılmış
    T.kapsul(G(0, 1), G(0, 15), 10.4, 13, D_, -14, kay=-.3); plaka(T, [G(-10, 2), G(-14.6, 13), G(-13, 23), G(-5, 28), G(7, 28), G(15, 22), G(15.4, 12), G(10.6, 2)], M, 5, 2.6, 1, .04); g = T.grup - 1; cizik(T, G(-9, 24), G(-6, 14), G(-8, 4), d=1, g=g); cizik(T, G(-14, 14), G(-9, 12), d=1, g=g)
    T.kapsul(G(-10.4, 2.4), G(11, 1.4), 2.2, 2.2, 'altin', 12); g = T.grup - 1; [cizik(T, G(x, 5), G(x, 0), g=g) for x in (-8, -4, 8)]; T.elips(G(3, 1.6), 3.4, 3, 'altin', 14)
    c = G(5, 14); T.cokgen([top(c, (7.4 * math.cos(t * .449) , 9 * math.sin(t * .449))) for t in range(14)], 'gece', 0, 12)
    if sn < 3: r = p['ruh']; q = (c[0] + 2.2 * math.cos(F * 1.6), c[1] + 3 * math.sin(F * 1.6)); kure(T, q, 2.7 * r, 'ruh', 15, int(max(0, r - 1) * 6)); [T.nokta(c[0] + 3.4 * math.cos(F * 1.6 - i * .5), c[1] + 4.6 * math.sin(F * 1.6 - i * .5), 'ruh', ton_(3 - i // 2 - (sn > 1)), 14.6, 1, 1) for i in range(2, 7)]
    u = p['kab']
    for i, y in enumerate((20.4, 14.6, 8.8)):   # kaburgalar: oyuğun iki yanından pençe gibi dışa açılmış
        for w in (1, -1): q = [G(5 + 5.4 * w, y - .6), G(5 + 9 * w, y + 2.2 * u), G(5 + (12 + 1.6 * u) * w, y + 1.4 * u), G(5 + (13.4 + 2 * u) * w, y - 3)]; [T.kapsul(q[j], q[j + 1], 1.6 - j * .3, 1.3 - j * .3, K, 19 - i * .2 - (w < 0), kay=.14 if w > 0 else -.12) for j in range(3)]
    # kökler: oyuktan taşıp zırha tutunur
    for l in (((1, 8), (-3, 4), (-2, -2), (-6, -7), (-4, -13)), ((8, 7), (10, 1), (7.4, -4), (9, -11)), ((-2, 18), (-7, 16), (-9, 10), (-13, 8))): [T.kapsul(G(*l[i]), G(*l[i + 1]), 1.35 - .22 * i, 1.13 - .22 * i, 'kok', 16.6) for i in range(len(l) - 1)]
    # silah, ön kol
    p['dus'] or p['kal_'] or kilic_(T, S, p['kz_'], 1., p['isi'], sn, F)
    d1, h = uzuv(T, o1, p['e1'], 16, 16, (6.8, 5.8, 5), M, 20, 27); T.kapsul(lerp(d1, h, .28), lerp(d1, h, .86), 5.2, 5.4, M, 28); a = aci(d1, h); g = T.grup - 1; Q = yerel(lerp(d1, h, .5), a); [cizik(T, Q(x, -6), Q(x + 1, 6), g=g) for x in (-3, 1.4)]; T.elips(d1, 5.6, 5.2, M, 26); yumruk(T, h, p['sil'] if not p['dus'] else a + 90, 4.9, M, 36, .22)
    # kürk yaka: kara benekli kakım
    P_ = yerel(o1, -e * .6 + min(0, aci(o1, d1) + 60) * .35); [plaka(T, [P_(*q) for q in l], M, z, 2, 1, .08) for l, z in ((((-9, -6), (-9.6, 0), (-3, 1), (5, 0), (9, -4), (6, -9.6), (0, -10.4)), 29), (((-9.6, -1), (-8, 5.4), (0, 8), (7, 5), (9.4, -1.4), (5, -5.4), (-2, -6)), 30))]; g = T.grup - 1; cizik(T, P_(-8, 2), P_(0, 4), P_(8, 1), d=1, g=g)
    v = ((-15, 17), (-18, 20.6), (-16, 22.6), (-17, 26.4), (-13, 27.6), (-11.6, 31), (-6.6, 31), (-3, 33.4), (2, 33), (7, 32), (10.6, 32), (13, 28.6), (16.4, 27), (15, 23.4), (12.4, 24.4), (10, 21.6), (7, 24), (3.4, 22), (0, 24.4), (-3.4, 20.4), (-6.4, 22), (-8.6, 17.6), (-12, 19.6)); plaka(T, [G(*q) for q in v], 'kurk', 32, 2.6, 2, .02); g = T.grup - 1; [T.nokta(*G(x, y), 'gece', 3, 34, 1, 2) for x, y in ((-14, 23), (-10, 27), (-7, 22), (-3, 26), (3, 29), (3.4, 23), (9, 26))]; leke(T, [G(-20, 24), G(-12, 25), G(-6, 22), G(-8, 17), G(-20, 16)], -1, g)
    p['kal_'] and (cozul(T, p['coz'], 5, 26., 6, .5), kilic_(T, S, 24, p['dus'][3] if p['dus'] else 1, 0, sn, F))
    # baş: üç taçlı boşluk
    q = -e * .4 - p['bas']; R = yerel(G(3.4, 31), q); tk = p['tac']; n = sum(t is None for t in tk); T.kapsul(R(0, 0), R(-.2, (6, 9, 19, 28)[n]), 7, (6, 6, 5.4, 4.4)[n], 'gece', 34)
    for j, (x, y, a, w, h, d) in enumerate(TACLAR): tac_(T, yerel(R(x, y), q + a + p['sal'] * j * .5 + 1.5 * j * math.sin(F - j * .9)) if tk[j] is None else yerel(tk[j][:2], tk[j][2]), w, h, d, 40 + 3 * (tk[j] is not None))
    if sn < 3: [isik(T, R(x, y), R(x + b, y + .2), m='ruh', t=ton_(3 - sn), z=60) or isik(T, R(x + 1, y - 1), R(x + b - 1, y - .8), m='ruh', t=ton_(1 - sn), z=59) for x, y, b in ((1.4, 3, 5), (1.8, 13.8, 3.8), (1.8, 23.6, 2.6))[:max(1, n)]]
    p['can'] and ruhlar_(T, c, 90 - e * .3, int(2 + p['can']), 22 + 8 * p['can'], F, 22, 44 - 4 * p['can'])
    p['dus'] and not p['kal_'] and kilic_(T, S, 24, p['dus'][3], 0, sn, F); p['kal_'] or cozul(T, p['coz'], 5, 26., 5, .7); return T
_kr = dict(faz=0, dus=None, coz=0, yr=1., kav=0, isi=0, pel=-104, kiv=-3, pb=1., ruh=1., kab=1., p2=14, sal=0, bos=0, can=0, kal_=0, kz_=24, tac=(None,) * 3)
KR = lambda **q: I_(**q) | _kr | {a: v for a, v in q.items() if a in _kr}; KES.update(('coz', 'yr', 'isi', 'bos', 'tac', 'can', 'kal_', 'kz_')); KISA.update(('pel',))
kr0 = KR(k=(0, 32.6), eg=2, e1=(-9, 34), sil=205, ag=-1, e2=(24, 43), on=(9, 0), ar=(-9, 0), bas=2, pb=.94, p2=40); H = {}
H['bekle'] = [kr0 | dict(k=(0, 32.6 - d * .6), eg=2 + d * .8, e1=(-9, 34 - d * .4), e2=(24, 43 - d * .6), sil=205 - d * .3, bas=2 + d * 1.6, pel=-104 - 1.4 * d, kiv=-3 + d, fn=(8, 0, -8, 0)[i], faz=i * 1.57, p2=(40, 34, 26, 34)[i], ruh=(1, 1.06, 1.14, 1.06)[i], kab=(1, 1.06, 1.14, 1.06)[i]) for i, d in enumerate((0, .8, 1.6, .8))]
H['yuru'] = [kr0 | adim(f, hiz=10, kal=4.6, boy=31.2, sek=1.8) | dict(eg=7 + don(2 * f, 1), e1=(-9 + don(f, 2, 1.6), 34 + don(2 * f, .6)), sil=205 + don(2 * f, 1.2), e2=(20 + don(f, 5, -1.6), 41), pel=-117 + don(f, 4), kiv=-5 + don(f, 3, 1), fn=don(f, 12, 1), faz=f * 1.0472, bas=-1) for f in range(6)]
H |= agir_(kr0, 1.716, vyukari=dict(e1=(-15, 56), sil=132, ag=1, e2=(-4, 60), pel=-66, kiv=8, sal=9, kab=1.4), vorta=dict(e1=(13, 32), sil=-52, ag=1, e2=(21, 31), pel=-146, sal=7, kab=.7), vasagi=dict(e1=(24, 22), sil=-24, ag=1, e2=(14, 16), pel=-150, sal=-8),
           havada=[dict(yr=-60, e1=(-6, 64), sil=74, ag=1, e2=(-32, 40), pel=20, kiv=9, sal=10), dict(yr=-60, e1=(-24, 46), sil=112, ag=1, e2=(-34, 20), pel=52, kiv=7, sal=14)],
           sersem=[dict(k=(-3, 19), eg=12, bas=20, e1=(-13, 12), e2=(27, 13), p2=8, dus=(34, 3.4, 2, .72), ag=-1, pel=-104, pb=.62, kab=1.7, ruh=1.25, sal=-5), dict(k=(-2.6, 18), eg=17, bas=28, e1=(-11, 10), e2=(28, 11), p2=8, dus=(34, 3.4, 2, .72), ag=-1, pel=-100, pb=.6, kab=1.9, ruh=1.45, sal=-8, faz=1.6)],
           acik=[dict(e1=(-14, 62), sil=118, ag=1, e2=(26, 62), p2=40, pel=-70, kiv=8, kab=1.7, ruh=1.2, sal=8), dict(e1=(-24, 44), sil=158, ag=1, e2=(24, 46), p2=30, pel=-84, kab=1.4, sal=3)],
           yerde=dict(k=(8, 9), e1=(-24, 7), e2=(-20, 5), dus=(-38, 3.4, 178, .72), ag=1, pel=178, kiv=0, sal=0, kab=1.3))
sy = H['sersem'][1]; da = kr0 | dict(k=(-3, 20), eg=8, on=(14, 0), ar=(-17, 0), ay=(0, -62), e1=(17, 47), sil=-90, ag=1, iki=-9, pel=-112, pb=.7, kab=1.8, ruh=1.5)   # ölümde kılıcına dayanır
H['olum'] = [kr0 | dict(k=(-4, 32), eg=-18, bas=-14, e1=(-27, 53), sil=142, ag=1, e2=(30, 60), p2=40, on=(10, 0), ar=(-12, 0), ay=(12, 0), pel=-58, kiv=10, kab=2, ruh=1.7, can=2, faz=1, sal=10), da | dict(sn=1, can=3, faz=2, bas=16, tac=(None, None, (33, 57, -58)), pel=-128), da | dict(sn=2, k=(-3, 17), eg=18, e1=(18, 44), can=4, faz=3, bas=30, tac=(None, (27, 28, -74), (37, 5, -24)), pel=-150, pb=.8, coz=.36, kal_=1), kr0 | dict(bos=1, faz=4)]
H['cokus'] = [sy, sy | dict(sn=1, k=(-1, 15), eg=44, bas=12, e1=(27, 5), e2=(38, 6), can=2, faz=3, tac=(None, None, (47, 14, -70)), kab=1.6), sy | dict(sn=2, k=(-3, 10), eg=66, bas=4, e1=(28, 4), e2=(36, 4), on=(9, 0), ar=(-22, 0), ay=(0, -74), can=3, faz=4, tac=(None, (45, 9, -60), (58, 4.6, -24)), pel=176, coz=.36, kal_=1, kab=1.4), kr0 | dict(bos=2, faz=5)]
H['kukre'] = [kr0 | dict(k=(-1, 25), eg=30, bas=18, e1=(18, 30), e2=(27, 32), sil=-62, ag=1, on=(12, 0), ar=(-13, 0), pel=-116, kab=.25, ruh=.7, faz=1, sal=-7), kr0 | dict(k=(0, 33), eg=-14, bas=-12, e1=(17, 73), sil=62, ag=1, e2=(34, 52), p2=44, on=(13, 0), ar=(-13, 0), pel=-160, kiv=-8, kab=2, ruh=1.6, can=2, faz=2, isi=1, sal=9), kr0 | dict(k=(-1, 33.6), eg=-18, bas=-16, e1=(15, 78), sil=72, ag=1, e2=(35, 54), p2=52, on=(14, 0), ar=(-14, 0), pel=176, kiv=-9, pb=1.06, kab=2.4, ruh=1.9, can=4, faz=3.6, isi=3, sal=12)]
# üçlü: iki elle, sağ omuz arkasından geniş biçiş
v_ = dict(on=(22, 0), ar=(-14, 0), ay=(0, -28), pel=178, kiv=2); h = kr0 | dict(k=(-6, 31), eg=-8, bas=0, e1=(-15, 52), sil=163, ag=1, iki=-9, on=(8, 0), ar=(-15, 0), ay=(10, 0), pel=-92, kiv=4, fn=-12, faz=1, sal=5); v = kr0 | dict(k=(9, 27), eg=26, bas=-10, e1=(32, 36), sil=-6, ag=1, iki=-9, fn=20, faz=2, sal=-6, kab=1.3, **v_)
H['uclu'] = vur(kr0, h, v, v | dict(k=(9, 26), eg=31, e1=(27, 25), sil=-40, bas=-2, pel=168, fn=-8, faz=3, sal=5), dict(k=(-7.4, 30), eg=-11, e1=(-18, 52.6), sil=170, pel=-84, fn=-18, faz=2.6, sal=8)); H['uclu'][0] |= dict(ag=1, sil=196, e1=(-13, 42), iki=0)
# indir: kılıç göğe dikilir, yere gömülür
h = kr0 | dict(k=(-3, 34), eg=-12, bas=-6, e1=(2, 71), sil=100, ag=1, iki=-9, on=(11, 1), ar=(-12, 0), ay=(14, 0), pel=-70, kiv=8, fn=-12, faz=1, isi=1, sal=6); vi = kr0 | dict(k=(11, 22), eg=42, bas=-14, e1=(36, 28), sil=-21, ag=1, iki=-9, on=(25, 0), ar=(-15, 0), ay=(0, -34), pel=160, kiv=8, fn=18, faz=2, isi=2, sal=-10, kab=1.5)
H['indir'] = vur(kr0, h, vi, vi | dict(k=(11, 20.6), eg=46, e1=(35.6, 26), sil=-22, bas=-4, pel=176, kiv=0, isi=0, faz=3, sal=8), dict(k=(-4, 34.4), eg=-16, e1=(-1, 71.6), sil=108, pel=-60, fn=-18, isi=2, faz=2.6, sal=9)); H['indir'][0] |= dict(ag=1, sil=134, e1=(-9, 55), iki=-9)
# süpür: çömelip toprağı yalayan biçiş
h = kr0 | dict(k=(-6, 23), eg=20, bas=-8, e1=(-23, 25), sil=187, ag=1, iki=-9, on=(12, 0), ar=(-19, 0), ay=(0, -20), pel=-106, kiv=-6, pb=.86, fn=-12, faz=1, sal=4); v = kr0 | dict(k=(9, 20), eg=42, bas=-16, e1=(33, 13), sil=-3, ag=1, iki=-9, on=(26, 0), ar=(-16, 0), ay=(0, -40), pel=172, kiv=4, fn=20, faz=2, sal=-6)
H['supur'] = vur(kr0, h, v, v | dict(k=(8, 23), eg=26, e1=(27, 33), sil=38, bas=-4, pel=-168, kiv=-6, fn=-10, faz=3, sal=6), dict(k=(-7.4, 21.6), eg=24, e1=(-26, 23.4), sil=184, pel=-112, fn=-18, faz=2.6, sal=6)); H['supur'][0] |= dict(ag=1, sil=196, iki=0)
# mızraklar: kılıcı iki elle kaldırıp toprağa saplar; ruh ışığı namludan yere iner
h = kr0 | dict(k=(-1, 34), eg=-8, bas=-4, e1=(15, 80), sil=-91, ag=1, iki=-9, on=(9, 0), ar=(-10, 0), ay=(0, 0), pel=-72, kiv=6, fn=-6, faz=1, isi=1, sal=6); v = kr0 | dict(k=(3, 23), eg=20, bas=6, e1=(24, 42), sil=-90, ag=1, iki=-9, on=(16, 0), ar=(-15, 0), ay=(0, -40), pel=150, kiv=10, fn=12, faz=2, isi=3, kab=2, ruh=1.5, can=1, sal=-9)
H['mizraklar'] = vur(kr0, h, v, v | dict(k=(3, 22), eg=23, e1=(24, 40.6), pel=-176, kiv=0, faz=3, isi=2, can=2, sal=4), dict(k=(-2, 34.6), eg=-11, e1=(14, 82), pel=-64, faz=2.6, isi=2, sal=8), son=kr0 | dict(k=(1, 29), eg=10, e1=(21, 47), sil=-86, ag=1, iki=-9, on=(12, 0), ar=(-12, 0), pel=-118, faz=4)); H['mizraklar'][0] |= dict(ag=1, sil=-94, e1=(18, 62), e2=(24, 58), iki=0)
# kaybol: küle dönüp arkadan belirir; ense arkasından yükselen biçiş
h = kr0 | dict(k=(-3, 30), eg=-2, bas=-4, e1=(-10, 62), sil=176, ag=1, iki=-9, on=(10, 0), ar=(-13, 0), pel=-100, fn=-12, faz=1, isi=1, sal=5); v = kr0 | dict(k=(9, 28), eg=22, bas=-10, e1=(31, 41), sil=6, ag=1, iki=-9, fn=20, faz=2, isi=2, sal=-6, kab=1.5, **v_)
H['kaybol'] = [kr0 | dict(k=(0, 28), eg=14, bas=12, e1=(-6, 32), coz=.42, faz=1, can=1), h | dict(coz=.16, faz=1.6), h | dict(k=(-4.4, 29), eg=-6, sil=181, e1=(-13, 62.6), isi=2, faz=2.6), v, v | dict(k=(9, 28.6), eg=14, e1=(24, 60), sil=52, pel=-170, fn=-8, isi=0, faz=3, sal=7), ara(v, kr0, .5) | dict(ag=1, sil=-30, e1=(17, 36), iki=0, isi=0)]
# yağmur: kılıç yüz önünde selam durur, sonra göğe kalkıp bıçakları çağırır
h = kr0 | dict(k=(-1, 32), eg=2, bas=6, e1=(17, 45), sil=88, ag=1, iki=-9, on=(9, 0), ar=(-9, 0), pel=-98, fn=-6, faz=1, isi=1, kab=.5, sal=-3); v = kr0 | dict(k=(0, 34), eg=-12, bas=-14, e1=(17, 79), sil=82, ag=1, e2=(34, 55), p2=50, on=(12, 0), ar=(-12, 0), pel=-168, kiv=-8, fn=8, faz=2, isi=3, kab=2.2, ruh=1.7, can=2, sal=10)
H['yagmur'] = vur(kr0, h, v, v | dict(k=(0, 33.4), eg=-9, e1=(17, 77), pel=-158, faz=3.4, isi=3, can=3, sal=7), dict(k=(-1, 30.6), eg=6, e1=(17, 42), bas=12, isi=2, faz=2.6, kab=.3, sal=-6), son=kr0 | dict(k=(0, 31), eg=2, e1=(14, 58), sil=112, ag=1, pel=-92, faz=4)); H['yagmur'][0] |= dict(ag=1, sil=-30, e1=(18, 38), iki=0, e2=(26, 40))
# sahte: öküz duruşu; ucu oyuncunun yüzüne bakar, BEKLER, sonra saplar
h = kr0 | dict(k=(-7, 28), eg=-6, bas=4, e1=(-22, 50.4), sil=-2, kz_=44, ag=1, e2=(24, 47), p2=20, on=(9, 0), ar=(-19, 0), ay=(0, 0), pel=-100, fn=-8, faz=1, sal=3); v = kr0 | dict(k=(12, 25), eg=32, bas=-16, e1=(31, 43), sil=-4, ag=1, e2=(-4, 30), p2=8, on=(27, 0), ar=(-17, 0), ay=(0, -36), pel=177, kiv=1, fn=22, faz=2, sal=-8, kab=1.6)
H['sahte'] = vur(kr0, h, v, v | dict(k=(11, 25), eg=28, e1=(26, 40), sil=-10, bas=-6, pel=170, fn=-6, faz=3, sal=6), dict(k=(-8.4, 27), eg=-9, e1=(-25, 49.8), sil=-1, faz=2.6, pel=-96, sal=5)); H['sahte'][0] |= dict(ag=1, sil=214, e1=(-18, 48))
# hüküm: göğe sıçrar, kılıcı kazık gibi tutup üstüne iner
hv = dict(on=(9, 11), ar=(-10, 8), ay=(-30, -52), yr=-60); h = kr0 | dict(k=(0, 33), eg=-6, bas=8, e1=(12, 76), sil=-94, ag=1, iki=-9, pel=62, kiv=4, fn=0, faz=1, isi=1, sal=-6, **hv); v = kr0 | dict(k=(-3, 20), eg=26, bas=8, e1=(16, 41), sil=-90, ag=1, iki=-9, on=(16, 0), ar=(-18, 0), ay=(0, -56), pel=136, kiv=14, fn=0, faz=3, isi=3, kab=2.2, ruh=1.7, can=2, sal=-10)
H['hukum'] = [kr0 | dict(k=(-1, 21), eg=28, bas=6, e1=(12, 34), sil=-110, ag=1, on=(10, 0), ar=(-12, 0), e2=(22, 32), pel=-112, faz=1, sal=-6, kab=.5), h, h | dict(k=(0, 33.6), eg=-10, e1=(11, 79), pel=74, faz=2.4, isi=2, sal=-9), v, v | dict(k=(-3, 19), eg=29, e1=(16, 39.6), pel=172, kiv=2, faz=4, isi=1, can=1, sal=7), kr0 | dict(k=(0, 28), eg=12, e1=(17, 47), sil=-88, ag=1, iki=-9, on=(12, 0), ar=(-12, 0), pel=-120, faz=5)]
TUR['kral'] = (kral, H, ('havada', ('hukum', 1), ('hukum', 2)))
# ============ BASKI ============
def gorsel(t, a, i):
    f, h, u = TUR[t]; T = f(h[a][i]); return T.bitir(taban=-99 if u == 1 or u != 0 and (a in u or (a, i) in u) else -4), T.kx, T.h - T.ky
def atlas(t): return {f'{t}_{a}_{i}': gorsel(t, a, i) for a, ps in TUR[t][1].items() for i in range(len(ps))}
ATLAS = {t: (lambda t=t: atlas(t)) for t in TUR}
