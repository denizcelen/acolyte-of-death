# İkinci prototipin 18 yeni düşmanı (19 atlas). Her tür: kendi silüeti, kendi gözü, kendi malzemesi. Ortak parçalar iskelet.py'de.
from iskelet import *
from iskelet import _maske
TUR = {}   # önek -> (çizim, pozlar, tabanı kesilmeyen kareler)
# ============ MEZARLIK ============
# --- Mezar Tazısı: dört ayaklı iskelet köpek; dikenli omurga, kopuk tasma, sürüklenen zincir; göz = kafatası boyunca tek kor çizgisi
def TZ(k=(-8, 14), g=(4, 15), kam=1.6, bo=46, bas=-14, ger=6, a1=(6, 0), a2=(2, 0), r1=(-9, 0), r2=(-13, 0), ku=128, kk=-9, zn=-92, zk=-15, bu=7, dk=1, sn=0):
    return dict(k=k, g=g, kam=kam, bo=bo, bas=bas, ger=ger, a1=a1, a2=a2, r1=r1, r2=r2, ku=ku, kk=kk, zn=zn, zk=zk, bu=bu, dk=dk, sn=sn)
def tazi(p):
    T = Tuval(160, 100, 76, 24); k, g = p['k'], p['g']; u = yon(aci(k, g)); n = (-u[1], u[0]); K = 'kemik'
    om = lambda t: (k[0] + (g[0] - k[0]) * t + n[0] * p['kam'] * 4 * t * (1 - t), k[1] + (g[1] - k[1]) * t + n[1] * p['kam'] * 4 * t * (1 - t))
    def on_(a, z, kay):   # ön bacak: dirsek geriye
        o = top(g, (0, -1.5)); y = -1 if a[1] > o[1] + 3 else 1; d, bi = ik(o, (a[0] - .8, a[1] + 3.6 * y), 6.2, 6.8, -1); T.kapsul(o, d, 1.5, .9, K, z, kay=kay); T.kapsul(d, bi, .9, .8, K, z + .4, kay=kay); T.kapsul(bi, (a[0], a[1] + 1.2), .9, 1., K, z + .6, kay=kay); T.kapsul((a[0], a[1] + 1.), (a[0] + 2.4, a[1] + .8), 1.2, .7, K, z + .8, kay=kay)
    def ar_(a, z, kay):   # arka bacak: diz öne, topuk geriye
        o = top(k, (.4, -.6)); y = -1 if a[1] > o[1] + 3 else 1; d, bi = ik(o, (a[0] - 2.6, a[1] + 4.8 * y), 6.6, 6.6, 1); T.kapsul(o, d, 1.8, 1., K, z, kay=kay); T.kapsul(d, bi, 1., .8, K, z + .4, kay=kay); T.kapsul(bi, (a[0], a[1] + 1.2), .95, 1., K, z + .6, kay=kay); T.kapsul((a[0], a[1] + 1.), (a[0] + 2.4, a[1] + .8), 1.2, .7, K, z + .8, kay=kay)
    on_(p['a2'], -8, -.36); ar_(p['r2'], -8, -.36)
    ky = kiv_cizgi(top(k, (-1.5, .8)), p['ku'], 5, 2.5, p['kk'])   # kuyruk
    for i in range(5): T.kapsul(ky[i], ky[i + 1], 1.2 - i * .16, 1. - i * .15, K, -3 - i * .1)
    # göğüs kafesi: karanlık boşluk, aralıklı kaburgalar; bel boş
    T.cokgen([om(.36), om(1.), top(g, (1.4, -5)), top(g, (-2., -8.4)), top(om(.5), (0, -6.4))], 'gece', 0, 0)
    for i in range(4):
        a = om(1. - i * .21); w = (6.6, 7.6, 6.8, 4.6)[i]; b = top(a, (n[0] * -w * .55 - 1.3, n[1] * -w * .55)); cizgi(T, a, b, top(a, (n[0] * -w - .2, n[1] * -w)), top(a, (n[0] * -w + 1.6, n[1] * -w - .6)), m=K, t=(3, 2, 2, 1)[i], z=5 - i * .1)
    for i in range(6): T.kapsul(om(i / 6), om((i + 1) / 6), 1.2, 1.2, K, 5.5)
    for i in range(5): q = om(.06 + i * .22); h = (3.4, 4.6, 5.4, 6., 5.)[i] * p['dk']; T.cokgen([top(q, (-1.6, .4)), top(q, (1.2, .4)), top(q, (n[0] * h - 3., n[1] * h))], K, 2 + i % 2, 5.2)   # sırt dikenleri
    T.elips(k, 2.7, 2.3, K, 6, 30); T.nokta(*top(k, (.3, .6)), 'gece', 0, 20)
    ar_(p['r1'], 9, 0.); on_(p['a1'], 7, 0.)
    kumas(T, [om(.42), top(om(.3), (-.8, -2.6)), top(om(.24), (-1.2, -4.6))], [5, 4.6, 4], 'deri', 6.4, (1, 2, 1), ((.15, 3), (.55, 1.4), (.9, 4)))   # sırtta yırtık post
    # boyun, tasma, kopuk zincir
    b = top(g, yon(p['bo'], p['bu'])); T.kapsul(g, b, 1.9, 1.7, K, 6); q = lerp(g, b, .45); v = yon(p['bo'] + 90, 1)
    zz = kiv_cizgi(top(q, (-v[0] * 2, -v[1] * 2)), p['zn'], 6, 2.7, p['zk'], 5); zincir(T, [(x, max(.9, y)) for x, y in zz], 'demir', 12.5, 1.25, 2.6, .3)
    T.kapsul(top(q, (v[0] * 2.5, v[1] * 2.5)), top(q, (-v[0] * 2.5, -v[1] * 2.5)), 1.35, 1.35, 'demir', 11.5, kay=.15); T.nokta(q[0], q[1] + .5, 'altin', 3, 20)
    # kafa: uzun kafatası, dişli çene
    R = yerel(b, p['bas']); J = yerel(R(.4, -1.6), p['bas'] - p['ger'])
    T.cokgen([R(-.6, 1.2), R(1.2, 2.6), R(-5.6, 5.4)], 'deri', 2, 9.5); T.kapsul(J(0, -.5), J(7., -.8), 1.2, .75, K, 9.4, kay=-.15); T.elips(R(0, .3), 3.7, 3.2, K, 10, p['bas']); T.kapsul(R(1.6, 0), R(8.2, -1.), 2.3, 1.25, K, 10.4)
    T.cokgen([J(5.6, 0), J(7.4, 0), J(7.2, 2.8)], K, 3, 12); T.cokgen([R(6.8, -1.6), R(8.4, -1.4), R(7.9, -4.2)], K, 3, 12.4)
    if p['ger'] > 14:
        T.cokgen([R(.6, -1.2), R(7, -1.5), J(6.6, .2), J(.4, 0)], 'gece', 0, 9.3)
        for x in (3., 5.): T.nokta(*J(x, 1.1), K, 3, 22); T.nokta(*R(x + .6, -1.7), K, 3, 22)
    else: cizik(T, R(2.4, -1.9), R(6.6, -2.1), d=-2)
    T.nokta(*R(8.6, .3), 'gece', 0, 25); q = int(p['sn'])
    for x, t in ((-3.2, 1), (-.6, 2), (2., 3)): isik(T, R(x, 1.1 - x * .1), R(3.5, .7), m='kor' if q < 2 else 'gece', t=max(0, t - q), z=30 + t)
    return T
z0 = TZ(bo=34, bas=-10); H = {}
H['bekle'] = [z0 | dict(k=(-8, 14 - d * .3), g=(4, 15 - d), kam=1.6 + d * .8, bo=34 - 5 * d, bas=-10 - 3 * d, ger=4 + 7 * d, ku=128 + 9 * d, zn=-92 - 3 * d) for d in (0, .7, 1.4, .8)]
def dortnal(f):   # açılma (ön ileri, arka geri) <-> toplanma (dördü gövde altında, sırt yay)
    a = 2 * math.pi * f / 6; s, c = math.sin(a), math.cos(a); y = lambda t, x: (x + 10 * math.cos(t), max(0, 6.5 * math.sin(-t)))
    return TZ(k=(-8 - c * 1.5, 14.5 + 2.2 * s + abs(c)), g=(4.5 + c * 2, 15 - 2 * s + abs(c)), kam=1.6 - 3 * c, bo=30 + 8 * s, bas=-6 - 8 * s, ger=12 + 6 * c, a1=y(a - .35, 6.5), a2=y(a + .35, 5.5), r1=y(a + math.pi - .35, -8), r2=y(a + math.pi + .35, -9), ku=158 - 14 * s, kk=-4 + 6 * c, zn=-150 - 16 * c, zk=-6)
H['yuru'] = [dortnal(f + .25) for f in range(6)]
H['vyukari'] = [TZ(k=(-7, 12), g=(0, 22), kam=-1, bo=104, bas=58, ger=34, a1=(12, 21), a2=(10, 15), r1=(-4, 0), r2=(-11, 0), ku=200, zn=-20, zk=14)]
H['vorta'] = [TZ(k=(-11, 13), g=(-1, 14), kam=4.5, bo=62, bas=-66, ger=26, a1=(7, 0), a2=(10, 1), r1=(-7, 0), r2=(-3, 0), ku=100, zn=-30, zk=10)]
H['vasagi'] = [TZ(k=(-8, 12), g=(4, 6), kam=1, bo=-12, bas=-14, ger=20, a1=(14, 0), a2=(-3, 0), r1=(-6, 0), r2=(-14, 0), ku=70, zn=-170, zk=0)]
sr = TZ(k=(5, 14), g=(-7, 12), kam=2, bo=196, bas=150, ger=30, a1=(-2, 25), a2=(-9, 24), r1=(11, 25), r2=(5, 26), ku=-30, kk=20, zn=-120, zk=20, dk=.8)
H['havada'] = [TZ(k=(-1, 10), g=(-5, 21), kam=-1, bo=134, bas=84, ger=34, a1=(8, 26), a2=(8, 20), r1=(12, 8), r2=(9, 2), ku=-80, kk=14, zn=30, zk=16), sr]
H['sersem'] = [TZ(k=(-8, 12), g=(3, 11.5), kam=2.6, bo=2, bas=-46, ger=22, a1=(9, 0), a2=(-1, 0), r1=(-5, 0), r2=(-14, 0), ku=226, kk=6, zn=-96, zk=-20, sn=1), TZ(k=(-7, 11.5), g=(4, 10.5), kam=3, bo=-8, bas=-56, ger=28, a1=(9, 0), a2=(-1, 0), r1=(-5, 0), r2=(-14, 0), ku=232, kk=4, zn=-100, zk=-22, sn=1)]
yt = TZ(k=(7, 6.5), g=(-6, 6), kam=1, bo=188, bas=160, ger=26, a1=(0, 17), a2=(-9, 15), r1=(17, 13), r2=(7, 19), ku=-14, kk=8, zn=-140, zk=30, dk=.45, sn=1); H['yerde'] = [yt]
yn = TZ(k=(-9, 5), g=(4, 4.6), kam=1.4, bo=2, bas=-12, ger=16, a1=(14, 1), a2=(10, 0), r1=(1, 1), r2=(-3, 0), ku=184, kk=4, zn=-168, zk=0, dk=.8, sn=2)
H['olum'] = [ara(H['vyukari'][0], yt, .3) | dict(sn=1), ara(H['vyukari'][0], yt, .7) | dict(sn=1), yt | dict(sn=2), yt | dict(k=(7, 5.6), g=(-6, 5), bo=196, bas=176, ger=34, a1=(5, 11), a2=(-1, 13), r1=(20, 5), r2=(17, 11), sn=2)]
H['cokus'] = [H['sersem'][1], TZ(k=(-8, 10), g=(4, 6), kam=1.5, bo=-10, bas=-20, ger=24, a1=(13, 0), a2=(-3, 0), r1=(-5, 0), r2=(-14, 0), ku=220, zn=-160, zk=0, sn=1), ara(yn, H['sersem'][1], .25) | dict(sn=2), yn]
H['acik'] = [TZ(k=(-9, 11), g=(-4, 22), kam=-2, bo=128, bas=66, ger=40, a1=(9, 25), a2=(9, 18), r1=(-5, 0), r2=(-13, 0), ku=214, zn=10, zk=16), TZ(k=(-10, 11), g=(-1, 18), kam=-1, bo=104, bas=26, ger=28, a1=(10, 12), a2=(7, 6), r1=(-6, 0), r2=(-14, 0), ku=206, zn=-40, zk=4)]
ac = TZ(k=(-13, 13), g=(-3, 6.4), kam=2.4, bo=16, bas=2, ger=10, a1=(8, 0), a2=(5, 0), r1=(-8, 0), r2=(-12, 0), ku=96, kk=-12, zn=-160, zk=0); at = TZ(k=(1, 15), g=(14, 17.5), kam=-.6, bo=12, bas=-3, ger=36, a1=(28, 10), a2=(25, 7), r1=(-13, 7), r2=(-16, 11), ku=176, kk=2, zn=-164, zk=-2); al = TZ(k=(0, 18), g=(10, 12), kam=1, bo=20, bas=-24, ger=14, a1=(19, 0), a2=(15, 0), r1=(-3, 9), r2=(-7, 6), ku=140, zn=-130, zk=-10)
H['atilma'] = vur(z0, ac, at, al, dict(k=(-15, 12), g=(-5, 6.6), bas=8, ger=24, kam=3), .5, .55)
ic = TZ(k=(-10, 11.5), g=(-2, 16), kam=.5, bo=84, bas=44, ger=62, a1=(6, 0), a2=(3, 0), r1=(-7, 0), r2=(-13, 0), ku=190, zn=-70, zk=-8); iv = TZ(k=(4, 13), g=(16, 14.5), kam=0, bo=16, bas=-8, ger=3, bu=8.5, a1=(20, 0), a2=(15, 0), r1=(-6, 0), r2=(-10, 1), ku=168, kk=2, zn=-150, zk=-6)
H['isirma'] = vur(z0, ic, iv, iv | dict(g=(15, 13), bo=2, bas=-44, ger=6, ku=140), dict(k=(-11.5, 11), g=(-3.6, 16), ger=70, bas=52), .5, .55)
ic = TZ(k=(-10, 10.5), g=(-1, 13), kam=1, bo=40, bas=-30, ger=6, a1=(6, 0), a2=(3, 0), r1=(-6, 0), r2=(-12, 0), ku=150, zn=-90); iv = TZ(k=(-9, 9), g=(1, 18), kam=-1, bo=82, bas=50, ger=34, bu=8.5, a1=(6, 0), a2=(3, 0), r1=(-4, 0), r2=(-10, 0), ku=112, kk=-14, zn=-60, zk=-6)   # imza: oturup göğe ulur
H['ulu'] = vur(z0, ic, iv, iv | dict(bo=88, bas=56, ger=42), dict(k=(-10.5, 10), g=(-2, 12), bas=-40, ku=170), .5, .55); H['ulu'][2] = ara(ic, iv, .6) | dict(ger=16)
TUR['tazi'] = (tazi, H, ('havada',))
# --- Kazmacı: kambur mezarcı; sırtı başından yüksek, çuval başlık, tek yırtıktan kocaman soluk ışık, belinde kör fener. Ağır.
def kazmaci(p):
    T = Tuval(230, 150, 96, 26); k = p['k']; G = yerel(k, -p['eg']); om = G(3, 16); C = 'deri'
    f = p['fn']   # mezar tahtaları: sırtta çapraz iki haç
    for x, a, b in ((-13, 24, 17), (-6, 9, 19)): q = G(x, 18); u = yon(90 + a - p['eg'], 1); v = (-u[1], u[0]); c = top(q, (u[0] * (b - 5), u[1] * (b - 5))); T.kapsul(q, top(q, (u[0] * b, u[1] * b)), 1.3, 1.2, 'ahsap', -12); T.kapsul(top(c, (v[0] * 4, v[1] * 4)), top(c, (v[0] * -3.4, v[1] * -3.4)), 1.1, 1.1, 'ahsap', -11.8)
    on, ar = bacaklar(T, p, 7.6, 4.4, C, C, 'demir', 3.4, -1, 5.4, 3.1)
    o2 = G(-1, 17); S = sap(p['e1'], p['sil'], p['ag']); h2 = S(p['iki']) if p['iki'] else p['e2']
    d2, h2 = uzuv(T, o2, h2, 11, 11.5, (4.4, 3.4, 3.2), C, -6, 8 if p['iki'] else -5, -1, 'bez'); sargi(T, d2, h2, 3.4, 4); T.elips(h2, 3.1, 2.9, 'bez', 9.5 if p['iki'] else -3, kay=-.1)
    # gövde: kambur kütle, etek uçları yırtık
    T.kapsul(G(0, 0), G(1, 10), 8.6, 10.5, C, 0); kumas(T, etek(G, -5, 4, 13.5, p['eg'], 3, f * .12 - 4), [11, 12, 13, 13], C, 2, (0, 1, 2, 1), ((.12, 4), (.4, 2), (.68, 5), (.92, 2)))
    kumas(T, etek(G, 3, 3, 12, p['eg'], 3, f * .1), [13, 14, 14, 13], C, 6 if p['eg'] > -40 else 2, (1, 2, 1, 0), ((.1, 3), (.38, 5), (.66, 2), (.9, 4)))
    T.elips(G(-4.5, 17.5), 13.6, 12., C, 1, -p['eg'] - 14); g = T.grup - 1
    leke(T, [G(-14, 20), G(-7, 23), G(-5, 15), G(-13, 13)], 1, g); cizik(T, G(-14, 20), G(-7, 23), G(-5, 15), G(-13, 13), G(-14, 20), d=-2, g=g)   # yama
    for x, y in ((-10.5, 22.6), (-5.4, 19.6), (-9, 13.4), (-14, 16.6)): cizik(T, G(x - .8, y + .8), G(x + .8, y - .8), d=2, g=g)
    cizik(T, G(2, 28), G(1, 22), G(3, 15), G(2, 8), d=-1, g=g)
    T.kapsul(G(-9, 27), G(7, 8), 1.2, 1.2, 'bez', 13.4, 11); T.kapsul(G(-8, 1.5), G(8.5, .5), 1.6, 1.6, 'bez', 9.6)   # çapraz ip, kuşak
    q = G(5.4, -.5); a = -90 + f; c = top(q, yon(a, 5.5)); T.kapsul(q, c, .6, .6, 'demir', 11); R = yerel(top(c, yon(a, 1)), a + 90)   # kör fener
    plaka(T, [R(-2.8, 0), R(2.8, 0), R(3.4, -7), R(-3.4, -7)], 'demir', 12, 1.2, 1); T.cokgen([R(-1.6, -1.6), R(1.6, -1.6), R(2, -5.8), R(-2, -5.8)], 'gece', 1, 12.4); cizgi(T, R(0, -1.4), R(0, -6), m='demir', t=2, z=12.6); T.cokgen([R(-3.4, 0), R(3.4, 0), R(0, 2.6)], 'demir', 2, 12.5)
    # kazma
    T.kapsul(S(-16), S(32), 1.35, 1.35, 'ahsap', 11); [cizik(T, S(x, -1), S(x + 2, 1)) for x in (-12, 7, 16)]
    b = [(28.5, 17), (32.2, 9.5), (34.4, 2.6), (34.4, -2.6), (32.6, -8), (29.6, -12.6)]; c = [(30.6, -7.4), (30.6, -2), (30.6, 2), (29.4, 9)]
    plaka(T, [S(*x) for x in b + c], 'celik', 13, 1.5, 1, .1); T.kapsul(S(31.4, -2.4), S(31.4, 2.4), 2.1, 2.1, 'demir', 13.4)
    # ön kol
    o1 = G(6, 15.5); d1, h = uzuv(T, o1, p['e1'], 11, 11.5, (4.8, 3.6, 3.4), C, 14, 15, -1, 'bez'); sargi(T, d1, h, 3.6, 4); T.elips(h, 3.2, 3., 'bez', 17, kay=-.05)
    # baş: ağzı iple boğulmuş çuval
    b = G(10.5, 17.5); R = yerel(b, -p['eg'] * .5 - p['bas'])
    T.cokgen([R(-3, 5), R(-1, 9.6), R(1.6, 6.8), R(4, 9), R(4, 4)], 'bez', 1, 17); T.elips(R(0, 0), 7., 7.2, 'bez', 12, -p['eg'] * .5 - p['bas'], .06); g = T.grup - 1
    cizik(T, R(-4, 5), R(-1.6, 1), R(-3, -5), g=g); cizik(T, R(5.4, 4.4), R(6.4, 0), g=g); cizik(T, R(-6, -1), R(-2, -3), g=g)
    T.kapsul(R(-4.8, -6.4), R(3.8, -7), 1.2, 1.2, 'ahsap', 20); T.cokgen([R(-3.4, -7), R(3.4, -7.6), R(4.6, -10.6), R(1, -9.6), R(-1.4, -11.6), R(-3.8, -9)], 'bez', 1, 19.6)
    T.cokgen([R(-1.4, 2.4), R(1.2, 4.6), R(5.6, 3.4), R(6.8, .4), R(5, -3.2), R(1.4, -3.4), R(-.8, -1.6)], 'gece', 0, 24); c = R(3., .5); q = p['sn']
    if q < 2:
        T.elips(c, 2.5, 2.7, 'gece', 25); y = np.hypot((T.X - c[0]) / 2.4, (T.Y - c[1]) / 2.6); el(T, y < 1, 'kemik', 1 if not q else 0, 40); el(T, y < .8, 'kemik', 3 if not q else 1, 41); 
        if not q: el(T, np.hypot(T.X - c[0] - 1, T.Y - c[1] + 1) < .9, 'kemik', 2, 42)
    return T
I = lambda **q: D(**{a: v for a, v in q.items() if a in D()}) | dict(ag=1, iki=0, fn=0, sn=0) | {a: v for a, v in q.items() if a not in D()}
k0 = I(k=(0, 17), eg=16, e1=(21, 17), e2=(1, 8), on=(7, 0), ar=(-6, 0), sil=88); H = {}
H['bekle'] = [k0 | dict(k=(0, 17 - d * .5), eg=16 + d * 1.6, e1=(21, 17 - d * .3), e2=(1 + d, 8 - d), bas=d * 3, fn=d * 5 - 4) for d in (0, .8, 1.6, .8)]
H['yuru'] = [k0 | adim(f, hiz=6, kal=3, boy=15.8, sek=1.4) | dict(eg=20 + 2 * math.sin(f * 2.1), e1=(22 + 2.4 * math.cos(f * 1.05), 18 + math.sin(f * 1.05)), sil=84 + 8 * math.sin(f * 1.05 + .6), e2=(2 - 5 * math.cos(f * 1.05), 9), fn=16 * math.sin(f * 1.05 + 1)) for f in range(6)]
H |= tepki(k0, .9, vyukari=dict(k=(-3, 17), eg=-12, bas=-30, e1=(15, 34), e2=(-15, 24), sil=118, fn=26), vorta=dict(k=(-5, 14), eg=36, e1=(17, 17), e2=(12, 20), sil=64, iki=0, fn=-24, bas=6), vasagi=dict(k=(-1, 11), eg=40, e1=(21, 9), e2=(3, 3), sil=24, bas=24, fn=10),
           havada=[dict(k=(2, 20), eg=-52, e1=(-2, 40), e2=(-20, 22), sil=150, fn=60, bas=-24), dict(k=(6, 18), eg=-74, e1=(-12, 34), e2=(-22, 14), sil=170, fn=90, bas=-14)], sersem=[dict(k=(0, 13), eg=30, e1=(20, 11), e2=(4, 4), sil=78, bas=26, fn=8), dict(k=(1, 12.4), eg=35, e1=(20.5, 10), e2=(6, 3), sil=74, bas=34, fn=-6)],
           acik=[dict(k=(-5, 16), eg=-16, e1=(-4, 40), e2=(-20, 22), sil=152, bas=-18, fn=34, iki=0), dict(k=(-4, 14), eg=-4, e1=(-10, 30), e2=(-17, 12), sil=186, bas=6, fn=14)],
           yerde=dict(k=(10, 11), eg=-78, e1=(-16, 6), e2=(-22, 7), sil=184, bas=-30, on=(17, 19), ar=(20, 10), ay=(80, 60), fn=80), olum=[{}, {}, {}, dict(k=(10, 10), on=(24, 7), ar=(25, 2), ay=(20, 10), bas=-44, e1=(-18, 3), e2=(-23, 3), sil=181)],
           cokus=[{}, dict(k=(0, 9), eg=46, e1=(21, 5), e2=(5, 2), sil=40, bas=26), dict(k=(-2, 6), eg=60, e1=(24, 3), e2=(12, 2), sil=6, bas=22, fn=40), dict(k=(-2, 5), eg=68, e1=(25, 2.4), e2=(14, 2), sil=2, bas=16, fn=60)])
ih = k0 | dict(k=(-6, 20), eg=-16, e1=(1, 53), sil=142, iki=-13, on=(8, 1), ar=(-9, 0), ay=(16, 0), bas=4, fn=-30); iv = k0 | dict(k=(12, 12), eg=42, e1=(29, 14.5), sil=-7, iki=-13, on=(20, 0), ar=(-9, 0), ay=(0, -24), bas=-16, fn=40)
H['indir'] = vur(k0, ih, iv, iv | dict(k=(12, 11), e1=(29, 12.5), sil=-10, fn=-20, bas=-6), dict(k=(-7, 19.4), e1=(-1, 53), sil=150, fn=-22))
sh = k0 | dict(k=(-7, 15), eg=2, e1=(-8, 21), sil=196, iki=-13, on=(6, 0), ar=(-11, 0), bas=6, fn=-34); sv = k0 | dict(k=(9, 14), eg=28, e1=(33, 22), sil=2, iki=-13, on=(16, 0), ar=(-9, 0), ay=(0, -20), bas=-10, fn=44)
H['savur'] = vur(k0, sh, sv, sv | dict(k=(8, 15), eg=16, e1=(28, 34), sil=44, bas=0, fn=-16), dict(k=(-8, 14.4), e1=(-10, 22), sil=203, fn=-26))
ih = k0 | dict(k=(-4, 18), eg=-6, e1=(6, 44), sil=128, iki=-13, on=(8, 0), ar=(-9, 0), bas=6, fn=-20); iv = k0 | dict(k=(7, 10.6), eg=50, e1=(23, 15), sil=-52, iki=-13, on=(15, 0), ar=(-9, 0), ay=(0, -20), bas=-6, fn=30)   # imza: önüne çukur açar
H['kaz'] = vur(k0, ih, iv, iv | dict(e1=(14, 19), sil=-10, eg=30, k=(3, 13)), dict(e1=(5, 45), sil=136))
TUR['kazmaci'] = (kazmaci, H, ('havada',))
# --- Ağıtçı: ayaksız süzülen yas tutucu; yüksek taraklı duvak, karanlık yüzden inen iki ince ışık gözyaşı. Kök gövdenin altı.
def AG(k=(0, 12), eg=6, bas=6, e1=(10, 19), e2=(8, 17), ta=-98, tk=-4, tf=0., td=9, ac=0, top_=0, ty=(0, 0), yer=0, sn=0): return dict(k=k, eg=eg, bas=bas, e1=e1, e2=e2, ta=ta, tk=tk, tf=tf, td=td, ac=ac, top=top_, ty=ty, yer=yer, sn=sn)
def agitci(p):
    T = Tuval(190, 150, 95, 56); k = p['k']; G = yerel(k, -p['eg']); V = 'tul'; Y = 1.4 if p['yer'] else None
    # koyu etek ve sırttan akan duvak: ayrı ayrı yırtık şeritler
    seritler(T, G(-5.5, 1), G(4.5, 1), (37, 31, 38, 29, 33, 24, 20, 13), p['ta'], 'siyah', -2, 5.6, 5, p['tk'], p['td'], p['tf'], ((0, 1, 0), (1, 2, 1), (0, 1, 1)), Y)
    seritler(T, G(-8, 21), G(-2, 15), (40, 33, 42, 35, 27), p['ta'] - 12 - p['ac'] * 16, V, -5, 6.2, 5, p['tk'] * .5, p['td'], p['tf'] - .8, ((0, 1, 1), (1, 2, 1), (0, 1, 2)), Y)
    o1, o2 = G(2.5, 14), G(-2.5, 14.5)
    if p['ac']:   # açılan duvak: kollar arasında gerilen perde
        for o, e, z, t in ((o2, p['e2'], -6, (0, 1, 1, 0, 1, 0)), (o1, p['e1'], 4, (1, 2, 1, 2, 1, 2))):
            for i in range(6):
                u, v = i / 6, (i + 1) / 6; f = lambda x: top(lerp(o, e, x), (0, 1 - 3 * math.sin(x * math.pi))); q = lambda x, y: (lerp(o, e, x)[0] * .9, k[1] - 6 + 9 * x + y + 5 * math.sin(x * 5 + p['tf'])); T.cokgen([f(u), f(v), q(v, 0), q((u + v) / 2, -5 - 3 * (i % 2)), q(u, 0)], V, t[i], z, False)
            T.grup += 1
    dr, h2 = uzuv(T, o2, p['e2'], 9, 9, (2.6, 2.4, 2.8), 'siyah', -3, 1.5); T.kapsul(h2, top(h2, yon(aci(dr, h2), 3.4)), 1.3, .7, 'kemik', 3)
    T.kapsul(G(-.6, -3), G(.6, 13), 5.2, 4.8, 'siyah', 1, kay=-.2)
    for y in (3.4, 6.4, 9.4): cizik(T, G(-2, y), G(5, y - 1), d=1, g=T.grup - 2)   # korse bağı
    b = G(2.4, 20.5); q = aci((0, 0), yon(-p['eg'] * .6 - p['bas'])); R = yerel(b, q)
    # yüksek tarak; duvak ondan alna, omza ve sırta dökülür
    T.cokgen([R(8.4, 1), R(7, 6), R(3.4, 9.6), R(-.4, 14), R(-3.4, 15.4), R(-6.4, 13.4), R(-9, 6), R(-11, -4), R(-12.6, -13), R(-8, -11), R(-5.6, -15), R(-1.6, -11.4), R(0, 0)], V, 1, 9); g = T.grup - 1
    leke(T, [R(-3.4, 15), R(-6.4, 12), R(-9, 2), R(-10.6, -11), R(-7.4, -11), R(-5.4, 2)], -1, g); leke(T, [R(-.4, 14), R(3.4, 9.6), R(7, 6), R(2, 5), R(-2, 9)], 1, g); leke(T, [R(-2.6, 13), R(-1.4, 6), R(-3.6, -4), R(-4.4, -13), R(-2, -11), R(-.6, 2)], 1, g)
    for i in range(4): cizik(T, R(-5.4 + i * 1.9, 8), R(-5 + i * 1.3, 13.6 - abs(i - 1)), d=-1, g=g)   # tarak dişleri
    T.elips(R(3.4, -1), 4.8, 6.4, 'gece', 14, q + 4); T.cokgen([R(-.8, -3), R(7.4, -4), R(5, -11), R(1.6, -12)], 'gece', 0, 17)
    cizgi(T, R(3, 9), R(6.8, 5.6), R(8.8, .8), R(8.2, -5), R(6, -12), m=V, t=3, z=27); cizgi(T, R(1.2, 6.4), R(-1.4, .6), R(-1.2, -6), R(1, -13), m=V, t=2, z=27)
    q = p['sn']   # gözyaşı çizgileri
    for x, u in ((2.2, 9.6), (5.6, 8.)):
        for y0, y1, t in ((.8, -u, 0), (.8, -u * .66, 1), (.8, -u * .36, 2), (1.2, -.6, 3)):
            if t - q >= 0: isik(T, R(x, y0), R(x - .5, y1), m='ruh', t=max(0, t - q), z=40 + t)
        if q > 1: T.nokta(*R(x, .5), 'ruh', 0, 45)
    # ön kol: ince kemik eller
    dr, h = uzuv(T, o1, p['e1'], 9, 9, (3., 2.6, 3.1), 'siyah', 12, 13); a = aci(dr, h); T.kapsul(top(h, yon(a, -1)), top(h, yon(a, .6)), 3.2, 2.9, V, 13.6, kay=-.1); T.kapsul(h, top(h, yon(a, 3)), 1.4, 1.1, 'kemik', 29)
    for j in (-24, 6, 34): T.kapsul(top(h, yon(a, 2.6)), top(h, yon(a + j, 6.)), .75, .45, 'kemik', 29.5)
    if p['top']: kure(T, p['ty'], p['top'], 'ruh', 50, 5 if p['top'] > 3 else 0)
    return T
a0 = AG(); H = {}
H['bekle'] = [a0 | dict(k=(0, 12 + d), tf=i * math.pi / 2, bas=6 + 4 * d, e1=(10, 19 + d * .6), e2=(8.4, 17.4 + d * .6)) for i, d in enumerate((0, 1, 1.4, .6))]
H['yuru'] = [a0 | dict(k=(2, 12 + math.sin(f * 1.05)), eg=20, bas=-8, ta=-134, tk=-6, tf=-f * 1.05, td=12, e1=(14, 18), e2=(11, 16)) for f in range(6)]
fl = dict(td=14)
H['vyukari'] = [a0 | dict(k=(-3, 14), eg=-26, bas=-34, e1=(9, 38), e2=(-15, 36), ta=-70, tk=-9, **fl)]
H['vorta'] = [a0 | dict(k=(-6, 12), eg=30, bas=4, e1=(13, 24), e2=(11, 20), ta=-58, tk=9, tf=1, **fl)]
H['vasagi'] = [a0 | dict(k=(0, 9), eg=48, bas=26, e1=(16, 8), e2=(3, 4), ta=-150, tk=-6, tf=2, **fl)]
H['havada'] = [a0 | dict(k=(-2, 14), eg=-56, bas=-26, e1=(-8, 38), e2=(-22, 26), ta=-22, tk=-9, tf=1, **fl), a0 | dict(k=(0, 15), eg=-84, bas=-16, e1=(-20, 28), e2=(-22, 8), ta=24, tk=-14, tf=3, **fl)]
H['sersem'] = [a0 | dict(k=(-2, 9), eg=26, bas=30, e1=(11, 6), e2=(1, 5), ta=-126, tk=-2, tf=t, td=10, yer=1, sn=1) | dict(eg=26 + 5 * t, bas=30 + 6 * t) for t in (0, 1)]
yt = a0 | dict(k=(2, 6), eg=-84, bas=-10, e1=(-14, 6), e2=(-12, 3), ta=-6, tk=0, tf=2, td=16, yer=1, sn=1); H['yerde'] = [yt]
H['olum'] = [ara(H['vyukari'][0], yt, .35) | dict(sn=1), ara(H['vyukari'][0], yt, .7) | dict(sn=1), yt | dict(sn=2), yt | dict(k=(2, 4.6), e1=(-15, 3), bas=-24, sn=3)]
H['cokus'] = [H['sersem'][1], a0 | dict(k=(-1, 6), eg=50, bas=28, e1=(16, 3), e2=(4, 2), ta=-140, tk=-3, tf=1, td=8, yer=1, sn=1), a0 | dict(k=(-2, 5), eg=74, bas=16, e1=(20, 2), e2=(8, 2), ta=-150, tk=-4, tf=2, td=8, yer=1, sn=2), a0 | dict(k=(-2, 4.4), eg=86, bas=8, e1=(22, 1.6), e2=(9, 1.6), ta=-158, tk=-3, tf=2.6, td=6, yer=1, sn=3)]
H['acik'] = [a0 | dict(k=(-4, 12), eg=-30, bas=-28, e1=(-6, 36), e2=(-19, 28), ta=-62, tk=-10, tf=1, td=14), a0 | dict(k=(-4, 10), eg=-20, bas=6, e1=(-9, 22), e2=(-17, 14), ta=-122, tk=-3, tf=2, td=10, yer=1)]
h = a0 | dict(k=(-4, 12), eg=-14, bas=2, e1=(-6, 38), e2=(-16, 33), ta=-80, tk=-9, top=4.6, ty=(-13, 42)); v = a0 | dict(k=(2, 11), eg=13, bas=-4, e1=(23, 27), e2=(19, 23), ta=-138, tk=3, tf=1.6, td=12, top=1.8, ty=(27, 28.5))
H['top'] = [a0 | dict(k=(-1, 12), eg=0, e1=(8, 28), e2=(1, 25), top=2.4, ty=(9, 35)), h, h | dict(k=(-5, 12.4), eg=-18, top=6.4, ty=(-14, 43), tf=.8), v, v | dict(top=0, k=(2, 11.4), e1=(22, 25), e2=(18, 20), tf=2.6), ara(v, a0, .55) | dict(top=0)]
o = a0 | dict(k=(0, 14), eg=-8, bas=-22, e1=(20, 38), e2=(-21, 38), ac=1, ta=-96, tk=-3, tf=1); H['koru'] = [a0 | dict(k=(-1, 10), eg=20, bas=22, e1=(7, 17), e2=(4, 15), ta=-110), o | dict(e1=(17, 30), e2=(-18, 30), bas=-12), o | dict(e1=(18, 32), e2=(-19, 32), bas=-16, tf=2), o | dict(e1=(21, 42), e2=(-22, 42), bas=-30, tf=3, top=3.4, ty=(1, 50)), o | dict(e1=(21, 40), e2=(-22, 40), bas=-26, tf=4, top=2, ty=(1, 51)), ara(o, a0, .6) | dict(ac=0, tf=5)]
TUR['agitci'] = (agitci, H, ('bekle', 'yuru', 'vyukari', 'vorta', 'vasagi', 'havada', 'top', 'koru', 'acik'))
# ============ OCAK ============
# --- Kor Kafa: çenesiz, alev yeleli uçan kafatası; bir çukuru taşar, öteki sönük. Ölürken çatlakları akkor olur (patlayacak).
def KK(c=(0, 3), q=-6, al=1., aa=118, f=0., gz=1., ca=0, sn=0, ay=0): return dict(c=c, q=q, al=al, aa=aa, f=f, gz=gz, ca=ca, sn=sn, ay=ay)
def korkafa(p):
    T = Tuval(150, 120, 80, 44); R = yerel(p['c'], p['q']); K = 'kemik'; al = p['al']
    if al > .05:
        for i in range(8):   # yele: enseden ve tepeden
            t = 62 + i * 21; w = p['aa'] + (i - 3.5) * 9 / max(.7, al); alev(T, R(6. * math.cos(math.radians(t)) - .6, 1.4 + 5.4 * math.sin(math.radians(t))), w, (9.5 + 3.4 * math.sin(p['f'] * 1.7 + i * 2.3) + (3 if i in (2, 4) else 0)) * al, 3.3 - .1 * i + .5 * min(al, 1), p['f'] + i * 1.3, 2 + i * .1, dal=20 / max(1, al * .8), kiv=(4 if i % 2 else -4) / max(1, al))
    a = p['ay']; A = yerel(R(-a * .5, 0), p['q'] + a * 5)   # ay: ikiye ayrılma
    T.elips(R(0, 1.6), 7.6, 6.5, K, 10, p['q']); g = T.grup - 1; T.kapsul(R(1.4, -3.4), R(5.6, -3.8), 2.6, 2.1, K, 10.4); T.kapsul(R(-3.6, -2.2), R(1.6, -3.2), 1.7, 1.5, K, 12.6)   # alın, üst çene, elmacık
    for x in (1., 2.9, 4.8, 6.4): T.cokgen([R(x - .8, -5), R(x + .8, -5), R(x + .1, -8.2 + (x == 2.9) * 1.6)], K, 3 if x > 2 else 2, 11)   # üst dişler
    leke(T, [R(-7, 4), R(-3, 6), R(-4, 0), R(-8, -1)], -1, g); T.elips(R(2.4, .4), 2.9, 3., 'gece', 22, p['q']); T.elips(R(6.9, .3), 1.5, 2.5, 'gece', 22, p['q']); T.cokgen([R(5.2, -1.6), R(6.8, -1.8), R(5.8, -3.8)], 'gece', 0, 24)
    for l in ([R(-1, 8), R(-2.4, 5), R(-.6, 3.4), R(-2.6, .6)], [R(5, 7), R(4, 4.6), R(6, 3.4)], [R(-6, 3), R(-3.4, 1.6), R(-4.8, -1)]):   # çatlaklar
        if p['ca']: isik(T, *l, m='kor', t=min(3, p['ca']), z=26)
        else: cizik(T, *l, d=-2, g=g)
    gz = p['gz']
    if gz > .2 and p['sn'] < 2: y = p['aa'] if al > 1.4 else 104; kure(T, R(2.3, -.2), 1.9 * min(1.2, gz), 'kor', 40); alev(T, R(2.3, .6), y, 9.5 * gz, 1.9, p['f'] * 1.3 + 2, 41, t0=1); kure(T, R(6.9, -.2), .9, 'kor', 40)
    elif p['sn'] < 3: T.nokta(*R(2.2, .2), 'kor', 1, 41, 2, 1); T.nokta(*R(6.8, .2), 'kor', 0, 41)
    if a: T.cokgen([R(-.4, 9), R(.8 + a * .3, 9), R(1.2 + a * .4, 4), R(-1, 1), R(.6 + a * .3, -2), R(-.6, -7), R(-1.6, -2), R(-3, 1.4), R(-1.2, 4.4)], 'gece', 0, 30); isik(T, R(0, 7), R(.2, 4), R(-1.8, 1.2), R(-.4, -3), m='kor', t=max(0, 2 - p['sn']), z=43)
    return T
f0 = KK(); H = {}
H['bekle'] = [f0 | dict(c=(0, 3 + (0, .8, 1.4, .6)[i]), q=-6 + (0, 3, 5, 2)[i], f=i * 1.57, gz=(1, 1.15, .9, 1.05)[i]) for i in range(4)]
H['yuru'] = [f0 | dict(c=(1, 3 + math.sin(i * 1.05)), q=-14 + 3 * math.sin(i * 1.05), al=1.25, aa=154, f=-i * 1.05) for i in range(6)]
H['vyukari'] = [KK((-2, 6), 52, .8, 200, 1., .7)]; H['vorta'] = [KK((-6, 3), 20, .9, 34, 2., .6, 1)]; H['vasagi'] = [KK((0, 0), -58, 1.1, 100, 3., .6)]
H['havada'] = [KK((-1, 5), 96, 1.1, -50, 1., .6), KK((0, 5), 186, 1.1, 60, 2., .6)]
H['sersem'] = [KK((0, 7.6), -16, .42, 96, 1., 0, sn=1), KK((.6, 7.4), -24, .34, 84, 3., 0, sn=1)]; H['yerde'] = [KK((0, 7), 78, .4, 110, 2., 0, sn=1)]
H['olum'] = [KK((-3, 7), 40, .8, 60, 1., .5, 1), KK((-1, 7), 66, .6, 96, 2., .6, 1), KK((0, 7), 74, .9, 92, 3.4, 1.1, 2), KK((0, 7.6), 74, 1.35, 90, 4.6, 1.5, 3)]
H['cokus'] = [KK((.6, 7.4), -24, .34, 84, 3., 0, 1, 1), KK((.6, 7), -30, .5, 92, 4., .4, 2, 1, 1), KK((0, 6.4), -36, .3, 90, 5., 0, 2, 2, 2), KK((0, 5.6), -40, 0, 90, 5., 0, 0, 3, 3.4)]
H['acik'] = [KK((-5, 5), 46, .55, 20, 1., .5, 1), KK((-4, 5.6), 24, .4, 70, 2.4, 0, 0, 1)]
t = KK((-4, 5), 16, .62, 150, 1., 1.2, 1); H['dalis'] = [ara(f0, t, .6), t, t | dict(c=(-6, 5.6), q=24, al=.8, f=2.6, gz=1.5, ca=2), KK((2, 2), -22, 3.1, 160, 3., 1.3, 2), KK((2, 2), -26, 2., 152, 4.4, 1., 1), KK((1, 3), -10, 1.3, 134, 5.6, 1.)]
TUR['korkafa'] = (korkafa, H, ('bekle', 'yuru', 'vyukari', 'vorta', 'vasagi', 'havada', 'dalis'))
# --- Örs Taşıyan: sırtına zincirle bağlı kocaman örs, deri önlük, üç dikey hava yarığı kor yanan demir maske, kısa saplı ağır çekiç.
def ors(p):
    T = Tuval(230, 160, 100, 28); k = p['k']; e = p['eg']; G = yerel(k, -e); M = 'demir'
    bacaklar(T, p, 8.2, 4.3, 'siyah', None, M, 3.4, -1, 5.4, 3.1); A = yerel(top(G(-6.5, 25.5), p['oo']), -e * .5 + p['os'])
    # örs
    o = [(-20, 8.6), (-13, 10.6), (13, 10.6), (13, 4.6), (7.4, 2.6), (5.2, -.8), (5.2, -4), (9.6, -7.6), (9.6, -11), (-9.6, -11), (-9.6, -7.6), (-5.2, -4), (-5.2, -.8), (-8, 2.8), (-14, 5.4)]
    ss = p.get('ssiz', 0) > .5   # imza: örsü fırlattı, sırtı boş
    if not ss: plaka(T, [A(*q) for q in o], M, 4, 2.4, 1, .06); g = T.grup - 1; leke(T, [A(-20, 9), A(-13, 11), A(13, 11), A(13, 7.6), A(-14, 7.8)], 1, g); cizik(T, A(-13, 7.4), A(12, 7.4), d=-2, g=g); cizik(T, A(3, 10), A(1.4, 6), A(3.4, 3), d=-1, g=g); cizik(T, A(-6, -8), A(-2, -6.4), A(1, -8.4), d=-1, g=g)
    if not ss: zincir(T, sark(A(-5, -2.6), A(5, -2.6), 6, 1.6), 'celik', 7, 1.7, 3.2)
    else: zincir(T, kiv_cizgi(G(-8, 14), -110 + p['fn'], 5, 3, 6), 'celik', 5, 1.7, 3.2)   # kopuk zincir sallanır
    o1, o2 = G(6, 15), G(-3, 16); S = sap(p['e1'], p['sil'], p['ag']); h2 = S(p['iki']) if p['iki'] else p['e2']
    d2, h2 = uzuv(T, o2, h2, 10.5, 10.5, (4.6, 3.6, 3.4), 'ten', -5, 9 if p['iki'] else -4); T.kapsul(lerp(d2, h2, .45), h2, 3.7, 3.7, 'deri', 9.2 if p['iki'] else -3.4); T.elips(h2, 3.2, 3., 'deri', 10 if p['iki'] else -3)
    # gövde: geniş sırt, önlük
    T.kapsul(G(0, 1), G(-1, 13), 8., 10., 'ten', 0); T.elips(G(4, 13.4), 7., 5.6, 'ten', 3, -e)
    kumas(T, etek(G, 2.6, 12, 21, e, 4, p['fn'] * .1), [9, 12.5, 13.5, 13.5, 13], 'deri', 10, (1, 2, 2, 1, 0), ((.1, 2), (.36, 4), (.7, 1), (.92, 3))); g = T.grup - 2
    cizik(T, G(-2.4, 5.4), G(8.4, 4.6), d=-1, g=g); cizik(T, G(.4, 11), G(1.6, 6.6), d=-1, g=g)
    for x, y in ((4, -1), (.6, -4), (6, -5)): T.nokta(*G(x, y), 'kor', 0, 13)   # yanık izleri
    if not ss: zincir(T, sark(A(5, -2), G(9.4, 7.4), 6, 1), 'celik', 14, 1.7, 3.2); zincir(T, sark(A(-4.6, -5), G(-9, 3), 4, 1), 'celik', 6, 1.7, 3.2)
    zincir(T, [G(9.4, 7), G(4, 3.6), G(-4, 4.4)], 'celik', 14, 1.7, 3.2)
    # çekiç
    T.kapsul(S(-6), S(17), 1.6, 1.6, 'ahsap', 13); plaka(T, [S(15, -9), S(25, -9), S(25, 9), S(15, 9)], 'celik', 15, 2., 1, .05); g = T.grup - 1; cizik(T, S(15, -5), S(25, -5), g=g); cizik(T, S(15, 5), S(25, 5), g=g); cizik(T, S(20, -4), S(18.4, 0), S(21, 3), g=g); T.kapsul(S(14, 0), S(15.4, 0), 2.4, 2.4, M, 15.4)
    d1, h = uzuv(T, o1, p['e1'], 10.5, 10.5, (5.4, 4., 3.6), 'ten', 16, 17); T.kapsul(lerp(d1, h, .4), h, 4., 3.9, 'deri', 18); sargi(T, lerp(d1, h, .4), h, 4, 2); T.elips(h, 3.4, 3.2, 'deri', 19); T.elips(top(o1, (-.6, 1.6)), 5.2, 4.2, M, 19.5, -20 - e); cizik(T, top(o1, (-4.6, 2)), top(o1, (3.4, 1)))
    # demir maske
    R = yerel(G(8.6, 19.4), -e * .45 - p['bas']); T.elips(R(-1.4, .6), 6.4, 6.6, 'deri', 11); T.kapsul(R(-3, -5), R(3.4, -6.4), 2.6, 2.2, 'deri', 13)
    plaka(T, [R(-1.6, -7), R(4.4, -8), R(7.4, -3.6), R(8., 2), R(5.4, 6.4), R(-.6, 7.4), R(-2.6, 2)], M, 22, 1.8, 2, .1); g = T.grup - 1; T.kapsul(R(-6, 2.4), R(-1.6, 1.4), .9, .9, 'celik', 21)
    for x, y in ((-.6, 5.6), (-.4, -5.6), (4.6, -6.6)): T.nokta(*R(x, y), 'celik', 3, 24)
    for x, t in ((1.4, 2), (3.6, 3), (5.8, 2)):
        isik(T, R(x, 3.2), R(x, -2.8), m='gece', t=0, z=23)
        if p['sn'] < 3: isik(T, R(x, 2.4 - p['sn']), R(x, -2 + p['sn'] * .6), m='kor', t=max(0, t - p['sn'] + (p['kz'] if t < 3 else 0)), z=25)
    return T
J = lambda **q: I(**q) | dict(os=0, oo=(0, 0), kz=0) | {a: v for a, v in q.items() if a in ('os', 'oo', 'kz')}
o0 = J(k=(0, 17), eg=20, e1=(19, 25), e2=(-1, 9), on=(7, 0), ar=(-7, 0), sil=-90); H = {}
H['bekle'] = [o0 | dict(k=(0, 17 - d * .5), eg=20 + d * 1.6, e1=(19, 25), e2=(-1, 9 - d * .6), bas=d * 2, os=d * 1.4, oo=(0, -d * .3), kz=int(d > 1)) for d in (0, .8, 1.6, .8)]
H['yuru'] = [o0 | adim(f, hiz=6, kal=3, boy=16, sek=1.5) | dict(eg=24 + 2 * math.sin(f * 2.1), e1=(16 + 2 * math.cos(f * 1.05), 21 + math.sin(f * 2.1)), e2=(-1 - 4 * math.cos(f * 1.05), 9), sil=-42 + 8 * math.cos(f * 1.05), os=3.4 * math.sin(f * 2.1 + 1), oo=(0, .9 * math.sin(f * 2.1 + .6))) for f in range(6)]
H |= tepki(o0, .9, vyukari=dict(k=(-3, 17), eg=-6, bas=-34, e1=(17, 30), e2=(-14, 26), sil=70, os=12, oo=(-2, 1)), vorta=dict(k=(-5, 14.6), eg=36, bas=4, e1=(15, 17), e2=(11, 21), sil=80, os=-8, oo=(-3, 1)), vasagi=dict(k=(-1, 11.5), eg=42, bas=20, e1=(20, 6), e2=(4, 3), sil=-10, os=-6, oo=(0, 2)),
           havada=[dict(k=(4, 20), eg=-46, bas=-24, e1=(4, 42), e2=(-17, 26), sil=120, os=22, oo=(-2, 2)), dict(k=(8, 19), eg=-68, bas=-14, e1=(-6, 38), e2=(-18, 14), sil=140, os=36, oo=(-1, 1))], sersem=[dict(k=(0, 13), eg=34, bas=24, e1=(17, 5), e2=(4, 4), sil=-30, os=-6), dict(k=(1, 12.4), eg=39, bas=32, e1=(18, 4.4), e2=(6, 3), sil=-28, os=-9)],
           acik=[dict(k=(-5, 16.4), eg=-12, bas=-22, e1=(-8, 38), e2=(-18, 24), sil=140, os=14, oo=(-3, 1)), dict(k=(-4, 14.4), eg=0, bas=6, e1=(-11, 26), e2=(-16, 12), sil=188, os=6, oo=(-2, 0))],
           yerde=dict(k=(13, 9), eg=-74, bas=-26, e1=(-8, 5), e2=(-12, 4), sil=172, os=46, oo=(2, 1), on=(22, 18), ar=(27, 9), ay=(76, 60)), olum=[dict(sil=134, e1=(5, 34)), dict(sil=160), {}, dict(on=(29, 6), ar=(30, 1), ay=(20, 10), bas=-44, e1=(-9, 3.6), sil=178)],
           cokus=[{}, dict(k=(0, 9), eg=50, bas=26, e1=(21, 5), e2=(6, 2), sil=-8, os=-10), dict(k=(-3, 6), eg=66, bas=20, e1=(26, 4), e2=(14, 2), sil=0, os=-6, oo=(-4, -2)), dict(k=(-3, 5), eg=76, bas=14, e1=(27, 3.6), e2=(15, 2), sil=0, os=22, oo=(-7, -6))])
ih = o0 | dict(k=(-6, 20), eg=-8, e1=(-2, 50), sil=128, iki=-5, on=(8, 1), ar=(-9, 0), ay=(16, 0), bas=6, os=10, oo=(-2, 0)); iv = o0 | dict(k=(13, 12), eg=44, e1=(37, 14), sil=-14, on=(21, 0), ar=(-9, 0), ay=(0, -24), bas=-18, e2=(8, 12), os=-12, oo=(1, 3))
H['indir'] = vur(o0, ih, iv, iv | dict(k=(13, 11), e1=(36, 12), sil=-20, bas=-6, os=-4, oo=(1, 0)), dict(k=(-7, 19.4), e1=(-4, 50), sil=136, kz=1))
sh = o0 | dict(k=(-7, 15.4), eg=4, e1=(-14, 20), sil=-174, on=(6, 0), ar=(-11, 0), bas=6, e2=(13, 23), os=8, oo=(-2, 0)); sv = o0 | dict(k=(11, 14), eg=30, e1=(40, 22), sil=4, on=(18, 0), ar=(-8, 0), ay=(0, -20), bas=-10, e2=(-2, 14), os=-10, oo=(2, 1))
H['savur'] = vur(o0, sh, sv, sv | dict(k=(10, 15), eg=18, e1=(32, 36), sil=56, bas=0, os=8, oo=(-1, 0)), dict(k=(-8, 14.8), e1=(-16, 20), sil=-166, kz=1))
th = o0 | dict(k=(-3, 18), eg=2, e1=(-9, 18), sil=-146, e2=(12, 22), on=(7, 12), ar=(-4, 0), ay=(20, 0), bas=8, os=6); tv = o0 | dict(k=(14, 18.6), eg=-14, e1=(-1, 20), sil=-160, e2=(18, 26), on=(36, 16), ar=(4, 0), ay=(74, -18), bas=18, os=6, oo=(-3, 0))
H['tepme'] = vur(o0, th, tv, tv | dict(k=(13, 17), eg=6, on=(30, 6), ay=(30, -18), bas=8, os=-4), dict(k=(-4, 17.4), on=(5, 14), kz=1))
ah = o0 | dict(k=(-4, 15), eg=-2, e1=(-4, 32), sil=150, e2=(-12, 30), on=(8, 0), ar=(-9, 0), bas=10, os=20, oo=(3, 6)); av = o0 | dict(k=(9, 14), eg=36, e1=(26, 26), sil=-30, e2=(18, 24), on=(17, 0), ar=(-9, 0), ay=(0, -22), bas=-14, ssiz=1)   # imza: örsü fırlatır
H['at'] = vur(o0, ah, av, av | dict(e1=(23, 16), sil=-50, eg=42), dict(oo=(5, 9), os=28, k=(-5, 14.4), e1=(-2, 36)), son=o0 | dict(ssiz=1, eg=26, k=(3, 16)))
SSIZ = {f's_{a}': [q | dict(ssiz=1) for q in H[a]] for a in ('bekle', 'yuru', 'vyukari', 'vorta', 'vasagi', 'havada', 'sersem', 'yerde', 'olum', 'cokus', 'acik', 'tepme')}; H |= SSIZ
TUR['ors'] = (ors, H, ('havada', 's_havada'))
# --- Zincirci: sıska uzun kürek mahkûmu; bileklerinde kopuk pranga, haç yarıklı tahta maske, elinde kancalı zincir.
def zincirci(p):
    T = Tuval(290, 130, 96, 26); k = p['k']; e = p['eg']; G = yerel(k, -e); C = 'ten'
    kn = bacaklar(T, p, 10.2, 2.5, C, C, C, 2., -1, 4.6, 1.9)
    for (ka, d, b), z in zip(kn, (6, -2)): T.kapsul(lerp(d, b, .72), lerp(d, b, .9), 2.5, 2.5, 'demir', z)
    T.kapsul(lerp(kn[0][0], kn[0][1], .1), lerp(kn[0][0], kn[0][1], .8), 3.1, 2.6, 'bez', 4.5); T.kapsul(lerp(kn[1][0], kn[1][1], .1), lerp(kn[1][0], kn[1][1], .55), 3.1, 2.8, 'bez', -4)   # yırtık paça
    o1, o2 = G(2.6, 13), G(-2, 13.6); d2, h2 = uzuv(T, o2, p['e2'], 10.6, 11, (2.5, 1.9, 1.6), C, -5, 2); T.kapsul(lerp(d2, h2, .74), lerp(d2, h2, .94), 2.6, 2.6, 'demir', 3); T.elips(h2, 2.1, 2., C, 4)
    # gövde: sayılan kaburgalar, çıkık omurga, omuzda bez
    T.kapsul(G(0, 0), G(0, 6), 3.2, 3.6, C, 0); T.kapsul(G(0, 6), G(0, 12), 4.4, 5.2, C, .4); g = T.grup - 1
    for y in (5.4, 8., 10.6): cizik(T, G(-1.6, y + .8), G(5.2, y - .6), d=-1, g=g - 1)
    for y in (1, 4, 7, 10): T.elips(G(-4.4 - (y > 5), y), 1.3, 1.2, C, 5)
    kumas(T, etek(G, .4, 1, 9, e, 2, p['fn'] * .1), [8, 9.4, 9], 'bez', 6.4, (1, 2, 1, 0), ((.1, 4), (.4, 1.5), (.7, 5), (.94, 2))); T.kapsul(G(-3.6, 1), G(4, .4), 1.1, 1.1, 'saman', 9)
    # saç: enseden sarkan keçeleşmiş tutamlar
    R = yerel(G(5.4, 18.4), -e * .3 - p['bas']); seritler(T, R(-3.4, 5), R(-4.4, -2), (15, 19, 13), p['bz'], 'siyah', 6, 3.4, 8, 2, 7, p['fn'] * .06, ((0, 1), (1, 2)))
    T.elips(R(-1.4, .4), 4.8, 5.4, 'siyah', 7); T.kapsul(G(1, 13), R(-1.6, -3), 2.2, 2., C, 5); T.kapsul(G(-3.4, 12.4), G(4.6, 13.4), 2.4, 2.8, 'bez', 6.4); kumas(T, kiv_cizgi(G(-3.6, 12), p['bz'] - 8, 3, 3.6, -6), [5, 5, 4.4, 3.6], 'bez', 6, (1, 2, 1), ((.2, 3), (.7, 4)))
    # tahta maske
    plaka(T, [R(-1.8, 8.6), R(1.6, 10.), R(5.4, 9.), R(6.8, 1.6), R(5.6, -6), R(2.8, -9.4), R(-.8, -7.4), R(-2.4, 0)], 'ahsap', 16, 1.7, 2, .06); g = T.grup - 1
    cizik(T, R(.2, 9), R(-.4, 3), g=g); cizik(T, R(.8, -3), R(.6, -8), g=g); cizik(T, R(5.2, 8), R(5.6, 4), g=g); cizik(T, R(5., -1), R(4.6, -6), g=g); T.kapsul(R(-5.6, 2.4), R(-1.8, 2.8), .8, .8, 'saman', 15)
    q = p['sn']
    for l in ((R(3., 6.2), R(2.6, -4.6)), (R(.2, 2.6), R(6., 2.4))): isik(T, *l, m='gece', t=0, z=18); isik(T, top(l[0], (-1, 0)), top(l[1], (-1, 0)), m='gece', t=0, z=18) if l[0] == R(3., 6.2) else isik(T, top(l[0], (0, -1)), top(l[1], (0, -1)), m='gece', t=0, z=18)
    if q < 3:
        isik(T, R(3., 5. - q), R(2.7, -3.4 + q), m='kor', t=2 - q, z=20) if q < 2 else None; isik(T, R(1., 2.6), R(5.4, 2.4), m='kor', t=max(0, 2 - q), z=20); T.nokta(*R(3., 2.9), 'kor', max(0, 3 - q), 21)
    # zincir ve kanca
    h = p['e1']; kp = p['kp']; o = o1; d1, h = uzuv(T, o, h, 10.6, 11, (2.9, 2.1, 1.8), C, 11, 12)
    zincir(T, sark(h2, h, 10, p['z2']), 'celik', 13, 1.8, 3.2)
    if p['zt']: zincir(T, [(x, max(1.2, y)) for x, y in kiv_cizgi(h2, p['zt'], 7, 3, 12)], 'celik', 1, 1.8, 3.2, -.1)
    l = sark(h, kp, 14, p['ks']); l = [(x, max(1.4, y)) for x, y in l]; zincir(T, l, 'celik', 14, 1.9, 3.3); a = aci(l[-2], l[-1]) if p['ka'] is None else p['ka']; S = sap(kp, a, p['ag'])
    c = [S(-1, 0), S(5, -.6), S(9.6, .8), S(11.8, 4.4), S(10.6, 8.6), S(7, 10.6), S(3.6, 9.6), S(2.4, 6.6)]
    for i in range(7): T.kapsul(c[i], c[i + 1], (1.7, 1.8, 1.8, 1.7, 1.5, 1.1, .8)[i], (1.8, 1.8, 1.7, 1.5, 1.1, .8, .3)[i], 'celik', 17, kay=.12)
    T.elips(S(-.6, 0), 2.1, 2.1, 'demir', 18)
    T.kapsul(lerp(d1, h, .74), lerp(d1, h, .94), 2.8, 2.8, 'demir', 19); T.elips(h, 2.4, 2.3, C, 20)
    for w, z in ((lerp(d1, h, .8), 19), (lerp(d2, h2, .8), 1)): zincir(T, kiv_cizgi(top(w, (0, -2)), -96 + p['fn'], 2, 2.8, 6), 'demir', z, 1.4, 2.6, .2)   # kopuk pranga ucu
    return T
Z = lambda **q: I(**q) | dict(kp=(20, 6), ks=0, ka=None, z2=9, zt=-120) | {a: v for a, v in q.items() if a in ('kp', 'ks', 'ka', 'z2', 'zt')}
c0 = Z(k=(0, 19), eg=24, e1=(15, 22), e2=(4, 13), on=(6, 0), ar=(-6, 0), kp=(18, 14.5), z2=6, bz=-104); H = {}
H['bekle'] = [c0 | dict(k=(0, 19 - d * .5), eg=24 + d * 2, e1=(15, 22 - d * .5), kp=(18 + (2, 0, -2, 0)[i], 14.5 - d * .4), bas=d * 3, fn=(8, 0, -8, 0)[i], bz=-104 + 4 * d) for i, d in enumerate((0, .8, 1.5, .8))]
H['yuru'] = [c0 | adim(f, hiz=8, kal=4, boy=18, sek=1.2) | dict(eg=30 + 2 * math.sin(f * 2.1), e1=(15 + math.cos(f * 1.05), 21), e2=(3 - 2 * math.cos(f * 1.05), 15), kp=(17 + 4 * math.cos(f * 1.05 + 2), 14 + math.sin(f * 2.1)), fn=14 * math.sin(f * 1.05), bz=-128 + 8 * math.sin(f * 2.1), zt=-160) for f in range(6)]
H |= tepki(c0, 1., vyukari=dict(e1=(12, 38), kp=(24, 48), e2=(-15, 32), ks=2, zt=0, bz=-64, z2=8), vorta=dict(e1=(16, 24), kp=(27, 16), e2=(12, 20), ks=2, z2=6, zt=0, bz=-20), vasagi=dict(e1=(16, 5), kp=(27, 2), ka=0, ag=-1, e2=(2, 4), ks=0, z2=2, zt=0, bz=160),
           havada=[dict(kp=(-24, 48), ks=-2, zt=0, z2=8, bz=-120), dict(kp=(-36, 24), ks=2, zt=0, z2=9, bz=-100)], sersem=[dict(kp=(16, 2), ka=0, ag=-1, z2=2, zt=0, bz=-88), dict(kp=(18, 2), ka=0, ag=-1, z2=2, zt=0, bz=-84)],
           acik=[dict(e1=(-8, 39), kp=(-20, 50), ks=2, e2=(-18, 24), zt=-100, z2=8, bz=-60), dict(e1=(-13, 27), kp=(-24, 12), e2=(-17, 13), ks=2, zt=0, z2=4, bz=-80)], yerde=dict(e1=(-23, 4), kp=(-34, 2), ka=180, ag=1, z2=2, zt=0, ks=0, bz=170),
           cokus=[{}, dict(kp=(24, 2), ka=0, ag=-1, z2=2, zt=0), dict(kp=(31, 2), ka=0, ag=-1, z2=1, zt=0), dict(kp=(32, 2), ka=0, ag=-1, z2=1, zt=0)])
ch = c0 | dict(k=(-7, 17), eg=-6, e1=(-13, 30), kp=(-26, 22), ks=3, e2=(10, 27), z2=9, on=(7, 0), ar=(-13, 0), ay=(12, 0), bas=8, zt=0, bz=-80, fn=-14); cv = c0 | dict(k=(9, 15), eg=34, e1=(28, 27), kp=(157, 25), ks=0, ka=0, e2=(-3, 18), z2=5, on=(19, 0), ar=(-11, 0), ay=(0, -26), bas=-20, zt=0, bz=-176, fn=30)
H['cek'] = [ara(c0, ch, .55) | dict(ks=3, ka=None), ch, ch | dict(k=(-8, 16.4), e1=(-14, 31), kp=(-28, 27), fn=-22), cv, c0 | dict(k=(-3, 15), eg=-10, e1=(16, 25), kp=(92, 21), ks=5, ka=-4, e2=(4, 22), z2=2, on=(10, 0), ar=(-11, 0), ay=(14, 0), bas=2, zt=-110, bz=-100, fn=-20), c0 | dict(k=(-3, 17), eg=6, e1=(13, 23), kp=(37, 3), ks=4, ka=0, ag=-1, e2=(-1, 16), z2=5, ar=(-9, 0), bz=-96)]
ch = c0 | dict(k=(-5, 18), eg=-10, e1=(-7, 41), kp=(-15, 47), ks=1, e2=(11, 26), z2=8, on=(7, 0), ar=(-10, 0), ay=(14, 0), bas=4, zt=0, bz=-76, fn=-20); cv = c0 | dict(k=(9, 14), eg=40, e1=(31, 21), kp=(42, 20), ks=0, ka=-6, e2=(-4, 16), z2=5, on=(18, 0), ar=(-11, 0), ay=(0, -26), bas=-18, zt=0, bz=178, fn=34)
H['kes'] = vur(c0, ch, cv, cv | dict(eg=48, k=(9, 13), e1=(24, 9), kp=(30, 3), ka=-10, ag=-1, bas=-6), dict(k=(-6, 17.4), e1=(-9, 41), kp=(-18, 45), fn=-28))
H['kes'][5] |= dict(kp=(26, 15), ag=1)
TUR['zincirci'] = (zincirci, H, ('havada',))
# --- Kemik Yığını: üç boy kafatası ve kaburgalardan yuvarlak yığın, içinde kor çekirdek; iki kemik kolla sürünür, kolunu çekince top olup yuvarlanır.
def YG(c=(0, 17), q=0., s=(1., 1.), pat=0., yg=0., cene=.6, kol=1, e1=(17, 0), e2=(11, 0), cek=0., tas=0, sn=0, cz=0, bk=(0, 0)): return dict(c=c, q=q, s=s, pat=pat, yg=yg, cene=cene, kol=kol, e1=e1, e2=e2, cek=cek, tas=tas, sn=sn, cz=cz, bk=bk)
def yigin(p):
    T = Tuval(190, 140, 95, 30); C, (sx, sy), pa, yg = p['c'], p['s'], p['pat'], p['yg']; c, n = math.cos(math.radians(p['q'])), math.sin(math.radians(p['q']))
    def Y(x, y, h=2.):   # top içi -> dünya; pat dağıtır, yg yere yığar
        X, Z = (x * c - y * n) * sx * (1 + pa), (x * n + y * c) * sy * (1 + pa * .8); w = (C[0] + X, C[1] + Z); return lerp(w, (C[0] + X * 1.5, h + max(0, Z) * .16), yg) if yg else w
    def el_(o, h, z, kay):
        d, h = ik(o, (h[0] - 2, h[1] + 3.6), 9.5, 9.5, 1); kemik(T, o, d, 1.6, z, kay=kay); kemik(T, d, h, 1.3, z + .5, kay=kay)
        for j in (-62, -34, -8): u = top(h, yon(j, 3.4)); T.kapsul(h, u, 1., .8, 'kemik', z + 1, kay=kay); T.kapsul(u, top(u, yon(j - 34, 2.6)), .8, .4, 'kemik', z + 1, kay=kay)
    if p['kol']: el_(top(C, (4, 1)), p['e2'], -8, -.3)
    k = 1 - yg * .75; T.elips((C[0], C[1] * (1 - yg) + 3 * yg), 13.4 * sx * (1 + yg * .3), 14 * sy * k, 'siyah', 0, kay=-.3)
    if p['cek'] > 0 and p['sn'] < 3: m = Y(1.5, -2, 5); u = p['cek'] > 4; kure(T, m, p['cek'] + 1.4 * (not u), 'kor', 31 if u else 8.4, 0)
    z = 8.
    for a, b, r in (((-5, 11), (-12, 19), 1.5), ((8, -9), (15.4, -12), 1.4), ((-10, -7), (-18, -5), 1.5), ((3, 12), (8, 18.6), 1.3), ((-13, 2), (-18.4, 6.4), 1.3)): kemik(T, Y(*a, 2), Y(*b, 3), r, 3, kay=-.2)   # dışa fırlayan uzun kemikler; ana kafatası parlak kalsın diye bir ton koyu
    for ro, a0, a1, zz in ((13.4, 112, 196, 9), (10., 118, 206, 9.4), (6.4, 126, 226, 9.8), (13.2, 212, 292, 9), (9.6, 226, 306, 9.4), (13.6, -62, -14, 9), (10, -46, 2, 9.4)):   # kaburgalar
        l = [Y(ro * math.cos(math.radians(a0 + (a1 - a0) * i / 5)), ro * math.sin(math.radians(a0 + (a1 - a0) * i / 5)), 1.4 + i % 2) for i in range(6)]
        for i in range(5): T.kapsul(l[i], l[i + 1], 1.25, 1.05, 'kemik', zz, kay=-.16)
    for i in range(6): a = math.radians(18 + i * 13); w = Y(13.2 * math.cos(a), 13.2 * math.sin(a), 2); T.elips(w, 1.9, 1.7, 'kemik', 8.6, kay=-.1)   # omur dizisi
    qd = p['q'] * (1 - yg * .5); cn = p['cene']; sn = p['sn']
    R3 = yerel(Y(-5.4, -7, 4), qd - 118 - yg * 40, .74); kafatasi(T, R3, 11, cene=0, kay=-.24); g = R3(1.8, .8); T.nokta(g[0], g[1] + .5, 'kor', 1 if sn < 2 else 0, 60)
    R2 = yerel(Y(-6.6, 8.4, 5), qd + 128 + yg * 30, .98); kafatasi(T, R2, 13, cene=.8 + cn * .3, kay=-.14); g = R2(1.9, 1.); T.nokta(g[0] - .5, g[1] + .5, 'kor', max(0, 2 - sn), 60, 2, 1)
    R1 = yerel(top(Y(5.4, 4.6, 7), p['bk']), qd + p['cz'] - yg * 24, 1.42); g = kafatasi(T, R1, 16, cene=cn); cizik(T, R1(-4, 6), R1(-2, 3.4), R1(-3.4, 1.6), g=g); cizik(T, R1(1.4, 7), R1(1, 4.6), g=g); leke(T, [R1(-7, 3), R1(-4, 5), R1(-3.6, -2), R1(-6, -3)], -1, g)
    if sn < 3: g = R1(1.9, .4); isik(T, top(g, (-1, 0)), top(g, (1, 0)), m='kor', t=max(0, 2 - sn), z=60); T.nokta(g[0] + .5, g[1] + .5, 'kor', 3 - sn, 61); T.nokta(*R1(5.1, 1.), 'kor', max(0, 2 - sn), 60)
    if p['tas']:   # ağızdaki taşlar
        for x, y, r in ((4.6, -7.4, 2.4), (7.4, -6.6, 1.8), (6.6, -9.2, 1.7))[:p['tas']]: T.elips(R1(x, y), r, r * .86, 'tas', 30, 20)
    if p['kol']: el_(top(C, (3, -7)), p['e1'], 14.6, 0.)
    return T
g0 = YG(); H = {}
H['bekle'] = [g0 | dict(c=(0, 17 - d * .5), s=(1 + d * .03, 1 - d * .035), cene=.6 + (0, 1.2, .3, 1.6)[i], cz=(0, 3, 6, 2)[i], e1=(18, 0), e2=(12, 0), cek=(1.6, 2, 2.4, 2)[i]) for i, d in enumerate((0, .8, 1.5, .8))]
H['yuru'] = [g0 | dict(c=(1 + .8 * math.cos(f * 1.05), 16.6 + 1. * abs(math.cos(f * 1.05))), q=4 * math.sin(f * 1.05), s=(1 + .04 * math.cos(f * 2.1), 1 - .04 * math.cos(f * 2.1)), e1=(15 + 6.4 * math.cos(f * 1.05), max(0, -4.5 * math.sin(f * 1.05))), e2=(13 - 6.4 * math.cos(f * 1.05), max(0, 4.5 * math.sin(f * 1.05))), cene=1 + math.sin(f * 2.1), cek=2) for f in range(6)]
H['vyukari'] = [YG((-3, 20), 16, (.96, 1.1), .14, 0, 4, 1, (16, 17), (4, 22), 2.6)]; H['vorta'] = [YG((-6, 16), 10, (.9, 1.06), .05, 0, 2.6, 1, (16, 14), (13, 19), 2.4)]; H['vasagi'] = [YG((0, 12.5), -14, (1.16, .78), .04, 0, 2.2, 1, (21, 0), (15, 0), 2)]
H['havada'] = [YG((-2, 20), 62, (1.05, 1.), .13, 0, 4, 0, cek=2.6), YG((0, 18), 132, (1., 1.05), .1, 0, 3, 0, cek=2.6)]
H['sersem'] = [YG((0, 13.6), -8, (1.1, .84), .02, .06, 3, 1, (20, 0), (14, 0), 1.6, 0, 1, -14), YG((1, 13), -11, (1.12, .81), .02, .08, 3.8, 1, (20, 0), (14, 0), 1.6, 0, 1, -20)]; H['yerde'] = [YG((-2, 13), 84, (1.12, .82), .05, .18, 3, 0, sn=1, cek=1.6)]
H['olum'] = [YG((-3, 17), 40, (1.04, 1.04), .2, 0, 5, 0, cek=3.4, sn=1), YG((-2, 13), 58, (1.1, .9), .22, .42, 5, 0, cek=2.4, sn=1), YG((-1, 10), 64, (1.1, .8), .16, .8, 3, 0, cek=1.4, sn=2), YG((-1, 8), 66, (1.12, .7), .14, 1., 2, 0, sn=3)]
H['cokus'] = [H['sersem'][1], YG((0, 11), -12, (1.14, .72), .06, .4, 4, 0, cek=2, sn=1), YG((0, 9), -14, (1.1, .66), .08, .78, 3, 0, cek=1.2, sn=2), YG((0, 7), -16, (1.08, .6), .1, 1., 2, 0, sn=3)]
H['acik'] = [YG((-4, 18), 22, (1.04, 1.06), .24, 0, 5, 1, (4, 38), (-22, 24), 5.4), YG((-3, 16), 14, (1.08, .96), .18, .04, 3.6, 1, (-16, 6), (-20, 0), 4.4)]
yh = YG((-5, 14.6), 24, (1.1, .9), 0, 0, 0, 0, cek=2.6); yv = YG((1.4, 17), -96, (1.02, .98), 0, 0, 1.4, 0, cek=3)
H['yuvar'] = [g0 | dict(c=(-1, 15), s=(1.08, .88), q=6, e1=(13, 0), e2=(8, 0), cek=2), yh, yh | dict(c=(-7, 14), s=(1.13, .85), q=36, cek=3.4), yv, yv | dict(c=(4, 16.4), q=-196, s=(1.05, .95)), YG((2, 14.6), -314, (1.1, .86), .05, 0, 2, 0, cek=2)]
kh = YG((-4, 17.6), 14, (.96, 1.06), 0, 0, 0, 1, (12, 0), (7, 0), 3, 0, 0, 8, (-3, 3)); kv = YG((2, 15.4), -4, (1.06, .92), .03, 0, 5.4, 1, (15, 0), (9, 0), 2.6, 3, 0, 14, (4, 8.6))
H['kus'] = [ara(g0, kh, .6), kh, kh | dict(c=(-5, 18), s=(.93, 1.1), cene=2.4, tas=1, cz=22, bk=(-4, 5)), kv, kv | dict(c=(1.6, 15.4), cene=4., tas=1, cz=4, bk=(4, 6)), ara(kv, g0, .55) | dict(tas=0)]
TUR['yigin'] = (yigin, H, ('havada',))
# --- Kemikçik: yığından kopan parça; tek kafatası, iki kısa bacak, omur kuyruk; tepesine kemik kıymıkları saplı
def YC(c=(0, 12.6), q=0., cene=.8, on=(4, 0), ar=(-3, 0), ku=200, kk=-14, s=1., yg=0, sn=0): return dict(c=c, q=q, cene=cene, on=on, ar=ar, ku=ku, kk=kk, s=s, yg=yg, sn=sn)
def yigincik(p):
    T = Tuval(90, 80, 45, 20); c = p['c']; R = yerel(c, p['q'], 1.06)
    for a, x, z, kay in ((p['ar'], -4., 4, -.25), (p['on'], -.8, 9, 0.)):   # bacaklar: uyluk, baldır, üç parmak
        o = R(x, -3.2); d, b = ik(o, (a[0] - .6, a[1] + 1.8), 4.6, 4.6, 1)
        if p['yg']: d, b = (a[0] - 5, a[1] + 1.2), (a[0], a[1] + 1.2); o = (a[0] - 6, a[1] + 1.2)
        T.kapsul(o, d, 1.3, 1., 'kemik', z, kay=kay); T.kapsul(d, b, 1., .9, 'kemik', z + .4, kay=kay); T.elips(d, 1.35, 1.35, 'kemik', z + .6, kay=kay); T.kapsul(b, (a[0] + 2.4, a[1] + .7), 1.1, .6, 'kemik', z + .8, kay=kay); T.kapsul(b, (a[0] - 1.8, a[1] + .6), .9, .5, 'kemik', z + .7, kay=kay)
    k = kiv_cizgi(R(-5.4, -1.6), p['ku'], 4, 2.6, p['kk'])
    for i in range(4): T.elips(k[i + 1], 1.7 - i * .3, 1.5 - i * .25, 'kemik', 3 - i * .1, kay=-.05); T.kapsul(k[i + 1], top(k[i + 1], yon(p['ku'] + p['kk'] * i - 90, 2.8 - i * .5)), .6, .3, 'kemik', 2.8)
    g = kafatasi(T, R, 10, cene=p['cene'], goz=((1.6, .8, 2.2), (5.4, .8, 1.05))); cizik(T, R(-4.6, 4), R(-2.4, 2.4), R(-3.6, .6), g=g); cizik(T, R(-1, 7), R(-.6, 5), g=g)
    T.kapsul(R(-3, 5), R(-7, 11.4), 1.3, .5, 'kemik', 8.6); T.kapsul(R(-1.4, 6), R(-2.4, 10), 1., .4, 'kemik', 8.4); g = R(1.7, .6); q = p['sn']   # saplı kıymıklar
    if q < 3: T.nokta(g[0], g[1] + .5, 'kor', max(0, 3 - q), 60); T.nokta(g[0] - 1, g[1] + .5, 'kor', max(0, 1 - q), 60); T.nokta(g[0], g[1] + 1.5, 'kor', max(0, 1 - q), 60)
    return T
q0 = YC(); H = {}
H['bekle'] = [q0 | dict(c=(0, 12.6 - d), q=(0, 4, 8, 3)[i], cene=.8 + (0, 1.6, 0, 2)[i], ku=200 + 10 * d) for i, d in enumerate((0, .8, 1.6, .8))]
H['yuru'] = [q0 | dict(c=(1, 12 + 1.6 * abs(math.sin(f * 1.05))), q=-8 + 6 * math.sin(f * 2.1), cene=1 + math.sin(f * 2.1), on=(1 + 4.6 * math.cos(f * 1.05), max(0, -4 * math.sin(f * 1.05))), ar=(1 - 4.6 * math.cos(f * 1.05), max(0, 4 * math.sin(f * 1.05))), ku=190 + 14 * math.sin(f * 2.1)) for f in range(6)]
H['vyukari'] = [YC((-2, 14), 46, 4, (5, 6), (2, 3), 236, 12)]; H['vorta'] = [YC((-4, 11), 16, 3, (3, 0), (-5, 0), 160, -20)]; H['vasagi'] = [YC((0, 7.6), -26, 1.6, (6, 0), (-5, 0), 160, -24)]
H['havada'] = [YC((-1, 13), 84, 4, (8, 16), (6, 9), 270, 20), YC((0, 13), 170, 4, (-1, 23), (5, 22), 10, 20)]
H['sersem'] = [YC((0, 8.6), -16, 3.4, (5, 0), (-4, 0), 214, 10, sn=1), YC((.6, 8.2), -22, 4, (5, 0), (-4, 0), 220, 10, sn=1)]; H['yerde'] = [YC((-1, 7.4), 86, 3, (8, 13), (10, 7), 250, 16, sn=1)]
H['olum'] = [YC((-2, 11), 60, 5, (7, 8), (5, 2), 250, 14, sn=1), YC((-1, 8), 82, 5, (9, 6), (9, 1), 230, 14, sn=1), YC((-2, 7), 88, 4, (13, 0), (15, 1), 190, 4, yg=1, sn=2), YC((-2, 6.6), 90, 3, (14, 0), (17, 0), 186, 2, yg=1, sn=3)]
H['cokus'] = [H['sersem'][1], YC((0, 7.6), -30, 4.4, (6, 0), (-5, 0), 200, 6, sn=1), YC((0, 7), -36, 4, (14, 0), (-6, 0), 190, 2, yg=1, sn=2), YC((0, 6.4), -40, 3, (15, 0), (-7, 0), 184, 0, yg=1, sn=3)]
H['acik'] = [YC((-4, 14), 44, 5.4, (4, 5), (-3, 0), 240, 14), YC((-4, 11), 26, 4, (3, 0), (-6, 0), 220, 10)]
H['sicra'] = [YC((-1, 9), -8, 0, (3, 0), (-6, 0), 150, -20), YC((1, 17), 20, 4, (0, 1), (-6, 0), 228, -4), YC((2, 15), 6, 7, (6, 5), (1, 7), 176, -20), YC((8, 9.4), -12, .2, (9, 0), (-2, 0), 150, -26), YC((7, 9), -18, .8, (8, 0), (-3, 0), 140, -20), YC((3, 10.6), -8, 1.4, (5, 0), (-4, 0), 170, -16)]
TUR['yigincik'] = (yigincik, H, ('havada',))
# ============ MANASTIR ============
# --- Boğulmuş Rahip: ıslak ağır cüppe, eğik yüksek külah, sarkan yosun, ucundan su damlayan buhurdan-asa; göz külah altında yatay solgun ışık
def rahip(p):
    T = Tuval(190, 150, 90, 28); k = p['k']; e = p['eg']; G = yerel(k, -e); C = 'islak'; f = p['fn'] * .1
    for a, z, ac in ((p['ar'], -6, p['ay'][1]), (p['on'], 2, p['ay'][0])): T.kapsul((a[0], a[1] + 1.8), top((a[0], a[1] + 1.4), yon(ac, 4)), 2.3, 1.6, 'curuk', z)
    o1, o2 = G(4, 14), G(-3, 14.6); S = sap(p['e1'], p['sil'], p['ag']); h2 = S(p['iki']) if p['iki'] else p['e2']
    def kol(o, h, z, zh, kay):   # suya doymuş geniş yen
        d, h = uzuv(T, o, h, 9.4, 9.6, (3.6, 3.8, 4.4), C, z, zh); a = aci(d, h); kumas(T, [top(h, yon(a, -4)), top(h, (-1, -3.4)), top(h, (-1.6 + f, -7))], [6, 5.4, 4.4], C, zh - .4, (0, 1, 2), ((.2, 3), (.7, 2))); T.elips(top(h, yon(a, 1.4)), 2.3, 2.1, 'curuk', zh + 4.4)
        for j in (-20, 16): T.kapsul(top(h, yon(a, 2)), top(h, yon(a + j, 4.6)), .8, .5, 'curuk', zh + 4.6)
    kol(o2, h2, -7, 9 if p['iki'] else -5, 0)
    cuppe_(T, G, p, C, 2, sal=f); g = T.grup - 2; T.kapsul(G(0, 6), G(0, 13), 5.6, 6.6, C, 2.4); T.kapsul(G(-5, 3), G(5.6, 2), 1.3, 1.3, 'altin', 11); T.kapsul(G(3.4, 2), G(3.8 + f * .4, -7), 1., .8, 'altin', 11)   # kuşak ve sarkan ucu
    # asa ve buhurdan
    T.kapsul(S(-22), S(23), 1.2, 1.2, 'ahsap', 12); c = [S(23), S(26.6, .8), S(28.2, 3.8), S(27, 6.8), S(24.4, 7.4)]
    for i in range(4): T.kapsul(c[i], c[i + 1], 1.4, 1.2 if i < 3 else .8, 'altin', 12.4)
    q = c[3]; w = kiv_cizgi(q, -90 + p['fn'], 4, 2.6); zincir(T, w, 'celik', 11, 1., 2.); B = yerel(w[-1], p['fn']); T.elips(B(0, -3), 3.5, 3.1, 'altin', 13, p['fn']); T.cokgen([B(-2.4, -.6), B(2.4, -.6), B(0, 2.4)], 'altin', 2, 13); [T.nokta(*B(x, -2.6), 'gece', 0, 40, 1, 2) for x in (-1.6, .4, 2.)]
    for i in range(p['dm']): T.nokta(*top(B(0, -7 - 4.4 * i), (0, 0)), 'ruh', 2 - i % 2, 41, 1, 2 - i % 2)   # damlalar
    kol(o1, p['e1'], 14, 15, 0)
    # omuz yosunu, külah
    yosun(T, [(*G(-5, 14), 8), (*G(-2, 15.4), 5), (*G(7, 12.6), 6)], z=21, faz=f, sal=2 + abs(f))
    R = yerel(G(3.2, 19.6), -e * .5 - p['bas']); u = p['ku']; tp = R(-12.5 + u, 20.5 - abs(u) * .4)   # yüzü örten külah, ucu suyla ağırlaşıp eğilmiş
    plaka(T, [R(-6.6, -8), R(-6.9, 1), R(-6.4, 7), R(-6.8 + u * .3, 13), R(-9.4 + u * .8, 16.4), tp, R(-7. + u * .8, 20.6), R(-1.6 + u * .5, 18.4), R(2.4, 12), R(5.6, 5), R(7.2, -1.4), R(6.8, -8), R(5.2, -11.6), R(3., -8.6), R(.6, -13), R(-1.6, -9.4), R(-4., -12)], C, 24, 2., 2, .06); g = T.grup - 1
    leke(T, [R(-7, -12), R(-7, 8), R(-7 + u * .3, 13), tp, R(-5 + u * .5, 15), R(-3.2, 4), R(-3.4, -12)], -1, g); cizik(T, R(3.4, 6), R(.6, 12), R(-3.4 + u * .5, 17), g=g); cizik(T, R(-2.6, 9.6), R(2.6, 8.4), d=-1, g=g); cizik(T, R(-4.6, 14.2), R(-.6, 13.2), d=-1, g=g); cizik(T, R(1.4, -5), R(1., -11), d=-1, g=g); cizik(T, R(5., -5.4), R(5.2, -10), d=-1, g=g)
    T.cokgen([R(-.6, .2), R(7.8, -.8), R(7.8, -4), R(4, -4.4), R(-.4, -3)], 'gece', 0, 26); yosun(T, [(*R(-5.4, 5), 10), (*R(-3.6, -1), 8), (*R(-1.4, 11), 5)], z=27, faz=f + 1, sal=1.6 + abs(f))
    s_ = p['sn']
    if s_ < 3: isik(T, R(.2, -1.6), R(7., -2.4), m='buz', t=max(0, 1 - s_), z=50); isik(T, R(2.2, -1.9), R(6.2, -2.3), m='buz', t=max(0, 3 - s_), z=51)
    if s_ == 0 and p['pr']: isik(T, R(1.4, -.9), R(6.6, -1.4), m='buz', t=2, z=50)
    for x, y, t in p['su']: T.nokta(x, y, 'ruh', t, 60, 1, 2)   # sıçrayan su
    return T
W = lambda **q: I(**q) | dict(ku=0, dm=1, pr=0, su=()) | {a: v for a, v in q.items() if a in ('ku', 'dm', 'pr', 'su')}
r0 = W(k=(0, 17), eg=9, e1=(15, 22), e2=(3, 16), on=(5, 0), ar=(-5, 0), sil=88, bas=2); H = {}
H['bekle'] = [r0 | dict(k=(0, 17 - d * .5), eg=9 + d * 1.4, e1=(15, 22 - d * .3), e2=(3, 16 - d), bas=2 + d * 2, fn=(9, 2, -9, -2)[i], dm=(1, 2, 3, 0)[i], ku=(0, 1, 2, 1)[i]) for i, d in enumerate((0, .8, 1.6, .8))]
H['yuru'] = [r0 | adim(f, hiz=5.4, kal=2.4, boy=16, sek=1.1) | dict(eg=14, e1=(16 + 2 * math.cos(f * 1.05), 22.5 + math.sin(f * 1.05)), e2=(4, 16), sil=86 + 6 * math.sin(f * 1.05 + .6), fn=20 * math.sin(f * 1.05 + 1), ku=-2 + 2 * math.sin(f * 2.1), dm=f % 3) for f in range(6)]
H |= tepki(r0, .92, vyukari=dict(e1=(13, 34), e2=(-14, 30), sil=60, fn=50, ku=5), vorta=dict(e1=(15, 21), e2=(11, 19), sil=70, fn=-40, ku=-5), vasagi=dict(e1=(17, 8), e2=(4, 4), sil=30, fn=20, ku=-6),
           havada=[dict(sil=100, fn=80, ku=8), dict(sil=130, fn=110, ku=8)], sersem=[dict(e1=(15, 13), sil=74, fn=6, ku=-4), dict(e1=(16, 12), sil=70, fn=-6, ku=-6)], acik=[dict(e1=(-6, 36), e2=(-17, 24), sil=132, fn=44, ku=8), dict(e1=(-11, 26), e2=(-15, 13), sil=160, fn=10, ku=4)],
           yerde=dict(sil=176, e1=(-22, 6), fn=0, ku=4, dm=0), cokus=[{}, dict(sil=30, dm=0, ku=-6), dict(sil=4, dm=0, ku=-4), dict(sil=0, dm=0, ku=-2)])
h = r0 | dict(k=(-4, 19), eg=-10, e1=(6, 44), e2=(-2, 40), sil=80, iki=-9, on=(6, 0), ar=(-8, 0), bas=-6, fn=-30, ku=4, dm=0); v = r0 | dict(k=(5, 13), eg=28, e1=(18, 22), sil=92, iki=8, on=(12, 0), ar=(-9, 0), ay=(0, -20), bas=-4, fn=46, ku=-6, dm=2, su=((14, 5, 2), (11, 9, 1), (24, 6, 2), (27, 10, 1), (30, 4, 0), (8, 4, 0), (21, 12, 1)))
H['dalga'] = vur(r0, h, v, v | dict(eg=24, bas=2, fn=-34, su=((8, 12, 1), (30, 13, 1), (33, 7, 0), (5, 6, 0))), dict(k=(-5, 19), e1=(5, 46), fn=-18, ku=5, pr=1)); H['dalga'][5]['su'] = (); H['dalga'][5]['iki'] = 0
h = r0 | dict(k=(-2, 18.6), eg=-10, e1=(14, 44), e2=(-11, 43), sil=96, bas=-20, fn=14, ku=6, dm=1); H['dua'] = [ara(r0, h, .5), h, h | dict(k=(-2, 19.2), e1=(15, 46), e2=(-12, 45), bas=-26, fn=-14, pr=1, dm=2), h | dict(k=(-1, 19.6), e1=(18, 45), e2=(-16, 45), sil=84, bas=-30, fn=26, pr=1, dm=3, ku=8), h | dict(k=(1, 16.6), eg=8, e1=(18, 36), e2=(-12, 36), sil=70, bas=-8, fn=-30, ku=-3), ara(h, r0, .7)]
TUR['rahip'] = (rahip, H, ('havada',))
# --- Buz Şövalyesi: omzu ve miğferi kristal kaplı zırhlı; önünde buzdan uzun levha, elinde uzun kılıç; miğferde V biçimli buz ışığı
def buzsov(p):
    T = Tuval(230, 150, 96, 28); k = p['k']; e = p['eg']; G = yerel(k, -e); M = 'demir'
    n = bacaklar(T, p, 9.4, 3.5, M, M, M, 2.8, -1, 5.2, 2.7)
    for (a, d, b), z in zip(n, (8, 0)): kristal(T, lerp(d, a, .1), aci(a, d) + 150, 5, 2.2, z); T.elips(d, 3., 3., M, z - .5, kay=.1)
    kumas(T, kiv_cizgi(G(-4, 14), p['bz'], 5, 4.6, p['kiv']), [8, 10, 11, 11.5, 11, 10], 'islak', -8, (0, 1, 2, 1), ((.12, 6), (.4, 3), (.66, 7), (.92, 4)))   # donmuş yarım pelerin
    o1, o2 = G(3.4, 13), G(-3, 13.6); d2, h2 = uzuv(T, o2, p['e2'], 9.4, 9.4, (3.7, 3.2, 3.), M, -5, -4); S = sap(h2, p['sil'], p['ag'])
    # uzun kılıç
    T.kapsul(S(-6), S(4), 1.2, 1.2, 'deri', -2); T.elips(S(-6.6), 1.7, 1.7, M, -1.6); T.cokgen([S(4, -1.9), S(33, -1.6), S(38.6, 0), S(33, 1.7), S(4, 1.9)], 'celik', 1, 0, False); T.cokgen([S(4, -1.9), S(33, -1.6), S(38.6, 0), S(4, 0)], 'celik', 2 if p['ag'] > 0 else 1, .1); T.kapsul(S(4.4, -4.6), S(4.4, 4.6), 1.3, 1.3, M, 1, kay=.1); T.kapsul(S(8, .4), S(19, .4), .5, .4, 'buz', 1.4)
    T.elips(h2, 3., 2.8, M, 1.6)
    # gövde zırhı
    T.kapsul(G(0, 0), G(0, 5), 5.4, 5.2, 'islak', 0); kumas(T, etek(G, 1.4, 1, 14, e, 3, p['fn'] * .1), [8, 9, 9.4, 9], 'islak', 6, (1, 2, 1, 0), ((.12, 4), (.45, 2), (.8, 5)))
    for i in range(3): T.kapsul(G(-6.4 + i * .3, 1.6 - i * 2.3), G(6.4 + i * .2, .8 - i * 2.3), 1.7, 1.7, M, 6.6 - i * .2)   # etek lameleri
    plaka(T, [G(-6.4, 3), G(5.6, 2.4), G(8., 8.4), G(6.6, 14.4), G(2, 16.4), G(-5, 16), G(-7.4, 9)], M, 7, 2.4, 1, .06); g = T.grup - 1; cizik(T, G(4.6, 15), G(6, 8.6), G(4, 3), d=1, g=g); cizik(T, G(-6, 7), G(6.8, 6), g=g); leke(T, [G(-7, 12), G(-3, 13.6), G(-4, 5), G(-7, 6)], -1, g)
    # miğfer ve kristal taç
    R = yerel(G(2.4, 21.4), -e * .5 - p['bas'])
    for x, y, a, b, w in ((-4.6, 4, 134, 10, 2.2), (-2, 6, 112, 14, 2.6), (1.6, 6.6, 92, 10, 2.1), (4.4, 5.4, 66, 6, 1.7)): kristal(T, R(x, y), a + aci(R(0, 0), R(1, 0)), b, w, 11)
    T.kapsul(G(1.4, 15), R(0, -4), 3.8, 4., M, 8); plaka(T, [R(-6, -5), R(3, -7), R(6.8, -4.4), R(7.6, 1.4), R(5.6, 6.2), R(.4, 7.8), R(-5, 6.2), R(-6.8, .6)], M, 16, 2.4, 1, .1); g = T.grup - 1; cizik(T, R(-6, -1.6), R(.6, -2.4), g=g); T.nokta(*R(-3, 1), 'celik', 3, 30); T.nokta(*R(-2.4, -4), 'celik', 3, 30)
    T.cokgen([R(-.2, 4.2), R(4.4, -3.8), R(8, 2.4), R(8, 4.6), R(4.4, .6), R(1.6, 5)], 'gece', 0, 24); q = p['sn']
    if q < 3: isik(T, R(1., 3.6), R(4.4, -1.8), m='buz', t=3 - q, z=40); isik(T, R(4.4, -1.8), R(7.2, 2.6), m='buz', t=max(0, 3 - q), z=40); isik(T, R(2., 3.6), R(4.4, -.6), m='buz', t=max(0, 1 - q), z=39)
    # ön omuz: kristal kümesi, kol, buz levha
    for x, y, a, b, w in ((-4, 2, 146, 9, 2.3), (-1.4, 3.4, 118, 13, 2.8), (1.8, 3, 88, 8, 2.1)): kristal(T, top(o1, (x, y)), a - e * .5, b, w, 18)
    d1, h = uzuv(T, o1, p['e1'], 9.4, 9.4, (3.9, 3.3, 3.1), M, 17, 19); T.elips(top(o1, (-.6, 1.6)), 5.6, 4.4, M, 19, -14 - e * .6, .08); T.elips(top(o1, (0, -.6)), 5., 3., M, 18.6, -14 - e * .6)
    K = yerel(h, p['don']); v = [(-4.4, -18), (1.6, -20.4), (5.4, -15), (6.4, -1), (5.2, 11), (6.6, 16.4), (2, 22), (-1.2, 17.6), (-4, 19.6), (-6, 8), (-5.2, -8)]
    plaka(T, [K(*x) for x in v], 'buz', 24, 1.8, 1, .1); g = T.grup - 1; cizgi(T, K(5.8, -17), K(6.8, -1), K(5.6, 11), K(7, 17), m='buz', t=0, z=23.6, kal=2)
    leke(T, [K(-5.4, 8), K(-1.4, 3), K(1.8, 22), K(-1, 18), K(-4, 20)], 1, g); leke(T, [K(-1.4, 3), K(6, -1), K(5, 11), K(1.8, 22)], 0, g); leke(T, [K(-5, -8), K(-1.4, 3), K(1.4, -21), K(-4, -19)], -1, g); cizik(T, K(-5, 9), K(-1.4, 3), K(6, -1), d=2, g=g); cizik(T, K(-1.4, 3), K(1.4, -22), d=2, g=g); cizik(T, K(-1.4, 3), K(1.8, 21), d=1, g=g); cizik(T, K(3, 9), K(4, 5), d=2, g=g); cizik(T, K(2, -9), K(3.6, -14), d=2, g=g); cizik(T, K(-3.6, 13), K(-2.6, 16), d=2, g=g)
    for x in (-2.6, 1.6, 4.): kristal(T, K(x, -17 - (x == 1.6) * 2), p['don'] - 90, 4.6, 1.2, 25)   # sarkıtlar
    return T
E_ = lambda **q: I(**q) | dict(kiv=-4) | {a: v for a, v in q.items() if a == 'kiv'}
b0 = E_(k=(0, 18.6), eg=5, e1=(14.4, 20.4), e2=(-9, 21), on=(7, 0), ar=(-7, 0), sil=-151, ag=-1, bz=-104); H = {}
H['bekle'] = [b0 | dict(k=(0, 18.6 - d * .6), eg=5 + d, e1=(14.4, 20.4 - d * .3), e2=(-9, 21 - d * .5), sil=-151 - 1.4 * d, bas=d * 2, bz=-104 + 3 * d, fn=(3, 0, -3, 0)[i]) for i, d in enumerate((0, .8, 1.5, .8))]
H['yuru'] = [b0 | adim(f, hiz=6.6, kal=3.4, boy=17.8, sek=1.2) | dict(eg=9, e1=(15, 21 + math.sin(f * 2.1) * .7), e2=(-9 - 2 * math.cos(f * 1.05), 21), sil=-154 + 5 * math.cos(f * 1.05), bz=-122 + 7 * math.sin(f * 2.1), fn=10 * math.sin(f * 1.05)) for f in range(6)]
H |= tepki(b0, .97, vyukari=dict(e1=(12, 34), don=46, e2=(-17, 30), sil=150, eg=-26), vorta=dict(k=(-5, 16.4), eg=20, e1=(11.4, 21.4), don=8, e2=(-12, 19), sil=-158, bas=10), vasagi=dict(e1=(16, 14), don=-46, e2=(-8, 6), sil=-172),
           havada=[dict(e1=(-2, 37), don=84, e2=(-24, 24), sil=170), dict(e1=(-8, 32), don=112, e2=(-25, 12), sil=190)], sersem=[dict(e1=(14, 17), don=-26, e2=(-5, 8), sil=-28), dict(e1=(15, 16), don=-32, e2=(-4, 7), sil=-22)], yerde=dict(e1=(-10, 9), don=82, e2=(-22, 4), sil=180),
           acik=[dict(e1=(-6, 36), don=62, e2=(-19, 27), sil=140, eg=-24, bz=-60), dict(e1=(-9, 27), don=84, e2=(-18, 16), sil=172, eg=-14, bz=-78)], cokus=[{}, dict(e1=(16, 9), don=-62, e2=(-2, 3), sil=-4), dict(e1=(20, 5), don=-84, e2=(4, 3), sil=0), dict(e1=(21, 4), don=-88, e2=(4, 2.4), sil=0)])
kh = b0 | dict(k=(-5, 18), eg=-10, e1=(8, 20.6), e2=(-9, 38), sil=-234, ag=1, don=8, on=(8, 0), ar=(-10, 0), bz=-84, bas=4); kv = b0 | dict(k=(9, 14.4), eg=34, e1=(0, 19), don=24, e2=(21, 22), sil=-8, ag=1, on=(18, 0), ar=(-11, 0), ay=(0, -24), bas=-14, bz=176)
H['kilic'] = vur(b0 | dict(ag=1), kh, kv, kv | dict(k=(9, 13.8), eg=42, e2=(16, 10), sil=-34, bz=160), dict(k=(-6, 17.4), sil=-226, e2=(-10, 38))); H['kilic'][5] |= dict(e2=(9, 21), sil=-26, k=(4, 17))
sh = b0 | dict(k=(-7, 15.6), eg=4, e1=(6, 16.4), don=6, e2=(-15, 39), sil=-2, ag=1, on=(6, 0), ar=(-13, 0), bz=-90, bas=-2); sv = b0 | dict(k=(12, 14), eg=36, e1=(2, 20), don=20, e2=(33, 23), sil=0, ag=1, on=(22, 0), ar=(-12, 0), ay=(0, -28), bas=-18, bz=178)
H['sapla'] = vur(b0 | dict(sil=-20, ag=1), sh, sv, sv | dict(k=(11, 14.4), eg=30, e2=(28, 22), sil=-3, bz=166), dict(k=(-8.4, 15), e2=(-18, 39.4), sil=1, bas=-5)); H['sapla'][5] |= dict(e2=(10, 21), sil=-24)
ch = b0 | dict(k=(-5, 20.4), eg=-15, e1=(0, 49), don=64, e2=(-10, 44), sil=-164, ag=1, on=(8, 1.4), ar=(-10, 0), ay=(18, 0), bas=8, bz=-70); cv = b0 | dict(k=(11, 13), eg=44, e1=(34, 11), don=-78, e2=(-5, 18), sil=-192, ag=1, on=(20, 0), ar=(-12, 0), ay=(0, -28), bas=-16, bz=168)
H['cakma'] = vur(b0 | dict(ag=1), ch, cv, cv | dict(k=(11, 12), e1=(33, 8.4), don=-84, bz=150), dict(k=(-6, 21), e1=(-2, 50), don=74))
TUR['buzsov'] = (buzsov, H, ('havada',))
# --- Zıpkıncı: geniş kenarlı yıpranmış şapka, omza sarılı halat, kendi boyunda zıpkın, sırtta yedekleri; şapka gölgesinde tek göz ışığı
def zipkinci(p):
    T = Tuval(230, 140, 92, 28); k = p['k']; e = p['eg']; G = yerel(k, -e); C = 'curuk'
    def zp(S, z, a=-24, b=22, kay=0., u=1.):   # zıpkın: sap, demir boyun, çift kancalı uç
        U = lambda x, y=0: S(b + x * u, y * u); T.kapsul(S(a), S(b), 1.05, 1.05, 'ahsap', z, kay=kay); T.kapsul(U(-4), U(6), 1., .9, 'celik', z + .4, kay=kay); T.cokgen([U(4, -1), U(6, -3.8), U(14, 0), U(6, 3.8), U(4, 1)], 'celik', 2 if kay >= 0 else 1, z + .6); cizik(T, U(5, .6), U(13, .2), d=-1); T.cokgen([U(7, -2.6), U(2, -4.6), U(5, -1)], 'celik', 1 if kay < 0 else 2, z + .5); T.cokgen([U(7, 2.6), U(2, 4.6), U(5, 1)], 'celik', 1, z + .5)
        T.kapsul(U(-5, -1), U(-5, 1), 1.2, 1.2, 'saman', z + .7, kay=kay)
    for i, (x, a, b) in enumerate(((-7.4, 25, 17), (-3.4, 5, 20))[:p['ok']]): zp(sap(G(x, 8), 90 + a - e), -12 - i, -13, b, -.3, .72)   # sırttaki yedekler
    bacaklar(T, p, 9.6, 3., 'siyah', None, 'deri', 2.3, -1, 5, 2.6)
    o1, o2 = G(3, 13), G(-2.6, 13.6); S = sap(p['e1'], p['sil'], p['ag']); h2 = S(p['iki']) if p['iki'] else p['e2']
    d2, h2 = uzuv(T, o2, h2, 9.6, 9.6, (3., 2.7, 2.8), C, -6, 9 if p['iki'] else -3); T.elips(h2, 2.4, 2.2, 'deri', 15 if p['iki'] else -1)
    # uzun muşamba ceket: etekleri rüzgârda
    kumas(T, etek(G, -3.4, 5, 17, e, 4, p['fn'] * .14 - 3), [9, 10.5, 11.5, 12, 11.5], C, -1.4, (0, 1, 2, 1), ((.12, 4), (.4, 2), (.68, 5), (.93, 2)))
    T.kapsul(G(0, 0), G(0, 12), 4.8, 6., C, 0); kumas(T, etek(G, 2.4, 4, 12.4, e, 3, p['fn'] * .1), [8.6, 9.6, 10, 9.4], C, 5, (1, 2, 1, 0), ((.12, 3), (.45, 1), (.8, 4))); T.kapsul(G(-4.8, 3), G(5.4, 2.4), 1.4, 1.4, 'deri', 8); T.nokta(*G(3.6, 3.4), 'celik', 2, 20, 2, 2)
    # omuzdan bele çapraz halat kangalı
    for i, (w, z) in enumerate(((0, 9.4), (2., 9.8), (4., 9.4))): l = [G(-6 + w * .5, 12.4 + w * .4), G(-1 + w * .6, 8. + w * .3), G(4.6 + w * .4, 4 + w * .7)]; [T.kapsul(l[j], l[j + 1], 1.15, 1.15, 'saman', z, kay=-.05) for j in (0, 1)]
    g = T.grup - 6
    for i in range(7): c = lerp(G(-5, 13), G(6.6, 5.4), (i + .5) / 7); cizik(T, top(c, (-1.6, -2.6)), top(c, (1., 2.4)), g=g)
    if p['el']: zp(S, 13)
    d1, h = uzuv(T, o1, p['e1'], 9.6, 9.6, (3.3, 2.9, 3.), C, 11, 16); T.kapsul(lerp(d1, h, .7), lerp(d1, h, .92), 3.1, 3.2, 'deri', 17); T.elips(h, 2.5, 2.4, 'deri', 19)
    if not p['el']: a = aci(d1, h); [T.kapsul(top(h, yon(a + j, 1.6)), top(h, yon(a + j * 1.2, 5)), .9, .6, 'deri', 19.5) for j in (-30, 0, 30)]
    # baş: kalkık yaka, geniş kenarlı delik şapka
    b = G(2.4, 19.4); R = yerel(b, -e * .5 - p['bas']); T.elips(R(.2, -.6), 5., 5.4, 'gece', 12); T.cokgen([R(-5.6, -8), R(-6.2, -.4), R(-3, -2.6), R(1, -5.4), R(6., -2.6), R(6.4, -7.4), R(2, -10)], C, 1, 17); cizgi(T, R(-6, -.6), R(-3, -2.8), R(1, -5.6), R(5.8, -2.8), m=C, t=3, z=17.5)
    for x0, y0, x1, y1 in ((-2, -6.6, -4.6, -13), (1.4, -7, .8, -12.4)): T.kapsul(R(x0, y0), R(x1, y1), 1.1, .6, 'saman', 17.8, kay=-.1)   # örgülü sakal
    w = p['sp']; T.cokgen([R(-14.4, 1.4 + w), R(-9, 3.8), R(9, 2.6), R(15, -1.6 - w * .6), R(11.4, -1.8 - w * .5), R(5.4, .2), R(-6, .8), R(-9.6, -.4 + w), R(-11.4, 1 + w)], 'deri', 1, 26); g = T.grup - 1; cizgi(T, R(-14, 1.8 + w), R(-9, 4), R(9, 2.8), R(14.4, -1.2 - w * .6), m='deri', t=3, z=26.4); cizik(T, R(-9, 1.4), R(8, .8), g=g)
    plaka(T, [R(-6, 2.8), R(6.4, 2), R(4.8, 8.4), R(1.6, 9.6), R(-1, 8.4), R(-4.4, 9)], 'deri', 25, 1.8, 1, .1); T.kapsul(R(-5.8, 3.8), R(6., 3.), 1.1, 1.1, 'saman', 27); T.cokgen([R(-8.6, 2.6), R(-7, 3.2), R(-7.4, 1.2)], 'gece', 0, 27)
    q = p['sn']; c = R(3.6, -1.4)
    if q < 3: T.nokta(c[0] - .5, c[1] + .5, 'saman', 3 - q, 60, 2, 2 if not q else 1); isik(T, R(5.6, -1.8), R(6.4, -2), m='saman', t=max(0, 1 - q), z=59); T.nokta(c[0] - 1.6, c[1] + .4, 'saman', max(0, 1 - q), 58)
    return T
N_ = lambda **q: I(**q) | dict(el=1, ok=2, sp=0) | {a: v for a, v in q.items() if a in ('el', 'ok', 'sp')}
n0 = N_(k=(0, 19), eg=6, e1=(13, 24.4), e2=(1, 15), on=(6, 0), ar=(-6, 0), sil=84); H = {}
H['bekle'] = [n0 | dict(k=(0, 19 - d * .5), eg=6 + d, e1=(13, 24.4 - d * .2), e2=(1, 15 - d), bas=d * 2.4, fn=(-6, 4, 12, 2)[i], sp=(0, .5, 1, .4)[i]) for i, d in enumerate((0, .8, 1.5, .8))]
H['yuru'] = [n0 | adim(f, hiz=7.6, kal=3.8, boy=18, sek=1.2) | dict(eg=12, e1=(13 + 1.4 * math.cos(f * 1.05), 21.6), e2=(3 - 5 * math.cos(f * 1.05), 16), sil=62 + 4 * math.sin(f * 1.05), iki=0, fn=-28 + 14 * math.sin(f * 2.1), sp=.8 * math.sin(f * 2.1)) for f in range(6)]
H |= tepki(n0, 1., vyukari=dict(e1=(11, 36), sil=52, sp=3, fn=30, bas=-30), vorta=dict(e1=(14, 21), sil=74, sp=-2, fn=40), vasagi=dict(e1=(17, 7), sil=16, sp=-2, fn=-20), havada=[dict(sil=120, sp=4, fn=50), dict(sil=146, sp=4, fn=80)], sersem=[dict(e1=(14, 12), sil=80, sp=-1, bas=30, fn=6), dict(e1=(15, 11), sil=76, sp=-2, bas=38, fn=-4)],
           acik=[dict(e1=(-6, 38), sil=128, sp=4, fn=34), dict(e1=(-13, 27), sil=166, sp=2, fn=20)], yerde=dict(sil=178, e1=(-24, 4), sp=2), cokus=[{}, dict(sil=24, sp=-2), dict(sil=2, sp=-1), dict(sil=0, sp=0)])
fh = n0 | dict(k=(-6, 17), eg=-16, e1=(-9, 39), e2=(15, 31), sil=6, on=(9, 0), ar=(-11, 0), ay=(16, 0), bas=8, fn=-20, sp=1); fv = n0 | dict(k=(10, 15), eg=32, e1=(37, 31), e2=(-9, 19), sil=-6, el=0, on=(19, 0), ar=(-11, 0), ay=(0, -26), bas=-14, fn=-50, sp=-2)
H['firlat'] = [ara(n0, fh, .6) | dict(sil=52, e1=(2, 38)), fh, fh | dict(k=(-7.4, 16.4), e1=(-12, 38), sil=9, eg=-20, fn=-30), fv, fv | dict(k=(9, 14.6), eg=38, e1=(33, 17), fn=-66, sp=-3), n0 | dict(k=(3, 17), eg=10, e1=(-1, 36), sil=106, e2=(9, 18), on=(11, 0), ar=(-8, 0), ok=1, fn=10)]
dh = n0 | dict(k=(-6, 16.6), eg=2, e1=(-7, 21), sil=2, iki=15, on=(7, 0), ar=(-12, 0), ay=(8, 0), bas=2, fn=-14); dv = n0 | dict(k=(9, 15), eg=30, e1=(35, 24.6), sil=-3, iki=-14, on=(18, 0), ar=(-11, 0), ay=(0, -24), bas=-14, fn=-46, sp=-2)
H['durt'] = vur(n0, dh, dv, dv | dict(k=(8, 15.4), eg=24, e1=(29, 23.4), fn=-30), dict(k=(-7.2, 16), e1=(-9, 20.6))); H['durt'][0] |= dict(sil=30, e1=(4, 20)); H['durt'][5] |= dict(sil=34)
TUR['zipkinci'] = (zipkinci, H, ('havada',))
# --- Çan Taşıyan: üstü dev çatlak bronz çanın içinde; yalnız bacaklar, kollar ve çatlaktan bakan tek göz görünür. Elinde çan tokmağı. Ağır.
def cantas(p):
    T = Tuval(240, 160, 100, 30); k = p['k']; e = p['eg']; G = yerel(k, -e); C = 'curuk'
    n = bacaklar(T, p, 8.4, 4., C, C, 'deri', 4., -1, 5.2, 3.)
    for (a, d, b), kay in zip(n, (0, 0)): T.kapsul(lerp(d, b, .15), lerp(d, b, .8), 3.7, 3.3, 'bez', 4 if a is n[0][0] else -4); sargi(T, lerp(d, b, .15), lerp(d, b, .8), 4, 3)
    B = yerel(top(G(0, 3.6), p['co']), -e * .5 + p['cs']); o1, o2 = B(7.4, 18), B(-6, 18.6); S = sap(p['e1'], p['sil'], p['ag']); h2 = S(p['iki']) if p['iki'] else p['e2']
    d2, h2 = uzuv(T, o2, h2, 10.6, 10.6, (4., 3.4, 3.2), C, -7, 9 if p['iki'] else -5); T.kapsul(lerp(d2, h2, .3), lerp(d2, h2, .86), 3.5, 3.4, 'bez', 9.3 if p['iki'] else -4.6); sargi(T, lerp(d2, h2, .3), lerp(d2, h2, .86), 4, 3); T.elips(h2, 3.1, 2.9, C, 14 if p['iki'] else -3)
    T.kapsul(k, G(0, 6), 5.4, 6., 'bez', -1); w = kiv_cizgi(B(0, 1), -90 + p['fn'], 3, 2.8)
    if w[-1][1] > 2: T.kapsul(w[0], w[-1], .8, .9, 'demir', 6); T.elips(w[-1], 2.8, 3.1, 'demir', 7)   # çan dili
    # çan
    for x in (-3.2, 3.2): halka(T, B(x, 34), 3., 3.4, 1.7, 'tunc', -1, aci(B(0, 0), B(1, 0)))
    halka(T, B(0, 35.6), 3.4, 3.8, 1.9, 'tunc', 1, aci(B(0, 0), B(1, 0)))
    v = [(-17, 0), (17, 0), (16.6, 2.6), (13.4, 6.4), (11.6, 13), (10.9, 22), (9., 28.4), (4.4, 32.4), (-4.4, 32.4), (-9, 28.4), (-10.9, 22), (-11.6, 13), (-13.4, 6.4), (-16.6, 2.6)]
    plaka(T, [B(*x) for x in v], 'tunc', 10, 4.6, 2, -.02, .86); g = T.grup - 1
    leke(T, [B(-17, -1), B(-13.4, 6.4), B(-11.4, 22), B(-6, 32), B(-5, 20), B(-6.6, 8), B(-9, -1)], -1, g); leke(T, [B(4.6, 30), B(7.6, 26), B(8.6, 14), B(10.6, 6), B(7.4, 6), B(5.4, 14), B(4.6, 24)], 1, g)
    for y, x0, d in ((4.4, 15, 1), (3.4, 16, -1), (8.6, 12.6, 1), (7.6, 13, -1), (25.6, 10, 1), (24.6, 10.4, -1)): cizik(T, B(-x0, y), B(0, y - .7), B(x0, y), d=d, g=g)
    for x, y0, y1 in ((-8, 24, 15), (-5.4, 24, 19), (-2.4, 7.4, 3), (9, 24, 18), (-10, 7, 2), (12, 6.6, 3)): cizgi(T, B(x, y0), B(x * 1.04, y1), m=C, t=1 if x < 0 else 2, z=10.4)   # küf akıntısı
    c = p['ct']; T.cokgen([B(7.4, -.4), B(4.4 - c, -.4), B(2.6 - c, 5.4), B(4.4 - c, 8.4), B(.4 - c, 13), B(-1.4 - c, 17.6), B(.8, 21.6), B(1.4, 26), B(2.6, 21.4), B(6.4 + c, 18), B(5.4 + c, 13), B(7.6 + c, 8.6), B(5.6 + c, 5)], 'gece', 0, 11)
    q = p['sn']; o = B(2.6 + p['gx'], 16.6)
    if q < 3:
        y = np.hypot((T.X - o[0]) / 3.3, (T.Y - o[1]) / (2.5 - q * .7)); el(T, y < 1, 'ruh', max(0, 1 - q), 40); el(T, y < .78, 'ruh', 3 - q, 41); T.nokta(o[0] + .6 + p['gx'], o[1] + 1, 'gece', 0, 60, 1, 2)
    cizik(T, B(-1.4 - c, 17.6), B(-4.6, 19), B(-6, 22.6), d=-2, g=g); cizik(T, B(6.4 + c, 18), B(8.4, 20), B(8, 23), d=-2, g=g); cizik(T, B(2.6 - c, 5.4), B(-1, 7), d=-2, g=g)
    # tokmak
    T.kapsul(S(-9), S(18), 1.5, 1.5, 'ahsap', 15); T.kapsul(S(22, -7), S(22, 7), 5.4, 5.4, 'tas', 16); g = T.grup - 1; cizik(T, S(18, -4), S(27, -4), g=g); cizik(T, S(18, 4), S(27, 4), g=g); T.kapsul(S(17, -1.4), S(17, 1.4), 1.9, 1.9, 'demir', 17); [T.kapsul(S(17.6, y), S(26.6, y), .9, .9, 'demir', 21) for y in (-9.4, 9.4)]
    T.elips(o1, 4.6, 4.8, 'gece', 11.5); d1, h = uzuv(T, o1, p['e1'], 10.6, 10.6, (4.2, 3.6, 3.4), C, 17, 19); T.kapsul(lerp(d1, h, .26), lerp(d1, h, .86), 3.8, 3.7, 'bez', 20); sargi(T, lerp(d1, h, .26), lerp(d1, h, .86), 4.2, 3); T.elips(h, 3.3, 3.1, C, 22)
    if p['ti']:   # tınlama yayları
        for r, t in ((20, 3), (24, 1)):
            for a in (150, 24): isik(T, *[B(r * math.cos(math.radians(a + j)), 17 + r * math.sin(math.radians(a + j))) for j in (-16, -8, 0, 8, 16)], m='altin', t=t, z=-20)
    return T
U_ = lambda **q: I(**q) | dict(cs=0, co=(0, 0), ct=0, gx=0, ti=0) | {a: v for a, v in q.items() if a in ('cs', 'co', 'ct', 'gx', 'ti')}
m0 = U_(k=(0, 17), eg=8, e1=(20, 27.4), e2=(-11, 18), on=(7, 0), ar=(-7, 0), sil=-78); H = {}
H['bekle'] = [m0 | dict(k=(0, 17 - d * .5), eg=8 + d, e1=(20, 27.4 - d * .2), e2=(-11, 18 - d * .5), cs=(0, 1.4, 0, -1.4)[i], fn=(14, 0, -14, 0)[i], gx=(0, .8, 0, -.8)[i]) for i, d in enumerate((0, .8, 1.5, .8))]
H['yuru'] = [m0 | adim(f, hiz=6, kal=3, boy=16, sek=1.4) | dict(eg=10, e1=(20 + 2 * math.cos(f * 1.05), 27.4), e2=(-11 - 3 * math.cos(f * 1.05), 18), sil=-66 + 8 * math.cos(f * 1.05), cs=5 * math.sin(f * 1.05), co=(0, .8 * math.sin(f * 2.1)), fn=-26 * math.sin(f * 1.05 + .5)) for f in range(6)]
H |= tepki(m0, .9, vyukari=dict(k=(-3, 16.6), eg=-14, cs=14, co=(-1, 2), e1=(17, 38), e2=(-20, 32), sil=70, fn=50), vorta=dict(k=(-5, 15), eg=16, cs=-12, co=(-2, 0), e1=(17, 22), e2=(6, 20), sil=60, fn=-50, gx=-1), vasagi=dict(k=(0, 13), eg=6, cs=-4, co=(0, -7), e1=(22, 8), e2=(-17, 9), sil=-10, fn=0, on=(8, 0), ar=(-9, 0)),
           havada=[dict(k=(4, 18), eg=-40, cs=24, co=(0, 0), e1=(-2, 40), e2=(-24, 28), sil=120, fn=70), dict(k=(9, 17), eg=-62, cs=40, co=(0, 2), e1=(-10, 36), e2=(-24, 12), sil=150, fn=110)], sersem=[dict(k=(0, 14.4), eg=14, cs=-10, co=(1, -2), e1=(19, 9), e2=(-8, 7), sil=-24, fn=10, gx=1), dict(k=(1, 13.8), eg=16, cs=-16, co=(2, -2.4), e1=(20, 8), e2=(-7, 6), sil=-20, fn=-10, gx=-1)],
           acik=[dict(k=(-5, 16), eg=-14, cs=20, co=(-2, 1), e1=(-10, 41), e2=(-25, 26), sil=140, fn=60, ct=1.4), dict(k=(-4, 14.6), eg=-6, cs=9, co=(-1, 0), e1=(-17, 27), e2=(-22, 13), sil=186, fn=-40, ct=1)], yerde=dict(k=(15, 13), eg=-70, cs=60, co=(1, 3), e1=(-6, 5), e2=(-24, 6), sil=178, fn=120, on=(29, 15), ar=(31, 6), ay=(70, 40)),
           olum=[dict(cs=26, ct=.6), dict(cs=48, ct=1), dict(ct=1.4), dict(ct=2.2, on=(32, 7), ar=(33, 1), ay=(20, 10), e1=(-7, 4))], cokus=[{}, dict(k=(0, 12), eg=6, cs=-8, co=(0, -8), e1=(22, 5), e2=(-17, 5), sil=-4, on=(8, 0), ar=(-8, 0), ay=(0, 0), ct=.6), dict(k=(0, 9), eg=2, cs=3, co=(0, -11.6), e1=(23, 4.4), e2=(-20, 3), sil=0, on=(8, 0), ar=(-8, 0), ay=(0, 0), ct=1.2), dict(k=(0, 8), eg=0, cs=0, co=(0, -11.8), e1=(23, 4), e2=(-21, 2.6), sil=0, on=(8, 0), ar=(-8, 0), ay=(0, 0), ct=1.6)])
ch = m0 | dict(k=(-3, 17.4), eg=0, cs=-4, e1=(25, 39), sil=48, e2=(-17, 24), fn=20, gx=1); cv = m0 | dict(k=(0, 15.6), eg=8, cs=15, co=(-3, 1), e1=(27, 27), sil=134, e2=(-19, 30), fn=64, on=(9, 0), ar=(-9, 0), ti=1, gx=-1)
H['can'] = [ara(m0, ch, .55) | dict(sil=0), ch, ch | dict(k=(-4, 17.8), e1=(26, 41), sil=40, cs=-7, fn=-10), cv, cv | dict(cs=-11, co=(2, 0), e1=(28, 32), sil=66, e2=(-17, 20), fn=-64, gx=1), m0 | dict(k=(0, 16), cs=6, e1=(23, 26), sil=-20, fn=40, ti=0)]
sh = m0 | dict(k=(-7, 15.4), eg=-2, cs=8, co=(-1, 0), e1=(-19, 24), sil=-176, e2=(14, 27), on=(6, 0), ar=(-11, 0), fn=-36, gx=1); sv = m0 | dict(k=(10, 14.4), eg=20, cs=-10, co=(2, 0), e1=(38, 23), sil=4, e2=(-9, 16), on=(17, 0), ar=(-9, 0), ay=(0, -20), fn=50, gx=1)
H['savur'] = vur(m0, sh, sv, sv | dict(k=(9, 15.4), eg=10, cs=8, e1=(32, 36), sil=52, fn=-40), dict(k=(-8.4, 15), e1=(-21, 24.6), sil=-170, cs=11, fn=-20))
TUR['cantas'] = (cantas, H, ('havada',))
# ============ UÇURUM ============
# --- Karga: kemik gaga-maske, dağınık tüyler, iki yana açılan kanat; göz = maskede eğik kor yarık. Kök gövdenin altı.
def KG(c=(0, 2), q=6, a1=118, a2=66, y=.85, bas=-8, ger=0, ku=0, pt=-120, tl=(), kb=1., sn=0): return dict(c=c, q=q, a1=a1, a2=a2, y=y, bas=bas, ger=ger, ku=ku, pt=pt, tl=tl, kb=kb, sn=sn)
def karga(p):
    T = Tuval(120, 110, 60, 44); q = p['q']; R = yerel(p['c'], q); Y = 'tuy'
    def tuy_(b, a, L, w, t, z, m=Y): u, n = yon(a), yon(a + 90, w); f = lambda x, s: (b[0] + u[0] * x + n[0] * s, b[1] + u[1] * x + n[1] * s); T.cokgen([f(-1, .7), f(L * .62, 1), f(L, .1), f(L * .7, -1), f(-1, -.7)], m, t, z, False)
    def kanat(o, a, boy, z, t):   # bilek + yelpaze: tüyler hep kuyruğa doğru açılır
        a = (a + q) % 360; d = ((180 + q - a + 180) % 360 - 180) * p['y']; w = top(o, yon(a, 7.4 * boy)); T.kapsul(o, w, 2.4, 1.7, Y, z + 1.5, kay=.04 * t)
        for i in range(7): u = i / 6; tuy_(lerp(w, o, u * .95), a - d * .1 + d * 1.1 * u + (5 if i % 2 else -4), (13.4, 14.4, 11.6, 12.6, 9.4, 10.4, 7.4)[i] * boy, 1.45, t + (i + 1) % 2, z - i * .1)
        T.grup += 1
        for i in range(4): u = i / 3; tuy_(lerp(w, o, u * .9), a + d * (u * .8 + .1), (5.4, 6.6, 5.4, 4.6)[i] * boy, 1.5, min(3, t + 1 + i % 2), z + .4 - i * .05)
        T.grup += 1
    kanat(R(1.6, 2), p['a2'], .94 * p['kb'], -8, 0)
    for i, (x, L) in enumerate(((-18, 9), (-6, 12), (6, 11), (17, 8))): tuy_(R(-5, .4), q + 180 + p['ku'] + x, L, 1.5, i % 2 + (i == 1), -2 - i * .1)   # kuyruk
    T.grup += 1
    for x, z in ((1.4, -1), (-1., 6)):   # pençeler
        o = R(x, -3); d = top(o, yon(q + p['pt'], 3.)); T.kapsul(o, d, 1.5, .7, Y, z); e = top(d, yon(q + p['pt'] + 34, 2.4)); T.kapsul(d, e, .6, .6, 'kemik', z + .4)
        for j in (-40, 0, 40): T.kapsul(e, top(e, yon(q + p['pt'] + 50 + j, 2.4)), .55, .3, 'kemik', z + .6)
    T.elips(R(0, 0), 6.6, 4.5, Y, 2, q + 10); T.elips(R(3.6, 1.4), 4.4, 4.2, Y, 2.6, q)
    for i, (x, y, a, L) in enumerate(((5.4, -1.6, -62, 5), (3.2, -2.4, -88, 5.4), (.4, -2.6, -112, 5), (-2.6, -2.2, -140, 5))): tuy_(R(x, y), q + a - 52 * (p['y'] < .35), L, 1.3, 1 + i % 2, 6.4 - i * .1)   # göğüste kabarık tüy; dalışta yatar
    T.grup += 1; kanat(R(-.8, 2.6), p['a1'], p['kb'], 8, 1)
    H_ = yerel(R(6., 4.4), q + p['bas']); b = aci(H_(0, 0), H_(1, 0)); T.elips(H_(0, 0), 3.7, 3.5, Y, 9, b)
    for i, (a, L) in enumerate(((128, 5.4), (152, 7), (176, 6), (204, 5))): tuy_(H_(-1.4, .8), b + a, L, 1.2, 1 + i % 2, 8.6 + i * .05)   # ense tüyleri
    T.grup += 1; J = yerel(H_(.6, -1.6), b - p['ger']); T.cokgen([J(-.4, .6), J(7.6, -.2), J(8.6, -1.1), J(3.4, -1.8), J(.2, -1.4)], 'kemik', 1, 12)
    if p['ger'] > 8: T.cokgen([H_(.4, -1), H_(7, -1.4), J(6, .2), J(0, .4)], 'gece', 0, 11.6)
    plaka(T, [H_(-1.4, 2.6), H_(.8, 3.8), H_(3.4, 3.2), H_(8.4, 1.), H_(11.4, -1.4), H_(12., -3.4), H_(9., -2.2), H_(4., -1.8), H_(.4, -2.6), H_(-1.4, -1)], 'kemik', 13, 1.3, 2, .08); g = T.grup - 1
    cizik(T, H_(4.4, 1.6), H_(8.6, -.4), g=g); cizik(T, H_(.2, 3.4), H_(.8, 2.4), g=g); T.cokgen([H_(-.4, 1.8), H_(1.8, 1.9), H_(4.2, -.4), H_(2., -.8), H_(.2, .2)], 'gece', 0, 20); s_ = p['sn']
    if s_ < 3: isik(T, H_(.6, 1.2), H_(3.4, -.2), m='kor', t=max(0, 2 - s_), z=30); T.nokta(*top(H_(1.6, .7), (0, .4)), 'kor', max(0, 3 - s_), 31)
    for x, y, a in p['tl']: tuy_((x, y), a, 5, 1.1, 2, 40); T.grup += 1   # kopan tüyler
    return T
v0 = KG(); H = {}
H['bekle'] = [v0 | dict(c=(0, 2 + (0, .7, 1.4, .6)[i]), a1=(116, 168, 236, 188)[i], a2=(66, 24, -50, -10)[i], y=(.85, .7, .8, .55)[i], q=6 + (0, 2, 3, 1)[i], ku=(0, 4, 8, 3)[i], bas=-8 + (0, -2, -4, -1)[i]) for i in range(4)]
H['yuru'] = [KG((1, 2 + (0, -.6, .6, 1.6, 1.4, .7)[f]), -8 + (0, 2, 4, 2, 0, -1)[f], (112, 146, 206, 248, 214, 160)[f], (72, 40, -20, -66, -28, 30)[f], (.8, .75, .75, .85, .5, .55)[f], 2, 0, (0, 4, 8, 6, 2, -2)[f], -160) for f in range(6)]
H['vyukari'] = [KG((-2, 4), 52, 214, -58, .8, 26, 26, 20, -70, ((-10, -6, 200), (9, -5, -60), (2, 20, 70)))]
H['vorta'] = [KG((-5, 3), 20, 60, 34, .5, -54, 18, -30, -40, ((-15, 9, 160), (-12, -4, 210)))]; H['vasagi'] = [KG((0, 0), -56, 170, 128, .8, -8, 20, 34, -170, ((-6, 15, 100), (8, 13, 60)))]
H['havada'] = [KG((-1, 4), 112, 200, -40, .8, 22, 30, 24, -60, ((-13, -2, 230), (10, 14, 40))), KG((0, 5), 190, 130, 60, .9, 26, 24, -20, -90, ((-12, 13, 140), (11, -2, -30)))]
H['sersem'] = [KG((-1, 6.4), 10, 214, -44, .55, -52, 16, 6, -96, sn=1, kb=.86), KG((-.6, 6), 6, 210, -40, .55, -62, 22, 9, -96, sn=1, kb=.86)]
H['yerde'] = [KG((0, 5), 172, 176, 8, .55, 20, 22, 4, -100, ((-14, 1.4, 170),), 1, 1)]
H['olum'] = [KG((-3, 6), 96, 196, -30, .9, 24, 30, 26, -60, ((-13, 2, 210), (9, 14, 50)), 1, 1), KG((-1, 6), 150, 160, 20, .8, 20, 26, 10, -80, ((-12, 14, 130), (13, 6, 10), (4, 18, 80)), 1, 1), KG((0, 4.6), 174, 172, 6, .5, 16, 18, 6, -108, ((-13, 7, 150), (12, 9, 40)), 1, 2), KG((0, 3.6), 180, 176, 2, .28, 6, 6, 2, -150, ((-15, 1.2, 176), (17, 1.2, 8)), .95, 3)]
H['cokus'] = [H['sersem'][1], KG((0, 5), -6, 204, -22, .4, -34, 18, 6, -140, sn=1, kb=.92), KG((0, 4), -8, 192, -4, .3, -14, 8, 4, -170, sn=2, kb=.95), KG((0, 3), -6, 187, 2, .2, -6, 3, 3, -176, ((-15, 1.2, 184), (17, 1.2, -4)), .95, 3)]
H['acik'] = [KG((-5, 5), 66, 168, -76, .95, 22, 34, 24, -50, ((-15, 14, 130), (8, 16, 50), (-14, -4, 230))), KG((-3, 7), 44, 172, -72, .9, -10, 30, 8, -110, ((-17, 2, 190), (13, 4, 20)))]
h = KG((-5, 7), 36, 88, 34, .9, -48, 14, 24, -30); H['dalis'] = [ara(v0, h, .5) | dict(a1=236, a2=-52), h, h | dict(c=(-7, 8.4), q=42, a1=74, a2=26, y=1., bas=-56, ger=24), KG((1.4, 2.6), -20, 178, 172, .3, -4, 0, 0, -178, kb=1.12), KG((1.6, 2.4), -14, 156, 142, .5, -4, 12, 6, -176), KG((-1, 3), 22, 112, 62, .9, -26, 6, 20, -80)]
TUR['karga'] = (karga, H, ('bekle', 'yuru', 'vyukari', 'vorta', 'vasagi', 'havada', 'acik', 'dalis'))
# --- İkiz Cellat: iki elde kısa saplı geniş ağızlı balta; sivri başlıkta tek yatay kızıl kesik, boynunda ilmek, kolları sargılı
def cellat(p):
    T = Tuval(240, 150, 100, 28); k = p['k']; e = p['eg']; G = yerel(k, -e); C = 'deri'; B = 'bez'
    def balta(S, z, kay=0.):
        T.kapsul(S(-6), S(16.6), 1.35, 1.35, 'ahsap', z, kay=kay); [cizik(T, S(x, -1.4), S(x + 1.4, 1.4)) for x in (-4, -1.6, .8)]
        T.cokgen([S(10, -.8), S(14.8, -.8), S(12.6, -5.6)], 'celik', 1, z + .4); plaka(T, [S(8.6, 1), S(8.2, 5), S(3.6, 10.6), S(7.4, 13.4), S(12.4, 14.4), S(17.6, 13.2), S(21., 9.8), S(16.4, 5), S(16., 1)], 'celik', z + .8, 1.9, 1, .06 + kay); g = T.grup - 1
        cizik(T, S(6., 9.6), S(9, 11), S(12.6, 11.6), S(17.4, 10), d=1, g=g); cizik(T, S(12.6, 14.4), S(11.8, 11.4), S(13.4, 9), d=-2, g=g); T.kapsul(S(9.4, 0), S(15.4, 0), 2., 2., 'demir', z + 1.2, kay=kay); T.nokta(*S(12.4, 5.4), 'gece', 0, z + 9, 2, 2)
    n = bacaklar(T, p, 9.6, 4., 'siyah', None, C, 2.8, -1, 5.2, 2.7)
    for (a, d, b), z in zip(n, (5, -3)): T.kapsul(lerp(d, b, .2), lerp(d, b, .86), 3.3, 2.9, B, z); sargi(T, lerp(d, b, .2), lerp(d, b, .86), 3.4, 3)
    o1, o2 = G(5.4, 13), G(-4.4, 13.6); S1 = sap(p['e1'], p['sil'], p['ag']); S2 = sap(p['e2'], p['s2'], p['g2'])
    seritler(T, G(-7, 3), G(1, 2), (19, 22, 16), -92 - e * .3 + p['fn'] * .4, 'siyah', -1.6, 6, 5, 2, 7, p['fn'] * .05, ((0, 1, 0), (1, 1, 2)), 1.6)
    d2, h2 = uzuv(T, o2, p['e2'], 10.2, 10.4, (3.9, 3.3, 3.), B, -6, -5 if p['ar_'] else 9); sargi(T, o2, d2, 4, 3, g=T.grup - 2); sargi(T, d2, h2, 3.4, 4); balta(S2, -8 if p['ar_'] else 12, -.1); T.elips(h2, 2.9, 2.7, C, -2 if p['ar_'] else 18)
    # gövde: deri göğüslük, çapraz kayış, geniş kemer, yırtık önlük
    T.kapsul(G(0, 0), G(0, 5), 5.8, 6.2, C, 0); T.elips(G(.4, 11), 9., 7.2, C, .6, -e); g = T.grup - 2
    cizik(T, G(5.6, 15), G(4.4, 9), G(5, 4), d=-1, g=g); cizik(T, G(-1, 5.6), G(6.6, 5), d=-1, g=g); cizik(T, G(0, 9), G(6.4, 8.4), d=-1, g=g)
    T.kapsul(G(-6, 14.4), G(6.6, 5.4), 1.2, 1.2, B, 8.4); T.nokta(*G(.6, 10.6), 'demir', 3, 12, 2, 2)
    seritler(T, G(-3, 1), G(6.4, .6), (15, 20, 17, 11), -90 - e * .25 + p['fn'] * .3, 'siyah', 7, 4.6, 5, 0, 6, p['fn'] * .06 + 1, ((1, 2, 1), (0, 1, 1)), 1.6); T.kapsul(G(-6, 1.6), G(6.6, .8), 1.9, 1.9, C, 9.6); T.nokta(*G(4., 2.2), 'altin', 2, 12, 2, 2)
    # sivri başlık: omuza inen yırtık etek, tek yatay kesik
    R = yerel(G(1.6, 20.6), -e * .5 - p['bas']); u = p['ku']
    plaka(T, [R(-6., -4), R(-6.4, 2.4), R(-5, 8), R(-3 + u * .3, 13), R(-3.8 + u, 19.6), R(1.4 + u * .4, 14), R(4.8, 8), R(6.8, 2), R(6.8, -4.4), R(8.8, -8.4), R(5, -8), R(3.4, -11.6), R(.6, -8.6), R(-2.4, -12), R(-4, -8.4), R(-8, -9.4)], 'siyah', 14, 2., 1, .05); g = T.grup - 1
    leke(T, [R(-8, -10), R(-6.4, 2.4), R(-3 + u * .3, 13), R(-3.8 + u, 19), R(-2 + u * .2, 10), R(-3, 0), R(-3.4, -12)], -1, g); cizik(T, R(-3 + u * .6, 17), R(.6, 9), R(3, 5.4), d=1, g=g); cizik(T, R(1, -4), R(.4, -9), d=-1, g=g); cizik(T, R(5, -4), R(5.6, -8), d=-1, g=g)
    for y in (8.4, 11.): cizik(T, R(1.4, y), R(3., y - .6), d=2, g=g)   # iri dikiş
    T.cokgen([R(-.6, 2.2), R(7.6, 1.6), R(7.6, -1.2), R(-.2, -1)], 'gece', 0, 22); q = p['sn']
    if q < 3: isik(T, R(.6, .6), R(6.8, .2), m='kadife', t=max(0, 2 - q), z=40); isik(T, R(2.8, .5), R(5.8, .3), m='kadife', t=3 - q, z=41)
    # ilmek başlığı boğar: halat, kalın düğüm, göğse sallanan uç
    c = [R(-6.4, -3.6), R(-3, -5.6), R(2, -5.8), R(7, -4)]; [T.kapsul(c[i], c[i + 1], 1.2, 1.2, 'saman', 21) for i in range(3)]; g = T.grup - 3
    [cizik(T, R(x, -7.4), R(x + 1.8, -3), g=g) for x in (-5, -2, 1, 4)]
    for i in range(3): T.kapsul(R(-3.4 + i * .3, -6.6 - i * 1.8), R(-.4 + i * .1, -7 - i * 1.8), 1.05, 1.05, 'saman', 22 + i * .1)
    w = [(x, max(1.4, y)) for x, y in kiv_cizgi(R(-1.6, -11.4), -90 + p['fn'] * .8, 5, 2.8, p['fn'] * .1)]; [T.kapsul(w[i], w[i + 1], .95, .9, 'saman', 21.6) for i in range(5)]; [T.kapsul(w[-1], top(w[-1], yon(-90 + p['fn'] * .8 + j, 2.6)), .55, .3, 'saman', 21.7) for j in (-26, 20)]
    # ön kol ve balta
    balta(S1, 26); d1, h = uzuv(T, o1, p['e1'], 10.2, 10.4, (4.2, 3.4, 3.1), B, 24, 30); sargi(T, o1, d1, 4.4, 3, g=T.grup - 2); sargi(T, d1, h, 3.6, 4); T.elips(h, 3., 2.8, C, 34); T.elips(top(o1, (-.4, 1.6)), 4.6, 3.6, C, 25, -18 - e)
    return T
L_ = lambda **q: I(**q) | dict(s2=-70, g2=1, ar_=1, ku=0) | {a: v for a, v in q.items() if a in ('s2', 'g2', 'ar_', 'ku')}
c0 = L_(k=(0, 18.6), eg=8, e1=(17, 19), e2=(-13, 24), on=(8, 0), ar=(-7, 0), sil=-52, ag=-1, s2=106, g2=-1); H = {}
H['bekle'] = [c0 | dict(k=(0, 18.6 - d * .5), eg=8 + d * 1.4, e1=(17, 19 - d * .5), e2=(-13, 24 - d * .5), sil=-52 - 2 * d, s2=106 + 2 * d, bas=d * 2.4, fn=(10, 0, -10, 0)[i], ku=(0, -.6, -1.2, -.6)[i]) for i, d in enumerate((0, .8, 1.6, .8))]
H['yuru'] = [c0 | adim(f, hiz=7, kal=3.4, boy=17.8, sek=1.3) | dict(eg=14, e1=(17 + 3 * math.cos(f * 1.05), 19.4 + math.sin(f * 2.1)), sil=-46 + 7 * math.sin(f * 1.05), e2=(-12 - 2 * math.cos(f * 1.05), 24 + .8 * math.sin(f * 2.1 + 1)), s2=104 + 5 * math.sin(f * 2.1), fn=22 * math.sin(f * 1.05 + 1), ku=-1 + math.sin(f * 2.1)) for f in range(6)]
H |= tepki(c0, 1., vyukari=dict(e1=(13, 36), sil=64, ag=1, e2=(-18, 30), s2=146, fn=50, ku=2), vorta=dict(eg=16, bas=8, e1=(14, 24), sil=104, ag=1, e2=(9, 21), s2=62, g2=-1, ar_=0, fn=-30, ku=-2), vasagi=dict(e1=(17, 13), sil=-12, ag=-1, e2=(-5, 13), s2=-166, g2=1, fn=16, ku=-3),
           havada=[dict(e1=(-8, 37), sil=112, ag=1, e2=(-22, 23), s2=172, g2=1, fn=60, ku=3), dict(e1=(-17, 29), sil=142, ag=1, e2=(-24, 11), s2=188, g2=1, fn=90, ku=3)], sersem=[dict(e1=(14, 13), sil=-34, ag=-1, e2=(-6, 12), s2=-150, g2=1, fn=8, ku=-3), dict(e1=(15, 12), sil=-32, ag=-1, e2=(-5, 11), s2=-152, g2=1, fn=-6, ku=-4)],
           acik=[dict(e1=(-6, 38), sil=128, ag=1, e2=(-20, 25), s2=168, g2=1, fn=40, ku=3), dict(e1=(-14, 26), sil=176, ag=1, e2=(-16, 14), s2=-150, g2=1, fn=14, ku=1)], yerde=dict(e1=(-9, 10), sil=10, ag=-1, e2=(-15, 3), s2=164, g2=1, fn=88, ku=1), olum=[dict(sil=70, ag=1), dict(sil=40, ag=1, e1=(0, 24)), {}, dict(e1=(-8, 7.6), sil=2)],
           cokus=[{}, dict(e1=(17, 6), sil=-6, ag=-1, e2=(-6, 4), s2=184, g2=1, ku=-3), dict(k=(-3, 6), eg=66, e1=(5, 5), sil=176, ag=1, e2=(17, 4), s2=6, g2=-1, ku=-4, fn=20), dict(k=(-4, 5), eg=76, e1=(4, 3.6), sil=179, ag=1, e2=(17, 3), s2=1, g2=-1, ku=-5, fn=30)])
h = c0 | dict(k=(-6, 18.4), eg=-14, e1=(-4, 45), sil=146, ag=1, e2=(14, 25), s2=34, g2=1, on=(9, 1), ar=(-10, 0), ay=(16, 0), bas=8, fn=-20, ku=2); v = c0 | dict(k=(13, 13.6), eg=38, e1=(41, 25), sil=-9, ag=1, e2=(-5, 21), s2=158, g2=-1, on=(22, 0), ar=(-11, 0), ay=(0, -26), bas=-18, fn=46, ku=-3)
H['balta'] = vur(c0 | dict(ag=1), h, v, v | dict(k=(13, 12.6), eg=44, e1=(38, 16), sil=-13, fn=-10, bas=-8, ku=0), dict(k=(-7, 17.6), e1=(-6, 45), sil=153, fn=-10)); H['balta'][5] |= dict(ag=-1, e1=(26, 21), sil=-30)
h = c0 | dict(k=(-8, 15.4), eg=18, e1=(-13, 23), sil=188, ag=1, e2=(-18, 32), s2=158, g2=1, on=(6, 0), ar=(-13, 0), bas=-14, fn=-30, ku=1); v = c0 | dict(k=(12, 14), eg=32, e1=(40, 21), sil=-3, ag=1, e2=(35, 35), s2=15, g2=-1, on=(21, 0), ar=(-11, 0), ay=(0, -26), bas=-14, fn=50, ku=-3)
H['ikili'] = vur(c0 | dict(ag=1, g2=1, s2=120), h, v, v | dict(k=(11, 14.6), eg=20, e1=(7, 17.4), sil=-174, ag=-1, e2=(14, 47), s2=112, bas=-4, fn=-20, ku=1), dict(k=(-9.4, 14.8), e1=(-15, 23), sil=193, e2=(-20, 31), s2=164, fn=-22)); H['ikili'][5] = ara(v, c0, .6) | dict(e1=(22, 17), sil=-40, ag=-1)
h = c0 | dict(k=(-4, 21.4), eg=-15, e1=(3, 54), sil=122, ag=1, e2=(-9, 51), s2=140, g2=1, on=(7, 2), ar=(-8, 0), ay=(18, -14), bas=10, fn=-34, ku=3); v = c0 | dict(k=(15, 12), eg=46, e1=(41, 15.4), sil=-5, ag=1, e2=(35, 24), s2=4, g2=1, on=(24, 0), ar=(-11, 0), ay=(0, -30), bas=-22, fn=60, ku=-4)
H['indir'] = vur(c0 | dict(ag=1, g2=1), h, v, v | dict(k=(15, 11), e1=(40, 13.6), e2=(35, 21), s2=0, bas=-10, fn=-20, ku=-1), dict(k=(-5, 22), e1=(1, 54.6), sil=130, e2=(-11, 51), s2=149, fn=-20)); H['indir'][5] |= dict(ag=-1, e1=(27, 18), sil=-24, g2=-1, s2=60, e2=(4, 24))
TUR['cellat'] = (cellat, H, ('havada',))
# --- Avcı: yüzünü örten uzun yaka, kürk omuzluk, yanından sarkan dişli tuzak, uzun namlulu arbalet; tek gözü nişan merceği (ışık halkası)
def avci(p):
    T = Tuval(210, 130, 84, 26); k = p['k']; e = p['eg']; G = yerel(k, -e); C = 'tas'; f = p['fn'] * .1
    n = bacaklar(T, p, 9.4, 3., 'siyah', None, 'deri', 2.2, -1, 5, 2.4)
    for (a, d, b), z in zip(n, (5, -3)): T.kapsul(lerp(d, b, .3), lerp(d, b, .9), 2.8, 2.6, 'deri', z); cizik(T, top(lerp(d, b, .3), (-3, .4)), top(lerp(d, b, .3), (3, .4)), d=1)
    o1, o2 = G(3, 12.6), G(-2.6, 13.2); S = sap(p['e1'], p['sil'], p['ag']); h2 = S(p['iki']) if p['iki'] else p['e2']
    d2, h2 = uzuv(T, o2, h2, 9.4, 9.6, (2.8, 2.5, 2.4), C, -6, 9 if p['iki'] else -3); T.elips(h2, 2.4, 2.2, 'deri', 16 if p['iki'] else -1)
    # uzun palto: iki yırtmaçlı etek rüzgârda
    kumas(T, etek(G, -3, 4, 19, e, 4, f * 1.4 - 3), [8, 10, 11, 11.6, 11], C, -1.4, (0, 1, 0, 1), ((.12, 5), (.4, 2), (.68, 6), (.93, 3)))
    T.kapsul(G(0, 0), G(0, 11.6), 4.6, 5.6, C, 0); g = T.grup - 1; cizik(T, G(2.6, 14), G(3.4, 6), G(3, 0), d=-1, g=g); [T.nokta(*G(4.6, y), 'altin', 2, 9) for y in (9.6, 6.4)]
    kumas(T, etek(G, 2.6, 2, 13.6, e, 3, f), [7.6, 9, 9.6, 9], C, 4.6, (1, 2, 1, 0), ((.12, 4), (.45, 2), (.8, 5))); T.kapsul(G(-4.6, 2.6), G(5.2, 1.8), 1.4, 1.4, 'deri', 8)
    # dişli tuzak: kapanmış çene gibi, kemerden sarkar
    q = G(-3.6, 1.6); w = kiv_cizgi(q, -90 + p['fn'] * .7, 2, 2.4); zincir(T, w, 'celik', 9, 1., 2.2); M = yerel(top(w[-1], yon(-90 + p['fn'] * .7, 5.4)), p['fn'] * .7 + 6)
    T.elips(M(0, 0), 5., 5.2, 'gece', 9.4); halka(T, M(0, 0), 6., 6.2, 1.5, 'demir', 14.6, 0, kay=.2)
    for x, y in ((-3., 1), (0, 1), (3., 1), (-1.6, -1), (1.6, -1)): h = 4.9 - abs(x) * .4; T.cokgen([M(x - 1.2, h * y), M(x + 1.2, h * y), M(x, (h - 4.4) * y)], 'celik', 1 if y < 0 else 2, 15, False)
    T.grup += 1; T.nokta(*M(-5.4, 0), 'pas', 2, 16, 1, 2); T.nokta(*M(4.6, 0), 'pas', 2, 16, 1, 2)
    # arbalet: kundak, uzun namlu, çelik yay, gergi
    T.kapsul(S(-13, -2.6), S(-6, -.6), 2.4, 1.5, 'ahsap', 12); T.kapsul(S(-7), S(27), 1.45, 1.2, 'ahsap', 12.2); T.kapsul(S(4, -1.4), S(27.4, -1.2), .8, .7, 'demir', 13, kay=.1); T.kapsul(S(26.4), S(28.6), 1.8, 1.8, 'altin', 13.4); T.kapsul(S(-1, 1.4), S(1.4, 3.8), .8, .6, 'demir', 13)
    gr = 3 if p['ok'] else 17; y = p['ge']; yk = min(1, max(.3, (S(18)[1] - .5) / 8.4))   # yerdeyken yay yassı yatar
    for t in (1, -1):
        l = [S(21, 0), S(20.4 - y * 1.2, 3.6 * t * yk), S(17.6 - y * 2.6, 6.6 * t * yk), S(15.4 - y * 3., 8. * t * yk)]; cizgi(T, l[3], S(gr, -1), m='kemik', t=0 if t > 0 else 1, z=11.4); [T.kapsul(l[i], l[i + 1], 1.5 - i * .3, 1.2 - i * .3, 'celik', 13.6 if t < 0 else 11.6, kay=.05) for i in range(3)]
    if p['ok']: T.kapsul(S(4, -2.6), S(28, -2.4), .6, .6, 'saman', 14.2, kay=-.1); T.cokgen([S(27, -4.4), S(27, -.4), S(33, -2.4)], 'celik', 2, 14.4)
    # ön kol
    d1, h = uzuv(T, o1, p['e1'], 9.4, 9.6, (3.1, 2.7, 2.5), C, 11, 17); T.kapsul(lerp(d1, h, .55), lerp(d1, h, .92), 2.9, 3., 'deri', 18); T.elips(h, 2.5, 2.3, 'deri', 19)
    # baş: deri başlık, mercek; iki kanatlı uzun yaka
    R = yerel(G(2.2, 19.4), -e * .5 - p['bas']); T.elips(R(0, .6), 5.2, 5.8, 'deri', 12); g = T.grup - 1; cizik(T, R(-3, 6), R(-1.4, 1), R(-2, -4), g=g); T.kapsul(R(-5, 2.2), R(4, 2.8), 1., 1., 'siyah', 17.6)
    plaka(T, [R(-3.4, -8), R(-9, -6), R(-10.6, 2), R(-11.8, 11.4), R(-7, 7), R(-4.6, 1), R(-3, -4)], C, 13, 1.4, 1, .02); cizgi(T, R(-11.2, 10.6), R(-7, 6.4), R(-4.8, .8), R(-3.4, -3.6), m=C, t=3, z=13.4)
    plaka(T, [R(-3.6, -8), R(-3, -3), R(1.6, -4), R(7.4, 1.2 - p['ger'] * .3), R(8.4, -4), R(6, -9.6)], C, 20, 1.3, 1, .04); cizgi(T, R(-3, -3), R(1.6, -4), R(7.2, .8), m=C, t=3, z=20.4)
    c = R(4.8, 2.6); q = p['sn']; pr = p['pr']; T.kapsul(R(.6, 2.6), c, 3., 3.6, 'altin', 17); T.elips(c, 4.6, 4.7, 'altin', 22, kay=.1); T.elips(c, 3.4, 3.4, 'gece', 30); X, Y = math.floor(c[0]), math.floor(c[1])
    if q < 3:   # ışık halkası: 5x5 piksel çember, nişanda dolar
        for i in range(-2, 3):
            for j in range(-2, 3):
                r = i * i + j * j; t = (1 + pr - q if 4 <= r <= 5 else 3 - q if r == 0 else (2 if pr > 1 else -1)) if r < 8 else -1
                if t >= 0: T.nokta(X + i + .5, Y + j + .5, 'kor', min(3, t), 41)
        if pr > 1: [isik(T, (X + .5 + 4 * u, Y + .5 + 4 * v), (X + .5 + (9 if u > 0 else 6) * u, Y + .5 + 6 * v), m='kor', t=2, z=42) for u, v in ((1, 0), (0, 1), (0, -1))]
    # kürk omuzluk: kat kat tutam
    m = top(o1, (-2., 1.6))
    for ka, (r, L, t0) in enumerate(((4.6, 4.8, 0), (3., 4.4, 1), (1., 3.8, 2))):
        for i in range(13 - ka * 2): a = 186 + i * (18 + ka * 4) - e * .6 + ka * 7; v = yon(a + 90, 1.35); u = yon(a, r); T.cokgen([top(m, (u[0] * 1.25 + v[0], u[1] + v[1])), top(m, (u[0] * 1.25 - v[0], u[1] - v[1])), top(m, (yon(a - 8, 1)[0] * (r + L - i % 3) * 1.2, yon(a - 8, 1)[1] * (r + L - i % 3)))], 'bez', min(3, t0 + (i + ka) % 2), 25 + ka * .3, False)
    T.elips(m, 4.4, 3.4, 'bez', 25.2, -e); T.grup += 1
    return T
A_ = lambda **q: I(**q) | dict(ge=1., pr=0) | {a: v for a, v in q.items() if a in ('ge', 'pr')}
m0 = A_(k=(0, 19), eg=8, e1=(11, 21), e2=(4, 16), iki=11, on=(6, 0), ar=(-6, 0), sil=-34, ag=1); H = {}
H['bekle'] = [m0 | dict(k=(0, 19 - d * .5), eg=8 + d, e1=(11, 21 - d * .4), sil=-34 - d, bas=d * 2 - (6 if i == 2 else 0), fn=(8, 0, -8, 0)[i], pr=int(i == 2)) for i, d in enumerate((0, .8, 1.5, .8))]
H['yuru'] = [m0 | adim(f, hiz=8, kal=4, boy=18, sek=1.3) | dict(eg=16, e1=(12 + math.cos(f * 1.05), 21 + .8 * math.sin(f * 2.1)), sil=-26 + 4 * math.sin(f * 1.05), bas=-4, fn=-16 + 16 * math.sin(f * 1.05)) for f in range(6)]
H |= tepki(m0, 1., vyukari=dict(e1=(11, 36), sil=62, fn=40), vorta=dict(eg=20, bas=6, e1=(13, 23), sil=76, iki=-8, fn=-34), vasagi=dict(e1=(18, 13), sil=-8, fn=14), havada=[dict(sil=118, fn=60), dict(sil=150, fn=80)], sersem=[dict(e1=(13, 13), sil=-20, e2=(1, 7), fn=6), dict(e1=(14, 12), sil=-18, e2=(3, 6), fn=-6)],
           acik=[dict(e1=(-7, 37), sil=132, fn=40), dict(e1=(-13, 27), sil=170, fn=14)], yerde=dict(e1=(-23, 5), sil=178, fn=86), cokus=[{}, dict(e1=(17, 6), sil=-8), dict(e1=(22, 3.4), sil=0, fn=40), dict(e1=(22, 3), sil=0, fn=60)])
h = m0 | dict(k=(-3, 12.6), eg=16, e1=(10, 30), sil=0, iki=12, on=(9, 0), ar=(-13, 0), ay=(0, -56), bas=-8, pr=2, fn=-10); v = h | dict(k=(-6, 13.6), eg=-4, e1=(6, 32.4), sil=10, ok=0, ge=0., bas=-10, pr=1, fn=44)
H['nisan'] = [ara(m0, h, .6) | dict(pr=1), h, h | dict(k=(-3.6, 12), e1=(9.4, 30), fn=-4), v, v | dict(k=(-6, 14.6), eg=-9, e1=(5, 32), sil=26, bas=2, pr=0, fn=-20), m0 | dict(k=(-1, 16.4), eg=30, e1=(17, 25), sil=-62, iki=4, bas=10, ok=0, ge=.7, fn=8, on=(8, 0), ar=(-8, 0))]
h = m0 | dict(k=(-3, 19.4), eg=-4, e1=(-3, 31), sil=112, iki=0, e2=(11, 25), on=(7, 14), ar=(-3, 0), ay=(24, 0), bas=6, fn=-24); v = m0 | dict(k=(17, 19), eg=-24, e1=(3, 25), sil=140, iki=0, e2=(1, 18), on=(42, 19), ar=(5, 0), ay=(80, -14), bas=18, fn=46)
H['tepme'] = vur(m0 | dict(iki=0), h, v, v | dict(k=(15, 17.4), eg=0, on=(33, 6), ay=(34, -14), bas=6, sil=120, fn=-10), dict(k=(-4.4, 18.8), eg=-9, on=(5, 16), fn=-14)); H['tepme'][5] |= dict(on=(18, 0), ay=(0, 0))
h = m0 | dict(k=(-4, 18), eg=-12, e1=(8, 20), sil=-50, iki=0, e2=(-15, 31), on=(7, 0), ar=(-9, 0), bas=8, fn=-20); v = m0 | dict(k=(7, 15), eg=30, e1=(9, 18), sil=-60, iki=0, e2=(26, 22), on=(15, 0), ar=(-9, 0), ay=(0, -22), bas=-12, fn=70)   # imza: kapan savurur
H['tuzak'] = vur(m0 | dict(iki=0), h, v, v | dict(e2=(23, 12), fn=20), dict(e2=(-17, 32), fn=-34))
TUR['avci'] = (avci, H, ('havada',))
# ============ SARAY ============
# --- Saray Muhafızı: altın kenarlı yüksek miğfer, uzun kadife sorguç, yarım pelerin, uzun teber; yüzünde yanan bir anahtar deliği
def muhafiz(p):
    T = Tuval(300, 170, 120, 32); k = p['k']; e = p['eg']; G = yerel(k, -e); M = 'demir'; V = 'kadife'; f = p['fn'] * .1
    n = bacaklar(T, p, 9.7, 3.4, M, M, M, 2.6, -1, 5.4, 2.6)
    for (a, d, b), z in zip(n, (8, 0)): T.elips(d, 3., 3.1, 'altin', z, kay=-.05); T.kapsul(lerp(d, b, .3), lerp(d, b, .88), 3., 2.7, M, z - 2, kay=.08); cizik(T, lerp(d, b, .3), lerp(d, b, .9), d=1)
    o1, o2 = G(4, 13.4), G(-3.4, 13.8); S = sap(p['e1'], p['sil'], p['ag']); h2 = S(p['iki']) if p['iki'] else p['e2']
    kumas(T, kiv_cizgi(G(-4.4, 15), p['bz'], 6, 4.9, p['kiv'], 4, f), [8, 11, 12.6, 13.6, 14, 13.6, 13], V, -9, (0, 1, 2, 1, 0, 1), ((.1, 3), (.3, 6), (.52, 2), (.74, 7), (.93, 4)))   # yarım pelerin
    d2, h2 = uzuv(T, o2, h2, 10, 10, (3.5, 3.1, 2.9), M, -6, 9 if p['iki'] else -4); T.kapsul(lerp(d2, h2, .5), h2, 3.5, 3.3, M, 9.4 if p['iki'] else -3.4, kay=.05); T.elips(h2, 2.9, 2.7, M, 16 if p['iki'] else -2)
    # göğüs zırhı: altın pervaz, kadife önlük
    T.kapsul(G(0, 0), G(0, 5), 5.2, 5.4, M, 0); kumas(T, etek(G, 1.6, 1.4, 15, e, 4, f), [7, 7.6, 8, 8, 7.4], V, 6.4, (1, 2, 2, 1), ((.12, 2), (.5, 5), (.88, 2))); q = etek(G, 1.6, 1.4, 15, e, 4, f); cizgi(T, *[top(x, (3.4, 0)) for x in q[:4]], m='altin', t=2, z=7)
    for i in range(3): T.kapsul(G(-6.4, .4 - i * 2.5), G(-1.6, .2 - i * 2.6), 1.8, 1.7, M, 7 - i * .2); T.kapsul(G(4.6, .4 - i * 2.4), G(6.6 + i * .3, .2 - i * 2.2), 1.7, 1.6, M, 7 - i * .2)
    plaka(T, [G(-6, 2.6), G(5.4, 2), G(7.8, 8), G(6.8, 14.6), G(2, 17), G(-5, 16.4), G(-7.2, 9)], M, 7.6, 2.4, 1, .08); g = T.grup - 1; cizik(T, G(4.4, 15), G(6, 8.4), G(3.8, 2.6), d=1, g=g); leke(T, [G(-7, 12), G(-3, 14), G(-4, 4), G(-7, 5)], -1, g)
    cizgi(T, G(-4.6, 16), G(1.8, 13), G(7, 14.4), m='altin', t=2, z=10.4); cizgi(T, G(-6.4, 3.6), G(6, 3), m='altin', t=2, z=10.4); cizgi(T, G(-6.4, 2.6), G(6, 2), m='altin', t=1, z=10.3)
    # teber: uzun sap, sivri uç, balta ağzı, arka kanca, püskül
    T.kapsul(S(-27), S(33), 1.25, 1.25, 'ahsap', 12); [cizik(T, S(x, -1), S(x + 1.6, 1)) for x in (-20, -9, 8, 20)]; T.kapsul(S(-28), S(-25), 1.6, 1.4, 'altin', 12.4)
    T.cokgen([S(34, -2), S(37, -2.6), S(47, 0), S(37, 2.6), S(34, 2)], 'celik', 2, 13.4); cizik(T, S(35, -.6), S(46, 0), d=-1); plaka(T, [S(26.4, 1), S(24., 6), S(21.6, 10.4), S(27, 11.8), S(32, 10.8), S(36.4, 8), S(32.8, 4.6), S(33, 1)], 'celik', 13.6, 1.7, 1, .08); g = T.grup - 1; cizik(T, S(24, 9), S(28, 9.6), S(33.6, 7.6), d=1, g=g); T.nokta(*S(29, 4.6), 'gece', 0, 24)
    T.cokgen([S(27, -1), S(32, -1), S(29.6, -4), S(24, -7.4), S(26, -3.4)], 'celik', 1, 13.5); T.kapsul(S(24.4), S(34), 1.8, 1.8, 'altin', 14); q = S(23); w = kiv_cizgi(q, -90 + p['fn'] * .5, 3, 2.6); T.serit(w, [2.6, 3.6, 4, 3], V, 14.2, (1, 2, 1))
    # ön kol, omuzluk
    d1, h = uzuv(T, o1, p['e1'], 10, 10, (3.7, 3.2, 3.), M, 15, 18); T.kapsul(lerp(d1, h, .46), h, 3.6, 3.4, M, 19, kay=.06); c = lerp(d1, h, .46); T.elips(c, 3.7, 3.5, 'altin', 18.6, kay=-.1); T.elips(h, 3., 2.8, M, 21)
    P_ = yerel(top(o1, (.6, .2)), -10 - e * .7); [T.elips(P_(-.4, y), rx, ry, M, 21 + i, -10 - e * .7, .1) for i, (y, rx, ry) in enumerate(((-3.4, 4.3, 2.8), (-1., 5., 3.2), (1.6, 5.4, 3.6)))]   # kat kat omuzluk, altın kenar
    for y, w, z in ((-4.6, 3.8, 25.4), (-1.4, 5.2, 27.6)): cizgi(T, P_(-w, y + 1.6), P_(-w * .5, y), P_(w * .5, y), P_(w, y + 1.6), m='altin', t=2, z=z)
    # miğfer: anahtar deliği
    R = yerel(G(1.6, 23), -e * .5 - p['bas']); T.kapsul(G(1.2, 15), R(0, -4), 3.2, 3.4, M, 9)
    w = [R(-.6, 9.4)] + kiv_cizgi(R(-3.4, 14), aci(R(0, 0), R(1, 0)) + 168 + p['so'], 6, 4.4, 15 + p['so'] * .1, 5, f); uc = T.serit(w, [2.6, 5., 6.6, 7., 6.6, 5.6, 4.4, 2.2], V, 13, (0, 1, 2, 3, 1), .03); [T.kapsul(uc(u), top(uc(u), yon(aci(w[-2], w[-1]) + j, 4)), .9, .3, V, 12.6) for u, j in ((.1, -14), (.5, 4), (.9, 16))]
    T.cokgen([R(-3.6, 6), R(-2.6, 11.4), R(.4, 13.4), R(3.4, 9), R(4.4, 5)], 'altin', 2, 23); g = T.grup - 1; cizik(T, R(-2, 11), R(-1.6, 6), g=g)   # sorguç yuvası
    plaka(T, [R(-5.6, -7), R(1.4, -8.6), R(6.4, -6.4), R(7.4, 0), R(6., 5.6), R(1.6, 8.4), R(-3.8, 7.6), R(-6.4, 2)], M, 24, 2.2, 1, .12); g = T.grup - 1; leke(T, [R(-7, 4), R(-3, 8), R(-2.4, -8), R(-6, -7)], -1, g)
    cizgi(T, R(-6, 4.6), R(0, 5.4), R(6.4, 4.), m='altin', t=2, z=27); cizgi(T, R(-5.4, -6.4), R(1.4, -7.8), R(6., -5.8), m='altin', t=2, z=27); cizgi(T, R(-1.6, 5), R(-2, -7), m='altin', t=1, z=27)
    c = R(3.4, .4); T.elips(c, 2.9, 3.1, 'gece', 28); T.cokgen([R(2., 0), R(4.8, -.2), R(5.4, -5.6), R(1.8, -5.6)], 'gece', 0, 31); q = p['sn']; X, Y = math.floor(c[0]), math.floor(c[1])
    if q < 3:
        for y, l in enumerate((' 2 ', '333', '333', ' 2 ', ' 2 ', '121')): [T.nokta(X + x - .5, Y + 2.5 - y, 'altin', max(0, int(t) - q), 60) for x, t in enumerate(l) if t != ' ']
    return T
M_ = lambda **q: I(**q) | dict(so=0, kiv=-3) | {a: v for a, v in q.items() if a in ('so', 'kiv')}
m0 = M_(k=(0, 19.4), eg=2, e1=(14.6, 28), e2=(-9, 18), on=(6, 0), ar=(-6, 0), sil=90, bz=-98); H = {}
H['bekle'] = [m0 | dict(k=(0, 19.4 - d * .5), eg=2 + d, e2=(-9 + d * .4, 18 - d * .4), bas=d * 1.6, fn=(8, 0, -8, 0)[i], so=(0, 4, 8, 4)[i], bz=-98 + 2 * d) for i, d in enumerate((0, .7, 1.4, .7))]
H['yuru'] = [m0 | adim(f, hiz=7.4, kal=4.4, boy=18.4, sek=1.1) | dict(eg=5, e1=(15 + math.cos(f * 1.05), 27 + math.sin(f * 2.1)), e2=(-7 + 4 * math.cos(f * 1.05), 18), sil=79 + 3 * math.sin(f * 1.05), fn=16 * math.sin(f * 1.05 + 1), so=-10 + 6 * math.sin(f * 2.1), bz=-112 + 6 * math.sin(f * 2.1 + 1)) for f in range(6)]
H |= tepki(m0, 1.02, vyukari=dict(e1=(12, 36), sil=58, eg=-26, so=-60, fn=40), vorta=dict(eg=14, bas=8, e1=(14, 27), sil=68, iki=-13, so=60, fn=-30), vasagi=dict(e1=(17, 16), sil=30, so=40, fn=14), havada=[dict(e1=(-10, 38), sil=112, so=-70, fn=60), dict(e1=(-18, 30), sil=142, so=-40, fn=80)],
           sersem=[dict(k=(-1, 14.4), eg=24, e1=(16, 27), sil=86, e2=(2, 8), so=30, fn=6), dict(k=(0, 13.6), eg=30, e1=(17, 26.4), sil=83, e2=(3, 7), so=40, fn=-6)], acik=[dict(eg=-22, e1=(-8, 38), sil=140, so=-50, fn=40), dict(e1=(-14, 27), sil=174, so=-20, fn=12)],
           yerde=dict(e1=(-9, 11), sil=4, ag=-1, so=30, fn=80, bz=-4), olum=[dict(sil=62, ag=-1), dict(e1=(-2, 26), sil=36, ag=-1), {}, dict(e1=(-8, 8), sil=1)], cokus=[{}, dict(k=(-1, 9), eg=36, e1=(16, 22), sil=76, bas=28, so=46), dict(k=(-3, 6), eg=60, e1=(19, 13), sil=38, bas=26, so=40, fn=20), dict(k=(-4, 5), eg=78, e1=(19, 5), sil=2, bas=14, so=30, fn=40)])
h = m0 | dict(k=(-7, 16), eg=-4, e1=(3, 28), sil=-3, iki=-15, on=(8, 0), ar=(-14, 0), ay=(10, 0), bas=-2, fn=-20, so=20, bz=-88); v = m0 | dict(k=(15, 14), eg=36, e1=(37, 25), sil=0, iki=-17, on=(25, 0), ar=(-11, 0), ay=(0, -28), bas=-20, fn=50, so=-20, bz=-168)
H['sapla'] = vur(m0, h, v, v | dict(k=(14, 14.4), eg=30, e1=(32, 25), fn=20, so=20, bz=-150), dict(k=(-8.4, 15.4), e1=(1, 28), fn=-8, so=26)); H['sapla'][0] |= dict(sil=30, e1=(9, 28), iki=-14); H['sapla'][5] |= dict(sil=34, e1=(20, 26))
h = m0 | dict(k=(-6, 12.6), eg=18, e1=(-10, 18), sil=-172, ag=-1, iki=13, on=(8, 0), ar=(-12, 0), ay=(0, -30), bas=-10, fn=-30, so=26, bz=-76); v = m0 | dict(k=(9, 11), eg=38, e1=(32, 11.4), sil=-6, ag=-1, iki=-15, on=(20, 0), ar=(-15, 0), ay=(0, -40), bas=-20, fn=60, so=-26, bz=-176)
H['supur'] = vur(m0, h, v, v | dict(k=(9, 13), eg=22, e1=(26, 25), sil=38, iki=-12, bas=-6, fn=-10, so=30, bz=-150), dict(k=(-7.4, 12), e1=(-11.4, 18), sil=-166, fn=-18, so=34)); H['supur'][0] |= dict(sil=150, e1=(2, 26)); H['supur'][5] |= dict(sil=70, e1=(18, 27))
h = m0 | dict(k=(-5, 20), eg=-14, e1=(-1, 49), sil=126, iki=-13, on=(8, 1), ar=(-10, 0), ay=(16, 0), bas=8, fn=-20, so=-20, bz=-70); v = m0 | dict(k=(12, 14), eg=36, e1=(31, 28), sil=-12, iki=-15, on=(21, 0), ar=(-11, 0), ay=(0, -26), bas=-18, fn=50, so=-24, bz=-172)
H['ikili'] = vur(m0, h, v, v | dict(k=(12, 13), eg=44, e1=(27, 17), sil=-20, iki=-13, bas=-10, fn=-10, so=24, bz=176), dict(k=(-6, 19.4), e1=(-3, 49.4), sil=135, fn=-8, so=-30))
h = m0 | dict(k=(-3, 15), eg=-2, e1=(13, 25), sil=112, iki=-15, on=(9, 0), ar=(-12, 0), ay=(6, 0), bas=2, fn=-10, so=10, bz=-92); v = m0 | dict(k=(14, 14), eg=32, e1=(36, 25), sil=4, iki=-17, on=(24, 0), ar=(-11, 0), ay=(0, -28), bas=-18, fn=46, so=-20, bz=-166)   # imza: teberi çapraz tutup bekler, karşılar, saplar
H['karsi'] = [h, h | dict(k=(-4, 14.4), sil=116, e1=(14, 25.6)), h | dict(k=(-6, 14), sil=40, e1=(6, 27), eg=-8), v, v | dict(e1=(30, 25), eg=26), ara(v, m0, .55)]
TUR['muhafiz'] = (muhafiz, H, ('havada',))
# --- Düellocu: ince uzun; altınla yapıştırılmış çatlak porselen yarım maske, karanlık yarıda eğik mor yarık; kırlangıç kuyruk ceket, rapier
def duellocu(p):
    T = Tuval(230, 130, 96, 28); k = p['k']; e = p['eg']; G = yerel(k, -e); C = 'kadife'; f = p['fn'] * .1
    n = bacaklar(T, p, 9.6, 2.7, 'siyah', None, 'siyah', 1.8, -1, 4.8, 1.9, alt='tul')
    for (a, d, b), z in zip(n, (6, -2)): T.elips(d, 2.3, 2.2, 'siyah', z); T.kapsul(top(d, (-2, -1.6)), top(d, (2, -1.6)), .8, .8, 'altin', z + 2); T.nokta(b[0] + 1.6, b[1] + .4, 'altin', 3, z + 6)
    o1, o2 = G(2.6, 13.4), G(-2.6, 13.8); S = sap(p['e1'], p['sil'], p['ag'])
    # kırlangıç kuyruk: iki uzun sivri etek, altın kenar
    for x, L, z, t, da in ((-3.4, 23, -7, (0, 1, 0), -7), (-2., 21, -2, (1, 2, 1), 5)):
        w = [(a, max(1.4, b)) for a, b in kiv_cizgi(G(x, 2.4), p['bz'] + da, 6, L / 6, p['kiv'], 5, f)]; T.serit(w, [5, 6.4, 7, 6.4, 5, 3, .6], C, z, t); cizgi(T, *[top(q, (.3 - 2.6 * (1 - i / 6), -.6)) for i, q in enumerate(w)][1:], m='altin', t=1, z=z + .2)
    d2, h2 = uzuv(T, o2, p['e2'], 9.6, 9.6, (2.9, 2.5, 2.7), C, -6, -4); a = aci(d2, h2); T.kapsul(top(h2, yon(a, -1)), top(h2, yon(a, .6)), 3., 3.3, C, -3.4); T.kapsul(top(h2, yon(a, 1.4)), top(h2, yon(a, 2.4)), 2.7, 2.9, 'kemik', -3.2, kay=-.1); T.kapsul(top(h2, yon(a, 3)), top(h2, yon(a - 30, 6)), 1.7, .9, 'siyah', -2); T.kapsul(top(h2, yon(a, 3.4)), top(h2, yon(a - 70, 6.4)), .9, .5, 'siyah', -1.8)
    # gövde: dar bel, yelek, altın düğme, dantel
    T.kapsul(G(0, 0), G(0, 4), 3.9, 3.9, 'siyah', 0); T.kapsul(G(-.4, 4), G(-.2, 12), 4., 5., C, .5); T.cokgen([G(1.6, 15), G(5.2, 12), G(4.2, 3.4), G(1.2, 1.4), G(.4, 8)], 'siyah', 1, 6.4); [T.nokta(*G(x, y), 'altin', 3, 8) for x, y in ((3.4, 10.4), (3.2, 7.6), (3., 4.8))]
    cizgi(T, G(1.4, 15.6), G(.2, 8), G(1., .4), m='altin', t=2, z=7); T.kapsul(G(-3.8, 1.6), G(3.8, 1.2), 1.2, 1.2, 'altin', 7.4)
    # rapier: ince namlu, altın kepçe ve parmaklık
    T.kapsul(S(-4), S(3), .9, .9, 'siyah', 13); T.elips(S(-5), 1.4, 1.4, 'altin', 13.4); T.kapsul(S(4), S(37), .95, .62, 'celik', 14, kay=.45); c = S(4.2); T.elips(c, 1.7, 3.5, 'altin', 15, p['sil']); q = [S(4, 3.6), S(0, 4.8), S(-4.4, 1.4)]; [T.kapsul(q[i], q[i + 1], .7, .6, 'altin', 15) for i in (0, 1)]; T.kapsul(S(5.6, -5.4), S(5.6, 5.4), .7, .7, 'altin', 14.6)
    # ön kol
    d1, h = uzuv(T, o1, p['e1'], 9.6, 9.6, (3.2, 2.7, 2.9), C, 11, 17); a = aci(d1, h); T.kapsul(top(h, yon(a, -4.6)), top(h, yon(a, -2.6)), 3.2, 3.6, C, 18); T.kapsul(top(h, yon(a, -1.8)), top(h, yon(a, -.8)), 2.9, 3., 'kemik', 18.6, kay=-.06); T.elips(h, 2.2, 2.1, 'siyah', 20); T.elips(top(o1, (-.4, .4)), 3.8, 3.1, C, 18, -10 - e); T.kapsul(top(o1, (-3.4, -.6)), top(o1, (2.8, -1.4)), .7, .7, 'altin', 21)
    # baş
    b = G(1.4, 21.4); R = yerel(b, -e * .5 - p['bas']); T.kapsul(G(.6, 14), R(0, -4), 2.2, 2.2, 'siyah', 6); plaka(T, [G(-4, 14), G(-4.8, 20), G(-1.4, 18.4), G(2.4, 16.6), G(6.6, 18.2), G(6.2, 13.6), G(2, 11.6)], C, 20, 1.1, 1); cizgi(T, G(-4.6, 19.6), G(-1.2, 18), G(2.4, 16.2), G(6.4, 17.8), m='altin', t=2, z=22.5); T.cokgen([G(1.6, 15.6), G(4.6, 15.6), G(5.2, 12), G(4, 13), G(3, 9.6), G(2, 12.6)], 'tul', 2, 22.6)   # dantel boyunluk
    w = [(x, max(1.6, y)) for x, y in kiv_cizgi(R(-4.6, .4), p['sa'], 5, 3.1, 4, 7, f + 1)]; T.serit(w, [4, 4.6, 4.8, 4.2, 3, .8], 'siyah', 8, (0, 2, 1)); T.kapsul(R(-5.4, 1.6), R(-5.4, -1.2), 1.4, 1.4, 'altin', 12)
    T.elips(R(-.4, .8), 5.4, 6.2, 'siyah', 11, aci(R(0, 0), R(1, 0))); T.kapsul(R(-4, 4.4), R(3.2, 6.4), 2.4, 2., 'siyah', 12, kay=.1); T.kapsul(R(-3, 2.6), R(-2.6, -1.6), 1.5, 1.1, 'siyah', 17, kay=.1)
    T.cokgen([R(1.6, 5.4), R(5.6, 4.6), R(6.9, .4), R(6., -3.8), R(3.2, -6.4), R(1.4, -4)], 'gece', 0, 19)
    T.cokgen([R(-2.6, 5), R(2.8, 6), R(3.7, 3), R(2.9, .8), R(3.9, -1.4), R(3, -3.6), R(3.2, -6.6), R(.4, -6.6), R(-2.4, -3.4)], 'kemik', 2, 21); g = T.grup - 1; leke(T, [R(-3, 5), R(-1.2, 5), R(-1, -2.6), R(1, -7), R(-3, -4)], -1, g)
    isik(T, R(-.9, .7), R(1.9, .3), m='gece', t=0, z=23.2); T.nokta(*R(1.6, -3.8), 'kadife', 1, 23.2, 2, 1); isik(T, R(1.8, 5.4), R(.6, 3.8), R(1.8, 2.2), m='altin', t=2, z=23.2)   # kapalı göz, dudak, altınla yapıştırılmış çatlak
    q = p['sn']
    if q < 3: isik(T, R(4., -.8), R(6.6, 2.8), m='lila', t=max(0, 1 - q), z=40); isik(T, R(4.6, .1), R(6., 2.), m='lila', t=max(0, 3 - q), z=41)
    return T
U_ = lambda **q: I(**q) | dict(kiv=0, sa=-100) | {a: v for a, v in q.items() if a in ('kiv', 'sa')}
d0 = U_(k=(0, 19.6), eg=-3, e1=(17, 27), e2=(-13, 39), on=(9, 0), ar=(-8, 0), sil=7, bz=-104); H = {}
H['bekle'] = [d0 | dict(k=(0, 19.6 - d * .7), eg=-3 + d * .6, e1=(17 + d * .8, 27 - d * .5), e2=(-13, 39 - d * .6), sil=7 - d * 2.4, bas=d, fn=(6, 0, -6, 0)[i], bz=-104 + 3 * d, sa=-100 - 3 * d) for i, d in enumerate((0, .8, 1.5, .8))]
H['yuru'] = [d0 | dict(k=(1 + 1.2 * math.cos(f * 1.05), 18.8 + .9 * abs(math.sin(f * 1.05))), on=(11 + 4.6 * math.cos(f * 1.05), max(0, -3.4 * math.sin(f * 1.05))), ar=(-7 + 4.6 * math.cos(f * 1.05 + 1.2), max(0, -3 * math.sin(f * 1.05 + 1.2))), eg=2, e1=(18 + math.cos(f * 1.05), 27 + .6 * math.sin(f * 2.1)), e2=(-12, 38 + math.sin(f * 2.1)), sil=5 + 3 * math.sin(f * 1.05), fn=20 * math.sin(f * 1.05), bz=-128 + 8 * math.sin(f * 2.1), sa=-124 + 7 * math.sin(f * 2.1 + 1)) for f in range(6)]
H |= tepki(d0, 1.02, vyukari=dict(e1=(11, 37), sil=66, bz=-66, sa=-150, fn=40), vorta=dict(eg=14, bas=6, e1=(13, 27), sil=74, e2=(-12, 24), bz=-52, sa=-60), vasagi=dict(e1=(17, 13), sil=-10, sa=-150, fn=20), havada=[dict(sil=104, bz=-20, sa=170, fn=60), dict(sil=136, bz=10, sa=-150, fn=80)],
           sersem=[dict(e1=(14, 14), sil=-20, sa=-84, bz=-116), dict(e1=(15, 13), sil=-18, sa=-80, bz=-112)], acik=[dict(e1=(-7, 38), sil=124, e2=(-18, 26), sa=-160, bz=-70, fn=40), dict(e1=(-14, 27), sil=168, sa=-110, bz=-90)], yerde=dict(e1=(-8, 9), sil=6, bz=-10, sa=180), olum=[dict(sil=60), dict(e1=(-1, 24), sil=34), {}, dict(e1=(-7, 6.6), sil=2)],
           cokus=[{}, dict(e1=(17, 7), sil=-8, sa=-90, bz=-130), dict(e1=(22, 3.4), sil=0, sa=-60, bz=-160), dict(e1=(22, 3), sil=0, sa=-40, bz=180)])
h = d0 | dict(k=(-5, 17.4), eg=-8, e1=(4, 29), sil=1, e2=(-17, 33), on=(9, 0), ar=(-12, 0), bas=2, fn=-16, bz=-96, sa=-92); v = d0 | dict(k=(15, 14), eg=22, e1=(37, 27.4), sil=-1, e2=(-3, 33), on=(27, 0), ar=(-9, 0), ay=(0, -30), bas=-12, fn=40, bz=-160, sa=-170)
H['uclu'] = vur(d0, h, v, v | dict(k=(13, 15), eg=12, e1=(24, 28), sil=4, e2=(-6, 37), fn=-10, bz=-134, sa=-140), dict(k=(-6, 16.8), e1=(2, 29), sil=0, fn=-6))
h = d0 | dict(k=(-7, 14), eg=-2, e1=(-9, 24.5), sil=1, e2=(15, 32), on=(9, 0), ar=(-14, 0), ay=(4, -20), bas=2, fn=-20, bz=-84, sa=-84); v = d0 | dict(k=(14, 11), eg=36, e1=(38, 24.5), sil=0, e2=(-10, 21), on=(29, 0), ar=(-17, 1), ay=(0, -46), bas=-24, fn=50, bz=-176, sa=176)
H['hamle'] = vur(d0, h, v, v | dict(k=(15, 12), eg=28, e1=(34, 23.5), sil=-3, e2=(-8, 26), fn=-10, bz=-156, sa=-160), dict(k=(-8.6, 13), e1=(-11, 24), sil=1, e2=(14, 32.6), fn=-6)); H['hamle'][0] |= dict(k=(-4, 18), on=(7, 3), sil=24)
H['selam'] = [d0 | dict(eg=0, e1=(9, 33), sil=88, e2=(-12, 22), on=(4, 0), ar=(-5, 0)), d0 | dict(k=(-2, 18), eg=26, e1=(16, 20), sil=-52, e2=(-17, 26), on=(8, 0), ar=(-9, 0), bas=16, fn=14, bz=-140, sa=-130)]   # imza: kılıcını kaldırır, eğilir
TUR['duellocu'] = (duellocu, H, ('havada',))
# --- Büyücü: yıldız haritası işlemeli cüppe ve yelpaze yaka; yüzünün yerinde küçük bir ay tutulması; havada açık kitap, çarpık asa
def kitap(T, q, a, z, faz=0., ka=1.):   # açık kitap: kadife kapak, kemik sayfalar; ka: açıklık
    B = yerel(q, a); w = 7.4 * ka + 1.4; h = 3.4 * (1 - ka) + 1; T.cokgen([B(-w, 5 + h), B(-w, -2.4 + h), B(0, -4.4), B(w, -2.4 + h), B(w, 5 + h), B(0, 3)], 'kadife', 1, z)
    for t, m in ((-1, 1), (1, 2)): T.cokgen([B(t * (w - 1), 5.4 + h), B(t * w * .5, 6. + h * .6), B(0, 3.8), B(0, -2.8), B(t * (w - 1), -1.2 + h)], 'kemik', m, z + .3); g = T.grup - 1; [cizik(T, B(t * 1.8, y + 1.2), B(t * (w - 2.4), y + 2.2 + h * .5), d=-1, g=g) for y in (-1.8, .2, 2.2)]
    cizgi(T, B(0, 3.8), B(0, -3), m='kemik', t=0, z=z + .5)
    if ka > .8: u = B(2.4 + 2 * math.sin(faz), 7.6 + math.cos(faz)); T.cokgen([u, top(u, (3.4, .8)), top(u, (3., 2.6)), top(u, (-.6, 1.6))], 'kemik', 2, z + .6)
def buyucu(p):
    T = Tuval(220, 150, 96, 30); k = p['k']; e = p['eg']; G = yerel(k, -e); C = 'yildiz'; f = p['fn'] * .1; q = p['sn']
    for a, z, ac in ((p['ar'], -6, p['ay'][1]), (p['on'], 2, p['ay'][0])): T.kapsul((a[0], a[1] + 1.6), top((a[0], a[1] + 1.2), yon(ac, 4)), 1.9, 1., 'siyah', z)
    o1, o2 = G(3.4, 13.6), G(-3, 14); S = sap(p['e2'], p['sil'], p['ag']); N = sap(p['e1'], p['hs'], p['ag'])
    def kol(o, h, z, zh, kay):   # çan yen, altın ağız, ince karanlık el
        d, h = uzuv(T, o, h, 9.2, 9.4, (3., 3., 3.4), C, z, zh); a = aci(d, h); kumas(T, [top(h, yon(a, -5)), top(h, (-.6, -2.4)), top(h, (-1.6 + f, -8))], [5.4, 6, 4.4], C, zh - .4, (0, 1, 2), ((.2, 3), (.7, 1.6)), .02); T.kapsul(top(h, yon(a + 78, 3.3)), top(h, yon(a - 78, 3.3)), .8, .8, 'altin', zh + 3.4)
        T.elips(top(h, yon(a, 1.6)), 1.9, 1.7, 'siyah', zh + 4); [T.kapsul(top(h, yon(a, 2)), top(h, yon(a + j, 5.2)), .7, .4, 'siyah', zh + 4.2, kay=.1) for j in (-26, 0, 24)]; return h
    kol(o2, p['e2'], -7, -5, 0)
    # yelpaze yaka: arkadan başı aşan yarım çark, altın kenar, takımyıldız
    R = yerel(G(1.6, 23.4), -e * .5 - p['bas']); v = [(-14, -5), (-15.4, 4), (-12.6, 12.4), (-6, 17.4), (2.4, 18.4), (9.4, 14)]; [T.cokgen([R(-1, -9), R(*v[i]), R((v[i][0] + v[i + 1][0]) * .43, (v[i][1] + v[i + 1][1]) * .43), R(*v[i + 1])], C, (0, 1, 0, 1, 0)[i], -3, False) for i in range(5)]; T.grup += 1; g = T.grup - 1
    [cizik(T, R(-1, -6), R(*x), d=1, g=g) for x in v[1:5]]
    for i in range(5): m = ((v[i][0] + v[i + 1][0]) * .43, (v[i][1] + v[i + 1][1]) * .43); cizgi(T, R(*v[i]), R(*m), R(*v[i + 1]), m='altin', t=1 + i % 2, z=-2.6)
    for x, y, t in ((-11, 3.4, 3), (-9, 9., 2), (-4.4, 12.4, 3), (1.6, 13, 2)): T.nokta(*R(x, y), 'altin', t, -1)
    # cüppe: yıldızlar ve ince çizgiler
    cuppe_(T, G, p, C, 2, (10, 12, 16, 20), sal=f, dis=((.06, 4), (.22, 1.5), (.4, 5), (.6, 2), (.78, 5), (.94, 2))); g = T.grup - 2; T.kapsul(G(0, 5), G(0, 13), 5., 6., C, 2.4); T.kapsul(G(-4.6, 4), G(5, 3.4), 1.2, 1.2, 'altin', 10)
    x0 = (p['on'][0] + p['ar'][0]) / 2; m = lambda u, w: lerp(G(u, 2), (x0 + u * 1.5 + f * w, 2.6), w); Q = [m(*x) for x in ((-2, .2), (2.6, .36), (-1, .58), (3.4, .74), (-4, .82))]; [cizik(T, Q[i], Q[i + 1], d=1, g=g) for i in range(4)]; [T.nokta(x, max(1, y), 'altin', 3 if i % 2 else 2, 9) for i, (x, y) in enumerate(Q)]
    for x, y in ((-3.6, 9.4), (1.4, 12), (3.4, 8.4)): T.nokta(*G(x, y), 'altin', 2, 10)
    plaka(T, [G(-6, 12), G(-5, 18), G(-1, 16), G(3, 15), G(8, 18.4), G(7.6, 13), G(3, 10.4)], C, 12, 1.4, 1, .06); cizgi(T, G(-5, 17.6), G(-1, 15.6), G(3, 14.6), G(7.6, 18), m='altin', t=2, z=12.6)   # ön yaka
    # ay tutulması
    c = R(1.6, .4); u = p['ha']; T.elips(c, 6.2, 6.2, 'altin', 14, kay=-.2); el(T, np.hypot(T.X - c[0], T.Y - c[1]) < 6.1, 'altin', max(0, 2 - q), 40); el(T, np.hypot(T.X - c[0] - .5, T.Y - c[1] + .5) < 4.9, 'gece', 0, 41)
    if q < 2:
        w = yon(p['isn'], 5.4); el(T, np.hypot(T.X - c[0] - w[0], T.Y - c[1] - w[1]) < 1.7, 'altin', 3, 42)
        for i in range(8 if u > .4 else 4): a = p['isn'] + i * (45 if u > .4 else 90); isik(T, top(c, yon(a, 7)), top(c, yon(a, 7.4 + 3. * u + (i % 2) * u)), m='altin', t=1 + (u > .4) * (i % 2 == 0), z=39)
    # çarpık asa: tepesinde hilal
    if p['es']:
        l = [(-23, .6), (-12, -1.2), (-3, .8), (6, -.8), (14, 1.4), (20, -.4), (23, 1)]; [T.kapsul(S(*l[i]), S(*l[i + 1]), 1.3, 1.2, 'ahsap', -5) for i in range(6)]; T.cokgen([S(14, 1.4), S(16, 4.6), S(12.6, 1.4)], 'ahsap', 2, -5)
        for i in range(7): a0, a1 = 150 + i * 34.3, 150 + (i + 1) * 34.3; b = lambda a: S(28.6 + 5 * math.cos(math.radians(a)), .8 + 5 * math.sin(math.radians(a))); T.kapsul(b(a0), b(a1), .5 + 1.2 * math.sin(math.pi * i / 7), .5 + 1.2 * math.sin(math.pi * (i + 1) / 7), 'altin', -4.6)
    if p['hn']: T.kapsul(N(-3), N(2.4), .95, .95, 'siyah', 23); T.kapsul(N(3, -2.8), N(3, 2.8), 1., 1., 'altin', 24); T.cokgen([N(3.6, -1.8), N(10, -2.2), N(17.4, .4), N(10, 1.4), N(3.6, 1.8)], 'celik', 2, 23.6); cizik(T, N(4, .4), N(15, .4), d=1); T.elips(N(-3.8), 1.3, 1.3, 'altin', 24)
    kol(o1, p['e1'], 11, 16, 0)
    if p['kb']: kitap(T, p['kb'], p['ka'], 26, p['fn'], p['kk'])
    if p['top']: kure(T, p['ty'], p['top'], 'ruh', 50, 6 if p['top'] > 3 else 0)
    # ışınlanma: silüet incelir, yıldız tozuna dağılır
    if p['ic'] < 1:
        s = p['ic']; X = np.clip(np.floor((np.arange(T.w) + .5 - T.kx - k[0]) / s + T.kx + k[0]).astype(int), 0, T.w - 1)
        for n in 'zmtg': setattr(T, n, getattr(T, n)[:, X])
        yy, xx = np.mgrid[0:T.h, 0:T.w]; T.m[((xx * 7 + yy * 13 + (xx * yy) % 5) % 11 < (1 - s) * 9) & (T.g != 9999)] = -1
        for i in range(int(26 * (1 - s) + 6)): a = i * 137.5; r = 5 + (i * 7.3) % 17; T.nokta(k[0] + math.cos(math.radians(a)) * r * .8, 6 + (i * 11.7) % 50, ('altin', 'yildiz', 'ruh')[i % 3], 3, 60)
    return T
Y_ = lambda **q: I(**q) | dict(es=1, hn=0, hs=0, kb=(20, 34), ka=8, kk=1., ha=.2, isn=40, top=0, ty=(0, 0), ic=1.) | {a: v for a, v in q.items() if a in ('es', 'hn', 'hs', 'kb', 'ka', 'kk', 'ha', 'isn', 'top', 'ty', 'ic')}
y0 = Y_(k=(0, 17), eg=4, e1=(14, 22.6), e2=(-14.4, 22), on=(4, 0), ar=(-4, 0), sil=95); H = {}
H['bekle'] = [y0 | dict(k=(0, 17 - d * .4), eg=4 + d, e1=(14, 22.6 - d * .3), e2=(-14.4, 22 - d * .2), bas=d * 2, fn=(6, 0, -6, 0)[i], isn=40 + 22 * i, ha=(.1, .4, .7, .3)[i], kb=(20, 34 + (0, 1, 2, 1)[i]), ka=8 - 3 * d) for i, d in enumerate((0, .8, 1.5, .8))]
H['yuru'] = [y0 | adim(f, hiz=5, kal=1.8, boy=16.6, sek=.8) | dict(eg=10, e1=(15, 22 + .5 * math.sin(f * 2.1)), e2=(-13 + math.cos(f * 1.05), 22.4 + .6 * math.sin(f * 1.05)), sil=88 + 3 * math.sin(f * 1.05), fn=14 * math.sin(f * 1.05), isn=60 * f, ha=.3, kb=(22, 33.4 + 1.2 * math.sin(f * 1.05)), ka=4 + 4 * math.sin(f * 1.05 + 1)) for f in range(6)]
H |= tepki(y0, .92, vyukari=dict(e1=(12, 34), e2=(-16, 27), sil=122, kb=(25, 45), ka=44, ha=.6, fn=30), vorta=dict(eg=16, bas=6, e1=(13, 25), e2=(-14, 21), sil=104, kb=(20, 28), ka=66, kk=.9, fn=-24), vasagi=dict(e1=(15, 9), e2=(-11, 17), sil=76, kb=(27, 14), ka=-24, fn=16),
           havada=[dict(sil=128, kb=(17, 40), ka=80, fn=50), dict(sil=150, kb=(9, 40), ka=130, fn=70)], sersem=[dict(e1=(12, 9), e2=(-9, 21), sil=84, kb=(25, 5.4), ka=-6, fn=6, ha=.1), dict(e1=(13, 8), e2=(-9, 20.4), sil=82, kb=(25, 5.4), ka=-6, fn=-6, ha=.1)],
           acik=[dict(e1=(-6, 35), e2=(-19, 24), sil=132, kb=(20, 41), ka=60, fn=36, ha=.8), dict(e1=(-9, 25), e2=(-17, 16), sil=122, kb=(26, 18), ka=24, fn=10, ha=.1)], yerde=dict(e1=(-17, 7), e2=(-13, 3), sil=4, kb=(22, 5), ka=0, fn=70, ha=.1), olum=[dict(sil=112), dict(sil=60), {}, dict(ha=0)],
           cokus=[{}, dict(e1=(15, 4), e2=(-7, 15), sil=64, kb=(27, 5.2), ka=-4, ha=0), dict(e1=(20, 3), e2=(-3, 6), sil=20, kb=(31, 5), ka=0, ha=0), dict(e1=(21, 2.6), e2=(-6, 3), sil=2, kb=(33, 5), ka=0, ha=0)])
h = y0 | dict(k=(-4, 17.6), eg=-10, e1=(13, 27), e2=(-15, 33), sil=100, bas=-6, fn=-16, ha=.8, isn=90, kb=(17, 32), ka=4, kk=1.05, top=4.8, ty=(17, 47)); v = y0 | dict(k=(4, 14.6), eg=20, e1=(22, 29), e2=(-10, 20), sil=112, on=(11, 0), ar=(-8, 0), bas=-10, fn=34, ha=.5, isn=0, kb=(17, 17), ka=-14, kk=.12, top=1.9, ty=(31, 30))
H['top'] = [ara(y0, h, .5) | dict(top=2.2, ty=(18, 42), kb=(18, 32), ha=.5), h, h | dict(k=(-5, 18), eg=-13, top=6.6, ty=(17, 49), ha=1.1, isn=125, e1=(13, 28), e2=(-16, 34.6), fn=-6), v, v | dict(top=0, eg=16, k=(4, 15), e1=(21, 25), kb=(17, 15.4), kk=.05, ha=.2, fn=-10), ara(v, y0, .55) | dict(top=0, kk=.6, kb=(19, 26))]
d = y0 | dict(es=0, kb=None); v = d | dict(k=(9, 14.4), eg=30, e1=(29, 26), hs=-8, hn=1, e2=(-9, 25), on=(17, 0), ar=(-9, 0), ay=(0, -24), bas=-14, fn=44, ha=.6, isn=0)
h = d | dict(k=(-3, 18), eg=-10, e1=(-1, 42), hs=62, ag=1, hn=1, e2=(14, 28), on=(6, 0), ar=(-7, 0), bas=-4, fn=-20, ha=.9, isn=60)
H['kaybol'] = [y0 | dict(k=(0, 19), eg=0, e1=(9, 27), e2=(-9, 27), sil=92, kb=(12, 38), kk=.6, ic=.5, ha=1.1, fn=0), h | dict(ic=.5, k=(0, 19), e1=(5, 41)), h | dict(ic=.92), v, v | dict(k=(9, 13.8), eg=38, e1=(26, 16), hs=-34, fn=-10, ha=.2), y0 | dict(k=(3, 16), eg=12, e1=(17, 21), e2=(-10, 22), hs=-20, es=0, hn=1, kb=(16, 36), kk=.4, on=(9, 0), ar=(-6, 0))]
TUR['buyucu'] = (buyucu, H, ('havada',))
# --- Düşmüş Çırak: oyuncunun rig'i ve tırpanı; kül-kırmızı cüppe, köz atkı, pas tutmuş ağız, yırtık başlık, tek gözü sönük
import oyuncu
def cirak(p):
    T = oyuncu.ciz(p, Tuval(250, 160, 96, 28)); M = lambda a: T.m == AD.index(a); e = p['eg']; q = p.get('sn', 0)
    for a, b, t in (('cuppe2', 'kulkizil', 1), ('pelerin', 'kulkizil', 1), ('cuppe', 'kulkizil', 0), ('ruh', 'kor', 0), ('altin', 'pas', 0)): y = M(a); T.m[y] = AD.index(b); T.t[y] = np.maximum(T.t[y] - t, 0)
    T.m[M('celik') & (T.t <= 1)] = AD.index('pas'); c = top(top(p['k'], yon(90 - e, 14)), yon(90 - e - p['bas'], 9)); R = yerel(c, -e - p['bas'])
    y = _maske(T, [R(5, 18), R(4, 8.2), R(2.2, 6.6), R(.8, 4.4), R(-1.2, 6), R(-3., 2.8), R(-4.8, 4.2), R(-7.4, .8), R(-10, 1), R(-24, 0), R(-24, 18)]) & M('kulkizil') & (T.z > 8); T.m[y] = -1; T.z[y] = -1e9   # başlığın tepesi kopuk
    T.elips(R(-2., 2.8), 5.6, 5.2, 'kemik', 9.4, -e - p['bas'], .02); g = T.grup - 1; cizik(T, R(-3.6, 8), R(-2.4, 5.8), R(-4.2, 4.4), d=-2, g=g)   # altından çıkan kafatası
    w = kiv_cizgi(R(-6.4, 2.6), p['pel'] + 14, 3, 3.6, 8); kumas(T, w, [4.6, 4.4, 3.6, 2.4], 'kulkizil', 9, (0, 1, 2), ((.2, 3), (.75, 4.4)))   # sallanan başlık ucu
    S = sap(p['el'], p['sil'], p['ag']); T.kapsul(S(-17), S(27), 1.25, 1.25, 'ahsap', 8 if p['tut'] == 0 else -5)   # başlık silinince altında kalan sap
    g = R(2.6, -.4); T.nokta(g[0], g[1] + .5, 'kor' if q < 3 else 'gece', max(0, 3 - q), 99, 2, 1); T.nokta(g[0], g[1] - .5, 'kor' if q < 2 else 'gece', max(0, 2 - q), 99, 2, 1); g = R(6., -.6); T.nokta(g[0], g[1] + .5, 'pas' if q < 2 else 'gece', 1, 99); T.nokta(g[0], g[1] - .5, 'gece', 0, 99)
    return T
P_, O_ = oyuncu.P, oyuncu.A; oa = lambda a, b, t: oyuncu.ara({q: x for q, x in a.items() if q in b}, b, t)
s0 = P_(k=(0, 19.6), eg=13, el=(6, 18), sil=-153, ag=1, el2=-9, on=(7, 0), ar=(-6, 0), bas=8, pel=-106, kiv=-8, atki=-150, atk2=14); H = {}
H['bekle'] = [s0 | dict(k=(0, 19.6 - d * .5), eg=13 + d * 1.6, el=(6, 18 - d * .4), bas=8 + d * 3, pel=-106 - 2 * d, atki=-150 + 8 * d, atk2=14 - 7 * d) for d in (0, .8, 1.5, .8)]
def surukle(f): a = f * math.pi / 3; ay = lambda t: (8.6 * math.cos(t), max(0, 4.6 * math.sin(t))); o, r = ay(-a), ay(-a + math.pi); return s0 | dict(k=(1, 19 + 1.2 * abs(math.cos(a))), eg=19, el=(6 + 1.4 * math.sin(a), 18.4), sil=-155 + 3 * math.sin(a), on=o, ar=r, ay=(-13 if o[1] > 1 else 0, -13 if r[1] > 1 else 0), bas=3, pel=-132 + 7 * math.sin(2 * a), kiv=-4 + 5 * math.cos(a), atki=-172 + 8 * math.cos(a), atk2=16 * math.sin(a))   # oyuncunun koşusunun ağır hâli: tırpanı sürükler
H['yuru'] = [surukle(f) for f in range(6)]
def sn_(l, *t): return [x | dict(sn=y) for x, y in zip(l, t)]
H['vyukari'] = [O_['vuruldu'][0] | dict(k=(-4, 19), el=(9, 31), sil=34)]; H['vorta'] = [O_['siper'][0] | dict(k=(-4, 16), eg=8, bas=10, el=(11, 25), sil=106)]; H['vasagi'] = [O_['vuruldu'][1] | dict(k=(-1, 13), eg=40, el=(14, 12), sil=-14, ag=-1, el2=(3, 6), on=(8, 0))]
hv = dict(on=(13, 20), ar=(8, 12), ay=(40, 30)); H['havada'] = [P_(k=(-2, 17), eg=-62, el=(-9, 35), sil=106, el2=(-22, 23), bas=-20, pel=-30, kiv=14, atki=30, **hv), P_(k=(0, 15), eg=-84, el=(-15, 30), sil=140, el2=(-23, 11), bas=-14, pel=10, kiv=10, atki=70, **(hv | dict(on=(15, 16), ar=(15, 9))))]
H['sersem'] = sn_([x | dict(el=(12, 14 - i), sil=-20, ag=-1) for i, x in enumerate(O_['sersem'])], 1, 1); yt = P_(k=(-5, 5), eg=-84, el=(-4, 11), sil=6, ag=-1, el2=(-22, 5), on=(12, 2), ar=(8, 0), ay=(70, 60), bas=-12, pel=176, kiv=0, atki=176, atk2=4); H['yerde'] = sn_([yt], 1)
ol = O_['olum']; ou = ol[5] | dict(ag=-1, el=(20, 4)); H['olum'] = sn_([ol[0], ol[2], oa(ol[2], ou, .6), ou], 1, 1, 2, 3); H['cokus'] = sn_([H['sersem'][1], oa(H['sersem'][1], ol[2], .7) | dict(ag=-1, sil=-12), oa(ol[2], ou, .55) | dict(ag=-1, sil=-4), ou], 1, 1, 2, 3)   # oyuncunun kendi ölümü
H['acik'] = [P_(k=(-4, 18), eg=-26, el=(-6, 36), sil=126, el2=(-18, 26), on=(9, 0), ar=(-10, 0), ay=(16, 0), bas=-16, pel=-64, kiv=10, atki=-20), P_(k=(-3, 16), eg=-14, el=(-12, 26), sil=170, el2=(-16, 13), on=(9, 0), ar=(-11, 0), ay=(10, 0), bas=6, pel=-84, atki=-80)]
al = lambda b, l, y=0: [q | dict(k=(q['k'][0] + b, q['k'][1] + y), el=(q['el'][0] + b, q['el'][1] + y), on=(q['on'][0] + b, q['on'][1])) for q in l]   # tırpan ucu kutuya varsın diye ileri kaydırır
hk, hv1, hs = O_['hafif3'][1], *al(4, O_['hafif1'][2:4]); H['uclu'] = [oa(s0, hk, .5) | dict(ag=1, sil=172), hk, hk | dict(k=(-6, 22.4), sil=174, el=(-9, 38.6), atki=-70), hv1 | dict(el=(24, 25)), hs | dict(el=(19, 19), sil=-40), oa(hs, s0, .5) | dict(sil=84, el=(13, 27))]
kk = O_['kosuv']; H['kosu'] = [oa(s0, kk[0], .6) | dict(sil=-166), kk[0], kk[1] | dict(k=(3, 13.4), sil=184), kk[2] | dict(k=(11, 13)), kk[3], oa(kk[3], s0, .5) | dict(ag=1, sil=110, el=(12, 27))]
g1, g2 = O_['agir'][3], O_['agir'][4]; gh = g1 | dict(k=(-3, 23), eg=-16, el=(-3, 45), sil=140, on=(7, 1), ar=(-8, 0), ay=(16, 0), pel=-74, kiv=16); gv = al(6, [g2])[0] | dict(el=(42, 21), ar=(-10, 0)); H['agir'] = [oa(s0, gh, .5) | dict(sil=188), gh, gh | dict(k=(-4, 23.6), eg=-20, el=(-6, 45), sil=150, pel=-60), gv, gv | dict(k=(20, 11), el=(41, 18), sil=-8, pel=172, atki=165), oa(gv, s0, .5) | dict(sil=36, el=(24, 25))]
th = s0 | dict(k=(-4, 18), eg=-8, el=(-6, 33), sil=128, on=(7, 0), ar=(-9, 0), bas=8, atki=-60, pel=-70); tv = al(6, [O_['hafif1'][2]])[0]   # imza: senin yeteneğini kendi tırpanıyla taklit eder
H['taklit'] = [oa(s0, th, .5), th, th | dict(k=(-5, 17.4), sil=138, el=(-8, 34)), tv | dict(el=(26, 25)), tv | dict(el=(20, 17), sil=-46), oa(tv, s0, .5) | dict(sil=84, el=(13, 27))]
TUR['cirak'] = (cirak, H, ('havada',))
def gorsel(t, a, i):
    f, h, u = TUR[t]; T = f(h[a][i]); return T.bitir(taban=-99 if u == 1 or u != 0 and a in u else -4), T.kx, T.h - T.ky
def atlas(t): return {f'{t}_{a}_{i}': gorsel(t, a, i) for a, ps in TUR[t][1].items() for i in range(len(ps))}
ATLAS = {t: (lambda t=t: atlas(t)) for t in TUR}
