# 1. bölgenin müziği, kodla bestelenir: Kaynak/muzik/bolge1_sakin.wav + bolge1_dovus.wav (24 kHz, mono).
# İki katman aynı uzunluktadır ve birlikte döner; dövüş başlayınca ikincisi açılır. Kuyruklar başa sarılır, dikiş duyulmaz.
import os, numpy as np, wave
from scipy.signal import butter, sosfilt
H = 24000; KOK = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'Kaynak', 'muzik'); os.makedirs(KOK, exist_ok=True)
rg = np.random.RandomState(4); VURUS = 60 / 104; OLCU = 4 * VURUS
# Re minör, 16 ölçü: (bas, akor)
AKOR = [('D', 'DFA'), ('D', 'DFA'), ('Bb', 'BbDF'), ('A', 'AC#E'), ('D', 'DFA'), ('F', 'FAC'), ('G', 'GBbD'), ('A', 'AC#E'),
        ('Bb', 'BbDF'), ('C', 'CEG'), ('D', 'DFA'), ('C', 'CEG'), ('G', 'GBbD'), ('D', 'DFA'), ('E', 'EGBb'), ('A', 'AC#E')]
N = int(len(AKOR) * OLCU * H); AD = {'C': 0, 'C#': 1, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'Bb': 10}
def hz(ad, okt): return 440 * 2 ** ((AD[ad] - 9) / 12 + okt - 4)
def ayir(s):
    r = []
    for c in s: r[-1:] = [r[-1] + c] if c in '#b' else [*r[-1:], c]
    return r
def t(s): return np.arange(int(s * H)) / H
def suz(x, a, b=None, tip=None): return sosfilt(butter(2, [a, b] if b else a, tip or ('band' if b else 'low'), fs=H, output='sos'), x)
def gur(s): return rg.uniform(-1, 1, int(s * H))
def koy(k, x, sn, g=1.0): np.add.at(k, (int(sn * H) + np.arange(len(x))) % N, x * g)
def testere(f, s, n=14): T = t(s); return sum(np.sin(2 * np.pi * f * k * T + k) / k for k in range(1, n + 1) if f * k < H * .45)
def zarf(s, a, b): T = t(s); return np.clip(T / a, 0, 1) * np.clip((s - T) / b, 0, 1)
def can_(f, s=3.2): T = t(s); return sum(g * np.sin(2 * np.pi * f * o * T) * np.exp(-T / d) for o, g, d in ((.5, .35, 1.3), (1, 1, .9), (1.19, .5, .6), (1.5, .3, .5), (2, .5, .45), (2.74, .25, .22), (4.1, .12, .1))) * np.clip(T / .003, 0, 1)
def yay(f, s, a, b, ust): T = t(s); v = 1 + .004 * np.sin(2 * np.pi * 5.2 * T) * np.clip(T / .5, 0, 1); d = np.cumsum(f * v) / H; return suz(sum(np.sin(2 * np.pi * d * k * q + k) / k for q in (1, 1.004, .996) for k in range(1, 13) if f * k < 9000), ust) * zarf(s, a, b)
def davul(f0, f1, s, sert): T = t(s); f = f1 + (f0 - f1) * np.exp(-T / .03); x = np.sin(2 * np.pi * np.cumsum(f) / H) * np.exp(-T / (s / 3.2)); return np.tanh(x * sert) / np.tanh(sert) + suz(gur(s), 900, 4000) * np.exp(-T / .008) * .5
def yanki(x, s, g):   # döngüsel yankı: kuyruk başa sarılır
    n = int(s * H); k = suz(rg.uniform(-1, 1, n) * np.exp(-np.arange(n) / H / (s / 5)), 250, 4200); k /= np.sqrt((k ** 2).sum())
    return x + g * np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(k, N), N)
def yaz(ad, x, tepe):
    x = x - x.mean(); x = np.tanh(x / np.sqrt((x ** 2).mean()) * .16 / .75) * .75; x *= min(1, tepe / np.abs(x).max())
    w = wave.open(f'{KOK}/{ad}.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(H); w.writeframes((x * 32767).astype('<i2').tobytes()); return x

sakin, dovus = np.zeros(N), np.zeros(N)
EZGI = [(0, 'A', 4, 2), (2, 'D', 5, 1), (3, 'E', 5, 1), (4, 'F', 5, 3), (7, 'E', 5, 1), (8, 'D', 5, 2), (10, 'Bb', 4, 2), (12, 'C#', 5, 3), (15, 'A', 4, 1),
        (16, 'A', 4, 2), (18, 'D', 5, 1), (19, 'F', 5, 1), (20, 'A', 5, 3), (23, 'G', 5, 1), (24, 'F', 5, 1), (25, 'E', 5, 1), (26, 'D', 5, 2), (28, 'E', 5, 4),
        (32, 'F', 5, 2), (34, 'D', 5, 2), (36, 'E', 5, 2), (38, 'C', 5, 2), (40, 'D', 5, 1), (41, 'F', 5, 1), (42, 'A', 5, 2), (44, 'G', 5, 4),
        (48, 'Bb', 5, 2), (50, 'A', 5, 1), (51, 'G', 5, 1), (52, 'F', 5, 2), (54, 'D', 5, 2), (56, 'E', 5, 2), (58, 'G', 5, 2), (60, 'E', 5, 2), (62, 'C#', 5, 2)]
for i, (b, ak) in enumerate(AKOR):
    s0 = i * OLCU; nota = ayir(ak)
    for j, n in enumerate(nota): koy(sakin, yay(hz(n, 3 if AD[n] >= 5 else 4), OLCU + .5, .5, .55, 900), s0, .11)
    koy(sakin, yay(hz(b, 2), OLCU + .3, .25, .4, 700), s0, .2)
    # dövüş: sekizlik bas ostinatosu (telefon hoparlörü için üst armonikli) + onaltılık yaylı
    for k in range(8):
        f = hz(b, 2) * (2 if k in (3, 6) else 1); s = VURUS * .46; koy(dovus, np.tanh(suz(testere(f, s), 1500) * 1.8) * zarf(s, .004, .07), s0 + k * VURUS / 2, .34 if k % 4 == 0 else .24)
    for k in range(16):
        n = nota[(0, 1, 2, 1, 0, 2, 1, 2)[k % 8]]; s = VURUS * .22; koy(dovus, suz(testere(hz(n, 4), s, 8), 3200) * np.exp(-t(s) / .06) * zarf(s, .004, .02), s0 + k * VURUS / 4, .17 if k % 4 == 0 else .09)
    for v, g in ((0, 1), (1.5, .6), (2, .85), (3.5, .55)) if i % 4 != 3 else ((0, 1), (1.5, .6), (2, .8), (2.5, .5), (3, .7), (3.25, .6), (3.5, .8), (3.75, .9)): koy(dovus, davul(170, 62, .42, 2.4), s0 + v * VURUS, .8 * g)
    for v in (1, 3): koy(dovus, suz(gur(.16), 1500, 6500) * np.exp(-t(.16) / .035) + .6 * davul(320, 180, .16, 1.5), s0 + v * VURUS, .34)
    for k in range(8): koy(dovus, suz(gur(.05), 6500, None, 'high') * np.exp(-t(.05) / .012), s0 + (k + .5 * (k % 2) * 0) * VURUS / 2, .12 if k % 2 else .07)
for v, n, o, u in EZGI: koy(sakin, can_(hz(n, o)), v * VURUS, .30); koy(dovus, yay(hz(n, o - 1), u * VURUS * .95, .04, .12, 2400), v * VURUS, .15)
a = yaz('bolge1_sakin', yanki(sakin, 2.4, .55), .8); b = yaz('bolge1_dovus', yanki(dovus, 1.1, .22), .85)
for ad, x in (('sakin', a), ('dovus', b), ('ikisi', a + b)): print(ad, f'{N / H:.1f} sn', 'tepe %.2f etkin %.3f dikiş %.3f (olağan en büyük adım %.3f)' % (np.abs(x).max(), np.sqrt((x ** 2).mean()), abs(x[0] - x[-1]), np.abs(np.diff(x)).max()), '>200Hz enerji %%%d' % (100 * (suz(x, 200, None, 'high') ** 2).mean() / (x ** 2).mean()))
