# Simgeler: özler, tılsımlar, nitelikler, eşya, durum, harita, kontrolcü tuşları, iki dokunmatik düğme, logo ve menü süsleri (silah_* ve yet_* silahlar.py'de; aynı dil).
# Büyük simge 22×22, kök sol üst (0,0): çizimler (0,0) ortalı, ±10 içinde kalır; koyu dış çizgi, saydam zemin. Küçükler ve yazılar elle dizilmiş piksel.
import numpy as np
from iskelet import *
from efekt import Alan, renk, dugme
from nesneler import cok, kuyruk, ates, koy, pal, mumcuk, KP, RUH8, KOR8, LIL8, BUZ8, KAFA as KAFA_
CIZ = {'ikon': {}}
def simge(ad, n=0):   # @simge('oz', 4): oz_0…oz_3 · @simge('tas'): tas
    def k(f): CIZ['ikon'].update({(f'{ad}_{i}' if n else ad): (f, i) for i in range(max(1, n))}); return f
    return k
def son(T): return T if isinstance(T, tuple) else (T.bitir(taban=-99), 0, 0) if isinstance(T, Tuval) else (T.a, 0, 0)
def Y(): return Tuval(22, 22, 11, 11)
def ust_(T, *l):   # Tuval'i basar, üstüne elle piksel ekler: l = (x, y üst orta, satırlar, palet)
    A = Alan(T.w, T.h, T.kx, T.ky); A.a[:] = T.bitir(taban=-99); [koy(A, s, p, x, y) for x, y, s, p in l]; return A
def pik(A, c, *p):   # tek tek pikseller: p = (x, y) sol alt köşesi
    for x, y in p: A.a[int(A.a.shape[0] - A.ky - 1 - y), int(A.kx + x)] = c
    return A
# ============ ÖZLER: kor, buz, kan, çan ============
@simge('oz', 4)
def _(i):
    if i == 0:   # kor: kıvrık alev, göbeği ak
        A = Alan(22, 22, 11, 11); ates(A, [((0, -7), 94, 17.6, 6.6, .4, 16, 0), ((-3.4, -6), 112, 11, 3.6, 2, 14, 0), ((3.6, -6), 66, 11.4, 3.4, 4, 14, 0)], KOR8[2:8], ((1., 1.), (.84, .88), (.66, .72), (.48, .56), (.3, .4), (.16, .26)), 1.7); m = np.hypot(A.X / 6.8, (A.Y + 4.2) / 5) < 1; A.boya(m & (A.a[..., 3] == 0), KOR8[2]); A.boya(A.Y < -9, (0, 0, 0, 0)); return A.disla()
    if i == 1:   # buz: altı kollu kırağı yıldızı
        T = Y()
        for k in range(6): a = 90 + 60 * k; kristal(T, yon(a, 2), a, 7.6, 1.9, 4 + k % 2, 'buz', (0, 2, 3)); [T.kapsul(yon(a, 5), top(yon(a, 5), yon(a + s * 55, 3.4)), 1., .5, 'buz', 3) for s in (-1, 1)]
        T.elips((0, 0), 2.6, 2.6, 'buz', 12, 0, .3); return T
    if i == 2:   # kan: ağır damla, içinde ay gibi parıltı
        A = Alan(22, 22, 11, 11); g = lambda k: (np.hypot(A.X, A.Y + 3.4) < 6.8 * k) | ((np.abs(A.X) < (10 - A.Y) * .5 * k) & (A.Y > -1) & (A.Y < 9.6 * k)); [A.boya(g(k), LIL8[t]) for k, t in ((1., 1), (.84, 3), (.62, 4))]
        h = np.hypot(A.X, A.Y + 3.4); A.boya((h < 5) & (np.hypot(A.X - 1.8, A.Y + 1.8) > 4.6), LIL8[2]); A.boya((h < 4.6) & (np.hypot(A.X + 1.4, A.Y + 4.8) > 4.8) & (A.X > 0), LIL8[6]); pik(A, LIL8[7], (2, 0), (3, -1), (3, -2)); return A.disla()
    T = Y(); T.cokgen([(-6.8, -5.4), (6.8, -5.4), (4.6, -1), (4., 4.4), (2, 7), (-2, 7), (-4., 4.4), (-4.6, -1)], 'altin', 2, 2)   # çan: çalan altın çan, iki yanında ses
    leke(T, [(-7, -6), (-4.6, -1), (-4, 4.4), (-2, 7), (-1.4, 7), (-2.6, 0), (-3.6, -6)]); leke(T, [(2, -4), (1.6, 3), (.6, 6), (2, 6), (3.2, 3), (4, -4)], 1); T.kapsul((-6.6, -5.6), (6.6, -5.6), 1.3, 1.3, 'altin', 5); T.elips((0, -7.8), 1.8, 1.7, 'altin', 1); halka(T, (0, 8), 2., 1.9, 1., 'altin', 1); cizik(T, (-4, -1), (4, -1), d=-1, g=0)
    A = ust_(T)
    for s in (-1, 1): d = np.hypot(A.X, A.Y - .5); A.boya((np.abs(d - 9.6) < .6) & (A.X * s > 0) & (np.abs(A.Y - 1) < 4) & (A.a[..., 3] == 0), renk('kor', 3))
    return A
# ============ TILSIMLAR: on sekizi de ayrı silüet ============
@simge('tilsim_0')
def _(i):   # çatlak çan: saplı el çanı, yana yatık, ağzından tepesine yarık
    T = Y(); R = yerel((0, -.6), -16); T.kapsul(R(0, 5), R(0, 9.4), 1.5, 1.2, 'ahsap', 4); T.cokgen([R(-6.8, -6.6), R(6.8, -6.6), R(4.8, -2.4), R(4, 2.4), R(2, 5), R(-2, 5), R(-4, 2.4), R(-4.8, -2.4)], 'tunc', 1, 2); leke(T, [R(.6, -6), R(.4, 5), R(2, 5), R(4, 2), R(6, -6)], 1); T.kapsul(R(-6.6, -6.6), R(6.6, -6.6), 1.2, 1.2, 'tunc', 5); T.elips(R(1, -8.2), 1.5, 1.4, 'demir', 1)
    for a, b, w in (((2.6, -8), (1, -4.4), 1.2), ((1, -4.4), (2.6, -2), .9), ((2.6, -2), (.6, 1.6), .7)): T.kapsul(R(*a), R(*b), w, w * .8, 'gece', 20)
    return T
@simge('tilsim_1')
def _(i):   # kül kesesi: boğazı bağlı kese, ağzından kül tüter
    T = Y(); T.elips((0, -4), 7.6, 5.6, 'deri', 2, 0, .1); T.elips((-3, -3), 4.6, 5, 'deri', 1); T.cokgen([(-3.4, 0), (3.4, 0), (4.6, 5), (2, 3.6), (.4, 5.6), (-1.6, 3.6), (-4.4, 5)], 'deri', 2, 4); T.kapsul((-3.6, 1), (3.6, 1), 1.1, 1.1, 'altin', 8); T.kapsul((3, .6), (5.4, -3), .7, .7, 'altin', 8); cizik(T, (-4, -3), (-5, -7), d=-1, g=0); cizik(T, (1, -2), (2, -6), d=-1, g=0)
    A = ust_(T); [A.boya((np.hypot(A.X - x, A.Y - y) < r) & (A.a[..., 3] == 0), renk('kayatas', t)) for x, y, r, t in ((-1, 7.2, 2.2, 2), (2.6, 8.4, 1.5, 3), (-4, 9, 1.1, 2), (6, 9.4, .8, 3))]; return A.disla()
@simge('tilsim_2')
def _(i):   # kan taşı: demir pençede yüzlü kızıl taş
    T = Y(); P = [(0, -9), (-7, -1), (-5, 5), (0, 7.4), (5, 5), (7, -1)]; T.cokgen(P, 'kan', 1, 3); [T.cokgen(p, 'kan', t, 3.1, False) for p, t in (([(-7, -1), (-5, 5), (-2.4, 1.6)], 1), ([(-5, 5), (0, 7.4), (5, 5), (2.4, 1.6), (-2.4, 1.6)], 3), ([(5, 5), (7, -1), (2.4, 1.6)], 2), ([(-2.4, 1.6), (2.4, 1.6), (0, -9)], 2), ([(-7, -1), (-2.4, 1.6), (0, -9)], 0))]
    for s in (-1, 1): T.kapsul((s * 3, 9), (s * 7.6, 6), 1.2, 1.1, 'demir', 6); T.kapsul((s * 7.6, 6), (s * 6.6, 2.6), 1.1, .5, 'demir', 6)
    T.kapsul((-3, 9), (3, 9), 1.2, 1.2, 'demir', 6); T.nokta(2, 5, 'kemik', 3, 40, 2, 1); return T
@simge('tilsim_3')
def _(i):   # karga tüyü: çapraz, koyu mavi, ucu yarık
    T = Y(); n = [(-8.6, -9), (-5.6, -5), (-1.6, 0), (3, 4.6), (8.4, 9)]; w = (.2, 2.6, 4.4, 4., .4); s, o = [], []
    for k, q in enumerate(n): a = aci(n[max(0, k - 1)], n[min(4, k + 1)]) + 90; s.append(top(q, yon(a, w[k]))); o.append(top(q, yon(a, -w[k])))
    T.cokgen(s[1:] + n[1:][::-1], 'tuy', 2, 2, False); T.cokgen(o[1:] + n[1:][::-1], 'tuy', 1, 2, False); T.grup += 1; [T.kapsul(a, b, .75, .6, 'kemik', 6) for a, b in zip(n, n[1:])]
    for a, b in (((-5.6, 1.4), (-3, 1.6)), ((1.2, 7.6), (2, 5)), ((4.6, .6), (2.4, 1.6))): T.kapsul(a, b, .9, .3, 'gece', 9)
    [cizik(T, top(q, yon(133, 3)), q, d=1, g=0) for q in ((-3, -1.4), (1, 3), (5, 6.6))]; return T
@simge('tilsim_4')
def _(i):   # paslı halka: kalın yüzük, bir yerinden kopuk; pul pul pas
    T = Y(); halka(T, (0, 0), 9, 9, 3.9, 'pas', 2, 0); g = T.grup - 1; leke(T, [(-9, 2), (-4, 9), (-2, 6), (-6, 1)], 1, g); [leke(T, [(x, y), (x + 2.4, y + .6), (x + 1.4, y + 2.4)], d, g) for x, y, d in ((5, 3, -1), (-7, -5, -1), (2, -8, 1), (-1, 6, -1), (6, -4, 1))]
    A = ust_(T); A.boya(cok(A, [(2.6, -3), (5.6, -11), (1, -11), (0, -4)]), (0, 0, 0, 0)); return A.disla()
@simge('tilsim_5')
def _(i):   # kor tanesi: boydan boya yarılmış kömür; yarığı kor dolu, tepesinden tek alev kaçar
    A = Alan(22, 22, 11, 11); ates(A, [((-.6, 0), 96, 10.4, 4.6, 1, 14, 0), ((3.6, 0), 74, 6.4, 2.4, 3, 14, 0)], KOR8[3:8], ((1., 1.), (.74, .8), (.5, .6), (.3, .4)), 1.4); A.disla()
    T = Y(); plaka(T, [(-8.4, -5), (-7.4, 0), (-3.4, 3), (1.6, 2.2), (6.6, 1.4), (8.6, -3), (5.4, -8.6), (-3, -9.4)], 'siyah', 2, 2.2, 1); a = T.bitir(taban=-99); m = a[..., 3] > 0; A.a[m] = a[m]
    for r, c in ((1.5, KOR8[2]), (1., KOR8[4]), (.5, KOR8[6])): cat = [(-8, -2.4), (-4.6, -1.4), (-2.2, -4.2), (1.6, -2.8), (4, -5.4), (7.4, -4.6)]; [A.cizgi(cat[k], cat[k + 1], r * (.5 + .5 * (0 < k)), r * (.5 + .5 * (k < 3)), c) for k in range(5)]
    A.boya((A.a[..., 3] > 0) & (np.abs(A.X) > 9.4), (*CIZGI, 255)); return A
@simge('tilsim_6')
def _(i):   # ay kırığı: kopuk hilal, ucundan ayrılan iki parça
    A = Alan(22, 22, 11, 11); m = (np.hypot(A.X + .4, A.Y) < 9.6) & (np.hypot(A.X - 4.6, A.Y - 2.2) > 7.6); A.boya(m, renk('kemik', 1)); A.boya(m & (np.hypot(A.X + .4, A.Y) < 8.4) , renk('kemik', 2)); A.boya(m & (np.hypot(A.X - 4.6, A.Y - 2.2) < 9.6), renk('kemik', 3)); [A.boya(m & (np.hypot(A.X - x, A.Y - y) < r), renk('kemik', 1)) for x, y, r in ((-6, -2, 1.5), (-3, -6.4, 1.2), (-5.4, 4, 1.1))]
    A.boya(cok(A, [(2.4, -11), (3.6, -7.4), (2.4, -5), (4, -3), (11, -3), (11, -11)]), (0, 0, 0, 0)); [A.boya(cok(A, p), renk('kemik', t)) for p, t in (([(4.6, -8), (6.4, -5), (8.6, -6.4), (7, -9)], 2), ([(7.4, -2.4), (9.6, -1), (9, -3.6)], 3), ([(4.6, -8), (7, -9), (6.4, -7)], 1))]; return A.disla()
@simge('tilsim_7')
def _(i):   # ölü göz: süt gibi iris, kopuk sinirler sarkar
    T = Y(); [T.kapsul(a, b, r, r * .7, 'kulkizil', 1) for a, b, r in (((-2, -4), (-4, -9), 1.2), ((1, -5), (1.4, -9.4), 1.), ((3, -3), (6.4, -8), 1.1))]; T.elips((0, 2), 7.8, 7.4, 'kemik', 3); T.elips((1.4, 2.4), 4.2, 4.4, 'curuk', 9, 0, .1); T.elips((1.8, 2.6), 2., 2.4, 'gece', 14)
    isik(T, (-7, 2), (-5, 3.4), (-3.4, 2.4), m='kulkizil', t=2); isik(T, (-5, 3.4), (-4.4, 5.4), m='kulkizil', t=2); isik(T, (4.6, 8), (3.4, 6.4), m='kulkizil', t=2); T.nokta(3, 4, 'kemik', 3, 100, 2, 2); return T
@simge('tilsim_8')
def _(i):   # rüzgâr düğümü: denizci düğümü atılmış kalın ip, içinden esen iki kıvrım
    T = Y(); I = 'saman'; T.kapsul((-9, -8.6), (-3.4, -3.6), 1.9, 2.1, I, 3); T.kapsul((-3.4, -3.6), (4.4, -.4), 2.1, 2.1, I, 9); T.kapsul((9, -8.6), (3.4, -3.6), 1.9, 2.1, I, 3); T.kapsul((3.4, -3.6), (-4.4, -.4), 2.1, 2.1, I, 5)
    L_ = [(-4.4, -.4), (-6.6, 2.6), (-5.2, 6), (0, 7.6), (5.2, 6), (6.6, 2.6), (4.4, -.4)]; [T.kapsul(a, b, 2.1, 2.1, I, 6) for a, b in zip(L_, L_[1:])]; [cizik(T, (x - 1, y - 1.4), (x + 1, y + 1.4), d=-1, g=0) for x, y in ((-7.4, -7.4), (-4.8, -5), (7.4, -7.4), (4.8, -5), (-6.4, 2.6), (-4, 6.4), (0, 7.6), (4, 6.4), (6.4, 2.6), (-1, -2.4), (2, -1.4))]
    A = ust_(T); K = (*CIZGI, 255)
    for n in ([(-10, 3.4), (-6, 4), (-1, 2.4), (2.6, 3), (3, 4.8), (1.2, 5)], [(-2, -6.4), (2, -7), (6.4, -5.4), (9.6, -2.4), (9, .6), (7.2, 0)]): kuyruk(A, n, [.9, 1.3, 1.5, 1.4, 1.3, 1.1], K); kuyruk(A, n, [.2, .5, .7, .7, .6, .4], RUH8[6])
    return A
@simge('tilsim_9')
def _(i):   # ağır zincir: dikenli topuz, iki koca halka
    T = Y(); halka(T, (-5.2, 6), 4.6, 3.8, 2., 'demir', 2, 40, kay=.1); halka(T, (.6, 1.4), 3.8, 3., 1.8, 'demir', 5, -45, kay=.1); T.elips((4, -4), 5.4, 5.4, 'demir', 7); [T.kapsul(top((4, -4), yon(a, 4.4)), top((4, -4), yon(a, 7.4)), 1.4, .3, 'celik', 6) for a in (0, 45, 135, 180, 225, 270, 315)]; T.nokta(5, -2, 'celik', 3, 60, 2, 2); return T
@simge('tilsim_10')
def _(i):   # sis şişesi: yassı uzun cam, içinde dolanan sis, tıpasından sızar
    T = Y(); T.kapsul((0, 5), (0, 8), 2, 1.7, 'ahsap', 6); T.cokgen([(-2.4, 5), (2.4, 5), (2.4, 2.6), (5.6, .6), (5.6, -8), (4, -9.6), (-4, -9.6), (-5.6, -8), (-5.6, .6), (-2.4, 2.6)], 'tul', 1, 2); T.cokgen([(-4, 0), (4, 0), (4, -7.6), (3, -8.4), (-3, -8.4), (-4, -7.6)], 'siyah', 0, 3, False); T.kapsul((-2.8, 4.4), (2.8, 4.4), 1, 1, 'kemik', 7)
    A = ust_(T); m = (np.abs(A.X) < 4) & (A.Y < 0) & (A.Y > -8.4); s = np.sin(np.arctan2(A.Y + 4.2, A.X) * 1 + np.hypot(A.X, A.Y + 4.2) * 1.5 + .6); A.boya(m & (s > -.35), renk('tul', 1)); A.boya(m & (s > .2), renk('tul', 2)); A.boya(m & (s > .72), renk('tul', 3))
    pik(A, renk('kemik', 3), (3, -2), (3, -3), (3, -4)); [A.boya(np.hypot(A.X - x, A.Y - y) < r, renk('tul', t)) for x, y, r, t in ((4, 7.4, 1.5, 2), (6.6, 9, 1.3, 3))]; return A.disla()
@simge('tilsim_11')
def _(i):   # açlık: dişli ağız, dili sarkar
    T = Y(); T.elips((0, 0), 9.6, 8, 'kulkizil', 2); T.elips((0, -.4), 7.4, 5.8, 'gece', 9); T.kapsul((0, -4), (1.6, -8.4), 2.6, 1.9, 'kadife', 20); cizik(T, (0, -4), (1.4, -8), d=-1)
    for x, b, r in ((-5.4, 3.4, 1.3), (-2.6, 5, 1.5), (.6, 4, 1.4), (3.4, 5.2, 1.5), (6, 3, 1.2)): T.cokgen([(x - r, 5.6 - abs(x) * .34), (x + r, 5.6 - abs(x) * .34), (x, 5.6 - abs(x) * .34 - b)], 'kemik', 3 if x > -3 else 2, 24)
    for x, b, r in ((-5.6, 3, 1.2), (-3, 4, 1.3), (4.4, 4, 1.4)): T.cokgen([(x - r, -5.4 + abs(x) * .3), (x + r, -5.4 + abs(x) * .3), (x, -5.4 + abs(x) * .3 + b)], 'kemik', 2, 23)
    return T
@simge('tilsim_12')
def _(i):   # yankı taşı: dikili taş, ortasında halka, iki yanında büyüyen ses yayları
    T = Y(); plaka(T, [(-3.6, -9), (3.8, -9), (3.6, 3), (1.6, 8.6), (-1.6, 9.4), (-3.4, 4)], 'tas', 3, 1.4, 1); cizik(T, (1, 8), (-.4, 5), (.6, 3), g=0); T.elips((0, -9), 5.4, 1.6, 'kayatas', 6)
    A = ust_(T, (.5, 2, ('.qsq.', 'q...q', 's.t.s', 'q...q', '.qsq.'), KP)); d = np.hypot(A.X, A.Y + .6)
    for r, c in ((6.6, RUH8[5]), (9.4, RUH8[3])): A.boya((np.abs(d - r) < .62) & (np.abs(A.Y + .6) < r * .62) & (A.a[..., 3] == 0), c)
    return A.disla()
@simge('tilsim_13')
def _(i):   # kemik zar: üç yüzü görünen iri zar, üst yüzünde ölüm gözü
    T = Y(); u, s, o = (0, 9.4), (-8.6, 5), (8.6, 5); m, a, l, r = (0, .8), (0, -9.4), (-8.6, -4.6), (8.6, -4.6); T.cokgen([u, o, m, s], 'kemik', 3, 3); T.cokgen([s, m, a, l], 'kemik', 1, 3); T.cokgen([m, o, r, a], 'kemik', 2, 3); cizik(T, s, m, a, d=1, g=0); cizik(T, m, o, d=-1, g=0)
    T.elips((0, 5.2), 2.4, 1.2, 'gece', 9); [T.elips((x, y), 1.4, 1.6, 'gece', 9) for x, y in ((-6.2, .6), (-2.6, -4.6), (4.3, -2.4))]; T.nokta(0, 5, 'ruh', 2, 60, 1, 1); T.nokta(-1, 5, 'ruh', 2, 60, 1, 1); return T
@simge('tilsim_14')
def _(i):   # buz kalp: yüzlü buzdan yürek, içinde donmuş çatlak
    T = Y(); D = [(0, 4.4), (-3, 7.8), (-6.4, 7.6), (-9, 4.4), (-8.4, .4), (-4.4, -4.6), (0, -9), (4.4, -4.6), (8.4, .4), (9, 4.4), (6.4, 7.6), (3, 7.8)]; T.cokgen(D, 'buz', 1, 3)
    [T.cokgen(p, 'buz', t, 3.1, False) for p, t in (([(-3, 7.8), (-6.4, 7.6), (-9, 4.4), (-4.6, 3.4)], 2), ([(-9, 4.4), (-8.4, .4), (-4.4, -4.6), (-4.6, 3.4)], 0), ([(-4.6, 3.4), (-4.4, -4.6), (0, -9), (0, 0)], 0), ([(0, 0), (0, -9), (4.4, -4.6), (4.6, 3.4)], 1), ([(3, 7.8), (6.4, 7.6), (9, 4.4), (4.6, 3.4), (0, 4.4)], 3), ([(9, 4.4), (8.4, .4), (4.4, -4.6), (4.6, 3.4)], 2))]
    isik(T, (-1, 3), (1, .6), (-1.4, -1.8), (.4, -5), m='buz', t=3); T.nokta(-6.4, 5, 'buz', 3, 60, 2, 1); [T.cokgen([(x, y), (x + 1.6, y), (x + .8, y - b)], 'buz', 2, 1) for x, y, b in ((-7, -2, 4), (5.4, -2.4, 4.6))]; return T
@simge('tilsim_15')
def _(i):   # ilk kan: çapraz inen hançer, ucu kızıl, damlası düşmek üzere
    T = Y(); S = sap((8.6, 8.8), -135); T.kapsul(S(0), S(5), 1.4, 1.4, 'ahsap', 3); T.elips(S(-.2), 1.7, 1.7, 'altin', 4); T.kapsul(S(5.6, -3.8), S(5.6, 3.8), 1.3, 1.3, 'altin', 6); T.cokgen([S(6.4, 0), S(6.4, -2.6), S(14, -2.2), S(19.4, 0)], 'celik', 3, 4); T.cokgen([S(6.4, 0), S(6.4, 2.6), S(14, 2.2), S(19.4, 0)], 'celik', 1, 4, False)
    T.cokgen([S(12, 0), S(14.4, -2.2), S(19.6, 0), S(14.4, 2.2)], 'kan', 2, 5); A = ust_(T); d = Alan(22, 22, 11, 11); d.boya((np.hypot(d.X + 7, d.Y + 7.8) < 2.1) | ((np.abs(d.X + 7) < (-4.4 - d.Y) * .55) & (d.Y > -7.6)), renk('kan', 2)); d.boya(np.hypot(d.X + 6.4, d.Y + 7.4) < .9, renk('kan', 3)); d.disla(); k = (d.a[..., 3] > 0) & (d.Y < -5.4); A.a[k] = d.a[k]; return A
@simge('tilsim_16')
def _(i):   # gölge pelerin: boş başlık, tokası altın, eteği lime lime
    T = Y(); T.cokgen([(-3, 3), (3, 3), (6.4, -1), (9, -7), (6.6, -5.6), (5.6, -9.6), (3, -6), (.6, -9.8), (-1.6, -6), (-4.4, -9.6), (-5.6, -5.6), (-9, -7), (-6.4, -1)], 'cuppe', 1, 2); [leke(T, p, d, 0) for p, d in (([(1, 3), (3, 3), (6.4, -1), (8.4, -6.4), (5, -4)], 1), ([(-3, 3), (-1.6, 2), (-3, -8), (-5, -5), (-6, -1)], -1), ([(-.6, 2), (.6, 2), (1.6, -7), (-.6, -6)], -1))]
    T.elips((0, 5), 5.6, 5., 'cuppe', 5); T.kapsul((-.6, 8), (-3, 9.6), 2, .8, 'cuppe', 4); T.elips((.6, 4.4), 3.6, 3.6, 'gece', 11); T.kapsul((-3.4, .8), (3.8, .8), 1.2, 1.2, 'pelerin', 12); T.elips((.4, .6), 1.5, 1.5, 'altin', 15); return T
@simge('tilsim_17')
def _(i):   # ölüm yemini: açık parşömen, kafatası mührü, kızıl mum
    T = Y(); plaka(T, [(-6.6, -7), (6.2, -7), (6.8, 7), (-6, 7)], 'saman', 3, 1.2, 2, .1); [cizik(T, (x0, y), (x1, y), d=-1, g=0) for x0, x1, y in ((-3.6, 4.4, 4.6), (-3.6, 2, 2.8))]; T.kapsul((-7, 7.6), (7.4, 7.6), 1.9, 1.9, 'saman', 6); T.kapsul((-7.4, -7.6), (7, -7.6), 1.9, 1.9, 'saman', 6); [T.elips(p, .9, 1.1, 'ahsap', 9) for p in ((7.8, 7.6), (-7.8, -7.6))]
    T.elips((0, -2.4), 5, 4.8, 'kan', 9, 0, -.1); [T.kapsul((x, -6), (x * 1.3, -9.4), 1.4, 1., 'kan', 8) for x in (-2.4, 2.4)]; return ust_(T, (0, 1.4, ('.23333.', '2333333', '2gg3gg3', '1gg3gg2', '.12g21.', '.2.2.2.'), KP))
@simge('tilsim_18')
def _(i):   # yalan dişi: sandık kapağından sökülmüş eğri diş, kökünde altın menteşe
    T = Y(); T.cokgen([(-5.4, 4), (4.6, 5), (5.4, .6), (3.4, -4.4), (-1.6, -8.6), (-7.4, -10), (-3.4, -6), (-2.4, -1.4), (-4, 2)], 'kemik', 2, 4); T.cokgen([(-5.4, 4), (-1, 4.4), (.4, 0), (-1, -5), (-5.8, -8.8), (-3.4, -6), (-2.4, -1.4), (-4, 2)], 'kemik', 3, 4.1, False); cizik(T, (2.4, 3), (2.6, -.6), (.6, -4.4), d=-1, g=0)
    plaka(T, [(-7.6, 3.6), (7, 4.8), (6.6, 9.4), (-7.8, 8.4)], 'altin', 5, 1.4, 2); [T.elips((x, 6.4 + x * .06), 1., 1., 'gece', 8) for x in (-4.8, 0, 4.2)]; T.cokgen([(-7, -10), (-3.4, -7.6), (-3.6, -5.2)], 'kan', 2, 6, False); return T
@simge('tilsim_19')
def _(i):   # sessizlik yemini: dili sökülmüş küçük çan, ağzı mor bezle bağlı
    T = Y(); T.kapsul((0, 8.6), (0, 9.4), 2.2, 2.2, 'demir', 1); T.elips((0, 9), 1., 1., 'gece', 2); T.cokgen([(-2.4, 7.6), (2.4, 7.6), (4.8, 4), (5.4, -2.6), (8, -6.4), (-8, -6.4), (-5.4, -2.6), (-4.8, 4)], 'altin', 1, 3); T.cokgen([(-2.4, 7.6), (-.6, 7.6), (-2.2, 3.6), (-3, -2.6), (-5, -6.4), (-8, -6.4), (-5.4, -2.6), (-4.8, 4)], 'altin', 3, 3.1, False)
    T.elips((0, -6.6), 8, 1.9, 'gece', 4); T.kapsul((-6.4, -.6), (6.4, 1.6), 1.9, 1.9, 'pelerin', 6); T.kapsul((-6.4, 1.8), (6.4, -.8), 1.5, 1.5, 'pelerin', 7); T.elips((.4, .6), 2.4, 2.2, 'pelerin', 8); [T.kapsul((.6, -.4), p, 1.3, .8, 'pelerin', 7.5) for p in ((-2.4, -6.4), (3.6, -7.4))]; return T
@simge('nitelik', 4)
def _(i):
    if i == 0:   # güç: yukarı sıkılmış zırhlı yumruk, parmak boğumları kor
        T = Y(); T.kapsul((-1, -9), (-.6, -4), 3.4, 3.8, 'demir', 1); T.cokgen([(-5.6, -5.4), (4.6, -5.4), (5.4, -2.6), (-6.4, -2.6)], 'altin', 2, 6); plaka(T, [(-6.6, -2.4), (5.6, -2.4), (6.6, 3), (-6.4, 3)], 'demir', 4, 1.4, 1)
        for k, h in enumerate((7.4, 8.8, 8.4, 6.8)): T.kapsul((-5 + 3.4 * k, h - 1.8), (-4.9 + 3.4 * k, 2), 1.85, 1.85, 'demir', 7, kay=.05)
        T.kapsul((-6.6, .6), (2.4, .2), 1.9, 1.7, 'demir', 12, kay=.1); [T.nokta(-5.6 + 3.4 * k, 7.4 - (k in (0, 3)) * 1.4, 'kor', 1, 60, 2, 1) for k in range(4)]; return T
    if i == 1:   # çeviklik: kanatlı çizme
        T = Y(); T.cokgen([(-2, 6), (3.8, 6), (3.6, -2.6), (8.6, -5), (9.6, -8), (-2.6, -8), (-2.4, -3)], 'deri', 2, 3); leke(T, [(-2, 6), (-.4, 6), (-.6, -8), (-2.6, -8)], -1, 0); T.kapsul((-2.4, 6.6), (4.2, 6.6), 1.4, 1.4, 'altin', 6); T.kapsul((-2.4, -8.6), (9.2, -8.6), .9, .9, 'ahsap', 5); T.kapsul((-2, -2.6), (3.6, -2.6), .8, .8, 'altin', 6); cizik(T, (4, -4), (6, -5.6), g=0)
        return ust_(T, (-5, 9, KANAT, KP))
    if i == 2:   # dayanıklılık: göğsünde yürek taşıyan kalkan
        T = Y(); plaka(T, [(-8.4, 8), (0, 9.6), (8.4, 8), (8, -1), (5, -6), (0, -9.8), (-5, -6), (-8, -1)], 'demir', 2, 1.8, 2); plaka(T, [(-6, 6), (0, 7.2), (6, 6), (5.6, -.6), (3.4, -4.6), (0, -7.2), (-3.4, -4.6), (-5.6, -.6)], 'siyah', 3, 1, 1); return ust_(T, (.5, 5, YUREK, pal('abcd', 'kan')))
    A = Alan(22, 22, 11, 11)   # irade: alevler içinde göz
    ates(A, [((0, -5), 91, 14.6, 5, 1, 12, 0), ((-5, -4), 104, 11, 3.6, 3, 12, 2), ((5, -4), 76, 11.4, 3.6, 5, 12, -2), ((-8, -3), 118, 6, 2, 2, 10, 0), ((8, -3), 62, 6, 2, 4, 10, 0)], LIL8[2:7], us=1.7); g = lambda k: (np.abs(A.Y + 3.4) < 5.2 * k * (1 - (np.abs(A.X) / (9.8 * k)) ** 1.7)) & (np.abs(A.X) < 9.8 * k)
    A.boya(g(1.), LIL8[2]); A.boya(g(.8), LIL8[7]); A.boya(g(.8) & (A.Y > -2.4), LIL8[6]); h = np.hypot(A.X, A.Y + 3.2); A.boya((h < 3.5) & g(.8), LIL8[3]); A.boya((h < 3.5) & (h > 2.4) & g(.8), LIL8[1]); A.boya((np.abs(A.X) < 1) & (np.abs(A.Y + 3.2) < 2.8), (*CIZGI, 255)); pik(A, LIL8[7], (1, -3), (1, -2)); return A.disla()
KANAT = ('kk..........', 'kskk........', 'krsskk......', '.krsssk.....', 'kkkrssssk...', 'ktsskrrssk..', '.krssssrrsk.', '..kkkrssssk.', '..ktskrrrsk.', '...krsssrk..', '....kkkkk...')
YUREK = ('.bb...cc.', 'bccb.ccdc', 'bbccbccdc', 'abbbbbccb', '.abbbbbb.', '..abbbb..', '...abb...', '....a....')
# ============ EŞYA VE BECERİ ============
@simge('tas')
def _(i):   # dövme taşı: köşeli örs taşı, üstünde kor renginde yükselen iki ok
    T = Y(); plaka(T, [(-7, -9), (6, -9), (9.4, -5), (8.6, 4), (4, 8.6), (-4.6, 8), (-9, 4), (-9.4, -5)], 'tas', 2, 2.6, 1); cizik(T, (-8, 2), (-6, .6), (-7, -2), g=0); cizik(T, (6, 7), (5, 4.4), g=0); leke(T, [(5, -9), (9, -5), (9, 3), (6, -2)], 1, 0)
    [isikc(T, [(-4.4, y - 3.6), (0, y), (4.4, y - 3.6), (4.4, y - 6), (0, y - 2.4), (-4.4, y - 6)], 'kor', t, 40) for y, t in ((6, 1), (.6, 0))]; isik(T, (-4, 2.2), (0, 5.4), (4, 2.2), m='kor', t=3, z=60); isik(T, (-4, -3.4), (0, 0), (4, -3.4), m='kor', t=1, z=60); return T
@simge('iksir')
def _(i):   # iksir: yuvarlak şişe, kemik cam, içinde kor renkli iksir (oyundaki düğmeyle aynı şişe)
    T = Y(); T.elips((0, -3), 7.4, 6.8, 'kemik', 2); T.elips((0, -3), 5.8, 5.3, 'gece', 9); T.kapsul((0, 3), (0, 6.4), 2.3, 2.1, 'kemik', 5); T.kapsul((-2.6, 6), (2.6, 6), 1.1, 1.1, 'kemik', 9); T.kapsul((0, 7.6), (0, 9.2), 1.7, 1.5, 'ahsap', 12)
    A = ust_(T); h = np.hypot(A.X / 5.6, (A.Y + 3) / 5.1); m = (h < 1) & (A.Y < -1 + .5 * np.sin(A.X * .9)); A.boya(m, KOR8[3]); A.boya(m & (np.hypot(A.X - 1.4, A.Y + 3.6) < 3.4), KOR8[4]); A.boya((h < 1) & ~m, renk('gece', 3))
    A.boya(m & (A.Y > -2.2 + .5 * np.sin(A.X * .9)), KOR8[5]); pik(A, KOR8[6], (2, -4), (-2, -6), (0, -5)); pik(A, renk('kemik', 3), (3, 0), (4, -1), (4, -2)); return A
def harita22(s, p): A = Alan(22, 22, 11, 11); [A.a.__setitem__((y, x), p[c]) for y, l in enumerate(s) for x, c in enumerate(l) if c in p]; return A
@simge('beceri_duvar')
def _(i):   # duvar tırnağı: açılmış iskelet el, her parmağında çelik pençe, altın bilezik
    p = pal('0123', 'kemik', 'st', 'celik', 'abc', 'altin', '567', 'cuppe') | {'t': renk('celik', 3), 's': renk('celik', 1)}
    return harita22(('..........k...........', '.....k...ktk...k......', '....ktk..ktk..ktk.....', '....ktk..kstk.ktk..k..', '....kstk.kstk.kstkktk.', '.....k3k.k33k.k33kktk.', '.....k2k.k23k.k23kkstk', '.....k22kk13kk13k.k33k',
                     '..kk..k2kk23kk23k.k23k', '.kttk.k22k33k23kkk23k.', '.ksttkk122332233k123k.', '..k23kkk22333233323k..', '...k22kk1222333322k...', '....k221122233332k....', '.....k11122233322k....', '......k0112223321k....',
                     '.......k001122221k....', '........k0k1k2k1k.....', '.......kabbbbcccbk....', '.......kaabbbbbcbk....', '.......k556666777k....', '.......k555666677k....'), p)
@simge('beceri_cift')
def _(i):   # ruh kanadı: üç katlı ışık kanat, dibinden kopan ruh
    A = Alan(22, 22, 11, 11); q = (-7.4, -5.4); L = [((9.6, 8.6), 3.3, 5), ((10, 3), 3., 4), ((8.4, -2.6), 2.7, 3), ((5, -7), 2.2, 2)]
    for u, w, t in L: n = [q, lerp(q, u, .3), lerp(q, u, .62), u]; n[1] = top(n[1], (-1.4, 3.4)); n[2] = top(n[2], (0, 2.2)); kuyruk(A, n, [w * .5 + 1, w + .9, w * .84 + .9, .9], (*CIZGI, 255)); kuyruk(A, n, [w * .5, w, w * .84, .2], RUH8[t - 1]); kuyruk(A, [top(p, (-.4, .8)) for p in n], [w * .3, w * .55, w * .44, 0], RUH8[t + 2])
    A.boya(np.hypot(A.X + 7.4, A.Y + 5.2) < 3.2, (*CIZGI, 255)); A.boya(np.hypot(A.X + 7.4, A.Y + 5.2) < 2.3, RUH8[4]); A.boya(np.hypot(A.X + 7, A.Y + 4.8) < 1.3, RUH8[7]); return A.disla()
@simge('muhur')
def _(i):   # mühür: iki kurdeleli mor balmumu, ortasında kafatası damgası
    T = Y(); [T.cokgen([(s * 1, -2), (s * 5, -3), (s * 6.4, -9.8), (s * 3.8, -8), (s * 1.6, -9.8)], 'altin', 1 if s < 0 else 2, 1) for s in (-1, 1)]
    [T.elips(top((0, 1.6), yon(a, 5.4)), 2.6, 2.6, 'lila', 3, 0, -.25) for a in range(10, 370, 45)]; T.elips((0, 1.6), 5.4, 5.4, 'lila', 9, 0, -.5); return ust_(T, (.5, 5, ('.cddd.', 'cddddd', 'caadaa', 'caadaa', '.cdad.', '.c.d.d'), pal('abcd', 'lila')))
@simge('puan')
def _(i):   # yol puanı: kemikten süren üç dallı filiz, uçları ruh ışığı
    T = Y(); kemik(T, (0, -9), (0, -2.6), 1.7, 4); T.kapsul((0, -3), (0, 4), 1.4, 1.1, 'kemik', 5); T.kapsul((0, -2.6), (-4.6, 1), 1.3, 1., 'kemik', 4); T.kapsul((-4.6, 1), (-6, 4), 1., .8, 'kemik', 4); T.kapsul((0, -1.4), (4.6, 2), 1.3, 1., 'kemik', 4); T.kapsul((4.6, 2), (6, 5), 1., .8, 'kemik', 4); A = ust_(T)
    for x, y, r in ((0, 7, 2.7), (-6.6, 5.6, 2.2), (6.8, 6.4, 2.2)): d = np.abs(A.X - x) * 1.15 + np.abs(A.Y - y) * .82; A.boya(d < r + 1, (*CIZGI, 255)); A.boya(d < r, RUH8[3]); A.boya(np.abs(A.X - x - .3) * 1.15 + np.abs(A.Y - y - .3) * .82 < r * .66, RUH8[5]); A.boya(np.abs(A.X - x - .3) + np.abs(A.Y - y - .3) < r * .36, RUH8[7])
    return A.disla()
# ============ DİPSİZ KUYU: üç yolun arması, lütuf simgeleri ============
@simge('yol', 3)
def _(i):
    if i == 0:   # kemik yolu: çapraz iki kemik üstünde kafatası
        T = Y(); kemik(T, (-7.6, -7.8), (7.6, 5.4), 1.5, 2); kemik(T, (7.6, -7.8), (-7.6, 5.4), 1.5, 3); return ust_(T, (0, 9, KAFA_, KP | {'q': renk('kor', 3)}))
    if i == 1:   # gölge yolu: başlık ve ondan kopan iki solgun gölge
        A = Alan(22, 22, 11, 11)
        def kukul(x, c, ic=None):
            X, Yy = A.X - x, A.Y; g = lambda k: ((np.hypot(X / (5.4 * k), (Yy - 3) / (6.4 * k)) < 1) & (Yy > -1)) | ((np.abs(X) < (5.2 + (3 - Yy) * .22) * k) & (Yy <= 3) & (Yy > -9.4 + 1.6 * (np.sin(X * 2.1 + x) > 0)))
            A.boya(g(1.12), (*CIZGI, 255)); A.boya(g(.94), c)
            if ic: A.boya(g(.94) & (X < -1.6), ic[0]); A.boya((np.hypot(X - .8, (Yy - 3.4) * .92) < 3.7), ic[1]); [A.boya((np.abs(X - q) < 1.05) & (np.abs(Yy - 3.6) < .8), ic[2]) for q in (-.6, 2.4)]
        kukul(-4.8, LIL8[1]); kukul(-1.4, LIL8[2]); kukul(3.4, LIL8[4], (LIL8[3], LIL8[0], RUH8[6])); return A
    A = Alan(22, 22, 11, 11)   # ruh yolu: içinden yüz bakan ruh alevi
    ates(A, [((0, -6), 92, 17, 6.4, .6, 14, 0), ((-4, -5), 112, 11.6, 3.8, 2.4, 13, 0), ((4.2, -5), 68, 12, 3.6, 4.2, 13, 0)], RUH8[1:7], ((1., 1.), (.86, .9), (.7, .76), (.5, .58), (.3, .42)), 1.7); A.boya((np.hypot(A.X / 6.6, (A.Y + 4.4) / 5) < 1) & (A.a[..., 3] == 0), RUH8[2])
    A.boya(np.hypot(A.X / 5.6, (A.Y + 3.6) / 4.6) < 1, RUH8[5]); [A.boya(np.hypot((A.X - q) / 1.5, (A.Y + 2.6) / 1.9) < 1, RUH8[0]) for q in (-2.4, 2.4)]; A.boya(np.hypot(A.X / 1.3, (A.Y + 6.4) / 1.3) < 1, RUH8[0]); return A.disla()
@simge('lutuf_goz')
def _(i):   # soğuk göz: buz irisli, yarık bebekli göz; dış köşesinden kırağı iner
    A = Alan(22, 22, 11, 11); g = lambda k: np.abs(A.Y - .4) < 6.4 * k * (1 - (np.abs(A.X) / (10 * k)) ** 1.9) - .2; A.boya(g(1), BUZ8[0]); A.boya(g(.84), BUZ8[7]); A.boya(g(.84) & (A.Y > 2.6), BUZ8[4]); h = np.hypot(A.X, A.Y - .4)
    for r, t in ((4.7, 1), (3.9, 3), (2.7, 4)): A.boya((h < r) & g(.84), BUZ8[t])
    A.boya((np.abs(A.X) < 1.15 - np.abs(A.Y - .4) * .16) & (np.abs(A.Y - .4) < 4.6) & g(.84), (*CIZGI, 255)); pik(A, BUZ8[7], (1, 2), (2, 2), (2, 1))
    for x, y in ((-8.4, -3), (7.4, -4.4), (3, -7)): A.boya((np.abs(A.X - x) < .9 - (A.Y - y) * -.12) & (A.Y < y + 1.6) & (A.Y > y - 3.4) & (A.a[..., 3] == 0), BUZ8[5])
    return A.disla()
@simge('lutuf_ayin')
def _(i):   # kara ayin: üç mum, ortada lila alev, üstte kopuk halka
    T = Y(); [mumcuk(T, x, -9.4, b, 1.9) for x, b in ((-6.4, 5), (6.4, 6.4), (0, 8.6))]; A = ust_(T); B = Alan(22, 22, 11, 11)
    ates(B, [((-6.4, -3), 92, 6.6, 1.9, 1, 8, 0), ((6.4, -1.6), 88, 6.6, 1.9, 3, 8, 0), ((0, .6), 91, 10, 2.9, 5, 9, 0)], LIL8[2:8], us=1.6); k = B.a[..., 3] > 0; A.a[k] = B.a[k]
    d = np.hypot(A.X, A.Y - 1.4); A.boya((np.abs(d - 9.3) < .62) & (A.Y > -1.4) & (np.abs(A.X) > 2) & (A.a[..., 3] == 0), LIL8[5]); return A.disla()
@simge('lutuf_tokat')
def _(i):   # ağır tokat: aşağı inen demir yumruk, altında yıldız gibi açılan çarpma
    A = Alan(22, 22, 11, 11); th = np.arctan2(A.Y + 6.4, A.X); r = np.hypot(A.X, (A.Y + 6.4) * 1.25); A.boya((r < 6.4 + 4 * np.abs(np.cos(th * 4))) & (A.Y > -9.8), KOR8[2]); A.boya((r < 4.6 + 3.4 * np.abs(np.cos(th * 4))) & (A.Y > -9.4), KOR8[4]); A.boya((r < 3 + 2.4 * np.abs(np.cos(th * 4))) & (A.Y > -9), KOR8[6]); A.disla()
    T = Y(); T.kapsul((0, 9.6), (0, 6), 3.2, 3.5, 'demir', 1); T.cokgen([(-5, 7.4), (5, 7.4), (4.4, 4.8), (-4.4, 4.8)], 'altin', 2, 5); plaka(T, [(-6.4, 4.6), (6.4, 4.6), (6.6, -.4), (-6.6, -.4)], 'demir', 4, 1.4, 1)
    for k, h in enumerate((-3.4, -4.6, -4.4, -3.2)): T.kapsul((-5 + 3.35 * k, .6), (-4.9 + 3.35 * k, h), 1.7, 1.7, 'celik', 7, kay=.05); k and cizik(T, (-6.6 + 3.35 * k, 1.6), (-6.6 + 3.35 * k, h - .6), d=-2, g=0)
    B = ust_(T); k = B.a[..., 3] > 0; A.a[k] = B.a[k]; return A
@simge('lutuf_nefes')
def _(i):   # derin nefes: içinden soluk çıkan yürek
    A = Alan(22, 22, 11, 11); X, Yy = A.X * 1.02, A.Y + 2.4; y = lambda k: (np.hypot(X + 3.3, Yy - 1.6) < 4.1 * k) | (np.hypot(X - 3.3, Yy - 1.6) < 4.1 * k) | ((np.abs(X) < (Yy + 7) * .82 * k) & (Yy < 1.8) & (Yy > -7 * k)); A.boya(y(1.06), RUH8[1]); A.boya(y(.9), RUH8[3]); A.boya(y(.9) & (X + Yy < -3.4), RUH8[2]); A.boya(np.hypot(X + 3.4, Yy - 2.4) < 1.7, RUH8[6]); pik(A, RUH8[7], (-4, 1))
    kuyruk(A, [(0, 4), (-2.6, 6.4), (1.6, 7.8), (-1, 10)], [1.5, 1.3, 1., .5], RUH8[5]); kuyruk(A, [(4.4, 5), (6.4, 6.8), (4.6, 8.6), (6, 10)], [1.1, 1., .8, .4], RUH8[4]); kuyruk(A, [(-5, 5), (-7, 6.6), (-5.6, 8.4)], [1.1, .9, .4], RUH8[4]); return A.disla()
def kucuk(s, p): return np.array([[p.get(c, (0, 0, 0, 0)) for c in l] for l in s], np.uint8), 0, 0   # elle dizilmiş küçük simge
# ============ KÜÇÜKLER ============
@simge('kul_ikon')
def _(i): return kucuk(('....k....', '...ksk...', '..kstsk..', '...krk...', '..kk2kk..', '.k12332k.', 'k1123322k', 'k0111221k', '.kkkkkkk.'), KP)   # kül parası: bir avuç kül, üstünde ruh kıvılcımı
@simge('durum', 4)
def _(i):   # yanık alev, donuk yıldız, kan damlası, sarsan çan: dört özün küçüğü
    return kucuk((('...kk...', '..kbk.k.', '.kbbkkbk', '.kbcbbbk', 'kbbccbbk', 'kbcddcbk', '.kbddbk.', '..kkkk..'), ('..k..k..', '.kckkck.', 'kckcckck', '.kcddck.', '.kcddck.', 'kckcckck', '.kckkck.', '..k..k..'), ('...kk...', '..kbck..', '..kbck..', '.kbbcck.', 'kabbbcck', 'kabbdcck', '.kaabbk.', '..kkkk..'), ('...kk...', '..kcdk..', '.kbcdck.', '.kbcdck.', '.kbcdck.', 'kbbcddck', 'kkkkkkkk', '..kbck..'))[i],
        ({'b': KOR8[3], 'c': KOR8[5], 'd': KOR8[7]}, {'c': BUZ8[4], 'd': BUZ8[7]}, {'a': LIL8[3], 'b': LIL8[4], 'c': LIL8[5], 'd': LIL8[7]}, {'b': renk('altin', 1), 'c': renk('altin', 2), 'd': renk('altin', 3)})[i] | {'k': (*CIZGI, 255)})
for _a, _s in dict(sen=('...k...', '..ktk..', '.ksrsk.', 'ksrrrsk', '.ksrsk.', '..ksk..', '...k...'), sunak=('...k...', '..ksk..', '.krsrk.', '.krtrk.', 'kkkrkkk', 'k12321k', 'kkkkkkk'), kapi=('.kkkkk.', 'kk232kk', 'k2qqq3k', 'k1qrq2k', 'k1qrq2k', 'k1qqq2k', 'kkkkkkk'),
        boss=('.33333.', '3333332', '3kk3kk2', '3ka3ka2', '.33k32.', '.k3k2k.', '.3k3k2.'), sandik=('.kkkkk.', 'kcccddk', 'kbcccck', 'ke3e3ek', 'kbbebck', 'kabbbbk', 'kkkkkkk')).items():
    simge('harita_' + _a)(lambda i, s=_s, a=_a: kucuk(s, KP | pal('abcd', 'ahsap', 'e', 'altin') | {'e': renk('altin', 2)} | ({'a': KOR8[5]} if a == 'boss' else {})))
# ============ KONTROLCÜ TUŞLARI: koyu yuvarlak, kemik harf; marka biçimi ve rengi yok ============
HARF = dict(a=('..3..', '.3.3.', '3...3', '3...3', '33333', '3...3', '3...3'), b=('3333.', '3...3', '3...3', '3333.', '3...3', '3...3', '3333.'), x=('3...3', '3...3', '.3.3.', '..3..', '.3.3.', '3...3', '3...3'), y=('3...3', '3...3', '.3.3.', '..3..', '..3..', '..3..', '..3..'),
            L=('3..', '3..', '3..', '3..', '333'), R=('33.', '3.3', '33.', '3.3', '3.3'), B=('33.', '3.3', '33.', '3.3', '33.'), T=('333', '.3.', '.3.', '.3.', '.3.'))
OKLAR = dict(ust=('...3...', '..333..', '.33333.', '3333333'), alt=('3333333', '.33333.', '..333..', '...3...'),
             sol=('...3', '..33', '.333', '3333', '.333', '..33', '...3'), sag=('3...', '33..', '333.', '3333', '333.', '33..', '3...'), menu=('3333333', '.......', '3333333', '.......', '3333333'),
             harita=('..333..', '.33333.', '333.333', '33...33', '333.333', '.33333.', '..333..', '...3...'), cubuk=('....3....', '.........', '...333...', '..33332..', '3.33322.3', '..33222..', '...222...', '.........', '....3....'))
def tus(g, ic, dx=0):   # g×y taş düğme: koyu dış, kemik halka, üstte ışık; ic satırları ortalanır
    h = 11 if g > 13 else 13; A = np.zeros((h, g, 4), np.uint8); y, x = np.mgrid[0:h, 0:g]; r = h / 2; d = np.hypot(np.maximum(0, np.abs(x + .5 - g / 2) - (g / 2 - r)), y + .5 - r)
    for k, c in ((r + .05, (*CIZGI, 255)), (r - .95, renk('kemik', 0)), (r - 1.95, renk('siyah', 1))): A[d < k] = c
    A[(d < r - .95) & (d >= r - 1.95) & (y < h * .4)] = renk('kemik', 1); A[(d < r - 1.95) & (y > h * .62)] = renk('siyah', 0)
    gw = len(ic[0]); x0, y0 = (g - gw + 1) // 2 + dx, (h - len(ic)) // 2
    for j, l in enumerate(ic):
        for i, c in enumerate(l):
            if c != '.': A[y0 + j, x0 + i] = renk('kemik', int(c)) if c != '3' or j < len(ic) - 1 else renk('kemik', 2)
    return A, 0, 0
for _a in 'abxy': simge('tus_' + _a)(lambda i, a=_a: tus(13, HARF[a]))
for _a in ('lb', 'rb', 'lt', 'rt'): simge('tus_' + _a)(lambda i, a=_a: tus(17, [p + '.' + q for p, q in zip(HARF[a[0].upper()], HARF[a[1].upper()])]))
for _a in OKLAR: simge('tus_' + _a)(lambda i, a=_a: tus(13, OKLAR[a]))
# ============ DOKUNMATİK DÜĞMELER (efekt.dugme ile aynı görünüm; kök orta) ============
def degis_(A, b):   # silah değiştir: çapraz tırpan ve hançer, çevrelerinde birbirini kovalayan iki ok
    h = np.hypot(A.X, A.Y); t = np.degrees(np.arctan2(A.Y, A.X)); x, y = np.floor(A.X), np.floor(A.Y); m = (np.abs(h - 11.3) < .95) & (t > 12) & (t < 114) | (np.abs(x - 10) <= y + 1) & (y <= 1) & (y >= -1) & (x > 5); A.boya(m | m[::-1, ::-1], renk('kemik', 3))
    koy(A, ('..kk.............', '.kttk..kkkkkk....', '.ktstk.k33333kk..', '..kstskkkk33333k.', '...kstskkcbk333k.', '....kstskcbkk33k.', '.....kstskbk.k33k', '......kstskk.k33k',
            '.....kckstskggk3k', '....kcbkkstggek3k', '...kcbk..kgggkk2k', '..kcbk..kggekbkk.', '.kcbk...kgekkbbk.', 'kcbk.....kk..kbak', 'kbk...........kk.', '.k...............'),
        KP | {'k': renk('cuppe', 0), 't': renk('celik', 3), 's': renk('celik', 1), 'a': renk('ahsap', 1), 'b': renk('ahsap', 2), 'c': renk('ahsap', 3), 'g': renk('altin', 2), 'e': renk('altin', 1)}, 0, 8)
def yetenek_(A, b):   # yetenek: dört kollu yıldız, göbeğinden tırpan hilali
    r1, r2, r3, k3, ah = renk('ruh', 0), renk('ruh', 1), renk('ruh', 3), renk('kemik', 3), renk('ahsap', 3)
    for u, c in ((1., r1), (.8, r2), (.5, r3)): A.boya(cok(A, [yon(90 + 45 * k, (15.6 if k % 4 == 0 else 13 if k % 2 == 0 else 5.4) * u if k % 2 == 0 else 5.4 * u) for k in range(8)]), c)
    A.boya((np.hypot(A.X, A.Y) < 9.4) & (np.hypot(A.X + 3, A.Y + 3.6) > 9.2), renk('cuppe', 0)); A.cizgi((-7.4, -8), (4.6, 5.4), 2.2, 2.2, renk('cuppe', 0)); A.boya((np.hypot(A.X, A.Y) < 8.6) & (np.hypot(A.X + 3.2, A.Y + 3.8) > 9.6), k3); A.cizgi((-7, -7.6), (4.4, 5.2), 1.1, 1.1, ah); A.cizgi((2.8, 3.4), (5.2, 6), 1.8, 1.8, renk('altin', 2))
for _a, _r, _f in (('degis', 17, degis_), ('yetenek', 20, yetenek_)): simge('dugme_' + _a, 2)(lambda i, r=_r, f=_f: (lambda A: (A.a, A.kx, A.a.shape[0] - A.ky))(dugme(r, f)[i]))
def bos_(A, b): pass   # silah simgesi oyunda üstüne konur
def kullan_(A, b): c, k = renk('kemik', 3), renk('kemik', 1); A.boya((np.abs(A.X) < (9 - A.Y) * .8) & (A.Y > 1) & (A.Y < 9), c); A.boya((np.abs(A.X) < 2.4) & (A.Y <= 1) & (A.Y > -3), c); A.boya((np.abs(A.X) < 8.6) & (A.Y > -9.4) & (A.Y < -6.6) | (np.abs(np.abs(A.X) - 7.4) < 1.3) & (A.Y < -3.4) & (A.Y > -9.4), k)
for _a, _r, _f in (('bos25', 25, bos_), ('bos17', 17, bos_), ('kullan', 18, kullan_)): simge('dugme_' + _a, 2)(lambda i, r=_r, f=_f: (lambda A: (A.a, A.kx, A.a.shape[0] - A.ky))(dugme(r, f)[i]))
# yazı içi küçük düğme resimleri: tabeladaki "şu düğmeye bas" tam bu şekli gösterir
_MINI = dict(vur=('.33333.....', '3322333....', '......333..', '......e.33.', '.....ce..3.', '....cc...3.', '...cc......', '..cc.......', '.cc........', 'cc.........', 'c..........'),
             kac=('1..3..3....', '11.33.33...', '.11.33.33..', '..11.33.33.', '...11.33.33', '..11.33.33.', '.11.33.33..', '11.33.33...', '1..3..3....'),
             karsila=('22222333333', '22222333333', '2222rr33333', '222rrrr3333', '222rrrr3333', '2222rr33333', '.2222r3333.', '.222233333.', '..2223333..', '...22333...', '.....3.....'),
             zipla=('.....3.....', '....333....', '...33333...', '..3333333..', '.333333333.', '....333....', '....333....', '....333....', '...........', '.222222222.', '.222222222.'),
             ruh=('.....r.....', '....rr.....', '....rrr....', '...rrrrr...', '..rrrtrrr..', '..rrtttrr..', '.rrttttttr.', '.rrttttttr.', '.rrrttttrr.', '..rrrrrrr..', '...rrrrr...'),
             yetenek=('.....r.....', '.....r.....', '....rtr....', '.r..rtr..r.', '..rrtttrr..', 'rrttt3tttrr', '..rrtttrr..', '.r..rtr..r.', '....rtr....', '.....r.....', '.....r.....'),
             degis=('...3333....', '..3....3...', '.3......3..', '.3.....333.', '........3..', '...........', '..3........', '.333.....3.', '..3......3.', '...3....3..', '....3333...'),
             iksir=('....ccc....', '....ccc....', '....333....', '....3.3....', '...33.33...', '..3.....3..', '..3ooooo3..', '..3ooooo3..', '..3ooooo3..', '...3ooo3...', '....333....'),
             kullan=('.....3.....', '....333....', '...33333...', '..3333333..', '....333....', '....333....', '...........', '2.........2', '2.........2', '22222222222', '22222222222'))
for _a, _s in _MINI.items():
    simge('mini_' + _a)(lambda i, s=_s: kucuk(s, KP | {'r': RUH8[3], 't': RUH8[6], 'c': renk('ahsap', 3), 'e': renk('altin', 2), 'o': KOR8[4]}))
# ============ LOGO: keski yontusu kemik harfler, dişli uçlar; O'nun içinden geçen tırpan yazının üstüne kapanır ============
HRF = {   # harf: (genişlik, dolu çokgenler, oyuklar) · taban 0, tepe 28; uçlar bilerek taşar
    'A': (28, [[(12, 30), (17, 29), (28, 4), (25, -3), (20, 4), (11, 24)], [(12, 27), (15, 24), (7, 3), (3, -3), (0, 4), (10, 26)], [(4, 29), (12, 31), (17, 29), (14, 24), (10, 27)], [(5, 12), (23, 12), (22, 8), (17, 8), (14, 4), (11, 8), (5, 8)]], []),
    'C': (25, [[(9, 28), (17, 28), (21, 26), (25, 29), (24, 18), (20, 21), (17, 23), (12, 22), (8, 18), (8, 10), (12, 6), (18, 5), (25, 11), (24, 4), (18, 0), (13, -2), (8, 0), (1, 7), (1, 21)]], []),
    'O': (27, [[(13.5, 31), (26, 21), (26, 7), (13.5, -3), (1, 7), (1, 21)]], [[(13.5, 23), (19, 18), (19, 10), (13.5, 5), (8, 10), (8, 18)]]),
    'L': (22, [[(0, 27), (4, 24), (4, 4), (0, 0), (19, 0), (23, 10), (17, 6), (11, 6), (11, 25), (14, 29), (7, 27)]], []),
    'Y': (26, [[(-1, 29), (4, 25), (10, 13), (10, 4), (13.5, -3), (17, 4), (17, 13), (22, 25), (27, 29), (18, 28), (14, 18), (10, 28)]], []),
    'T': (27, [[(0, 29), (4, 27), (23, 27), (27, 29), (27, 16), (23, 21), (17, 21), (17, 4), (13.5, -3), (10, 4), (10, 21), (4, 21), (0, 16)]], []),
    'E': (23, [[(0, 28), (22, 28), (22, 18), (18, 22), (10, 22), (10, 17), (15, 17), (18, 20), (18, 8), (15, 11), (10, 11), (10, 6), (18, 6), (23, 11), (21, 0), (0, 0), (3, 4), (3, 24)]], []),
    'F': (22, [[(0, 28), (22, 28), (22, 18), (18, 22), (10, 22), (10, 17), (15, 17), (18, 20), (18, 8), (15, 11), (10, 11), (10, 4), (6.5, -3), (3, 4), (3, 24)]], []),
    'D': (27, [[(0, 28), (15, 28), (26, 20), (26, 8), (15, 0), (0, 0), (3, 4), (3, 24)]], [[(10, 22), (14, 22), (19, 17), (19, 11), (14, 6), (10, 6)]]),
    'H': (28, [[(0, 29), (3, 25), (3, 4), (6.5, -3), (10, 4), (10, 25), (12, 29)], [(16, 29), (18, 25), (18, 4), (21.5, -3), (25, 4), (25, 25), (28, 29)], [(9, 17), (19, 17), (19, 12), (16, 12), (14, 8), (12, 12), (9, 12)]], [])}
def yazi(A, s, x, y, kx, ky, ara=3):   # maske, dış kenar örnekleri (x, y, dışa bakan yön), harflerin sol-sağ sınırı
    M, Q, B = np.zeros(A.a.shape[:2], bool), [], []
    for g, D, O in (HRF[c] for c in s):
        D, O = ([[(x + round(a * kx), y + round(b * ky)) for a, b in P] for P in L] for L in (D, O)); m = np.any([cok(A, P) for P in D], 0)
        for P in O: m &= ~cok(A, P)
        for P, s_ in [(P, 1) for P in D] + [(P, -1) for P in O]:
            yo = s_ * (1 if sum(P[i - 1][0] * P[i][1] - P[i][0] * P[i - 1][1] for i in range(len(P))) < 0 else -1)
            for a, b in ((np.array(P[i - 1], float), np.array(P[i], float)) for i in range(len(P))):
                u = np.hypot(*(b - a)); n = np.array((a[1] - b[1], b[0] - a[0])) / max(u, 1e-6) * yo
                for t in np.arange(.25, u, .5):   # parçaların birbirine değdiği iç kenarlar sayılmaz
                    p = a + (b - a) * t / u; o = p + n * 1.45
                    if not m[int(np.floor(m.shape[0] - A.ky - o[1])), int(np.floor(o[0] + A.kx))]: Q.append((*p, *n))
        M |= m; B.append((x, x + round(g * kx))); x = B[-1][1] + ara
    return M, Q, B
def yontu(A, M, Q, T, l=(-.55, .83)):   # her piksel en yakın kenarının ışığa bakışına göre dört tondan birini alır
    Q = np.array(Q); m = np.where(M); j = ((A.X[m][:, None] - Q[:, 0]) ** 2 + (A.Y[m][:, None] - Q[:, 1]) ** 2).argmin(1); q = Q[j, 2:] @ np.array(l) / np.hypot(*l); A.a[m] = np.array(T, np.uint8)[(q > -.7).astype(int) + (q > .05) + (q > .62)]
def kub(p, c, d, q, n=40): return [tuple((1 - t) ** 3 * np.array(p, float) + 3 * t * (1 - t) ** 2 * np.array(c) + 3 * t * t * (1 - t) * np.array(d) + t ** 3 * np.array(q)) for t in np.linspace(0, 1, n)]
@simge('logo', 1)
def _(i):
    yeni = lambda: Alan(250, 90, 12, 40); L_, ark, on, A = yeni(), yeni(), yeni(), yeni(); ox, oy, u = 76.5, 14.4, (.41, .912); g = lambda t, dx=0, dy=0: (ox + u[0] * t + dx, oy + u[1] * t + dy)
    P = [yazi(L_, 'ACOLYTE', 0, 2, 1.06, .86), yazi(L_, 'OF', 0, -31, .7, .6, 2), yazi(L_, 'DEATH', 45, -31, 1.16, 1.02)]; yontu(L_, np.any([p[0] for p in P], 0), sum((p[1] for p in P), []), [RUH8[1]] + [renk('kemik', t) for t in (1, 2, 3)])
    def sap(S, a, b): [S.cizgi(g(a, -d, d / 2), g(b, -d, d / 2), r, r, renk('ahsap', t)) for d, r, t in ((0, 1.9, 1), (.6, 1.2, 2), (1.3, .5, 3))]
    uc = (ox + 145, -2); dis = kub((ox + 4, 33), (ox + 40, 44), (ox + 150, 55), uc); ic = kub((ox + 11, 30), (ox + 50, 33), (ox + 144, 45), uc); orta = [(a[0] * .36 + b[0] * .64, a[1] * .36 + b[1] * .64) for a, b in zip(dis, ic)]
    B = cok(ark, dis + ic[::-1]); C = cok(ark, dis + orta[::-1]) & B; kay = lambda m, s: np.roll(m, s, 0) & np.roll(m, -s, 1); ark.boya(B, RUH8[4]); ark.boya(C, renk('celik', 1)); ark.boya(C & ~kay(C, -1), renk('celik', 3)); ark.boya(B & ~C & ~kay(B, -1), RUH8[6]); ark.boya(B & ~kay(B, 1), renk('celik', 2))
    ark.boya(cok(ark, [(ox + 9, 36), (ox + 5, 31.4), (ox - 7, 38)]), renk('celik', 2)); sap(ark, -2, 27); [ark.cizgi(g(t, -2.2, 1), g(t, 2.2, -1), .9, .9, renk('altin', 2)) for t in (19.6, 25.4)]
    sap(on, -18, 3); on.cizgi(g(-18), g(-23), 1.9, .5, renk('altin', 2)); on.cizgi(g(-17, -1.8, .8), g(-17, 1.8, -.8), .8, .8, renk('altin', 3))
    for S in (ark, L_, on): S.disla(); m = S.a[..., 3] > 0; A.a[m] = S.a[m]
    A.disla(); y, x = np.where(A.a[..., 3] > 0); a = A.a[y.min():y.max() + 1, x.min():x.max() + 1]; return a, a.shape[1] // 2, a.shape[0] // 2
# ============ MENÜ SÜSLERİ ============
SUS = {'k': (*CIZGI, 255)} | {c: renk('altin', t) for t, c in enumerate('abcd')} | {c: renk('kemik', t) for t, c in enumerate('0123')}
@simge('kose', 1)
def _(i): return kucuk(('.kkkkkkkkkk.', 'kddddddccbbk', 'kdcccccbbak.', 'kdc333kkkk..', 'kdc3322k....', 'kdc32221k...', 'kdck22111k..', 'kcbkk1110k..', 'kcbk.k1100k.', 'kbak..kk00k.', 'kbk.....kk0k', '.k........k.'), SUS)   # çerçeve köşesi: altın kuşak, dibinden içeri uzanan kemik diken
@simge('ayrac', 1)
def _(i):   # menü ayracı: ortada küçük kafatası, iki yana sivrilen kemik ve incelen altın çizgi
    A = np.zeros((7, 121, 4), np.uint8); K = SUS['k']
    for d in range(4, 61):
        c = SUS['2'] if d < 9 else SUS['1'] if d < 15 else SUS['dcba'[min(3, (d - 15) // 11)]]
        for s in (-1, 1): x = 60 + s * d; A[slice(2, 5) if d < 57 else 3, x] = K; A[3, x] = c if d < 60 else K
        if d < 11:
            for s in (-1, 1): A[1:6, 60 + s * d] = K; A[2:5, 60 + s * d] = SUS['3'], SUS['2'], SUS['1']
    for d, t in ((11, 'k'), (31, 'd'), (47, 'c')):
        for s in (-1, 1):
            x = 60 + s * d
            if t == 'k': A[2:5, x] = SUS['2']; A[1, x] = A[5, x] = A[2, x + s] = A[4, x + s] = K; continue
            for j, i_ in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)): A[3 + j, x + i_] = SUS[t if j <= 0 else 'b']
            A[1, x] = A[5, x] = K; A[2, [x - 1, x + 1]] = A[4, [x - 1, x + 1]] = K; A[[2, 4], [x, x]] = SUS['d'], SUS['b']
    k, _, _ = kucuk(('.kkkkkkk.', 'k2333332k', 'k3kk3kk3k', 'k2kk2kk2k', '.k22k22k.', '.k1k2k1k.', '..kkkkk..'), SUS); m = k[..., 3] > 0; A[:, 56:65][m] = k[m]; A[0:7, [55, 65]] = 0; A[1:6, [55, 65]] = K
    return A, 60, 3
ATLAS = {'ikon': lambda: {k: son(f(i)) for k, (f, i) in CIZ['ikon'].items()}}
