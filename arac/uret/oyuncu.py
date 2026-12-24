# Ölüm çırağı + tırpan: pozlar piksel cinsinden, el ve ayak konumu verilir, dirsek ve diz kendisi bulunur.
import math
from cizer import *
def P(k=(0, 21), eg=4, el=(9, 25), sil=62, ag=1, el2=-11, on=(6, 0), ar=(-5, 0), bas=0, pel=-100, kiv=-8, atki=-150, atk2=14, ay=(0, 0), tut=0):
    return dict(k=k, eg=eg, el=el, sil=sil, ag=ag, el2=el2, on=on, ar=ar, bas=bas, pel=pel, kiv=kiv, atki=atki, atk2=atk2, ay=ay, tut=tut)
def ara(a, b, t):
    r = {}
    for q in a:
        x, y = a[q], b[q]
        if q == 'ag': r[q] = x if t < .5 else y
        elif q in ('pel', 'atki'): r[q] = x + ((y - x + 180) % 360 - 180) * t   # kumaş kısa yoldan döner
        elif isinstance(x, tuple) and isinstance(y, tuple): r[q] = lerp(x, y, t)
        elif isinstance(x, tuple) or isinstance(y, tuple): r[q] = x if t < .5 else y
        else: r[q] = x + (y - x) * t
    return r
def ciz(p, T=None):
    T = T or Tuval(); k = p['k']; eg = p['eg']; om = top(k, yon(90 - eg, 14)); bas = top(om, yon(90 - eg - p['bas'], 9)); L = 10.2
    # arka bacak, ön bacak (diz hep öne)
    for a, kal, z, m, ac in ((p['ar'], -2, -5, 'cuppe2', p['ay'][1]), (p['on'], 2, 3, 'cuppe', p['ay'][0])):
        h = top(k, (kal, -1)); bi = (a[0], a[1] + 3); dz, bi = ik(h, bi, L, L, 1); T.kapsul(h, dz, 4.2, 3.4, m, z); T.kapsul(dz, bi, 3.3, 2.5, 'deri', z + .5)
        T.kapsul(top(bi, yon(ac, -1.5)), top(bi, yon(ac, 4)), 2.7, 2.0, 'deri', z + 1)
        T.kapsul(lerp(dz, bi, .15), lerp(dz, bi, .3), 3.5, 3.4, 'kemik', z + 1.2)
    # pelerin: omuzdan geriye, ucu yırtık
    q = top(om, (-3.5, 1)); a = p['pel']; nk = [q]
    for i in range(6): nk.append(top(nk[-1], yon(a + p['kiv'] * i, 4.6)))
    uc = T.serit(nk, [6, 9, 11, 12.5, 14, 15, 15.5], 'pelerin', -7, (0, 1, 2, 1, 2)); d = yon(a + p['kiv'] * 5, 1)
    for u, b in ((.1, 4), (.36, 7), (.62, 3), (.88, 6)):
        s = uc(u); T.cokgen([uc(u - .13), uc(u + .13), top(s, (d[0] * b, d[1] * b))], 'pelerin', 1, -7.3, False)
    # gövde + etek
    T.kapsul(k, om, 5.4, 6.2, 'cuppe', 0); T.kapsul(top(k, (0, 1)), top(k, (-1 - eg * .08, -7)), 5.2, 6.6, 'cuppe', .5)
    for x, b in ((-6, 4), (-1, 6), (4, 4)): T.cokgen([top(k, (x - 2 - eg * .08, -11)), top(k, (x + 3 - eg * .08, -11)), top(k, (x - eg * .1, -12 - b))], 'cuppe', 1, 1.5, False)
    b1 = yon(90 - eg, 1); T.kapsul(top(k, (-4.6, 1.6)), top(k, (4.8, .6)), 1.5, 1.5, 'altin', 5.2); T.elips(top(k, (3.4, .8)), 2.2, 2.4, 'kemik', 6.5)
    # silah: tutan elden sap; ağız sapın saat yönü tarafında (ag=-1 ters)
    e = p['el']; u = yon(p['sil']); n = (u[1] * p['ag'], -u[0] * p['ag']); S = lambda x, y=0: (e[0] + u[0] * x + n[0] * y, e[1] + u[1] * x + n[1] * y)
    zs = 9 if p['tut'] == 0 else -4
    # arka kol sapı ikinci yerden tutar ya da serbest
    o2 = top(om, (-1.5, -2)); h2 = p['el2'] if isinstance(p['el2'], tuple) else S(p['el2']); dr, h2 = ik(o2, h2, 8.6, 8.4, -1)
    T.kapsul(o2, dr, 3.4, 2.8, 'cuppe2', -4, 0); T.kapsul(dr, h2, 2.9, 3.2, 'cuppe2', 0, zs - 1); T.elips(h2, 2.4, 2.4, 'kemik', zs + 1)
    T.kapsul(S(-17), S(27), 1.25, 1.25, 'ahsap', zs); T.kapsul(S(-19), S(-16), 1.9, 1.5, 'altin', zs + .5); T.kapsul(S(22), S(27.5), 2., 2.2, 'altin', zs + .6)
    dis = [(27, -3), (31, 3), (31.5, 9), (29, 15), (24, 20.5), (17, 24)]; ic = [(17, 24), (23, 17.5), (26, 12.5), (26.6, 8), (25, 2), (24, -1.5)]
    T.cokgen([S(*x) for x in dis + ic], 'celik', 2, zs + 1.5); T.cokgen([S(x - 2.2, y - .6) if i < 5 else S(x, y) for i, (x, y) in enumerate(dis[1:])] + [S(*x) for x in ic[:4]], 'celik', 1, zs + 1.6, False)
    for i in range(1, 5): T.kapsul(S(*dis[i]), S(*dis[i + 1]), .75, .6, 'celik', zs + 3, kay=.6)
    # ön kol
    o1 = top(om, (1.5, -2.5)); dr, e1 = ik(o1, e, 8.8, 8.6, -1); T.kapsul(o1, dr, 3.7, 3., 'cuppe', 7, 9); T.kapsul(dr, e1, 3.1, 3.7, 'cuppe', 9, zs + 1.5); T.elips(e1, 2.6, 2.5, 'kemik', zs + 3)
    T.elips(top(o1, (-.5, 1.4)), 4.6, 3.9, 'kemik', 10, -20 - eg)
    # başlık: sivri, geriye kıvrık; yüz karanlık, iki eğik göz ışığı
    q = -eg - p['bas']; r = lambda x, y: (bas[0] + x * math.cos(math.radians(q)) - y * math.sin(math.radians(q)), bas[1] + x * math.sin(math.radians(q)) + y * math.cos(math.radians(q)))
    T.elips(r(0, 0), 7.9, 7.6, 'cuppe', 11, q); T.kapsul(r(-1.5, 3.5), r(-7.5, 9.5), 5.2, 2.4, 'cuppe', 11); T.kapsul(r(-7.5, 9.5), r(-13, 9.6), 2.4, .6, 'cuppe', 11.5)
    T.elips(r(3.6, -1.2), 4.7, 5.6, 'gece', 17.5, q + 6); T.kapsul(r(-1.5, -6.8), r(5.5, -7.2), 2.2, 1.9, 'pelerin', 18)
    for x, y in ((2.6, -.4), (6.0, -.6)): g = r(x, y); T.nokta(g[0], g[1] + .5, 'ruh', 3, 99, 2 if x < 5 else 1, 1); T.nokta(g[0], g[1] - .5, 'ruh', 2, 99, 1, 1)
    # ruh atkısı: ikincil hareket; ucu incelir
    a = p['atki']; nk = [r(-4, -5.5)]
    for i in range(7): nk.append(top(nk[-1], yon(a + p['atk2'] * math.sin(i * 1.1), 3.6)))
    for i in range(7): T.kapsul(nk[i], nk[i + 1], 1.9 - i * .2, 1.7 - i * .2, 'ruh', 18.5 - i * .1, kay=-.18 if i < 4 else -.5)
    return T
B = P()
def kos(f):
    a = f * 2 * math.pi / 8; s, c = math.sin(a), math.cos(a)
    ay = lambda q: (12 * math.cos(q), max(0, 8 * math.sin(q)))
    o, r = ay(-a), ay(-a + math.pi)   # ön ayak yerde geriye gider, havada öne
    return P(k=(1, 20 + 1.4 * abs(c)), eg=17, el=(9 + 2 * s, 27 + abs(c)), sil=160 + 3 * s, ag=-1, el2=-9, on=o, ar=r, bas=-8, pel=-162 + 9 * s, kiv=-4 + 5 * c, atki=176 + 7 * c, atk2=18 * s, ay=(-14 if o[1] > 1 else 0, -14 if r[1] > 1 else 0), tut=1)
A = {}
A['bekle'] = [P(k=(0, 21 - d), el=(9, 25 - d * 1.3), sil=62 + d, pel=-100 - 2 * d, kiv=-8 + 2 * d, atki=-150 + 6 * d, atk2=14 - 6 * d) for d in (0, .5, 1.1, 1.5, 1.1, .5)]
A['kos'] = [kos(f) for f in range(8)]
A['zipla'] = [P(k=(0, 23), eg=6, el=(8, 30), sil=100, on=(6, 6), ar=(-4, 1), pel=-86, kiv=4, atki=-110, ay=(-25, -40)),
              P(k=(0, 22), eg=10, el=(9, 28), sil=70, on=(7, 8), ar=(-6, 5), pel=-130, kiv=-8, atki=178, ay=(-10, -30)),
              P(k=(0, 23), eg=2, el=(10, 32), sil=48, on=(5, 4), ar=(-5, 7), pel=158, kiv=-14, atki=130, ay=(-15, -20))]
A['kon'] = [P(k=(1, 14), eg=20, el=(11, 20), sil=40, on=(9, 0), ar=(-8, 0), pel=-150, kiv=10, atki=150), ara(P(k=(1, 14), eg=20, el=(11, 20), sil=40, on=(9, 0), ar=(-8, 0), pel=-150, kiv=10), B, .6)]
A['kacin'] = [P(k=(3, 16), eg=38, el=(6, 15), sil=186, ag=-1, el2=12, on=(15, 1), ar=(-13, 2), bas=-20, pel=-178, kiv=-2, atki=176, atk2=6, ay=(0, -40), tut=1),
              P(k=(4, 13), eg=52, el=(5, 11), sil=182, ag=-1, el2=12, on=(17, 2), ar=(-17, 4), bas=-34, pel=178, kiv=0, atki=178, atk2=3, ay=(5, -50), tut=1),
              P(k=(4, 13), eg=48, el=(5, 12), sil=184, ag=-1, el2=12, on=(16, 1), ar=(-16, 3), bas=-30, pel=174, kiv=3, atki=172, atk2=10, ay=(5, -45), tut=1),
              P(k=(2, 16), eg=16, el=(9, 21), sil=120, on=(13, 0), ar=(-9, 0), pel=-150, kiv=-20, atki=-170, ay=(12, 0))]
A['karsila'] = [P(k=(-1, 19), eg=-2, el=(11, 29), sil=98, el2=-13, on=(8, 0), ar=(-8, 0), pel=-108, atki=-140),
                P(k=(-1, 18), eg=-5, el=(12, 28), sil=104, el2=-13, on=(9, 0), ar=(-9, 0), pel=-112, atki=-160),
                P(k=(3, 18), eg=14, el=(15, 32), sil=62, el2=-13, on=(13, 0), ar=(-9, 0), pel=-150, kiv=-14, atki=170, bas=-4)]
A['siper'] = [P(k=(-1, 17), eg=-3, el=(12, 26), sil=112, el2=-13, on=(9, 0), ar=(-9, 0), pel=-106), P(k=(-4, 16), eg=-12, el=(8, 26), sil=122, el2=-13, on=(8, 0), ar=(-12, 0), pel=-80, atki=-60, bas=10)]
# --- tırpan saldırıları: hazırlık(lar) · temas · geçiş · toparlanma(lar)
h1k = P(k=(-3, 20), eg=-10, el=(-5, 34), sil=138, el2=-12, on=(7, 0), ar=(-7, 0), pel=-84, kiv=10, atki=-120, bas=6)
h1v = P(k=(6, 17), eg=22, el=(19, 25), sil=-8, el2=-12, on=(17, 0), ar=(-11, 0), pel=-168, kiv=-6, atki=174, bas=-8, ay=(0, -14))
h1s = P(k=(7, 16), eg=28, el=(15, 14), sil=-52, el2=-11, on=(17, 0), ar=(-11, 0), pel=-176, kiv=-14, atki=160, bas=-8, ay=(0, -14))
A['hafif1'] = [ara(B, h1k, .65), h1k, h1v, h1s, ara(h1s, B, .35), ara(h1s, B, .75)]
h2k = P(k=(3, 16), eg=20, el=(3, 15), sil=-128, ag=-1, el2=-10, on=(14, 0), ar=(-9, 0), pel=-150, kiv=-20, atki=168, bas=-6)
h2v = P(k=(8, 18), eg=8, el=(21, 27), sil=16, ag=-1, el2=-12, on=(18, 0), ar=(-9, 0), pel=-172, kiv=-2, atki=178, ay=(0, -16))
h2s = P(k=(7, 20), eg=-6, el=(13, 38), sil=78, ag=-1, el2=-12, on=(16, 0), ar=(-8, 0), pel=-160, kiv=-18, atki=-168, bas=6, ay=(0, -10))
A['hafif2'] = [ara(h1s, h2k, .6), h2k, h2v, h2s, ara(h2s, B, .35), ara(h2s, B, .75)]
h3k = P(k=(-5, 23), eg=-20, el=(-8, 39), sil=166, el2=-12, on=(7, 3), ar=(-9, 0), pel=-70, kiv=14, atki=-90, bas=12, ay=(20, 0))
h3v = P(k=(12, 14), eg=40, el=(27, 20), sil=-14, el2=-12, on=(25, 0), ar=(-13, 0), pel=172, kiv=-4, atki=170, bas=-18, ay=(0, -28))
h3s = P(k=(13, 13), eg=48, el=(20, 9), sil=-40, el2=-10, on=(25, 0), ar=(-13, 0), pel=168, kiv=-12, atki=158, bas=-20, ay=(0, -28))
A['hafif3'] = [ara(h2s, h3k, .55), h3k, h3k | dict(k=(-6, 23), sil=172), h3v, h3s, h3s | dict(pel=-170, atki=-175), ara(h3s, B, .4), ara(h3s, B, .8)]
ak1 = P(k=(-4, 16), eg=-6, el=(-6, 22), sil=196, el2=-12, on=(10, 0), ar=(-10, 0), pel=-92, atki=-130, bas=4)
ak2 = P(k=(-7, 14), eg=-16, el=(-11, 26), sil=212, el2=-12, on=(11, 0), ar=(-13, 0), pel=-74, kiv=10, atki=-100, bas=10)
agk = P(k=(2, 29), eg=-4, el=(2, 48), sil=128, el2=-12, on=(10, 8), ar=(-6, 6), pel=-60, kiv=30, atki=-70, bas=4, ay=(10, -40))
agv = P(k=(14, 12), eg=52, el=(30, 21), sil=-3, el2=-12, on=(28, 0), ar=(-14, 0), pel=150, kiv=12, atki=140, bas=-24, ay=(0, -34))
ags = agv | dict(k=(14, 11), el=(29, 18), sil=-9, pel=172, kiv=-2, atki=165)
A['agir'] = [ak1, ak2, ak2 | dict(k=(-8, 13), sil=216, pel=-70), agk, agv, ags, ags | dict(pel=-168, atki=-172), ara(ags, B, .35), ara(ags, B, .75)]
kk = P(k=(0, 13), eg=30, el=(-3, 11), sil=-152, ag=-1, el2=-9, on=(13, 0), ar=(-10, 0), pel=-140, kiv=-24, atki=165, bas=-10)
kv = P(k=(7, 25), eg=-6, el=(17, 39), sil=52, ag=-1, el2=-12, on=(13, 1), ar=(-5, 2), pel=-126, kiv=6, atki=-126, bas=8, ay=(-8, -34))
ks = P(k=(6, 27), eg=-16, el=(5, 46), sil=108, ag=-1, el2=-12, on=(12, 3), ar=(-4, 3), pel=-112, kiv=-6, atki=-108, bas=14, ay=(-14, -40))
A['kaldir'] = [ara(B, kk, .6), kk, kv, ks, ara(ks, B, .3), ara(ks, B, .7)]
hv = dict(on=(8, 8), ar=(-7, 5), ay=(-20, -45))
a1k = P(k=(-1, 23), eg=-10, el=(-4, 36), sil=140, pel=-90, atki=-120, **hv); a1v = P(k=(3, 22), eg=24, el=(18, 28), sil=-6, pel=-170, atki=175, **hv); a1s = P(k=(3, 22), eg=30, el=(13, 17), sil=-56, pel=170, atki=160, **hv)
a2k = a1s | dict(sil=-118, ag=-1, el=(4, 18)); a2v = P(k=(3, 23), eg=6, el=(19, 31), sil=20, ag=-1, pel=-160, atki=-175, **hv); a2s = P(k=(2, 24), eg=-10, el=(9, 41), sil=86, ag=-1, pel=-130, atki=-140, **hv)
a3k = P(k=(-2, 24), eg=-22, el=(-7, 42), sil=170, pel=-70, atki=-90, bas=10, **hv); a3v = P(k=(5, 21), eg=44, el=(20, 18), sil=-30, pel=150, kiv=10, atki=140, bas=-14, **hv); a3s = a3v | dict(el=(12, 9), sil=-74)
A['hava1'] = [a1k, a1v, a1s, ara(a1s, A['zipla'][1], .5)]; A['hava2'] = [a2k, a2v, a2s, ara(a2s, A['zipla'][1], .5)]; A['hava3'] = [a3k, a3k | dict(sil=176), a3v, a3s, ara(a3s, A['zipla'][2], .5)]
c1 = P(k=(0, 26), eg=-14, el=(0, 46), sil=118, on=(7, 12), ar=(-6, 9), pel=-80, atki=-100, bas=8, ay=(-10, -50)); c2 = P(k=(0, 23), eg=26, el=(11, 16), sil=-82, el2=-11, on=(6, 10), ar=(-8, 12), pel=112, kiv=6, atki=104, bas=-10, ay=(-30, -60))
c3 = P(k=(2, 11), eg=40, el=(15, 14), sil=-68, el2=-11, on=(13, 0), ar=(-11, 0), pel=140, kiv=16, atki=130, bas=-16, ay=(0, -20))
A['cakma'] = [ara(A['zipla'][0], c1, .7), c1, c2, c2 | dict(pel=106, atki=98), c3, c3 | dict(pel=-172, atki=170), ara(c3, B, .6)]
dk = P(k=(2, 15), eg=36, el=(-2, 14), sil=188, el2=-10, on=(16, 1), ar=(-13, 2), pel=178, atki=176, bas=-20, ay=(0, -36)); dv = P(k=(10, 13), eg=44, el=(25, 15), sil=-2, ag=1, el2=-12, on=(24, 0), ar=(-16, 1), pel=176, atki=178, bas=-20, ay=(8, -40)); ds = dv | dict(el=(22, 26), sil=48, eg=30, pel=170)
A['kosuv'] = [dk, dk | dict(k=(4, 14)), dv, ds, ara(ds, B, .35), ara(ds, B, .75)]
A['vuruldu'] = [P(k=(-4, 19), eg=-26, el=(9, 30), sil=20, el2=(-14, 30), on=(7, 1), ar=(-8, 0), pel=-60, kiv=16, atki=20, bas=-16, ay=(18, 0)), P(k=(-2, 17), eg=26, el=(12, 14), sil=-20, el2=(4, 14), on=(9, 0), ar=(-9, 0), pel=-140, atki=-40, bas=16)]
A['sersem'] = [P(k=(-1, 15), eg=28, el=(11, 12), sil=-64, el2=(0, 10), on=(8, 0), ar=(-8, 0), pel=-130, atki=-100, bas=20), P(k=(-2, 14), eg=32, el=(10, 11), sil=-66, el2=(-1, 9), on=(8, 0), ar=(-8, 0), pel=-126, atki=-104, bas=28)]
o1 = P(k=(-6, 16), eg=-34, el=(8, 32), sil=60, el2=(-20, 28), on=(8, 0), ar=(-6, 0), pel=-60, atki=30, bas=-20); o2 = P(k=(-5, 9), eg=8, el=(14, 12), sil=-10, el2=(2, 8), on=(9, 0), ar=(-14, 0), pel=-150, atki=-60, bas=24, ay=(0, -60)); o3 = P(k=(-2, 6), eg=62, el=(22, 3), sil=2, el2=(16, 3), on=(6, 0), ar=(-20, 0), pel=-176, atki=-20, bas=30, ay=(0, -80))
A['olum'] = [o1, ara(o1, o2, .6), o2, ara(o2, o3, .5), o3, o3 | dict(k=(-2, 5), eg=70)]
i1 = P(k=(-6, 21), eg=-24, el=(-12, 34), sil=186, el2=-12, on=(9, 0), ar=(-10, 0), pel=-66, kiv=18, atki=-80, bas=14); iv = P(k=(16, 13), eg=46, el=(31, 24), sil=-4, el2=-13, on=(30, 0), ar=(-14, 0), pel=172, atki=174, bas=-20, ay=(0, -34)); i3 = iv | dict(el=(20, 38), sil=92, eg=14, k=(14, 16), ag=-1, pel=-164)
A['infaz'] = [ara(B, i1, .6), i1, i1 | dict(k=(-7, 20), sil=192), iv, i3, i3 | dict(pel=-150, atki=-160), ara(i3, B, .6)]
hs1 = P(k=(0, 25), eg=-10, el=(4, 46), sil=92, el2=-12, on=(6, 4), ar=(-6, 3), pel=-60, kiv=26, atki=-60, bas=12, ay=(-20, -40)); hs2 = P(k=(-6, 13), eg=6, el=(-12, 17), sil=184, el2=-10, on=(12, 0), ar=(-14, 0), pel=-120, atki=-150)
hsv = P(k=(12, 13), eg=38, el=(28, 21), sil=2, el2=-13, on=(27, 0), ar=(-16, 0), pel=176, atki=176, bas=-16, ay=(0, -34)); hs4 = hsv | dict(el=(10, 36), sil=118, eg=8, k=(10, 15), ag=-1, pel=-170)
A['hasat'] = [hs1, hs1 | dict(pel=-40, atki=-40), hs2, hs2 | dict(k=(-7, 12)), hsv, hs4, hs4 | dict(pel=-150), ara(hs4, B, .6)]
A['iksir'] = [P(el=(6, 20), sil=80, el2=(7, 34), bas=-6), P(el=(6, 20), sil=80, el2=(8, 38), eg=-6, bas=-20)]
HAVADA = ('hava1', 'hava2', 'hava3', 'zipla')   # tabanı kesilmeyenler
def kare(a, i): return ciz(A[a][i]).bitir(taban=-99 if a in HAVADA or (a == 'cakma' and i < 4) else -5)
