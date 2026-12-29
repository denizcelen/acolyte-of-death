# 1. bölgenin düşmanları ve kukla. Her tür: kendi silüeti, kendi gözü.
from cizer import *
def D(k=(0, 19), eg=14, e1=(12, 20), e2=(7, 17), on=(6, 0), ar=(-6, 0), bas=0, sil=60, ger=0, kal=None, ay=(0, 0), ok=1, bz=-110, don=0):
    return dict(k=k, eg=eg, e1=e1, e2=e2, on=on, ar=ar, bas=bas, sil=sil, ger=ger, kal=kal, ay=ay, ok=ok, bz=bz, don=don)
def ara(a, b, t):
    r = {}
    for q in a:
        x, y = a[q], b[q]
        r[q] = (x if t < .5 else y) if q in ('kal', 'ok') and (x is None or y is None or q == 'ok') else lerp(x, y, t) if isinstance(x, tuple) else x + (y - x) * t
    return r
def bacak(T, k, p, l, r, m, m2, ayak, kl=2.):
    for a, x, z, mm, ac in ((p['ar'], -kl, -5, m2, p['ay'][1]), (p['on'], kl, 3, m, p['ay'][0])):
        dz, bi = ik(top(k, (x, -1)), (a[0], a[1] + 2.6), l, l, 1); T.kapsul(top(k, (x, -1)), dz, r, r * .8, mm, z); T.kapsul(dz, bi, r * .8, r * .65, mm, z + .5); T.kapsul(top(bi, yon(ac, -1)), top(bi, yon(ac, 4.5)), 2.3, 1.6, ayak, z + 1)
def donus(b, q): c, s = math.cos(math.radians(q)), math.sin(math.radians(q)); return lambda x, y: (b[0] + x * c - y * s, b[1] + x * s + y * c)
# --- Ayaklanan: kambur, uzun kollu, kemik pençeli ceset; kefen şeridi; biri iri biri küçük iki soluk sarı göz
def ayaklanan(p):
    T = Tuval(150, 110, 72, 22); k = p['k']; om = top(k, yon(90 - p['eg'] - 12, 13)); b = top(om, yon(62 - p['eg'] - p['bas'], 8.5)); r = donus(b, -p['eg'] * .5 - p['bas'])
    bacak(T, k, p, 9.4, 3., 'curuk', 'curuk', 'curuk')
    T.kapsul(k, om, 4.6, 6.6, 'curuk', 0); T.kapsul(top(k, (-1.5, 3)), top(om, (-3.5, 1)), 4.6, 5.4, 'curuk', .5)
    for i in range(3): q = lerp(k, om, .35 + .25 * i); T.kapsul(top(q, (1, 0)), top(q, (5.6, -1)), .9, .8, 'kemik', 6)
    T.kapsul(top(k, (0, 1)), top(k, (0, -5)), 5., 5.4, 'bez', 2); 
    for x, h in ((-5, 6), (-1, 9), (3, 5)): T.cokgen([top(k, (x - 2, -8)), top(k, (x + 3, -8)), top(k, (x - 1, -9 - h))], 'bez', 1, 3, False)
    q = top(k, (-4, 2)); n = [q]
    for i in range(5): n.append(top(n[-1], yon(p['bz'] + 9 * math.sin(i * 1.4) * 2, 3.6)))
    T.serit(n, [3, 3.4, 3, 3.2, 2.6, 1.4], 'bez', 5, (2, 3))
    for o, e, z, z2 in ((top(om, (-1, -1)), p['e2'], -4, -2), (top(om, (1.5, -2)), p['e1'], 6, 10)):
        dr, h = ik(o, e, 10.4, 10.6, -1); T.kapsul(o, dr, 3.2, 2.2, 'curuk', z); T.kapsul(dr, h, 2.1, 2.5, 'curuk', z, z2); dx, dy = h[0] - dr[0], h[1] - dr[1]; a = math.degrees(math.atan2(dy, dx))
        for j in (-26, 0, 24): m = top(h, yon(a + j, 2)); T.kapsul(m, top(m, yon(a + j * .6 - 8, 6.2)), 1.25, .4, 'kemik', z2 + 2)
    T.elips(r(0, 0), 6.3, 6.6, 'curuk', 9); T.kapsul(r(1.5, -5.2), r(6, -6.6 - p['ger']), 2.2, 1.7, 'kemik', 9.5); T.elips(r(3.8, -3.2 - p['ger'] * .4), 2.6, 1.4 + p['ger'] * .5, 'gece', 16)
    T.kapsul(r(-5, 4.6), r(3, 5.8), 1.6, 1.4, 'bez', 13)
    g = r(2.2, .8); T.elips(g, 2.3, 2.3, 'gece', 16.5); T.nokta(g[0] - .5, g[1] + .8, 'kor', 3, 99, 2, 2); g = r(5.4, 1.); T.nokta(g[0], g[1], 'kor', 2, 99, 1, 1); return T
b0 = D(); Y = {}
Y['bekle'] = [D(k=(0, 19 - d), e1=(12, 19 - d), e2=(7, 15 + d), bz=-110 + 8 * d) for d in (0, .8, 1.5, .8)]
def yuru(f, n=6, hiz=8, **q):
    a = 2 * math.pi * f / n; c = lambda t: (hiz * math.cos(t), max(0, 4 * math.sin(t))); return D(k=(1, 18.5 + abs(math.cos(a))), on=c(-a), ar=c(-a + math.pi), **q)
Y['yuru'] = [yuru(f, eg=20, e1=(14 + 2 * math.sin(f), 20), e2=(11, 17 - math.sin(f)), bas=4 * math.sin(f * 1.05), bz=-140) for f in range(6)]
pk = D(k=(-4, 18), eg=-8, e1=(-8, 38), e2=(8, 16), on=(6, 0), ar=(-9, 0), bas=-12, ger=2, bz=-80); pv = D(k=(7, 14), eg=44, e1=(27, 13), e2=(-3, 14), on=(16, 0), ar=(-10, 0), bas=-20, ger=3, bz=175, ay=(0, -20)); ps = pv | dict(e1=(17, 4), eg=52)
Y['pence'] = [ara(b0, pk, .6), pk, pk | dict(k=(-5, 17), e1=(-10, 37)), pv, ps, ara(ps, b0, .5)]
tk = D(k=(-6, 11), eg=30, e1=(2, 5), e2=(-4, 4), on=(5, 0), ar=(-13, 0), bas=-26, ger=0, bz=-150, ay=(0, -30)); tv = D(k=(4, 18), eg=62, e1=(26, 24), e2=(24, 16), on=(-6, 8), ar=(-16, 7), bas=-40, ger=4, bz=178, ay=(-40, -50)); ts = D(k=(4, 9), eg=58, e1=(22, 3), e2=(16, 2), on=(9, 0), ar=(-12, 0), bas=-20, bz=170)
Y['atilma'] = [ara(b0, tk, .6), tk, tk | dict(k=(-8, 10)), tv, ts, ara(ts, b0, .5)]
def tepkiler(taban, Q):   # vuruş yönüne göre 3 poz + havada + sersem + ölüm
    d = lambda **q: taban | q
    Q['vyukari'] = [d(k=(-4, 21), eg=-34, e1=(8, 36), e2=(-12, 32), bas=-26, on=(5, 3), ar=(-8, 0), ay=(20, 0), ger=3, bz=-60)]
    Q['vorta'] = [d(k=(-6, 17), eg=34, e1=(16, 24), e2=(12, 22), bas=-10, on=(4, 0), ar=(-11, 0), ger=3, bz=-20)]
    Q['vasagi'] = [d(k=(-1, 13), eg=54, e1=(13, 4), e2=(1, 4), bas=18, on=(7, 0), ar=(-9, 0), ger=1, bz=-170)]
    Q['havada'] = [d(k=(-2, 17), eg=-62, e1=(-16, 36), e2=(-22, 22), bas=-20, on=(13, 20), ar=(8, 12), ay=(40, 30), ger=3, bz=30), d(k=(0, 15), eg=-84, e1=(-24, 26), e2=(-24, 12), bas=-14, on=(15, 16), ar=(15, 9), ay=(50, 40), ger=3, bz=70)]
    Q['sersem'] = [d(k=(-1, 14), eg=30, e1=(9, 7), e2=(0, 7), bas=24, on=(7, 0), ar=(-7, 0), ger=2, bz=-100), d(k=(1, 14), eg=36, e1=(11, 6), e2=(3, 6), bas=30, on=(7, 0), ar=(-7, 0), ger=2, bz=-90)]
    y = d(k=(-6, 4), eg=-88, e1=(-26, 5), e2=(-14, 3), bas=-4, on=(10, 1), ar=(6, 0), ay=(70, 60), ger=3, bz=0); Q['yerde'] = [y]
    Q['olum'] = [ara(Q['vyukari'][0], y, .35), ara(Q['vyukari'][0], y, .75), y, y | dict(k=(-6, 2.5))]
    Q['cokus'] = [Q['sersem'][1], d(k=(0, 8), eg=48, e1=(12, 3), e2=(4, 3), bas=30, on=(8, 0), ar=(-10, 0), ay=(0, -50)), d(k=(0, 5), eg=80, e1=(20, 2), e2=(14, 2), bas=20, on=(4, 0), ar=(-14, 0), ay=(0, -70)), d(k=(0, 3.5), eg=92, e1=(20, 2), e2=(14, 2), bas=10, on=(2, 0), ar=(-14, 0), ay=(0, -80))]
tepkiler(b0, Y); _y = Y['yerde'][0]
_h = D(k=(-8, 5), eg=70, e1=(6, 7), e2=(2, 3), on=(-14, 2), ar=(-20, 0), ay=(-60, -70), bas=-34, ger=2, bz=176); _v = _h | dict(k=(2, 5), e1=(26, 9), e2=(22, 5), on=(-6, 2), ar=(-13, 0), ger=4)   # imza: yerdeyken bacağa tutunur
Y['tutun'] = [ara(_y, _h, .6), _h, _h | dict(k=(-10, 5), e1=(4, 12), bas=-44, ger=4), _v, _v | dict(k=(0, 5), e1=(22, 6)), ara(_v, b0, .5)]
# --- Kalkanlı: mezar taşından kalkan, paslı kova miğfer, tek yatay kor yarık
def kalkanli(p):
    T = Tuval(150, 116, 72, 22); k = p['k']; om = top(k, yon(90 - p['eg'], 13)); b = top(om, yon(90 - p['eg'] - p['bas'], 8.5)); r = donus(b, -p['eg'] * .6 - p['bas'])
    bacak(T, k, p, 9.2, 4.2, 'pas', 'pas', 'pas', 3.); T.kapsul(k, om, 6.2, 8., 'pas', 0); T.kapsul(top(k, (0, 1)), top(k, (0, -5)), 6.4, 7., 'deri', 1)
    for i in range(3): T.kapsul(top(k, (-5 + 4.6 * i, -3)), top(k, (-5.6 + 4.9 * i, -9)), 2.1, 1.7, 'pas', 6)
    o1, o2 = top(om, (2, -1)), top(om, (-1, 0)); dr, h = ik(o2, p['e2'], 9, 9, -1)
    T.kapsul(o2, dr, 3.8, 3.2, 'pas', -4); T.kapsul(dr, h, 3.2, 3., 'pas', -3); u = yon(p['sil']); n = (-u[1], u[0]); S = lambda x, y: (h[0] + u[0] * x + n[0] * y, h[1] + u[1] * x + n[1] * y)
    T.kapsul(S(-4, 0), S(4, 0), 1.3, 1.3, 'deri', -1); T.kapsul(S(3.5, -3.6), S(3.5, 3.6), 1.3, 1.3, 'altin', 0); T.cokgen([S(4, -2.4), S(19, -3), S(22, -4), S(25, 0), S(20, 2), S(4, 2)], 'celik', 1, 0); T.cokgen([S(4, 0), S(23, -1), S(20, 2), S(4, 2)], 'celik', 2, .1, False)
    T.elips(top(om, (-4, 1)), 5.4, 4.6, 'pas', -1)
    T.kapsul(r(0, -4), r(0, 4.6), 6.4, 6., 'pas', 9); T.kapsul(r(-6, 6.6), r(5.6, 6.6), 1.5, 1.5, 'altin', 12); T.kapsul(r(-1, 8), r(-3, 12.5), 2., .7, 'altin', 11)
    T.kapsul(r(-1, .6), r(6, .4), 1.7, 1.5, 'gece', 16.5)
    for x in (1.5, 3.2, 4.9): g = r(x, .5); T.nokta(g[0], g[1] + .4, 'kor', 3 if x > 4 else 2, 99, 2, 1)
    dr, h = ik(o1, p['e1'], 9, 9, -1); T.kapsul(o1, dr, 4, 3.4, 'pas', 8); T.kapsul(dr, h, 3.4, 3.2, 'pas', 9)
    q = p['don']; K = donus(h, q); w = 9.5     # kalkan: yuvarlak başlı mezar taşı
    g = [(-w, -17), (w, -17), (w, 8), (w * .8, 13.5), (w * .4, 16.5), (-w * .4, 16.5), (-w * .8, 13.5), (-w, 8)]
    T.cokgen([K(x * .62 + 2, y) for x, y in g], 'tas', 0, 14.); T.cokgen([K(x * .62, y) for x, y in g], 'tas', 2, 15.); T.cokgen([K(x * .62 * .74 + .4, y * .84 - .4) for x, y in g], 'tas', 1, 15.1, False)
    T.cokgen([K(-w * .62, 8), K(-w * .5, 13.5), K(-w * .25, 16.5), K(w * .25, 16.5), K(w * .2, 14.6), K(-w * .22, 14.4), K(-w * .4, 11)], 'tas', 3, 15.2, False)
    for a, c in (((0, 9), (0, -4)), ((-3, 5), (3, 5))): T.kapsul(K(*a), K(*c), .9, .9, 'kemik', 15.4)
    T.kapsul(K(3.5, -6), K(1, -11), .5, .4, 'gece', 16); T.kapsul(K(1, -11), K(3, -15), .4, .4, 'gece', 16); return T
k0 = D(k=(0, 19), eg=4, e1=(12, 20), e2=(-10, 20), on=(8, 0), ar=(-8, 0), sil=70); K = {}
K['bekle'] = [k0 | dict(k=(0, 19 - d), e1=(12, 20 - d), e2=(-10, 20 - d), sil=70 + 4 * d) for d in (0, .7, 1.3, .7)]
K['yuru'] = [yuru(f, hiz=7, eg=7, e1=(13, 20 + math.sin(f)), e2=(-9, 20), sil=74) for f in range(6)]
ik1 = k0 | dict(k=(-9, 14), eg=-22, e1=(-3, 23), e2=(-16, 14), sil=200, don=24, on=(7, 1), ar=(-16, 0), ay=(22, 0)); iv1 = k0 | dict(k=(9, 15), eg=30, e1=(26, 21), don=-10, on=(18, 0), ar=(-11, 0), ay=(0, -24), e2=(-6, 16), sil=150)
K['itme'] = [ara(k0, ik1, .6), ik1, ik1 | dict(k=(-10, 13), don=28), iv1, iv1 | dict(k=(8, 15)), ara(iv1, k0, .5)]
sk = k0 | dict(k=(-4, 19), eg=-14, e1=(2, 17), e2=(-9, 38), sil=128, don=16, on=(8, 0), ar=(-10, 0)); sv = k0 | dict(k=(9, 14), eg=36, e1=(-2, 16), e2=(25, 19), sil=-10, don=30, on=(17, 0), ar=(-11, 0), ay=(0, -24)); ss = sv | dict(e2=(20, 8), sil=-34, eg=44)
K['kilic'] = [ara(k0, sk, .6), sk, sk | dict(k=(-5, 18), sil=136), sv, ss, ara(ss, k0, .5)]
ck = k0 | dict(k=(-5, 21), eg=-18, e1=(1, 50), e2=(-9, 46), don=78, sil=120, on=(8, 2), ar=(-10, 0), ay=(20, 0), bas=8); cv = k0 | dict(k=(10, 12), eg=46, e1=(27, 17), e2=(8, 14), don=-6, sil=-60, on=(18, 0), ar=(-12, 0), ay=(0, -30), bas=-14)
K['cakma'] = [ara(k0, ck, .55), ck, ck | dict(k=(-6, 22), e1=(-1, 51), don=84), cv, cv | dict(k=(10, 11), e1=(27, 15)), ara(cv, k0, .5)]
K['acik'] = [k0 | dict(k=(-4, 17), eg=-20, e1=(-6, 32), e2=(-18, 24), don=40, sil=130, ar=(-12, 0)), k0 | dict(k=(-3, 16), eg=-12, e1=(-4, 28), e2=(-17, 18), don=52, sil=160, ar=(-12, 0))]
tepkiler(k0, K)
for q in ('vyukari', 'havada', 'olum', 'yerde'):
    K[q] = [x | dict(don=60, sil=150) for x in K[q]]
K['sersem'] = [x | dict(e1=(13, 14), don=-24, e2=(-6, 8), sil=-70) for x in K['sersem']]; K['cokus'] = [x | dict(don=-70 if i > 1 else -30, sil=-20) for i, x in enumerate(K['cokus'])]
# --- Kemik Okçu: ince uzun iskelet, kendi boyunda kemik yay, sırtında dik oklar, tek dikey lila göz
def okcu(p):
    T = Tuval(150, 116, 72, 22); k = top(p['k'], (0, 4)); om = top(k, yon(90 - p['eg'], 15)); b = top(om, yon(90 - p['eg'] - p['bas'], 8)); r = donus(b, -p['eg'] * .5 - p['bas'])
    bacak(T, k, p, 11.4, 1.9, 'kemik', 'kemik', 'kemik', 1.6); q = yon(90 - p['eg'])
    for i, o in enumerate((-3, 0, 3)): a = top(om, (-4 + o * .4, -7)); T.kapsul(a, top(a, yon(104 - p['eg'] + o * 5, 21)), .8, .8, 'ahsap', -7); T.kapsul(top(a, yon(104 - p['eg'] + o * 5, 18)), top(a, yon(104 - p['eg'] + o * 5, 23)), 1.8, .8, 'lila', -6.9, kay=-.2)
    T.kapsul(top(om, (-6, -10)), top(om, (-4.5, 2)), 2.8, 3.4, 'deri', -6); T.kapsul(k, om, 1.8, 1.8, 'kemik', 0); T.elips(top(k, (0, 0)), 4., 2.8, 'kemik', 1); T.elips(top(om, (.5, -5)), 5.6, 6.6, 'gece', 1, -p['eg'])
    for i in range(4): c = top(om, (q[0] * (-1.5 - 2.7 * i), q[1] * (-1.5 - 2.7 * i))); w = (5.8, 5.9, 5.2, 4)[i]; T.kapsul(top(c, (-w, .6)), top(c, (w, -.6)), 1.05, 1.05, 'kemik', 7.5)
    T.cokgen([top(k, (-5, 1)), top(k, (4, 1)), top(k, (3, -7)), top(k, (0, -4)), top(k, (-2, -11)), top(k, (-5, -5))], 'lila', 0, 4)
    o1, o2 = top(om, (1, -1)), top(om, (-1, -1)); dr, h2 = ik(o2, p['e2'], 9.6, 9.6, -1)
    dr1, h = ik(o1, p['e1'], 9.8, 9.8, -1); T.kapsul(o1, dr1, 1.7, 1.5, 'kemik', -3); T.kapsul(dr1, h, 1.5, 1.6, 'kemik', -2)
    u = yon(p['sil'] - 60); n = (-u[1], u[0]); S = lambda x, y: (h[0] + u[0] * x + n[0] * y, h[1] + u[1] * x + n[1] * y); g = p['ger']; uc = 18.5 - g * .22; ge = -5 - g * .28
    yay = [(ge, uc), (0, 12), (2.6, 5), (1, 0), (2.6, -5), (0, -12), (ge, -uc)]
    for i in range(6): T.kapsul(S(*yay[i]), S(*yay[i + 1]), (1, 1.6, 1.9, 1.9, 1.6, 1)[i], (1.6, 1.9, 1.6, 1.6, 1.9, 1)[i] if i < 5 else .8, 'kemik', 10)
    kr = h2 if g > 1 else S(ge, 0)
    for s in (1, -1): T.kapsul(S(ge, s * uc), kr, .5, .5, 'lila', 9.5, kay=-.1)
    if p['ok']: d = (h[0] - kr[0], h[1] - kr[1]); L = math.hypot(*d) or 1; d = (d[0] / L, d[1] / L); uu = top(h, (d[0] * 7, d[1] * 7)); T.kapsul(kr, uu, .8, .8, 'ahsap', 11); T.kapsul(uu, top(uu, (d[0] * 5, d[1] * 5)), 2, .3, 'celik', 11.5)
    T.kapsul(o2, dr, 1.8, 1.6, 'kemik', 8); T.kapsul(dr, h2, 1.6, 1.7, 'kemik', 11); T.elips(h2, 1.9, 1.9, 'kemik', 12.5)
    T.elips(r(0, .8), 5.8, 6.4, 'kemik', 9); T.kapsul(r(1.5, -4.2), r(4.6, -5), 2.4, 2., 'kemik', 9.5); T.kapsul(r(-3, 6), r(-8, 11), 1.4, .4, 'kemik', 8); T.kapsul(r(1, 7), r(0, 12.5), 1.3, .4, 'kemik', 8)
    T.elips(r(3, .8), 1.9, 3.3, 'gece', 17); a = r(3.2, 2.2); T.nokta(a[0], a[1], 'lila', 3, 99, 1, 3); T.kapsul(r(2, -3.7), r(5.4, -3.9), .5, .5, 'gece', 17); return T
o0 = D(k=(0, 19), eg=2, e1=(13, 27), e2=(3, 22), on=(5, 0), ar=(-5, 0), sil=60, ok=0); O = {}
O['bekle'] = [o0 | dict(k=(0, 19 - d), e1=(13, 27 - d), e2=(3, 22 - d), sil=58 + 3 * d) for d in (0, .6, 1.2, .6)]
O['yuru'] = [yuru(f, hiz=8, eg=6, e1=(13, 26), e2=(4, 22), sil=62, ok=0) for f in range(6)]
g1 = o0 | dict(k=(-2, 17), eg=-4, e1=(17, 32), e2=(-9, 33), sil=60, ger=14, ok=1, on=(9, 0), ar=(-9, 0)); g2 = g1 | dict(e2=(-3, 33), ger=7); at = g1 | dict(e2=(-13, 30), ger=0, ok=0, k=(-4, 17), eg=-8)
O['duz'] = [g2, g1, g1 | dict(ger=16, e2=(-10, 33), k=(-3, 16)), at, at | dict(e2=(-10, 24)), ara(at, o0, .6)]
y1 = g1 | dict(eg=-22, e1=(9, 45), e2=(-13, 27), sil=112, bas=-22); O['yay'] = [ara(g2, y1, .6) | dict(ok=1), y1, y1 | dict(ger=17, k=(-3, 15)), y1 | dict(ger=0, ok=0, e2=(-18, 24)), y1 | dict(ger=0, ok=0, e2=(-12, 20)), ara(y1 | dict(ger=0, ok=0), o0, .6)]
O['sicra'] = [o0 | dict(k=(0, 13), eg=20, on=(6, 0), ar=(-6, 0)), o0 | dict(k=(0, 23), eg=22, on=(9, 12), ar=(3, 9), ay=(-20, -40), e2=(-8, 24)), o0 | dict(k=(0, 14), eg=12, on=(8, 0), ar=(-8, 0))]
tepkiler(o0, O)
for q in O:
    if q[0] == 'v' or q in ('havada', 'olum', 'yerde', 'cokus', 'sersem'): O[q] = [x | dict(ger=0, ok=0, k=(x['k'][0], max(0, x['k'][1] - (3 if q in ('olum', 'yerde', 'cokus') else 0)))) for x in O[q]]
# --- Kukla: his odasının talim mankeni; kazığa bağlı saman çuval, kova baş
def kukla(p):
    T = Tuval(120, 100, 60, 22); q = p['eg']; k = (0, 14); r = donus(k, -q)
    T.kapsul((0, -3), (0, 12), 2.2, 2., 'ahsap', -2); T.kapsul((-9, 0), (9, 0), 2.2, 2.2, 'ahsap', -1); T.kapsul((-7, 1), (0, 8), 1.4, 1.4, 'ahsap', -2.5); T.kapsul((7, 1), (0, 8), 1.4, 1.4, 'ahsap', -2.5)
    a = p['bas']; T.kapsul(r(-15, 17 - a * .3), r(15, 17 + a * .3), 1.7, 1.7, 'ahsap', 3)
    for x in (-15, 15):
        for d in (-22, 0, 22): e = r(x, 17 + a * .3 * (1 if x > 0 else -1)); T.kapsul(e, top(e, yon((0 if x > 0 else 180) - q + d, 5)), 1.1, .5, 'saman', 3.2)
    T.kapsul(r(0, 2), r(0, 17), 7.2, 8., 'saman', 0); T.kapsul(r(-7, 9), r(7, 8), 1.2, 1.2, 'deri', 8.2); T.kapsul(r(-6, 3), r(6, 4), 1., 1., 'deri', 7.8)
    T.elips(r(1, 14), 3.6, 3.6, 'bez', 6); T.elips(r(1, 14), 1.8, 1.8, 'kemik', 8.5)
    for d in (-30, -10, 14, 32): T.kapsul(r(0, 1), top(r(0, 1), yon(-90 - q + d, 7)), 1.4, .5, 'saman', -1)
    R = donus(r(0, 28), -q * 1.5 - a); T.kapsul(R(0, -4), R(0, 4), 5.2, 6.2, 'tas', 4); T.kapsul(R(-6, 5.6), R(6, 5.6), 1.4, 1.4, 'pas', 9)
    for x in (.5, 4.): u = R(x, 0); T.kapsul(top(u, (-1.1, 1.1)), top(u, (1.1, -1.1)), .5, .5, 'gece', 14); T.kapsul(top(u, (-1.1, -1.1)), top(u, (1.1, 1.1)), .5, .5, 'gece', 14)
    return T
U = dict(bekle=[D(eg=0, bas=0)], vyukari=[D(eg=-16, bas=-24), D(eg=9, bas=9), D(eg=-4, bas=-4)], vorta=[D(eg=20, bas=12), D(eg=-10, bas=-10), D(eg=5, bas=5)], vasagi=[D(eg=28, bas=36), D(eg=-12, bas=-14), D(eg=6, bas=6)])
TUR = dict(ayaklanan=(ayaklanan, Y), kalkanli=(kalkanli, K), okcu=(okcu, O), kukla=(kukla, U))
def kare(t, a, i): f, h = TUR[t]; return f(h[a][i]).bitir(taban=-99 if a in ('havada', 'sicra') else -4)
