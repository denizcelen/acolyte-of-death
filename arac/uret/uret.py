# Görselleri basar: Kaynak/<atlas>.png + Kaynak/gorsel.txt (ad atlas x y w h pivotX pivotY; pivot sol üstten, y aşağı).
# Çalıştır: python3 arac/uret/uret.py [atlas …]   (boş: hepsi; yalnız numpy + pillow gerekir). Yalnız istenen atlasların satırı değişir.
import fcntl, importlib, os, sys, numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
KOK = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'Kaynak'); os.makedirs(KOK, exist_ok=True)
def kirp(a, px, py):
    d = a[..., 3] > 0; y = np.where(d.any(1))[0]; x = np.where(d.any(0))[0]
    if not len(y): return np.zeros((1, 1, 4), np.uint8), 0, 0
    return a[y[0]:y[-1] + 1, x[0]:x[-1] + 1], px - x[0], py - y[0]
def paketle(ad, G, W=1024, kes=True):   # raf paketleme, 1 piksel boşluk; aynı görsel bir kez basılır. G: ad -> (rgba, pivotX, pivotY soldan ve ÜSTTEN)
    G = {k: kirp(*v) if kes else v for k, v in G.items()}; ilk = {}; ayni = {}
    for k in sorted(G): b = (G[k][0].shape, G[k][0].tobytes()); ayni[k] = ilk.setdefault(b, k)
    s = sorted(set(ayni.values()), key=lambda k: (-G[k][0].shape[0], k)); W = max(W, max(G[k][0].shape[1] for k in s) + 2); x = y = 1; raf = 0; yer = {}
    for k in s:
        h, w = G[k][0].shape[:2]
        if x + w + 1 > W: x = 1; y += raf + 1; raf = 0
        yer[k] = (x, y); x += w + 1; raf = max(raf, h)
    A = np.zeros((y + raf + 1, W, 4), np.uint8)
    for k, (x, y) in yer.items(): g = G[k][0]; A[y:y + g.shape[0], x:x + g.shape[1]] = g
    Image.fromarray(A).save(f'{KOK}/{ad}.png'); print(ad, len(G), 'görsel,', A.shape[1::-1])
    return [f'{k} {ad} {yer[ayni[k]][0]} {yer[ayni[k]][1]} {G[k][0].shape[1]} {G[k][0].shape[0]} {G[k][1]} {G[k][2]}' for k in G]
def yazi_():
    import yazi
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
    return G
def oyuncu_(): import oyuncu; return {f'oyuncu_{a}_{i}': (oyuncu.kare(a, i), 80, 136 - 24) for a, ps in oyuncu.A.items() for i in range(len(ps))}
def dusman_(t):
    import dusmanlar; w, h = (120, 100) if t == 'kukla' else (150, 110) if t == 'ayaklanan' else (150, 116)
    return {f'{t}_{a}_{i}': (dusmanlar.kare(t, a, i), 60 if t == 'kukla' else 72, h - 22) for a, ps in dusmanlar.TUR[t][1].items() for i in range(len(ps))}
def efekt_(): import efekt; return {k: (a, kx, a.shape[0] - ky) for k, (a, kx, ky) in efekt.topla().items()}
def bolge1_(k): import dunya; return {f'bolge1_{k}': (dunya.KATMAN[k](), 0, 0)}
ATLAS = {'oyuncu': oyuncu_, 'efekt': efekt_, 'yazi': yazi_, **{t: (lambda t=t: dusman_(t)) for t in ('ayaklanan', 'kalkanli', 'okcu', 'kukla')}}
DUZ = {f'bolge1_{k}': (lambda k=k: bolge1_(k)) for k in ('gok', 'uzak', 'orta', 'yakin', 'zemin', 'on')}   # tek görsellik katmanlar: kırpılmaz
# Ek modüller: ATLAS = {atlas adı: () -> {görsel adı: (rgba dizi, pivotX, pivotY üstten)}}; DUZ = aynısı ama atlasta tek görsel, kırpılmaz
for m in ('silahlar', 'yenidusman', 'bolgeli', 'gizlidusman', 'bosslar', 'tacsiz', 'nesneler', 'temalar', 'ikonlar', 'dugumler', 'gizli', 'hava'):
    if os.path.exists(os.path.join(os.path.dirname(os.path.abspath(__file__)), m + '.py')): _m = importlib.import_module(m); ATLAS.update(getattr(_m, 'ATLAS', {})); DUZ.update(getattr(_m, 'DUZ', {}))
def genis(a, W=560): p = (W - a.shape[1]) // 2; q = W - a.shape[1] - p; return np.concatenate([a[:, :p][:, ::-1], a, a[:, -q:][:, ::-1]], 1)   # gök uzun ekranlar için iki yana ayna ile uzar (Yerlesim.enCok); ortadaki 445 aynı kalır
def duz(ad, G): (k, (a, px, py)), = G.items(); a = genis(a) if ad.endswith('_gok') else a; Image.fromarray(a).save(f'{KOK}/{ad}.png'); return [f'{k} {ad} 0 0 {a.shape[1]} {a.shape[0]} {px} {py}']
def yaz(ad, satir):   # dizinde yalnız bu atlasın satırları değişir (iki üretim yan yana koşabilir)
    with open(f'{KOK}/../yapi/gorsel.kilit' if os.path.isdir(f'{KOK}/../yapi') else '/tmp/gorsel.kilit', 'w') as f:
        fcntl.flock(f, fcntl.LOCK_EX); y = f'{KOK}/gorsel.txt'; eski = open(y).read().splitlines() if os.path.exists(y) else []
        yeni = [s for s in eski if s.split(' ')[1] != ad] + satir; open(y + '.yeni', 'w').write('\n'.join(yeni) + '\n'); os.replace(y + '.yeni', y)
if __name__ == '__main__':
    from concurrent.futures import ProcessPoolExecutor
    is_ = sys.argv[1:] or list(ATLAS) + list(DUZ)
    def yap(a): yaz(a, paketle(a, ATLAS[a](), 512 if a == 'yazi' else 1024, a != 'yazi') if a in ATLAS else duz(a, DUZ[a]()))
    if len(is_) > 1:
        import multiprocessing as mp; mp.set_start_method('fork')
        with ProcessPoolExecutor(4) as p: list(p.map(yap, is_))
    else: yap(is_[0])
    if not sys.argv[1:]:   # uygulama simgesi: 64×64 piksel, 16 kat
        import oyuncu, dunya
        g = Image.fromarray(dunya.gok()).crop((274, 24, 338, 88)); p = oyuncu.ciz(oyuncu.P(k=(0, 21), eg=8, el=(12, 28), sil=84, bas=-2, pel=-122, atki=172)).bitir(); g.paste(im := Image.fromarray(p).crop((50, 42, 114, 106)), (0, 0), im)
        g.convert('RGB').resize((1024, 1024), 0).save(os.path.join(KOK, '..', 'App', 'Assets.xcassets', 'AppIcon.appiconset', 'simge.png'))
