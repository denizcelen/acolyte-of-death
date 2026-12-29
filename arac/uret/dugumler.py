# Yol ağacının 36 düğüm simgesi (22×22, kök sol üst). Sıra: Cekirdek/Veri/AgacVeri.swift DavranisEtki. Dil ikonlar.py ile aynı: koyu dış çizgi, saydam zemin, 'ne olduğu tek bakışta' silüet.
# Kemik yolu kemik ve altın, Gölge yolu mor, Ruh yolu kan (adak), turkuaz (çağıran), taş (biriktiren) renginde.
import numpy as np
from iskelet import *
from efekt import Alan, renk
from nesneler import cok, kuyruk, ates, koy, pal, KP, RUH8, KOR8, LIL8, BUZ8, KAFAS
from ikonlar import son, Y, ust_, pik
K = (*CIZGI, 255); KEM = [renk('kemik', t) for t in range(4)]; ALT = [renk('altin', t) for t in range(4)]; KAN = [renk('kan', t) for t in range(4)]; DEM = [renk('demir', t) for t in range(4)]; TAS = [renk('tas', t) for t in range(4)]; CEL = [renk('celik', t) for t in range(4)]
CIZ = {}
def dugum(n):
    def k(f): CIZ[f'dugum_{n}'] = f; return f
    return k
def bos(): return Alan(22, 22, 11, 11)
def cift(A, p, r, c, dis=True):   # koyu kenarlı çizgi zinciri: p noktaları, r kalınlık (tek ya da uç uca)
    r = r if isinstance(r, (list, tuple)) else [r] * len(p)
    if dis: kuyruk(A, p, [q + .9 for q in r], K)
    kuyruk(A, p, r, c)
def yay(A, m, r, a0, a1, w, c, dis=True):   # yay: a0'dan a1'e derece
    n = max(4, abs(a1 - a0) // 14); p = [top(m, yon(a0 + (a1 - a0) * i / n, r)) for i in range(n + 1)]; cift(A, p, w, c, dis); return p
def uc(A, q, a, b, c, dis=True):   # ok ucu: q ucu, a yönü, b boyu
    P = [q, top(q, yon(a + 145, b)), top(q, yon(a + 180, b * .45)), top(q, yon(a - 145, b))]
    if dis: [A.cizgi(P[i], P[(i + 1) % 4], .9, .9, K) for i in range(4)]
    A.boya(cok(A, P), c)
def elmas(A, x, y, r, c, ic=None):   # ◆
    d = np.abs(A.X - x) + np.abs(A.Y - y); A.boya(d < r + 1.3, K); A.boya(d < r, c)
    if ic is not None: A.boya(d < r * .45, ic)
def goz(A, x, y, dolu=1., T=RUH8, r=3.6):   # Ruh gözü: sivri damla taş, dolu oranı kadar parlar
    d = np.abs(A.X - x) * 1.2 + np.abs(A.Y - y) * .8; A.boya(d < r + 1, K); A.boya(d < r, T[1]); m = (d < r) & (A.Y < y - r * 1.2 + 2.4 * r * dolu); A.boya(m, T[3]); A.boya(m & (d < r * .7), T[5]); A.boya(m & (np.abs(A.X - x - .4) + np.abs(A.Y - y - .4) < r * .34), T[7])
def damla(A, x, y, r, T=KAN):   # kan damlası: (x,y) yuvarlağın ortası
    g = lambda k: (np.hypot(A.X - x, A.Y - y) < r * k) | ((np.abs(A.X - x) < (y + r * 2.4 - A.Y) * .5 * k) & (A.Y > y + r * .3) & (A.Y < y + r * 2.4 * k)); A.boya(g(1.) | (np.hypot(A.X - x, A.Y - y) < r + .9), K); A.boya(g(.92), T[1]); A.boya(g(.68), T[2]); A.boya(np.hypot(A.X - x - r * .3, A.Y - y - r * .1) < r * .34, T[3])
def yurek(A, x, y, s, c, dolu=1., bosu=None):   # yürek: s ölçek, dolu oranı aşağıdan yukarı
    X, Q = (A.X - x) / s, (A.Y - y) / s; f = lambda k: ((X / k) ** 2 + (Q / k) ** 2 - 1) ** 3 - (X / k) ** 2 * (Q / k) ** 3 < 0
    A.boya(f(1.28), K); m = f(1.02); A.boya(m, bosu if bosu is not None else c[0]); d = m & (Q < -1.05 + 2.2 * dolu); A.boya(d, c[1]); A.boya(d & f(.8), c[2]); A.boya(d & (np.hypot(X + .45, Q - .5) < .26), c[3])
def hayal(A, x, y, s=1., T=RUH8, goz_=True):   # hayalet: başlıklı ruh, eteği dağılır; (x,y) başın ortası
    X, Q = (A.X - x) / s, (A.Y - y) / s; g = lambda k: ((np.hypot(X, Q) < 4.2 * k) & (Q > -1)) | ((np.abs(X) < 4.2 * k + (Q < -3) * .3) & (Q <= 0) & (Q > -7.6 * k + 1.7 * np.sin(X * 1.75 + .8)))
    A.boya(g(1.24), K); A.boya(g(1.), T[2]); A.boya(g(1.) & (X > -2.4) & (Q > -5), T[4]); A.boya(g(.8) & (X > -.6) & (Q > -2.6), T[6])
    if goz_: [A.boya((np.abs(X - q) < .95) & (np.abs(Q - .2) < 1.25), K) for q in (-1.2, 1.8)]
def patla(A, x, y, r, n, T, ic=.45, a0=0):   # dikenli patlama
    a = np.arctan2(A.Y - y, A.X - x) + math.radians(a0); d = np.hypot(A.X - x, A.Y - y); u = np.abs(((a / (2 * np.pi) * n) % 1) - .5) * 2; R = r * (ic + (1 - ic) * u ** 1.6)
    A.boya(d < R + 1, K); [A.boya(d < R * k, c) for k, c in T]
def kalkan(A, x, y, s, T, dis=K):   # sivri uçlu kalkan
    P = lambda k: [(x - 6 * s * k, y + 6 * s * k), (x, y + 7.2 * s * k), (x + 6 * s * k, y + 6 * s * k), (x + 5.6 * s * k, y - 1 * s * k), (x, y - 8 * s * k), (x - 5.6 * s * k, y - 1 * s * k)]
    A.boya(cok(A, P(1.2)), dis); A.boya(cok(A, P(1.)), T[1]); A.boya(cok(A, P(.72)), T[2]); A.boya(cok(A, P(.72)) & (A.X > x), T[3]); A.boya((np.abs(A.X - x) < .5) & cok(A, P(.72)), T[1])
# ============ KEMİK · karşılama ============
@dugum(0)
def _():   # çan dalgası: dik kemik bıçak, iki yanında büyüyen yaylar
    A = bos(); [yay(A, (0, 0), r, a - 38, a + 38, .75, c) for r, c in ((9.2, ALT[1]), (6, ALT[3])) for a in (0, 180)]; cift(A, [(0, -8.6), (0, 8.6)], [1.2, 2], KEM[2]); cift(A, [(.5, -6), (.5, 8)], [.3, .7], KEM[3], False); cift(A, [(-2.6, -5), (2.6, -5)], .9, ALT[2]); return A
@dugum(1)
def _():   # kesintisiz: yarıda kesilen savuruş, üstünde ◆
    A = bos(); p = yay(A, (-1, -3), 9, 170, 74, 1.9, DEM[3]); kuyruk(A, p, [.2 + .1 * i for i in range(len(p))], CEL[3]); [A.cizgi((4 + 2.4 * i, 4.8 - 2.6 * i), (4.8 + 2.4 * i, 3.4 - 2.6 * i), .5, .5, DEM[1]) for i in range(3)]; elmas(A, 2.4, -2.6, 5.6, ALT[2], KEM[3]); return A
@dugum(2)
def _():   # borcunu öde: yarısı boş yürek, içine dönen ok
    A = bos(); yurek(A, 0, -.4, 6.8, KAN, .5, (70, 48, 86, 255)); cift(A, [(0, -3), (0, 4)], 1., ALT[2]); uc(A, (0, 8.4), 90, 5, ALT[3]); return A
@dugum(3)
def _():   # cenaze çanı: iri çan, üstünde üç ◆
    T = Y(); T.cokgen([(-7, -6.4), (7, -6.4), (4.8, -2.4), (4, 1.4), (1.6, 3), (-1.6, 3), (-4, 1.4), (-4.8, -2.4)], 'altin', 2, 2); leke(T, [(-7, -7), (-4.6, -2), (-4, 2), (-1.6, 3), (-3, -2), (-4, -7)]); T.kapsul((-6.8, -6.6), (6.8, -6.6), 1.2, 1.2, 'altin', 5); T.elips((0, -8.6), 1.7, 1.5, 'altin', 1); A = ust_(T); [elmas(A, x, y, 2., KEM[3], ALT[3]) for x, y in ((-6.6, 5.4), (0, 7.4), (6.6, 5.4))]; return A
# ============ KEMİK · siper ============
@dugum(4)
def _():   # omuz: kalkan ve ittiği yön
    A = bos(); [A.cizgi((-10, y), (-7.6, y), .5, .5, KEM[1]) for y in (4, 0, -4)]; kalkan(A, -2.4, .4, .86, DEM); cift(A, [(3.6, 0), (6.6, 0)], 1.2, ALT[2]); uc(A, (10.2, 0), 0, 5.6, ALT[3]); return A
@dugum(5)
def _():   # geri gönder: çarpıp dönen ok
    A = bos(); p = [(-9, -5.4), (3, -5.4), (7, -3.6), (7.6, 0), (5.6, 3.4), (1, 4.4), (-4, 4.4)]; cift(A, p[:3], [.6, .8, 1.], DEM[2]); cift(A, p[2:], 1.3, ALT[2]); uc(A, (-9.6, 4.4), 180, 7, KEM[3]); cift(A, [(9.6, -7), (9.6, 5)], .8, KEM[2]); return A
@dugum(6)
def _():   # kemik kalkan: kaburgalardan örülü kalkan
    A = bos(); kalkan(A, 0, .4, 1.18, KEM); [cift(A, [(-5.4 + i * .5, 4.4 - i * 3.4), (0, 3 - i * 3.4), (5.4 - i * .5, 4.4 - i * 3.4)], .55, KEM[3] if i % 2 == 0 else KEM[2]) for i in range(3)]; cift(A, [(0, 7), (0, -6.6)], [1.1, .7], KEM[3]); return A
@dugum(7)
def _():   # ölümsüz duruş: kafatası, başında tek canlı yürek
    A = bos(); koy(A, KAFAS, KP, 0, 2.4); yurek(A, 0, 6, 3.1, KAN); [A.cizgi((s * 6.4, y), (s * 9.4, y + 1.6), .6, .4, ALT[3]) for s in (-1, 1) for y in (-1, -5)]; return A
# ============ KEMİK · ağır ============
@dugum(8)
def _():   # zırhlı kol: tokmak kaldıran zırhlı kol, seken kıvılcım
    T = Y(); T.kapsul((-8, -8.4), (-3, -2.6), 3, 2.8, 'demir', 2); T.kapsul((-3, -2.6), (1.6, 1.6), 2.6, 2.4, 'demir', 4); T.kapsul((-1.4, 6), (5.6, -2.4), 1., 1., 'ahsap', 6); T.elips((2, 2), 2.7, 2.7, 'demir', 8); plaka(T, [(-6.6, 6), (-2, 10), (2.6, 5), (-2, 1.2)], 'celik', 9, 1.4, 1); T.kapsul((-6, -4.4), (-3.4, -6.4), .8, .8, 'altin', 9); A = ust_(T); patla(A, 7.6, -7, 4, 6, ((.8, KOR8[5]), (.4, KOR8[7])), .3); return A
@dugum(9)
def _():   # yere mıhla: toprağa çakılmış kalın çivi
    A = bos(); A.boya(cok(A, [(-10, -4.6), (10, -4.6), (8, -9.6), (-8, -9.6)]), K); A.boya(cok(A, [(-9, -5.6), (9, -5.6), (7.4, -8.6), (-7.4, -8.6)]), TAS[2]); [A.cizgi(a, b, .5, .3, K) for a, b in (((1, -5), (6, -7.4)), ((-1, -5), (-6.4, -8)))]; cift(A, [(0, 6), (0, -6.6)], [2, 1.], DEM[2]); cift(A, [(.6, 5.6), (.4, -5)], [.7, .3], CEL[3], False); cift(A, [(-4.4, 7.6), (4.4, 7.6)], 1.4, DEM[3]); [A.cizgi((s * 5.6, -3), (s * 8.4, -1), .55, .3, KOR8[5]) for s in (-1, 1)]; return A
@dugum(10)
def _():   # sarsıntı: ortada kafatası, çevreye savrulan dişli dalga
    A = bos(); patla(A, 0, 0, 10.4, 10, ((.98, ALT[1]), (.8, ALT[2])), .62); A.boya(np.hypot(A.X, A.Y) < 6, K); koy(A, KAFAS, KP, 0, 4.4); return A
@dugum(11)
def _():   # mezar taşı: haçlı taş, altında patlamaya hazır ışık
    T = Y(); plaka(T, [(-5, -7), (5, -7), (5, 4), (2.8, 8), (-2.8, 8), (-5, 4)], 'tas', 3, 1.4, 2); A = ust_(T); A.boya((np.abs(A.X) < 1) & (np.abs(A.Y - 1.6) < 4) | (np.abs(A.Y - 3) < 1) & (np.abs(A.X) < 2.6), K); B = bos(); patla(B, 0, -8, 9.4, 12, ((.98, RUH8[3]), (.7, RUH8[5]), (.4, RUH8[7])), .4); m = (B.a[..., 3] > 0) & ((A.a[..., 3] == 0) | (A.Y < -6)); A.a[m] = B.a[m]; return A
# ============ GÖLGE · kaçış ============
def kisi(A, x, y, c, s=1., egik=0.):   # koşan küçük gövde silüeti
    q = lambda a, b: (x + (a + b * egik) * s, y + b * s); L = [([q(0, 2.4), q(-.6, -2)], [2., 1.6]), ([q(-.6, -2), q(-3.4, -6.4)], [1.3, .9]), ([q(-.6, -2), q(2.6, -4), q(2.6, -7)], [1.3, 1.1, .9]), ([q(0, 2), q(3.4, .4)], [1., .8]), ([q(0, 2), q(-3.2, .4)], [1., .8])]
    [kuyruk(A, p, [r * s + .9 for r in w], K) for p, w in L]; A.boya(np.hypot(A.X - q(.6, 5.6)[0], A.Y - q(.6, 5.6)[1]) < 2.1 * s + .9, K); [kuyruk(A, p, [r * s for r in w], c) for p, w in L]; A.boya(np.hypot(A.X - q(.6, 5.6)[0], A.Y - q(.6, 5.6)[1]) < 2.1 * s, c)
@dugum(12)
def _():   # geride kalan: patlayan gölge
    A = bos(); patla(A, 0, 0, 10.8, 9, ((.98, LIL8[4]), (.86, LIL8[6]), (.72, LIL8[7])), .74, 10); kisi(A, -.2, .2, LIL8[2], .8); return A
@dugum(13)
def _():   # karanlık iz: arkasında yanan yol
    A = bos(); ates(A, [((x, -8), 100, b, 2.6, i, 14, 0) for i, (x, b) in enumerate(((-8, 5), (-4, 7.6), (0, 9.4)))], LIL8[2:7]); A.disla(); [A.cizgi((-10, -8.8), (9.6, -8.8), .9, .5, c) for c in (LIL8[2],)]; kisi(A, 5.4, 1, LIL8[6], .74, .2); return A
@dugum(14)
def _():   # zaman kırığı: çatlamış kum saati
    T = Y(); T.cokgen([(-5, 7), (5, 7), (.9, 0), (5, -7), (-5, -7), (-.9, 0)], 'tul', 1, 2); [T.kapsul((-6.4, y), (6.4, y), 1.3, 1.3, 'altin', 6) for y in (8, -8)]; A = ust_(T); A.boya((np.abs(A.X) < (A.Y - .4) * .56) & (A.Y < 4.6) & (A.Y > .6), LIL8[5]); A.boya((np.abs(A.X) < (-A.Y - 1.6) * .8) & (A.Y > -7) & (np.abs(A.X) < 4) & (A.Y < -3.4), LIL8[5]); [A.cizgi(a, b, .6, .6, LIL8[7]) for a, b in (((4.6, 6), (1.6, 3.4)), ((1.6, 3.4), (3, 1.6)), ((3, 1.6), (-1.6, -2)), ((-1.6, -2), (1, -4.6)))]; return A
@dugum(15)
def _():   # ikiz: birlikte vuran iki gövde, biri gölge
    A = bos(); kisi(A, -3.8, .8, LIL8[2], .92); kisi(A, 3, -.6, KEM[3], .92); [A.cizgi((x, y), (x + 4, y + 4.4), .9, .3, c) for x, y, c in ((5.6, .6, CEL[3]), (-1.4, 2.6, LIL8[5]))]; return A
# ============ GÖLGE · hava ============
@dugum(16)
def _():   # havada kaçın: kanat ve arkasında hız çizgileri
    A = bos(); q = (-3, -4.6); [(kuyruk(A, [q, top(q, (4, 4 + i * .6)), u], [1.6, 2.6, .8], K), kuyruk(A, [q, top(q, (4, 4 + i * .6)), u], [.8, 1.8, .2], LIL8[t])) for i, (u, t) in enumerate((((8.6, 8.8), 6), ((9.8, 4.2), 5), ((9, .2), 4), ((6.4, -3.4), 3)))]; A.boya(np.hypot(A.X + 3, A.Y + 4.6) < 2.2, K); A.boya(np.hypot(A.X + 3, A.Y + 4.6) < 1.4, LIL8[7]); [A.cizgi((-10, y), (-5.6 + d, y), .55, .55, LIL8[4]) for y, d in ((6, 3), (2, 1), (-8.4, 2))]; return A
@dugum(17)
def _():   # düşüş çizgisi: yukarıdan saplanan bıçak, kırılan ◯
    A = bos(); yay(A, (-2.6, -4.6), 4.6, 70, 330, 1., KOR8[5]); cift(A, [(8.6, 9), (-1.4, -3)], [1.8, .5], CEL[2]); cift(A, [(8.4, 9.2), (0, -.8)], [.6, .2], CEL[3], False); [A.cizgi((8 - i * 3 - 5, 9 - i * .6), (3.4 - i * 3, 4.6 - i * .8), .5, .3, LIL8[5]) for i in range(2)]; return A
@dugum(18)
def _():   # çifte çakma: üst üste iki aşağı ok, yerde patlama
    A = bos(); patla(A, 0, -9, 9, 14, ((.98, LIL8[3]), (.66, LIL8[6])), .4); [(A.boya(cok(A, [(-6, y + 1), (0, y - 5), (6, y + 1), (6, y + 5), (0, y - 1), (-6, y + 5)]), K), A.boya(cok(A, [(-5, y + 1.4), (0, y - 3.4), (5, y + 1.4), (5, y + 3.4), (0, y - 1.4), (-5, y + 3.4)]), c)) for y, c in ((5.6, LIL8[4]), (-.4, KEM[3]))]; return A
@dugum(19)
def _():   # uçurum dansı: havada dönen halka, tepesinde yukarı ok
    A = bos(); yay(A, (0, -2), 6.2, 130, 400, 1.3, LIL8[5]); uc(A, top((0, -2), yon(414, 6.6)), 128, 5, LIL8[6]); cift(A, [(0, -5), (0, 4)], 1.1, KEM[2]); uc(A, (0, 9.4), 90, 6.4, KEM[3]); return A
# ============ GÖLGE · sırt ============
@dugum(20)
def _():   # omuzdan geç: gövdenin içinden geçen ok
    A = bos(); kisi(A, 0, 1.4, DEM[2], 1.05); cift(A, [(-10, -1), (5, -1)], [.6, 1.2], LIL8[5]); uc(A, (10.4, -1), 0, 6, LIL8[7]); return A
@dugum(21)
def _():   # gölge vuruşu: bir savuruş, arkasında moru
    A = bos(); [kuyruk(A, [top(m, yon(a, 9)) for a in range(200, 60, -20)], [.9 + w * i / 6 for i in range(7)], K) or kuyruk(A, [top(m, yon(a, 9)) for a in range(200, 60, -20)], [.1 + w * i / 6 for i in range(7)], c) for m, w, c in (((2, -5.4), 2.6, LIL8[3]), ((-1.6, -1.6), 2.6, KEM[3]))]; cift(A, [(-3, -7.6), (4, -6)], .6, LIL8[5]); return A
@dugum(22)
def _():   # sessiz adım: ayak izi ve kapalı göz
    A = bos(); [(A.boya(m, K)) for m in (np.hypot((A.X + 4.6) / 4.2, (A.Y - 1.6) / 6) < 1, np.hypot((A.X + 5) / 3.4, (A.Y + 7) / 3.4) < 1)]; [(A.boya(m, LIL8[4])) for m in (np.hypot((A.X + 4.6) / 3.2, (A.Y - 1.6) / 5) < 1, np.hypot((A.X + 5) / 2.4, (A.Y + 7) / 2.4) < 1)]; A.boya(np.hypot((A.X + 4) / 1.6, (A.Y - 2.6) / 3) < 1, LIL8[6]); [cift(A, [top((5, 5), yon(a, 5)), top((5, 5), yon(a, 8.2))], .55, KEM[2]) for a in (222, 270, 318)]; yay(A, (5, 5), 4.8, 200, 340, 1.1, KEM[3]); return A
@dugum(23)
def _():   # gece yarısı: hilal ve önünden geçen hançer
    A = bos(); m = lambda k: (np.hypot(A.X + 1.6, A.Y - .6) < 9 * k) & (np.hypot(A.X - 3.2, A.Y - 3) > 7.6 / k); A.boya(m(1.1), K); A.boya(m(.98), LIL8[5]); A.boya(m(.98) & (np.hypot(A.X + 1.6, A.Y - .6) < 7.6), LIL8[7]); cift(A, [(9, 8.6), (6, 5.2)], 1.1, renk('ahsap', 2)); cift(A, [(3.6, 7), (8, 3)], .8, ALT[2]); cift(A, [(5.4, 4.6), (-3.4, -5)], [1.6, .3], CEL[2]); cift(A, [(5.2, 5), (-1.6, -2.6)], [.5, .2], CEL[3], False); return A
# ============ RUH · adak ============
@dugum(24)
def _():   # adak: damlayan kan, altında yanan Ruh
    A = bos(); ates(A, [((0, -9), 90, 11, 5, 1, 12, 0), ((-4, -8.4), 108, 7.4, 3, 3, 12, 0), ((4, -8.4), 72, 7.4, 3, 5, 12, 0)], RUH8[2:7]); A.disla(); damla(A, 0, 3.6, 2.9); return A
@dugum(25)
def _():   # kanla öde: yarısı kanla dolan Ruh taşı
    A = bos(); goz(A, 0, 0, 1., RUH8, 8.2); d = np.abs(A.X) * 1.2 + np.abs(A.Y) * .8; m = (d < 8.2) & (A.Y < .8 + .8 * np.sin(A.X * 1.1)); A.boya(m, KAN[1]); A.boya(m & (d < 6), KAN[2]); A.boya(m & (np.hypot(A.X - 1.4, A.Y + 3) < 1.3), KAN[3]); A.boya((np.abs(A.Y - .9 - .8 * np.sin(A.X * 1.1)) < .6) & (d < 8), KAN[3]); return A
@dugum(26)
def _():   # eşikte: dibinde azıcık can kalan yürek, çevresi alev
    A = bos(); ates(A, [((-7, -5), 100, 13, 4, 1, 12, 0), ((7, -5), 80, 13, 4, 3, 12, 0), ((0, -2), 90, 12.6, 6, 5, 10, 0)], KOR8[2:7]); A.disla(); yurek(A, 0, -2.4, 5.8, KAN, .4, (70, 48, 86, 255)); return A
@dugum(27)
def _():   # kan borcu: damla, çevresinde geri dönen ok
    A = bos(); yay(A, (0, 0), 8.2, 60, 330, 1.2, KAN[2]); uc(A, top((0, 0), yon(352, 8.8)), 70, 5.6, KAN[3]); damla(A, 0, -1.8, 3.1); return A
# ============ RUH · çağıran ============
@dugum(28)
def _():   # kalk: mezardan yükselen hayalet
    A = bos(); hayal(A, 0, 4.6, 1.1); A.boya(cok(A, [(-10, -5), (-4, -3.4), (4, -3.4), (10, -5), (9, -9.8), (-9, -9.8)]), K); A.boya(cok(A, [(-8.8, -5.6), (-4, -4.6), (4, -4.6), (8.8, -5.6), (8, -8.8), (-8, -8.8)]), TAS[2]); [A.cizgi((x, -5.4), (x + 1.6, -7.8), .5, .4, K) for x in (-6, -1, 4)]; [A.cizgi((s * 7.4, -1), (s * 7.4, 2.4), .6, .3, RUH8[5]) for s in (-1, 1)]; return A
@dugum(29)
def _():   # çağrı: el çanı ve sesine gelen hayalet
    A = bos(); hayal(A, 4.6, 1.6, .98); T = Y(); R = yerel((-5, -2.6), 18); T.kapsul(R(0, 3.4), R(0, 7.4), 1.2, 1., 'ahsap', 4); T.cokgen([R(-4.4, -4), R(4.4, -4), R(3, .4), R(1.4, 3.4), R(-1.4, 3.4), R(-3, .4)], 'altin', 2, 5); T.kapsul(R(-4.2, -4), R(4.2, -4), 1, 1, 'altin', 7); a = T.bitir(taban=-99); m = a[..., 3] > 0; A.a[m] = a[m]; return A
@dugum(30)
def _():   # son görev: patlayan hayalet
    A = bos(); patla(A, 0, 0, 10.8, 11, ((.98, RUH8[2]), (.82, RUH8[4]), (.66, RUH8[7])), .6, 8); hayal(A, 0, 1.6, .92, [RUH8[0], RUH8[0], RUH8[1], RUH8[1], RUH8[1], RUH8[2], RUH8[2], RUH8[3]], False); [A.boya((np.abs(A.X - q) < .95) & (np.abs(A.Y - 1.8) < 1.3), RUH8[7]) for q in (-1.1, 1.7)]; return A
@dugum(31)
def _():   # ölüler safı: yan yana üç hayalet
    A = bos(); hayal(A, -5.8, 3, .82, [RUH8[0], RUH8[1], RUH8[1], RUH8[2], RUH8[2], RUH8[3], RUH8[3]]); hayal(A, 6, 3, .82, [RUH8[0], RUH8[1], RUH8[1], RUH8[2], RUH8[2], RUH8[3], RUH8[3]]); hayal(A, 0, 1, 1.08); return A
# ============ RUH · biriktiren ============
@dugum(32)
def _():   # taş kabuk: Ruh taşını saran taş levhalar
    A = bos(); goz(A, 0, 0, 1., RUH8, 4.4); [(A.boya(cok(A, [top((0, 0), yon(a + s, r)) for s, r in ((-24, 6.4), (-24, 10), (0, 10.8), (24, 10), (24, 6.4), (0, 7))]), K), A.boya(cok(A, [top((0, 0), yon(a + s, r)) for s, r in ((-17, 7.4), (-18, 9.2), (0, 9.8), (18, 9.2), (17, 7.4), (0, 7.9))]), TAS[3] if 0 < a < 180 else TAS[2])) for a in range(30, 390, 60)]; return A
@dugum(33)
def _():   # sarsılmaz: yere kök salmış taş dikit, iki yandan seken oklar
    T = Y(); plaka(T, [(-4, -8), (4, -8), (3.4, 6), (1.4, 9.4), (-2, 8.6), (-3.6, 5)], 'tas', 3, 1.8, 1); T.kapsul((-7, -8.6), (7, -8.6), 1.4, 1.4, 'kayatas', 6); cizik(T, (1, 6), (0, 3), (1.4, 1), g=0); A = ust_(T, (.5, 3, ('.sts.', 'st.ts', '.sts.', '..s..'), KP)); [(cift(A, [(s * 10, 3.6), (s * 6.4, 1.4), (s * 9.6, -1.6)], .7, DEM[3])) for s in (-1, 1)]; return A
@dugum(34)
def _():   # taşan Ruh: ağzına kadar dolu kâse, kenarlarından akan ışık
    T = Y(); T.cokgen([(-7.6, 1.6), (7.6, 1.6), (5.4, -4), (2, -6.2), (-2, -6.2), (-5.4, -4)], 'tas', 3, 2); T.kapsul((0, -6), (0, -8.4), 1.6, 1.6, 'tas', 2); T.kapsul((-4, -9), (4, -9), 1.2, 1.2, 'tas', 4); A = ust_(T); A.boya(np.hypot(A.X / 8.4, (A.Y - 2.4) / 2.8) < 1, K); A.boya(np.hypot(A.X / 7.4, (A.Y - 2.4) / 1.9) < 1, RUH8[4]); A.boya(np.hypot((A.X - 1) / 4.6, (A.Y - 2.8) / 1.) < 1, RUH8[6]); [cift(A, [(s * 6.8, 2), (s * 7.8, -1.6), (s * 7.4, -b)], [1.1, 1.2, .9], RUH8[5]) for s, b in ((-1, 6), (1, 4))]; [cift(A, [(x, 4.8), (x * 1.3, 7.6)], [.8, .4], RUH8[6]) for x in (-3.4, 0, 3.6)]; return A
@dugum(35)
def _():   # büyük yangın: göbeğinde Ruh taşı yanan koca alev
    A = bos(); ates(A, [((0, -8.6), 92, 19, 7.4, .4, 14, 0), ((-5, -8), 110, 12.4, 4, 2, 14, 0), ((5, -8), 70, 13, 4, 4, 14, 0)], KOR8[2:8], ((1., 1.), (.84, .88), (.68, .74), (.5, .58), (.34, .42), (.2, .28)), 1.6); A.boya(A.Y < -9.4, (0, 0, 0, 0)); A.disla(); goz(A, 0, -4, 1., RUH8, 3.7); return A
ATLAS = {'dugum': lambda: {k: son(f()) for k, f in CIZ.items()}}
