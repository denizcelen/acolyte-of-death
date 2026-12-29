# Silah kapıları: engel karoları (16×16, kök sol üst, her yöne döşenir; 0 sağlam, 1 sökülüyor), yayın nişanı, ruh halkası, derin yuva. Sıra SilahAd'daki numaradır.
import math, numpy as np
from nesneler import R8, RUH8, LIL8, KOR8
TASR = R8(0x100d1a, 0x2a2539, 0x3d3650, 0x524965, 0x74698a); KEM = R8(0x1b1526, 0x4a3f4c, 0x857568, 0xbfae8e, 0xe8dcb8); KUM = R8(0x1a0c1c, 0x3a1430, 0x5e2040, 0x86344e, 0xb05a62); TUN = R8(0x1c1420, 0x4a3226, 0x7c5a30, 0xb48a42, 0xe6c878); GOL = R8(0x0a0814, 0x171028, 0x261a40, 0x3a285e, 0x5a4288)
def bos(c, n=16): a = np.zeros((n, n, 4), np.uint8); a[:] = c; return a
def cizgi(a, x0, y0, x1, y1, c):
    n = max(abs(x1 - x0), abs(y1 - y0), 1)
    for i in range(n + 1): a[round(y0 + (y1 - y0) * i / n) % a.shape[0], round(x0 + (x1 - x0) * i / n) % a.shape[1]] = c
def yaz(a, satir, pal, x0=0, y0=0):
    for y, l in enumerate(satir):
        for x, c in enumerate(l):
            if c in pal: a[(y + y0) % a.shape[0], (x + x0) % a.shape[1]] = pal[c]
def perde(i):   # kıvrımlı kumaş, ortasında kemik ipliğiyle çapraz dikiş; 1: dikişlerin yarısı sökük, arası açılmış
    a = bos(KUM[2])
    for x in range(16): a[:, x] = KUM[[1, 2, 3, 3, 2, 1, 0, 1, 1, 0, 1, 2, 3, 4, 3, 2][x]]
    a[::4, 2] = KUM[4]; a[2::4, 13] = KUM[3]; a[:, 7:9] = KUM[0]
    for y in (1, 9) if i == 0 else (9,):
        cizgi(a, 5, y, 10, y + 5, KEM[3]); cizgi(a, 10, y, 5, y + 5, KEM[4])
    if i: a[0:8, 6:10] = GOL[0]; a[1, 5] = a[6, 10] = KEM[3]; a[2, 4] = a[7, 11] = KEM[2]
    return a
def zemin(i):   # yontma taş: üstten vurulmuş, ortasından yayılan derin çatlaklar; aralarından ruh ışığı sızar
    a = bos(TASR[3]); a[0] = TASR[4]; a[15] = TASR[0]; a[:, 0] = TASR[4]; a[:, 15] = TASR[1]; a[1:15, 1:15] = TASR[3 if i == 0 else 2]
    for p in (((8, 0), (6, 4), (9, 8), (7, 12), (8, 15)), ((6, 4), (2, 6), (0, 5)), ((9, 8), (13, 7), (15, 10)), ((7, 12), (3, 14))) + ((((9, 8), (12, 13)), ((6, 4), (10, 2), (15, 3))) if i else ()):
        for q, r in zip(p, p[1:]): cizgi(a, *q, *r, TASR[0]); cizgi(a, q[0] + 1, q[1], r[0] + 1, r[1], RUH8[1 + i])
    return a
KEMIK = ('.kk..........kk.', 'kwwk.kkkkk.kwwk.', 'kwwwkwwwwwkwwwk.', '.kwwwwssswwwwk..', 'kwwskkkkkkkswwk.', 'kssk.......kssk.', '.kk..........kk.', '................')
def kemikler(i):   # iki sıra uyluk kemiği, arası koyu; 1: aralıklar açılmış
    a = bos(KEM[0]); p = dict(k=KEM[1], w=KEM[4], s=KEM[2]); yaz(a, KEMIK, p, 0, 0); yaz(a, KEMIK, p, 8, 8); a[7] = a[15] = TASR[0]
    if i: a[3:6, 5:9] = GOL[0]; a[10:13, 12:15] = GOL[0]; a[12, 11] = KEM[4]
    return a
def gozlu(i):   # taş kapı: her karoda yarı kapalı bir göz
    a = bos(TASR[2]); a[0] = TASR[4]; a[15] = TASR[0]; a[:, 0] = TASR[3]; a[:, 15] = TASR[0]
    yaz(a, ('...kkkkkk...', '..kllllllk..', '.kllccccllk.', 'klcCwwwwCclk', '.kccCwwCcck.', '..kkccccvk..', '....kkkk....'), dict(k=TASR[0], l=TASR[4], c=LIL8[2], C=LIL8[4], w=LIL8[7], v=LIL8[2]), 2, 4); return a
def titresen(i):   # tunç levha: iç içe ses halkaları, köşe perçinleri; 1: halkalar kayık
    a = bos(TUN[2]); a[0] = TUN[4]; a[15] = TUN[0]; a[:, 0] = TUN[3]; a[:, 15] = TUN[0]
    for y in range(1, 15):
        for x in range(1, 15):
            r = math.hypot(x - 7.5 + (i * (1 if y % 4 < 2 else -1)), y - 7.5); a[y, x] = TUN[4] if 2.4 < r < 3.3 or 5.7 < r < 6.5 else (TUN[1] if 3.3 <= r < 4.2 or 6.5 <= r < 7.2 else (TUN[0] if r < 1.2 else TUN[2]))
    for x, y in ((2, 2), (13, 2), (2, 13), (13, 13)): a[y, x] = TUN[4]; a[y + 1 if y < 8 else y - 1, x] = TUN[0]
    return a
def mezar(i):   # dik mezar taşı: ortasında tabut biçiminde boş oyuk; 1: içi ışır
    a = bos(TASR[3]); a[0] = TASR[2]; a[8] = TASR[2]; a[:, 0] = TASR[4]; a[:, 15] = TASR[1]; a[:, 3:13] = TASR[1]; a[:, 4:12] = TASR[0]; a[:, 12] = TASR[4]; a[:, 3] = TASR[0]
    a[::4, 7:9] = RUH8[1 + 2 * i]; a[2::4, 6] = a[2::4, 9] = RUH8[0 + 2 * i]
    if i: a[:, 5:11:5] = RUH8[1]
    return a
def golge(i):   # kıvrılan kara duman, içinden bakan soluk noktalar
    a = bos(GOL[1]); Y, X = np.mgrid[0:16, 0:16]; v = np.sin((X + 3 * np.sin((Y + i * 8) * math.pi / 8)) * math.pi / 4) + np.sin((Y + i * 4) * math.pi / 4 + X * math.pi / 8)
    for e, c in ((-.9, 0), (.2, 2), (1., 3), (1.6, 4)): a[(v > e) if c else (v < e)] = GOL[c]
    a[5, 4 + i] = a[5, 7 + i] = LIL8[6]; a[12, 11 - i] = a[12, 14 - i] = LIL8[5]; return a
def parmaklik(i):   # dik omurga çubukları, aralığı boş; 1: biri kesik
    a = np.zeros((16, 16, 4), np.uint8)
    for n, x in enumerate((2, 7, 12)):
        for y in range(16):
            if i and n == 1 and 5 <= y <= 10: continue
            w = y % 8 in (0, 1, 7); a[y, x - (1 if w else 0):x + (4 if w else 3)] = KEM[2]; a[y, x] = KEM[4 if y % 8 != 6 else 1]; a[y, x + 1] = KEM[3 if y % 8 != 6 else 1]; a[y, x + (3 if w else 2)] = KEM[1]
    a[3:5] = np.where(a[3:5, :, 3:] > 0, a[3:5], KEM[1]); a[3, ::3] = KEM[2]; return a
def hedef(i):   # duvardaki nişan: taş halka, içinde açık göz; 1 göz kırpar, 2 vurulmuş
    a = np.zeros((24, 24, 4), np.uint8)
    for y in range(24):
        for x in range(24):
            r = math.hypot(x - 11.5, y - 11.5)
            if r < 11.8: a[y, x] = TASR[0] if r > 10.8 else (TASR[4] if r > 8.8 and y < 12 else (TASR[2] if r > 8.8 else (TASR[0] if r > 7.8 else (LIL8[3] if r > 5.4 else (LIL8[1] if r > 3.4 else LIL8[7])))))
    if i == 1: a[8:16, 5:19] = np.where(a[8:16, 5:19, 3:] > 0, TASR[3], a[8:16, 5:19]); a[12, 6:18] = TASR[0]
    if i == 2: a[5:19, 5:19] = np.where(a[5:19, 5:19, 3:] > 0, TASR[1], a[5:19, 5:19]); cizgi(a, 6, 6, 16, 17, TASR[0]); cizgi(a, 16, 7, 8, 16, TASR[0]); cizgi(a, 7, 6, 17, 17, TASR[4])
    return a
def halka(i):   # havada dönen ruh halkası: eni daralıp genişler, içi boş
    a = np.zeros((26, 26, 4), np.uint8); g = (1., .82, .5, .82)[i]
    for y in range(26):
        for x in range(26):
            r = math.hypot((x - 12.5) / g, y - 12.5)
            if 7.6 < r < 12.2: a[y, x] = RUH8[1] if r > 11.3 or r < 8.4 else (RUH8[7] if r < 10 and y < 13 else RUH8[4 if y < 13 else 3])
    for q in range(4): t = q * math.pi / 2 + i * math.pi / 8; X, Y = round(12.5 + 12 * g * math.cos(t)), round(12.5 + 12 * math.sin(t)); a[min(25, max(0, Y)), min(25, max(0, X))] = RUH8[7]
    return a
def yuva(i):   # yere gömülü taş bilezik, ortasında dar ve derin delik; içinden ışık vurur
    a = np.zeros((14, 30, 4), np.uint8); yaz(a, ('......kkkkkkkkkkkkkkkkkk......', '...kkkllllllllllllllllllkkk...', '..klllmmmmkkkkkkkkkkmmmmlllk..', '.klmmmmmkkccCCCCCCcckkmmmmmsk.', '.ksmmmmmmkkkkkkkkkkkkmmmmmssk.', '..ksssmmmmmmmmmmmmmmmmmmsssk..', '...kkkssssssssssssssssskkkk...', '......kkkkkkkkkkkkkkkkkk......'), dict(k=TASR[0], l=TASR[4], m=TASR[3], s=TASR[1], c=RUH8[2 + i], C=RUH8[5 + i]), 0, 6); return a
K = {1: perde, 2: zemin, 6: kemikler, 5: gozlu, 7: titresen, 8: mezar, 9: golge, 10: parmaklik}
def topla():
    s = {f'engel_{n}_{i}': (f(i), 0, 0) for n, f in K.items() for i in range(2)}
    s.update({f'nisan_{i}': (hedef(i), 12, 12) for i in range(3)}); s.update({f'ruhhalka_{i}': (halka(i), 13, 13) for i in range(4)}); s.update({f'yuva_{i}': (yuva(i), 15, 10) for i in range(2)}); return s
ATLAS = {'gizli': topla}
