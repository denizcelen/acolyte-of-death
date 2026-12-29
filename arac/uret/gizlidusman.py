# İsteğe bağlı iki alanın kendi düşmanları: Yalan Sandık (Sığınak'ın altı) ve Suskun (çan kulesi). Ortak parçalar iskelet.py'de, pozlar bolgeli.py'deki gibi.
from iskelet import *
from bolgeli import yur, nefes, s_, c_
from yenidusman import I
TUR = {}
# --- Yalan Sandık: uykuda gerçek sandığın aynısı (oyun sandik_0'ı çizer); uyanınca kapağı çene, kenarı diş, dibi ince kemik bacak, içinden kadife dil
def yalan(p):
    T = Tuval(190, 130, 84, 28); q = -p['eg']; G = yerel(p['k'], q); L = yerel(G(-14.4, 9.6), q + p['kp']); a = p['kp']
    bacaklar(T, p, 7.4, 1.7, 'kemik', None, 'kemik', 7.6, 1, 4., 1.4)
    if a > 6: T.cokgen([G(-13.6, 8.6), G(13.6, 8.6), L(27, .6), L(14, 1.6)], 'kadife', 0, 4); T.cokgen([G(-12, 9), G(9, 9), L(18, .6)], 'gece', 0, 4.4)
    plaka(T, [G(-14.4, 9.4), G(14.4, 9.4), G(13.6, .4), G(-13.4, .4)], 'ahsap', 8, 1.5, 1); g = T.grup - 1; cizik(T, G(-14, 5), G(14, 5), g=g); leke(T, [G(-14, 3), G(14, 3), G(13.6, 0), G(-13.4, 0)], -1, g)
    for x in (-9.6, 8.4): plaka(T, [G(x - 1.4, 9.6), G(x + 1.4, 9.6), G(x + 1.4, .2), G(x - 1.4, .2)], 'demir', 10, .9, 2)
    plaka(T, [L(-.4, 0), L(29, 0), L(28.4, 4.6), L(21, 8.4), L(7, 8.8), L(.4, 5)], 'ahsap', 12, 1.5, 2); g = T.grup - 1; cizik(T, L(1, 3), L(28, 2.8), g=g); cizik(T, L(5, 6.4), L(23, 6), g=g)
    kemik(T, L(9, 4.8), L(20, 4.4), 1., 14); kemik(T, L(14.6, 7.6), L(14.2, 1.8), 1., 14.2)
    if a > 6:   # dişler: üstte uzun, altta kısa
        for i in range(7): x = 3 + i * 3.8; b = 3.2 + (i % 2) * 1.6 + (i > 4) * 1.; T.cokgen([L(x, .4), L(x + 2.6, .4), L(x + 1.4, -b)], 'kemik', 3 if i % 2 else 2, 15, False)
        for i in range(6): x = -10.6 + i * 4.; b = 2.4 + (i % 2) * 1.4; T.cokgen([G(x, 9.2), G(x + 2.6, 9.2), G(x + 1.2, 9.4 + b)], 'kemik', 3 if i % 2 else 2, 11.4, False)
        T.grup += 1
        if p['sn'] < 3:   # içeride iki göz
            for x, y in ((-5, 13.4), (.4, 14.4)): c = G(x, y * min(1., .6 + a / 90)); T.elips(c, 1.5, 1.9, 'kor', 5); T.nokta(c[0], c[1], 'kor', max(0, 3 - p['sn']), 40)
    if p['dl'] > 1:   # dil
        l = kiv_cizgi(G(3, 9.6), p['da'] + q, 8, p['dl'] / 8, p['dk'], 9, 1.2); T.serit(l, [4.2, 4.6, 4.4, 4., 3.8, 3.6, 3.8, 3.2, 1.6], 'kadife', 16, (1, 2, 3, 2)); T.grup += 1
    c = G(14.2, 7.4); T.elips(c, 2.4, 2.6, 'kemik', 17); T.elips(top(c, (.6, .4)), .8, .9, 'gece', 20)   # kilit: kafatası
    return T
Y = lambda **q: I(**q) | dict(kp=0, dl=0, da=20, dk=-6) | {a: v for a, v in q.items() if a in ('kp', 'dl', 'da', 'dk')}
b = Y(k=(0, 7), eg=0, on=(8, 0), ar=(-8, 0), e1=(0, 0), e2=(0, 0), kp=14); H = {}
H['bekle'] = nefes(b, kp=lambda d: 12 + d * 10, dl=lambda d: 6 + d * 3); H['yuru'] = [b | dict(k=(1, 7 + 4 * abs(s_(f * math.pi / 3))), eg=8 * s_(f * math.pi / 3), on=(8 + 5 * c_(f * math.pi / 3), max(0, 5 * s_(f * math.pi / 3))), ar=(-8 - 5 * c_(f * math.pi / 3), max(0, -5 * s_(f * math.pi / 3))), kp=16 + 14 * abs(c_(f * math.pi / 3)), dl=8) for f in range(6)]
g_ = lambda **q: b | q
H.update(vyukari=[g_(k=(-3, 11), eg=-26, kp=52, on=(9, 4), dl=12, da=70)], vorta=[g_(k=(-6, 7), eg=-10, kp=34, dl=10)], vasagi=[g_(k=(-2, 4), eg=10, kp=4)],
         havada=[g_(k=(0, 10), eg=-50, kp=60, on=(12, 16), ar=(-2, 14), dl=14, da=90), g_(k=(0, 12), eg=-110, kp=40, on=(10, 20), ar=(-6, 22), dl=10, da=110)],
         sersem=[g_(k=(0, 3), eg=4, kp=26, dl=16, da=-20, dk=-10, sn=1), g_(k=(1, 2.6), eg=7, kp=20, dl=17, da=-26, dk=-10, sn=1)], acik=[g_(k=(-2, 6), eg=-12, kp=74, dl=15, da=60), g_(k=(-1, 6), eg=-4, kp=50, dl=12, da=30)],
         yerde=[g_(k=(-2, 14), eg=-176, kp=20, on=(8, 22), ar=(-8, 21), dl=8, da=170, sn=1)])
H['olum'] = [g_(k=(-2, 12), eg=-40, kp=70, on=(10, 8), dl=12, da=80, sn=1), g_(k=(-3, 13), eg=-110, kp=60, on=(10, 18), ar=(-6, 20), sn=2), g_(k=(-3, 14), eg=-176, kp=34, on=(8, 20), ar=(-8, 19), dl=10, da=170, sn=3), g_(k=(-3, 13.4), eg=-178, kp=8, on=(9, 16), ar=(-9, 15), sn=3)]
H['cokus'] = [H['sersem'][1], g_(k=(0, 2), eg=4, kp=40, dl=18, da=-20, sn=2), g_(k=(0, 1), eg=2, kp=14, sn=3), g_(k=(0, .4), eg=0, kp=0, sn=3)]
h = g_(k=(-5, 5), eg=-22, kp=70, on=(6, 0), ar=(-10, 0), dl=10, da=60); v = g_(k=(12, 11), eg=16, kp=6, on=(16, 4), ar=(2, 6), dl=0)
H['isir'] = vur(b, h, v, v | dict(k=(11, 7), eg=20, kp=3, on=(17, 0), ar=(3, 0)), dict(kp=80, k=(-6, 4.6)))
h = g_(k=(-4, 6), eg=-14, kp=62, dl=9, da=90, dk=4); v = g_(k=(2, 6), eg=8, kp=44, dl=46, da=16, dk=-5)
H['yut'] = vur(b, h, v, v | dict(dl=34, da=8), dict(dl=12, kp=70))
h = g_(k=(0, 4), eg=4, kp=2, on=(9, 0), ar=(-9, 0)); v = g_(k=(-2, 8), eg=-12, kp=66, dl=8, da=60)
H['tukur'] = vur(b, h, v, v | dict(kp=50), dict(k=(0, 3), kp=0))
TUR['yalan'] = (yalan, H, ('havada', 'olum', 'yerde'))
# --- Suskun: ince uzun keşiş; başı, dili sökülüp ağzı kemik iplikle dikilmiş tunç bir çan; geniş yenler, beli zincirli
def suskun(p):
    T = Tuval(170, 156, 78, 28); k, e = p['k'], p['eg']; G = yerel(k, -e); bacaklar(T, p, 9.6, 2.4, 'gece', None, 'deri', 1.8, -1, 4.6, 2.)
    o1, o2 = G(3.2, 17), G(-3., 17.4)
    d2, h2 = uzuv(T, o2, p['e2'], 10.4, 10.6, (3.2, 3., 3.8), 'tul', -4, 3); T.elips(h2, 2., 1.9, 'kemik', 4)
    cuppe_(T, G, p, 'siyah', 1, gen=(9.6, 11.6, 14.4, 18.6), ust=17.4, tonlar=(0, 1, 2, 1, 2, 0)); T.elips(G(0, 16.4), 7.2, 3.4, 'siyah', 2, -e)
    kumas(T, etek(G, 3.4, 15, 24, e, 5, p['fn'] * .1), [3.2, 3.8, 4.2, 4.2, 3.8, 3], 'tul', 5, (1, 2, 2, 1), ((.25, 3), (.7, 2)))   # önlük
    zincir(T, [G(-5.8, 5), G(0, 3.4), G(6.4, 5)], 'tunc', 8, 1.2, 2.6)
    d1, h = uzuv(T, o1, p['e1'], 10.4, 10.6, (3.4, 3.2, 4.2), 'siyah', 10, 21); T.elips(h, 2.2, 2.1, 'kemik', 24)
    if p['pr']: T.kapsul(h, top(h, yon(p['sil'], 5.6)), .9, .6, 'kemik', 25)
    else: [T.kapsul(h, top(h, yon(p['sil'] + 26 - i * 17, 4.6)), .8, .5, 'kemik', 24 + i * .1) for i in range(4)]
    R = yerel(G(1.8, 21.4), -e * .5 - p['bas']); T.kapsul(G(.6, 17), R(0, 0), 3.2, 3., 'bez', 6)
    plaka(T, [R(-8.4, -1.4), R(8.8, -1.4), R(7., 2.6), R(5.8, 8.6), R(2.8, 13), R(-2.6, 13), R(-5.6, 8.6), R(-6.8, 2.6)], 'tunc', 14, 2.4, 2); g = T.grup - 1
    cizik(T, R(-6, 9), R(6, 9), g=g); cizik(T, R(-6.8, 3), R(7, 3), g=g); leke(T, [R(-8.4, -1.4), R(-3.4, -1.4), R(-2, 12.6), R(-5.6, 8.6)], -1, g); cizik(T, R(-1.4, 13), R(-3, 8), R(-1.8, 5), g=g)
    T.kapsul(R(-9, -1.8), R(9.4, -1.8), 1.5, 1.5, 'tunc', 16); halka(T, R(0, 15.4), 2.6, 2.6, 1.3, 'demir', 13)
    isik(T, R(.6, .8), R(7, .8), m='gece', t=0, z=30); [isik(T, R(x, -.4), R(x, 2.2), m='kemik', t=2, z=31) for x in (1.4, 3.8, 6.2)]   # dikili ağız
    if p['sn'] < 3: isik(T, R(3, 6), R(6, 6.2), m='gece', t=0, z=30); T.nokta(*R(4.8, 6.1), 'lila', 3 - p['sn'], 40)
    return T
S = lambda **q: I(**q) | dict(pr=0) | {a: v for a, v in q.items() if a in ('pr',)}
b = S(k=(0, 20), eg=6, e1=(12, 24), e2=(-7, 19), on=(4, 0), ar=(-5, 0), sil=20); H = {}
H['bekle'] = nefes(b); H['yuru'] = yur(b, hiz=6, kal=3, boy=19, sek=1., eg=3, e1=lambda t: (12 + 2 * c_(t), 24), e2=lambda t: (-7 - 2 * c_(t), 19)); H |= tepki(b, 1.04)
h = b | dict(k=(-4, 19), eg=-10, e1=(-9, 30), e2=(-11, 20), sil=150, on=(6, 0), ar=(-10, 0)); v = b | dict(k=(8, 17), eg=22, e1=(30, 28), e2=(-9, 22), sil=60, on=(15, 0), ar=(-9, 0), ay=(0, -20), bas=-10)
H['avuc'] = vur(b, h, v, v | dict(e1=(27, 21), eg=26), dict(e1=(-12, 32)))
h = b | dict(k=(-3, 20), eg=-6, e1=(6, 14), e2=(-13, 30), sil=-60, on=(5, 0), ar=(-9, 0)); v = b | dict(k=(3, 15), eg=16, e1=(20, 8), e2=(-15, 14), sil=-10, on=(11, 0), ar=(-10, 0), bas=10)
H['etek'] = vur(b, h, v, v | dict(e1=(-6, 9), e2=(16, 12)), dict(e1=(3, 12)))
h = b | dict(k=(0, 21), eg=-2, e1=(9, 41), e2=(-15, 31), sil=88, pr=1, bas=4); v = h | dict(eg=6, e1=(12, 40), e2=(-20, 26), bas=-8)
H['sus'] = vur(b, h, v, v | dict(e1=(22, 30), sil=20), dict(e1=(9, 42), k=(0, 22)))
TUR['suskun'] = (suskun, H, ('havada',))
def gorsel(t, a, i):
    f, h, u = TUR[t]; T = f(h[a][i]); return T.bitir(taban=-99 if a in u else -4), T.kx, T.h - T.ky
def atlas(t): return {f'{t}_{a}_{i}': gorsel(t, a, i) for a, ps in TUR[t][1].items() for i in range(len(ps))}
ATLAS = {t: (lambda t=t: atlas(t)) for t in TUR}
