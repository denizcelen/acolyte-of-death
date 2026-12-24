# Bütün görselleri basar: Kaynak/<atlas>.png + Kaynak/gorsel.txt (ad atlas x y w h pivotX pivotY; pivot sol üstten, y aşağı).
# Çalıştır: python3 arac/uret/uret.py   (yalnız numpy + pillow gerekir)
import os, sys, numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import oyuncu, dusmanlar, efekt, yazi, dunya
KOK = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'Kaynak'); os.makedirs(KOK, exist_ok=True)
def kirp(a, px, py):
    d = a[..., 3] > 0; y = np.where(d.any(1))[0]; x = np.where(d.any(0))[0]
    if not len(y): return np.zeros((1, 1, 4), np.uint8), 0, 0
    return a[y[0]:y[-1] + 1, x[0]:x[-1] + 1], px - x[0], py - y[0]
def paketle(ad, G, satir, W=1024):   # raf paketleme, 1 piksel boşluk
    s = sorted(G, key=lambda k: (-G[k][0].shape[0], k)); x = y = 1; raf = 0; yer = {}
    for k in s:
        h, w = G[k][0].shape[:2]
        if x + w + 1 > W: x = 1; y += raf + 1; raf = 0
        yer[k] = (x, y); x += w + 1; raf = max(raf, h)
    A = np.zeros((y + raf + 1, W, 4), np.uint8)
    for k, (x, y) in yer.items(): g, px, py = G[k]; h, w = g.shape[:2]; A[y:y + h, x:x + w] = g; satir.append(f'{k} {ad} {x} {y} {w} {h} {px} {py}')
    Image.fromarray(A).save(f'{KOK}/{ad}.png'); print(ad, len(G), A.shape[1::-1])
def aydinlik(a): b = a.copy(); d = b[..., 3] > 0; c = b[d][:, :3].astype(int); b[d, :3] = np.clip(c * 45 // 100 + np.array([150, 150, 145]), 0, 250); return b
satir = []; G = {}
for a, ps in oyuncu.A.items():
    for i in range(len(ps)): G[f'oyuncu_{a}_{i}'] = kirp(oyuncu.kare(a, i), 80, 136 - 24)
paketle('oyuncu', G, satir)
for t, (f, H) in dusmanlar.TUR.items():
    G = {}; w, h = (120, 100) if t == 'kukla' else (150, 110) if t == 'ayaklanan' else (150, 116)
    for a, ps in H.items():
        for i in range(len(ps)): G[f'{t}_{a}_{i}'] = kirp(dusmanlar.kare(t, a, i), 60 if t == 'kukla' else 72, h - 22)
    paketle(t, G, satir)
G = {}
for k, (a, kx, ky) in efekt.topla().items(): G[k] = kirp(a, kx, a.shape[0] - ky)
paketle('efekt', G, satir)
G = {}
for ton, c in (('a', (0xf7, 0xf0, 0xdc)), ('r', (0x9a, 0xf6, 0xee)), ('k', (0xff, 0xc8, 0x50)), ('s', (0x9c, 0x93, 0xa4))):   # a: açık, r: ruh, k: kor, s: sönük
    for h, d in yazi.harfler().items():
        a = np.zeros((14, len(d[0]) + 2, 4), np.uint8)
        for y, s in enumerate(d):
            for x, q in enumerate(s):
                if q == '#': a[y:y + 3, x:x + 3][a[y:y + 3, x:x + 3][..., 3] == 0] = (13, 11, 24, 255)
        for y, s in enumerate(d):
            for x, q in enumerate(s):
                if q == '#': a[y + 1, x + 1] = (*c, 255) if y < 6 or ton == 's' else (*[int(v * .86) for v in c], 255)
        G[f'h{ton}_{ord(h)}'] = (a, 0, 0)
paketle('yazi', G, satir, 512)
for k, f in dunya.KATMAN.items(): a = f(); Image.fromarray(a).save(f'{KOK}/bolge1_{k}.png'); satir.append(f'bolge1_{k} bolge1_{k} 0 0 {a.shape[1]} {a.shape[0]} 0 0')
open(f'{KOK}/gorsel.txt', 'w').write('\n'.join(satir) + '\n'); print(len(satir), 'görsel')
# Uygulama simgesi: 64×64 piksel, 16 kat
g = Image.fromarray(dunya.gok()).crop((274, 24, 338, 88)); p = oyuncu.ciz(oyuncu.P(k=(0, 21), eg=8, el=(12, 28), sil=84, bas=-2, pel=-122, atki=172)).bitir(); g.paste(im := Image.fromarray(p).crop((50, 42, 114, 106)), (0, 0), im)
g.convert('RGB').resize((1024, 1024), 0).save(os.path.join(KOK, '..', 'App', 'Assets.xcassets', 'AppIcon.appiconset', 'simge.png'))
