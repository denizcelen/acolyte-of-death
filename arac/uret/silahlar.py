# Öteki altı silah + tırpanın eksikleri: aynı gövde (ölçüler oyuncu.ciz ile birebir), silaha göre duruş, kol, iz, simge. Pozlar: silah_poz.py
import math, numpy as np
from cizer import *
from efekt import Alan, renk, MOR, KOYU, RUH, ACIK, BEYAZ
import silah_poz
class Tv(Tuval):   # her parça yalnız kendi penceresinde hesaplanır (geniş tuval ucuz); ters=1: geometri aynalanır, ışık yerinde kalır (dönüş kareleri)
    def __init__(s, w, h, kx, ky, ters=0): super().__init__(w, h, kx, ky); s.ters = ters
    def _p(s, x0, y0, x1, y1):
        c0, c1 = max(0, int(x0 + s.kx) - 2), min(s.w, int(x1 + s.kx) + 3); r0, r1 = max(0, int(s.h - s.ky - y1) - 2), min(s.h, int(s.h - s.ky - y0) + 3)
        q = object.__new__(Tuval); q.z, q.m, q.t, q.g, q.X, q.Y = (a[r0:max(r0, r1), c0:max(c0, c1)] for a in (s.z, s.m, s.t, s.g, s.X, s.Y)); q.grup = s.grup; s.grup += 1; return q
    def _a(s, p): return (-p[0], p[1]) if s.ters else p
    def kapsul(s, a, b, ra, rb, m, z=0., zb=None, kay=0.):
        a, b = s._a(a), s._a(b); R = max(ra, rb); Tuval.kapsul(s._p(min(a[0], b[0]) - R, min(a[1], b[1]) - R, max(a[0], b[0]) + R, max(a[1], b[1]) + R), a, b, ra, rb, m, z, zb, kay)
    def elips(s, c, rx, ry, m, z=0., aci=0., kay=0.):
        c = s._a(c); R = max(rx, ry); Tuval.elips(s._p(c[0] - R, c[1] - R, c[0] + R, c[1] + R), c, rx, ry, m, z, -aci if s.ters else aci, kay)
    def cokgen(s, p, m, ton, z=0., yeni=True):
        p = [s._a(q) for q in p]; x0, y1 = min(q[0] for q in p), max(q[1] for q in p); x1, y0 = max(q[0] for q in p), min(q[1] for q in p); c0, r0 = max(0, int(x0 + s.kx) - 2), max(0, int(s.h - s.ky - y1) - 2); q = s._p(x0, y0, x1, y1); h, w = q.z.shape
        if not yeni: s.grup -= 1
        if h < 1 or w < 1: return
        im = Image.new('1', (w, h)); ImageDraw.Draw(im).polygon([(x + s.kx - .5 - c0, s.h - s.ky - y - .5 - r0) for x, y in p], fill=1); q._yaz(np.array(im), np.full((h, w), float(z)), m, ton)
    def nokta(s, x, y, m, t=3, z=99, w=1, h=1): super().nokta(-x - w + 1e-6 if s.ters else x, y, m, t, z, w, h)
# --- gövde: oyuncu.ciz'in bacak, pelerin, gövde, başlık, atkı bölümü; kol ve silah parametreli
def ciz(p, silah='tirpan', T=None):
    W = SILAH[silah]; T = T or Tv(*W.tuval, ters=p.get('ters', 0)); k = p['k']; eg = p['eg']; om = top(k, yon(90 - eg, 14)); bas = top(om, yon(90 - eg - p['bas'], 9)); L = 10.2; dn = p.get('don', 0); arka = p.get('arka', 0)
    for a, kal, z, m, ac in ((p['ar'], -2, -5, 'cuppe2', p['ay'][1]), (p['on'], 2, 3, 'cuppe', p['ay'][0])):
        h = top(k, (kal, -1)); bi = (a[0], a[1] + 3); dz, bi = ik(h, bi, L, L, 1); T.kapsul(h, dz, 4.2, 3.4, m, z); T.kapsul(dz, bi, 3.3, 2.5, 'deri', z + .5)
        T.kapsul(top(bi, yon(ac, -1.5)), top(bi, yon(ac, 4)), 2.7, 2.0, 'deri', z + 1)
        T.kapsul(lerp(dz, bi, .15), lerp(dz, bi, .3), 3.5, 3.4, 'kemik', z + 1.2)
    # pelerin
    q = top(om, (-3.5, 1)); a = p['pel']; nk = [q]; zp = 12 if arka else -7
    for i in range(6): nk.append(top(nk[-1], yon(a + p['kiv'] * i, 4.6)))
    uc = T.serit(nk, [6, 9, 11, 12.5, 14, 15, 15.5], 'pelerin', zp, (0, 1, 2, 1, 2)); d = yon(a + p['kiv'] * 5, 1)
    for u, b in ((.1, 4), (.36, 7), (.62, 3), (.88, 6)):
        s = uc(u); T.cokgen([uc(u - .13), uc(u + .13), top(s, (d[0] * b, d[1] * b))], 'pelerin', 1, zp - .3, False)
    # gövde + etek
    T.kapsul(k, om, 5.4, 6.2, 'cuppe', 0); T.kapsul(top(k, (0, 1)), top(k, (-1 - eg * .08, -7)), 5.2, 6.6, 'cuppe', .5)
    for x, b in ((-6, 4), (-1, 6), (4, 4)): T.cokgen([top(k, (x - 2 - eg * .08, -11)), top(k, (x + 3 - eg * .08, -11)), top(k, (x - eg * .1, -12 - b))], 'cuppe', 1, 1.5, False)
    T.kapsul(top(k, (-4.6, 1.6)), top(k, (4.8, .6)), 1.5, 1.5, 'altin', 5.2); T.elips(top(k, (3.4, .8)), 2.2, 2.4, 'kemik', 6.5)
    # kollar: arka omuz -don, ön omuz +don kayar (omuz dönüşü); el, kolun yettiği yerde durur
    o1, o2 = top(om, (1.5 + dn, -2.5)), top(om, (-1.5 - dn, -2)); y1, y2 = p.get('dir', (-1, -1)); dr1, e = ik(o1, p['el'], 8.8, 8.6, y1); S = yer(e, p['sil'], p['ag']); h2 = p['el2'] if isinstance(p['el2'], tuple) else S(p['el2']); hh = h2; dr2, h2 = ik(o2, h2, 8.6, 8.4, y2); zs = 9 if p['tut'] == 0 else -4
    if not isinstance(p['el2'], tuple) and math.dist(hh, h2) > 2.5: KOPUK.append(math.dist(hh, h2))
    z2 = p.get('z2', zs)   # arka elin derinliği
    T.kapsul(o2, dr2, 3.4, 2.8, W.kol2, -4, 0); T.kapsul(dr2, h2, 2.9, 3.2, W.kol2, 0, z2 - 1); W.el(T, h2, z2 + 1, p, 1, dr2)
    if p.get('ters_el'): S, zs = yer(h2, p['sil2'], p.get('ag2', 1)), z2   # silah arka elde (ön el duvarda ya da boş)
    W.ciz(T, p, e, h2, zs, z2, S)
    if p.get('sise'): sise(T, top(h2, p['sise']) if isinstance(p['sise'], tuple) else h2, z2 + (6 if isinstance(p['sise'], tuple) else 2))
    T.kapsul(o1, dr1, 3.7, 3., 'cuppe', 7, 9); T.kapsul(dr1, e, 3.1, 3.7, 'cuppe', 9, zs + 1.5); W.el(T, e, zs + 3, p, 0, dr1)
    T.elips(top(o1, (-.5, 1.4)), 4.6, 3.9, 'kemik', 10, -20 - eg)
    # başlık
    q = -eg - p['bas']; r = lambda x, y: (bas[0] + x * math.cos(math.radians(q)) - y * math.sin(math.radians(q)), bas[1] + x * math.sin(math.radians(q)) + y * math.cos(math.radians(q)))
    T.elips(r(0, 0), 7.9, 7.6, 'cuppe', 11, q); T.kapsul(r(-1.5, 3.5), r(-7.5, 9.5), 5.2, 2.4, 'cuppe', 11); T.kapsul(r(-7.5, 9.5), r(-13, 9.6), 2.4, .6, 'cuppe', 11.5)
    if not arka: T.elips(r(3.6, -1.2), 4.7, 5.6, 'gece', 17.5, q + 6)
    T.kapsul(r(-1.5, -6.8), r(5.5, -7.2), 2.2, 1.9, 'pelerin', 18)
    if not arka:
        for x, y in ((2.6, -.4), (6.0, -.6)): g = r(x, y); T.nokta(g[0], g[1] + .5, 'ruh', 3, 99, 2 if x < 5 else 1, 1); T.nokta(g[0], g[1] - .5, 'ruh', 2, 99, 1, 1)
    a = p['atki']; nk = [r(-4, -5.5)]
    for i in range(7): nk.append(top(nk[-1], yon(a + p['atk2'] * math.sin(i * 1.1), 3.6)))
    for i in range(7): T.kapsul(nk[i], nk[i + 1], 1.9 - i * .2, 1.7 - i * .2, 'ruh', 18.5 - i * .1, kay=-.18 if i < 4 else -.5)
    if 'kesx' in p: T.m[T.X > p['kesx']] = -1   # duvarın içinde kalan görünmez
    return T
def sise(T, h, z):   # iksir: kemik şişe, içinde kor
    T.kapsul(top(h, (1.4, -.4)), top(h, (1.8, 1.6)), 2.7, 2.3, 'kemik', z + 1); T.kapsul(top(h, (1.4, -1)), top(h, (1.7, .8)), 1.5, 1.3, 'kor', z + 3.4, kay=.2); T.kapsul(top(h, (2.2, 3.6)), top(h, (2.6, 5.6)), 1., 1.1, 'altin', z + 2)
KOPUK = []   # sapı tutamayan arka eller (denetim için)
def yer(e, sil, ag=1): u = yon(sil); n = (u[1] * ag, -u[0] * ag); return lambda x, y=0.: (e[0] + u[0] * x + n[0] * y, e[1] + u[1] * x + n[1] * y)   # x sap boyunca, y ağız tarafı
def el_kemik(T, e, z, p, arka, dr): T.elips(e, 2.4 if arka else 2.6, 2.4 if arka else 2.5, 'kemik', z)
class Sil:
    def __init__(s, tuval, ciz, el=el_kemik, kol2='cuppe2'): s.tuval, s.ciz, s.el, s.kol2 = tuval, ciz, el, kol2
def bas_tirpan(T, S, zs):   # eski tırpan (oyuncu.ciz ile aynı parçalar)
    T.kapsul(S(-17), S(27), 1.25, 1.25, 'ahsap', zs); T.kapsul(S(-19), S(-16), 1.9, 1.5, 'altin', zs + .5); T.kapsul(S(22), S(27.5), 2., 2.2, 'altin', zs + .6)
    dis = [(27, -3), (31, 3), (31.5, 9), (29, 15), (24, 20.5), (17, 24)]; ic = [(17, 24), (23, 17.5), (26, 12.5), (26.6, 8), (25, 2), (24, -1.5)]
    T.cokgen([S(*x) for x in dis + ic], 'celik', 2, zs + 1.5); T.cokgen([S(x - 2.2, y - .6) if i < 5 else S(x, y) for i, (x, y) in enumerate(dis[1:])] + [S(*x) for x in ic[:4]], 'celik', 1, zs + 1.6, False)
    for i in range(1, 5): T.kapsul(S(*dis[i]), S(*dis[i + 1]), .75, .6, 'celik', zs + 3, kay=.6)
def s_tirpan(T, p, e, h2, zs, z2, S):
    if p.get('bos'): return
    bas_tirpan(T, S, zs)
    if p.get('par'):   # ağzı ruhla dolar
        d = [(27, 1.5), (26.6, 8), (26, 12.5), (23, 17.5), (17, 24)]
        for i in range(4): T.kapsul(S(*d[i]), S(*d[i + 1]), .7 + .3 * p['par'], .5 + .25 * p['par'], 'ruh', zs + 5, kay=.4)
        yildiz(T, S(17, 24), 2.5 + 2.2 * p['par'])
SILAH = dict(tirpan=Sil((200, 150, 92, 30), s_tirpan))
# --- silahlar
def pah(T, dis, m, z, ic=.7, ton=2, kay=0):   # pahlı blok: her kenar kendi yönüne göre ışık alır (taş silah dönse de ışık yerinde)
    n = len(dis); c = (sum(q[0] for q in dis) / n, sum(q[1] for q in dis) / n); I = [lerp(c, q, ic) for q in dis]; al = sum(dis[i][0] * dis[(i + 1) % n][1] - dis[(i + 1) % n][0] * dis[i][1] for i in range(n))
    for i in range(n):
        a, b = dis[i], dis[(i + 1) % n]; L = math.dist(a, b) or 1; nx, ny = (b[1] - a[1]) / L, -(b[0] - a[0]) / L
        if al < 0: nx, ny = -nx, -ny
        d = (-nx if T.ters else nx) * .46 + ny * .89 + kay; T.cokgen([a, b, I[(i + 1) % n], I[i]], m, 3 if d > .6 else 2 if d > .05 else 1 if d > -.6 else 0, z, False)
    T.cokgen(I, m, ton, z + .1, False); T.grup += 1
def bicak(T, e, a, ag, z):   # içe kıvrık hançer: kemik sırt, çelik ağız, altın bilezik
    S = yer(e, a, ag); T.kapsul(S(-5), S(2), 1.3, 1.3, 'deri', z); T.kapsul(S(-6.4), S(-5), 1.7, 1.4, 'altin', z + .4)
    dis = [(3, -2.4), (8, -3.4), (13, -3), (17, -.8), (20.5, 3.8)]; ic = [(20.5, 3.8), (15.8, 1.6), (11, .9), (7, 1.2), (3, 2.2)]
    T.cokgen([S(*q) for q in dis + ic[1:]], 'celik', 2, z + 1)
    for i in range(3): T.kapsul(S(*dis[i]), S(*dis[i + 1]), .9, .8, 'kemik', z + 2)
    for i in range(4): T.kapsul(S(*ic[i]), S(*ic[i + 1]), .5, .7, 'celik', z + 2.2, kay=.6)
    T.kapsul(S(2.8, -2.8), S(2.8, 2.8), 1.3, 1.3, 'altin', z + 2.5)
def s_hancer(T, p, e, h2, zs, z2, S):
    if not p.get('sise'): bicak(T, h2, p['sil2'], p.get('ag2', 1), z2 - .5)
    bicak(T, e, p['sil'], p['ag'], zs)
def s_tokmak(T, p, e, h2, zs, z2, S0):   # mezar taşı sırtlı örs: vuran yüz ağız tarafında; kay: sapın eldeki yeri
    S = lambda x, y=0.: S0(x + p.get('kay', 0), y)
    T.kapsul(S(-13), S(24), 1.6, 1.6, 'ahsap', zs); T.kapsul(S(-15), S(-12), 2.2, 1.8, 'altin', zs + .5)
    for x in (-8, -4, 7): T.kapsul(S(x, -1.2), S(x + 1.6, 1.2), .8, .8, 'deri', zs + 1.4)
    z = zs + 3; g = [(18.5, 8), (18.5, -7), (20.5, -11), (24.5, -13.4), (29.5, -13.4), (33.5, -11), (35.5, -7), (35.5, 8)]
    w = (.9 if T.ters else -.9, -1.6); T.cokgen([top(S(*q), w) for q in g], 'tas', 0, z - .5); pah(T, [S(*q) for q in g], 'tas', z, .74)
    a = [(18.5, 6.5), (16, 9.5), (16, 14), (38, 14), (38, 9.5), (35.5, 6.5)]; T.cokgen([top(S(*q), w) for q in a], 'tas', 0, z); pah(T, [S(*q) for q in a], 'tas', z + 1, .6, 3)
    T.kapsul(S(18, 5.4), S(36, 5.4), 1.3, 1.3, 'altin', z + 2); T.kapsul(S(18, -6.4), S(36, -6.4), 1.3, 1.3, 'celik', z + 2)
    k = p.get('isik', 1); c = [(21, -3.6), (25.5, -1), (24.5, 1.2), (30, .6), (33.4, 3)] if k < 1.5 else [(20, -4), (25.5, -1), (24.5, 1.4), (30, .4), (34.6, 3.4)]   # çatlaktan sızan ruh; 2: dolmuş, taşar
    for i in range(4): T.kapsul(S(*c[i]), S(*c[i + 1]), 1.5 + .4 * (k > 1.5), 1.3 + .4 * (k > 1.5), 'gece', z + 2)
    for i in range(4): T.kapsul(S(*c[i]), S(*c[i + 1]), .8 + .4 * (k > 1.5), .7 + .4 * (k > 1.5), 'ruh', z + 3, kay=.35 * k)
    if k > 1.5:
        for a, b in (((25.5, -1), (27.5, -5)), ((30, .4), (29, 4.4)), ((24, 9), (29, 11.4))): T.kapsul(S(*a), S(*b), .6, .5, 'ruh', z + 4, kay=.2)
def s_mizrak(T, p, e, h2, zs, z2, S):   # kay: sapın eldeki yeri (+ ileri sürülmüş); fl: flamanın yönü
    g = p.get('kay', -12); T.kapsul(S(-30 + g), S(37 + g), 1.25, 1.25, 'ahsap', zs); T.kapsul(S(-33 + g), S(-29 + g), 1.2, 1.9, 'altin', zs + .5); T.kapsul(S(35 + g), S(40.5 + g), 2.1, 1.7, 'altin', zs + 2)
    for x in (-6, 8): T.kapsul(S(x + g + 6, -.9), S(x + g + 8, .9), .8, .8, 'deri', zs + 1)
    u = [(40, 1.3), (44, 3.7), (48, 3.4), (53, 2), (58.5, 0)]; T.cokgen([S(x + g, y) for x, y in u] + [S(x + g, -y) for x, y in u[-2::-1]], 'celik', 2, zs + 1.5)
    s = 1 if (S(0, 1)[1] - S(0)[1]) < 0 or abs(S(0, 1)[1] - S(0)[1]) < .1 and S(0, 1)[0] < S(0)[0] else -1; T.cokgen([S(x + g, y * s) for x, y in u] + [S(40 + g)], 'celik', 1, zs + 1.6, False)   # alt yarı gölgede
    T.kapsul(S(41 + g), S(56 + g), .75, .5, 'kemik', zs + 2.5, kay=.4)
    n = [S(37 + g)]; a = p.get('fl', -150)
    for i in range(4): n.append(top(n[-1], yon(a + p.get('fla', 14) * math.sin(i * 1.5 + 1), 3.2)))
    for i in range(4): T.kapsul(n[i], n[i + 1], 2.5 - i * .4, 2.1 - i * .4, 'ruh', zs + 1 - i * .1, kay=-.15 if i < 3 else -.5)
    if p.get('par'): yildiz(T, S(54 + g), 3 + 2.5 * p['par'])
def yildiz(T, c, r):   # toplanan güç: uçta dört kollu ruh ışığı
    for a in (0, 90, 180, 270): T.kapsul(c, top(c, yon(a, r)), 1., .3, 'ruh', 40, kay=.5)
    T.elips(c, 1.6, 1.6, 'ruh', 41, 0, 1)
def egri(n, ad=3.5):   # Catmull-Rom: noktalardan geçen eğri, eşit aralıklı (nokta, yön)
    n = [tuple(map(float, q)) for q in n]; q = [n[0]] + n + [n[-1]]; d = []
    for i in range(1, len(q) - 2):
        a, b, c, e = q[i - 1:i + 3]
        for j in range(12): t = j / 12; d.append(tuple(.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - e[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + e[k]) * t ** 3) for k in (0, 1)))
    d.append(n[-1]); r = [d[0]]; kal = ad
    for a, b in zip(d, d[1:]):
        L = math.dist(a, b)
        while L >= kal > 0: a = lerp(a, b, kal / L); r.append(a); L = math.dist(a, b); kal = ad
        kal -= L
    return r + [d[-1]]
def zincir(T, n, z, ton=0.):   # halka halka: önden görünen açık halka (içi boş) ile yandan görünen koyu halka sırayla
    r = egri(n, 3.9); zf = z if callable(z) else lambda m: z0
    z0 = z
    for i in range(len(r) - 1):
        a, b = r[i], r[i + 1]; L = math.dist(a, b) or 1; u = ((b[0] - a[0]) / L, (b[1] - a[1]) / L); m = lerp(a, b, .5); z = zf(m)
        if i % 2 == 0: T.kapsul(lerp(a, b, -.3), lerp(a, b, 1.3), 1.05, 1.05, 'tas', z, kay=ton)
        else:
            T.elips(m, 3.5, 2.4, 'celik', z + .8, math.degrees(math.atan2(u[1], u[0])), ton); T.kapsul(top(m, (u[0] * -1.2, u[1] * -1.2)), top(m, (u[0] * 1.2, u[1] * 1.2)), .62, .62, 'gece', z + 4)
    return r
def kanca(T, e, a, z, ag=1):   # zincirin ucu: ağır, geriye kıvrık ağız
    o = .88; S_ = yer(e, a, ag); S = lambda x, y=0.: S_(x * o, y * o); T.kapsul(S(-1), S(4), 2.4, 2., 'altin', z + 1)
    d = [(3, -2.6), (8, -4.2), (13, -2.6), (16, 1.6), (16, 6.4), (12, 11)]; c = [(12, 11), (12.2, 6), (10.6, 2.6), (7, 1.2), (3, 2)]
    T.cokgen([S(*q) for q in d + c[1:]], 'celik', 2, z + 2); T.cokgen([S(3, 2), S(3, 0), S(8, -1.2), S(11.6, .4), S(13.6, 4), S(12, 11), S(12.2, 6), S(10.6, 2.6), S(7, 1.2)], 'celik', 1, z + 2.1, False)
    for i in range(5): T.kapsul(S(*d[i]), S(*d[i + 1]), .8, .6, 'celik', z + 3, kay=.6)
def orak(T, S, z):   # kısa saplı küçük orak
    T.kapsul(S(-7), S(11), 1.4, 1.4, 'ahsap', z); T.kapsul(S(-9), S(-7), 1.9, 1.6, 'altin', z + .4)
    d = [(9, -2.6), (13.6, .6), (15, 5.6), (13.6, 11), (9, 16.4)]; c = [(9, 16.4), (10.8, 10.6), (11, 6), (9.8, 2.8), (8, 1)]
    T.cokgen([S(*q) for q in d + c[1:]], 'celik', 2, z + 1.5); T.cokgen([S(9, 16.4), S(10.8, 10.6), S(11, 6), S(9.8, 2.8), S(11.4, 2), S(12.8, 6), S(12, 11)], 'celik', 1, z + 1.6, False)
    for i in range(4): T.kapsul(S(*d[i]), S(*d[i + 1]), .8, .6, 'celik', z + 3, kay=.6)
    T.kapsul(S(8), S(12), 1.9, 1.9, 'altin', z + 2)
def s_zincir(T, p, e, h2, zs, z2, S):   # ön elde zincir, arka elde orak; zn: zincirin geçtiği yerler (kökten), za: kancanın yönü, zort: dönüş ekseninin yüksekliği (üstü gövdenin arkasından geçer)
    O = yer(top(p['k'], (-6, 0)), -65, -1) if p.get('sise') else yer(h2, p['sil2'], p.get('ag2', 1)); orak(T, O, 6 if p.get('sise') else z2); a = O(-8); k = p.get('sark', 1)
    if k: m = lerp(a, e, .5); zincir(T, [a, (m[0], (min if k > 0 else max)(a[1], e[1]) - k * 5), e], 7.4, -.12)   # iki el arasındaki gevşek parça
    z, c = p.get('zz', zs + 1), p.get('zort'); r = zincir(T, [a if p.get('zb') else e] + list(p['zn']), z if c is None else lambda m: 30 if m[1] < c else -12)
    a = p.get('za'); a = math.degrees(math.atan2(r[-1][1] - r[-3][1], r[-1][0] - r[-3][0])) if a is None else a; kanca(T, r[-1], a, z if c is None else 31 if r[-1][1] < c else -11, p.get('zag', 1))
def s_yay(T, p, e, h2, zs, z2, S0):   # S: x nişan yönü, y üst kol (ag=-1); kol: yayın elden kayması (sopa gibi savururken alt koldan tutulur)
    S = lambda x, y=0.: S0(x, y + p.get('kol', 0)); g = p.get('ger', 0); uc = 19 - g * .22; ge = -3.5 - g * .28; k = [(1.8, 0), (3, 5), (2, 10.5), (-1.4 - g * .14, 15.5 - g * .12), (ge, uc), (ge + 3.4, uc + 2.6)]
    for s in (1, -1):
        for i in range(5): T.kapsul(S(k[i][0], s * k[i][1]), S(k[i + 1][0], s * k[i + 1][1]), (2.3, 2.2, 2., 1.7, 1.2)[i], (2.2, 2., 1.7, 1.2, .7)[i], 'kemik', zs + 1)
        T.kapsul(S(1.2, s * 7.6), S(4.4, s * 7.8), .7, .7, 'deri', zs + 3)
        T.kapsul(S(ge - 1, s * (uc - .6)), S(ge + 1.4, s * (uc + .4)), 1.1, 1.1, 'altin', zs + 3)
    T.kapsul(S(1.4, -3), S(1.4, 3), 2.5, 2.5, 'altin', zs + 2)
    kr = h2 if p.get('cek', g > 2) else S(ge + p.get('tit', 0), 0)   # tit: bırakıştan sonra kiriş titrer
    for s in (1, -1): T.kapsul(S(ge, s * (uc - .4)), kr, .55, .55, 'ruh', zs + .6, kay=.1)
    n = p.get('ok', 0); b = p.get('par', 0)
    for j in ((0,) if n == 1 else (-1, 0, 1) if n else ()):
        a = p['sil'] + j * 18; d = yon(a); s = top(kr, (d[0] * 1, d[1] * 1)); L = max(math.dist(kr, e), 8) + 9; f = lambda x, y=0: (s[0] + d[0] * x - d[1] * y, s[1] + d[1] * x + d[0] * y)
        T.kapsul(s, f(L), .8 + b * .35, .8 + b * .35, 'ruh', zs + 4, kay=.3); T.cokgen([f(L - 2, 2.6 + b), f(L + 5 + b * 2), f(L - 2, -2.6 - b), f(L)], 'ruh', 3, zs + 4.5)
        for y in (1, -1): T.kapsul(f(3), f(-.5, y * 2.2), .7, .5, 'ruh', zs + 4)
        if b and n == 1: yildiz(T, f(L + 1), 3 + 2.4 * b)
    c = p.get('cak', 0)   # bırakış çakması: yayın önünde üç kısa ışık
    if c:
        for x, y, u in ((8, 0, 7), (6.5, 6, 5), (6.5, -6, 5)): T.kapsul(S0(x, y), S0(x + u * c, y * (1 + .16 * u * c / 2)), 1.2, .4, 'ruh', zs + 6, kay=.5)
def el_yumruk(T, e, z, p, arka, dr):   # iri kemik eldiven: üç boğum, başparmak, altın bilezik, ruh çatlağı; ön kolda sargı
    a = p['sil2'] if arka else p['sil']; S = yer(e, a, p.get('ag2', 1) if arka else p['ag']); q = -.25 if arka else .05
    z += 2.6; T.kapsul(lerp(dr, e, 0), lerp(dr, e, .62), 3.4, 3.8, 'bez', z - 3.4, kay=.45 + q); d = (e[0] - dr[0], e[1] - dr[1]); L = math.hypot(*d) or 1; d = (d[0] / L, d[1] / L)
    for t in (.12, .4): m = lerp(dr, e, t); T.kapsul((m[0] - d[1] * 3.6, m[1] + d[0] * 3.6), (m[0] + d[1] * 3.6 + d[0] * 2, m[1] - d[0] * 3.6 + d[1] * 2), .5, .5, 'bez', z + .6, kay=-2)
    pah(T, [S(*w) for w in ((-3, -4), (0, -5.2), (4, -5.2), (6.2, -4), (6.2, 4), (4, 5.2), (0, 5.2), (-3, 4))], 'kemik', z + 1, .66, 2, q)
    for y in (-3.4, 0, 3.4): T.kapsul(S(5.4, y), S(7.2, y), 1.7, 1.6, 'kemik', z + .3, kay=q + .1)
    for y in (-1.7, 1.7): T.kapsul(S(4.6, y), S(8.6, y), .45, .45, 'kemik', z + 2.2, kay=-2)
    T.kapsul(S(-.4, 5), S(3.4, 5.4), 1.4, 1.2, 'kemik', z + 1, kay=q + .1); T.kapsul(S(-3.8, -3.6), S(-3.8, 3.6), 1.3, 1.3, 'altin', z + 1.2)
    c = [(-1.6, -2.6), (.4, -.8), (-.6, .8), (2, 2.8)]
    for i in range(3): T.kapsul(S(*c[i]), S(*c[i + 1]), .55, .55, 'ruh', z + 1.6, kay=.1)
def s_yumruk(T, p, e, h2, zs, z2, S):   # par: ön yumrukta, par2: arka yumrukta toplanan güç
    if p.get('par'): yildiz(T, S(3), 5 + 2.5 * p['par'])
SILAH |= dict(hancer=Sil((196, 150, 90, 28), s_hancer), tokmak=Sil((230, 170, 110, 34), s_tokmak), mizrak=Sil((270, 180, 120, 44), s_mizrak), zincir=Sil((420, 190, 165, 54), s_zincir), yay=Sil((196, 150, 90, 28), s_yay), yumruk=Sil((196, 150, 90, 28), s_yumruk, el_yumruk))

def s_can(T, p, e, h2, zs, z2, S0):   # cenaze çanı: ekseni sapa dik, ağzı vuran yana bakar; dili ruh. kay: sapın eldeki yeri, isik 2: çınlıyor
    S = lambda x, y=0.: S0(x + p.get('kay', 0), y); T.kapsul(S(-13), S(27), 1.6, 1.6, 'ahsap', zs); T.kapsul(S(-15), S(-12), 2.2, 1.8, 'altin', zs + .5)
    for x in (-8, -4, 7): T.kapsul(S(x, -1.2), S(x + 1.6, 1.2), .8, .8, 'deri', zs + 1.4)
    z = zs + 3; T.kapsul(S(19), S(35), 1.9, 1.9, 'pas', z - 1); T.kapsul(S(27, -10.6), S(27, -7), 2.6, 3, 'altin', z)                              # boyunduruk ve askı
    g = [(21.4, -7), (24, -9.4), (30, -9.4), (32.6, -7), (33.8, -1), (35.6, 5), (39.4, 11), (39.4, 13.6), (14.6, 13.6), (14.6, 11), (18.4, 5), (20.2, -1)]; w = (.9 if T.ters else -.9, -1.6)
    T.cokgen([top(S(*q), w) for q in g], 'pas', 0, z - .4); pah(T, [S(*q) for q in g], 'altin', z + 1, .62, 2)
    for a, b, y, m in ((20, 34, -2.6, 'pas'), (17.8, 36.2, 6.4, 'pas'), (15, 39, 12.4, 'altin')): T.kapsul(S(a, y), S(b, y), 1.1, 1.1, m, z + 3, kay=.1)
    k = p.get('isik', 1); T.kapsul(S(16.6, 14.4), S(37.4, 14.4), 1.5, 1.5, 'gece', z + 2); T.elips(S(27, 15.4), 2.6 + .5 * (k > 1.5), 2.6 + .5 * (k > 1.5), 'ruh', z + 5, kay=.1 * k)          # ağız ve dil
    for a, b in (((24.6, 1), (27, 3.6)), ((27, 3.6), (29.4, 1)), ((27, -1), (27, 4))): T.kapsul(S(*a), S(*b), .7, .6, 'ruh' if k > 1.5 else 'gece', z + 5, kay=.2)   # yazı
    if k > 1.5: T.kapsul(S(16, 13.4), S(38, 13.4), .7, .7, 'ruh', z + 6, kay=.5)
def s_testere(T, p, e, h2, zs, z2, S0):   # kemik testere: göğüs kafesi gövde, zincir gibi dönen dişler. dis: dişlerin kayması, isik 2: kızgın
    S = lambda x, y=0.: S0(x + p.get('kay', 0), y); d = p.get('dis', 0) % 5; k = p.get('isik', 1); z = zs + 3; dn = 'kor' if k > 1.5 else 'kemik'
    T.kapsul(S(-14), S(6), 1.6, 1.6, 'deri', zs); T.kapsul(S(-15.6), S(-13), 2.3, 1.9, 'altin', zs + .5)
    pah(T, [S(*q) for q in ((1, -3), (4, -6.6), (13, -6.6), (16, -3.6), (16, 3.6), (13, 6.6), (4, 6.6), (1, 3))], 'kemik', z, .7, 2)
    for x in (5.6, 9, 12.4): T.kapsul(S(x, -4.6), S(x + .8, 4.6), .7, .7, 'gece', z + 2)
    T.elips(S(9, 0), 2.6, 2.6, 'kor' if k > 1.5 else 'ruh', z + 3, kay=.05); T.kapsul(S(16, -4.4), S(16, 4.4), 1.5, 1.5, 'altin', z + 2)
    b = [(16, -4), (46, -3.6), (50, 0), (46, 3.6), (16, 4)]; T.cokgen([S(*q) for q in b], 'celik', 2, z + .5); T.cokgen([S(16, 0), S(50, 0), S(46, 3.6), S(16, 4)], 'celik', 1, z + .6, False); T.kapsul(S(19), S(45), .8, .5, 'gece', z + 1.5)
    if k > 1.5: T.kapsul(S(20), S(47), 1.1, .8, 'kor', z + 2, kay=.2)
    for i in range(6):
        for y, g in ((1, d), (-1, 5 - d)):
            x = 17 + i * 5 + g
            if x < 45.6: T.cokgen([S(x - 1.9, y * 3.4), S(x + 1.9, y * 3.4), S(x + 1.4 * y, y * 7)], dn, 3 if y < 0 else 2, z + .3, i > 0)
    T.cokgen([S(47, -2.6), S(47, 2.6), S(53.4, 1.2)], dn, 3, z + .3)
def tabut_(T, S, z, en=1., boy=1., m='ahsap', ton=2, ic=.72):   # tabut kapağı: baş +y, omuzları geniş altıgen; S(x yana, y yukarı)
    g = [(-4.6 * en, 20 * boy), (4.6 * en, 20 * boy), (8.6 * en, 10 * boy), (5.4 * en, -18 * boy), (-5.4 * en, -18 * boy), (-8.6 * en, 10 * boy)]; pah(T, [S(*q) for q in g], m, z, ic, ton); return g
def s_tabut(T, p, e, h2, zs, z2, S0):   # ön kolda tabut kapağı; ac: kapak açılır (içi ruh), gom: dikilen tabut gövdeyi örter
    a = p['sil']; c = 1 if math.cos(math.radians(a)) > -.35 else -1; F = yer(e, a, c); S = lambda x, y=0.: F(5.4 + x, -y); z = zs + 8; ac = p.get('ac', 0)
    if p.get('gom'): return gomu(T, p)
    T.cokgen([S(x - 3.4, y) for x, y in ((-4.6, 20), (4.6, 20), (8.6, 10), (5.4, -18), (-5.4, -18), (-8.6, 10))], 'ahsap', 0, z - 1)                                       # yan yüz
    if ac:
        g = tabut_(T, S, z); T.cokgen([S(x * .72, y * .84) for x, y in g], 'gece', 1, z + 1); n = 7
        for i in range(n): u, w = i / n, (i + 1) / n; f = lambda q: S(4.6 * (1 - q) * math.cos(9 * q), 2 + 11 * (1 - q) * math.sin(9 * q)); T.kapsul(f(u), f(w), 1.2 - u * .6, 1.2 - w * .6, 'ruh', z + 2, kay=.2 - u * .3)
        q = yon(8 + 74 * ac); K = lambda x, y=0.: S(8.4 + (x + 8.6) * q[0] * .55, y + (x + 8.6) * q[1] * .5); tabut_(T, K, z + 4, 1, 1, 'ahsap', 1)
    else:
        tabut_(T, S, z)
    if ac < .7:
        for a_, b_ in (((0, 14.6), (0, -8)), ((-3.6, 6.8), (3.6, 6.8))): T.kapsul(S(*a_), S(*b_), 1.3, 1.1, 'altin', z + 3)                                                                                  # haç
        for y in (15.4, -14.6): T.kapsul(S(-4.6, y), S(4.6, y), .9, .9, 'celik', z + 2.4)
        for y in (2, -5, -11): T.kapsul(S(-6.6 + (y < -4), y), S(-5.8 + (y < -4), y - 3), .7, .7, 'ruh', z + 3, kay=.1)                                                                      # aralıktan sızan ruh
def gomu(T, p):   # Gömü: yerden yükselen kapalı tabut gövdeyi örter
    if p['gom']:
        q = p['gom']; y0 = -64 * (1 - q); S = lambda x, y=0.: (x, y0 + 31 + y * 1.0); Z = 110; T.cokgen([(-13, y0 + 64), (9, y0 + 64), (17, y0 + 45), (10, y0 - 1), (-14, y0 - 1), (-21, y0 + 45)], 'ahsap', 0, Z - 1); g = [(-10, 33), (10, 33), (18, 14), (11, -32), (-11, -32), (-18, 14)]; pah(T, [S(*w) for w in g], 'ahsap', Z, .8, 2)
        for x in (-6, 1, 7): T.kapsul(S(x, 24), S(x * .8, -24), .45, .45, 'deri', Z + 1)
        for a_, b_ in (((0, 23), (0, -10)), ((-6.4, 11), (6.4, 11))): T.kapsul(S(*a_), S(*b_), 1.9, 1.7, 'altin', Z + 3)
        for y in (26, -26): T.kapsul(S(-10, y), S(10, y), 1.4, 1.4, 'celik', Z + 2)
        k = 'ruh'; [T.kapsul(S(*a_), S(*b_), 1.1 + .4 * p.get('par', 0), .8, k, Z + 4, kay=.1 + .2 * p.get('par', 0)) for a_, b_ in (((-15.6, 10), (-13.4, -2)), ((-12.6, -8), (-11.4, -20)), ((15.6, 8), (13.8, -4)), ((12.4, -12), (11.4, -22)))]
def fener_(T, q, a, z, k):   # sarkan fener: q asıldığı uç, a sarkma yönü, k ışık (1 sönük … 4 çakar)
    S = yer(q, a); T.kapsul(S(0), S(3.4), .7, .7, 'celik', z); T.cokgen([S(3, -1.6), S(3, 1.6), S(6, 4.6), S(6, -4.6)], 'altin', 2, z + 1); T.elips(S(10.4), 4.2, 4.6, 'gece', z); T.elips(S(10.6), 2.4 + .5 * min(k, 3), 2.8 + .5 * min(k, 3), 'ruh', z + 2, kay=.12 * k)
    for y in (-4, 0, 4): T.kapsul(S(6, y * .9), S(15, y), .7, .7, 'altin', z + 5 + (y == 0))
    T.kapsul(S(15.4, -4.4), S(15.4, 4.4), 1.1, 1.1, 'altin', z + 5); T.elips(S(17.6), 1.2, 1.2, 'kemik', z + 5)
    if k > 2.5: yildiz(T, S(10.4), 3 + 2.4 * k)
def s_fener(T, p, e, h2, zs, z2, S):   # kısa değnek, ucunda ruh feneri; sal: salınım (px), sav: savrulurken fener değneğin doğrultusuna yatar
    if p.get('bos'): return
    T.kapsul(S(-14), S(19), 1.3, 1.2, 'ahsap', zs); T.kapsul(S(-16), S(-13), 1.9, 1.5, 'altin', zs + .5); T.kapsul(S(17), S(20.6), 1.8, 1.5, 'altin', zs + 1); T.kapsul(S(5, -1), S(6.6, 1), .8, .8, 'deri', zs + 1)
    v = p.get('sav', 0); u = yon(p['sil']); g = (p.get('sal', 0) * .09, -1); d = (g[0] * (1 - v) + u[0] * v, g[1] * (1 - v) + u[1] * v); fener_(T, S(20.4), math.degrees(math.atan2(d[1], d[0])), zs + 4, p.get('isik', 1))
SILAH |= dict(can=Sil((230, 170, 110, 34), s_can), testere=Sil((250, 180, 120, 40), s_testere), tabut=Sil((196, 160, 90, 32), s_tabut), fener=Sil((200, 160, 92, 32), s_fener))
# --- izler: 5 kare; hepsi aynı renk ailesi (mor, koyu, ruh, açık, beyaz), her silahın kendi çizgisi
EVRE = ((0, 1, .1), (.12, .92, .3), (.34, .6, .5), (.55, .34, .7), (.72, .16, .9)); GENIS = (330, 230, 140, 75)
def ton(A, ic, u, kal):   # u: 0 kesen kenar … 1 iç kenar
    A.boya(ic, MOR); A.boya(ic & (u < .86), KOYU); A.boya(ic & (u < .68), RUH); A.boya(ic & (u < .46), ACIK); A.boya(ic & (u < (.3 if kal > .5 else .12)), BEYAZ)
def cizikle(A, ic, no, p, kuy, cizik): ser = (no.astype(int) * 7919 % 11) / 11.; return ic & ~((ser < cizik) & (p < kuy + .55 * (1 - kuy)))
def hilal(cx, cy, R, T, a0, a1, sy=1., egim=0., sivri=.05, uc=.75, evre=EVRE, alan=GENIS, enaz=.55):   # efekt.iz'in geniş tuvallisi
    ks = []
    for kuy, kal, cizik in evre:
        A = Alan(*alan); q = math.radians(egim); X, Y = A.X - cx, A.Y - cy; X, Y = X * math.cos(q) + Y * math.sin(q), (-X * math.sin(q) + Y * math.cos(q)) / sy
        r = np.hypot(X, Y); d = a1 - a0; p = (((np.degrees(np.arctan2(Y, X)) - a0) * np.sign(d)) % 360) / abs(d)
        k = np.where(p < 1 - sivri, np.clip((p - kuy) / (1 - kuy), 0, 1) ** uc, np.clip((1 - p) / sivri, 0, 1)) * T * kal; ic = (p <= 1) & (p >= kuy) & (r <= R) & (r > R - k) & (k > enaz); u = (R - r) / np.maximum(k, .01)
        ton(A, cizikle(A, ic, np.floor(R - r), p, kuy, cizik) | (ic & (u <= .25)), u, kal); ks.append(A)
    return ks
def mercek(A, a, b, T, bom=0., kuy=0., kal=1., cizik=0., uc=.62):   # tek kesik: iki ucu sivri mercek, b'ye doğru dolgun; bom: kavis (+ sola)
    dx, dy = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dy); ux, uy = dx / L, dy / L; X, Y = A.X - a[0], A.Y - a[1]; p = (X * ux + Y * uy) / L; v = -X * uy + Y * ux - bom * L * 4 * p * (1 - p)
    g = np.clip((p - kuy) / (uc - uc * kuy + 1e-6), 0, 1) ** .8 * np.clip((1 - p) / (1 - uc), 0, 1) ** .55 * T * kal; ic = (p >= kuy) & (p <= 1) & (np.abs(v) < np.maximum(g, 1.1) / 2) & (g > .3); ton(A, cizikle(A, ic, np.floor(v * 1.01), p, kuy, cizik), .5 - v / np.maximum(g, .01), kal)
def kesik(a, b, T, bom=.1, evre=EVRE, alan=GENIS, uc=.62):
    ks = []
    for kuy, kal, cizik in evre: A = Alan(*alan); mercek(A, a, b, T, bom, kuy, kal, cizik, uc); ks.append(A)
    return ks
DON = (0, 30, 60, 75, 90)   # 8 karede bir yinelenen vuruşta dönüş: iz kareleri 0,2,4,5,6. karede; 120°'de başa sarar (n 3'ün katı)
def firtina(cx, cy, R, sy, n, boy, T, yn=-1, faz=0, donus=DON, evre=((0, 1, 0), (.1, 1, .1), (.2, .85, .2), (.35, .65, .3), (.5, .45, .4))):   # çevrede dönen ağızlar; öndeki iri, arkadaki küçük
    ks = []
    for f, (kuy, kal, cizik) in enumerate(evre):
        A = Alan(*GENIS)
        for i in range(n):
            q = math.radians(faz + 360 * i / n + yn * donus[f]); o = .8 - .3 * math.sin(q); k = lambda w: (cx + R * math.cos(w), cy + R * sy * math.sin(w)); w = boy * o / R; mercek(A, k(q - yn * w), k(q), T * o, -.12 * yn, kuy, kal, cizik, .7)
        ks.append(A)
    return ks
def ust(*ks):   # izleri üst üste bindirir (sonraki öne)
    r = ks[0]
    for k in ks[1:]:
        for A, C in zip(r, k): m = C.a[..., 3] > 0; A.a[m] = C.a[m]
    return r
def cift(cx, cy, R, T, a0, a1, sy=1., egim=0., ara=8, kay=14, **k): return ust(hilal(cx, cy, R - ara, T * .75, a0 + math.copysign(kay, a1 - a0), a1, sy, egim, **k), hilal(cx, cy, R, T, a0, a1, sy, egim, **k))   # hançer: iki koşut ince hilal
def saplama(xs, u=64, g=5, evre=((1, 0), (.86, 8))):   # yere iniş çizgileri (çakma: 2 kare)
    ks = []
    for kal, b in evre:
        A = Alan(*GENIS)
        for x, y0, w in xs: v = np.clip((A.Y - y0 - b) / (u - b), 0, 1); G = w * kal * (1 - v) ** .8; ic = (A.Y >= y0 + b) & (A.Y <= y0 + u) & (np.abs(A.X - x) <= G); q = np.abs(A.X - x) / np.maximum(G, .1); A.boya(ic, KOYU); A.boya(ic & (q < .76), RUH); A.boya(ic & (q < .5), ACIK); A.boya(ic & (q < .26), BEYAZ)
        ks.append(A)
    return ks
def saplama_iz(xs, u): return saplama(xs, u, evre=((1, 0), (.9, 10), (.6, 26), (.36, 38), (.18, 48)))
IZ = {}
IZ['hancer'] = lambda: dict(
    hafif1=cift(0, 28, 44, 7, 128, -52, .62), hafif2=cift(0, 29, 44, 7, -75, 102, .62),
    hafif3=ust(hilal(5, 28, 45, 7, 215, -120, .5, 16), hilal(5, 28, 45, 7, 200, -140, .5, -16)),
    agir=cift(10, 42, 50, 9, -165, 24, .84, ara=10), agir2=ust(kesik((-14, 47), (52, 10), 9, .1), kesik((-16, 2), (55, 50), 10, -.1)), kaldir=yerden(cift(-2, 36, 47, 8, -68, 106, 1.)),
    hava1=cift(0, 27, 44, 7, 132, -58, .7), hava2=cift(0, 28, 44, 7, -78, 104, .74), hava3=cift(11, 20, 37, 8, 150, -190, .98),
    cakma=saplama(((8, 0, 4.4), (-3, 3, 3.6))), kosuv=cift(6, 21, 48, 7, 178, -62, .44), infaz=cift(14, 28, 67, 11, 166, -62, .46, ara=12),
    hasat=yerden(ust(hilal(0, 41, 97, 7, 200, 36, .42), hilal(0, 41, 97, 7, 20, -144, .42), firtina(0, 41, 62, .45, 6, 44, 8, faz=30), firtina(0, 41, 92, .42, 6, 62, 11)), -2),
    gecis=ust(kesik((-20, 47), (57, 5), 9, .08), kesik((-18, 3), (59, 48), 9, -.08)),
    yet1=ust(kesik((-16, 40), (47, 52), 6, .06), kesik((-20, 26), (52, 34), 7, -.04), kesik((-16, 30), (50, 12), 7, .05), kesik((-10, 10), (46, 2), 5, -.05)),
    yet2=ust(kesik((-8, 58), (50, 10), 8, .14), kesik((-14, 46), (42, 1), 7, .14)))
def kut(cx, cy, R, T, a0, a1, sy=1., egim=0., **k): return hilal(cx, cy, R, T, a0, a1, sy, egim, sivri=.012, uc=.42, evre=((0, 1, .06), (.1, .94, .16), (.3, .66, .34), (.5, .4, .55), (.68, .2, .8)), **k)   # tokmak: kalın, küt, içi dolu
def yerden(ks, y=0):   # toprağın altı görünmez
    for A in ks: A.a[A.Y < y] = 0
    return ks
def sivriler(xs, evre=(1, .92, .6, .35, .15)):   # yerden fışkıran taş dişleri: (x, boy, yarı en, yatıklık)
    ks = []
    for f, k in enumerate(evre):
        A = Alan(*GENIS)
        for x, b, g, y in xs:
            for o, c in ((1, KOYU), (.72, RUH), (.45, ACIK), (.22, BEYAZ)): A.cizgi((x, -1), (x + y * k, b * k * (.72 + .28 * o)), g * o * (1 - f * .12), .3, c)
        A.a[A.Y < 0] = 0; ks.append(A)
    return ks
IZ['tokmak'] = lambda: dict(
    hafif1=kut(8, 30, 53, 27, 142, -52, .7), hafif2=kut(6, 35, 54, 27, -74, 104, .74), hafif3=ust(kut(10, 33, 62, 32, 152, -44, .76), sivriler(((44, 12, 4, -5), (58, 16, 4, 2), (69, 11, 3, 5)))),
    agir=ust(kut(12, 36, 74, 40, 150, -38, .74), sivriler(((44, 14, 4, -6), (56, 20, 5, -3), (70, 24, 5, 3), (82, 14, 4, 6)))), agir2=kut(1, 28, 62, 19, 196, -150, .43), kaldir=kut(2, 41, 56, 24, -70, 118, .86),
    hava1=kut(4, 28, 52, 25, 146, -60, .76), hava2=kut(4, 31, 52, 25, -78, 108, .8), hava3=kut(6, 26, 56, 29, 150, -66, .84), cakma=saplama(((14, -4, 11), (4, 8, 4), (24, 8, 4)), 70),
    kosuv=kut(6, 27, 58, 24, -166, 60, .5), infaz=ust(kut(12, 32, 72, 37, 152, -40, .62), sivriler(((50, 13, 4, -5), (64, 20, 5, 0), (76, 14, 4, 5)))),
    gecis=ust(kut(8, 32, 59, 30, 150, -44, .68), sivriler(((44, 12, 4, -4), (57, 15, 4, 3)))),
    hasat=ust(yerden(hilal(0, -3, 123, 30, 66, 181, .67, sivri=.004, uc=.9)), yerden(hilal(2, -3, 122, 30, 114, -1, .67, sivri=.004, uc=.9)), sivriler([(x, 12 + 22 * (1 - abs(x) / 130) * (.6 + .4 * abs(math.sin(x * .37))), 5, x * .09) for x in range(-112, 121, 16)])),
    yet1=ust(kesik((-6, 58), (40, -2), 24, .16), sivriler(((-14, 14, 4, -5), (0, 11, 3, -3), (24, 18, 4, -6), (38, 26, 5, 0), (52, 20, 4, 5), (63, 12, 3, 5)))))
def durt(a, b, T, yan=1.5, isin=9, us=1.3, evre=((0, 1), (.22, .86), (.5, .55), (.72, .3), (.86, .14))):   # mızrak: düz, sivri şerit; ucunda parıltı, iki yanında hız çizgisi (yan: T katı uzaklık; us: dolgunlaşma, büyüdükçe gövdenin önü açılır)
    ks = []; dx, dy = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dy); ux, uy = dx / L, dy / L
    for f, (kuy, kal) in enumerate(evre):
        A = Alan(*GENIS); X, Y = A.X - a[0], A.Y - a[1]; p = (X * ux + Y * uy) / L; v = np.abs(-X * uy + Y * ux); q = (p - kuy) / (1 - kuy)
        g = np.where(q < .8, np.clip(q / .8, 0, 1) ** us, np.clip((1 - q) / .2, 0, 1)) * T / 2 * kal; ic = (q >= 0) & (q <= 1) & (v <= np.maximum(g, .6)); u = v / np.maximum(g, .6)
        A.boya(ic, MOR); A.boya(ic & (u < .9), KOYU); A.boya(ic & (u < .72), RUH); A.boya(ic & (u < .48), ACIK); A.boya(ic & (u < .26), BEYAZ)
        for s, p0, p1, w in ((1, .3, .82, 1.), (-1, .12, .7, 1.), (.62, .05, .4, .7), (-.68, .4, .66, .7)):   # hız çizgileri: geriden dağılır
            o = min(p1 - .04, p0 + f * .13); m = lambda e: (a[0] + dx * e - uy * s * T * yan / 2, a[1] + dy * e + ux * s * T * yan / 2)
            if f < 4: A.cizgi(m(o), m(p1), .2, w * (1 - f * .2), RUH if abs(s) == 1 else KOYU)
        r = isin * (1, .8, .5, .3, .15)[f]; c = (b[0] - ux * 3, b[1] - uy * 3)
        for w in (0, 90, 180, 270): rr = min(r, 5.) if w == 0 else r; A.cizgi(c, top(c, yon(w, rr)), 1.5 * kal + .3, .2, ACIK); A.cizgi(c, top(c, yon(w, rr * .62)), .9 * kal + .2, .2, BEYAZ)
        ks.append(A)
    return ks
def simsek_iz(a, b, gen, n=9, sey=3, evre=(1, .8, .5, .3, .16)):   # kırık yıldırım kolu
    rg = np.random.RandomState(sey); N = [(a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n + (0 if i in (0, n) else (gen if i % 2 else -gen) * rg.uniform(.55, 1))) for i in range(n + 1)]; ks = []
    for f, k in enumerate(evre):
        A = Alan(*GENIS); bas = int(f * n * .18)
        for c, w in ((KOYU, 2.4), (RUH, 1.7), (BEYAZ, .8)):
            for i in range(bas, n): A.cizgi(N[i], N[i + 1], w * k, w * k * .9, c)
        for i in range(bas + 1, n, 3): q = (N[i][0] + 7, N[i][1] + (6 if i % 2 else -6) * 1.2); A.cizgi(N[i], q, 1.2 * k, .2, RUH)
        ks.append(A)
    return ks
def dev_uc(x0, x1, y, h, evre=((0, 1), (.2, .9), (.45, .62), (.66, .36), (.82, .18))):   # Büyük Hasat: ruhtan dev mızrak ucu, ortası oluklu
    ks = []
    for f, (kuy, kal) in enumerate(evre):
        A = Alan(*GENIS); q = (A.X - x0) / (x1 - x0); v = np.abs(A.Y - y); g = np.where(q < .34, np.clip(q / .34, 0, 1) ** .55, np.clip((1 - q) / .66, 0, 1) ** .8) * h / 2 * kal; u = v / np.maximum(g, .6); r = np.floor(A.Y / 2).astype(int) * 7919 % 13 / 13.; ic = (q >= kuy + (.34 * r * (1 - kuy) if f else 0)) & (q <= 1) & (v <= g); ser = np.floor(A.Y / 2).astype(int) * 7919 % 11 / 11.; A.boya(ic & (u > .5) & (u <= .62) & (ser > .3), MOR); A.boya(ic & (u > .3) & (u <= .5) & (ser > .72) & (q > .3), KOYU); A.boya(ic & (u > .62), KOYU); A.boya(ic & (u > .74), RUH); A.boya(ic & (u > .84), ACIK); A.boya(ic & (u > .92), BEYAZ); A.boya(ic & (v < 2.2 * kal + .4), ACIK); A.boya(ic & (v < 1.1), BEYAZ); ks.append(A)
    return ks
IZ['mizrak'] = lambda: dict(
    hafif1=durt((4, 25), (93, 25), 14, 1.5), hafif2=durt((4, 25), (93, 38), 14, 1.4), hafif3=hilal(4, 26, 83, 15, 112, -24, .46, -6, uc=1.1), agir=durt((-4, 25), (98, 25), 23, 1.4, 13),
    agir2=yerden(hilal(4, 34, 84, 17, -152, 34, .46, 6, uc=1.1)), kaldir=yerden(hilal(0, 36, 72, 16, -76, 84, .82, uc=1.1)), hava1=durt((0, 33), (84, -9), 15, 1.6, 11), hava2=durt((0, 28), (87, 25), 20, 2.1, 13),
    hava3=hilal(10, 21, 61, 14, 96, -196, .68, uc=1.1), cakma=saplama(((6, -4, 3.4), (-3, 6, 1.6), (14, 4, 1.6)), 84), kosuv=durt((-4, 23), (94, 23), 19, 1.55, 12), infaz=durt((-24, 27), (108, 29), 34, 1.55, 18, 2.4),
    hasat=ust(durt((-24, 27), (128, 27), 16, 3.4, 4), dev_uc(24, 153, 28, 62)), gecis=durt((-3, 37), (98, 18), 21, 1.5, 13), yet1=ust(simsek_iz((-14, 30), (92, 24), 15, 10, 4), simsek_iz((-8, 18), (92, 24), 10, 8, 9), durt((0, 24), (100, 24), 17, 1.8, 15)),
    yet2=ust(saplama_iz(((23, 0, 5.),), 56), sivriler(((2, 13, 3.5, -4), (12, 18, 4, -4), (34, 20, 4, 4), (43, 12, 3, 4))), sivriler(((-4, 8, 2.5, -3),))))
def bogum(R, sy, en): return lambda X, Y, r, m: m + (1 - m) * np.abs(np.cos(np.pi * np.arctan2(Y, X) * R * (.55 + .45 * sy) / en))   # zincir izi halka halka incelip kalınlaşır
def halkali(cx, cy, R, T, a0, a1, sy=1., egim=0., en=6.5, alan=GENIS, uc=.6, evre=((0, 1, .5), (.12, .95, .4), (.32, .75, .15), (.52, .5, -.1), (.7, .34, -.3))):   # zincir: halkaları okunan ince uzun yay; sönerken tane tane dağılır
    ks = []
    for kuy, kal, m in evre:
        A = Alan(*alan); q = math.radians(egim); X, Y = A.X - cx, A.Y - cy; X, Y = X * math.cos(q) + Y * math.sin(q), (-X * math.sin(q) + Y * math.cos(q)) / sy
        r = np.hypot(X, Y); d = a1 - a0; p = (((np.degrees(np.arctan2(Y, X)) - a0) * np.sign(d)) % 360) / abs(d); g = np.clip((p - kuy) / (1 - kuy), 0, 1) ** uc * np.clip((1 - p) / .03, 0, 1); esn = np.hypot(X / np.maximum(r, 1), Y / np.maximum(r, 1) / sy)   # yassı elipste kalınlık korunur
        k = g * T * kal * np.minimum(esn, 2.2) * bogum(R, sy, en)(X, Y, r, m); ic = (p <= 1) & (p >= kuy) & (r <= R) & (r > R - k) & (k > .6); u = (R - r) / np.maximum(k, .01)
        A.boya(ic, KOYU); A.boya(ic & (u < .8), RUH); A.boya(ic & (u < .55), ACIK); A.boya(ic & (u < .28), BEYAZ)
        k2 = g * kal * np.minimum(esn, 2.2); ri = R - (T + 3) * np.minimum(esn, 2.2); ic = (p <= .96) & (p >= kuy + .12) & (np.abs(r - ri) < 1.1 * k2) & (np.cos(2 * np.pi * np.arctan2(Y, X) * R * (.55 + .45 * sy) / en) > .1); A.boya(ic, KOYU); ks.append(A)   # içte kopuk halka gölgesi
    return ks
def donen(cx, cy, R, T, sy, boy=150, n=2, yn=1, faz=0, donus=(0, 45, 90, 112, 135), evre=((0, 1, .5), (.05, 1, .45), (.12, .92, .35), (.22, .8, .2), (.34, .62, .05)), en=6.5):   # dönen zincir: 8 karede yarım tur, iz başa sarınca kopmaz
    return [ust(*[halkali(cx, cy, R, T, faz + 360 * i / n + yn * donus[f] - yn * boy, faz + 360 * i / n + yn * donus[f], sy, en=en, evre=(evre[f],)) for i in range(n)])[0] for f in range(5)]
def halka_duz(a, b, T, dalga=0, boy=60, burgu=0, isin=12, en=7., alan=GENIS, evre=((0, 1, .5), (.2, .95, .35), (.45, .75, 0), (.66, .5, -.25), (.82, .32, -.4))):   # gergin atılan zincir: halkalı şerit; burgu: çevresine sarılan ikinci tel
    ks = []; L = math.dist(a, b); ux, uy = (b[0] - a[0]) / L, (b[1] - a[1]) / L
    for f, (kuy, kal, m) in enumerate(evre):
        A = Alan(*alan); X, Y = A.X - a[0], A.Y - a[1]; x = X * ux + Y * uy; y = -X * uy + Y * ux; p = x / L; g = np.clip((p - kuy) / .25, 0, 1) ** .6; bg = np.abs(np.cos(np.pi * x / en))
        for s in ((1, -1) if burgu else ()):
            o = s * burgu * np.sin(2 * np.pi * x / boy) * np.clip((1 - p) / .1, 0, 1); w = 1.5 * kal * (.4 + .6 * np.abs(np.cos(np.pi * x / en))); ic = (p >= kuy + .05) & (p < .97) & (np.abs(y - o) < w); A.boya(ic, KOYU if s < 0 else RUH)
        v = np.abs(y - dalga * np.sin(2 * np.pi * x / boy) * (1 - p)); w = T / 2 * kal * g * (m + (1 - m) * bg); ic = (p >= kuy) & (p <= 1) & (v < w); u = v / np.maximum(w, .01)
        A.boya(ic, KOYU); A.boya(ic & (u < .85), RUH); A.boya(ic & (u < .6), ACIK); A.boya(ic & (u < .32), BEYAZ); r = isin * (1, .85, .55, .3, .12)[f]; c = (b[0] - ux * 2, b[1] - uy * 2)
        for w, o in ((90, 1), (-90, 1), (130, .8), (-130, .8), (0, 0)): r2 = min(4., r) if w == 0 else r * o; q = top(c, yon(w + math.degrees(math.atan2(uy, ux)), r2)); A.cizgi(c, q, 1.9 * kal, .2, RUH); A.cizgi(c, lerp(c, q, .6), 1.2 * kal, .2, BEYAZ)
        ks.append(A)
    return ks
UZUN = (430, 230, 165, 75)
IZ['zincir'] = lambda: dict(
    hafif1=halkali(0, 26, 106, 6, 104, -38, .24), hafif2=halkali(0, 31, 106, 6, -106, 44, .29), hafif3=donen(2, 30, 96, 6, .29), agir=halka_duz((10, 27), (157, 26), 9, 5, 46, 0, 17),
    agir2=halkali(0, 12, 112, 8, 126, -12, .57, uc=.8), kaldir=yerden(halkali(-2, 36, 88, 7, -84, 86, .7)), hava1=halkali(-4, 13, 102, 6, 102, -66, .31), hava2=halkali(-6, 24, 104, 6, -112, 104, .34), hava3=halkali(2, 12, 92, 7, 40, 370, .43),
    cakma=saplama(((18, -4, 3.6), (6, 6, 1.6), (28, 3, 1.6)), 80), kosuv=halkali(-6, 20, 104, 6, -160, 56, .2), infaz=halkali(-16, 24, 116, 9, 112, -40, .35), hasat=ust(donen(0, 42, 130, 8, .33), donen(0, 40, 82, 5, .3, 120, faz=60)),
    gecis=halkali(-6, 24, 116, 7, 108, -42, .32), yet1=ust(donen(0, 33, 112, 7, .3), donen(0, 38, 76, 5, .3, 130, faz=70), donen(0, 44, 42, 4, .3, 110, faz=140, en=5)), yet2=halka_duz((8, 30), (224, 29), 9, 4, 70, 14, 28, alan=UZUN))
def cember(cx, cy, rx, ry, T, evre=((.84, 1), (.94, .85), (1, .6), (1.04, .36), (1.07, .18)), alan=GENIS):   # bırakış halkası: dar, dik elips; büyürken incelir
    ks = []
    for f, (o, kal) in enumerate(evre):
        A = Alan(*alan); X, Y = (A.X - cx) / (rx * o), (A.Y - cy) / (ry * o); r = np.hypot(X, Y); d = (1 - r) * np.hypot(X * rx * o, Y * ry * o) / np.maximum(r, .01); w = T * kal * (.35 + .65 * np.abs(X) ** .5); q = np.degrees(np.arctan2(Y, X)) % 360; ic = (d >= 0) & (d < np.maximum(w, 1.05))
        if f > 1: ic &= (np.floor(q / 11).astype(int) * 7919 % 13 / 13.) > (.2, .45, .65)[f - 2]
        u = d / np.maximum(w, .01); A.boya(ic, KOYU); A.boya(ic & (u < .75), RUH); A.boya(ic & (u < .4), ACIK); ks.append(A)
    return ks
def yay_izi(cx, cy, R, T, a0, a1, sy, **k):   # yay silueti: ince hilal + iki ucunu bağlayan ruh kirişi
    ks = hilal(cx, cy, R, T, a0, a1, sy, uc=.5, **k); r = lambda w: (cx + (R - 1.2) * math.cos(math.radians(w)), cy + (R - 1.2) * math.sin(math.radians(w)) * sy)
    for f, A in enumerate(ks[:4]):
        q = a0 + (a1 - a0) * (.06, .18, .4, .62)[f]; m = A.a[..., 3] > 0; e = A.a.copy(); A.cizgi(r(q), r(a1 - (a1 - a0) * .03), .75 - f * .1, .75 - f * .1, RUH if f < 2 else KOYU); A.a[m] = e[m]
    return ks
def isinlar(xs, evre=((0, 1), (.2, 1.06), (.45, 1.12), (.68, 1.16), (.86, 1.18))):   # göğe çıkan ok ışınları: (x, y0, boy, kalınlık, açı)
    ks = []
    for f, (b, u) in enumerate(evre):
        A = Alan(*GENIS)
        for x, y, L, w, a in xs:
            p, q = top((x, y), yon(a, L * b)), top((x, y), yon(a, L * u)); k = 1 - f * .19
            for c, o in ((KOYU, 1), (RUH, .72), (BEYAZ, .36)): A.cizgi(p, q, w * k * o, .2 + .3 * w * k * o, c)
            for s in (145, -145): A.cizgi(q, top(q, yon(a + s, w * 2.6 * k)), w * .5 * k, .2, ACIK)
        ks.append(A)
    return ks
IZ['yay'] = lambda: dict(
    kaldir=yerden(yay_izi(-4, 30, 48, 7, -80, 87, .86)), agir2=yerden(yay_izi(-10, 17, 50, 6, -62, 86, .57)), kosuv=ust(durt((-10, 6), (42, 8), 8, 1.5, 8), hilal(-4, 4, 45, 5, -4, 62, .62)),
    gecis=yerden(ust(cember(31, 23, 9, 26, 5), durt((-8, 30), (44, 30), 9, 2.6, 11))), infaz=yerden(ust(durt((-20, 29), (92, 29), 13, 2.8, 16), cember(34, 28, 10, 31, 5), cember(62, 28, 7, 19, 4))),
    hasat=ust(yerden(cember(15, 3, 46, 13, 5)), isinlar(((15, 26, 46, 4.2, 90), (2, 14, 40, 2.4, 100), (30, 14, 40, 2.4, 80), (-14, 6, 34, 1.7, 108), (45, 6, 34, 1.7, 72)))),
    cakma=saplama(((7, -3, 3.2), (-4, 8, 1.4), (17, 6, 1.4)), 62))
def dalga(c, aci, R, T, gen=68, iz=26, bog=4, n=5, evre=((0, 1), (3, .85), (5.5, .58), (7.5, .34), (9, .18)), alan=GENIS, oy=1., tek=False, prc=9):   # yumruk: küt şok cephesi, dört boğumlu; ardında kısa kalın çizgiler. c cephenin merkezi, iz çizgi boyu
    ks = []; ca, sa = math.cos(math.radians(aci)), math.sin(math.radians(aci))
    for f, (il, kal) in enumerate(evre):
        A = Alan(*alan); X, Y = A.X - c[0], A.Y - c[1]; X, Y = X * ca + Y * sa, (-X * sa + Y * ca) / oy; r = np.hypot(X, Y); w = np.degrees(np.arctan2(Y, X)); v = np.clip(np.abs(w) / gen, 0, 1)
        for o, RR, TT in (((1, R + il, T * kal),) if tek else ((0, (R + il) * .66, T * .5 * kal), (1, R + il, T * kal))):
            q = RR + (R * .07 * (np.abs(np.sin(np.pi * bog * (w + gen) / (2 * gen))) - 1) if bog else 0); k = TT * (1 - v ** 2) ** .6; ic = (np.abs(w) < gen) & (r <= q) & (r > q - np.maximum(k, .9)) & (k > .2)
            if f > 1: ic &= (np.floor((w + gen) / prc).astype(int) * 7919 % 13 / 13.) > (.16, .42, .62)[f - 2]
            u = (q - r) / np.maximum(k, .9)
            if o: A.boya(ic, MOR); A.boya(ic & (u < .88), KOYU); A.boya(ic & (u < .7), RUH); A.boya(ic & (u < .46), ACIK); A.boya(ic & (u < (.28 if kal > .4 else .12)), BEYAZ)
            else: A.boya(ic, KOYU); A.boya(ic & (u < .5), RUH)
        if f < 4 and iz:
            for i in range(n):
                y = (i - (n - 1) / 2) / max((n - 1) / 2, 1) * R * .8; b = R * (1 - (y / R) ** 2) ** .5 - T - 1.5; bas = -iz * (1, .7, .95, .6, .85)[i % 5] * (1 - f * .24) + b * (.18 * f); g = lambda x: (c[0] + x * ca - y * oy * sa, c[1] + x * sa + y * oy * ca)
                if b > bas + 2: A.cizgi(g(bas), g(b), .25, (1.7, 1.1, 2., 1.1, 1.7)[i % 5] * (1 - f * .22), RUH if i % 2 == 0 else KOYU)
        ks.append(A)
    return ks
def arkadan(ks, x=0, rx=15, y0=5, y1=58):   # izin gövdeye düşen yeri boşalır: çizgiler karakterin arkasından geçiyormuş gibi durur
    for A in ks: s = np.floor(A.Y).astype(int) * 7919 % 7; A.a[(((A.X - x) / (rx + s)) ** 2 + ((A.Y - (y0 + y1) / 2) / ((y1 - y0) / 2)) ** 2) < 1] = 0
    return ks
def yagan(ks):   # yumruk yağmuru: her karede başka yükseklikte iki üç küçük cephe; gövdenin önü açık kalır. (x, y, R, kalınlık, açı)
    r = []
    for f, ds in enumerate(ks):
        A = Alan(*GENIS)
        for x, y, R, T, a in ds: C = dalga((x, y), a, R, T, 70, 6, 0, 3, ((0, 1),), tek=True)[0]; m = C.a[..., 3] > 0; A.a[m] = C.a[m]
        if f < 3:
            for x, y, L in ((-1 + 4 * f, 55, 12), (0 + 5 * f, 8, 14)): A.cizgi((x, y), (x + L, y), .2, 1.1 - .3 * f, RUH)   # yalnız başın üstünde ve ayak hizasında hız çizgisi
        r.append(A)
    return r
IZ['yumruk'] = lambda: dict(
    hafif1=dalga((20, 30), 0, 18, 6, 72, 24, n=3), hafif2=ust(hilal(4, 26, 34, 8, -86, 30, .66, uc=.4, sivri=.2), dalga((19, 32), 34, 19, 6, 64, 14)),
    hafif3=ust(hilal(4, 22, 39, 12, 118, -30, .96, uc=.45, sivri=.2), dalga((22, 24), -40, 22, 7, 62, 16)), agir=dalga((26, 29), 0, 28, 10, 74, 40, oy=.98), agir2=dalga((19, 26), 0, 23, 8, 76, 40, oy=1.),
    kaldir=ust(dalga((16, 60), 82, 23, 9, 66, 58, oy=.9), hilal(-2, 36, 40, 8, -62, 40, .9, uc=.4, sivri=.2)), hava1=dalga((19, 25), -14, 20, 6, 74, 24, n=3), hava2=ust(hilal(4, 28, 34, 8, -92, 34, .72, uc=.4, sivri=.2), dalga((18, 33), 36, 20, 6, 64, 14)),
    hava3=ust(hilal(4, 20, 37, 12, 118, -46, .96, uc=.45, sivri=.2), dalga((20, 10), -58, 24, 8, 62, 18)), cakma=[ust([a], [b])[0] for a, b in zip(saplama(((15, 4, 4.4), (3, 14, 2), (27, 12, 2)), 60), dalga((15, 14), -90, 17, 7, 66, 0, evre=((0, 1), (1, .85))))],
    kosuv=dalga((20, 27), 0, 22, 8, 76, 30, n=3), infaz=arkadan(ust(dalga((28, 30), 0, 41, 13, 60, 70, oy=.86, n=7), dalga((22, 30), 0, 24, 5, 70, 0)), 4), hasat=yerden(arkadan(ust(dalga((30, 40), 0, 52, 9, 62, 0, oy=.86), dalga((40, 40), 0, 78, 20, 50, 128, oy=.72, n=9, prc=5)), 4, 17)),
    gecis=ust(hilal(4, 28, 41, 9, 126, -10, .5, uc=.45, sivri=.2), dalga((21, 27), 0, 24, 8, 72, 40)), yet1=yagan((((31, 31, 14, 5, 0), (35, 46, 9, 3, 14), (34, 15, 9, 3, -12)), ((30, 42, 13, 4.6, 10), (36, 25, 9, 3, -4)), ((31, 20, 13, 4.6, -10), (36, 37, 9, 3, 6)), ((33, 33, 12, 3, 0), (37, 47, 7, 2, 14)), ((37, 26, 8, 1.8, -6),))),
    yet2=ust(hilal(2, 26, 42, 12, -80, 88, .72, uc=.45, sivri=.15), dalga((16, 36), 28, 26, 7, 58, 18)))
def cark(cx, cy, R, n=3, T=9, donus=(0, 40, 80, 110, 130), git=(0, 4, 8, 11, 13), evre=((0, 1, .05), (.06, .9, .2), (.14, .68, .35), (.26, .44, .5), (.4, .24, .65))):   # fırlatılan tırpanın çarkı: üç kıvrık ağız ve ince çember, ileri yuvarlanır
    ks = []
    for f, (kuy, kal, cizik) in enumerate(evre):
        A = Alan(*GENIS); x = cx + git[f]
        for i in range(n):
            q = 60 - 360 * i / n - donus[f]; C = hilal(x, cy, R, T, q + 128, q, 1, 0, .16, .7, ((kuy, kal, cizik),))[0]; m = C.a[..., 3] > 0; A.a[m] = C.a[m]
            p, w = top((x, cy), yon(q, R * .94)), top((x, cy), yon(q + 34, R * .3)); e = A.a.copy(); m = e[..., 3] > 0; A.cizgi(w, p, .5, 1.5 * kal, KOYU); A.a[m] = e[m]
        ks.append(A)
    return ks
IZ['tirpan'] = lambda: dict(agir2=yerden(hilal(3, 28, 61, 24, 176, -152, .43, uc=.6)), gecis=yerden(hilal(6, 21, 62, 25, 146, -34, .66)), yet1=ust(dalga((2, 33), 0, 58, 22, 96, 0, 0, oy=.54, tek=True, prc=2.6), dalga((-6, 33), 0, 43, 4, 74, 0, 0, oy=.53, tek=True, prc=5)), yet2=cark(23, 31, 27))
def halka_(x, y, rx, ry, T): return yerden(cember(x, y, rx, ry, T, evre=((.98, 1), (1, .82), (1.02, .58), (1.04, .34), (1.055, .18))))   # büyük halka: ilk karede kutunun ucunda
def cinla(x, y, rx, ry, T=4): return cember(x, y, rx, ry, T, evre=((.62, 1), (.8, .9), (.94, .6), (1.02, .36), (1.07, .2)))   # çanın değdiği yerden açılan halka
IZ['can'] = lambda: dict(
    hafif1=ust(kut(4, 30, 57, 21, 142, -52, .7), cinla(44, 22, 14, 21)), hafif2=ust(kut(4, 35, 57, 21, -74, 104, .74), cinla(42, 44, 14, 20)), hafif3=ust(kut(8, 33, 61, 26, 152, -44, .8), cinla(50, 14, 17, 24, 5)),
    agir=ust(kut(10, 36, 69, 32, 150, -38, .78), cinla(56, 20, 21, 34, 6)), agir2=kut(4, 28, 61, 17, 196, -150, .46), kaldir=ust(kut(2, 41, 55, 20, -70, 118, .88), cinla(16, 72, 22, 11)),
    hava1=kut(4, 28, 51, 21, 146, -60, .82), hava2=kut(4, 31, 51, 21, -78, 108, .86), hava3=ust(kut(6, 26, 55, 25, 150, -66, .88), cinla(32, 2, 22, 13)), cakma=saplama(((14, -4, 11), (4, 8, 4), (24, 8, 4)), 70),
    kosuv=kut(6, 27, 57, 21, -166, 60, .56), infaz=ust(kut(12, 32, 73, 31, 152, -40, .64), cinla(60, 18, 22, 26, 6)), gecis=ust(kut(8, 32, 57, 25, 150, -44, .68), cinla(46, 16, 16, 20)),
    hasat=ust(halka_(0, 41, 125, 44, 13), halka_(0, 41, 92, 34, 8), halka_(0, 41, 57, 24, 5)), yet1=ust(halka_(0, 37, 113, 40, 12), halka_(0, 37, 78, 30, 6)))
def disli(ks, cx, cy, sy, R, n=24, d=4.5):   # testere: savuruşun dış kenarı diş diş
    for f, A in enumerate(ks): X, Y = A.X - cx, (A.Y - cy) / sy; w = (np.degrees(np.arctan2(Y, X)) / (360 / n) + f * .3) % 1; A.a[np.hypot(X, Y) > R - d * w] = 0
    return ks
def kemir(cx, cy, R, T, a0, a1, sy, **k): return disli(cift(cx, cy, R, T, a0, a1, sy, ara=9, **k), cx, cy, sy, R)
def talas(x0, x1, y0, y1, n=11, sey=3):   # dişin söktüğü: ileri akan kesikler, yukarı saçılan kıvılcım ve kemik tozu
    ks = []; rg = np.random.RandomState(sey); L = [(rg.rand(), rg.rand(), rg.rand()) for _ in range(n)]; ym = (y0 + y1) / 2 - 3
    for f, kal in enumerate((1, .92, .7, .45, .22)):
        A = Alan(*GENIS)
        for i, (a, b, c) in enumerate(L):
            if i >= n * (1.1 - .13 * f): continue
            u = (a + f * .21) % 1; x = x0 + 8 + (x1 - x0 - 26) * u; e = x + (14 + 14 * b) * kal; y = ym + (c - .5) * 9; h = (c - .42) * (y1 - y0) * (.35 + .65 * u)
            for g, w, m in ((1.9, 0, KOYU), (1.3, .5, RUH), (.7, 1, ACIK if i % 3 else BEYAZ)): A.cizgi((x + w, y), (min(e, x1) - w, y + h), g * kal * .5, g * kal, m)
        for g, m in ((2.8, KOYU), (2., RUH), (1.1, ACIK)): A.cizgi((x0 + 4, ym), (x1 - 2 - 5 * f, ym), g * .5 * kal, g * kal, m)
        for y in (y0 + 2, y1 - 2): x = x0 + 14 + (x1 - x0 - 24) * ((f * .37 + (y > ym) * .4) % 1); A.cizgi((x, y), (x + 5, y + (2 if y > ym else -1)), .4, 1.2 * kal, RUH)
        ks.append(A)
    return ks
IZ['testere'] = lambda: dict(
    hafif1=kemir(4, 28, 57, 19, 142, -52, .7), hafif2=kemir(4, 32, 57, 19, -74, 104, .76), hafif3=talas(0, 68, 4, 48), agir=talas(0, 68, 4, 50, 13, 5), agir2=kemir(6, 32, 65, 21, 178, -88, .72), kaldir=kemir(2, 42, 53, 19, -70, 118, .9),
    hava1=kemir(4, 27, 53, 18, 146, -60, .78), hava2=kemir(4, 28, 53, 18, -78, 108, .82), hava3=ust(kemir(4, 14, 52, 17, 60, -96, .78), talas(4, 54, -18, 26, 8, 7)), cakma=saplama(((10, -4, 9), (-2, 8, 4), (22, 8, 4)), 66), kosuv=ust(kemir(6, 23, 61, 15, -160, 44, .42), talas(8, 66, 6, 40, 7, 9)),
    infaz=kemir(12, 30, 73, 28, 152, -40, .62), gecis=kemir(8, 29, 59, 21, 150, -44, .68), hasat=ust(yerden(disli(firtina(0, 40, 97, .4, 3, 104, 25), 0, 40, .4, 99, 40, 5)), talas(20, 98, 14, 74, 7, 4)), yet1=talas(-10, 66, 0, 52, 15, 8),
    yet2=ust(halka_(0, 21, 79, 26, 12), sivriler([(x, 13 + 9 * abs(math.sin(x * .7)), 4, x * .12) for x in range(-66, 67, 12)])))
def levha(x, y, R, T, a=0, oy=1., iz=24, n=3, **k): return dalga((x, y), a, R, T, 62, iz, 0, n, oy=oy, **k)   # tabut: düz, geniş cephe
IZ['tabut'] = lambda: dict(
    hafif1=levha(22, 28, 26, 8, oy=1.06), hafif2=ust(kut(4, 32, 44, 13, -80, 80, .8), levha(12, 36, 26, 7, 24)), hafif3=ust(kut(4, 30, 54, 20, 140, -46, .8), levha(24, 18, 25, 8, -34)), agir=ust(levha(20, 31, 42, 13, oy=.84, iz=46, n=5), levha(6, 31, 34, 5, oy=.8, iz=0)),
    agir2=arkadan(ust(levha(42, 32, 50, 14, oy=.76, iz=60, n=5), levha(20, 32, 36, 6, oy=.8, iz=0)), 2), kaldir=ust(kut(0, 42, 45, 16, -74, 122, .92), levha(14, 56, 24, 8, 84, iz=40)), hava1=levha(20, 26, 28, 8, -8, oy=1.04), hava2=ust(kut(2, 28, 43, 13, -84, 82, .8), levha(12, 34, 26, 7, 28)),
    hava3=ust(kut(2, 20, 47, 17, 130, -70, .84), levha(18, 8, 25, 8, -54)), cakma=[ust([a], [b])[0] for a, b in zip(saplama(((8, -4, 10), (-4, 10, 4), (20, 10, 4)), 60), dalga((6, 14), -90, 18, 8, 66, 0, 0, evre=((0, 1), (1, .85))))],
    kosuv=levha(18, 28, 29, 10, oy=1.02, iz=34), infaz=arkadan(ust(levha(28, 32, 46, 15, oy=.72, iz=70, n=7), kut(10, 32, 67, 18, 146, -36, .6)), 4), gecis=levha(22, 29, 31, 10, oy=1., iz=36),
    hasat=ust(yerden(levha(26, 40, 78, 18, oy=.62, iz=0)), yerden(dalga((-24, 40), 180, 76, 18, 62, 0, 0, oy=.62)), sivriler([(x, 12 + 20 * (1 - abs(x) / 120), 5, x * .08) for x in range(-98, 107, 17)])),
    yet1=cek_(0, 168, 30, 27))
def cek_(x0, x1, y, h):   # Kapak: uzaktan tabuta akan ruh huzmesi; çizgiler uçtan içe çekilir
    ks = []
    for f, kal in enumerate((1, .94, .72, .46, .24)):
        A = Alan(400, 230, 140, 75)
        for i in range(11):
            v = (i - 5) / 5; q = [(x0 + 14 + (x1 - x0 - 16) * t, y + v * h * (.16 + .84 * t ** .8)) for t in np.linspace(max(0, .1 * (i % 3)), 1 - .11 * f * (1 + i % 2 * .5), 7)]
            for w, m in ((2.4, KOYU), (1.5, RUH), (.7, ACIK)):
                if i % 2 and w > 2: continue
                for j in range(6): A.cizgi(q[j], q[j + 1], w * kal * (.5 + j * .1), w * kal * (.6 + j * .1), m)
        for i in range(4):
            u = (1 - (f * .17 + i * .25)) % 1; X = x0 + 20 + (x1 - x0 - 26) * u; H = h * (.16 + .84 * u ** .8); d = np.abs(A.X - X - 7 * (1 - ((A.Y - y) / max(H, 1)) ** 2)); ic = (d < 1.5 * kal + .3) & (np.abs(A.Y - y) < H); A.boya(ic, ACIK if i % 2 else RUH)
        ks.append(A)
    return ks
IZ['fener'] = lambda: dict(
    kaldir=hilal(0, 38, 39, 13, -70, 118, .95), hava3=hilal(2, 20, 41, 14, 132, -72, .82), cakma=saplama(((4, -4, 8), (-6, 8, 3), (14, 8, 3)), 56), kosuv=hilal(4, 23, 45, 13, -160, 60, .5), infaz=hilal(10, 30, 65, 20, 152, -40, .66), gecis=hilal(6, 27, 45, 14, 146, -40, .66),
    hasat=ust(halka_(0, 41, 105, 44, 11), isinlar([(x, 0, 40 + 40 * (1 - abs(x) / 110), 3.4, 90 + x * .16) for x in (-84, -56, -28, 0, 28, 56, 84)])), yet2=ust(halka_(0, 40, 97, 41, 10), cark(0, 40, 40, 6, 3, donus=(0, 12, 24, 34, 40), git=(0, 0, 0, 0, 0))))
# --- kareler ve atlaslar
def dagit(a, o, sey=5):   # gölgeye karışma: öbek öbek silinir (gözler kalır), silinenler kül olup yukarı uçar
    h, w = a.shape[:2]; rg = np.random.RandomState(sey); n = rg.rand((h + 1) // 2, (w + 1) // 2).repeat(2, 0).repeat(2, 1)[:h, :w]; d = a[..., 3] > 0; goz = np.zeros((h, w), bool)
    for t in (2, 3): goz |= (a[..., :3] == np.array(hx(MAL['ruh'][t]))).all(-1)
    sil = d & (n < o) & ~goz; b = a.copy(); b[sil] = 0
    for y, x in zip(*np.where(sil & (rg.rand(h, w) < .05))):
        Y, X = y - rg.randint(4, 22), x - rg.randint(0, 14)
        if Y > 1 and X > 1: b[Y:Y + rg.randint(1, 3), X:X + rg.randint(1, 3)] = (*hx(MAL['ruh' if rg.rand() < .4 else 'pelerin'][rg.randint(1, 3)]), 255)
    return b
POZ = silah_poz.POZ
def taban(ad, an, i): return -99 if an in ('hava1', 'hava2', 'hava3', 'zipla', 'duvar') or an == 'cakma' and i < 4 else -4
def kare(ad, an, i):
    p = POZ[ad][an][i]; W = SILAH[ad].tuval; a = ciz(p, ad).bitir(taban=p.get('taban', taban(ad, an, i))); return dagit(a, p['coz'], 5 + i) if p.get('coz', 0) > .02 else a, W[2], W[1] - W[3]
def izler(ad): on = 'iz_' if ad == 'tirpan' else f'iz_{ad}_'; return {f'{on}{an}_{i}': (k.a, k.kx, k.a.shape[0] - k.ky) for an, ks in IZ[ad]().items() for i, k in enumerate(ks)}
def atlas(ad): on = 'oyuncu' if ad == 'tirpan' else ad; return {f'{on}_{an}_{i}': kare(ad, an, i) for an, ps in POZ[ad].items() for i in range(len(ps))} | izler(ad)
# --- simgeler: 22×22, dış çizgili, zemini saydam; pivot sol üst
def _orak(T): T.cokgen([(-2, 9.8), (3, 10), (7.4, 7.6), (9.8, 3.4), (10, -2), (8.2, 2.6), (5.4, 5), (2, 5.8), (-1, 5.8)], 'celik', 2, 2); T.cokgen([(9.8, 3.4), (10, -2), (8.2, 2.6), (5.4, 5), (2, 5.8), (-1, 5.8), (-1, 6.8), (3, 7), (6.6, 5.6)], 'celik', 1, 2.1, False)
def _bicak(T, a, b, z):   # kabzadan uca bıçak
    dx, dy = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dy); u = (dx / L, dy / L); n = (-u[1], u[0]); S = lambda x, y=0: (a[0] + u[0] * x + n[0] * y, a[1] + u[1] * x + n[1] * y); T.kapsul(S(0), S(L * .3), 1.3, 1.3, 'deri', z); T.kapsul(S(-.6), S(.6), 1.6, 1.4, 'altin', z + 1)
    T.cokgen([S(L * .32, 1.9), S(L * .8, 1.9), S(L), S(L * .8, -1.9), S(L * .32, -1.9)], 'celik', 3, z + 1); T.cokgen([S(L * .32, -1.9), S(L * .8, -1.9), S(L), S(L * .32, 0)], 'celik', 1, z + 1.1, False); T.kapsul(S(L * .32, 2.6), S(L * .32, -2.6), 1.1, 1.1, 'altin', z + 3)
def _halka(T, n, z=0):   # iri zincir halkaları
    for i, (x, y) in enumerate(n):
        if i % 2: T.elips((x, y), 1.4, 1.4, 'tas', z, 0, -.1)
        else: T.elips((x, y), 2.3, 2.3, 'celik', z + 1); T.nokta(math.floor(x), math.floor(y), 'gece', 2, z + 9)
def _ok(T, a, b, z=0, w=.9, bas=3.2, m='ruh', bm='ruh'):   # ok: gövde, uç, yelek
    dx, dy = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dy); u = (dx / L, dy / L); n = (-u[1], u[0]); S = lambda x, y=0: (a[0] + u[0] * x + n[0] * y, a[1] + u[1] * x + n[1] * y); T.kapsul(a, S(L - bas), w, w, m, z, kay=.2)
    T.cokgen([S(L), S(L - bas * 1.25, bas * .78), S(L - bas * .8), S(L - bas * 1.25, -bas * .78)], bm, 3, z + 2)
    for y in (1, -1): T.kapsul(S(2.4), S(0, y * 2.2), .8, .6, m, z, kay=-.1)
class Ufak(Tv):   # simge tuvali: her şey bir piksel içeride kalır, dış çizgi sığar
    o = .92
    def _a(s, p): return (p[0] * s.o, p[1] * s.o)
    def nokta(s, x, y, m, t=3, z=99, w=1, h=1): super().nokta(round(x * s.o), round(y * s.o), m, t, z, w, h)
def _on_yumruk(T, x, y, o=1., z=0, m='kemik', cat=True):   # önden sıkılı yumruk: dört parmak, başparmak, bilezik
    S = lambda a, b: (x + a * o, y + b * o); f = m != 'kemik'; T.kapsul(S(-3.4, -7.6), S(3.8, -7.6), 2.1 * o, 2.1 * o, m if f else 'altin', z + 1); T.kapsul(S(-4, -2.6), S(4.6, -2.6), 4 * o, 3.8 * o, m, z)
    for i, h in enumerate((5.4, 7.2, 7, 5.4)): T.kapsul(S(-6.4 + 4.3 * i, h), S(-6.2 + 4.2 * i, .6), 2.25 * o, 2.2 * o, m, z + 3)
    for i in (-4.2, 0, 4.2): T.kapsul(S(i, 6), S(i, .8), .5, .5, m, z + 4.4, kay=-2)   # parmak araları
    T.kapsul(S(-6, -2.2), S(3.4, -2.8), 2.2 * o, 2. * o, m, z + 10)
    if cat and not f:
        for a, b in (((-2.2, 7.4), (-1.8, 4.6)), ((-1.8, 4.6), (-3, 2.8)), ((2.4, 6.6), (2, 3.4))): T.kapsul(S(*a), S(*b), .8 * o, .8 * o, 'ruh', z + 12, kay=.3)
def simgeler():
    r = {}
    def yap(ad, f): T = Ufak(22, 22, 11, 11); T.o = dict(silah_2=.83, silah_3=.86, yet_3_0=.86, yet_4_0=.86, yet_4_1=.86, yet_5_0=.82).get(ad, .92); f(T); r[ad] = (T.bitir(taban=-99), 0, 0)
    def tirpan(T): T.kapsul((-6.4, -9.4), (-.4, 7.4), 1.25, 1.25, 'ahsap', 0); T.kapsul((-6.6, -9.6), (-6, -7.8), 1.7, 1.5, 'altin', 1); _orak(T); T.kapsul((-1.2, 5.6), (-.2, 8.6), 1.9, 1.9, 'altin', 4)
    def hancer(T): _bicak(T, (8.4, -8.6), (-9.4, 9.4), 0); _bicak(T, (-8.4, -8.6), (9.4, 9.4), 8)
    def tokmak(T):
        S = yer((-8.6, -9), 48); T.kapsul(S(0), S(13), 1.5, 1.5, 'ahsap', 0); T.kapsul(S(-.6), S(1), 1.9, 1.7, 'altin', 1); pah(T, [S(*q) for q in ((11, -7), (13, -8.6), (19, -8.6), (21, -7), (21, 7), (19, 8.6), (13, 8.6), (11, 7))], 'tas', 3, .7, 2)
        for y in (-5, 5): T.kapsul(S(11.4, y), S(20.6, y), 1.1, 1.1, 'altin', 5)
        for a, b in (((13, -2.4), (16, -.4)), ((16, -.4), (15.4, 1)), ((15.4, 1), (19, 2.6))): T.kapsul(S(*a), S(*b), 1., .8, 'ruh', 6, kay=.4)
    def mizrak(T):
        T.kapsul((-9.6, -9.6), (3, 3), 1.2, 1.2, 'ahsap', 0); T.kapsul((-10, -10), (-8.4, -8.4), 1.6, 1.4, 'altin', 1); S = yer((0, 0), 45); T.cokgen([S(4.4, 1.4), S(7.6, 3.1), S(14.2, 0), S(7.6, -3.1), S(4.4, -1.4)], 'celik', 3, 3); T.cokgen([S(4.4, 0), S(14.2, 0), S(7.6, 3.1), S(4.4, 1.4)], 'celik', 1, 3.1, False)
        for a, b, w in (((2.4, 1.6), (5.6, -1.8), 1.7), ((5.6, -1.8), (5, -5.4), 1.3), ((5, -5.4), (7.6, -8), .8)): T.kapsul(a, b, w, w * .8, 'ruh', 2, kay=.1)
        T.kapsul((2.2, 2.2), (3.8, 3.8), 2, 1.8, 'altin', 5)
    def zincir(T):
        _halka(T, [(-7.4, -7.6), (-4.4, -9), (-1.2, -8.6), (1.8, -7.6), (4.6, -6), (6.6, -3.4), (7.4, -.4)]); T.kapsul((-8, -7), (-5.4, .6), 1.4, 1.4, 'ahsap', 4); T.cokgen([(-7.2, 1), (-6.4, 5.4), (-3, 8.8), (1.8, 9.8), (-1.2, 7.4), (-3, 4.4), (-3.4, .4)], 'celik', 2, 5); T.cokgen([(1.8, 9.8), (-1.2, 7.4), (-3, 4.4), (-3.4, .4), (-5, .6), (-4.4, 5)], 'celik', 1, 5.1, False); T.kapsul((-6.6, .2), (-4, -.6), 1.4, 1.4, 'altin', 8)
        T.cokgen([(6, 1), (9.4, 1), (10.2, 4.6), (8.4, 8.4), (4, 10), (6.4, 6.8), (6.8, 4)], 'celik', 3, 5); T.cokgen([(6, 1), (7.6, 1), (8.4, 4.4), (7, 7.6), (4, 10), (6.4, 6.8), (6.8, 4)], 'celik', 1, 5.1, False); T.kapsul((6.4, .8), (9, .6), 1.3, 1.3, 'altin', 8)
    def yay(T):
        k = [(-6, 9.6), (-1, 9.2), (4.4, 6.8), (6.8, 4.4), (9.2, -1), (9.6, -6)]
        for i in range(5): T.kapsul(k[i], k[i + 1], (1., 1.8, 2.2, 2.2, 1.8)[i], (1.8, 2.2, 2.2, 1.8, 1.)[i], 'kemik', 1)
        for q in (k[0], k[5]): T.elips(q, 1.4, 1.4, 'altin', 4)
        for q in (k[0], k[5]): T.kapsul(q, (-3.6, -3.6), .7, .7, 'ruh', 0, kay=.1)
        T.kapsul((4.6, 6.8), (6.8, 4.6), 2.5, 2.5, 'altin', 3); _ok(T, (-8.6, -8.6), (9.8, 9.8), 6, .9, 3.4)
    def yumruk(T): _on_yumruk(T, 0, .8, 1.06)
    def _can(T, x=0, y=0, o=1., z=0):   # önden çan
        q = lambda a, b: (x + a * o, y + b * o); T.kapsul(q(0, 7), q(0, 9.4), 1.9 * o, 1.7 * o, 'altin', z); T.cokgen([q(*w) for w in ((-3, 7.4), (3, 7.4), (5, 4.4), (5.6, -1), (8.8, -5.4), (8.8, -7), (-8.8, -7), (-8.8, -5.4), (-5.6, -1), (-5, 4.4))], 'altin', 2, z + 1); T.cokgen([q(*w) for w in ((1.4, 7.4), (3, 7.4), (5, 4.4), (5.6, -1), (8.8, -5.4), (8.8, -7), (3, -7), (2.6, 0))], 'altin', 1, z + 1.1, False); T.cokgen([q(*w) for w in ((-3.4, 6), (-1.8, 6), (-2.6, -1), (-4.6, -1))], 'altin', 3, z + 1.2, False)
        for a, b in ((5.2, 3.2), (6.8, -3.4)): T.kapsul(q(-a, b), q(a, b), .8 * o, .8 * o, 'pas', z + 3)
        T.kapsul(q(-6.6, -7.6), q(6.6, -7.6), 1 * o, 1 * o, 'gece', z + 2); T.elips(q(0, -8.6), 1.9 * o, 1.9 * o, 'ruh', z + 5)
    def can(T): _can(T, 0, .6, 1.)
    def _tabut(T, x=0, y=0, o=1., m='ahsap', ha=True):
        pah(T, [(x + a * o, y + b * o) for a, b in ((-4.4, 10), (4.4, 10), (7.4, 4.6), (4.8, -10), (-4.8, -10), (-7.4, 4.6))], m, 1, .74, 2)
        if ha: T.kapsul((x, y + 6.6 * o), (x, y - 4 * o), 1.2 * o, 1.1 * o, 'altin', 5); T.kapsul((x - 3.2 * o, y + 3 * o), (x + 3.2 * o, y + 3 * o), 1.1 * o, 1.1 * o, 'altin', 5); [T.kapsul((x - 4 * o, y + b * o), (x + 4 * o, y + b * o), .8, .8, 'celik', 4) for b in (8, -7.6)]
    def tabut(T): _tabut(T)
    def _fener(T, x=0, y=0, k=1.):
        T.kapsul((x, y + 6.6), (x, y + 9.4), 1, 1, 'celik', 0); T.cokgen([(x - 2, y + 7), (x + 2, y + 7), (x + 6.4, y + 3.4), (x - 6.4, y + 3.4)], 'altin', 2, 2); T.elips((x, y - 1.4), 5.4, 5.6, 'gece', 0); T.elips((x, y - 1.4), 3 * k, 3.6 * k, 'ruh', 3, kay=.12)
        for a in (-5.4, 5.4): T.kapsul((x + a, y + 3), (x + a, y - 6.4), .8, .8, 'altin', 8)
        T.kapsul((x - 6, y - 7), (x + 6, y - 7), 1.3, 1.3, 'altin', 9)
    def fener(T): _fener(T)
    def testere(T):
        S = yer((-8.4, -8.4), 45); T.kapsul(S(-1.6), S(4), 1.3, 1.3, 'deri', 0); pah(T, [S(*q) for q in ((2, -3.6), (8, -3.6), (9.4, -2), (9.4, 2), (8, 3.6), (2, 3.6))], 'kemik', 4, .66, 2); T.elips(S(5.6), 1.7, 1.7, 'ruh', 7)
        T.cokgen([S(9, -2.6), S(23, -2.4), S(25.6, 0), S(23, 2.4), S(9, 2.6)], 'celik', 2, 3); T.cokgen([S(9, 0), S(25.6, 0), S(23, 2.4), S(9, 2.6)], 'celik', 1, 3.1, False)
        for i in range(4):
            for y in (1, -1): T.cokgen([S(10.4 + i * 3.6, y * 2), S(13.2 + i * 3.6, y * 2), S(12.8 + i * 3.6, y * 5)], 'kemik', 3, 2, i > 0)
        T.kapsul(S(9.2, -2.8), S(9.2, 2.8), 1.1, 1.1, 'altin', 8)
    for i, f in enumerate((tirpan, hancer, tokmak, mizrak, zincir, yay, yumruk, can, tabut, fener, testere)): yap(f'silah_{i}', f)
    def hilal_(T):   # ileri uçan ruh hilali
        d = [(-2, 9.6), (5, 7.6), (9, 2.6), (9, -2.6), (5, -7.6), (-2, -9.6)]; c = [(2.4, -5.4), (4, 0), (2.4, 5.4)]; T.cokgen(d + c, 'ruh', 2, 1); T.cokgen([(4.6, 7.6), (9, 2.6), (9, -2.6), (4.6, -7.6), (7, -2.4), (7, 2.4)], 'kemik', 3, 1.1, False)
        for y, x in ((4.4, -4), (0, -8.6), (-4.4, -4)): T.kapsul((x, y), (.6, y), .6, 1.1, 'ruh', 0, kay=-.2)
    def cark_(T):   # üç ağızlı çark
        for i in range(3):
            S = yer((0, 0), 90 - 120 * i, 1); T.cokgen([S(2, -1.6), S(6.2, -2.8), S(9.2, .8), S(8.6, 5.6), S(6.8, 2.4), S(4.2, 1.5), S(2, 1.8)], 'ruh', 2, 1); T.cokgen([S(6.2, -2.8), S(9.2, .8), S(8.6, 5.6), S(7.6, 1.4), S(5.2, -1)], 'kemik', 3, 1.2, False)
        T.elips((0, 0), 3, 3, 'altin', 4); T.elips((0, 0), 1.3, 1.3, 'gece', 9)
    def bin_kesik(T):
        for a, b, w, m in (((-9.4, 5), (6, 9.4), 1.5, 'ruh'), ((-6, -9.4), (9.6, -4.6), 1.5, 'ruh'), ((-9.6, -4), (9.6, 6), 2., 'ruh'), ((-7, 9.4), (8.6, -9), 1.8, 'kemik')): m_ = lerp(a, b, .62); T.kapsul(a, m_, .3, w, m, 0, kay=.35); T.kapsul(m_, b, w, .3, m, 0, kay=.35)
    def golge(T):   # yarısı dağılan başlık
        T.elips((3, .4), 6.4, 6.8, 'cuppe', 0); T.kapsul((1, 4), (-4, 8.8), 4, 1.4, 'cuppe', 0); T.elips((5, -.6), 4, 4.8, 'gece', 8); T.nokta(3, -1, 'ruh', 3, 40, 2, 2); T.nokta(7, -1, 'ruh', 3, 40, 1, 2); T.kapsul((-1, -6.4), (6.6, -6.8), 2, 1.7, 'pelerin', 4)
        for y, x, w in ((3, -9.6, 1.1), (-.6, -7.4, .9), (-4, -9.8, 1.2), (-7.8, -7, .9)): T.kapsul((x, y), (-3, y), .4, w, 'ruh', -3, kay=-.1)
    def deprem(T):
        T.kapsul((0, 6), (3.4, 10), 1.3, 1.3, 'ahsap', 0); pah(T, [(-6.4, -.4), (-8, 1.2), (-8, 5.6), (-6.4, 7), (6.4, 7), (8, 5.6), (8, 1.2), (6.4, -.4)], 'tas', 2, .62, 2)
        for x in (-5, 5): T.kapsul((x, .2), (x, 6.4), 1., 1., 'altin', 4)
        for a, b in (((-2, 1.4), (.4, 3)), ((.4, 3), (-.2, 4.4)), ((-.2, 4.4), (2.6, 5.4))): T.kapsul(a, b, .8, .8, 'ruh', 9, kay=.4)
        for x, h, e in ((-7.8, 4.4, -1), (-4.4, 2.4, -.6), (4.4, 2.4, .6), (7.8, 4.4, 1)): T.cokgen([(x - 2, -5.6), (x + e, -5.6 + h), (x + 2, -5.6)], 'tas', 3, 3)
        T.kapsul((-7.9, -7), (7.9, -7), 2.4, 2.4, 'tas', 0, kay=-.25)
        for a, b in (((0, -2.4), (-1.6, -4.6)), ((-1.6, -4.6), (1.4, -6.4)), ((1.4, -6.4), (0, -9.6)), ((1.4, -6.4), (6.4, -9)), ((-1.2, -5.2), (-6.4, -8.8))): T.kapsul(a, b, 1., .7, 'ruh', 9, kay=.4)
    def meteor(T):
        for a, b, w in (((-9.4, 9.6), (0, 0), 1.2), ((-3.4, 10), (3, 1), 1.6), ((-10, 3.4), (-1, -3), 1.6), ((-7, 7), (1, -1), 3.2)): T.kapsul(a, b, .3, w, 'ruh', 0, kay=.05)
        pah(T, [(-1.6, -8.6), (3, -9.8), (7.6, -8), (9.6, -3.4), (8, 1), (3.6, 2.6), (-1, 1), (-3, -4)], 'tas', 6, .62, 2)
        for a, b in (((.4, -6), (3.4, -3.6)), ((3.4, -3.6), (2.6, -1.4)), ((3.4, -3.6), (6.6, -4.6))): T.kapsul(a, b, .9, .7, 'ruh', 12, kay=.4)
    def yildirim(T):
        n = [(-9.4, 8.6), (-1.6, 8), (-7.4, 2.8), (1.4, 1.6)]
        for i in range(3): T.kapsul(n[i], n[i + 1], (2, 1.8, 1.6)[i], (1.8, 1.6, 1.2)[i], 'ruh', 0, kay=-.1); T.kapsul(n[i], n[i + 1], .8, .7, 'kemik', 3, kay=.5)
        for a, b in (((-8, -1), (-3.6, -4.4)), ((2.6, 8), (6.8, 4))): T.kapsul(a, b, 1., .3, 'ruh', 0)
        S = yer((0, 0), -45); T.kapsul(S(-3), S(4), 1.2, 1.2, 'ahsap', 3); T.cokgen([S(4.4, 1.6), S(7.6, 3.4), S(14.2, 0), S(7.6, -3.4), S(4.4, -1.6)], 'celik', 3, 5); T.cokgen([S(4.4, 0), S(14.2, 0), S(7.6, 3.4), S(4.4, 1.6)], 'celik', 1, 5.1, False); T.kapsul(S(3.4), S(5), 2, 1.8, 'altin', 8)
    def kazik(T):
        T.elips((0, -8), 9.6, 2.4, 'ruh', -2, 0, -.2)
        for x, h, e, z in ((-6.2, 11, -1.6, 0), (6.2, 11, 1.6, 0), (0, 17.6, 0, 6)): b = (x + e, -8 + h); T.cokgen([(x - 2.3, -8), (x - 1.8 + e * .4, -8 + h * .6), b, (x + 1.8 + e * .4, -8 + h * .6), (x + 2.3, -8)], 'kemik', 2, z); T.cokgen([(x, -8), b, (x + 1.8 + e * .4, -8 + h * .6), (x + 2.3, -8)], 'kemik', 1, z + .1, False); T.kapsul((x - 1.6 + e * .24, -8 + h * .36), (x + 1.6 + e * .24, -8 + h * .36), 1., 1., 'altin', z + 2)
    def girdap(T):   # içe sarılan iki zincir kolu
        for c in (0, 180):
            n = [yon(c + 20 + 235 * (1 - k) ** .8, 1.6 + 7.2 * k) for k in (1, .88, .76, .64, .52, .4, .28, .16, .04)]
            for i in range(8): w = 1.9 - i * .12; T.kapsul(n[i], n[i + 1], w, w - .1, 'ruh' if i % 2 else 'celik', 10 - i, kay=.12)
            T.cokgen([top(n[0], yon(c + 20, 1.4)), top(n[0], yon(c - 62, 4.6)), top(n[0], yon(c + 200, 2.2))], 'celik', 3, 14)
        T.elips((0, 0), 2.3, 2.3, 'altin', 30); T.nokta(-1, 0, 'gece', 1, 60, 1, 1)
    def kanca_(T):
        _halka(T, [(-9, 9), (-6.8, 6.8), (-4.6, 4.6), (-2.4, 2.4)]); k = [(-.4, .4), (3.4, -.6), (7.2, -4), (6.4, -8), (1.6, -9.2), (-3, -6.8), (-5, -2.6)]
        for i in range(6): T.kapsul(k[i], k[i + 1], (1.7, 2.2, 2.5, 2.4, 2., 1.4)[i], (2.2, 2.5, 2.4, 2., 1.4, .3)[i], 'celik', 4)
        T.elips((-.6, .6), 2.2, 2.2, 'altin', 8)
    def yagmur(T):
        for x, y, z in ((-6.6, 1.6, 0), (6.4, 3, 0), (0, -1.6, 4)): _ok(T, (x + 1.2, y + 8.4), (x - .6, y - 8.4), z, 1., 4.2)
    def delici(T):
        T.elips((2, 0), 3.8, 9.4, 'altin', 0); T.elips((2.3, 0), 1.8, 6.6, 'gece', 6); T.kapsul((2.4, -6), (2.4, 6), .1, .1, 'gece', 0); _ok(T, (-9.6, 0), (10, 0), 14, 1.3, 4.4)
    def yuz(T):   # önde yumruk, ardında ruh kopyaları
        for x, y, z in ((-4.6, 5, -40), (-4.6, -4.4, -20)): _on_yumruk(T, x, y, .6, z, 'ruh')
        _on_yumruk(T, 3.4, .2, .82, 0)
    def firlat(T):   # eldivenden savrulan kurukafa
        _on_yumruk(T, -4.8, -4.6, .68, 0, cat=False); T.elips((5.2, 5.4), 4.6, 4.3, 'kemik', 6, 0, .15); T.kapsul((3.6, 1.6), (6.4, 1.4), 1.7, 1.7, 'kemik', 6, kay=.1)
        for x in (3, 6): T.nokta(x, 4, 'gece', 1, 40, 2, 3)
        for x in (4, 6): T.nokta(x, 0, 'gece', 1, 40, 1, 2)
        for a, b in (((-9, 2.8), (-7.6, 6.6)), ((-7.6, 6.6), (-4.6, 9)), ((-4.6, 9), (-1.4, 9.4)), ((9.2, -.6), (8.4, -5)), ((5.4, -2.6), (4.2, -6.6))): T.kapsul(a, b, .7, 1.1, 'ruh', 0, kay=.1)
    def _yay(T, x, y, r, a, b, w=1., m='ruh', n=6, z=0): [T.kapsul(top((x, y), yon(a + (b - a) * i / n, r)), top((x, y), yon(a + (b - a) * (i + 1) / n, r)), w, w, m, z, kay=.1) for i in range(n)]
    def cinlama(T):   # çan ve iki yana açılan halkalar
        _can(T, 0, .4, .62, 6)
        for r in (6.8, 9.8): _yay(T, 0, 0, r, -42, 42, 1.); _yay(T, 0, 0, r, 138, 222, 1.)
    def agit(T):   # üst üste vuruş çizgileri: ağıt
        _can(T, 0, 3.4, .56, 6)
        for i, h in enumerate((3.4, 5.4, 7.4, 5.4, 3.4)): x = -7.6 + 3.8 * i; T.kapsul((x, -9.4), (x, -9.4 + h), 1., 1., 'ruh' if i != 2 else 'kemik', 0, kay=.2)
    def kapak(T):   # açık tabut, içe akan ruh
        _tabut(T, -3.6, 0, .92, ha=False); T.cokgen([(-3.6 + a * .62, b * .74) for a, b in ((-4.4, 10), (4.4, 10), (7.4, 4.6), (4.8, -10), (-4.8, -10), (-7.4, 4.6))], 'gece', 1, 4)
        for y, x in ((5, 9.4), (0, 10), (-5, 9.4)): T.kapsul((x, y * 1.4), (-2.6, y * .4), 1.3, .5, 'ruh', 8, kay=.1)
        for y in (2, -2): T.cokgen([(1.6, y), (4.8, y + 1.8), (4.8, y - 1.8)], 'kemik', 3, 12)
    def gomu_(T):   # toprağa dikilmiş tabut
        _tabut(T, 0, 1.6, .86); T.kapsul((-8.6, -8), (8.6, -8), 2, 2, 'tas', 9, kay=-.1)
        for x, y in ((-5, -6.4), (3.6, -6.2), (7.6, -6.8)): T.elips((x, y), 1.8, 1.4, 'tas', 11)
    def yer_degis(T):   # iki siluet, karşılıklı oklar
        for x, m, g in ((-5.4, 'cuppe', 1), (5.4, 'ruh', 0)): T.elips((x, 3.4), 3.4, 3.6, m, 2); T.kapsul((x, 1), (x, -3.4), 2.6, 3.6, m, 1); g and T.elips((x + .8, 3), 2, 2.4, 'gece', 9)
        for y, s_ in ((9, 1), (-9, -1)): T.kapsul((-6.4 * s_, y), (4 * s_, y), .9, .9, 'kemik', 5); T.cokgen([(3.4 * s_, y + 2.4), (7.6 * s_, y), (3.4 * s_, y - 2.4)], 'kemik', 3, 6)
    def parla(T):   # çakan fener
        for i in range(8): r = 9.8 if i % 2 == 0 else 7.6; T.kapsul((0, 0), yon(45 * i, r), 2.2, .4, 'ruh', 0, kay=.1)
        T.elips((0, 0), 5, 5, 'altin', 4); T.elips((0, 0), 3.6, 3.6, 'ruh', 9, kay=.5)
    def bicme(T):   # ileri süren dişli
        for i in range(8): S = yer((3, 0), 45 * i, 1); T.cokgen([S(4, -2), S(4, 2), S(8, 1.8)], 'kemik', 3, 1, i > 0)
        T.elips((3, 0), 5, 5, 'celik', 2); T.elips((3, 0), 2, 2, 'ruh', 8)
        for y, x in ((5.4, -7.4), (0, -9.8), (-5.4, -7.4)): T.kapsul((x, y), (-3.4, y), .4, 1., 'ruh', 0)
    def sogutma(T):   # yere dökülen ısı
        T.kapsul((0, 9.4), (0, 1), 2, 2.6, 'celik', 2); T.kapsul((0, 8.6), (0, 0), 1, 1.3, 'kor', 6, kay=.2)
        for x, h, m in ((-7.6, 5, 'kor'), (-4, 3, 'kor'), (4, 3, 'kor'), (7.6, 5, 'kor')): T.cokgen([(x - 2, -8), (x + (.8 if x > 0 else -.8), -8 + h), (x + 2, -8)], m, 2, 3)
        T.kapsul((-8.6, -8.4), (8.6, -8.4), 1.4, 1.4, 'kor', 1, kay=-.1); T.elips((0, -5), 2.6, 2.4, 'kor', 5, kay=.3)
    for i, f in enumerate(((hilal_, cark_), (bin_kesik, golge), (deprem, meteor), (yildirim, kazik), (girdap, kanca_), (yagmur, delici), (yuz, firlat), (cinlama, agit), (kapak, gomu_), (yer_degis, parla), (bicme, sogutma))):
        for j in (0, 1): yap(f'yet_{i}_{j}', f[j])
    return r
ATLAS = {f'silah_{a}': (lambda a=a: atlas(a)) for a in POZ if a != 'tirpan'} | {'tirpan2': lambda: atlas('tirpan'), 'simge': simgeler}
