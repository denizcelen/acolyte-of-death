# Bütün oyun seslerini kodla üretir: Kaynak/ses/<ad>_<çeşit>.wav (32 kHz, mono, 16 bit). Örnek kayıt kullanılmaz.
# Telefon hoparlörü 200 Hz altını zor verir: bas vuruşlar doyurularak üst armonikle duyurulur.
import os, numpy as np, wave
from scipy.signal import butter, sosfilt
H = 32000; KOK = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'Kaynak', 'ses'); os.makedirs(KOK, exist_ok=True)
rg = np.random.RandomState(1)
def t(s): return np.arange(int(H * s)) / H
def gur(s): return rg.uniform(-1, 1, int(H * s))
def suz(x, a, b=None, tip=None): return sosfilt(butter(2, [a, b] if b else a, tip or ('band' if b else 'low'), fs=H, output='sos'), x)
def yuk(x, a): return suz(x, a, None, 'high')
def son(n, k): return np.exp(-np.arange(n) / H / k)
def zarf(n, a, k): e = son(n, k); m = max(1, int(a * H)); e[:m] *= np.linspace(0, 1, m); return e
def kay(f0, f1, s, k): T = t(s); f = f1 + (f0 - f1) * np.exp(-T / k); return np.sin(2 * np.pi * np.cumsum(f) / H)
def mod(s, f, L):   # kipler: (oran, güç, sönme)
    T = t(s); return sum(g * np.sin(2 * np.pi * f * o * T + rg.uniform(0, 6)) * np.exp(-T / k) for o, g, k in L)
def doy(x, k): return np.tanh(x * k) / np.tanh(k)
def top(*p):   # (dalga, güç, gecikme sn)
    n = max(len(x) + int(d * H) for x, g, d in p); r = np.zeros(n)
    for x, g, d in p: i = int(d * H); r[i:i + len(x)] += x * g
    return r
def oda(x, s=.35, g=.18):   # kısa mezarlık yankısı
    n = int(s * H); k = gur(s) * son(n, s / 4); k = suz(k, 300, 5200); k /= np.sqrt((k ** 2).sum()); y = np.convolve(x, k)[:len(x) + n]; r = np.zeros(len(x) + n); r[:len(x)] = x; return r + np.pad(y, (0, len(r) - len(y))) * g
def yaz(ad, i, x, tepe=.9):
    x = x - x.mean(); x = x / (np.abs(x).max() + 1e-9) * tepe; m = min(len(x), int(.012 * H)); x[-m:] *= np.linspace(1, 0, m); w = wave.open(f'{KOK}/{ad}_{i}.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(H); w.writeframes((x * 32767).astype('<i2').tobytes()); w.close(); SAY.append(ad)
SAY = []
def savur(s, a, b, tepeyer, kalin=0):   # süpüren hava: bant merkezi yükselip iner
    n = int(H * s); x = gur(s); T = np.linspace(0, 1, n); e = np.where(T < tepeyer, (T / tepeyer) ** 2.2, ((1 - T) / (1 - tepeyer)) ** 1.6); y = np.zeros(n); B = 14
    for q in range(B):
        m = a + (b - a) * np.sin(np.pi * (q + .5) / B) ; sg = np.exp(-((T - (q + .5) / B) * B * .8) ** 2); y += suz(x, m * .72, min(m * 1.38, H * .47)) * sg
    r = y * e
    return r + (kalin * suz(gur(s), 90, 340) * e * 1.6 if kalin else 0)
def bas(f0, f1, s, k=.03, sert=2.6):   # gövde + telefonda duyulan üst armonik
    e = zarf(int(H * s), .001, s / 4.5); x = kay(f0, f1, s, k); a = suz(np.tanh((x + .3) * sert * 3), 210, 1100) * e; return .55 * doy(x * e, sert) + 1.5 * a
def tik(f, s=.012): return yuk(gur(s), f) * son(int(H * s), s / 4)
# --- temas: her vuruşun ilk 10 ms'si
for i in range(4): yaz('temas', i, top((tik(2600 + 300 * i), 1, 0), (suz(gur(.06), 500, 2400) * son(int(.06 * H), .012), .9, .001), (bas(260 + 14 * i, 120, .08, .015), .7, 0)))
for i in range(4): yaz('temas_agir', i, top((tik(1900 + 250 * i, .018), 1, 0), (suz(gur(.14), 260, 1900) * son(int(.14 * H), .026), 1.1, .001), (bas(230 + 10 * i, 82, .17, .024, 3.4), 1.1, 0)))
yaz('bas', 0, oda(top((bas(190, 52, .42, .045, 4), 1, 0), (suz(gur(.2), 80, 420) * son(int(.2 * H), .05), .7, 0)), .3, .12))
yaz('cinlama', 0, mod(1.0, 1240, [(1, 1, .28), (1.51, .6, .2), (2.34, .5, .14), (3.2, .3, .08), (1.007, .6, .3)]) * zarf(int(H), .002, .3), .7)
# --- malzeme gövdeleri
for i in range(4):
    p = 1 + .07 * (i - 1.5)
    kir = [(suz(gur(.03), 1400, 6500) * son(int(.03 * H), .006), .5 + .4 * rg.rand(), .008 + .016 * j + .008 * rg.rand()) for j in range(4)]
    yaz('vur_kemik', i, top((mod(.16, 720 * p, [(1, 1, .02), (1.83, .8, .014), (2.9, .6, .01), (4.3, .4, .006)]), 1, 0), *kir))
    yaz('vur_et', i, top((suz(gur(.16), 160 * p, 900 * p) * zarf(int(.16 * H), .002, .032), 1.2, 0), (bas(180 * p, 78, .13, .02, 2.2), .8, 0), (suz(gur(.05), 900, 2600) * son(int(.05 * H), .01), .5, .012), (suz(gur(.03), 1500, 5000) * son(int(.03 * H), .006), .3, .03)))
    yaz('vur_zirh', i, top((mod(.5, 610 * p, [(1, 1, .09), (1.62, .8, .07), (2.41, .7, .05), (3.77, .5, .035), (5.2, .35, .02)]), 1, 0), (tik(3000), .8, 0), (bas(210, 95, .1, .015), .6, 0)))
    yaz('vur_ahsap', i, top((mod(.18, 310 * p, [(1, 1, .03), (2.1, .7, .018), (3.4, .5, .01)]), 1, 0), (suz(gur(.09), 700, 3800) * son(int(.09 * H), .018), .7, .003), (tik(2400), .5, 0)))
    yaz('vur_tas', i, top((mod(.14, 480 * p, [(1, 1, .016), (1.7, .9, .012), (2.6, .6, .009)]), 1, 0), (suz(gur(.2), 600, 3000) * son(int(.2 * H), .04), .6, .006)))
    yaz('kalkan', i, top((mod(.42, 390 * p, [(1, 1, .06), (1.41, .9, .06), (2.2, .7, .05), (3.1, .6, .03), (4.7, .4, .02)]), 1, 0), (tik(3400, .02), 1, 0), (mod(.1, 480 * p, [(1, 1, .014), (1.7, .8, .01)]), .8, 0)))
# --- savurmalar
for i in range(4): yaz('savur', i, savur(.15 + .01 * i, 900 + 90 * i, 3300 + 220 * i, .42), .5)
for i in range(2): yaz('savur_orta', i, savur(.22 + .02 * i, 620, 2700 + 200 * i, .45, .5), .62); yaz('savur_agir', i, savur(.32 + .03 * i, 330, 1900 + 200 * i, .5, 1.1), .8)
# --- imzalar
T = t(2.9); f = 311.1
can = sum(g * np.sin(2 * np.pi * f * o * T + 2 * np.pi * rg.rand()) * np.exp(-T / k) * (1 + .12 * np.sin(2 * np.pi * v * T)) for o, g, k, v in [(.5, .55, 1.15, .7), (1, 1, .85, 1.1), (1.189, .8, .62, 1.7), (1.5, .42, .5, 0), (2, .95, .48, 2.3), (2.01, .5, .52, 0), (2.52, .4, .3, 0), (2.98, .5, .26, 0), (4.05, .42, .16, 0), (5.3, .3, .1, 0), (6.7, .2, .06, 0)])
yaz('can', 0, oda(top((can, 1, 0), (tik(3200, .02), 1.6, 0), (suz(gur(.05), 1200, 5000) * son(int(.05 * H), .009), 1.3, 0), (bas(240, 110, .16, .02, 3), 1.2, 0)), .8, .22), .95)
yaz('crit', 0, top((mod(.55, 1660, [(1, 1, .1), (1.5, .9, .12), (2.0, .5, .08), (3.01, .4, .05)]), .8, .012), (tik(4200, .02), 1.2, 0), (savur(.12, 2400, 7000, .2), 1, 0)), .8)
yaz('denge_kir', 0, oda(top((bas(300, 96, .26, .03, 3.6), 1.1, 0), (suz(gur(.05), 700, 3600) * son(int(.05 * H), .01), 1.5, 0), *[(mod(.3, 900 * r, [(1, 1, .04), (1.7, .7, .03), (2.9, .5, .02)]), .5, d) for r, d in ((1, .015), (1.27, .045), (.82, .08), (1.6, .11), (1.1, .16))]), .4, .15))
yaz('son_vurus', 0, oda(top((bas(230, 44, .8, .07, 5), 1.3, 0), (suz(gur(.35), 120, 1500) * son(int(.35 * H), .07), 1.1, 0), (tik(1800, .03), 1, 0), (can[:int(1.4 * H)] * son(int(1.4 * H), .4), .28, .02)), .7, .24), .97)
yaz('hasat', 0, oda(top((savur(.62, 160, 1500, .85, .9), 1, 0), (mod(1.0, 155.5, [(1, 1, .5), (1.5, .6, .4), (2, .5, .35), (3, .3, .2)]) * np.minimum(1, t(1.0) * 4), .5, 0)), .6, .2), .85)
yaz('kil_payi', 0, oda(top((savur(.3, 5200, 900, .15), .8, 0), (mod(.9, 932, [(1, 1, .3), (1.498, .7, .26), (2.002, .4, .2)]) * zarf(int(.9 * H), .02, .3), .6, .02)), .5, .25), .8)
yaz('ruh_iptal', 0, oda(top((savur(.2, 700, 4200, .3), 1, 0), (mod(.6, 622, [(1, 1, .16), (2.01, .5, .12), (2.99, .4, .08)]), .7, 0), (bas(260, 90, .16, .03), .8, 0)), .4, .2), .85)
# --- uyarılar: karşıla ince, kaç tok, zıpla yükselen; gözü kapalı ayrılır
def ton(L, s, k, a=.004): return mod(s, 1, [(fr, g, k) for fr, g in L]) * zarf(int(s * H), a, k)
yaz('uyari_karsila', 0, top((ton([(1865, 1), (3730, .3)], .16, .045), 1, 0), (ton([(2489, 1), (4978, .25)], .2, .06), .9, .07)), .42)
yaz('uyari_kac', 0, doy(top((ton([(147, 1), (294, .9), (441, .7), (588, .4), (156, .8)], .42, .13), 1, 0), (ton([(139, 1), (278, .9), (417, .7), (556, .4)], .42, .14), 1, .13)), 2), .75)
n = int(.26 * H); yaz('uyari_zipla', 0, np.sin(2 * np.pi * np.cumsum(np.linspace(420, 1250, n)) / H) * np.hanning(n) + .4 * np.sin(4 * np.pi * np.cumsum(np.linspace(420, 1250, n)) / H) * np.hanning(n), .45)
yaz('uyari_son', 0, ton([(2900, 1)], .05, .014), .35)
yaz('parilti', 0, ton([(3136, 1), (4699, .5)], .2, .05), .35); yaz('agir_dolu', 0, top((ton([(1245, 1), (1868, .7), (3736, .4)], .3, .08), 1, 0), (tik(5000), .5, 0)), .55)
yaz('agir_kur', 0, savur(.3, 180, 520, .8, 1), .45)
# --- savunma ve hareket
for i in range(2):
    yaz('kacin', i, savur(.2, 520 + 60 * i, 1700 + 200 * i, .25, .5), .5); yaz('zipla', i, top((savur(.13, 420, 1200 + 150 * i, .3), 1, 0), (bas(170, 120, .06, .02, 1.5), .3, 0)), .35)
    yaz('siper', i, top((mod(.25, 330 + 25 * i, [(1, 1, .05), (1.6, .8, .04), (2.7, .5, .02)]), 1, 0), (bas(200, 90, .14, .02), 1, 0), (tik(2200), .6, 0)), .75)
    yaz('yaralan', i, top((suz(gur(.2), 220, 1300) * zarf(int(.2 * H), .001, .04), 1.2, 0), (bas(320, 80, .25, .04, 3.4), 1, 0), (ton([(233 - 12 * i, 1), (247 - 12 * i, 1), (466, .4)], .3, .08), .5, .01)), .85)
yaz('karsila_kalk', 0, top((savur(.09, 1500, 3000, .3), 1, 0), (mod(.12, 1500, [(1, 1, .02), (1.6, .6, .015)]), .35, .03)), .32)
for i in range(4): yaz('adim', i, top((suz(gur(.07), 260 + 40 * i, 1300 + 90 * i) * zarf(int(.07 * H), .004, .014), 1, 0), (suz(gur(.05), 1800, 4200) * zarf(int(.05 * H), .008, .01), .25, .01)), .35)
yaz('kon', 0, top((bas(150, 70, .12, .02, 2), 1, 0), (suz(gur(.12), 240, 1500) * zarf(int(.12 * H), .002, .025), .8, 0)), .5)
yaz('yere_dus', 0, top((bas(140, 56, .2, .03, 3), 1, 0), (suz(gur(.2), 200, 1400) * zarf(int(.2 * H), .002, .045), 1, 0), (suz(gur(.03), 1200, 4500) * son(int(.03 * H), .007), .5, .05)), .75)
yaz('yer_vur', 0, oda(top((bas(170, 42, .5, .05, 4.4), 1.2, 0), (suz(gur(.4), 140, 1200) * zarf(int(.4 * H), .001, .08), 1, 0), *[(suz(gur(.04), 700, 3200) * son(int(.04 * H), .01), .35, .05 + .05 * j) for j in range(5)]), .3, .12), .9)
yaz('duvar', 0, top((bas(190, 60, .26, .03, 3.6), 1, 0), (suz(gur(.3), 300, 2200) * zarf(int(.3 * H), .001, .05), 1, 0)), .85)
yaz('kalkan_ac', 0, oda(top((mod(.7, 300, [(1, 1, .15), (1.41, .9, .13), (2.2, .8, .1), (3.4, .6, .06)]), 1, 0), (tik(2600, .02), 1, 0), (bas(220, 70, .2, .03), 1, 0)), .3, .12), .9)
yaz('ruh', 0, ton([(784, 1), (1175, .7), (1568, .35)], .4, .1, .008), .4)
yaz('iksir', 0, top(*[(np.sin(2 * np.pi * np.cumsum(np.linspace(260 + 60 * j, 520 + 80 * j, 1600)) / H) * np.hanning(1600), .8, .08 * j) for j in range(4)]), .4)
yaz('iyiles', 0, oda(top(*[(ton([(q, 1), (q * 2, .3)], .5, .16, .02), .7, .06 * j) for j, q in enumerate((523, 659, 784, 1047))]), .4, .2), .5)
yaz('dogus', 0, oda(top((suz(gur(.7), 120, 800) * np.hanning(int(.7 * H)), 1.3, 0), *[(suz(gur(.05), 500, 2600) * son(int(.05 * H), .012), .5, .08 * j) for j in range(7)]), .3, .15), .6)
yaz('ok_at', 0, top((mod(.18, 196, [(1, 1, .04), (2.0, .7, .03), (3.02, .5, .02)]), 1, 0), (savur(.16, 1500, 4600, .2), .9, .01)), .6)
yaz('ok_saplan', 0, top((mod(.2, 260, [(1, 1, .04), (2.7, .6, .03)]), 1, 0), (tik(1800), 1, 0)), .55)
yaz('oldun', 0, oda(top((bas(160, 36, 1.1, .12, 4), 1, 0), (sum(g * np.sin(2 * np.pi * 116.5 * o * t(2.4)) * np.exp(-t(2.4) / k) for o, g, k in ((1, 1, .8), (1.19, .8, .6), (2, .8, .45), (2.98, .4, .25))), .8, .12)), .8, .25), .9)
yaz('menu', 0, top((ton([(880, 1), (1760, .3)], .08, .02), 1, 0), (tik(3000, .008), .4, 0)), .35)
def inilti(f0, f1, s, puru): T = t(s); F = np.linspace(f0, f1, len(T)) * (1 + .03 * np.sin(2 * np.pi * 6 * T)); d = np.cumsum(F) / H % 1 * 2 - 1; x = d * (1 - puru + puru * gur(s)); return sum(suz(x, a, b) * g for a, b, g in ((380, 700, 1), (900, 1400, .6), (2200, 2900, .25))) * zarf(len(T), .02, s / 2.5)
yaz('olum_ayaklanan', 0, oda(top((inilti(150, 74, .55, .35), 1, 0), (suz(gur(.25), 160, 900) * zarf(int(.25 * H), .002, .05), .5, .1)), .4, .2), .75)
yaz('olum_kalkanli', 0, oda(top((inilti(110, 60, .5, .3), .8, 0), *[(mod(.35, 420 * r, [(1, 1, .06), (1.6, .8, .05), (2.8, .5, .03)]), .5, d) for r, d in ((1, .08), (1.3, .2), (.8, .3), (1.6, .37))]), .4, .15), .8)
yaz('olum_okcu', 0, oda(top(*[(mod(.12, 620 * rg.uniform(.7, 1.6), [(1, 1, .018), (1.8, .7, .012), (3, .5, .008)]), rg.uniform(.4, 1), .035 * j + .02 * rg.rand()) for j in range(13)]), .3, .15), .75)
yaz('olum_kukla', 0, gur(.05) * 0 + tik(2000, .05), .1)
# --- beş işaretin son ikisi (sonda: üstteki seslerin rastgele akışı değişmesin). ◯ yükselen iki tık, ⛓ çekilen zincir
yaz('uyari_boz', 0, top((ton([(311, 1), (622, .6), (933, .3)], .34, .16, .09), 1, 0), (ton([(415, 1), (830, .6), (1245, .3)], .34, .16, .09), 1, .16)), .55)
yaz('uyari_tut', 0, top(*[(mod(.1, 1180 + 170 * j, [(1, 1, .02), (1.62, .7, .015), (2.7, .4, .01)]), .7 + .1 * j, .05 * j) for j in range(5)]), .5)
yaz('boz_kir', 0, oda(top((mod(.6, 740, [(1, 1, .12), (1.52, .8, .1), (2.37, .6, .06), (3.4, .4, .04)]), 1, 0), (tik(3600, .02), 1.4, 0), (bas(280, 96, .2, .03, 3), 1, 0), *[(mod(.2, 1300 * r, [(1, 1, .03), (1.9, .6, .02)]), .4, q) for r, q in ((1, .05), (1.3, .09), (.8, .14))]), .4, .18), .9)
yaz('tutuldu', 0, top((bas(220, 80, .2, .03, 3), 1, 0), *[(mod(.16, 900 + 130 * j, [(1, 1, .025), (1.7, .7, .02), (2.9, .4, .012)]), .8, .03 * j) for j in range(4)]), .8)
yaz('tut_kop', 0, oda(top((mod(.4, 1040, [(1, 1, .07), (1.48, .8, .05), (2.6, .6, .03)]), 1, 0), (tik(3000, .02), 1.3, 0), (savur(.2, 900, 4200, .3), .7, .02), *[(mod(.15, 1500 * r, [(1, 1, .02), (2.1, .5, .015)]), .45, q) for r, q in ((1, .06), (1.2, .1), (.85, .15), (1.4, .19))]), .35, .15), .85)
print(len(SAY), 'ses,', sum(os.path.getsize(f'{KOK}/{x}') for x in os.listdir(KOK)) // 1024, 'KB')
