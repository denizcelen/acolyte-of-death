# Işık ve hava katmanları (atlas: hava). Hepsi yalnız ak, tonu ve gücü oyunda verilir (Cekirdek/Veri/IsikVeri.swift).
# Yumuşak geçiş + ince titreşim: düşük saydamlıkta basamak çizgisi görünmez, piksel dokusu korunur.
import numpy as np
BAY = (np.array([[0, 32, 8, 40, 2, 34, 10, 42], [48, 16, 56, 24, 50, 18, 58, 26], [12, 44, 4, 36, 14, 46, 6, 38], [60, 28, 52, 20, 62, 30, 54, 22], [3, 35, 11, 43, 1, 33, 9, 41], [51, 19, 59, 27, 49, 17, 57, 25], [15, 47, 7, 39, 13, 45, 5, 37], [63, 31, 55, 23, 61, 29, 53, 21]]) + .5) / 64
def ak(a, adim=8, renk=(255, 255, 255)):   # 0…1 saydamlık alanı -> RGBA; `adim`lık düzeylere titreşimle iner
    h, w = a.shape; y, x = np.mgrid[0:h, 0:w]; v = np.clip(a, 0, 1) * 255 / adim; v = np.floor(v + BAY[y % 8, x % 8]) * adim
    r = np.zeros((h, w, 4), np.uint8); r[..., :3] = renk; r[..., 3] = np.clip(v, 0, 255); r[r[..., 3] == 0] = 0; return r
def alan(w, h): y, x = np.mgrid[0:h, 0:w]; return x + .5, y + .5
def hale(R, us):   # yumuşak ışık yuvarlağı: ortası dolu, kenarı sıfıra iner
    x, y = alan(2 * R, 2 * R); h = np.hypot(x - R, y - R) / R; return ak(np.clip(1 - h, 0, 1) ** us), R, R
def huzme(w=190, h=176, egim=.42, tohum=4):   # yukarıdan eğik inen ışık demeti: birkaç şerit, aşağı doğru genişler ve söner
    x, y = alan(w, h); t = y / h; g = np.random.RandomState(tohum); m = 34 + egim * y; k = np.zeros((h, w))
    for i in range(5):
        o = (-22, -9, 3, 13, 25)[i] * (1 + .55 * t); en = (5.5, 3.2, 7.5, 2.6, 4.4)[i] * (1 + .8 * t); k += (.62, .4, .8, .35, .5)[i] * np.exp(-((x - m - o) / en) ** 2)
    k += .28 * np.exp(-((x - m) / (30 * (1 + .5 * t))) ** 2); return ak(np.clip(k, 0, 1) * np.clip(t * 4.5, 0, 1) * (1 - t) ** 1.15), 34, 0
def kenar(w=8, h=9):   # zemin üst kenarına düşen ışık: üst satır parlak, altı taşın içine söner
    a = np.zeros((h, w)); a[:] = np.array([1, .46, .34, .25, .18, .12, .08, .045, .02])[:h, None]; return ak(a, 4), 0, 0
def yansi(w=26, h=30):   # ıslak ya da cilalı zeminde ışığın aşağı uzayan yansıması: kırık yatay çizgiler
    x, y = alan(w, h); g = np.random.RandomState(9); s = g.uniform(.45, 1, h)[:, None]; kay = g.uniform(-1.6, 1.6, h)[:, None]
    return ak(np.exp(-((x - w / 2 - kay) / (4.4 + y * .16)) ** 2) * (1 - y / h) ** 1.2 * s, 6), w // 2, 0
def vinyet(w=560, h=250):   # sinema kararması: köşeler ve alt kenar; orta tamamen açık
    x, y = alan(w, h); d = np.hypot((x - w / 2) / (w * .60), (y - h * .47) / (h * .74)); return ak(np.clip((d - .62) / .55, 0, 1) ** 1.35 * .92, 6), 0, 0
def cizik(dx, dy):   # yağmur ya da kar çizgisi: ucu parlak, kuyruğu sönük
    n = max(abs(dx), dy); a = np.zeros((dy + 1, abs(dx) + 1))
    for i in range(n + 1): a[round(i * dy / n), round(i * abs(dx) / n)] = .25 + .75 * i / n
    return ak(a[:, ::-1] if dx < 0 else a, 1), abs(dx) // 2, dy // 2
def _hava():
    return {'hale_0': hale(150, 1.9), 'hale_1': hale(72, 2.), 'hale_2': hale(20, 1.7), 'huzme_0': huzme(), 'huzme_1': huzme(150, 176, .2, 7), 'isikkenar_0': kenar(), 'isikkenar_1': kenar(16), 'yansi_0': yansi(),
            'cizik_0': cizik(-5, 14), 'cizik_1': cizik(-3, 9), 'cizik_2': cizik(-2, 4), 'cizik_3': cizik(0, 6)}
ATLAS = {'hava': _hava}
DUZ = {'vinyet': lambda: {'vinyet_0': vinyet()}}
