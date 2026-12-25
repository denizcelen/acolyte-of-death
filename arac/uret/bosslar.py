# On boss'un (Örs Kardeşler iki kişi: 11 atlas) bütün animasyonları. Her boss: kendi silüeti, baskın malzemesi ve ışığı. Ortak parçalar iskelet.py'de.
import copy
from iskelet import *
from iskelet import _maske
for _a, _t in dict(mum=(0x7a4a34, 0xb98a5a, 0xe8cf98, 0xfff4cf), toprak=(0x211c26, 0x423b38, 0x6b644e, 0xa09a70), yarasa=(0x15101f, 0x2c2342, 0x4a3d6b, 0x7d70a4), kan=(0x3d0a1a, 0x7d1628, 0xc22f3a, 0xff8a66), solgun=(0x4a5266, 0x8e9aa0, 0xc9d2c4, 0xf2f6e4),
                   kavruk=(0x3c1f26, 0x77392f, 0xb46c44, 0xeab06c), ocak=(0x191722, 0x34313f, 0x5c5766, 0x958f9a), kulten=(0x3b3447, 0x766a74, 0xb8aa9e, 0xe9ddc6)).items():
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
# ============ BASKI ============
def gorsel(t, a, i):
    f, h, u = TUR[t]; T = f(h[a][i]); return T.bitir(taban=-99 if u == 1 or u != 0 and (a in u or (a, i) in u) else -4), T.kx, T.h - T.ky
def atlas(t): return {f'{t}_{a}_{i}': gorsel(t, a, i) for a, ps in TUR[t][1].items() for i in range(len(ps))}
ATLAS = {t: (lambda t=t: atlas(t)) for t in TUR}
