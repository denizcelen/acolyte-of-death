# Çevre kitaplığı: 7 temanın paleti, kaya kabuğu, arka duvarı, süsü, tehlikesi, platformu. Kullanan: arac/bolum.py (fırın) ve temalar.py (kayan katmanlar).
# Her çizim bir "dizin" görselidir: piksel = malzeme * 8 + ton (0 = boş). Renk en sonda temanın paletinden gelir; ışık basamağı da yalnız paleti değiştirir.
import functools, math, numpy as np
from PIL import Image, ImageDraw
from cizer import Tuval, hx, yon, top, lerp
from iskelet import _maske, aci, cizgi, cizik, halka, kemik as uzunkemik, kafatasi, kiv_cizgi, leke, plaka, sark, yerel, zincir
B4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.
MZ = ('ic', 'tas', 'duvar', 'odun', 'demir', 'bez', 'kemik', 'altin', 'ortu', 'isik', 'cam', 'sivi', 'kenar', 'uc', 'bitki', 'gece', 'buz')
N = {a: i * 8 for i, a in enumerate(MZ)}; KARANLIK = 0x0d0b18
def ton8(*k):   # 8 ton: 8 renk verilirse aynen; azsa 0…5 arası eşit aralıkla geçer, 6 ve 7 daha açık
    if len(k) == 8: return [hx(c) for c in k]
    k = np.array([hx(c) for c in k], float); x = np.linspace(0, len(k) - 1, 6); r = [k[int(v)] + (k[min(int(v) + 1, len(k) - 1)] - k[int(v)]) * (v % 1) for v in x]
    return r + [np.minimum(255, k[-1] * 1.15 + 8), np.minimum(255, k[-1] * 1.32 + 16)]
# --- Paletler: (dış çizgi, koyu, orta, açık) ya da 8 ton. ic: kabuğun içinden karanlığa. duvar: arka duvar (düşük karşıtlık). kenar: yürünen üst yüzey. uc: tehlike.
_BUZ = (0x1a3050, 0x28507a, 0x3e7aa4, 0x66a6c8, 0x9ad0e6, 0xccf0fa, 0xf2feff, 0xffffff); _ISIK = (0x3a1a22, 0x6e2c1e, 0xa84818, 0xd06a20, 0xe88828, 0xffb040, 0xffd870, 0xfff0b0)
PAL = dict(
    mezarlik=dict(ic=(0, KARANLIK, 0x13101f, 0x1a162b, 0x221d38, 0x2b2544, 0x352e50, 0x40385e), tas=(0x15122a, 0x2a2549, 0x463e6c, 0x7a70a2), duvar=(0x15122a, 0x1d1936, 0x282346, 0x352e59), odun=(0x150f20, 0x2e2136, 0x4e394c, 0x7e6066),
        demir=(0x11102a, 0x222344, 0x3c4066, 0x7078a0), bez=(0x1a1030, 0x382250, 0x5a3a70, 0x8c6298), kemik=(0x28233e, 0x534a6a, 0x887e98, 0xc0b6c0), altin=(0x281a26, 0x583a34, 0x946a40, 0xd2a05c), ortu=(0x231e42, 0x3c345f, 0x5f5688, 0x8a80b0),
        cam=(0x14122a, 0x2a2752, 0x443f78, 0x6a62a0, 0x9890c4, 0x4b3f76, 0xc6bcc8, 0xe8e0f0), sivi=(0x14102a, 0x1c1836, 0x2a2448, 0x3c3460, 0x564c80, 0x7a70a4, 0xb0a8cc, 0xe8e0f0), kenar=(0x1a1632, 0x332c54, 0x5c5282, 0xa298c6), uc=(0x2a2440, 0x6a6084, 0xb4aab8, 0xfaf4e4), bitki=(0x120e22, 0x241c38, 0x3e3254, 0x625274)),
    mahzen=dict(ic=(0, KARANLIK, 0x140e1c, 0x1c1222, 0x26172a, 0x321e34, 0x40263e, 0x4f3049), tas=(0x180d1c, 0x361c32, 0x5a3247, 0x925868), duvar=(0x160e1d, 0x201426, 0x2c1a31, 0x3c243e), odun=(0x160b14, 0x361f20, 0x5e3a2e, 0x966446),
        demir=(0x110e1c, 0x252236, 0x433f58, 0x7c7894), bez=(0x1e0818, 0x4a1228, 0x7a2438, 0xb04e54), kemik=(0x241828, 0x57465a, 0x8f7e86, 0xc8b8b0), altin=(0x24121a, 0x5e3828, 0x9c6c3c, 0xdcac60), ortu=(0x2a1a26, 0x503a40, 0x80655a, 0xb09472),
        cam=(0x140a18, 0x2a1230, 0x4a1c40, 0x6e2a4a, 0x9a4450, 0xc87048, 0xf0b060, 0xffe0a0), sivi=(0x14060f, 0x2a0a1c, 0x44102a, 0x661a38, 0x8c2c48, 0xb84a5c, 0xe08c84, 0xffd8c8), kenar=(0x1c1020, 0x40263a, 0x74495a, 0xc89a96), uc=(0x24101a, 0x6e3c34, 0xb08a78, 0xfaf0e8), bitki=(0x130a16, 0x2a1a26, 0x46303a, 0x6a5452)),
    ocak=dict(ic=(0, 0x0e0a14, 0x150e17, 0x1d131b, 0x281a21, 0x352328, 0x443030, 0x543c38), tas=(0x130c13, 0x2b1d22, 0x4c3435, 0x866052), duvar=(0x120c13, 0x1c1319, 0x271a1f, 0x382629), odun=(0x130a0f, 0x2f1c1a, 0x523328, 0x82573e),
        demir=(0x0f0d14, 0x242028, 0x463d42, 0x867672), bez=(0x180b0f, 0x3c1e1c, 0x683a2a, 0x9c6640), kemik=(0x241a1c, 0x5e4b44, 0x9a836e, 0xd2be9e), altin=(0x24100a, 0x6c3418, 0xb46e2c, 0xf4b45c), ortu=(0x2a2226, 0x50464a, 0x84797b, 0xbeb2ae),
        cam=(0x1a0a0c, 0x4a1610, 0x862a14, 0xc04c18, 0xe88828, 0xffb040, 0xffd870, 0xfff0b0), sivi=(0x3a0e10, 0x701c12, 0xa83416, 0xd85a1a, 0xf08a28, 0xffb83e, 0xffdc74, 0xfff4c0), kenar=(0x181014, 0x3c292a, 0x724f45, 0xc89a80), uc=(0x3a0e10, 0x701c12, 0xa83416, 0xd85a1a, 0xf08a28, 0xffb83e, 0xffdc74, 0xfff4c0), bitki=(0x120a0e, 0x281a1c, 0x44302c, 0x6a5044)),
    avlu=dict(ic=(0, 0x0c0d1a, 0x111528, 0x182038, 0x212c49, 0x2d3b5b, 0x3b4e70, 0x4c6187), tas=(0x101830, 0x26375a, 0x47628a, 0x82a2c6), duvar=(0x111a32, 0x1a2541, 0x253452, 0x354868), odun=(0x11121f, 0x2a2a3c, 0x49485a, 0x747082),
        demir=(0x0e1428, 0x1f2b48, 0x3b4d70, 0x748cac), bez=(0x121638, 0x282d62, 0x46508e, 0x7888bc), kemik=(0x222c46, 0x56688a, 0x92a6be, 0xccdae4), altin=(0x1c2034, 0x4c4a56, 0x8c7e6a, 0xc8b48c), ortu=(0x30466e, 0x6484ac, 0xa6c2da, 0xe2f0fa),
        cam=(0x101a34, 0x24386a, 0x38568c, 0x5a80b0, 0x8ab0d4, 0xc8e4f4, 0xffd890, 0xfff4d0), sivi=_BUZ, kenar=(0x16213e, 0x344b72, 0x6a8cb2, 0xc0dcf0), uc=(0x203c68, 0x5088b8, 0xa0d8ee, 0xf6feff), bitki=(0x10162c, 0x202c48, 0x384a68, 0x5c7290)),
    manastir=dict(ic=(0, 0x0a0d18, 0x0b1520, 0x0f1e2a, 0x152a35, 0x1d3841, 0x284a4e, 0x365e5c), tas=(0x0a1720, 0x1a3942, 0x356260, 0x6a9c90), duvar=(0x0b1822, 0x11252f, 0x18333c, 0x24464c), odun=(0x0d1418, 0x1f2c2c, 0x3a493e, 0x647054),
        demir=(0x0a141c, 0x1a2e38, 0x375158, 0x688c88), bez=(0x0c1c24, 0x1c4046, 0x356a6c, 0x649c94), kemik=(0x16262a, 0x46605a, 0x809c88, 0xbcd0b2), altin=(0x141e1c, 0x44502c, 0x888848, 0xccc074), ortu=(0x10302a, 0x28593f, 0x4f8a56, 0x94c47e),
        cam=(0x0a1a20, 0x14404a, 0x1f6a6a, 0x3a9a84, 0x7accA0, 0xb8a850, 0x4a7ab0, 0xe8ffd0), sivi=(0x06121c, 0x0a1c28, 0x0e2a36, 0x143c48, 0x226069, 0x3f9494, 0x8ad8cc, 0xe4fff2), kenar=(0x0e2028, 0x285054, 0x5a968a, 0xb0e2ca), uc=(0x10282e, 0x3c7478, 0x8ccabe, 0xf0fff8), bitki=(0x0a1c1e, 0x17382f, 0x2e5c42, 0x568a5c),
        buz=(0x112c34, 0x1b484d, 0x2c6c6c, 0x4a938c, 0x78bcae, 0xb0e6d4, 0xe4fff2, 0xffffff)),
    ucurum=dict(ic=(0, KARANLIK, 0x12111f, 0x1a182c, 0x25213b, 0x322c4a, 0x41385a, 0x534569), tas=(0x141226, 0x2c2744, 0x524766, 0x987480), duvar=(0x14122a, 0x1d1a34, 0x292444, 0x393154), odun=(0x160f1a, 0x33232d, 0x5c4142, 0x9c7056),
        demir=(0x11101f, 0x232338, 0x40405a, 0x7e768a), bez=(0x200e1e, 0x4e1e30, 0x823a3c, 0xbc6e4e), kemik=(0x241e30, 0x564a5c, 0x92827f, 0xd4bc9c), altin=(0x24161c, 0x5e3a2c, 0xa2723a, 0xe4ae5a), ortu=(0x2a1c2a, 0x5a3c36, 0x9c6a3c, 0xe4a452),
        cam=(0x1a1428, 0x40284a, 0x7a4454, 0xb86850, 0xe89850, 0xffc070, 0xffe0a0, 0xfff4d0), sivi=(0x14122a, 0x1d1a34, 0x292444, 0x393154, 0x524766, 0x7e768a, 0xd4bc9c, 0xfff4d0), kenar=(0x1a162c, 0x3e3452, 0x7a6472, 0xf0b484), uc=(0x2a1a20, 0x6e4c3a, 0xb68e5c, 0xfff0c0), bitki=(0x140f1c, 0x2a2030, 0x483840, 0x725a52)),
    saray=dict(ic=(0, 0x0d0a16, 0x140d1c, 0x1d1224, 0x29182f, 0x38203b, 0x492a48, 0x5b3656), tas=(0x160d1c, 0x342039, 0x5c3e5c, 0x9c748c), duvar=(0x160d1d, 0x221328, 0x301a34, 0x442542), odun=(0x160a10, 0x3a1b1a, 0x64321f, 0x9e6036),
        demir=(0x110e1a, 0x26223a, 0x45405e, 0x807c9c), bez=(0x1c0614, 0x4e0e22, 0x881f30, 0xc4504a), kemik=(0x241a2c, 0x584a62, 0x927f94, 0xd2c0c8), altin=(0x24120e, 0x6a4018, 0xb67e2c, 0xf4ca66), ortu=(0x2a1a2c, 0x4e384c, 0x7e647a, 0xb89cac),
        cam=(0x120d20, 0x2a2450, 0x46407e, 0x6e6cb0, 0xa0a8dc, 0x9a2438, 0xe0a83c, 0xe8f0ff), sivi=(0x1c0614, 0x380a1c, 0x5c1428, 0x881f30, 0xb23c40, 0xd86c58, 0xf4ca66, 0xfff6c8), kenar=(0x1c1024, 0x482c4c, 0x845c78, 0xe4bcbc), uc=(0x3a1c0c, 0x9c6420, 0xecb844, 0xfff8d0), bitki=(0x130a16, 0x2a1a28, 0x44303e, 0x68505a),
        buz=(0x1e1936, 0x342d58, 0x524a82, 0x736ca8, 0x9a93c8, 0xc6c1e8, 0xeceafb, 0xffffff)))
@functools.lru_cache(None)
def renkler(tema):   # (malzeme*8, 3)
    p = dict(PAL[tema]); i = p['ic']; p['isik'] = p.get('isik', _ISIK); p['buz'] = p.get('buz', _BUZ); p['gece'] = (0x06050d, 0x090813, i[1], i[2], i[3], i[4], i[5], i[6])
    return np.array([ton8(*p[m]) for m in MZ], float).reshape(-1, 3)
def boya(a, tema): c = renkler(tema)[a].round().astype(np.uint8); return np.dstack([c, np.where(a > 0, 255, 0).astype(np.uint8)]) * (a > 0)[..., None]   # dizin -> rgba (ışıksız)
# --- 2,5B süs tuvali
class Ciz(Tuval):   # çıktısı dizin. Kök (0,0): yer süsünde taban ortası, asılı süste tepe ortası; y YUKARI
    def __init__(s, w, h, ky=2, kx=None, seed=1): super().__init__(w, h, w // 2 if kx is None else kx, ky); s.rg = np.random.RandomState(seed); s.isik = []
    def _yaz(s, maske, z, m, t): y = maske & (z > s.z); s.z[y] = z[y] if isinstance(z, np.ndarray) else z; s.m[y] = N[m]; s.t[y] = t[y] if isinstance(t, np.ndarray) else t; s.g[y] = s.grup
    def _kare(s, x, y, w, h): c, r = int(round(x + s.kx)), int(round(s.h - s.ky - y)); return slice(max(0, r - int(round(h))), max(0, r)), slice(max(0, c), max(0, c + int(round(w))))
    def nokta(s, x, y, m, t=3, z=99, w=1, h=1): k = s._kare(math.floor(x), math.floor(y), w, h); s.z[k] = z; s.m[k] = N[m]; s.t[k] = t; s.g[k] = 9999
    def kut(s, x, y, w, h, m, t=1, z=0.): M = np.zeros((s.h, s.w), bool); M[s._kare(x, y, w, h)] = 1; s._yaz(M, np.full((s.h, s.w), float(z)), m, t); s.grup += 1   # tam piksel dikdörtgen: sol, alt, en, boy
    def torna(s, cx, P, m, z=0., kay=0., o=None, a=90.):   # tornalanmış biçim: P = [(eksende yer, yarıçap) …]; varsayılan eksen dik ve cx'te; o, a: eksenin başı ve açısı (yatan fıçı a=0, devrik çan a=40)
        o = o or (cx, 0); c, n = math.cos(math.radians(a)), math.sin(math.radians(a)); X, Y = s.X - o[0], s.Y - o[1]; E, A = X * c + Y * n, X * n - Y * c; y, r = np.array(P, float).T; R = np.interp(E, y, r, 0, 0); D = np.interp(E + .5, y, r, 0, 0) - np.interp(E - .5, y, r, 0, 0); D[(E < y[0] + .5) | (E > y[-1] - .5)] = 0
        u = A / np.maximum(R, .01); ic = (np.abs(u) <= 1) & (R > .3); nz = np.sqrt(np.maximum(0, 1 - u * u)); k = 1 / np.sqrt(1 + D * D); s._yaz(ic, z + R * nz, m, s._ton((u * n - D * c) * k, (-u * c - D * n) * k, nz * k, kay)); s.grup += 1
    def sil(s, p): s.oy_(_maske(s, p))
    def oy_(s, y): s.m[y] = -1; s.z[y] = -1e9; s.g[y] = 0
    def parla(s, p, m='isik', t=4, z=99, cizgi_=False): y = _maske(s, p, cizgi_) & (z >= s.z); s.z[y] = z; s.m[y] = N[m]; s.t[y] = t; s.g[y] = 9999   # ışık: gölge ve kenar ışığı almaz
    def alev(s, x, y, b, z=60, egim=0., m='isik', t0=1):   # mum ve meşale alevi: iç içe damlalar
        for t, w, u in ((t0, 1., 1.), (t0 + 2, .72, .78), (t0 + 4, .44, .52), (t0 + 5, .2, .3)):
            g = b * .3 * w; L = b * u
            if g >= .4: s.parla([(x - g * .7, y), (x - g, y + L * .3), (x - g * .55 + egim * .3, y + L * .62), (x + egim, y + L), (x + g * .6 + egim * .4, y + L * .6), (x + g, y + L * .28), (x + g * .7, y)], m, t, z + t * .01)
    def lamba(s, x, y, r, tur='sicak'): s.isik.append((x, y, r, tur))   # fırın bu noktaya ışık pişirir (r karo)
    def mum(s, x, y, b=6, w=3, m='kemik', z=40, al=7): s.kut(x - w // 2, y, w, b, m, 2, z); s.kut(x - w // 2, y, 1, b, m, 1, z + .1); s.nokta(x, y + b, 'gece', 0, z + 1); al and s.alev(x + .5, y + b + 1, al, z + 2)
    def kenarkir(s, n, r=2., ust=None):   # silüette küçük dişler: yıpranmış taş
        d = s.m >= 0; k = d & ~(np.roll(d, 1, 1) & np.roll(d, -1, 1) & np.roll(d, 1, 0)); y, x = np.where(k if ust is None else k & (s.Y > ust))
        for i in s.rg.permutation(len(y))[:n]: s.oy_(np.hypot(s.X - s.X[y[i], x[i]], s.Y - s.Y[y[i], x[i]]) < s.rg.uniform(.6, r))
    def doku(s, n, m, uz=(2, 5), d=(-1, -1, 1)):   # malzemenin üstüne kısa yatay lekeler
        y, x = np.where((s.m == N[m]) & (s.g < 9999))
        if len(y):
            for i in s.rg.randint(len(y), size=n): L = s.rg.randint(*uz); k = (y[i], slice(x[i], x[i] + L)); o = s.m[k] == N[m]; s.t[k] = np.where(o, np.clip(s.t[k] + d[s.rg.randint(len(d))], 0, 3), s.t[k])
    def catlak(s, x, y, a, L, d=-1, kiv=38):   # kırık çizgi
        q = [(x, y)]
        while L > 0: a += s.rg.uniform(-kiv, kiv); b = s.rg.uniform(2, 4.5); q.append(top(q[-1], yon(a, b))); L -= b
        y_ = _maske(s, q, True) & (s.m >= 0) & (s.g < 9999); s.t[y_] = np.clip(s.t[y_] + d, 0, 3); return q
    def dizin(s, taban=None):   # -> (dizin, kökün x'i, kökün üstten y'si)
        if taban is not None: s.m[s.Y < taban] = -1
        d = s.m >= 0; t = s.t.copy(); el = s.g == 9999; kay = lambda a, dy, dx, b: np.pad(a, 3, constant_values=b)[3 + dy:3 + dy + s.h, 3 + dx:3 + dx + s.w]
        for dy, dx, e in ((-1, 0, 4.), (-2, 1, 5.), (-3, 1, 7.)): t[d & ~el & (kay(s.g, dy, dx, -1) != s.g) & (kay(s.z, dy, dx, -1e9) - s.z > e) & (t > 0)] -= 1
        for ax, k in ((0, 1), (0, -1), (1, 1), (1, -1)): z2, g2 = np.roll(s.z, k, ax), np.roll(s.g, k, ax); t[d & (g2 != s.g) & (z2 - s.z > 2.6) & ~el] = 0
        bos = ~d; u = kay(bos, -1, 0, True); t[d & ~el & (u | (kay(bos, 0, 1, True) & kay(bos, -1, 1, True))) & (t < 3)] += 1; r = np.where(d, s.m + 1 + t, 0)
        for dy, dx in ((1, 0), (0, -1), (-1, 0), (0, 1)): m2 = kay(s.m, dy, dx, -1); k = ~d & (r == 0) & (m2 > 0); r[k] = m2[k]
        return r.astype(np.uint8), s.kx, s.h - s.ky
# --- Taş parçaları (y AŞAĞI, düz dizi). t = gövde tonu; 0 bırakılan piksel derzdir, arkası görünür
RS = np.random.RandomState
def bol(rg, L, a, b):   # L'yi a…b boylarında parçalara böler
    r = []
    while L > b:
        w = rg.randint(a, b + 1)
        if L - w < a: w = L - a if L - a >= a else L // 2
        r.append(w); L -= w
    return r + [L]
@functools.lru_cache(None)
def blok(w, h, m, t, v, sag=1, ck=.35):   # yontma taş, tuğla
    rg = RS(w * 7919 + h * 10473 + m * 31 + t * 7 + v); a = np.full((h, w), m + t, np.uint8); buyuk = min(w, h) > 7
    for _ in range(w * h // 60): x, y = rg.randint(1, w), rg.randint(1, h); a[y, x:x + rg.randint(2, 6)] = m + t + (-1 if rg.rand() < .72 else 1)
    if rg.rand() < ck and w > 10 and h > 7:
        x, y = rg.randint(3, w - 3), 0
        while y < h and 0 < x < w: a[y, x] = m + max(0, t - 2); y += 1; x += rg.choice((-1, 0, 0, 1))
    a[-1] = m + t - 1; a[:, 0] = m + t - 1; a[0] = m + t + 1; a[1:h * 2 // 3, -1] = m + t + (1 if sag else -1)
    if buyuk: a[1, 1:max(2, int(w * rg.uniform(.35, .8)))] = m + t + 1
    for cy, cx, sy, sx in ((0, 0, 1, 1), (0, w - 1, 1, -1), (h - 1, 0, -1, 1), (h - 1, w - 1, -1, -1)):
        c = rg.choice((0, 1, 1, 2, 3) if buyuk else (0, 0, 1))
        for i in range(c):
            for j in range(c - i): a[cy + sy * i, cx + sx * j] = 0
    if buyuk and rg.rand() < .4: x = rg.randint(2, w - 3); a[-1, x:x + rg.randint(2, 5)] = 0
    return a
@functools.lru_cache(None)
def kaya(w, h, m, t, v, duz=0):   # yarma kaya: ortada düz yüz, çevresinde ışığa göre açılıp koyulan kırık yüzler. duz: üst kenar yürünür
    rg = RS(w * 131 + h * 1777 + v * 7919 + m); im = Image.new('L', (w, h)); d = ImageDraw.Draw(im); q = lambda k: rg.uniform(.06, k); W, H = w - 1, h - 1
    P = [(W * (0 if duz else q(.36)), 0), (W * (1 if duz else 1 - q(.36)), 0), (W, H * (q(.3) if duz else q(.45))), (W * (1 - q(.12)), H * (1 - q(.4))), (W * (1 - q(.42)), H), (W * q(.42), H), (W * q(.1), H * (1 - q(.42))), (0, H * (q(.3) if duz else q(.45)))]
    c = (w * rg.uniform(.4, .62), h * rg.uniform(.36, .52)); k = [rg.uniform(.42, .74) for _ in P]; I = [(c[0] + (x - c[0]) * u, c[1] + (y - c[1]) * u) for (x, y), u in zip(P, k)]
    for i in range(len(P)):
        a, b = P[i], P[(i + 1) % len(P)]; nx, ny = b[1] - a[1], -(b[0] - a[0]); L = math.hypot(nx, ny) or 1; g = (nx * .45 - ny * .9) / L; f = t + (1 if g > .5 else 0 if g > -.2 else -1)
        d.polygon([a, b, I[(i + 1) % len(P)], I[i]], fill=int(m + f))
    d.polygon(I, fill=int(m + t)); a = np.array(im)
    for i in range(len(P)):   # sırt çizgisi: birkaç açık kırık
        if rg.rand() < .3: d.line([I[i], I[(i + 1) % len(P)]], fill=int(m + min(5, t + 1)))
    if w > 12: x, y = I[rg.randint(len(I))]; d.line([(x, y), (x + rg.randint(-4, 5), y + rg.randint(2, 6))], fill=int(m + t - 2))
    a2 = np.array(im); a2[a == 0] = 0; return a2
def yapis(D, a, y, x):   # dizin görselini (0 saydam) yapıştırır, taşanı keser
    h, w = a.shape; y0, x0 = max(0, -y), max(0, -x); y1, x1 = min(h, D.shape[0] - y), min(w, D.shape[1] - x)
    if y1 > y0 and x1 > x0: a = a[y0:y1, x0:x1]; k = a > 0; D[y + y0:y + y1, x + x0:x + x1][k] = a[k]
@functools.lru_cache(None)
def gurultu(h, w, ol, s):   # döngülü yumuşak gürültü 0…1
    gh, gw = max(1, h // ol), max(1, w // ol); g = RS(s).rand(gh, gw); y, x = np.arange(h) * gh / h, np.arange(w) * gw / w; yi, xi = y.astype(int), x.astype(int); f = lambda v: v * v * (3 - 2 * v); fy, fx = f(y - yi)[:, None], f(x - xi)[None]
    a, b = g[yi][:, xi], g[yi][:, (xi + 1) % gw]; c, e = g[(yi + 1) % gh][:, xi], g[(yi + 1) % gh][:, (xi + 1) % gw]; return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + e * fx) * fy
# --- Kaya kütlesi: içteki doku (her taş kendi derinliğine göre tek tonda söner) + boşluğa bakan kenara dizilen elle seçilmiş gibi duran parçalar
SD = 384
@functools.lru_cache(None)
def ic_doku(stil):   # döngülü taş haritası: dx, dy (piksel - taş ortası), yuz (0 derz, 1 koyu yüz, 2 gövde, 3 açık yüz), rast (taş başına 0…1)
    rg = RS(11); dx, dy, yuz, ras = np.zeros((SD, SD), np.int32), np.zeros((SD, SD), np.int32), np.full((SD, SD), 2, np.int8), np.zeros((SD, SD), np.float32)
    if stil in ('tugla', 'kesme', 'saray'):
        (a, b), (c, e) = dict(tugla=((7, 7), (11, 17)), kesme=((11, 17), (17, 36)), saray=((14, 20), (24, 46)))[stil]; y = 0
        for h in bol(rg, SD, a, b + 1):
            x = rg.randint(SD)
            for w in bol(rg, SD, c, e):
                X = np.arange(x, x + w) % SD; k = np.ix_(range(y, y + h), X); dx[k] = (np.arange(w) - w // 2)[None]; dy[k] = (np.arange(h) - h // 2)[:, None]; q = np.full((h, w), 2, np.int8); q[0] = 3; q[1:-1, -2] = 3 if rg.rand() < .5 else 2; q[-1] = 0; q[:, -1] = 0
                if rg.rand() < .3: q[0, :rg.randint(2, 5)] = 0
                yuz[k] = q; ras[k] = rg.rand(); x += w
            y += h
        return dx, dy, yuz, ras
    gy, gx, ex, ey, egim = dict(kaya=(26, 19, 1., 1.35, .25), toprak=(22, 16, 1., 1.3, 0.))[stil]; cy, cx = SD / gy, SD / gx; jy, jx, jr = rg.uniform(.12, .88, (gy, gx)), rg.uniform(.12, .88, (gy, gx)), rg.rand(gy, gx).astype(np.float32); yy, xx = np.mgrid[0:SD, 0:SD]
    e1 = np.full((SD, SD), 1e9); e2 = e1.copy(); bx, by = np.zeros((SD, SD)), np.zeros((SD, SD)); iy, ix = (yy / cy).astype(int), (xx / cx).astype(int)
    for oy in (-2, -1, 0, 1, 2):
        for ox in (-2, -1, 0, 1, 2):
            v, u = iy + oy, ix + ox; Dy, Dx = yy - (v + jy[v % gy, u % gx]) * cy, xx - (u + jx[v % gy, u % gx]) * cx; e = np.hypot((Dx + Dy * egim) * ex, Dy * ey); k = e < e1; e2 = np.where(k, e1, np.minimum(e2, e)); e1 = np.where(k, e, e1)
            bx[k], by[k], ras[k] = Dx[k], Dy[k], jr[v % gy, u % gx][k]
    f = e2 - e1; g = bx * .45 - by * .9; yuz[(f < 5.5) & (g > 2)] = 3; yuz[(f < 6.5) & (g < -3)] = 1; yuz[f < 1.7] = 0
    if stil == 'toprak': k = ras < .62; yuz[k] = 2; yuz[k & (f < 1.2) & (gurultu(SD, SD, 12, 5) > .62)] = 0   # toprak: taşların çoğu düz toprağa karışır
    return bx.round().astype(np.int32), by.round().astype(np.int32), yuz, ras
ESIK = np.array([9, 15, 21, 28, 36], np.float32)   # taşın derinliği (piksel) -> ton 6, 5, 4, 3, 2, sonra 1 (düz karanlık)
UST, TAS = 7, 2   # zemin şeridinin yürünen çizgi üstündeki payı; kenarların boşluğa taşabildiği piksel
STIL = dict(mezarlik=('toprak', 'kesme'), mahzen=('tugla', 'tugla'), ocak=('kaya', 'kaya'), avlu=('kesme', 'kesme'), manastir=('kesme', 'kesme'), ucurum=('kaya', 'kaya'), saray=('saray', 'saray'))   # (açık hava, iç mekân)
def _sira(a, rg, y, x0, x1, en, boy, f, yok=0., oyna=0):   # soldan sağa parça dizisi
    x = x0
    for w in bol(rg, x1 - x0, *en):
        if rg.rand() >= yok: yapis(a, f(w, rg.randint(boy[0], boy[1] + 1), rg.randint(6)), y + (rg.randint(oyna + 1) if oyna else 0), x)
        x += w
def zemin_serit(tm, L, rg, ic, sol, sag):   # yürünen kenar: (UST + 30) × (L + 2·TAS); 0. satır karo sınırının UST üstü. sol, sag: açık uç mu
    s = STIL[tm][ic]; T, K, I = N['tas'], N['kenar'], N['ic']; a = np.zeros((UST + 30, L + 2 * TAS), np.uint8); x0, x1 = (0 if sol else TAS), (L + 2 * TAS - (0 if sag else TAS)); U = UST; b = lambda m, t: (lambda w, h, v: blok(w, h, m, t, v)); r = lambda m, t, d=0: (lambda w, h, v: kaya(w, h, m, t, v, d))
    if s == 'tugla':
        a[U:U + 22, x0:x1] = T; _sira(a, rg, U + 9, x0, x1, (10, 15), (6, 6), b(T, 3), .04); _sira(a, rg, U + 16, x0 - 6, x1, (10, 15), (6, 6), b(T, 2), .16); _sira(a, rg, U, x0, x1, (17, 34), (8, 9), b(K, 3))
    elif s == 'kesme':
        a[U:U + 10, x0:x1] = T; _sira(a, rg, U + 10, x0, x1, (14, 28), (9, 12), b(T, 3), .1); _sira(a, rg, U + 21, x0 - 9, x1, (12, 26), (8, 10), b(T, 2), .4); _sira(a, rg, U, x0, x1, (18, 38), (10, 12), b(K, 3))
    elif s == 'kaya':
        a[U:U + 7, x0:x1] = T; _sira(a, rg, U + 7, x0, x1, (11, 24), (11, 17), r(T, 2), .12, 4); _sira(a, rg, U + 16, x0 - 5, x1, (10, 22), (9, 13), r(T, 1), .45, 4); _sira(a, rg, U, x0, x1, (15, 42), (9, 15), r(K, 3, 1))
    elif s == 'saray':
        a[U:U + 18, x0:x1] = T; _sira(a, rg, U + 18, x0, x1, (26, 46), (11, 12), b(T, 2), .1); _sira(a, rg, U, x0, x1, (26, 48), (7, 7), b(K, 3)); n = x1 - x0; g = np.where(gurultu(1, n, 9, rg.randint(99))[0] > .3, N['altin'] + 4, N['altin'] + 2); a[U + 8, x0:x1] = g; a[U + 9, x0:x1] = np.maximum(g - 2, N['altin'] + 1)
        for x in range(x0 + 1, x1 - 4, 7):
            if rg.rand() > .07: a[U + 11:U + 16, x:x + 5] = T + 3; a[U + 11, x:x + 5] = T + 4; a[U + 15, x:x + 5] = T + 1; a[U + 12:U + 15, x] = T + 2
    else:   # toprak: çim altı, gömülü taş ve kemik
        n = x1 - x0; d1, d2 = 8 + gurultu(1, n, 14, rg.randint(99))[0] * 6, 15 + gurultu(1, n, 22, rg.randint(99))[0] * 9; y = np.arange(30)[:, None]; a[U:, x0:x1] = np.where(y < d1, I + 7, np.where(y < d2, I + 6, 0))
        for _ in range(n // 7): x, y = rg.randint(x0, x1 - 3), rg.randint(4, 14); a[U + y, x:min(x1, x + rg.randint(2, 6))] = I + (5 if rg.rand() < .6 else 7)
        for _ in range(n // 26 + 1): w = rg.randint(5, 14); yapis(a, kaya(w, max(4, w * 2 // 3), T, 3 if rg.rand() < .4 else 2, rg.randint(6)), U + rg.randint(5, 14), rg.randint(x0, max(x0 + 1, x1 - w)))
        for _ in range(int(rg.rand() * n / 90 + .5)): yapis(a, kemikcik(rg.randint(5)), U + rg.randint(9, 15), rg.randint(x0, max(x0 + 1, x1 - 12)))
    if s != 'toprak': a[U, x0:x1] = np.where(a[U, x0:x1] % 8 > 1, K + 5, K + 4); a[U + 1, x0:x1] = np.where((a[U + 1, x0:x1] >= K) & (a[U + 1, x0:x1] % 8 > 2), K + 4, a[U + 1, x0:x1])
    zemin_ortu(tm, a, x0, x1, rg, ic); return a
@functools.lru_cache(None)
def kemikcik(v):   # toprağa gömülü kafatası ve kemikler
    im = Image.new('L', (13, 10)); d = ImageDraw.Draw(im); k = N['kemik']
    if v < 2: d.ellipse((1, 0, 10, 7), fill=k + 2); d.rectangle((3, 6, 8, 8), fill=k + 2); d.ellipse((2, 0, 9, 4), fill=k + 3); [d.rectangle((x, 3, x + 1, 5), fill=k) for x in (3, 7)]; [d.point((x, 8), fill=k) for x in (4, 6)]
    else: y = 7 - v; d.line((1, 2 + y % 3, 11, 5 - y % 2), fill=k + 2, width=2); [d.ellipse((x - 1, z - 1, x + 1, z + 1), fill=k + 3) for x, z in ((1, 1 + y % 3), (1, 4), (11, 3), (11, 6 - y % 2))]
    return np.array(im)
def duvar_serit(tm, L, rg, ic, isik):   # yan kenar, boşluk SAĞDA: L × (22 + TAS); isik: ışığa bakan yüz
    s = STIL[tm][ic]; T, I = N['tas'], N['ic']; W = 22; a = np.zeros((L, W + TAS), np.uint8); y = 0; n = 0; f = 1 if isik else 0
    if s == 'tugla':
        a[:, 8:W] = T
        while y < L:
            w = (15 if n % 2 else 9) + rg.randint(-1, 2); q = rg.rand(); k = 1 if q < .1 else -1 if q < .24 else -3 if q < .29 else 0; yapis(a, blok(w, 6, T, 2 + f if rg.rand() < .7 else 2, rg.randint(6), f), y, W - w + k)
            if n % 2 == 0 and rg.rand() < .6: yapis(a, blok(10, 6, T, 2, rg.randint(6)), y, W - w + k - 11)
            y += 7; n += 1
    elif s == 'kesme':
        a[:, 10:W] = T
        for h in bol(rg, L, 10, 18): w = (19 if n % 2 else 13) + rg.randint(-2, 3); k = rg.choice((-2, -1, 0, 0, 0, 1)); yapis(a, blok(w, h, T, 2 + f if rg.rand() < .75 else 2, rg.randint(6), f), y, W - w + k); y += h; n += 1
    elif s == 'saray':
        a[:, 5:W] = T
        for h in bol(rg, L, 20, 44): yapis(a, blok(13, h, T, 2, rg.randint(6), 0), y, 4); y += h
        g = np.where(gurultu(L, 1, 9, rg.randint(99))[:, 0] > .34, N['altin'] + 3 + f, N['altin'] + 2); a[:, W - 4] = g; a[:, W - 5] = T; a[:, W - 3:W - 1] = T + 3 + f; a[:, W - 1] = T + 4 + f; a[:, W - 3] = T + 2 + f
        for _ in range(L // 40 + 1): y = rg.randint(L); a[y:y + rg.randint(1, 4), W - 1] = 0
    else:
        if s == 'toprak':
            e = (gurultu(L, 1, 7, rg.randint(99))[:, 0] * 3).astype(int); x = np.arange(W + TAS)[None]; a[:] = np.where((x < W + 1 - e[:, None]) & (x > 9 + 4 * e[:, None]), I + 6, 0); y0 = np.arange(L); a[y0, W - e] = I + 7 if isik else I + 5; a[y0[::3], (W - 1 - e)[::3]] = I + 7 if isik else I + 5
        else: a[:, 9:W - 2] = T
        while y < L:
            h = min(rg.randint(9, 23), max(6, L - y)); w = rg.randint(11, 19)
            if s == 'kaya' or rg.rand() < .42: w = w if s == 'kaya' else w * 2 // 3; yapis(a, kaya(w, h + (2 if s == 'kaya' else -3), T, 2 + f if rg.rand() < .7 else 2, rg.randint(6)), y, W - w + rg.choice((-2, -1, 0, 0, 1, 2)))
            y += h - (1 if s == 'kaya' else 0)
        if s == 'kaya':
            for _ in range(L // 18): y = rg.randint(L); yapis(a, kaya(rg.randint(8, 13), rg.randint(7, 12), T, 1, rg.randint(6)), y, rg.randint(0, 6))
    return a
def tavan_serit(tm, L, rg, ic):   # alt kenar, boşluk ALTTA: (18 + 4) × L; son 4 satır boşluğa taşar
    s = STIL[tm][ic]; T, I = N['tas'], N['ic']; H = 18; a = np.zeros((H + 4, L), np.uint8); x = 0
    if s == 'tugla':
        a[3:H, :] = T
        for w in bol(rg, L, 6, 8): h = 11 + rg.randint(2); q = rg.rand(); k = 1 if q < .16 else -2 if q < .22 else 0; yapis(a, blok(w - 1, h, T, 2, rg.randint(6), 0), H - h + k, x); x += w
        _sira(a, rg, 0, -5, L, (10, 15), (6, 6), lambda w, h, v: blok(w, h, T, 2, v), .3)
    elif s == 'kesme':
        a[7:H, :] = T
        for w in bol(rg, L, 15, 34): h = rg.randint(9, 14); k = rg.choice((-1, 0, 0, 0, 1, 2)); yapis(a, blok(w, h, T, 2, rg.randint(6), 0), H - h + k, x); x += w
    elif s == 'saray':
        a[3:H] = T; _sira(a, rg, 0, 0, L, (26, 46), (7, 7), lambda w, h, v: blok(w, h, T, 2, v)); a[H - 2:H] = T + 2; a[H - 1] = T + 1; a[H - 3] = T + 3; a[H - 10] = np.where(gurultu(1, L, 9, rg.randint(99))[0] > .4, N['altin'] + 3, N['altin'] + 1)
        for x in range(1, L - 4, 7):
            if rg.rand() > .07: a[H - 8:H - 4, x:x + 5] = T + 3; a[H - 8, x:x + 5] = T + 2; a[H - 5, x:x + 5] = T + 1
    else:
        if s == 'toprak': e = 7 + (gurultu(1, L, 11, rg.randint(99))[0] * 7).astype(int); y = np.arange(H + 4)[:, None]; k = (gurultu(1, L, 6, rg.randint(99))[0] * 3).astype(int); a[:] = np.where((y > H - e) & (y < H + 1 - k), I + 5, 0); a[H - k, np.arange(L)] = I + 4
        else: a[8:H - 2] = T
        for w in bol(rg, L, 11, 30):
            h = rg.randint(9, 17)
            if s == 'kaya' or rg.rand() < .4: w2, h2 = (w, h) if s == 'kaya' else (max(5, w * 2 // 3), max(5, h * 2 // 3)); p = kaya(w2 + 2, h2, T, 2, rg.randint(6))[::-1]; yapis(a, np.where(p > 0, np.clip(p.astype(int), T, T + 2), 0).astype(np.uint8), H - h2 + rg.choice((-1, 0, 1, 2, 3)), x - 1)
            x += w
    return a
# --- Arka duvar (harita dilinde i): düşük karşıtlık, düz yüzey ağırlıkta; örgü yalnız öbek öbek görünür
def kemer(h, w, cx, dip, gen, boy, bas):   # kemerli açıklık maskesi: dip = alt satır (hariç), bas = kemer yüksekliği; bas > gen/2 ise sivri
    y, x = np.mgrid[0:h, 0:w]; x = np.abs(x + .5 - cx); u = dip - boy + bas - (y + .5); a = gen / 2.
    if bas > a: R = (a * a + bas * bas) / (2 * a); k = (x + R - a) ** 2 + u * u <= R * R
    else: k = (x / a) ** 2 + (u / max(bas, 1)) ** 2 <= 1
    return np.where(u > 0, k, x <= a) & (y < dip) & (y >= dip - boy)
def kay(m, dy, dx, b=False): r = np.full_like(m, b); h, w = m.shape; r[max(0, dy):h + min(0, dy), max(0, dx):w + min(0, dx)] = m[max(0, -dy):h - max(0, dy), max(0, -dx):w - max(0, dx)]; return r
def sisir(m, n=1):   # maskeyi n piksel büyütür
    for _ in range(n): m = m | kay(m, 0, 1) | kay(m, 0, -1) | kay(m, 1, 0) | kay(m, -1, 0)
    return m
@functools.lru_cache(None)
def duvar_doku(tm):
    s = STIL[tm][1]; dx, dy, yuz, ras = ic_doku('kesme' if s == 'saray' else s); D = N['duvar']; yy, xx = np.mgrid[0:SD, 0:SD]; g = gurultu(SD, SD, 64, 3)[(yy - dy) % SD, (xx - dx) % SD] + ras * .16; a = np.where(yuz == 0, 1, np.where((ras > .8) | (yuz == 3) & (ras > .4), 3, 2)); a = np.where(g > .56, a, np.where((g > .5) & (yuz == 0), 1, 2))
    if tm == 'saray':   # kabartma kumaş duvar: aralıklı damask
        u, v = (xx % 48) - 24, (yy % 64) - 32; e = lambda u, v: np.abs(u) / 9. + np.abs(v) / 15.; f = np.minimum(e(u, v), e((xx + 24) % 48 - 24, (yy + 32) % 64 - 32)); a = np.where((f < 1) & (f > .72) | (f < .34), 3, 2)
    return (a + D).astype(np.uint8)
def _cerceve(a, m, k, m_, t, isik=True):   # maskenin çevresine k piksel çerçeve: ışık yanı açık, dış kenarı koyu
    r = sisir(m, k) & ~m; a[r] = m_ + t; dis = r & ~kay(r | m, 0, 1); a[dis] = m_ + max(0, t - 1); a[r & kay(m, -1, 0)] = m_ + t + 1 if isik else m_ + t; sag = r & kay(m, 0, 1); a[sag] = m_ + t + 1; return r
def orgu(a, r, cx, dip, bas, boy, m_, t, adim=7):   # kemer taşlarının derzleri: merkezden ışınsal
    y, x = np.where(r); c = dip - boy + bas; ust = y < c; f = np.floor(np.degrees(np.arctan2(c - y, x + .5 - cx)) / adim * .9); g = np.floor((np.degrees(np.arctan2(c - y, x + 1.5 - cx))) / adim * .9); k = ust & (f != g); a[y[k], x[k]] = m_ + max(0, t - 1); k = ~ust & ((y - c) % 9 == 0); a[y[k], x[k]] = m_ + max(0, t - 1)
def arka_duvar(tm, w, h, n, rg):   # -> (h × w dizin, [(x, y, r, tür) ışık]); 0 = dışarı açılan pencere
    D, T, G, O = N['duvar'], N['tas'], N['gece'], N['odun']; ox, oy = rg.randint(SD), rg.randint(SD); k = duvar_doku(tm); a = np.tile(k, (h // SD + 2, w // SD + 2))[oy:oy + h, ox:ox + w].copy(); L = []
    sv = dict(mezarlik=1.35, mahzen=.9, ocak=1.1, avlu=1.4, manastir=1.6, ucurum=1., saray=1.02)[tm]   # kemer sivriliği
    for _ in range(w * h // 9000):   # tek tük çatlak
        x, y, b = rg.randint(4, w), rg.randint(0, max(1, h - 30)), rg.randint(10, 34)
        for i in range(b):
            if 0 <= x < w and y + i < h: a[y + i, x] = D + 1; x + 1 < w and i % 5 < 2 and a.__setitem__((y + i, x + 1), D + 3)
            x += rg.choice((-1, 0, 0, 1))
    if n == 2:
        s = max(1, round((w - 20) / (112 if h > 90 else 84))); bay = w / s; py = 24 if bay > 80 else 16; gen = bay - py; boy = min(h - 12, int(gen * 1.25) + 34); bas = min(boy - 22, gen / 2 * sv)
        if bas > 8:
            for i in range(s):
                cx = bay * (i + .5); m = kemer(h, w, cx, h, gen - 6, boy, bas); r = _cerceve(a, m, 7, D, 4); orgu(a, r, cx, h, bas, boy, D, 4); kemer_ici(tm, a, m, cx, h, gen - 6, boy, bas, rg, L)
            for i in range(s + 1): ayak(tm, a, round(bay * i), h, py, int(boy - bas), h if i % 1 == 0 else 0, rg)
    elif n == 1 and h > 50:      # alçak geçitte niş yok
        s = max(1, round((w - 30) / 118)); bay = w / s
        for i in range(s):
            cx = int(bay * (i + .5)); nis(tm, a, cx, h, min(h - 10, 150), rg, L, (i + rg.randint(2)) % 3)
    if tm == 'saray' and n != 2 and h > 70: lambri(a, h, w)
    return a, L
def lambri(a, h, w):   # saray: alt ahşap kaplama ve yaldız çıta
    O, A = N['odun'], N['altin']; y = 30; a[h - y:h - 8] = O + 1; a[h - y] = A + 3; a[h - y + 1] = A + 1; a[h - y + 2] = O + 2; a[h - 8] = O + 3; a[h - 7:] = O + 2; a[h - 1] = O + 1
    for x in range(5, w - 20, 26): k = a[h - y + 5:h - 11, x:x + 20]; k[:] = O + 2; k[0] = O + 1; k[:, 0] = O + 1; k[-1] = O + 3; k[:, -1] = O + 3; k[2:-2, 2:-2] = O + 1
def ayak(tm, a, x, h, gen, boy, ust, rg):   # gömme ayak: kemerlerin arasındaki sütun, başlık ve taban
    D, A = N['duvar'], N['altin']; H, W = a.shape; g = gen - 8; x0, x1 = max(0, x - g // 2), min(W, x + g // 2); y1 = h - boy
    if x1 - x0 < 3: return
    a[y1:h, x0:x1] = D + 3; a[y1:h, max(x0, x1 - 3):x1] = D + 4; a[y1:h, x1 - 1] = D + 5; a[y1:h, x0:x0 + 2] = D + 2; a[y1:h, x0] = D + 1
    for y in range(y1 + rg.randint(8, 14), h - 10, 17): a[y, x0 + 1:x1 - 1] = D + 2
    for k, (e, b, t) in enumerate(((5, 2, 5), (4, 3, 4), (2, 2, 3))): y = y1 - 3 + sum((2, 3, 2)[:k]); a[y:y + b, max(0, x0 - e):min(W, x1 + e)] = D + t   # başlık
    a[y1 + 4, max(0, x0 - 1):min(W, x1 + 1)] = D + 1
    if tm == 'saray': a[y1 - 1, max(0, x0 - 4):min(W, x1 + 4)] = A + 3; a[y1 + 9, x0:x1] = A + 2; a[h - 12, x0:x1] = A + 2
    for e, b, t in ((2, 9, 3), (4, 5, 4)): a[h - b:h, max(0, x0 - e):min(W, x1 + e)] = D + t; a[h - b, max(0, x0 - e):min(W, x1 + e)] = D + 5
    a[h - 1, max(0, x0 - 4):min(W, x1 + 4)] = D + 1
def kemer_ici(tm, a, m, cx, dip, gen, boy, bas, rg, L):   # kemerin içindeki derinlik
    D, G = N['duvar'], N['gece']; h, w = a.shape; a[m] = np.where(a[m] > D + 2, D + 1, np.where(a[m] == D + 1, D, D + 1)); ust = m & ~kay(m, 6, 0); a[ust] = D; a[m & ~kay(m, 3, 0)] = G + 3; a[m & ~kay(m, 0, 4)] = D; a[m & ~kay(m, 0, 2)] = G + 3
def nis(tm, a, cx, dip, h, rg, L, tur):   # duvardaki tek niş ya da pencere
    D, G = N['duvar'], N['gece']; H, W = a.shape; g, b = (30, 58) if h > 100 else (22, 34) if h > 60 else (16, 22); y = dip - (h - b) * (.62 if h > 100 else .55); m = kemer(H, W, cx, int(y), g, b, g * .62); r = _cerceve(a, m, 4, D, 4); a[m] = G + 4; a[m & ~kay(m, 3, 0)] = G + 2; a[m & ~kay(m, 0, 3)] = G + 2
    y = int(y); a[y:y + 3, max(0, cx - g // 2 - 6):cx + g // 2 + 6] = D + 5; a[y + 3, max(0, cx - g // 2 - 5):cx + g // 2 + 5] = D + 1
def supurgelik(tm, L, ic_h=8):   # iç mekânda duvarın yere değdiği bant
    D = N['duvar']; a = np.full((8, L), D + 3, np.uint8); a[0] = D + 5; a[1] = D + 4; a[6:] = D + 2
    for x in range(11, L, 29): a[1:, x] = D + 1
    return a
def kornis(tm, L): D = N['duvar']; a = np.full((8, L), D + 3, np.uint8); a[0] = D + 2; a[4] = D + 4; a[5:] = D + 1; a[7] = 0; return a
def duvar_ucu(tm, L, rg, isik):   # arka duvarın açık havaya bakan dikey ucu: köşe taşları
    D, T = N['duvar'], N['tas']; p = duvar_serit(tm, L, rg, 1, isik); k = (p >= T) & (p < T + 8); return np.where(k, D + np.minimum(p - T + 1, 5), np.where(p > 0, D + 2, 0)).astype(np.uint8)
def duvar_tepe(tm, L, rg):   # arka duvarın açık üst kenarı: yıkık taş basamakları. Döner: sütun başına kesilen yükseklik
    k = np.zeros(L, int); x = 0; v = rg.randint(0, 10)
    for w in bol(rg, L, 7, 19): v = int(np.clip(v + rg.randint(-7, 8), 0, 20)); k[x:x + w] = v; x += w
    return k
# --- Işık paleti: 3 ışık türü × 5 basamak
ORTAM = dict(mezarlik=(1., 1., 1.04), mahzen=(1.03, .98, 1.), ocak=(1.05, .98, .95), avlu=(.97, 1., 1.05), manastir=(.95, 1.03, 1.), ucurum=(1.04, 1., .98), saray=(1.03, .98, 1.02))
SOGUK = dict(mezarlik=0x70c8e8, mahzen=0x9a7ae0, ocak=0xff7a30, avlu=0x9ad0ff, manastir=0x78f0d0, ucurum=0xffa860, saray=0xa8b0ff); SICAK = 0xffa050   # isik satırı, vitray: temanın kendi ışığı; meşale, mum: sıcak
KAZANC = (.5, .72, 1., 1.3, 1.62)
SUS_SIS, SUS_KIS = .17, .92   # süsler arka duvarın tonuna bu kadar yaklaşır ve kısılır: karakter önde okunsun
SUS_HAVA = {'ocak': (.40, 0x5a2c1e), 'ucurum': (.40, 0x5c4060), 'mezarlik': (.24, 0x3c3664), 'avlu': (.24, 0x405a84)}   # açık havada süs, havanın rengine doğru solar (pay, renk)
@functools.lru_cache(None)
def isik_paleti(tm):   # (tür, basamak, süs mü, dizin) -> rgba; düz indeks: ((tür * 5 + basamak) * 2 + süs) * M + dizin
    c = renkler(tm); M = len(c); r = np.zeros((3, 5, 2, M, 4), np.uint8); m = np.arange(M) // 8; t = np.arange(M) % 8
    for q, renk in enumerate((None, SICAK, SOGUK[tm])):
        for b, k in enumerate(KAZANC):
            g = c * k * (np.array(ORTAM[tm]) if b < 3 else 1)
            if renk is not None: v = np.array(hx(renk), float); s = (0, .1, .22, .42, .6)[b]; e = (0, 0, 3, 11, 22)[b]; o = v / v.max(); g = g * (1 - s) + c * k * (o * 1.12 + .1) * s + o * e
            yk = np.isin(m, [N[a] // 8 for a in ('isik', 'sivi')]) if tm in ('ocak', 'manastir') else m == N['isik'] // 8; g = np.where(yk[:, None], c, g)                                     # kendi ışığı olan: hep aynı
            g = np.where(((m == N['uc'] // 8) & (t > 3))[:, None], np.maximum(g, c * .95), g); g = np.where(((m == N['kenar'] // 8) & (t > 4) | (m == N['cam'] // 8))[:, None], np.maximum(g, c * .84), g); g = np.where((np.arange(M) == 1)[:, None], c, g)
            r[q, b, 0, :, :3] = np.clip(g, 0, 255).round(); pay, hava = SUS_HAVA.get(tm, (SUS_SIS, None)); hava = g[N['duvar'] + 3] if hava is None else np.array(hx(hava), float) * min(1.1, .4 + .6 * k); g = np.where(yk[:, None], g, (g * (1 - pay) + hava * pay) * SUS_KIS * (1, 1, 1, .95, .84)[b]); g = np.where((m == N['cam'] // 8)[:, None], c * min(max(k, .84), 1.1), g); r[q, b, 1, :, :3] = np.clip(g, 0, 255).round(); r[q, b, :, 1:, 3] = 255
    return r.reshape(-1, 4), M
# --- Örtü ve ön ayrıntı: çim, kar, yosun, kül, kuru ot, halı; tavandan sarkanlar; köşe molozu
def zemin_ortu(tm, a, x0, x1, rg, ic):
    U, O, n = UST, N['ortu'], x1 - x0; g = lambda ol: gurultu(1, n, ol, rg.randint(999))[0]; X = np.arange(x0, x1)
    def ot(x, b, t=3, egim=0):   # tek sap; b en çok 5
        for i in range(b): u = x + int(round(egim * i / 3.)); x0 <= u < x1 and a.__setitem__((U - 1 - i, u), O + (t if i < b - 1 else min(5, t + 1)))
    if tm == 'mezarlik' and not ic:
        a[U, x0:x1] = O + 5; a[U + 1, x0:x1] = O + 4; a[U + 2, x0:x1] = O + 3; k = (g(3) * 5).astype(int)
        for i in range(4): m = k > i; a[U + 3 + i, x0:x1][m] = O + (3 if i == 0 else 2)
        for x in X:
            if rg.rand() < .15: ot(x, rg.randint(1, 4))
        for c in rg.randint(x0, x1, n // 34 + 1):
            for x in range(c - 5, c + 6):
                if rg.rand() < .6: ot(x, max(1, 5 - abs(x - c) + rg.randint(-1, 1)) if abs(x - c) < 5 else 1, 3 + rg.randint(2), (x - c) * .35)
    elif tm == 'avlu':
        q = np.ones(n, bool) if not ic else g(20) > .66; th = 3 + (g(7) * 5).astype(int); up = np.clip((g(18) * 7 - 3.4), 0, 3).astype(int); th[rg.rand(n) < .06] += 2
        for i, x in enumerate(X):
            if q[i]: a[U - up[i]:U + th[i], x] = O + 4; a[U - up[i], x] = O + 6; a[U - up[i] + 1, x] = O + 5; a[U + th[i] - 1, x] = O + 2; a[U + th[i] - 2, x] = O + 3; a[U + th[i], x] = N['tas'] + 1; a[U, x] = max(a[U, x], O + 5)
    elif tm == 'manastir':
        q = g(16) > (.36 if not ic else .5); th = 1 + (g(5) * 3.4).astype(int); sar = np.where(rg.rand(n) < .16, rg.randint(3, 11, n), 0)
        for i, x in enumerate(X):
            if q[i]: a[U:U + th[i], x] = O + 4; a[U, x] = O + 5; a[U + th[i], x] = O + 2; b = th[i] + sar[i]; a[U + th[i]:U + b, x] = np.where(np.arange(b - th[i]) % 3 < 2, O + 3, O + 2); rg.rand() < .2 and ot(x, rg.randint(1, 3))
    elif tm == 'ocak':
        q = g(15) > .6; up = np.clip(g(11) * 4 - 1.6, 0, 2).astype(int)
        for i, x in enumerate(X):
            if q[i]: a[U - up[i]:U + 1, x] = O + 4; a[U - up[i], x] = O + 5; a[U + 1, x] = O + 3 if rg.rand() < .7 else O + 2
        for _ in range(int(n / 120. + rg.rand())): catlak_kor(a, rg.randint(x0, x1), U + 2, rg.randint(6, 13), rg)
    elif tm == 'ucurum':
        q = g(22)
        for i, x in enumerate(X):
            if q[i] > (.56 if not ic else .74): a[U, x] = O + 5; a[U + 1, x] = O + (4 if rg.rand() < .6 else 3); rg.rand() < .5 and a.__setitem__((U + 2, x), O + 2); rg.rand() < .62 and ot(x, rg.randint(2, 6), 3 + (rg.rand() < .4), rg.choice((1, 2, 2, 3)))
    elif tm == 'mahzen':
        for c in rg.randint(x0, x1, n // 60 + (rg.rand() < .5)):
            for _ in range(rg.randint(3, 8)): x = int(np.clip(c + rg.randint(-9, 10), x0, x1 - 6)); a[U - 1 - (rg.rand() < .25), x:x + rg.randint(3, 6)] = O + rg.randint(3, 6)
    elif tm == 'saray' and ic and n > 180 and rg.rand() < .8:   # halı
        Z, A = N['bez'], N['altin']; p, q = x0 + rg.randint(20, 40), x1 - rg.randint(20, 40); a[U, p:q] = Z + 5; a[U + 1, p:q] = Z + 4; a[U + 2, p:q] = Z + 3; a[U + 3, p:q] = A + 2; a[U + 3, p:q:3] = A + 4; a[U + 4, p:q:3] = A + 2; a[U:U + 4, [p, p + 1, q - 2, q - 1]] = A + 4; a[U, [p, p + 1, q - 2, q - 1]] = A + 5
def catlak_kor(a, x, y, L, rg):   # kor sızan çatlak
    I = N['isik']
    for i in range(L):
        if 0 <= x < a.shape[1] and y < a.shape[0]: a[y, x] = I + (4 if i < L * .5 else 2 if i < L * .8 else 1); x + 1 < a.shape[1] and i % 3 == 1 and a.__setitem__((y, x + 1), I + 2)
        x += rg.choice((-1, 0, 1, 1)); y += rg.rand() < .7
def sarkan(tm, L, rg, ic):   # tavandan sarkan küçük ayrıntılar: 26 × L, 0. satır tavan sınırı. Düşen sarkıt tuzağıyla karışmasın: kısa ve sönük
    a = np.zeros((26, L), np.uint8); g = gurultu(1, L, 24, rg.randint(999))[0]
    def ip(x, b, m, t, sal=.35):
        u = float(x)
        for i in range(b): u += rg.choice((-1, 0, 0, 1)) * sal; q = int(round(u)); 0 <= q < L and a.__setitem__((i, q), N[m] + max(1, t - (i > b * .7)))
    if tm in ('mezarlik', 'ucurum') and not ic:
        for x in np.where((rg.rand(L) < .16) & (g > .42))[0]: ip(x, rg.randint(4, 20), 'bitki', rg.randint(2, 5), .5)
        if tm == 'mezarlik':
            for x in np.where(rg.rand(L) < .3)[0]: a[:rg.randint(1, 4), x] = N['ortu'] + 2
    elif tm == 'manastir':
        for x in np.where((rg.rand(L) < .34) & (g > .46))[0]: b = rg.randint(3, 19); a[:b, x] = N['ortu'] + 2 + (rg.rand() < .4); a[b - 1, x] = N['ortu'] + 4
    elif tm == 'avlu':
        x = 2
        while x < L - 4:
            if g[x] > .46: w = rg.randint(2, 4); b = rg.randint(3, 10); [a.__setitem__((slice(0, b if i == w // 2 else b * 2 // 3), x + i), N['buz'] + (3 if i else 2)) for i in range(w)]; a[b - 1, x + w // 2] = N['buz'] + 5
            x += rg.randint(3, 8)
    elif tm in ('mahzen', 'ocak'):
        x = rg.randint(8, 40)
        while x < L - 6:
            q = rg.rand()
            if q < .45: b = rg.randint(3, 8); [a.__setitem__((slice(0, b - 2 * abs(i)), x + i), N['tas'] + 2 - (i < 0)) for i in (-1, 0, 1) if b - 2 * abs(i) > 0]
            elif q < .7: b = rg.randint(7, 18); a[:b:2, x] = N['demir'] + 4; a[1:b:2, x] = N['demir'] + 2; a[b:b + 1, x - 1:x + 2] = N['demir'] + 4; a[b + 1:b + 4, [x - 2, x + 2]] = N['demir'] + 3; a[b + 4:b + 5, x - 1:x + 2] = N['demir'] + 3   # halka
            else: ip(x, rg.randint(4, 12), 'bitki', 3)
            x += rg.randint(18, 64)
    elif tm == 'saray':
        x = rg.randint(20, 60)
        while x < L - 6: b = rg.randint(3, 6); a[:b, x] = N['altin'] + 2; a[b:b + 3, x - 1:x + 2] = N['altin'] + 3; a[b + 3, x] = N['altin'] + 4; x += rg.randint(40, 90)
    else:
        for x in np.where((rg.rand(L) < .05) & (g > .5))[0]: ip(x, rg.randint(3, 11), 'bitki', 3, .5)
    return a
def moloz(tm, rg, v=None):   # köşede birikmiş taş, kar, yosun, kemik: sol köşe için; aynalanır
    a = np.zeros((14, 26), np.uint8); T = N['tas']; w = rg.randint(12, 24)
    if tm == 'avlu':
        for x in range(26): b = int(max(0, 10 * max(0, 1 - x / w) ** 1.6 + rg.rand() * .8)); b and (a.__setitem__((slice(14 - b, 14), x), N['ortu'] + 4), a.__setitem__((14 - b, x), N['ortu'] + 6), b > 3 and a.__setitem__((slice(13, 14), x), N['ortu'] + 3))
        return a
    x = 0
    while x < w: b = rg.randint(4, 11); c = max(3, int(b * rg.uniform(.55, .9) * (1.25 - x / w))); yapis(a, kaya(b, c, T, 3 if rg.rand() < .5 else 2, rg.randint(6)), 14 - c, x); x += b - rg.randint(0, 3)
    if tm in ('mezarlik', 'ocak') and rg.rand() < .6: yapis(a, kemikcik(rg.randint(5)), 6, rg.randint(4, 12))
    if tm in ('manastir', 'ucurum'): k = (a > 0) & ~kay(a > 0, 1, 0) & (rg.rand(14, 26) < (.8 if tm == 'manastir' else .4)); a[k] = N['ortu'] + 4
    return a
# --- Tek yönlü platform, buz, tehlike
def platform(tm, L, rg, duvarda, arkali):   # 16 × L, 0. satır basılan çizgi, gövde 6 piksel; duvarda = (sol, sağ) dolu karoya dayanıyor; arkali: arkasında duvar var (dirsekli)
    a = np.zeros((16, L), np.uint8); K, O, M, T = N['kenar'], N['odun'], N['demir'], N['tas']; tasli = tm in ('avlu', 'manastir', 'saray')
    for x in ([6, L - 9] if L < 64 else list(range(7, L - 8, max(30, L // max(1, round(L / 52)))))) if arkali or tasli else []:   # dirsek
        for i in range(8): a[6 + i, x + (0 if x < L / 2 else i - 7):x + (8 - i if x < L / 2 else 1)] = (M if not tasli else T) + 2; a[6 + i, x + (7 - i if x < L / 2 else i - 7)] = (M if not tasli else T) + 3; a[6 + i, x] = (M if not tasli else T) + 4 if x < L / 2 else (M if not tasli else T) + 3
    if tasli:
        x = 0
        for w in bol(rg, L, 18, 40): p = blok(w, 6, K, 3, rg.randint(6)); yapis(a, p, 0, x); x += w
        a[5] = np.where(a[5] > 0, K + 1, a[5]); a[0] = K + 5
        if tm == 'saray': a[3] = N['altin'] + 3; a[3, ::9] = N['altin'] + 5; a[4] = N['altin'] + 1
        if tm == 'avlu': g = gurultu(1, L, 9, rg.randint(99))[0]; a[0] = N['ortu'] + 6; a[1] = N['ortu'] + 5; a[2] = np.where(g > .35, N['ortu'] + 4, a[2]); a[3] = np.where(g > .6, N['ortu'] + 3, a[3]); [a.__setitem__((slice(6, 6 + rg.randint(2, 7)), x), N['buz'] + 3) for x in np.where(rg.rand(L) < .1)[0]]
        if tm == 'manastir': g = gurultu(1, L, 9, rg.randint(99))[0]; k = g > .45; a[0][k] = N['ortu'] + 5; a[1][k] = N['ortu'] + 4; a[2][g > .6] = N['ortu'] + 3; [a.__setitem__((slice(5, 5 + rg.randint(3, 10)), x), N['ortu'] + 2 + rg.randint(2)) for x in np.where((rg.rand(L) < .2) & k)[0]]
    elif tm == 'ocak':   # perçinli demir ızgara
        a[0] = K + 5; a[1] = M + 5; a[2:5] = M + 3; a[5] = M + 1; a[2] = M + 4
        for x in range(4, L - 3, 9): a[3:5, x:x + 5] = N['gece'] + 1; a[3, x + 1:x + 4] = N['isik'] + 1 if rg.rand() < .4 else N['gece'] + 1
        a[2:4, 1::18] = M + 5; a[1:6, [0, L - 1]] = M + 2
    else:   # tahta
        x = 0
        for w in bol(rg, L, 13, 27):
            v = rg.choice((0, 0, 0, 1)) if 0 < x < L - w else 0; a[0, x:x + w] = K + 5; a[1, x:x + w] = O + 5; a[2:5, x:x + w] = O + 3 + (rg.rand() < .3); a[5, x:x + w] = O + 1; a[1:6, x + w - 1] = O + 1; y = rg.randint(2, 5); a[y, x + 1:x + 1 + rg.randint(3, w)] = O + 2; a[2, x + 2] = a[2, x + w - 4] = M + 4
            if rg.rand() < .3: k = rg.randint(2, w - 2); a[4:6, x + k:x + k + 3] = 0
            x += w
        if tm == 'ucurum': a[5, ::2] = N['bitki'] + 3; [a.__setitem__((slice(6, 6 + rg.randint(2, 8)), x), N['bitki'] + 4) for x in np.where(rg.rand(L) < .05)[0]]
    if not duvarda[0]: a[1:, 0] = np.where(a[1:, 0] > 0, a[1:, 0] // 8 * 8 + 2, 0)
    return a
def buz(L, rg):   # kaygan buz: parlak üst, eğik ışık çizgileri, çatlak; altı taşa karışır
    B = N['buz']; a = np.zeros((16, L), np.uint8); y, x = np.mgrid[0:16, 0:L]; d = 10 + gurultu(1, L, 9, rg.randint(99))[0] * 5; a[:] = np.where(y < d - 4, B + 4, np.where(y < d, B + 3, 0)); e = (x + y * 1.4 + gurultu(16, L, 16, 3) * 5) % 37; a[(e < 4) & (y > 1) & (y < d - 3)] = B + 5; a[(e > 6) & (e < 7.6) & (y > 1) & (y < d - 3)] = B + 5; a[0] = B + 7; a[1] = B + 6; a[2, rg.rand(L) < .5] = B + 5
    for _ in range(L // 40 + 1):
        u, v = rg.randint(L), 2
        while v < 12 and 0 <= u < L: a[v, u] = B + 6; v += 1; u += rg.choice((-1, 0, 1, 1))
    k = (a > 0) & (np.vstack([a[1:], a[:1] * 0]) == 0); a[k] = B + 2; return a
def diken(tm, L, rg, sol=False, sag=False):   # 16 × L; ucu ya da yüzeyi PARLAK. sol/sag: o yan açıksa sıvı kıyıda incelir. Döner: (dizin, ışık yarıçapı)
    a = np.zeros((16, L), np.uint8); im = Image.new('L', (L, 16)); d = ImageDraw.Draw(im); U, S = N['uc'], N['sivi']; X = np.arange(L)
    def civi(x, b, w, e=0., t=(2, 3, 4, 6), uc=3):   # gövdesi iki yüzlü sivri uç
        y0 = 15; x, w = float(x), w / 2.; d.polygon([(x - w, y0), (x + e, y0 - b + 1), (x + w, y0)], fill=int(U + t[1])); d.polygon([(x, y0), (x + e, y0 - b + 1), (x + w, y0)], fill=int(U + t[2])); d.line([(x - w, y0), (x + e * .8 - .3, y0 - b * .8)], fill=int(U + t[0])); k = uc / float(b); d.line([(x + e, y0 - b + 1), (x + e * (1 - k), y0 - b + 1 + uc)], fill=int(U + t[3]))
    if tm in ('ocak', 'manastir'):
        w = (np.sin(X / 9.) + np.sin(X / 4.3 + 2) * .6 + gurultu(1, L, 12, rg.randint(99))[0] * 1.6 - .8).round().astype(int); y = np.arange(16)[:, None]; kiyi = np.zeros(L, int)
        for i in [X] * sol + [L - 1 - X] * sag: kiyi = np.maximum(kiyi, np.select([i < 1, i < 2, i < 4, i < 7], [9, 6, 3, 1], 0))
        u = 4 + np.clip(w, -1, 1) + kiyi
        if tm == 'ocak':
            a[:] = np.where(y < u, 0, np.where(y == u, S + 7, np.where(y == u + 1, S + 6, np.where(y < u + 4, S + 5, np.where(y < u + 8, S + 4, S + 3))))); g = gurultu(16, L, 8, rg.randint(99)); a[(y > u + 1) & (g > .62)] -= 1; a[(y > u + 5) & (g > .5)] -= 1
            for _ in range(L // 22 + 1): x, b = rg.randint(L), rg.randint(5, 12); k = slice(max(0, x), x + b); a[5:8, k] = np.where(a[5:8, k] > 0, N['ic'] + 5, 0); a[5, k] = np.where(a[5, k] > 0, N['ic'] + 7, 0)      # yüzen kabuk
            for _ in range(L // 26 + 1): x, r = rg.randint(4, max(5, L - 4)), rg.randint(1, 4); q = np.hypot(X - x, y - (4 - r * .3)) + kiyi[x] * 99; a[(q <= r + .3) & (y < 5)] = S + 6; a[(q <= r - .7) & (y < 5)] = S + 7   # kabarcık
            return a, 3.2
        u = np.minimum(15, 10 + np.clip(w, -1, 1) + kiyi // 2)   # manastır: zehirli su birikintisinden çıkan kancalı zıpkınlar
        for n, x in enumerate(range(4, L - 2, 7)):
            b, e, q = rg.randint(12, 17), rg.uniform(-1.8, 1.8), 1 if n % 2 else -1; c = 16 - b; civi(x, b, 4.4, e, (1, 3, 4, 7), 4); d.line([(x + e * .7, c + 3), (x + e * .7 + q * 2, c + 6)], fill=U + 5); d.point((x + e * .7 + q * 2, c + 7), fill=U + 6)
        a = np.array(im); k = y >= u; ic = k & (a > 0); a = np.where(k, np.where(y == u, S + 6, np.where(y == u + 1, S + 5, np.where(y < u + 4, S + 4, S + 3))), a); a[ic & (y > u + 1)] = S + 2; a[(y == u) & (gurultu(1, L, 6, rg.randint(99)) > .45)] = S + 7; g = gurultu(16, L, 5, rg.randint(99)); a[(y > u + 1) & (g > .76)] = S + 5; return a, 2.4
    if tm == 'mezarlik':
        for x in range(0, L, 11): yapis(a, kemikcik(rg.randint(5)), 8 + rg.randint(3), x - 2)
        x = 2
        while x < L - 1: civi(x, rg.randint(9, 17), rg.randint(4, 7), rg.uniform(-3, 3), (1, 3, 4, 6), 4); x += rg.randint(4, 8)
    elif tm == 'mahzen':
        for x in range(3, L, 6): civi(x + rg.randint(-1, 2) * .5, rg.randint(11, 17) if rg.rand() < .86 else 7, 4, rg.uniform(-1, 1), (1, 2, 3, 6), 4)
        d.rectangle((0, 13, L, 15), fill=N['demir'] + 2); d.line((0, 13, L, 13), fill=N['demir'] + 4); [d.point((x, 14), fill=N['demir'] + 5) for x in range(5, L, 12)]
    elif tm == 'avlu':
        for i in range(2):
            x = 3 if i else 0
            while x < L: civi(x, rg.randint(7, 12) if not i else rg.randint(10, 17), rg.randint(5, 9), rg.uniform(-3, 3), (1, 2, 4, 7) if i else (1, 1, 2, 4), 5); x += rg.randint(6, 11)
    elif tm == 'ucurum':
        x = 3
        while x < L: civi(x, rg.randint(10, 17), rg.randint(4, 7), rg.uniform(-3.5, 3.5), (1, 2, 3, 6), 4); x += rg.randint(5, 9)
        d.line((0, 12, L, 11), fill=N['bitki'] + 5); d.line((0, 13, L, 12), fill=N['bitki'] + 3)
    else:
        for x in range(4, L, 8):   # saray: yivden çıkan yaldızlı mızrak uçları
            b = 16 if (x // 8) % 2 else 13; y = 16 - b; d.line((x, y + 7, x, 15), fill=U + 2); d.line((x + 1, y + 7, x + 1, 15), fill=U + 3); d.polygon([(x - 2, y + 5), (x, y), (x + 1, y), (x + 3, y + 5), (x + 1, y + 9), (x, y + 9)], fill=U + 4); d.line((x - 2, y + 5, x, y + 1), fill=U + 3); d.line((x + 1, y, x + 2, y + 4), fill=U + 6); d.point((x, y), fill=U + 6)
        d.rectangle((0, 14, L, 15), fill=N['altin'] + 2); d.line((0, 14, L, 14), fill=N['altin'] + 4)
    m = np.array(im); a = np.where(m > 0, m, a); return a, 0
# --- Süsler. Kayıt: SUS[tema][ad] = (çizim, asılı mı). Çizim(tm, boy) -> Ciz; boy = karodaki boşluğun yüksekliği (piksel): sütun, zincir, perde, ip ona göre uzar
SUS = {t: {} for t in PAL}
def sus(ad, temalar, asili=False):
    def k(f): [SUS[t].__setitem__(ad, (f, asili)) for t in temalar.split()]; return f
    return k
@functools.lru_cache(None)
def sus_al(tm, ad, boy): T = SUS[tm][ad][0](tm, boy); a, kx, ky = T.dizin(getattr(T, 'taban', None)); f = getattr(T, 'son', None); a = f(a, kx, ky) if f else a; return a, kx, ky, tuple(T.isik)   # -> (dizin, kök x, kök üstten y, ışıklar)
def kutu(T, x0, y0, x1, y1, m='tas', z=0., ic=1, kal=1.5, kay=0.): plaka(T, [(x0, y0), (x1, y0), (x1, y1), (x0, y1)], m, z, kal, ic, kay)
def kaide(T, w, h, m='tas', z=-2.): kutu(T, -w / 2 - 4, 0, w / 2 + 4, 4, m, z + 2); kutu(T, -w / 2 - 1.5, 4, w / 2 + 1.5, 7, m, z + 1); kutu(T, -w / 2, 7, w / 2, h - 3, m, z); kutu(T, -w / 2 - 3, h - 3, w / 2 + 3, h, m, z + 2)
def tahta(T, a, b, w, m='odun', z=0., kay=0., damar=1):   # iki nokta arasında kalas
    u = yon(aci(a, b) + 90, w / 2.); plaka(T, [top(a, (-u[0], -u[1])), top(b, (-u[0], -u[1])), top(b, u), top(a, u)], m, z, 1.1, 1, kay)
    for i in range(damar): c = T.rg.uniform(-.55, .55); s, e = sorted(T.rg.uniform(.05, .95, 2)); cizik(T, top(lerp(a, b, s), (u[0] * c, u[1] * c)), top(lerp(a, b, e), (u[0] * c, u[1] * c)), d=-1)
def ip(T, a, b, r=1., m='bitki', z=0., sark_=0., kay=.1):   # burgulu halat
    n = max(2, int(math.dist(a, b) / 6)); q = sark(a, b, n, sark_) if sark_ else [lerp(a, b, i / n) for i in range(n + 1)]
    for c, e in zip(q, q[1:]): T.kapsul(c, e, r, r, m, z, kay=kay)
    L = int(math.dist(a, b) * 1.05 / 3)
    for i in range(L): p = lerp(q[int(i / L * n)], q[int(i / L * n) + 1], i / L * n % 1); u = yon(aci(a, b) + 45, r); cizik(T, top(p, (-u[0], -u[1])), top(p, u), d=-1, g=T.grup - n)
def kaya_(T, x, y, w, h, m='tas', t=2, v=0, z=6.):   # yarma kaya parçası: sol-orta x, alt y; t gövde tonu
    a = np.zeros((T.h, T.w), np.uint8); yapis(a, kaya(int(w), int(h), 8, 3, v), int(round(T.h - T.ky - y - int(h))), int(round(x + T.kx - int(w) / 2))); T._yaz(a > 0, np.full((T.h, T.w), float(z)), m, np.clip(a.astype(int) - 11 + t, 0, 3)); T.grup += 1
def otlar(T, x0, x1, n, b=7, m='ortu', z=30):   # dipte ot
    for _ in range(n): x = T.rg.uniform(x0, x1); h = T.rg.uniform(.4, 1) * b; e = T.rg.uniform(-2.5, 2.5); cizgi(T, (x, 0), (x + e * .3, h * .6), (x + e, h), m=m, t=T.rg.choice((1, 2, 2, 3)), z=z)
def kaplama(m, kal=2, ust=1, yog=1., t=(5, 4, 3), sark_=0., esik=5):   # yukarı bakan yüzeylere kar, yosun: dizin üstünde çalışır (T.son)
    def f(a, kx, ky):
        h, w = a.shape; d = (a > 0) & (a // 8 != N['isik'] // 8); E = d & ~kay(d, 1, 0); P = np.pad(E, 4).astype(int); s = sum(P[4 + j:4 + j + h, 4 + i:4 + i + w] for i in range(-3, 4) for j in (-1, 0, 1)); rg = RS(h * 7 + w); g = gurultu(1, w, 6, h + w)[0]; r = a.copy(); O = N[m]
        for y, x in zip(*np.where(E & (s >= esik))):
            if g[x] > yog: continue
            k = 1 + int(kal * min(1, (s[y, x] - esik + 1) / 3.) * (.5 + g[x] * .8)); u = ust if s[y, x] >= 7 else 0
            for i in range(-u, k): y + i >= 0 and r.__setitem__((y + i, x), O + (t[0] if i == -u else t[2] if i == k - 1 and k > 1 else t[1]))
            if rg.rand() < sark_: b = rg.randint(3, 9); q = slice(y + k, min(h, y + k + b)); r[q, x] = np.where(r[q, x] > 0, O + t[2] - (rg.rand() < .5), r[q, x])
        return r
    return f
def ortule(T, tm, **k):   # temanın örtüsü: avluda kar, manastırda yosun
    if tm == 'avlu': T.son = kaplama('ortu', **{**dict(kal=3, ust=1, t=(6, 5, 3)), **k})
    elif tm == 'manastir': T.son = kaplama('ortu', **{**dict(kal=2, ust=0, yog=.62, t=(5, 4, 3), sark_=.35), **k})
    return T
# ----- mezarlık
@sus('mezar1', 'mezarlik')
def _(tm, boy):   # yuvarlak başlı, hafif yatık taş
    T = Ciz(44, 46, seed=1); R = yerel((0, 0), 4); P = [R(-10, -3), R(10, -3), R(10, 22), R(8.4, 27), R(4.8, 30.4), R(0, 31.6), R(-4.8, 30.4), R(-8.4, 27), R(-10, 22)]; plaka(T, P, 'tas', 0, 2.2, 1); I = [R(x * .74, y * .84 + 3) for x, y in ((-10, 2), (10, 2), (10, 22), (8.4, 27), (4.8, 30.4), (0, 31.6), (-4.8, 30.4), (-8.4, 27), (-10, 22))]; cizik(T, *I, I[0], d=-1)
    for a, b in (((0, 14), (0, 25)), ((-4, 21), (4, 21))): cizik(T, R(*a), R(*b), d=-1); cizik(T, top(R(*a), (1, 0)), top(R(*b), (1, 0)), d=1)
    for y in (10, 7): cizik(T, R(-5, y), R(4, y), d=-1)
    T.catlak(6, 30, -110, 15); T.kenarkir(3, 2.2, 6); kaya_(T, -13, 0, 9, 6, t=1, v=2); otlar(T, -14, 13, 9); T.taban = 0; return T
@sus('mezar2', 'mezarlik')
def _(tm, boy):   # basamaklı kaidede halkalı taş haç; sağ kolu kırık
    T = Ciz(44, 58, seed=2); kutu(T, -12, -2, 12, 5, z=2); kutu(T, -8.5, 5, 8.5, 10, z=1); plaka(T, [(-4, 9), (4, 9), (3, 47), (-3, 47)], 'tas', 0, 1.6, 1); kutu(T, -12, 31, 12, 36.5, z=.5); g = T.grup; halka(T, (0, 33.6), 10, 10, 3, 'tas', -1)
    cizik(T, (0, 14), (0, 28), d=-1); cizik(T, (-9, 33.6), (8, 33.6), d=-1, g=g - 1); T.catlak(-2, 24, -70, 9); T.sil([(9, 40), (14, 40), (14, 28), (10.4, 32)]); T.kenarkir(3, 1.6, 8); otlar(T, -15, 15, 8, 6); T.taban = 0; return T
@sus('mezar3', 'mezarlik')
def _(tm, boy):   # kırılmış, eğik levha; tepesi yanına düşmüş
    T = Ciz(58, 40, seed=3); R = yerel((-5, -2), 13); plaka(T, [R(-9, 0), R(9, 0), R(9, 17), R(4, 21), R(1, 18.5), R(-4, 24), R(-9, 22)], 'tas', 0, 2, 1); [cizik(T, R(-6, y), R(5, y), d=-1) for y in (8, 11, 14)]
    Q = yerel((15, 1), -62); plaka(T, [Q(-6, -1), Q(-6, 5), Q(-3, 9.5), Q(1, 11), Q(5, 9), Q(7, 5), Q(3, 1.5), Q(0, 3), Q(-3, 0)], 'tas', 6, 1.8, 1, -.1); cizik(T, Q(-3, 5), Q(3, 5.5), d=-1); T.kenarkir(3, 1.8, 6); otlar(T, -18, 24, 13, 6); T.taban = 0; return T
@sus('hacbuyuk', 'mezarlik')
def _(tm, boy):   # 74 piksel: üç basamak, kollarında yırtık bez
    T = Ciz(64, 86, seed=4); kutu(T, -19, -2, 19, 5, z=3); kutu(T, -14, 5, 14, 10, z=2); kutu(T, -9.5, 10, 9.5, 16, z=1); plaka(T, [(-4.4, 15), (4.4, 15), (3.4, 74), (-3.4, 74)], 'tas', 0, 1.8, 1); kutu(T, -16, 51, 16, 58, z=.5)
    for x, y in ((-17, 54.5), (17, 54.5), (0, 75.5)): T.elips((x, y), 3.4 if x else 4.2, 4.2 if x else 3.4, 'tas', 1)
    for y in range(20, 48, 9): cizik(T, (-3, y), (3, y), d=-1)
    T.elips((0, 54.5), 3.2, 3.2, 'tas', 4, kay=.2); T.catlak(-14, 57, -40, 13); T.catlak(3, 40, -120, 14); T.kenarkir(5, 2, 16)
    T.serit([(-15, 58), (-9, 53), (-1, 51.6), (7, 53.5), (12, 58)], [2.4, 3.4, 4, 3.4, 2.2], 'bez', 6, (1, 2, 0)); T.serit([(11.5, 57), (13, 47), (11.6, 38), (13.6, 30)], [4, 5.4, 5, 2.4], 'bez', 6.4, (0, 1, 2)); T.serit([(-14, 57), (-15, 49), (-13.6, 42)], [3.4, 4, 1.4], 'bez', 6.2, (0, 1, 1)); otlar(T, -23, 23, 12, 6); T.taban = 0; return T
def dal(T, p, a, L, g, m, z, n, rg, yay=.0, don=.52):   # dallanan kuru ağaç
    q = top(p, yon(a, L)); o = top(lerp(p, q, .5), yon(a + 90, L * yay * rg.uniform(-1, 1))); r = g * .72; T.kapsul(p, o, g, (g + r) / 2, m, z); T.kapsul(o, q, (g + r) / 2, r, m, z + .1)
    if n <= 0: return
    for s in ((-1, 1) if rg.rand() < .82 or n > 2 else (rg.choice((-1, 1)),)): dal(T, q, a + s * rg.uniform(16, 44) + (90 - a) * .06, L * rg.uniform(.6, .84), r * rg.uniform(.66, .86), m, z + rg.uniform(-1, 1), n - 1, rg, yay)
def govde(T, P, m, z=0.):   # kalın gövde: [(x, y, r) …]; kabuk çizgileri
    g = T.grup
    for (x, y, r), (u, v, s) in zip(P, P[1:]): T.kapsul((x, y), (u, v), r, s, m, z)
    for _ in range(len(P) * 3):
        i = T.rg.randint(len(P) - 1); (x, y, r), (u, v, s) = P[i], P[i + 1]; c = T.rg.uniform(-.6, .6); a, b = sorted(T.rg.uniform(0, 1, 2)); cizik(T, (x + (u - x) * a + r * c, y + (v - y) * a), (x + (u - x) * b + s * c * .8, y + (v - y) * b), d=-1, g=g)
@sus('agac', 'mezarlik avlu')
def _(tm, boy):   # 110 piksel, burulmuş gövde, kovuk
    T = Ciz(130, 126, kx=62, seed=7 if tm == 'mezarlik' else 12); rg = T.rg; m = 'bitki'
    for a, L in ((200, 17), (222, 11), (-18, 19), (-44, 12)): b = (0 + math.cos(math.radians(a)) * 6, 5); q = top(b, yon(a, L)); T.kapsul(b, (q[0], max(-1, q[1] * .2)), 4.4, 1.2, m, 2)
    P = [(0, 2, 8.4), (2, 14, 6.6), (-1, 27, 5.8), (3, 40, 5.4), (1, 50, 5)]; govde(T, P, m)
    for (x, y), a, L, g, n in (((0, 48), 122, 19, 3.6, 4), ((2, 50), 62, 21, 3.9, 4), ((1, 51), 92, 17, 3, 3), ((2, 33), 24, 14, 2.6, 3), ((-1, 30), 160, 11, 2.2, 2)): dal(T, (x, y), a, L, g, m, -1, n, rg, .16)
    T.parla([(-1.5, 21), (1.6, 20), (2.6, 25), (1, 30), (-1.6, 28)], 'gece', 1, 30); [T.nokta(x, y, 'gece', 3, 31) for x, y in ((-1, 26), (1, 23))]; ortule(T, tm, kal=2, esik=4); T.taban = 0
    if tm == 'mezarlik': otlar(T, -20, 22, 14, 6)
    return T
@sus('agac2', 'mezarlik')
def _(tm, boy):   # rüzgârla yatmış, ikiye yarılmış gövde; dalında boş ip
    T = Ciz(130, 112, kx=50, seed=21); rg = T.rg; m = 'bitki'
    for a, L in ((190, 15), (-12, 15), (215, 9)): b = (math.cos(math.radians(a)) * 5, 4); q = top(b, yon(a, L)); T.kapsul(b, (q[0], max(-1, q[1] * .2)), 4, 1, m, 2)
    govde(T, [(0, 1, 7.4), (-3, 12, 6), (-1, 24, 5.4), (7, 35, 5), (17, 44, 4.6)], m); govde(T, [(-2, 20, 4.6), (-8, 32, 3.4), (-12, 41, 2.2)], m, -1); T.sil([(-17, 40), (-12, 39), (-9, 47), (-16, 50)]); cizik(T, (-10.5, 40), (-8, 34), d=2)
    for (x, y), a, L, g, n in (((16, 43), 78, 17, 3.2, 4), ((17, 44), 34, 20, 3.5, 4), ((8, 36), 112, 13, 2.2, 3), ((17, 45), 8, 15, 2.2, 2)): dal(T, (x, y), a, L, g, m, -1, n, rg, .14)
    T.kapsul((33, 45), (33, 28), .6, .6, 'odun', 9); halka(T, (33, 23.5), 3, 4.4, 1.1, 'odun', 9); otlar(T, -18, 20, 12, 6); T.taban = 0; return T
@sus('cit', 'mezarlik avlu')
def _(tm, boy):   # 3 karoluk demir çit; yan yana konunca birleşir
    T = Ciz(58, 46, seed=5)
    for y in (8, 25): T.kut(-24, y, 48, 2, 'demir', 1, 2); cizik(T, (-24, y + 1.4), (24, y + 1.4), d=1)
    for i, x in enumerate(range(-21, 24, 6)):
        if tm == 'mezarlik' and i == 5: T.kapsul((x, 1), (x + 1.5, 13), .9, .8, 'demir', 3); continue
        e = 1.6 if i == 2 else 0; T.kapsul((x, 0), (x + e, 29), .95, .95, 'demir', 3); T.cokgen([(x + e - 2.4, 29), (x + e, 27.6), (x + e + 2.4, 29), (x + e, 35.6)], 'demir', 2, 4)
    for x in (-23.5, 23.5): kutu(T, x - 2.5, 0, x + 2.5, 32, 'tas', 5); kutu(T, x - 3.6, 32, x + 3.6, 34.6, 'tas', 6); T.elips((x, 37), 2.8, 2.8, 'tas', 5)
    tm == 'mezarlik' and otlar(T, -25, 25, 14, 7); T.taban = 0; return ortule(T, tm, esik=4, kal=2)
def ayakta(T, y, m='tas', z=0., gen=(11, 12, 15, 18), h=30, tonlar=(0, 1, 2, 1, 2, 1, 0)):   # cüppeli heykel gövdesi: etek ve omuz; y = kaide üstü
    T.serit([(0, y + h), (0, y + h * .62), (0, y + h * .3), (0, y - .5)], list(gen), m, z, tonlar); T.elips((0, y + h), gen[0] * .62, 3.6, m, z + 1)
def kanat(T, s, x, y, L, n=6, z=-6, a0=78, yay=17, m='tas', kir=9):   # açık taş kanat: omuz yayı + üst üste binen iri tüyler; kir'den sonrakiler kırık
    k = [(x, y), (x + s * L * .26, y + L * .3), (x + s * L * .62, y + L * .34)]; n_ = n * 2
    for i in range(n_):
        t = i / (n_ - 1.); q = lerp(k[0], k[1], t * 2) if t < .5 else lerp(k[1], k[2], t * 2 - 1); a = -90 + s * (6 + 44 * t); b = L * (.62 + .5 * t) * (1 if i < kir else .42); T.serit([q, top(q, yon(a, b * .5)), top(q, yon(a + s * 5, b))], [5.4, 5, 2.4], m, z + i * .12, (0, 1, 1) if i % 2 else (1, 1, 2))
    T.kapsul(k[0], k[1], 3.4, 3.2, m, z + 3); T.kapsul(k[1], k[2], 3.2, 1.8, m, z + 3)
@sus('heykel', 'mezarlik')
def _(tm, boy):   # yüzünü elleriyle kapatmış melek; bir kanadı kırık. 72 piksel
    T = Ciz(84, 84, seed=9); kaide(T, 22, 18); y = 18; [cizik(T, (-7, k), (7, k), d=-1) for k in (12, 9)]; kanat(T, -1, -4, y + 28, 30); kanat(T, 1, 4, y + 28, 30, kir=5)
    ayakta(T, y, gen=(13, 12, 16, 22), h=30, tonlar=(0, 1, 2, 1, 2, 1)); T.kapsul((-5.8, y + 28), (-8, y + 20), 3, 2.6, 'tas', 8); T.kapsul((5.8, y + 28), (8, y + 20), 3, 2.6, 'tas', 8); T.elips((0, y + 36), 5.2, 5.8, 'tas', 8); T.elips((-.6, y + 38), 5.8, 4.8, 'tas', 7, kay=.12)
    T.kapsul((-8, y + 20), (-1.8, y + 33), 2.6, 2, 'tas', 14); T.kapsul((8, y + 20), (2, y + 33), 2.6, 2, 'tas', 14.6); [T.kapsul((x, y + 32), (x * .6, y + 37), .9, .8, 'tas', 16, kay=.1) for x in (-3, -1, 1.2, 3.2)]; T.kapsul((-5, y + 37), (-7, y + 27), 2.4, 1.2, 'tas', 6); T.kapsul((5, y + 37), (6.6, y + 28), 2.2, 1.2, 'tas', 6)
    T.catlak(4, y + 22, -100, 18); T.kenarkir(5, 1.6, 20); otlar(T, -16, 16, 8, 5); T.taban = 0; return T
@sus('tabut', 'mezarlik')
def _(tm, boy):   # topraktan yarı çıkmış, eğik duran tabut; kapağın kırığından el uzanır
    T = Ciz(60, 60, kx=28, seed=10); R = yerel((-6, -8), -24); P = [R(-9, 0), R(9, 0), R(13, 39), R(7, 51), R(-7, 51), R(-13, 39)]; plaka(T, P, 'odun', 0, 2.4, 1); I = [R(x * .74, 3 + y * .9) for x, y in ((-9, 0), (9, 0), (13, 39), (7, 51), (-7, 51), (-13, 39))]; cizik(T, *I, I[0], d=-1); [cizik(T, R(x, 8), R(x * 1.25, 46), d=-1) for x in (-3.4, 3.6)]
    plaka(T, [R(-1.3, 24), R(1.3, 24), R(1.3, 45), R(-1.3, 45)], 'demir', 3, 1, 2); plaka(T, [R(-5.6, 37), R(5.6, 37), R(5.6, 39.6), R(-5.6, 39.6)], 'demir', 3.2, 1, 2); T.parla([R(-7, 14), R(-1, 12), R(5, 15), R(8, 21), R(2, 24), R(-3, 21), R(-7, 23)], 'gece', 1, 12)
    T.kapsul(R(0, 16), R(9, 24), 1.3, 1.1, 'kemik', 20); [T.kapsul(R(9, 24), R(12 + i * 1.6, 30 - i * 2.4), .8, .55, 'kemik', 21 + i * .1) for i in range(4)]; cizgi(T, R(-3, 21), R(-5, 25), m='odun', t=3, z=14); cizgi(T, R(5, 15), R(8, 13), m='odun', t=3, z=14)
    for x, w in ((-16, 14), (-4, 12), (8, 15), (18, 11)): kaya_(T, x, -1, w, w * .62, 'tas', 1, int(w) % 6)
    otlar(T, -22, 25, 12, 6); T.taban = 0; return T
@sus('turbe', 'mezarlik')
def _(tm, boy):   # küçük mozole: alınlık, dört sütun, demir kapı. 92×88
    T = Ciz(112, 104, seed=11); kutu(T, -48, -2, 48, 5, z=12); kutu(T, -44, 5, 44, 9, z=8); kutu(T, -38, 9, 38, 56, z=-6, ic=0); kutu(T, -44, 56, 44, 63, z=10); plaka(T, [(-46, 63), (46, 63), (0, 84)], 'tas', 9, 3, 0)
    for s in (-1, 1): plaka(T, [(s * 47, 62), (s * 47, 66), (0, 88), (0, 84)][::s], 'tas', 12, 1.6, 2)
    for x in (-33, -21, 21, 33): T.torna(x, [(9, 5), (11, 5), (12, 4), (30, 3.8), (52, 3.4), (53, 4.4), (56, 5.2)], 'tas', 2)
    T.parla([(-11, 9), (11, 9), (11, 36), (8, 42), (0, 47), (-8, 42), (-11, 36)], 'gece', 1, 4); [T.kapsul((x, 9), (x, 44 - abs(x) * .7), .8, .8, 'demir', 6) for x in (-9, -5.4, -1.8, 1.8, 5.4, 9)]; [T.kapsul((-11, y), (11, y), .8, .8, 'demir', 6.4) for y in (18, 33)]; halka(T, (3.6, 25), 2, 2, 1, 'altin', 12)
    for a, b in (((-13.5, 9), (-13.5, 37)), ((13.5, 9), (13.5, 37))): T.kapsul(a, b, 1.7, 1.7, 'tas', 5)
    halka(T, (0, 36), 14.6, 13.6, 3, 'tas', 4.6); T.sil([(-60, 0), (-60, -4), (60, -4), (60, 0)]); T.kapsul((0, 68), (0, 77), 1.5, 1.5, 'tas', 14); T.kapsul((-3.4, 74), (3.4, 74), 1.4, 1.4, 'tas', 14); T.kapsul((0, 87), (0, 99), 1.5, 1.4, 'tas', 14); T.kapsul((-4, 95), (4, 95), 1.4, 1.4, 'tas', 14)
    for y in range(17, 54, 8): [cizik(T, (x, y), (x + 9, y), d=1) for x in (-37, 27) if T.rg.rand() < .7]
    T.catlak(-30, 62, -80, 26); T.catlak(24, 74, -60, 12); T.kenarkir(6, 2, 56); otlar(T, -52, 52, 22, 6); T.taban = 0; return T
@sus('ot', 'mezarlik')
def _(tm, boy): T = Ciz(30, 20, seed=12); otlar(T, -8, 8, 22, 13); [T.kapsul((x, 0), (x * 1.5, 8), .8, .5, 'ortu', 3) for x in (-5, -1, 3)]; T.taban = 0; return T
def kafa(T, x, y, r=1., egim=0., kay=0., cene=0., z=9., yon_=1): R = yerel((x, y), egim, r); kafatasi(T, (R if yon_ > 0 else (lambda a, b: (2 * x - R(a, b)[0], R(a, b)[1]))), z, 'kemik', cene, kay=kay)
@sus('kemik', 'mezarlik mahzen')
def _(tm, boy):
    T = Ciz(44, 24, seed=13); [uzunkemik(T, a, b, 1.3, z, 'kemik', -.1) for a, b, z in (((-16, 1.6), (-4, 4.4), 3), ((4, 1.4), (17, 3), 4), ((-2, 1.6), (9, 7.6), 2), ((-11, 6), (-1, 1.6), 5))]
    for i in range(4): T.kapsul((8 + i * 2.4, 2), (10 + i * 2.6, 8 - i), .7, .6, 'kemik', 1, kay=-.2)
    kafa(T, -5, 6.8, .86, 8); T.taban = 0
    if tm == 'mezarlik': otlar(T, -18, 18, 8, 5)
    else: T.torna(15, [(0, 2.6), (6, 2.6), (8, 1.2), (12, 1)], 'cam', 8); T.sil([(12, 12), (18, 12), (18, 9), (14, 10.4)])
    return T
@sus('direk', 'mezarlik')
def _(tm, boy):   # sönük sokak feneri: eğri demir direk, camı kırık
    T = Ciz(48, 70, kx=18, seed=14); T.torna(0, [(0, 5), (3, 5), (4, 3), (9, 2.4), (10, 1.5)], 'demir', 1); T.kapsul((0, 8), (1.5, 48), 1.3, 1.1, 'demir', 0); q = [(1.5, 48), (2.4, 55), (7, 58.6), (13, 57), (15.6, 52.6)]; [T.kapsul(a, b, 1.1, 1, 'demir', 0) for a, b in zip(q, q[1:])]; halka(T, (5.6, 51.6), 3, 3, 1, 'demir', -1)
    T.cokgen([(10.6, 47), (20.6, 47), (15.6, 52)], 'demir', 2, 3); plaka(T, [(11.6, 35), (19.6, 35), (21, 47), (10.2, 47)], 'gece', 2, .1, 3); [T.kapsul(a, b, .8, .8, 'demir', 4) for a, b in (((11.4, 35), (10.4, 47)), ((19.8, 35), (20.8, 47)), ((15.6, 35), (15.6, 47)))]; kutu(T, 10, 33, 21.2, 35.4, 'demir', 5); T.parla([(12.6, 40), (14, 45), (14, 39)], 'cam', 2, 9); T.kapsul((-3, 44), (6, 44.6), .9, .9, 'demir', 1); otlar(T, -9, 9, 8, 7); T.taban = 0; return T
# ----- ortak parçalar: düz daire, kor dökümü, pota, kırık çizgi, sivri kaya (temalar.py de kullanır)
def disk(T, x, y, r, m, t, z=0., kal=0.): d = np.hypot(T.X - x, T.Y - y); h = np.maximum(d, .01); T._yaz(d <= r, np.full(d.shape, float(z)), m, np.where(d > r - kal, T._ton((T.X - x) / h * .72, (T.Y - y) / h * .72, .69), t)); T.grup += 1; return d   # düz yüzlü daire; kal: ışığa göre pahlı kenar
def dokum(T, x, y0, y1, g=3.4):   # potadan dökülen kor: iç içe ton
    for t, k in ((1, 1.), (3, .78), (4, .5), (5, .24)): q = [(x - g * k, y0), (x - g * k * .8, (y0 + y1) / 2), (x - g * k * .95, y1), (x + g * k * .95, y1), (x + g * k * .8, (y0 + y1) / 2), (x + g * k, y0)]; T.parla(q, 'sivi', t, 50 + t)
def dev_pota(r, ip_, egik=0, dus=0, seed=1, kafa_=1):   # zincire asılı dökümhane potası. Kök: zincirin üst ucu; dus: dökülen korun boyu
    H = int(ip_ + 3.4 * r + dus + 14); T = Ciz(int(r * 4.6), H, ky=H - 4, seed=seed); y = -ip_; [zincir(T, [(x, 2), (x, y)], 'demir', -4, 2.6, 5, kay=-.05) for x in (0,)]; T.kapsul((0, y + 2), (0, y - 4), 2.4, 2.4, 'demir', 6); halka(T, (0, y - r * 1.12), r * 1.08, r * 1.12, 3.2, 'demir', -2)
    o = (0, y - r * 1.2); a = 90 + egik; R = lambda u, v: top(o, (math.cos(math.radians(a - 90)) * u - math.sin(math.radians(a - 90)) * v, math.sin(math.radians(a - 90)) * u + math.cos(math.radians(a - 90)) * v)); P = [(-1.55 * r, .5 * r), (-1.5 * r, .66 * r), (-1.1 * r, .86 * r), (-.5 * r, .98 * r), (0, r), (.12 * r, 1.0 * r)]
    T.torna(0, P, 'demir', 0, -.02, o=o, a=a); g = T.grup - 1; [T.torna(0, [(q * r, k * r + 1.4), (q * r + 4, k * r + 2)], 'demir', 2, .06, o=o, a=a) for q, k in ((-1.12, .85), (-.02, 1.))]; [T.nokta(*R(math.sin(i * .5) * r, q * r + 2), 'demir', 3, 80) for i in range(-2, 3) for q in (-1.12, -.02)]
    e = [R(math.cos(t) * r * .92, .16 * r + math.sin(t) * r * .2) for t in np.linspace(0, 2 * math.pi, 20)]; T.parla(e, 'sivi', 3, 60); T.parla([top(lerp(o, q, .74), (0, 1.2)) for q in e], 'sivi', 5, 61)
    kafa_ and kafa(T, *R(0, -.56 * r), r / 21., egik, -.45, z=r + 4); [T.elips(R(sg * r * 1.02, -.3 * r), 3.4, 3.4, 'demir', r) for sg in (-1, 1)]
    if egik: x, yy = R(-r * 1.02 if egik > 0 else r * 1.02, .12 * r); sg = -1 if egik > 0 else 1; T.cokgen([R(sg * r * .8, .16 * r), R(sg * r * 1.24, .2 * r), R(sg * r * .96, -.2 * r)], 'demir', 2, r + 3); X = R(sg * r * 1.24, .2 * r); T.parla([R(sg * r * .5, .2 * r), top(X, (-1.5, 1)), top(X, (1.5, 1)), top(X, (sg * 3, -8)), top(X, (-sg * 2.4, -8))], 'sivi', 4, 62); dokum(T, X[0] + sg * 1., X[1] - 4, X[1] - dus)
    return T
def kirik(p, q, rg, k=.1, n=4):   # iki nokta arası kırık çizgi (orta nokta sapması)
    r = [p, q]
    for _ in range(n):
        y = [r[0]]
        for a, b in zip(r, r[1:]): L = math.dist(a, b); c = lerp(a, b, rg.uniform(.35, .65)); u = rg.uniform(-k, k) * L; y += [(c[0] + u, c[1] + rg.uniform(-.3, .3) * u), b]
        r = y
    return r
def sivri(cx, alt, H, b, rg, M, t, yat=0., duz=0., us=1.25, boyut=(10, 10)):   # tek sivri kaya -> dizin: dik yamaç + eğik basamaklı kenar, solda gölge, sağda ışıklı yüz, üçgen kırıklar
    f = lambda i: int(M + min(5, max(0, i))); en = lambda v: duz + b * (1 - v) ** us; W, Hh = boyut
    def kenar_(k):   # tabandan tepeye
        v = 0.; r = [(cx + k * en(0), alt)]
        while v < .97: dv = min(rg.uniform(.07, .2), 1 - v); q = en(v) * rg.uniform(.9, 1.); r += [(cx + yat * H * (v + dv * .75) + k * q * .97, alt - H * (v + dv * .75)), (cx + yat * H * (v + dv) + k * en(v + dv), alt - H * (v + dv))]; v += dv
        return r
    sol, sag = kenar_(-1), kenar_(1); T = (cx + yat * H, alt - H); o = rg.uniform(-.02, .2); sr = kirik((T[0] - duz * .3, T[1]), (cx + yat * H * .5 - b * o * .6, alt - H * .5), rg, .09, 3) + kirik((cx + yat * H * .5 - b * o * .6, alt - H * .5), (cx - b * o, alt), rg, .09, 3)[1:]; n = len(sr)
    im = Image.new('L', (W, Hh)); d = ImageDraw.Draw(im); d.polygon(sol + sr, fill=f(t - 1)); d.polygon(sr + sag, fill=f(t + 1)); m = np.array(im) > 0; al = lambda K, q: K[min(len(K) - 1, max(0, int((1 - q) * len(K))))]
    for K, ek, kac in ((sag, (0, 0, 2, 0), 5), (sol, (-2, 0, -2), 4)):
        for _ in range(kac): i = rg.randint(0, n - 3); j = min(n - 1, i + rg.randint(2, 6)); d.polygon([sr[i], sr[j], lerp(sr[(i + j) // 2], al(K, (i + j) * .5 / n), rg.uniform(.45, 1.))], fill=f(t + rg.choice(ek)))
    for K, q in ((sag, t), (sol, t - 2)):   # basamaklardan içeri giren çatlaklar
        for i in range(2, len(K) - 2, 2):
            if rg.rand() < .7: c = K[i]; e = lerp(c, sr[min(n - 1, max(0, int((1 - i / float(len(K))) * n)))], rg.uniform(.25, .7)); d.line(kirik(c, (e[0], e[1] + b * .12), rg, .12, 2), fill=f(q))
    [d.line(sr[i:i + 3], fill=f(t + 2)) for i in range(0, n - 2, 4) if rg.rand() < .6]; a = np.array(im); a[~m] = 0; k = m & ~kay(m, 0, 1); a[k] = f(t - 2); k = m & ~kay(m, 1, 0) & (np.arange(W)[None] > cx - b * .1); a[k] = np.minimum(a[k] + 1, M + 5); return a
# ----- ortak sütun, zincir, perde
def govde_sutun(T, boy, P0, r, P1, m='tas', kay=-.1, yiv=0, ek=34, z=0.):   # taban + gövde + başlık (tavana dayanır). P0 tabandan, P1 tepeden aşağı
    alt, ust = P0[-1][0], boy - P1[-1][0]; T.torna(0, P0, m, z, kay); T.torna(0, [(alt - .5, r), (ust + .5, r * .94)], m, z, kay); g = T.grup - 1; T.torna(0, [(boy - y, q) for y, q in P1[::-1]], m, z, kay)
    if yiv: [cizik(T, (r * math.sin(math.radians(a)), alt + 2), (r * .94 * math.sin(math.radians(a)), ust - 2), d=-1, g=g) for a in yiv]
    y = alt + T.rg.randint(ek // 2, ek)
    while y < ust - 8: cizik(T, (-r, y), (r, y), d=-1, g=g); cizik(T, (-r, y - 1), (r, y - 1), d=1, g=g); y += T.rg.randint(int(ek * .7), int(ek * 1.3))
    return alt, ust, g
def yuk(boy, en=560): return max(48, min(boy, en))
@sus('sutun', 'mahzen avlu manastir saray')
def _(tm, boy):   # tavana dek uzar; her temanın kendi başlığı
    b = yuk(boy); T = Ciz(56, b + 4, ky=2, seed=30 + len(tm)); rg = T.rg; Z = 'tas'
    if tm == 'mahzen':   # kalın, bodur; demir kuşaklı
        alt, ust, g = govde_sutun(T, b, [(0, 18), (5, 18), (6, 15.5), (10, 15), (13, 12.6)], 11.6, [(0, 19), (6, 19), (7, 16.6), (11, 15.6), (17, 11.8)], ek=22); kutu(T, -19, 0, 19, 5, z=20); kutu(T, -20, b - 6, 20, b, z=20)
        for y in np.arange(alt + 20, ust - 12, 62): T.torna(0, [(y, 12.4), (y + 4, 12.4)], 'demir', 1); [T.nokta(x, y + 2, 'demir', 3, 40) for x in (-7, 1, 8)]
        for _ in range(int(b / 14)): x, y = rg.uniform(-9, 5), rg.uniform(alt + 4, ust - 4); cizik(T, (x, y), (x + rg.uniform(3, 6), y), d=rg.choice((-1, 1)), g=g)
    elif tm == 'avlu':   # köşeli taş ayak, buz tutmuş
        kutu(T, -18, 0, 18, 7, z=4); kutu(T, -14.5, 7, 14.5, 12, z=3); y = 12
        for h in bol(rg, int(b - 26), 13, 22): kutu(T, -11.5 + rg.uniform(-.6, .6), y, 11.5 + rg.uniform(-.6, .6), y + h, z=rg.uniform(-.4, .4), ic=1 if rg.rand() < .7 else 2, kal=1.4); y += h
        kutu(T, -14, b - 14, 14, b - 8, z=3); kutu(T, -18, b - 8, 18, b, z=4); [T.cokgen([(x - 1.6, b - 14), (x + 1.6, b - 14), (x + .2, b - 14 - h)], 'buz', 2, 9) for x, h in ((-11, 13), (-7, 8), (-3, 6), (9, 10), (12, 5))]
        T.cokgen([(-13, 12), (-12, 34), (-9.6, 26), (-7, 40), (-4, 22), (-1, 30), (2, 12)], 'buz', 2, 8); T.cokgen([(-12.4, 12), (-11.6, 30), (-10, 12)], 'buz', 3, 8.2); T.catlak(6, b * .6, -100, 26)
    elif tm == 'manastir':   # yivli, yosun sarmış
        alt, ust, g = govde_sutun(T, b, [(0, 16), (4, 16), (5, 13), (8, 14), (10, 13.6), (12, 11.4)], 10.6, [(0, 17), (5, 17), (6, 13.6), (10, 14.6), (16, 11.4), (18, 11.8), (19.5, 10.6)], yiv=(-58, -34, -12, 12, 34, 58), ek=52); kutu(T, -17, 0, 17, 4, z=20); kutu(T, -18, b - 5, 18, b, z=20)
        for x in (-10, -3.4, 3.4, 10): T.elips((x, b - 11), 3, 4.4, Z, 14, kay=-.1)
        a, y = rg.uniform(0, 6), alt
        while y < ust: x = math.sin(a) * 9.5; T.kapsul((x, y), (math.sin(a + .55) * 9.5, y + 7), 1.1, 1.1, 'bitki', 11 if math.cos(a) > -.1 else -30); math.cos(a) > -.1 and rg.rand() < .8 and T.elips((x + rg.uniform(-2, 2), y + 3), 2.6, 1.9, 'ortu', 14, rg.uniform(-40, 40)); a += .55; y += 7
        T.catlak(4, b * .55, -80, 30)
    else:   # saray: mermer, yaldız başlık ve bilezikler
        alt, ust, g = govde_sutun(T, b, [(0, 17), (5, 17), (6, 14.4), (9, 15.4), (11, 14.6), (13, 12.2)], 11.2, [(0, 19), (5, 19), (6, 15), (8, 16.4), (22, 11.6)], yiv=(-62, -40, -20, 0, 20, 40, 62), ek=70); kutu(T, -18, 0, 18, 5, z=20); kutu(T, -20, b - 5, 20, b, z=20)
        T.torna(0, [(b - 22, 11.6), (b - 9, 16.6), (b - 7.4, 16.6)], 'altin', 1, -.1); [T.elips((x, b - 14 - abs(x) * .1), 2.8, 5.4, 'altin', 17, x * 1.6, kay=.1) for x in (-10.4, -3.6, 3.6, 10.4)]
        for y in (b - 25, 13.4, *np.arange(alt + 56, ust - 30, 96)): T.torna(0, [(y, 12.4), (y + 2.6, 12.4)], 'altin', 1.4)
        cizik(T, (-17, 3), (17, 3), d=-1); T.catlak(-4, b * .5, -70, 28)
    if tm in ('mahzen', 'manastir', 'avlu'): T.kenarkir(3, 1.8, 14)
    return ortule(T, tm, yog=.7) if tm != 'saray' else T
@sus('zincir', 'mahzen ocak', True)
def _(tm, boy):   # yere dek iner, ucunda kanca ya da kelepçe
    b = yuk(boy) - 9; r = 2.1 if tm == 'mahzen' else 2.9; T = Ciz(34, b + 14, ky=b + 11, seed=33); T.kapsul((-3, -1), (3, -1), 1.6, 1.6, 'demir', 3); halka(T, (0, -4), 3, 3, 1.3, 'demir', 2); e = b - (16 if tm == 'mahzen' else 20); n = max(2, int(e / 26)); zincir(T, [(math.sin(i * 1.3) * .9, -6 - (e - 6) * i / n) for i in range(n + 1)], 'demir', 6, r, r * 1.9, kay=-.1)
    if tm == 'mahzen': halka(T, (0, -e - 3), 2.4, 2.4, 1.2, 'demir', 8); [halka(T, (x, -e - 9), 3.6, 4.4, 1.7, 'demir', 9) for x in (-3.6, 3.8)]
    else: q = [(0, -e), (0, -e - 5), (4.6, -e - 9), (5, -e - 14), (1, -e - 17.6), (-4, -e - 15.6), (-5.4, -e - 11)]; [T.kapsul(u, v, 2 - i * .2, 1.9 - i * .24, 'demir', 9) for i, (u, v) in enumerate(zip(q, q[1:]))]; T.elips((0, -e - 1), 2.8, 2.8, 'altin', 10)
    return T
@sus('perde', 'mahzen saray', True)
def _(tm, boy):   # mahzende yırtık çuha; sarayda yana toplanmış kadife, sırma saçak
    b = yuk(boy) - 2; W = 46 if tm == 'mahzen' else 50; T = Ciz(W + 14, b + 6, ky=b + 3, seed=35); rg = T.rg; Y, X = -T.Y, T.X; w = np.full(T.w, 0.); u = np.clip(Y / b, 0, 1)
    if tm == 'mahzen': sol, sag = np.full_like(X, -W / 2) + np.sin(Y / 17.) * 1.2, np.full_like(X, W / 2) + np.sin(Y / 13. + 1) * 1.2; dip = b - 3 - 16 * gurultu(1, T.w, 7, 5)[0] - np.where(np.arange(T.w) % 17 < 3, 12, 0); f = (X - sol) / (sag - sol)
    else:   # bağ yüksekliğinde sola toplanır, sonra açılır
        k = min(.62, 74. / b if b > 140 else .55); g = np.where(u < k, 1 - .7 * (np.clip(u / k, 0, 1) ** 1.7), .3 + .26 * np.clip((u - k) / (1 - k) * 2.2, 0, 1) ** .6); sol = -W / 2 + np.where(u < k, 0, 0) + np.sin(Y / 21.) * .6; sag = sol + W * g; f = (X - sol) / np.maximum(sag - sol, 1); dip = np.full(T.w, b - 1.)
    ic = (f >= 0) & (f <= 1) & (Y >= 2) & (Y <= dip[None]); ph = f * (6.2 if tm == 'mahzen' else 7) * 2 * math.pi + np.sin(Y / 31.) * .7; q = np.sin(ph) + .35 * np.sin(ph * 2.3 + 1.2 + Y / 40.); t = np.where(q > .95, 3, np.where(q > .25, 2, np.where(q > -.7, 1, 0)))
    T._yaz(ic, np.zeros_like(X), 'bez', t); T.grup += 1; T.kapsul((-W / 2 - 4, -1.6), (W / 2 + 4, -1.6), 1.7, 1.7, 'demir' if tm == 'mahzen' else 'altin', 6)
    if tm == 'mahzen':
        for x, y, w_, h in ((-9, .42, 6, 26), (11, .66, 5, 20), (2, .2, 3.4, 15)): y *= -b; T.sil([(x - w_ / 2, y), (x, y + h * .3), (x + w_ / 2, y - h * .1), (x + w_ * .2, y - h * .7), (x - w_ * .2, y - h * .55)])
        [halka(T, (x, -2.2), 2, 2.2, 1, 'demir', 9) for x in range(-W // 2 + 2, W // 2, 8)]
    else:
        y = -k * b; T.torna(0, [(0, 2.6), (W * .3 + 2, 2.6)], 'altin', 9, o=(-W / 2 - 1, y + 1), a=-6); T.serit([(-W / 2 + 3, y), (-W / 2 + 1, y - 9), (-W / 2 + 2, y - 17)], [2, 3.6, 5], 'altin', 11, (1, 2, 1)); s = (Y > dip[None] - 4) & ic; T.m[s] = N['altin']; T.t[s] = np.where(X[s].astype(int) % 3 == 0, 1, 2)
        v = -2 - 9 * np.abs(np.sin((X + W / 2) / W * math.pi * 3)) ** .7; s = (T.Y > v) & (T.Y < -1) & (np.abs(X) < W / 2 + 2); T._yaz(s, np.full_like(X, 3.), 'bez', np.where(np.sin(X / 2.2) > .2, 2, 1)); s &= T.Y < v + 1.6; T.m[s] = N['altin']; T.t[s] = 2
    return T
# ----- mahzen
def fici_yuz(T, x, y, r, z=0., musluk=0):   # yatan fıçının ön yüzü
    T.elips((x, y), r, r, 'demir', z, kay=-.1); T.elips((x, y), r - 1.8, r - 1.8, 'odun', z + 3, kay=-.18); g = T.grup - 1; M = np.hypot(T.X - x, T.Y - y) < r - 2.6; k = M & (T.g == g); T.t[k] = 1
    for i in range(-3, 4): c = i * r * .27; h = math.sqrt(max(0, (r - 3) ** 2 - c * c)); cizik(T, (x + c, y - h), (x + c, y + h), d=-1, g=g); i % 2 and cizik(T, (x + c + 1, y - h), (x + c + 1, y + h * .3), d=1, g=g)
    plaka(T, [(x - r * .82, y - 2), (x + r * .82, y - 2), (x + r * .82, y + 2), (x - r * .82, y + 2)], 'odun', z + 8, 1, 2); halka(T, (x, y), r - 1.4, r - 1.4, 1.3, 'demir', z + r + 2)
    if musluk: T.kapsul((x, y - r * .5), (x + 2, y - r * .5), 1.8, 1.8, 'altin', z + 20); T.kapsul((x + 1, y - r * .5), (x + 1, y - r * .5 - 4), 1.1, 1.1, 'altin', z + 20); T.kapsul((x - 1.6, y - r * .5 + 3), (x + 3.6, y - r * .5 + 3), .8, .8, 'altin', z + 21)
    else: T.elips((x + 1, y + r * .45), 1.7, 1.7, 'altin', z + 20)
@sus('fici', 'mahzen')
def _(tm, boy):   # dik fıçı, dört çember, dibinde şarap sızıntısı
    T = Ciz(44, 44, seed=40); R = [(0, 10.6), (4, 12), (11, 13.6), (18, 14.2), (25, 13.6), (32, 12), (36, 10.6)]; T.torna(0, R, 'odun', 0, -.1); g = T.grup - 1; y, r = zip(*R)
    for c in (-.82, -.5, -.16, .18, .52, .84): cizik(T, *[(np.interp(h, y, r) * c, h) for h in range(1, 36, 3)], d=-1, g=g)
    for a in (3, 10, 25, 32): q = np.interp(a, y, r) + .7; T.torna(0, [(a - 1.4, q), (a + 1.4, np.interp(a + 1.4, y, r) + .7)], 'demir', 1.2, -.05); T.nokta(6, a, 'demir', 3, 40)
    T.kapsul((3, 9), (3, 6), 1.8, 1.4, 'altin', 16); T.kapsul((3, 7), (3, 3.6), 1, 1, 'altin', 17); T.parla([(2, 3), (4, 3), (3.6, 1), (11, 1), (13, 0), (-4, 0), (2, 1)], 'sivi', 3, 40); T.doku(12, 'odun'); T.taban = 0; return T
@sus('ficiyigin', 'mahzen')
def _(tm, boy):   # kızak üstünde iki alt, bir üst iri fıçı. 78×64
    T = Ciz(92, 76, seed=41); [T.torna(0, [(0, r - 3), (7, r)], 'odun', -20, -.3, o=(x + 6, y), a=0) for x, y, r in ((-18.5, 20, 17), (18.5, 20, 17), (0, 48.5, 16))]
    fici_yuz(T, -18.5, 20, 17.5, 0, 1); fici_yuz(T, 18.5, 20, 17.5, 0); fici_yuz(T, 0, 48.5, 16.5, 4); kutu(T, -40, 0, 40, 4, 'odun', 14); [plaka(T, [(x - 5, 4), (x + 5, 4), (x + s * 5, 9)], 'odun', 15, 1, 1) for x, s in ((-37, -1), (0, 0), (37, 1))]
    T.parla([(-19, 7), (-17, 7), (-17.4, 4.4), (-18.6, 4.4)], 'sivi', 3, 50); T.mum(0, 65, 5, 3, al=0); T.taban = 0; return T
@sus('raf', 'mahzen')
def _(tm, boy):   # şarap rafı: üstte şişe ve kavanoz, altta çapraz gözlerde şişe dipleri. 56×66
    T = Ciz(66, 74, seed=42); rg = T.rg; kutu(T, -26, 0, 26, 64, 'odun', -8, 0); [kutu(T, a, 0, b, 66, 'odun', 6) for a, b in ((-28, -24.4), (24.4, 28))]
    for y in (1, 40, 53, 64): kutu(T, -28, y, 28, y + 3, 'odun', 7)
    for x in (-18, -6, 6, 18): [tahta(T, (x - 6, 4 + k), (x + 6, 16 + k), 2, z=2, damar=0) or tahta(T, (x - 6, 16 + k), (x + 6, 4 + k), 2, z=2.4, damar=0) for k in (0, 12, 24)]
    for y in (10, 22, 34):
        for x in (-24, -12, 0, 12, 24):
            for ox, oy in ((0, -2.8), (0, 2.8), (-3, 0), (3, 0)):
                if rg.rand() < .62 and abs(x + ox) < 23: T.elips((x + ox, y + oy), 2.1, 2.1, 'cam', -1); T.nokta(x + ox, y + oy, 'gece', 1, 10); T.nokta(x + ox + 1, y + oy + 1, 'cam', 3, 11)
    x = -21
    while x < 22:
        q = rg.rand(); h = rg.uniform(.85, 1.15)
        if q < .62: T.torna(x, [(56, 2.3), (56 + 5 * h, 2.3), (56 + 6.4 * h, .9), (56 + 8.4 * h, .9)], ('cam', 'cam', 'ortu')[rg.randint(3)], 0); x += 5.6
        elif q < .85: T.torna(x + 1, [(56, 3), (60, 3.6), (62, 2.6), (63, 3)], 'kemik', 0, -.3); x += 8.4
        else: x += 5
    for x in (-19, -11, 14): T.torna(x, [(43, 2.4), (49, 2.4), (50, 1), (52, 1)], 'cam', 0)
    kafa(T, 2, 47, .62, 0, -.1); T.doku(14, 'odun'); T.taban = 0; return T
@sus('kemer', 'mahzen')
def _(tm, boy):   # altından geçilen tuğla kemer. 108×96
    T = Ciz(122, 106, seed=43); rg = T.rg
    for s in (-1, 1):
        y = 8
        for i in range(8): a, b = (36.5, 50.5) if i % 2 else (37.5, 49.5); [kutu(T, min(s * p, s * q), y, max(s * p, s * q), y + 6, z=rg.uniform(-.4, .4), ic=1 + (rg.rand() < .3), kal=1.1) for p, q in (((a, 44), (44, b)) if i % 2 else ((a, b),))]; y += 6
        kutu(T, min(s * 34, s * 53), 0, max(s * 34, s * 53), 8, z=3); kutu(T, min(s * 34.5, s * 52.5), y, max(s * 34.5, s * 52.5), y + 5, z=3)
    n = 23; f = lambda a, r: (math.cos(a) * r, 61 + math.sin(a) * r * .92 * .8)
    for i in range(n): a, b = math.pi * i / n, math.pi * (i + 1) / n; k = i == n // 2; r0, r1 = (33, 51) if k else (35.4, 48.6); plaka(T, [f(a, r0), f(a, r1), f(b, r1), f(b, r0)], 'tas', 6 if k else rg.uniform(-.4, .4), 1.1, 2 if k else 1 + (rg.rand() < .3))
    T.kapsul((0, 86), (0, 79), 1.2, 1.2, 'demir', 9); halka(T, (0, 76), 3, 3, 1.2, 'demir', 9); T.kenarkir(5, 2, 50); T.taban = 0; return T
def aski(T, x, y0, y1, m='demir', r=1.5, z=0.): zincir(T, [(x, y0), (x, y1)], m, z, r, r * 1.9, kay=-.1)
@sus('avize', 'mahzen saray', True)
def _(tm, boy):   # mahzende demir çember; sarayda iki katlı yaldız ve kristal
    L = int(np.clip(boy * .3, 20, 84)); T = Ciz(82, L + 64, ky=L + 60, seed=45); y = -L; T.torna(0, [(-3, 4), (0, 5)], 'demir' if tm == 'mahzen' else 'altin', 3); m = 'demir' if tm == 'mahzen' else 'altin'; aski(T, 0, -3, y + 1, m)
    if tm == 'mahzen':
        halka(T, (0, y - 1), 2.6, 2.6, 1.2, m, 4); halka(T, (0, y - 22), 25, 6, 1.9, m, 6); [T.kapsul((0, y - 3), (x, y - 21 + d), .7, .7, m, 2) for x, d in ((-24, 0), (24, 0), (-9, -5), (9, 5))]
        for x, d, b in ((-24.5, 1, 6), (-14, -4, 7), (0, -5, 5), (13, -4, 8), (24, 0, 6), (7, 5.4, 6), (-9, 5.4, 7)): o = d > 3; T.torna(x, [(y - 22 + d, 1), (y - 20.4 + d, 3), (y - 19 + d, 3)], m, 8 if not o else -4); T.mum(x, y - 19 + d, b, 3, z=20 if not o else 1, al=8)
        T.lamba(0, y - 14, 5.6)
    else:
        T.torna(0, [(y - 38, .8), (y - 34, 2), (y - 31, 4.6), (y - 27, 5.4), (y - 23, 3.2), (y - 19, 2), (y - 13, 3.4), (y - 8, 2), (y - 3, 1.4), (y + 1, 2.4)], m, 2)
        for R, h, k, u in ((29, 25, 8, 1), (17, 11, 6, .8)):
            for i in range(k):
                a = math.pi * 2 * (i + .5) / k; x, d = math.cos(a) * R, math.sin(a) * R * .16; o = d > 0; q = [(0, y - h - 3), (x * .4, y - h - 8 * u + d), (x * .85, y - h - 5 * u + d), (x, y - h + d)]; [T.kapsul(p, e, .95, .85, m, -3 if o else 6) for p, e in zip(q, q[1:])]; T.torna(x, [(y - h + d, 1), (y - h + 1.6 + d, 3), (y - h + 3 + d, 3)], m, 0 if o else 9); T.mum(x, y - h + 3 + d, 5, 3, z=2 if o else 21, al=7)
            for i in range(9): x = (i - 4) * R / 4.6; T.kapsul((x, y - h - 4 - (1 - abs(i - 4) / 5.) * 5), (x, y - h - 7 - (1 - abs(i - 4) / 5.) * 6), .8, .5, 'cam', 12, kay=.3)
        T.lamba(0, y - 18, 6.6)
    return T
@sus('tabut', 'mahzen')
def _(tm, boy):   # Kont'un tabutu: taş sekide, yaldız kenarlı, üstünde kadife. 72×40
    T = Ciz(84, 50, seed=47); kutu(T, -36, 0, 36, 4, z=2); kutu(T, -32, 4, 32, 14, z=0); [cizik(T, (x, 5), (x, 13), d=-1) for x in (-18, -2, 15)]; kutu(T, -35, 14, 35, 17, z=2)
    plaka(T, [(-31, 17), (29, 17), (33, 27), (-34, 27)], 'odun', 3, 1.6, 1); plaka(T, [(-35.5, 27), (34.5, 27), (34.5, 30), (-35.5, 30)], 'altin', 5, 1, 1); plaka(T, [(-33, 30), (32, 30), (24, 38), (-26, 38)], 'odun', 3, 2.2, 1); cizik(T, (-30, 33), (29, 33), d=-1)
    [T.kapsul((x, 21), (x + 6, 21), 1, 1, 'altin', 12) or T.elips((x + 3, 23.6), 1.5, 1.5, 'altin', 12) for x in (-25, -7, 13)]; T.serit([(4, 38.6), (5, 31), (4, 24), (6, 15)], [17, 17.6, 17, 15], 'bez', 14, (0, 1, 2, 1, 2, 1)); [T.cokgen([(x, 15.6), (x + 4.4, 15.6), (x + 2, 11)], 'bez', 1, 13) for x in (-2, 3, 8)]; T.kapsul((5, 35), (5, 26), 1, 1, 'altin', 22); T.kapsul((1.6, 32), (8.4, 32), 1, 1, 'altin', 22)
    T.doku(10, 'odun'); T.taban = 0; return T
@sus('mumluk', 'mahzen')
def _(tm, boy):   # ayaklı demir şamdan, beş mum. 34×56
    T = Ciz(48, 66, seed=48); [T.kapsul((0, 9), (x, .8), 1.4, 1.2, 'demir', z) for x, z in ((-8, 1), (8, 1), (1.4, 5))]; T.torna(0, [(7, 1.4), (10, 3), (13, 1.5), (24, 1.4), (26, 2.8), (28, 1.4), (38, 1.3), (40, 2.6), (42, 1.5)], 'demir', 2)
    for x, h, z in ((-14, 40, 4), (14, 40, 4), (-7, 43, 5), (7, 43, 5), (0, 45, 6)):
        if x: q = [(0, 33), (x * .55, 30 + abs(x) * .1), (x, 34), (x, h - 2)]; [T.kapsul(a, b, 1, .9, 'demir', z) for a, b in zip(q, q[1:])]
        T.torna(x, [(h - 3, 1), (h - 1, 3), (h, 3)], 'demir', z + 1); T.mum(x, h, 5 + (abs(x) * 7 % 3), 3, z=z + 14, al=8); T.kut(x - 1, h - 4, 1, 4, 'kemik', 2, z + 15)
    T.lamba(0, 48, 4.6); T.taban = 0; return T
# ----- manastır
def kesis(T, y, s=1., z=0.):   # başlıklı, ellerini birleştirmiş aziz: 58·s piksel; y = eteğin altı
    f = lambda u, v: (u * s, y + v * s); h = 40; T.serit([f(0, h), f(0, h * .66), f(0, h * .3), f(0, -.5)], [15 * s, 16 * s, 19 * s, 24 * s], 'tas', z, (0, 1, 2, 1, 1, 2, 1, 2, 1, 0)); T.elips(f(0, h - 1), 10.4 * s, 5.4 * s, 'tas', z + 3)
    for k in (-1, 1): p = [f(k * 9.6, h), f(k * 13.4, h - 9), f(k * 12.6, h - 20), f(k * 7, h - 27), f(k * 1.4, h - 17), f(k * 1, h - 11), f(k * 5, h - 6)]; T.cokgen(p[::k], 'tas', 1 if k < 0 else 2, z + 8); cizik(T, f(k * 10.6, h - 6), f(k * 8.6, h - 18), f(k * 7.2, h - 25), d=-1); cizik(T, f(k * 7, h - 6), f(k * 4, h - 16), d=-1 if k > 0 else 1)
    T.cokgen([f(-2.4, h - 19), f(2.4, h - 19), f(1.8, h - 9), f(0, h - 6), f(-1.8, h - 9)], 'tas', 3, z + 12); cizik(T, f(0, h - 18), f(0, h - 7), d=-2)
    T.cokgen([f(-7.4, h + 1), f(-8.2, h + 9), f(-5.6, h + 16), f(-1, h + 20.5), f(3.6, h + 18), f(7.4, h + 11), f(7.6, h + 1), f(3, h - 3), f(-3, h - 3)], 'tas', 1, z + 9); g = T.grup - 1; leke(T, [f(1, h + 21), f(8, h + 12), f(8.4, h), f(5, h + 2), f(4.4, h + 10)], 1, g); T.elips(f(.4, h + 7.4), 4.6 * s, 6.6 * s, 'gece', z + 6 + 6 * s); T.cokgen([f(-2.6, h + 2.4), f(3.2, h + 2.4), f(2.4, h + 4.6), f(.4, h + 5.4), f(-1.8, h + 4.6)], 'tas', 0, z + 8 + 6 * s)
    T.serit([f(2, h - 20), f(2.6, h - 28), f(1.8, h - 38)], [1.6 * s] * 3, 'tas', z + 13, (2,)); T.elips(f(2, h - 38), 1.5 * s, 1.5 * s, 'tas', z + 14)
def kemer_p(cx, y0, w, h, siv=.6, n=9):   # sivri kemerli göz çokgeni: taban ortası cx, y0
    r = w / 2.; R = r * (1 + siv); q = [(-r + r * i / (n - 1.), math.sqrt(max(0, R * R - (r * siv + r - r * i / (n - 1.)) ** 2))) for i in range(n)]; b = q[-1][1]; return [(cx - r, y0)] + [(cx + x, y0 + h - b + y) for x, y in q] + [(cx - x, y0 + h - b + y) for x, y in q[-2::-1]] + [(cx + r, y0)]
def vitray_(tm, w, h, cer):   # kurşunlu cam: haleli, başlıklı, tırpanlı figür. Ton: -1 kurşun, 0…3 koyudan açığa, 4 ve 5 temanın vurguları, 6 parıltı
    T = Ciz(w + 2 * cer + 18, h + cer + 30, ky=3, seed=87); y0 = 10; r = w / 2.; m = 'tas'; hale, cuppe, ic = (4, 5, 3) if tm == 'manastir' else (5, 4, 3)
    kutu(T, -r - cer - 4, 0, r + cer + 4, 4, m, 6); kutu(T, -r - cer - 1.5, 4, r + cer + 1.5, y0, m, 4); plaka(T, kemer_p(0, y0 - 1, w + 2 * cer, h + cer + 1), m, 0, 2.2, 1); g = T.grup - 1
    if tm == 'saray': plaka(T, kemer_p(0, y0, w + 5, h + 2.4), 'altin', 1, 1., 1)
    M = _maske(T, kemer_p(0, y0, w, h)); X, Y = np.floor(T.X).astype(int), np.floor(T.Y - y0).astype(int); A = np.zeros(X.shape, int); sinir = lambda k: k & ~(kay(k, 1, 0) & kay(k, -1, 0) & kay(k, 0, 1) & kay(k, 0, -1))
    u, v = (X + Y) // 7, (X - Y) // 7; A[:] = 1; A[(u * 3 + v * 5) % 7 < 2] = 2; A[(u * 2 + v) % 5 == 0] = 0; A[((X + Y) % 7 == 0) | ((X - Y) % 7 == 0)] = -1   # zemin: baklava kurşun
    yb = h * .6; d = np.hypot(T.X, T.Y - y0 - yb); R = r * .72; A[d <= R + 1] = -1; A[d <= R] = hale; A[(d <= R) & (d > R - 1.2) & ((T.X * .5 + T.Y - y0 - yb) > 0)] = 6 if tm == 'saray' else hale
    y = np.clip((yb - Y) / yb, 0, 1); g_ = r * np.interp(y, (0, .16, .5, 1), (.34, .5, .6, .84)); cup = (np.abs(X + .5) <= g_) & (Y <= yb); bas = (np.abs(X + .5) <= r * .36 * np.sqrt(np.clip(1 - (Y - yb) / (r * .62), 0, 1))) & (Y >= yb) | (np.hypot(T.X, T.Y - y0 - yb) < r * .36); F = cup | bas
    A[sisir(F, 1)] = -1; A[F] = cuppe; k = F & (np.abs(X + .5) <= r * np.interp(y, (.14, 1), (.06, .3))) & (y > .16); A[sisir(k, 1) & F & (y > .14)] = -1; A[k] = ic; A[F & (X > g_ * .62) & (y > .2)] = -1; A[F & (X > g_ * .62 + 1) & (y > .2)] = 0 if tm == 'saray' else 1; A[F & ((Y == int(yb * .3)) | (Y == int(yb * .62)))] = -1
    k = np.hypot(T.X * 1.12, T.Y - y0 - yb - .5) < r * .25; A[k] = -1; [A.__setitem__((X == x) & (Y == int(yb)), 6) for x in (-2, 1)]
    sx = int(r * .6); A[(X >= sx - 1) & (X <= sx + 2) & (Y < yb + r * .74)] = -1; A[(X >= sx) & (X <= sx + 1) & (Y < yb + r * .74)] = hale if tm == 'saray' else 2; t = np.clip((sx + 2 - X) / (r * 1.36), 0, 1); us = yb + r * (.86 - .62 * t ** 2.2); al = us - r * .26 * (1 - t) ** .6; k = (X <= sx + 2) & (t < 1) & (Y >= al) & (Y <= us); A[sisir(k, 1)] = -1; A[k] = 6; A[k & (Y > us - 1.2)] = 3
    k = (np.abs(X - sx) <= 2) & (np.abs(Y - yb * .72) <= 1); A[k] = 3; A[sinir(M)] = -1; T.z[M] = 40; T.m[M] = N['cam']; T.t[M] = A[M]; T.g[M] = 9999
    [cizik(T, (k * (r + cer), y0 + h * u), (k * (r + 1), y0 + h * u), d=-1, g=g) for u in (.22, .42, .62) for k in (-1, 1)]; T.lamba(0, y0 + h * .55, w / 7.6, 'tema'); return T
@sus('vitray', 'manastir saray')
def _(tm, boy):   # taş çerçeveli renkli pencere. manastır 46×92, saray 52×106
    T = vitray_(tm, 32, 70, 5) if tm == 'manastir' else vitray_(tm, 36, 84, 5); tm == 'manastir' and T.kenarkir(5, 1.6, 12); T.taban = 0; return ortule(T, tm, yog=.5)
@sus('sutunkirik', 'manastir')
def _(tm, boy):   # kopuk yivli sütun, yanına düşmüş başlık, sarmaşık. 62×58
    T = Ciz(94, 72, kx=34, seed=88); T.torna(0, [(0, 15), (4, 15), (5, 12), (8, 13), (10, 12.6), (12, 10.4), (60, 9.8)], 'tas', 0, -.06); g = T.grup - 1; [cizik(T, (10 * math.sin(math.radians(a)), 13), (9.6 * math.sin(math.radians(a)), 60), d=-1, g=g) or cizik(T, (10 * math.sin(math.radians(a)) + 1, 13), (9.6 * math.sin(math.radians(a)) + 1, 60), d=1, g=g) for a in (-52, -20, 14, 48)]
    T.sil([(-14, 62), (-10, 47), (-6, 43), (-3, 48), (1, 41), (4, 50), (7, 47), (12, 56), (14, 62)]); T.catlak(-4, 42, -70, 20); a = 3; o = (21, 8.6); R = yerel(o, a); T.torna(0, [(0, 9.4), (26, 9.8), (27, 9.8)], 'tas', 6, -.06, o=o, a=a); g = T.grup - 1; [cizik(T, R(2, k), R(25, k), d=-1, g=g) or cizik(T, R(2, k - 1), R(25, k - 1), d=1, g=g) for k in (6.4, 2, -3)]; e = lambda k, d=0: [R(27 + d + 3.6 * k * math.cos(q), 9.8 * k * math.sin(q)) for q in np.linspace(0, 6.283, 22)]; T.cokgen(e(1), 'tas', 2, 30); T.cokgen(e(.78), 'tas', 1, 31); T.cokgen(e(.3), 'gece', 1, 32); T.sil([R(-3, 12), R(5, 10), R(2, 4), R(6, -1), R(2, -12), R(-4, -12)])
    [kaya_(T, x, -1, w, h, 'tas', 1, v, z=26) for x, w, h, v in ((16, 8, 5, 1), (-17, 8, 5, 3), (54, 6, 4, 5))]
    for i in range(9): u = i * .62; x, y = math.sin(u) * 10, 12 + i * 4.4; math.cos(u) > -.2 and (T.kapsul((x, y), (math.sin(u + .62) * 10, y + 4.4), .9, .9, 'bitki', 13), T.elips((x + 1, y + 2), 2.2, 1.6, 'ortu', 15, 30 - i * 17 % 60))
    T.kenarkir(5, 1.8, 6); T.taban = 0; return ortule(T, tm, yog=.8)
@sus('sira', 'manastir')
def _(tm, boy):   # kilise sırası: oymalı yan başlar, kemerli arkalık, kırık oturak. 62×36
    T = Ciz(76, 48, seed=89); m = 'odun'; plaka(T, [(-27, 12), (27, 12), (27, 29), (-27, 29)], m, -4, 1, 0, -.1); tahta(T, (-28, 29.6), (28, 29.6), 3.4, z=2, damar=3)
    for x in range(-22, 25, 9): p = kemer_p(x, 15, 6, 11.6, .7); T.cokgen(p, 'gece', 1, -1); T.kapsul((x, 26), (x, 27.6), .8, .8, m, 0)
    tahta(T, (-28, 12), (8, 12.4), 4.4, z=8, damar=3); tahta(T, (9, 11.4), (24, 4.6), 4, z=7, damar=2); tahta(T, (-26, 6), (26, 5), 2.4, z=1, kay=-.1)
    for x in (-28, 28): plaka(T, [(x - 3.4, 0), (x + 3.4, 0), (x + 3, 4), (x + 2.6, 14), (x + 3.4, 18), (x + 2, 30), (x - 2, 30), (x - 3.4, 18), (x - 2.6, 14), (x - 3, 4)], m, 10, 1.4, 1); T.elips((x, 33), 2.2, 3.4, m, 12); [T.elips((x + k * 2.6, 31.4), 1.9, 1.7, m, 11, k * 30) for k in (-1, 1)]; cizik(T, (x, 5), (x, 14), d=-1)
    T.doku(16, m); T.kenarkir(5, 1.4, 5); T.taban = 0; return ortule(T, tm, yog=.55)
@sus('mumlar', 'manastir')
def _(tm, boy):   # eriyip birbirine yapışmış mum öbeği, basamak taşında. 42×32
    T = Ciz(60, 54, seed=90); kutu(T, -21, 0, 21, 4, z=0); kutu(T, -14, 4, 15, 9, z=-2)
    for i, (x, y, b, w, al) in enumerate(((-17, 4, 9, 4, 6), (-10, 9, 14, 4, 6.4), (-4, 9, 8, 3, 0), (1, 9, 22, 5, 7), (7, 9, 11, 4, 6), (12, 9, 17, 3, 6), (18, 4, 6, 4, 5.4), (-12, 4, 4, 3, 0), (4, 4, 4, 4, 0))):
        z = 20 if y == 9 else 40; X = x - w // 2; T.kut(X, y, w, b, 'kemik', 1, z); T.kut(X + 1, y, w - 2, b, 'kemik', 2, z + .1); T.kut(X + w - 1, y + b * .4, 1, b * .6, 'kemik', 3, z + .2); T.kut(X - 1, y, w + 2, 2, 'kemik', 1, z + .2); [T.kut(X + j, y + b - q, 1, q, 'kemik', 3, z + .3) for j, q in ((0, 3), (w - 2, 5))]; T.nokta(x, y + b, 'gece', 0, z + 1); al and T.alev(x + .5, y + b + 1, al, z + 2)
    for x, w, h in ((-9, 5, 3), (2, 6, 4), (13, 4, 3)): T.kut(x - w // 2, 9 - h, w, h, 'kemik', 1, 30); T.kut(x, 7 - h, 1, 3, 'kemik', 1, 30)
    T.lamba(0, 26, 4.4); T.taban = 0; return T
@sus('yosun', 'manastir', True)
def _(tm, boy):   # tavandan sarkan sarmaşık ve yosun. 34 × 24…110
    b = int(np.clip(boy * .52, 24, 110)); T = Ciz(50, b + 8, ky=b + 4, seed=91 + b % 7); rg = T.rg
    for i, (x, u) in enumerate(((-14, .42), (-10, .74), (-6, .55), (-2, 1.), (3, .66), (7, .86), (11, .5), (14.5, .3))):
        L = b * u * rg.uniform(.9, 1); n = max(3, int(L / 5)); q = [(x + math.sin(j * .55 + i * 1.7) * 1.3 * j / n * 2, -L * j / n) for j in range(n + 1)]; z = i % 3; [T.kapsul(a, c, .9 - .4 * j / n, .9 - .4 * (j + 1) / n, 'bitki', z) for j, (a, c) in enumerate(zip(q, q[1:]))]
        for j, (a, c) in enumerate(zip(q, q[1:])): k = 1 if (i + j) % 2 else -1; r = 1 - .55 * j / n; T.elips((a[0] + k * 2.1 * r, a[1] - 2.4), 2.3 * r + .3, 1.3 * r + .3, 'ortu', z + 2, k * -34, -.12 if (i + j) % 3 else .05)
        T.elips((q[-1][0], q[-1][1] - .6), 1, 1.4, 'ortu', z + 2)
    for x, w in ((-12, 8), (-5, 10), (4, 11), (12, 8)): T.elips((x, .4), w * .62, 3.6, 'ortu', 4, kay=-.1)
    T.sil([(-30, .6), (30, .6), (30, 9), (-30, 9)]); return T
@sus('heykel', 'manastir')
def _(tm, boy):   # halesi kırık, dua eden başlıklı aziz; dibinde adak mumu. 42×76
    T = Ciz(62, 90, seed=92); kaide(T, 30, 15); [cizik(T, (-8, u), (7 - (u % 3), u), d=-1) for u in (8.4, 10.6)]; kesis(T, 15, .94); c = (0, 60); halka(T, c, 14.4, 14.4, 2.2, 'tas', -6); T.sil([top(c, yon(a, r)) for a, r in ((24, 10), (14, 19), (52, 20), (46, 10))])
    [T.mum(x, 4, b, 3, z=60, al=a) for x, b, a in ((-15, 5, 0), (15, 6, 6))]; T.lamba(15, 13, 2.2); T.catlak(-5, 44, -80, 18); T.kenarkir(5, 1.6, 6); T.taban = 0; return ortule(T, tm, yog=.7)
@sus('buhurdan', 'manastir', True)
def _(tm, boy):   # zincirde sallanan altın buhurdan, kıvrılan tütsü. 28 × (34 + zincir)
    L = int(np.clip(boy * .42, 20, 124)); T = Ciz(48, L + 46, ky=L + 42, seed=93); y = -L; T.torna(0, [(-3, 4), (0, 4.6)], 'demir', 3); aski(T, 0, -3, y + 14, r=1.9); halka(T, (0, y + 11), 3, 3, 1.1, 'altin', 8); [cizgi(T, (0, y + 9), (x * .7, y + 1), (x, y - 10), m='altin', t=t, z=z) for x, t, z in ((-9, 1, 4), (9, 2, 4), (1, 1, 22))]
    T.torna(0, [(y - 26, 1), (y - 25, 4), (y - 23, 3), (y - 21, 7), (y - 17, 10), (y - 13, 10.6), (y - 11, 9.6)], 'altin', 6); T.torna(0, [(y - 11, 9), (y - 7, 7.6), (y - 3, 4.6), (y - 1, 2), (y + 1, 2.4), (y + 3, .8)], 'altin', 6); [T.nokta(x, y - 8 + (x % 2), 'isik', t, 60, 2, 2) for x, t in ((-6, 2), (-1, 3), (4, 2))]; T.kapsul((-10, y - 11.6), (10, y - 11.6), .9, .9, 'altin', 20)
    q = [(12 + 3.2 * math.sin(i * .7), y - 9 + i * 3.2) for i in range(13)]; [cizgi(T, u, v, m='tas', t=1 if i < 8 else 0, z=-3, kal=2 if 2 < i < 9 else 1) for i, (u, v) in enumerate(zip(q, q[1:])) if v[1] < -4]   # tütsü
    T.lamba(0, y - 9, 2.4); return T
def kitaplar(T, x0, x1, y, h, z, rg):   # bir raf dolusu kitap: dik, eğik, yatık yığın, boşluk
    x = x0
    while x < x1 - 2:
        q = rg.rand()
        if q < .74 or x > x1 - 11:
            w = rg.randint(2, 5); b = h * rg.uniform(.66, .96); m = ('bez', 'odun', 'bez', 'ortu', 'tas', 'cam')[rg.randint(6)]; t = 1 + (rg.rand() < .5); w = min(w, x1 - x); T.kut(x, y, w, b, m, t, z); T.kut(x + w - 1, y, 1, b, m, min(3, t + 1), z + .01); T.kut(x, y, 1, b, m, t - 1, z + .01); w > 2 and [T.nokta(x + 1, y + b * u, 'altin', 2, z + 1, w - 2) for u in ((.24, .74) if rg.rand() < .6 else (.5,))]; x += w
        elif q < .86: [T.kut(x, y + i * 3, 9 - i, 3, ('bez', 'odun', 'ortu')[(i + int(x)) % 3], 2 - (i % 2), z + i * .01) or T.nokta(x + 1, y + i * 3 + 1, 'kemik', 2, z + 1, 7 - i) for i in range(rg.randint(2, 4))]; x += 10
        else: x += rg.randint(3, 6)
@sus('kitaplik', 'manastir saray')
def _(tm, boy):   # manastırda ıslak, yosunlu, bir rafı çökmüş; sarayda yaldızlı alınlıklı. 56×70 · 60×84
    S = tm == 'saray'; h = 78 if S else 66; T = Ciz(78, h + 18, seed=94); rg = T.rg; r = 27; kutu(T, -r + 2, 3, r - 2, h - 2, 'gece', -8, 0, 0); m = 'odun'; n = 4; H = (h - 8) / n
    for i in range(n):
        y = 5 + i * H; cok = not S and i == 2; kutu(T, -r + 1, y - 2.4, r - 1, y, m, 6)
        if cok: T.sil([(-4, y - 3), (r - 4, y - 3), (r - 4, y + .6), (-4, y + .6)]); tahta(T, (-5, y - 1), (r - 5, y - 9), 2.4, z=5, damar=1); kitaplar(T, -r + 4, -5, y, H - 4, 0, rg)
        elif i == (1 if S else 3): kitaplar(T, -r + 4, -2, y, H - 4, 0, rg); kafa(T, 5, y + 5.6, .8, 0, -.1, None, z=8); kitaplar(T, 13, r - 3, y, H - 4, 0, rg)
        else: kitaplar(T, -r + 4, r - 3, y, H - 4, 0, rg)
    for k in (-1, 1): kutu(T, min(k * r, k * (r - 3.4)), 0, max(k * r, k * (r - 3.4)), h, m, 8); S and [T.kut(k * (r - 1.8) - .5, 8, 1, h - 16, 'altin', 1, 30)]
    kutu(T, -r - 2, 0, r + 2, 4.6, m, 9); kutu(T, -r - 2.4, h - 3, r + 2.4, h + 1, m, 10)
    if S: plaka(T, [(-r, h + 1), (r, h + 1), (15, h + 5), (6, h + 11), (0, h + 12.6), (-6, h + 11), (-15, h + 5)], m, 8, 1.4, 1); T.kapsul((-r - 1, h + .4), (r + 1, h + .4), .9, .9, 'altin', 24); kafa(T, 0, h + 6, .62, 0, 0, None, z=20); [T.serit([(k * 5, h + 4), (k * 11, h + 5.4), (k * 17, h + 3)], [3, 2.6, 1], 'altin', 18, (1, 2)) for k in (-1, 1)]; [T.elips((k * (r + .4), h + 3.4), 2.4, 2.6, 'altin', 22) for k in (-1, 1)]
    else: T.kenarkir(5, 1.5, 8)
    T.doku(12, m); T.taban = 0; return ortule(T, tm, yog=.6)
@sus('canak', 'manastir')
def _(tm, boy):   # kutsal su çanağı: içinde parlayan su, taşan damlalar. 36×38
    T = Ciz(52, 52, seed=95); T.torna(0, [(0, 13), (3, 13), (4, 10), (7, 9), (9, 5), (15, 4.2), (18, 6.4), (20, 5), (23, 9), (27, 15.6), (30, 17.6), (34, 17.6)], 'tas', 0, -.02); g = T.grup - 1; [cizik(T, (x * .45, 21), (x, 28), d=-1, g=g) for x in (-13, -5, 5, 13)]; kafa(T, -.6, 27, .5, 0, -.1, None, z=22)
    e = lambda k, d=0.: [(d + math.cos(a) * 16 * k, 34 + math.sin(a) * 3.3 * k) for a in np.linspace(0, 2 * math.pi, 24)]; T.parla(e(1), 'sivi', 3, 60); T.parla(e(.84), 'sivi', 4, 61); T.parla(e(.5, 3), 'sivi', 5, 62); T.parla(e(.2, 5), 'sivi', 6, 63); [T.nokta(x, y, 'sivi', t, 70, 1, h) for x, y, h, t in ((-12, 26, 8, 4), (-12, 22, 1, 5), (10, 29, 5, 5), (14, 20, 1, 4))]; [T.nokta(x, y, 'sivi', 5, 70) for x, y in ((-5, 41, ), (3, 45), (7, 39))]
    T.lamba(1, 36, 3.2, 'tema'); T.kenarkir(3, 1.4, 5); T.taban = 0; return ortule(T, tm, yog=.6)
# ----- uçurum
def ilmek(T, x, y, b, z=8., r=3.2, sal=0.):   # aşağı sarkan ip ve ilmek; y = bağlandığı yer
    ip(T, (x, y), (x + sal, y - b), .8, 'odun', z, kay=.1); T.kapsul((x + sal, y - b + 6), (x + sal, y - b), 1.5, 1.5, 'odun', z + 1); [cizik(T, (x + sal - 2, y - b + k), (x + sal + 2, y - b + k), d=-1) for k in (1, 3, 5)]; halka(T, (x + sal, y - b - r * 1.4), r, r * 1.45, 1.1, 'odun', z)
def karga_(T, x, y, z=20., yon_=1):   # tüneyen karga: 8 piksel
    f = lambda u, v: (x + u * yon_, y + v); T.elips(f(0, 3.4), 3.4, 2.4, 'gece', z, 24 * yon_); T.elips(f(2.6, 6), 1.9, 1.8, 'gece', z + 1); T.cokgen([f(3.8, 6.6), f(6.4, 5.4), f(3.8, 5.2)], 'demir', 1, z + 2); T.cokgen([f(-2, 3.4), f(-6.4, 1), f(-2.4, 1.6)], 'gece', 1, z); [T.kapsul(f(u, 0), f(u, 1.6), .5, .5, 'gece', z) for u in (-.6, 1)]; T.nokta(*f(3, 6), 'altin', 3, 90)
@sus('daragaci', 'ucurum')
def _(tm, boy):   # taş yığınına çakılı darağacı: çapraz destek, ilmek, kirişte karga. 62×96
    T = Ciz(84, 108, kx=30, seed=61); [kaya_(T, x, -1, w, w * .6, 'tas', 1, w % 6, z=14) for x, w in ((-12, 13), (10, 15), (-2, 10))]; tahta(T, (-1, 0), (0, 90), 6.4, z=0, damar=5); tahta(T, (-8, 86), (46, 87.4), 5.4, z=3, damar=3); tahta(T, (1, 62), (22, 85), 4, z=-1, damar=2); tahta(T, (-1.4, 74), (-7, 85), 3, z=-1)
    [T.kapsul((x, y), (x + 3.6, y + .6), .8, .8, 'demir', 9) for x, y in ((-2.4, 84), (-2.4, 88))]; [T.nokta(x, y, 'demir', 3, 40) for x, y in ((20, 86), (2, 64), (-5, 86))]; [ip(T, (36 + k, 84.6), (36 + k, 90.2), .8, 'odun', 8) for k in (-1, 1)]; ilmek(T, 36, 85, 33, 8); karga_(T, -5, 89)
    T.catlak(1, 40, -88, 26); T.kenarkir(4, 1.4, 20); otlar(T, -18, 20, 14, 8); T.taban = 0; return T
@sus('ip', 'ucurum', True)
def _(tm, boy):   # boşluk boyunca sarkan urgan, ucunda ilmek; yanında kopmuş ikinci ip. 18 × (boşluk - 34)
    b = max(26, yuk(boy) - 36); T = Ciz(38, b + 22, ky=b + 19, seed=62); T.kapsul((-5, -1.4), (6, -1.4), 1.8, 1.6, 'odun', 3); [ip(T, (x, 1), (x, -4), .9, 'odun', 5) for x in (-1, 1)]; n = max(2, int(b / 34)); P = [(1.6 * math.sin(i * 1.4), -3 - (b - 16) * i / n) for i in range(n + 1)]; [ip(T, a, c, .9, 'odun', 2) for a, c in zip(P, P[1:])]; ilmek(T, P[-1][0], P[-1][1] + 6, 10, 6, 4.2)
    if b > 60: L = b * .34; ip(T, (5, -2), (6.4, -L), .7, 'odun', 1, kay=0.); [cizgi(T, (6.4, -L), (6.4 + d, -L - h), m='odun', t=2, z=1) for d, h in ((-1.6, 4), (.4, 5), (2, 3))]
    return T
@sus('direk', 'ucurum')
def _(tm, boy):   # yol ayrımı direği: iki kırık ok tahta, tepesinde kafatası, uçuşan paçavra. 46×70
    T = Ciz(64, 84, kx=30, seed=63); tahta(T, (0, 0), (1, 58), 4.4, z=0, damar=4); [kaya_(T, x, -1, w, w * .6, 'tas', 1, v, z=14) for x, w, v in ((-6, 10, 2), (6, 9, 4), (0, 7, 1))]
    plaka(T, [(-6, 44), (17, 46.6), (22, 50.6), (16, 54), (-6, 51.6)], 'odun', 8, 1.2, 1); plaka(T, [(7, 31), (-14, 28), (-19.6, 31.6), (-15, 35.6), (7, 38.4)], 'odun', 8, 1.2, 1); [cizik(T, a, b, d=-1) for a, b in (((-3, 48), (5, 49)), ((9, 49.6), (14, 50)), ((-11, 32), (-4, 32.8)), ((0, 34), (4, 34.4)))]; [T.nokta(x, y, 'demir', 3, 40) for x, y in ((0, 46), (0, 50), (0, 31), (0, 36))]; T.sil([(-7, 46), (-4, 47.6), (-7, 49)]); T.sil([(8, 32), (5, 34), (8, 36)])
    kafa(T, 1, 63, .86, 6, -.08, .4, z=12); T.serit([(1, 56), (-7, 55), (-14, 57.4), (-22, 54)], [5, 5.4, 4, 1.6], 'bez', 6, (0, 1, 2)); T.serit([(-1, 56), (-6, 51.6), (-12, 51), (-17, 47)], [3.4, 3.4, 2.6, 1], 'bez', 5, (0, 1)); T.taban = 0; return T
@sus('bayrak', 'ucurum')
def _(tm, boy):   # kayaya saplanmış yırtık sancak, rüzgârda sağa savrulur. 58×88
    T = Ciz(82, 100, kx=22, seed=64); tahta(T, (-3, 0), (2, 82), 2.6, z=4, damar=3); [kaya_(T, x, -1, w, w * .62, 'tas', t, v, z=14) for x, w, v, t in ((-10, 13, 2, 1), (6, 14, 4, 1), (-2, 9, 1, 2))]; T.torna(0, [(0, 2), (3, 2.2), (6, 1.2)], 'altin', 8, o=(2, 81), a=87); plaka(T, [(.4, 87), (4.2, 87), (2.8, 96)], 'demir', 9, 1, 2)
    X, Y = T.X, T.Y; L = 48.; u = np.clip((X - 1) / L, 0, 1); us = 78 + 2.6 * np.sin(u * 5.4) - 7 * u * u; al = us - 33 + 9 * u + 2.4 * np.sin(u * 7 + 1.4); r = gurultu(1, 64, 4, 9)[0][(np.abs(Y).astype(int)) % 64]; uc = L * (.98 - .4 * r - .22 * (np.sin(Y / 3.2) > .3)); ic = (X >= 1) & (Y <= us) & (Y >= al) & (X <= uc) & ~((np.abs(Y - (us + al) / 2 - 1.4) < 1.3 * (u > .55)) & (X > L * .5)); q = np.sin(u * 9.4 - (us - Y) / 13.) + .3 * np.sin(u * 21 + Y / 9.)
    T._yaz(ic, np.full_like(X, 6.), 'bez', np.where(q > .8, 3, np.where(q > .05, 2, np.where(q > -.75, 1, 0)))); T.grup += 1; k = ic & ((us - Y < 2.4) & (us - Y > .9)); T.m[k] = N['altin']; T.t[k] = np.where(q > 0, 2, 1)[k]; T.kapsul((15, 48.6), (15.6, 74), 1, 1, 'kemik', 12, kay=-.16); [T.cokgen([(15.4 + k * 1.6, 70), (15.4 + k * 5, 72.6), (15.4 + k * 8.4, 73.4), (15.4 + k * 9.8, 67), (15.4 + k * 8.4, 60.4), (15.4 + k * 5, 61.4), (15.4 + k * 1.6, 64)], 'kemik', 1, 11) or cizgi(T, (15.4 + k * 8.4, 73), (15.4 + k * 9.4, 67), (15.4 + k * 8.4, 61), m='kemik', t=2, z=12) for k in (-1, 1)]; T.elips((15.4, 67), 2.4, 2.4, 'altin', 14)   # arma: çift ağızlı cellat baltası
    for x, y, w, h in ((30, 64, 5, 7), (22, 73, 3, 4), (36, 58, 4, 5)): T.sil([(x - w / 2, y), (x, y + h * .5), (x + w / 2, y - h * .1), (x, y - h * .5)])
    [T.kapsul((x, y - 1), (x + 3, y + 1), .8, .8, 'odun', 10) for x, y in ((-.4, 76), (-1.8, 60), (-2.6, 48))]; T.taban = 0; return T
@sus('kutuk', 'ucurum')
def _(tm, boy):   # cellat kütüğü: saplanmış balta, yanında kafatası ve sepet. 54×42
    T = Ciz(74, 60, kx=32, seed=65); T.torna(0, [(0, 14), (2, 13.4), (6, 12), (16, 11.6), (19, 12.4)], 'odun', 0, -.06); g = T.grup - 1; [cizik(T, (x, 2), (x * .92, 17), d=d, g=g) for x, d in ((-9, -1), (-4, -1), (-3, 1), (3, -1), (8, -1), (9, 1))]; T.elips((0, 19), 12.4, 3.6, 'odun', 12, kay=.12); [T.parla([(.6 + 12.4 * k * math.cos(q), 19 + 3.6 * k * math.sin(q)) for q in np.linspace(0, 6.283, 20)], 'odun', 1, 13, True) for k in (.72, .4)]; cizik(T, (-12, 18), (2, 19), (7, 17), d=-2)
    [T.kapsul((x, 1), (x * 1.5, 0), 2.4, 1.4, 'odun', 2) for x in (-12, 12)]; plaka(T, [(-2, 27.4), (3, 28.6), (6.4, 22), (4, 17.6), (-3.4, 17), (-6, 20)], 'demir', 24, 1.4, 1); cizgi(T, (-5.4, 19), (-3, 17.4), (4, 18), m='demir', t=3, z=30); tahta(T, (-1.4, 25), (18, 42), 2.8, z=26, damar=1); T.kapsul((0, 24), (3.4, 28), 2.3, 2.3, 'demir', 28); [cizik(T, (11.6 + i * 2.4, 38.2 + i * 2.1), (13.8 + i * 2.4, 35.8 + i * 2.1), d=-1) for i in range(3)]
    T.torna(25, [(0, 7), (2, 8), (10, 9.4), (12, 9.4)], 'bitki', 2); [cizik(T, (17 + i % 2, y), (33 - i % 2, y), d=-1) for i, y in enumerate((3, 5, 7, 9))]; kafa(T, 25, 14, .82, 12, -.12, None, z=-2); [kaya_(T, x, -1, w, 4, 'tas', 1, v) for x, w, v in ((-18, 7, 2), (13, 5, 3))]; otlar(T, -22, -14, 5, 6); T.taban = 0; return T
@sus('kayasivri', 'ucurum')
def _(tm, boy):   # üç sivri kaya, sağ yüzlerinde ufkun son ışığı. 64×74
    T = Ciz(84, 88, seed=66); A = np.zeros((T.h, T.w), np.uint8); y0 = T.h - T.ky + 3; rg = RS(7)
    for dx, H, b, yt, t in ((-15, 44, 12, -.1, 1), (17, 52, 12, .12, 1), (0, 76, 17, .04, 2), (-24, 22, 8, -.16, 2), (25, 24, 9, .16, 2), (8, 28, 10, .08, 2)): a = sivri(T.kx + dx, y0, H, b, rg, N['tas'], t, yt, 0., 1.2, (T.w, T.h)); k = a > 0; k_ = sisir(k, 1) & ~k & (A > 0); A[k_] = N['tas'] + 1; A[k] = a[k]
    T.son = lambda a_, kx, ky: np.where((A > 0) & (np.arange(T.h)[:, None] < T.h - T.ky), A, 0).astype(np.uint8); T.kut(0, 0, 1, 1, 'tas'); T.taban = 0; return T
@sus('kopruucu', 'ucurum')
def _(tm, boy):   # kopmuş asma köprünün ucu: iki baba, urgan tırabzan, sarkan son tahtalar. 78×50
    T = Ciz(100, 64, kx=34, seed=67); m = 'odun'
    for x, z, k in ((-10, -6, -.16), (-20, 10, 0)): tahta(T, (x, 0), (x + .6, 40), 5.4, z=z, kay=k, damar=4); [T.kapsul((x - 3, y), (x + 3.8, y + 1), 1, 1, 'bitki', z + 6, kay=k) for y in (30, 32.4, 34.8, 8, 10.4)]; T.elips((x + .6, 41), 3, 1.6, m, z + 1, kay=k)
    for i in range(7): x = -20 + i * 7.6; y = 5 + i * .3 - (i > 4) * (i - 4) * 1.6; plaka(T, [(x, y - 1.6), (x + 6.4, y - 1.6 - (i > 4)), (x + 11, y + 3.4 - (i > 4)), (x + 4.6, y + 3.4)], m, 2 - i * .05, 1, 1 + (i % 3 == 0)); cizik(T, (x + 2, y), (x + 8, y + .4), d=-1)
    tahta(T, (33, 3), (39, -1), 4, z=4, damar=1); ip(T, (-19, 34), (29, 19), .9, 'bitki', 14, sark_=7); ip(T, (-9, 34), (24, 25), .8, 'bitki', -4, sark_=6, kay=-.1); ip(T, (-20, 9), (36, 5), .8, 'bitki', 9, sark_=1.4); [ip(T, (x, y), (x + .6, 5), .6, 'bitki', 12) for x, y in ((-6, 24), (8, 20), (21, 18))]; cizgi(T, (29, 19), (32, 13), (31, 8), m='bitki', t=2, z=14); cizgi(T, (29, 19), (34, 15), m='bitki', t=1, z=14)
    [kaya_(T, x, -1, w, h, 'tas', 1, v, z=20) for x, w, h, v in ((-26, 11, 7, 2), (-14, 9, 5, 4), (2, 8, 4, 1))]; T.taban = 0; return T
@sus('mezar1', 'ucurum')
def _(tm, boy):   # taş yığını mezar, urganla bağlı eğri tahta haç, üstünde miğfer. 44×50
    T = Ciz(60, 64, seed=68); [kaya_(T, x, y, w, h, 'tas', t, v, z=z) for x, y, w, h, t, v, z in ((-13, -1, 14, 9, 1, 2, 10), (13, -1, 14, 8, 1, 4, 10), (0, -1, 15, 9, 2, 1, 12), (-7, 6, 13, 8, 1, 3, 8), (7, 5, 13, 8, 2, 5, 8), (0, 11, 11, 7, 2, 0, 9), (-19, -1, 7, 5, 1, 1, 13), (20, -1, 7, 4, 1, 3, 13))]
    tahta(T, (0, 6), (3.4, 48), 4, z=0, damar=3); tahta(T, (-10, 36), (15, 33.6), 3.8, z=2, damar=2); [T.kapsul((2 - k * 3.4, 31.6), (2 + k * 3.6, 38), 1, 1, 'bitki', 8) for k in (-1, 1)]; T.torna(0, [(0, 5.4), (1.4, 6), (5, 5.6), (8, 3.6), (9.4, 1)], 'demir', 12, o=(3.4, 45), a=84); T.cokgen([(.4, 47.4), (8, 47), (8, 48.6), (.4, 49)], 'gece', 1, 30); T.sil([(-11, 34), (-8, 35.4), (-11, 37.6)]); otlar(T, -22, 22, 14, 6); T.taban = 0; return T
@sus('iskelet', 'ucurum')
def _(tm, boy):   # kayaya yaslanıp kalmış yolcu iskeleti, yanında yere saplı kılıç. 56×42
    T = Ciz(76, 58, kx=36, seed=69); [kaya_(T, x, -1, w, h, 'tas', 1, v, z=-20) for x, w, h, v in ((-14, 26, 32, 2), (-25, 12, 14, 4), (1, 12, 12, 1))]; K = 'kemik'; ka = -.06; h = (-5, 4)
    T.elips(h, 4, 2.8, K, 2, 20, ka); P = [(-5, 6), (-6.6, 11), (-6.8, 16), (-5.4, 21)]; [T.kapsul(a, b, 1.3, 1.2, K, 0, kay=ka) for a, b in zip(P, P[1:])]
    for i, (y, w) in enumerate(((19.4, 5), (16.6, 6), (13.8, 5.8), (11.2, 4.6))): T.kapsul((-7, y), (-7 + w, y - 1), .8, .8, K, 4, kay=ka); T.kapsul((-7 + w, y - 1), (-7 + w - .6, y - 2.6), .7, .6, K, 4, kay=ka); T.kapsul((-7, y), (-11, y - 1.4), .8, .7, K, 1, kay=ka - .1)
    kafa(T, -2.4, 26.4, .94, -20, -.02, .7, z=8); uzunkemik(T, (-4, 4), (7, 9.6), 1.4, 5, K, ka); uzunkemik(T, (7, 9.6), (15, 2), 1.3, 5, K, ka); T.kapsul((15, 2), (19, 1.8), 1.4, 1, K, 5, kay=ka); uzunkemik(T, (-5, 3), (8, 2.4), 1.3, 3, K, ka - .1); T.kapsul((8, 2.4), (14, 1.4), 1.2, 1, K, 3, kay=ka - .1)
    uzunkemik(T, (-9, 20), (-13, 11), 1.1, 6, K, ka); uzunkemik(T, (-13, 11), (-7, 4), 1, 7, K, ka); T.serit([(-11, 21), (-14, 13), (-17, 4), (-20, 0)], [7, 9, 10, 11], 'bez', -2, (0, 1, 0, 1, 2)); T.kapsul((-12, 21), (-1, 20.4), 1.6, 1.2, 'bez', 6)
    plaka(T, [(23.4, -1), (26.6, -1), (27.6, 23), (24.8, 23)], 'demir', 6, 1.2, 2); T.kapsul((20.6, 24), (31.4, 23.2), 1.3, 1.3, 'altin', 8); T.kapsul((26.2, 24), (26.8, 31), 1.2, 1.2, 'odun', 7); T.elips((27, 32.4), 1.8, 1.8, 'altin', 8); T.catlak(26, 16, -70, 5); otlar(T, -26, 32, 14, 6); T.taban = 0; return T
# ----- ocak
@sus('ors', 'ocak')
def _(tm, boy):   # kemik kütüğe oturtulmuş örs; üstünde soğuyan kızgın ağız, yanında çekiç. 52×40
    T = Ciz(70, 56, kx=34, seed=70); T.torna(0, [(0, 13), (3, 13.4), (7, 11.4), (13, 11), (17, 12.6), (19, 12)], 'kemik', 0, -.16); g = T.grup - 1; [cizik(T, (x, 2), (x * .9, 17), d=-1, g=g) for x in (-8, -3, 4, 9)]; T.torna(0, [(9, 11.6), (11.6, 11.6)], 'demir', 1)
    plaka(T, [(-11, 19), (12, 19), (9, 23), (6, 25), (7, 29), (-6, 29), (-5, 25), (-8, 23)], 'demir', 4, 1.6, 1); plaka(T, [(-12, 29), (17, 29), (18, 31), (18, 36), (-12, 36), (-15, 35.4), (-24, 35), (-27, 34.4), (-20, 31.4)], 'demir', 6, 1.8, 2); T.nokta(14, 34, 'gece', 1, 20, 2, 2); cizik(T, (-11, 30), (-11, 35), d=-1)
    T.parla([(-9, 36), (9, 36.4), (14, 38), (9, 38.8), (-9, 38.2)], 'isik', 2, 30); T.parla([(-6, 36.8), (9, 37), (12, 38), (8, 38.2), (-6, 37.8)], 'isik', 4, 31); T.kapsul((-13, 37.2), (-8, 37.2), 1.2, 1.2, 'odun', 32)
    T.kapsul((19, 1), (24, 23), 1.2, 1.1, 'odun', 8); plaka(T, [(19, 22), (28, 20), (29.6, 26), (20.6, 28)], 'demir', 10, 1.4, 2); [T.nokta(x, y, 'isik', t, 40) for x, y, t in ((-3, 42, 3), (6, 43, 2), (12, 41, 4), (1, 46, 1))]; T.lamba(2, 38, 2.6, 'tema'); T.taban = 0; return T
@sus('pota', 'ocak', True)
def _(tm, boy): L = int(np.clip(boy * .34, 16, 96)); T = dev_pota(15, L, 0, 0, 7); T.lamba(0, -L - 14, 3.6, 'tema'); return T   # zincirde asılı, içi kor dolu pota
def dirsek(T, a, r0, r1, R, q0, q1, m, z):   # boru dirseği: merkez a, yay q0 -> q1
    q = [top(a, yon(u, R)) for u in np.linspace(q0, q1, 9)]; [T.kapsul(u, v, r0, r1, m, z) for u, v in zip(q, q[1:])]
@sus('boru', 'ocak')
def _(tm, boy):   # duvardan inen kalın boru, vana çarkı, sızan buhar deliği. 46×92
    T = Ciz(64, 104, kx=26, seed=72); m = 'demir'; T.torna(-6, [(0, 9), (3, 9), (4, 6), (66, 6)], m, 0); dirsek(T, (6, 66), 6, 6, 12, 180, 90, m, 0); T.torna(0, [(0, 6), (10, 6), (11, 9), (15, 9)], m, 0, o=(6, 78), a=0)
    for y in (22, 48): T.torna(-6, [(y, 7.6), (y + 5, 7.6)], m, 1); [T.nokta(-6 + x, y + 2, m, 3, 40) for x in (-5, 0, 4)]
    T.torna(9, [(0, 5), (2, 5), (3, 3.2), (34, 3.2)], m, -4); dirsek(T, (3, 34), 3.2, 3.2, 6, 0, 90, m, -4); T.kapsul((3, 40), (-4, 40), 3.2, 3.2, m, -5)
    T.kapsul((-6, 35), (4, 35), 1.4, 1.4, m, 10); halka(T, (-6, 35), 8, 8, 1.8, 'bez', 12); [T.kapsul((-6, 35), top((-6, 35), yon(a, 7)), .8, .8, 'bez', 11) for a in (45, 135, 225, 315)]; T.elips((-6, 35), 2, 2, 'altin', 14)
    T.parla([(-3, 58), (-1, 56), (-1.6, 61)], 'isik', 3, 30); T.doku(16, m, (2, 4)); T.kenarkir(3, 1.4, 4); T.taban = 0; return T
def kaburgalar(T, x, y, w, h, n, z, m='kemik', kay=-.1):   # yatan göğüs kafesi
    T.kapsul((x - w / 2, y + 1), (x + w / 2, y + 1), 1.6, 1.4, m, z - 4, kay=kay)
    for i in range(n): u = x - w / 2 + (i + .5) * w / n; b = h * math.sin(math.pi * (i + .9) / (n + .8)) ** .6; q = [(u, y), (u - 2.4, y + b * .6), (u, y + b), (u + 3.4, y + b * .8), (u + 4.4, y + b * .4)]; [T.kapsul(a, c, 1.1, .9, m, z + i * .1, kay=kay) for a, c in zip(q, q[1:])]
@sus('kemikyigin', 'ocak')
def _(tm, boy):   # fırına atılmayı bekleyen kemik yığını. 74×40
    T = Ciz(92, 56, kx=46, seed=73); rg = T.rg
    for i in range(34): u = rg.uniform(-1, 1); h = 24 * (1 - abs(u) ** 1.5); x, y = u * 34, rg.uniform(1, max(1.6, h)); a = rg.uniform(-50, 50); L = rg.uniform(5, 9); p, q = top((x, y), yon(a, L)), top((x, y), yon(a, -L)); uzunkemik(T, (p[0], max(1.4, p[1])), (q[0], max(1.4, q[1])), 1.3, i * .3, 'kemik', -.3 + i * .008)
    kaburgalar(T, 12, 15, 24, 15, 6, 14, kay=-.12); kafa(T, -20, 9, .9, 14, -.1, z=20); kafa(T, -4, 27, 1., -8, 0, -.2, z=24); kafa(T, 25, 8, .85, -18, -.14, z=22, yon_=-1); T.kapsul((-12, 24), (-26, 33), 1.8, 1, 'kemik', 13); T.kapsul((-26, 33), (-31, 40), 1, .5, 'kemik', 13); T.taban = 0; return T
@sus('koruk', 'ocak')
def _(tm, boy):   # tahta sehpada deri körük, demir ağız. 66×46
    T = Ciz(84, 60, kx=40, seed=74); [T.kapsul(a, b, 1.9, 1.7, 'odun', z) for a, b, z in (((-22, 0), (-14, 24), -3), ((-6, 0), (-14, 24), 2), ((12, 0), (15, 22), -3), ((24, 0), (16, 22), 2))]; T.kapsul((-20, 7), (22, 6), 1.3, 1.3, 'odun', 0)
    f = lambda u: (16 - 17 * u ** 1.4) if u < .9 else 2.4; y0 = 26
    for i in range(6): a, b = i / 6., (i + 1) / 6.; x0, x1 = -25 + 44 * a, -25 + 44 * b; T.cokgen([(x0, y0 - f(a) * .55), ((x0 + x1) / 2, y0 - f((a + b) / 2) * .72), (x1, y0 - f(b) * .55), (x1, y0 + f(b) * .85), ((x0 + x1) / 2, y0 + f((a + b) / 2) * 1.06), (x0, y0 + f(a) * .85)], 'bez', 1, 2 + i * .1); g = T.grup - 1; leke(T, [((x0 + x1) / 2, y0 - 20), (x1, y0 - 20), (x1, y0 + 20), ((x0 + x1) / 2, y0 + 20)], 1, g); cizik(T, (x0 + .5, y0 - 16), (x0 + .5, y0 + 18), d=-1, g=g)
    plaka(T, [(-28, 38), (18, 27.6), (20, 29.6), (-28, 41.6)], 'odun', 8, 1.2, 2); plaka(T, [(-28, 15), (18, 23), (19, 21), (-28, 11.6)], 'odun', 8, 1.2, 1); T.kapsul((-26, 41), (-34, 45), 1.5, 1.3, 'odun', 9); [T.nokta(-24 + i * 7, 37.6 - i * 1.6, 'altin', 3, 40) for i in range(6)]
    T.torna(0, [(0, 3.6), (4, 3), (12, 2), (15, 2.6)], 'demir', 10, o=(18, 25), a=-4); T.taban = 0; return T
@sus('kazan', 'ocak')
def _(tm, boy):   # üç ayaklı kazan, altında kor, içinde kaynayan eriyik. 50×48
    T = Ciz(66, 66, seed=75); [T.kapsul((x, 14), (x * 1.24, 0), 2, 1.5, 'demir', z) for x, z in ((-14, 6), (14, 6), (0, -8))]
    for x, w, t in ((-9, 10, 1), (1, 13, 1), (10, 9, 1)): kaya_(T, x, -1, w, 6, 'tas', t, w % 6, z=9)
    for x, b in ((-10, 8), (-4, 10), (3, 9), (9, 7)): T.alev(x, 3, b, 8 + b * .1, (x % 3) - 1)
    T.torna(0, [(10, 6), (12, 12), (16, 17), (24, 19.6), (30, 18.6), (34, 16.6), (35, 19), (38, 19.4)], 'demir', 0); T.torna(0, [(20, 19.4), (22.6, 20)], 'demir', 1); [halka(T, (x, 29), 3.6, 4.6, 1.4, 'demir', 20) for x in (-19.4, 19.4)]; kafa(T, 0, 26, .62, 0, -.42, z=20)
    e = lambda k, dy=0: [(math.cos(a) * 17.6 * k, 38 + dy + math.sin(a) * 3.4 * k) for a in np.linspace(0, 2 * math.pi, 22)]; T.parla(e(1), 'sivi', 2, 60); T.parla(e(.86), 'sivi', 4, 61); [T.parla([(x + math.cos(a) * r, 39.6 + h + math.sin(a) * r) for a in np.linspace(0, 6.3, 9)], 'sivi', t, 62) for x, h, r, t in ((-8, 0, 2.4, 5), (4, .6, 3, 5), (4.6, 1.2, 1.4, 6), (11, 0, 1.6, 5))]; T.lamba(0, 36, 4., 'tema'); T.taban = 0; return T
@sus('korkuluk', 'ocak')
def _(tm, boy):   # 3 karoluk demir korkuluk, babaları kafatası; yan yana birleşir. 48×32
    T = Ciz(62, 44, seed=76); [T.kut(-24, y, 48, h, 'demir', 1, 2) or cizik(T, (-24, y + h - .6), (24, y + h - .6), d=1) for y, h in ((5, 2), (22, 3))]
    for i, x in enumerate(range(-18, 24, 6)): e = 1.4 if i == 4 else 0; T.kapsul((x, 6), (x + e, 22), 1, 1, 'demir', 3); T.elips((x + e * .5, 14), 1.8, 2.2, 'demir', 4)
    for x in (-23.5, 23.5): kutu(T, x - 2.4, 0, x + 2.4, 25, 'demir', 6); kutu(T, x - 3.4, 0, x + 3.4, 3, 'demir', 7); kafa(T, x - .4, 28.6, .56, 0, -.12, None, z=8)
    T.taban = 0; return T
def kafes_govde(T, x, y, w, h, kemik_=1, z=0.):   # çubuklu kafes, içinde iskelet: y = tepe
    r = w / 2.; [T.kapsul((x + u * r, y - h), (x + u * r, y - h * .24), 1, 1, 'demir', z + (6 if abs(u) < .9 else 4)) for u in (-1, -.5, 0, .5, 1)]; [T.kapsul((x + u * r, y - h * .24), (x + u * 2, y - 2), 1, 1, 'demir', z + 5) for u in (-1, -.5, 0, .5, 1)]
    for v, k in ((-h, 1.5), (-h * .62, 1.), (-h * .24, 1.3)): T.kapsul((x - r - .4, y + v), (x + r + .4, y + v), k, k, 'demir', z + 7)
    T.elips((x, y - 1), 2.4, 2, 'demir', z + 8)
    if kemik_: k = z - 2; kafa(T, x + 1, y - h * .42, .74, 24, -.08, z=k); T.kapsul((x - .5, y - h * .52), (x - 1.6, y - h * .82), 1.2, 1.2, 'kemik', k - 2, kay=-.15); [T.kapsul((x - 1 - i * .2, y - h * (.56 + i * .07)), (x + 3.4 - i * .4, y - h * (.6 + i * .07)), .7, .6, 'kemik', k - 1, kay=-.15) for i in range(3)]; uzunkemik(T, (x - 2, y - h * .84), (x + r * .9, y - h * .72), 1, k, 'kemik', -.1); T.kapsul((x + r * .9, y - h * .72), (x + r * .7, y - h - 7), .9, .8, 'kemik', z + 9, kay=-.1); T.kapsul((x + 3, y - h * .58), (x + r + 3, y - h * .7), .8, .7, 'kemik', z + 9, kay=-.1)
@sus('kafes', 'ocak ucurum', True)
def _(tm, boy):   # zincirde asılı kafes, içinde kemikler. 30×(46 + zincir)
    L = int(np.clip(boy * .3, 12, 104)); T = Ciz(48, L + 66, ky=L + 62, seed=77); T.kapsul((-3, -1), (3, -1), 1.6, 1.6, 'demir', 3); zincir(T, [(0, -2), (0, -L)], 'demir', 0, 2.2, 4.2, kay=-.1); kafes_govde(T, 0, -L, 23, 42); tm == 'ucurum' and karga_(T, -5, -L - 9, 30, -1); T.kenarkir(2, 1.2); return T
@sus('iskele', 'ocak')
def _(tm, boy):   # iki katlı ahşap iskele, merdiven, asılı kova. 84×88; üstüne çıkılmaz: tahtaları sönük
    T = Ciz(104, 100, seed=78)
    for x in (-36, 2, 36): tahta(T, (x, 0), (x + T.rg.uniform(-1, 1), 82 if x else 88), 3.6, z=2, damar=3)
    for a, b in (((-36, 4), (2, 36)), ((2, 4), (-36, 36)), ((2, 42), (36, 72)), ((36, 42), (2, 72))): tahta(T, a, b, 2.4, z=-3, kay=-.12, damar=1)
    for y in (39, 75): tahta(T, (-41, y), (41, y + .6), 3.4, z=4, kay=-.06, damar=5); T.kapsul((-40, y - 3.4), (40, y - 3), 1, 1, 'odun', 3, kay=-.2)
    for x in (12, 21): tahta(T, (x, 0), (x + 4, 46), 1.8, z=8, damar=1)
    for i in range(6): T.kapsul((12.6 + i * .6, 5 + i * 7), (21.8 + i * .6, 5 + i * 7), .9, .9, 'odun', 9)
    for x, y in ((-36, 39), (2, 39), (36, 39), (-36, 75), (2, 75), (36, 75)): T.kapsul((x - 2.4, y - 3), (x + 2.6, y + 2), .9, .9, 'bitki', 12); T.kapsul((x - 2.4, y + 2), (x + 2.6, y - 3), .9, .9, 'bitki', 12)
    ip(T, (-20, 73), (-20, 58), .7, 'bitki', 5); T.torna(-20, [(48, 4), (56, 5.2), (58, 5.2)], 'demir', 6); halka(T, (-20, 57.6), 5, 5, 1, 'demir', 4); kafa(T, 26, 81.6, .7, 0, -.15, None, z=8); T.kenarkir(5, 1.4, 6); T.taban = 0; return T
# ----- avlu
def buzcuk(T, x, y, h, z=40):   # tek buz sarkıtı: üç, iki, bir piksel
    h = max(3, int(round(h)))
    for i in range(h): w = 3 if i < h * .34 else 2 if i < h * .68 else 1; T.nokta(x - (w > 2), y - i - 1, 'buz', 2, z, w); T.nokta(x + (w > 1), y - i - 1, 'buz', 3 if i < h - 1 else 4, z + .1)
def sacak(T, x0, x1, y, b, z=40, yog=.7):   # üst parçanın altından sarkan ince buzlar
    x = x0
    while x < x1:
        if T.rg.rand() < yog: buzcuk(T, x, y, T.rg.uniform(.35, 1) * b, z)
        x += T.rg.uniform(2.6, 5.4)
def donmus_su(T, x, y0, y1, r, z, kop=0.):   # dökülürken donmuş su sütunu: ortada incelir, dibe yığılır; kop > 0: ortası kopuk
    h = y0 - y1; p = [(0, 1.), (.12, .8), (.4, .5), (.62, .46), (.84, .8), (1, 1.7)]
    for i in range(int(h)):
        u = i / h
        if kop and abs(u - .6) < kop: continue
        w = r * np.interp(u, *zip(*p)) * (1 if not kop else min(1, abs(u - .6) / .3 + .16)); n = max(1, int(round(2 * w))); X = x + math.sin(i * .5 + x) * .35 - w
        for j in range(n): c = (j + .5) / n; T.nokta(X + j, y0 - i, 'buz', 1 if c < .26 else 3 if .5 < c < .8 else 2, z)
@sus('cesme', 'avlu')
def _(tm, boy):   # donmuş iki katlı çeşme: yalak, topaç gövde, üst tas, taşarken donmuş su. 84×74
    T = Ciz(106, 90, seed=80); T.torna(0, [(0, 41), (3, 41), (4, 37), (13, 37), (14, 41), (18, 41)], 'tas', 0, -.04); g = T.grup - 1; [cizik(T, (x, 4), (x, 13), d=-1, g=g) or cizik(T, (x + 1, 4), (x + 1, 13), d=1, g=g) for x in (-31, -20, -7, 7, 20, 31)]
    e = [(math.cos(a) * 37, 17.4 + math.sin(a) * 3.2) for a in np.linspace(0, 2 * math.pi, 26)]; T.cokgen(e, 'buz', 1, 45); T.cokgen([(u * .9 + 2, 17.4 + (v - 17.4) * .55) for u, v in e], 'buz', 2, 45.5)
    T.torna(0, [(17, 9), (21, 9), (22, 5), (27, 4.4), (33, 7), (38, 5), (41, 5), (43, 10), (46, 18), (49, 22), (50, 24), (53, 24)], 'tas', 46, -.02); g = T.grup - 1; [cizik(T, (x * .5, 43), (x, 49), d=-1, g=g) for x in (-15, -5, 5, 15)]; T.torna(0, [(53, 5), (55, 4), (58, 3), (61, 5.6), (66, 5), (71, 1.6), (73, .8)], 'tas', 40)
    for x, y0, r, k in ((-22, 52, 2.6, 0), (-14, 49, 1.9, .16), (12, 48, 1.8, .2), (21, 52, 3, 0)): donmus_su(T, x, y0, 17, r, 74, k)
    for x, h in ((-18, 7), (-9, 5), (-4, 8), (5, 6), (16, 9), (24, 6)): buzcuk(T, x, 50 - max(0, 14 - abs(x)) * .3, h, 90)
    sacak(T, -39, 40, 14, 8, 60, .42); T.sil([(33, 19), (43, 20), (42, 12), (38, 14), (36, 12.6)]); T.catlak(24, 13, -70, 12); T.kenarkir(4, 1.6, 4); T.taban = 0; return ortule(T, tm, kal=2)
def zirhli(T, y, s=1., z=0., m='tas'):   # iki eliyle kılıcına dayanan şövalye heykeli: 54·s piksel; y = kaide üstü
    f = lambda u, v: (u * s, y + v * s); T.serit([f(0, 38), f(0, 20), f(0, 0)], [21 * s, 25 * s, 28 * s], m, z - 6, (0, 1, 0, 0, 1, 0, 0, 1, 0)); T.cokgen([f(-12, 0), f(-6, 0), f(-8, 4)], m, 0, z - 5)
    for k in (-1, 1): T.kapsul(f(k * 4.4, 20), f(k * 5, 11), 3.6 * s, 3 * s, m, z + 1); T.kapsul(f(k * 5, 10), f(k * 5.4, 2), 3 * s, 2.5 * s, m, z + 2); T.elips(f(k * 5, 10.6), 2.9 * s, 2.7 * s, m, z + 4); T.elips(f(k * 6.4, 1.3), 4 * s, 1.9 * s, m, z + 4)
    T.cokgen([f(-8, 26), f(8, 26), f(10, 15), f(6, 12.4), f(3.4, 15), f(0, 12), f(-3.4, 15), f(-6, 12.4), f(-10, 15)], m, 1, z + 5); [cizik(T, f(u * .8, 25), f(u, 14.6), d=d) for u, d in ((-5, -1), (0, -1), (5, -1), (6.4, 1))]
    T.torna(0, [(y + 24 * s, 7.6 * s), (y + 26 * s, 7.4 * s), (y + 32 * s, 9.6 * s), (y + 38 * s, 9 * s), (y + 41 * s, 5 * s)], m, z + 6); cizik(T, f(0, 27), f(0, 38), d=1); T.kapsul(f(-7.6, 25), f(7.6, 25), 1.3 * s, 1.3 * s, m, z + 14)
    for k in (-1, 1): T.kapsul(f(k * 11, 35), f(k * 10.4, 27), 2.9 * s, 2.5 * s, m, z + 7); T.kapsul(f(k * 10.4, 27), f(k * 2.4, 23.4), 2.5 * s, 2.1 * s, m, z + 18); T.elips(f(k * 11, 37), 5 * s, 4.3 * s, m, z + 12); T.elips(f(k * 10.6, 39), 3.8 * s, 2.6 * s, m, z + 13)
    plaka(T, [f(-2.3, 19), f(2.3, 19), f(1.9, 3), f(0, -.4), f(-1.9, 3)], m, z + 20, 1.2, 2); T.kapsul(f(-6.6, 19.4), f(6.6, 19.4), 1.4 * s, 1.4 * s, m, z + 21); T.kapsul(f(0, 19), f(0, 26), 1.4 * s, 1.4 * s, m, z + 20); T.elips(f(0, 23), 3.7 * s, 2.7 * s, m, z + 22); T.elips(f(0, 27.4), 2 * s, 2 * s, m, z + 22)
    T.torna(0, [(y + 40 * s, 4.8 * s), (y + 42 * s, 5.6 * s), (y + 48 * s, 5.8 * s), (y + 51.6 * s, 4.4 * s), (y + 53.4 * s, 1.4 * s)], m, z + 16); g = T.grup - 1; T.cokgen([f(-3.6, 46), f(4.6, 46), f(4.6, 47.6), f(-3.6, 47.6)], 'gece', 1, z + 30); cizik(T, f(.6, 41.6), f(.6, 45), d=-1, g=g); [T.nokta(*f(u, v), 'gece', 1, z + 31) for u, v in ((-2.4, 43.4), (3, 43.4), (-2.4, 41.6), (3, 41.6))]
@sus('heykel', 'avlu')
def _(tm, boy):   # nöbette donmuş taş şövalye, omuzlarında kar, kılıcında buz. 44×72
    T = Ciz(62, 90, seed=81); kaide(T, 32, 15); plaka(T, [(-10, 4.6), (10, 4.6), (10, 11), (-10, 11)], 'tas', 1, 1, 0); [cizik(T, (-7, u), (6 - (u % 3), u), d=-1) for u in (6.4, 9)]; zirhli(T, 15, 1.); sacak(T, -13, -8, 40, 8, 60, .9); sacak(T, 9, 13, 40, 7, 60, .9); sacak(T, -18, 18, 11.4, 6, 40, .4); T.catlak(8, 34, -80, 16); T.kenarkir(4, 1.5, 6); T.taban = 0; return ortule(T, tm, kal=2)
@sus('cankirik', 'avlu')
def _(tm, boy):   # kuleden düşüp yarılmış tunç çan, yarısı kara gömülü. 60×44
    T = Ciz(86, 62, kx=44, seed=82); o, a = (-20, 25), -14; R = yerel(o, a, 1.); P = [(-7, 3), (-4, 7), (-1, 11), (4, 13.4), (16, 15), (26, 18.4), (33, 23), (36, 24)]; T.torna(0, P, 'altin', 0, -.08, o=o, a=a); g = T.grup - 1
    for x, r in ((5, 13.8), (24, 18), (30, 21.4)): q = [R(x + 2.6 * math.cos(v), r * math.sin(v)) for v in np.linspace(-1.5, 1.5, 9)]; cizik(T, *q, d=-1, g=g); cizik(T, *[(u + 1, w) for u, w in q], d=1, g=g)
    e = lambda k, m, t, z, d=0: T.cokgen([R(36 + d + 7.6 * k * math.cos(v), 24 * k * math.sin(v)) for v in np.linspace(0, 2 * math.pi, 30)], m, t, z); e(1, 'altin', 2, 30); e(.9, 'altin', 1, 31); e(.82, 'gece', 1, 32); e(.6, 'gece', 0, 33, -1)
    T.kapsul(R(28, 4), R(40, -9), 1.8, 2, 'demir', 40); T.elips(R(42, -11), 4.6, 4.4, 'demir', 41); halka(T, R(-9, 0), 4, 5, 1.8, 'demir', 6, a)
    q = [R(39, 14), R(30, 13), R(27, 8), R(18, 9), R(14, 5), R(6, 6)]; T.cokgen([*q, R(17, 6), R(26, 4), R(30, 8), R(40, 6)], 'gece', 0, 60); cizik(T, *[(u, v - 1.4) for u, v in q[1:]], d=1, g=g); T.sil([R(41, 14), R(35, 12), R(34, 8), R(41, 6)])
    [kaya_(T, x, -1, w, h, 'altin', 1, v, z=50) for x, w, h, v in ((34, 9, 6, 2), (-34, 7, 5, 4))]; [T.elips((x, -1), rx, ry, 'ortu', 62, kay=.1) for x, rx, ry in ((-24, 14, 8), (-6, 16, 6), (12, 15, 9), (28, 11, 5))]; [buzcuk(T, *R(37 + d, 23 - d * .3), h, 70) for d, h in ((-6, 6), (-2, 9), (2, 5))]; T.taban = 0; return ortule(T, tm, kal=3, esik=7)
@sus('bank', 'avlu')
def _(tm, boy):   # aslan ayaklı taş sıra, ucu kırık; üstünde unutulmuş miğfer. 48×26
    T = Ciz(64, 38, seed=83); plaka(T, [(-24, 12), (22, 12), (25, 14), (23, 17.4), (-24, 17.4)], 'tas', 6, 1.4, 1); kutu(T, -22, 9.4, 20, 12, 'tas', 3)
    for x in (-16, 14): plaka(T, [(x - 5, 0), (x + 5, 0), (x + 5, 2.6), (x + 2.6, 4), (x + 4.4, 10), (x - 4.4, 10), (x - 2.6, 4), (x - 5, 2.6)], 'tas', 2, 1.4, 1)
    T.torna(-9, [(17.4, 4.8), (19, 5.4), (23, 5.2), (25.6, 3.4), (26.8, 1)], 'demir', 10); T.nokta(-11, 20.6, 'gece', 1, 40, 6, 1); T.nokta(-8, 18.4, 'gece', 1, 40, 1, 2); T.catlak(6, 17, -70, 7); sacak(T, -22, 21, 9.6, 6, 30, .6); T.taban = 0; return ortule(T, tm, kal=2)
@sus('karyigin', 'avlu')
def _(tm, boy):   # küreklenmiş kar yığını: saplı kürek, içinden çıkan eldivenli el. 62×38
    T = Ciz(84, 56, kx=42, seed=84); tahta(T, (13, 6), (20, 40), 2.6, z=-2, damar=1); T.kapsul((17, 41), (23.6, 39.6), 1.5, 1.5, 'odun', -1)
    for x, y, rx, ry, z in ((-16, -2, 17, 12, 0), (4, -2, 22, 19, -3), (22, -3, 13, 9, 1), (-4, -4, 30, 11, 3)): T.elips((x, y), rx, ry, 'ortu', z, kay=-.02)
    [leke(T, p, -1, T.grup - 4) for p in ([(-34, 0), (-24, 9), (-10, 5), (-14, 0)], [(-14, 14), (-6, 16), (-2, 9), (-10, 7)], [(8, 3), (20, 6), (32, 0), (10, 0)])]
    T.kapsul((-17, 7), (-21, 17), 2, 1.7, 'demir', 16); T.kapsul((-21.6, 15), (-19.6, 15.8), 2.4, 2.4, 'demir', 17); [T.kapsul((-21, 17), top((-21, 17), yon(a, L)), 1, .8, 'demir', 18) for a, L in ((150, 5), (120, 6.4), (92, 6), (64, 4.6))]
    T.sil([(21, 9.6), (30, 10), (36, 3), (31, 3.4), (28, 6.4), (23, 6.4)]); [cizik(T, (x, y), (x + L, y + d_), d=1) for x, y, L, d_ in ((-2, 15, 5, 1), (-24, 6, 6, 1), (6, 9, 6, -2), (-10, 5, 7, -1))]; T.taban = 0; return T
@sus('bayrak', 'avlu', True)
def _(tm, boy):   # donmuş, dibinden buz sarkan sancak. 34 × 40…120
    b = int(np.clip(boy * .62, 40, 120)); T = Ciz(46, b + 18, ky=b + 14, seed=85); rg = T.rg; X, Y = T.X, -T.Y; w = 13 + np.sin(Y / 16.) * .5; f = X / w; ph = f * 5.4 + np.sin(Y / 24.) * .5; q = np.sin(ph) + .3 * np.sin(ph * 2.2 + Y / 30.); dip = b - 4 - 13 * np.abs(np.sin((np.arange(T.w) - T.kx) / 13. * math.pi * .5 + math.pi / 2)) - 7 * gurultu(1, T.w, 6, 5)[0]
    ic = (np.abs(f) <= 1) & (Y >= 2) & (Y <= dip[None]); T._yaz(ic, np.zeros_like(X), 'bez', np.where(q > .8, 3, np.where(q > .1, 2, np.where(q > -.8, 1, 0)))); T.grup += 1; k = ic & (np.abs(f) > .74) & (np.abs(f) < .88); T.m[k] = N['altin']; T.t[k] = np.where(q > 0, 2, 1)[k]
    y = -min(b * .42, 34); s = [(0, y + 9), (7, y + 3), (6, y - 7), (0, y - 12), (-6, y - 7), (-7, y + 3)]; T.cokgen(s, 'altin', 1, 3); T.cokgen([(u * .74, y + (v - y) * .74) for u, v in s], 'bez', 0, 4); kafa(T, -1, y, .72, 0, -.1, None, z=6)   # arma: kalkan içinde kafatası
    for x, v, h, g in ((-6, .66, 15, 4), (7, .54, 11, 3)): u = -v * b; T.sil([(x - g / 2, u), (x, u + h * .3), (x + g / 2, u - h * .1), (x, u - h * .7)])
    T.kapsul((-16, -1.8), (16, -1.8), 1.6, 1.6, 'demir', 8); [T.elips((x, -1.8), 2.4, 2.4, 'demir', 9) for x in (-16.4, 16.4)]
    for c in range(4, T.w - 4, 4):
        y_ = np.where(T.m[:, c] >= 0)[0]
        if len(y_) and rg.rand() < .8: buzcuk(T, c - T.kx, T.h - T.ky - y_[-1] + 1, rg.uniform(4, 10), 20)
    T.son = kaplama('ortu', kal=1, ust=1, t=(5, 4, 3), esik=6); return T
@sus('donmus', 'avlu')
def _(tm, boy):   # buz kütlesinin içinde donmuş nöbetçi: miğfer, kalkan, mızrak. 50×68
    T = Ciz(72, 84, seed=86); K = [(-23, 0), (-25, 14), (-20, 34), (-21, 50), (-11, 62), (2, 67), (14, 61), (18, 45), (23, 30), (22, 12), (25, 0)]; T.cokgen(K, 'buz', 0, 0); T.cokgen([(-19, 0), (-20, 14), (-15, 34), (-15, 49), (-8, 58), (1, 62), (10, 57), (13, 44), (18, 29), (17, 12), (19, 0)], 'buz', 1, .1); cizik(T, (-19, 1), (-20, 14), (-15, 34), (-15, 49), (-8, 58), (1, 62), (10, 57), (13, 44), (18, 29), (17, 12), (19, 1), d=1)
    G = lambda a, b, r0, r1, t=0: T.cokgen([top(a, yon(aci(a, b) + 90, r0)), top(b, yon(aci(a, b) + 90, r1)), top(b, yon(aci(a, b) - 90, r1)), top(a, yon(aci(a, b) - 90, r0))], 'buz', t, 1.); k = lambda p, t=0, z=1.: T.cokgen(p, 'buz', t, z)
    k([(-14, 4), (-14, 34), (-10, 52), (0, 57), (9, 51), (13, 34), (14, 6)], 2, .5)   # arkadan vuran solgun ışık: silüet okunur
    k([(-5, 37), (5, 37), (6, 28), (5, 21), (7, 14), (-7, 14), (-5, 21), (-6, 28)]); G((-3.4, 16), (-4.4, 1), 2.5, 2); G((3.6, 16), (5, 1), 2.5, 2); G((4, 36), (10, 29), 2.2, 1.8); G((10, 29), (11.6, 34), 1.8, 1.8); G((12.4, 2), (10.8, 50), .9, .9); k([(8.6, 49), (13, 49.4), (10.6, 57)]); T.elips((0, 42), 3.8, 4.8, 'buz', 1, 0, -.9); k([(-7.4, 43.4), (7.4, 43.4), (4.4, 46.4), (3, 49.6), (0, 51), (-3, 49.6), (-4.4, 46.4)]); k([(-14, 34), (-4, 34), (-4, 24), (-9, 16), (-14, 24)]); k([(-12.4, 32), (-5.6, 32), (-5.6, 24.6), (-9, 19), (-12.4, 24.6)], 1, 1.1); [T.nokta(x, 41, 'buz', 5, 2) for x in (-1, 2)]
    for p, t in (([(17, 6), (22, 12), (23, 28), (18, 43), (17, 29)], 1), ([(2, 67), (14, 61), (17, 50), (10, 57), (1, 62)], 2), ([(-11, 62), (2, 67), (1, 62), (-8, 58)], 1)): T.cokgen(p, 'buz', t, 3)
    cizgi(T, (21.4, 4), (21.4, 14), (22, 29), (17.4, 44), m='buz', t=3, z=4); [cizgi(T, a, b, m='buz', t=3, z=4) for a, b in (((-9, 7), (1, 21)), ((-6, 6), (-1, 13)), ((3, 44), (9, 53)))]
    T.catlak(-15, 50, -60, 12, 1); T.catlak(17, 24, 200, 8, 1); [T.elips((x, -1), rx, ry, 'ortu', 6, kay=.1) for x, rx, ry in ((-20, 11, 6), (15, 14, 7), (-4, 12, 4))]; T.taban = 0; return ortule(T, tm, kal=3)
# ----- saray
def cerceve(T, x0, y0, x1, y1, k=4, z=6, m='altin'):   # oymalı yaldız çerçeve: dış pah, iç çizgi, köşe rozetleri
    for a, b, c, d in ((x0, y0, x1, y0 + k), (x0, y1 - k, x1, y1), (x0, y0, x0 + k, y1), (x1 - k, y0, x1, y1)): kutu(T, a, b, c, d, m, z, 1, 1.3, -.06)
    [T.elips((x, y), k * .72, k * .72, m, z + 5) for x in (x0 + k / 2, x1 - k / 2) for y in (y0 + k / 2, y1 - k / 2)]; [T.elips((x, y), 2.4, 1.7, m, z + 5) for x, y in (((x0 + x1) / 2, y0 + 1.6), ((x0 + x1) / 2, y1 - 1))]
@sus('tablo', 'saray')
def _(tm, boy):   # yüzü kazınmış hükümdar portresi, yaldız çerçeve; duvara asılır. 42×54
    T = Ciz(58, 72, seed=101); kutu(T, -17, 5, 17, 50, 'gece', -6, 0, 0); X, Y = T.X, T.Y; k = (np.abs(X) < 17) & (Y > 5) & (Y < 50); d = np.hypot(X - 2, (Y - 32) * .8); T._yaz(k, np.full_like(X, -5.), 'duvar', np.where(d < 13, 3, np.where(d < 19, 2, 1))); T.grup += 1
    T.cokgen([(-15, 5), (-14, 16), (-7, 21.6), (7, 21.6), (14, 16), (15, 5)], 'bez', 1, 0); T.cokgen([(-15, 5), (-14, 16), (-7, 21.6), (-8, 5)], 'bez', 0, 1); [cizik(T, a, b, d=d_) for a, b, d_ in (((8, 20), (10, 6), 1), ((-3, 20), (-4, 6), -1), ((3, 20), (4, 6), -1))]; T.elips((0, 21), 8, 2.8, 'kemik', 4, kay=-.14); [T.nokta(x, 20, 'gece', 1, 6) for x in (-5, -2, 2, 5)]; [T.kapsul((-8 + i * 2.7, 18 - 4.6 * math.sin(i * .52 + .02)), (-5.4 + i * 2.7, 18 - 4.6 * math.sin(i * .52 + .54)), .8, .8, 'altin', 5) for i in range(6)]; T.elips((0, 12.4), 1.8, 1.8, 'altin', 6)
    T.cokgen([(-6, 36), (6, 36), (6.4, 30), (5, 25.6), (2, 23), (-2, 23), (-5, 25.6), (-6.4, 30)], 'kemik', 1, 8); T.cokgen([(6, 36), (6.4, 30), (5, 25.6), (2, 23), (3, 28), (4, 33)], 'kemik', 2, 8.1); T.cokgen([(-6, 36), (-6.4, 30), (-5, 25.6), (-4, 30), (-4.4, 34)], 'kemik', 0, 8.1); T.cokgen([(-6.4, 30), (-4, 27.6), (0, 28.6), (4, 27.6), (6.4, 30), (4, 22), (0, 17.6), (-4, 22)], 'odun', 1, 9); T.nokta(-2, 26, 'gece', 1, 30, 4, 1); [T.nokta(x, 31, 'gece', 1, 30, 3, 2) for x in (-5, 2)]; [T.nokta(x, 31, 'isik', 2, 31) for x in (-3, 4)]; T.nokta(0, 29, 'kemik', 2, 30, 1, 3)
    T.cokgen([(-7, 35), (7, 35), (8, 43), (4, 39), (0, 45), (-4, 39), (-8, 43)], 'altin', 2, 12); T.kapsul((-6.6, 35.4), (6.6, 35.4), 1, 1, 'altin', 13); [T.nokta(x, 35, 'cam', 4, 40) for x in (-4, 0, 4)]; T.parla([(9, 41), (3, 33), (-1, 27), (-7, 20)], 'gece', 1, 50, True)
    T.sil([(9, 5), (15, 5), (15, 13), (12, 10)]); T.cokgen([(9, 5), (15, 5), (15, 13), (12, 10)], 'gece', 1, 0); T.cokgen([(8.4, 5.4), (12, 10.4), (9.4, 9)], 'kemik', 0, 2); cerceve(T, -21, 1, 21, 54, 4.4); T.taban = 0; return T
@sus('heykel', 'saray')
def _(tm, boy):   # taçlı mermer hükümdar, göğsünde kum saati; yaldız kaide. 42×76
    T = Ciz(60, 92, seed=102); kaide(T, 30, 16); [kutu(T, -w, y, w, y + 1.4, 'altin', 6, 1, .6) for y, w in ((3, 18.6), (13, 17.6))]; T.elips((0, 8.4), 3.4, 3, 'altin', 8); ayakta(T, 16, z=0, gen=(13, 13, 16, 21), h=33); T.serit([(-9, 48), (-12, 32), (-14, 16)], [5, 7, 9], 'tas', -3, (0, 0, 1)); T.serit([(9, 48), (12, 32), (14, 16)], [5, 7, 9], 'tas', -3, (1, 2, 1))
    for k in (-1, 1): T.elips((k * 7.6, 47), 4.4, 3.8, 'tas', 6); T.kapsul((k * 8.6, 46), (k * 10, 37), 2.9, 2.6, 'tas', 6); T.kapsul((k * 10, 37), (k * 3, 33.6), 2.6, 2, 'tas', 9)
    T.kapsul((-3, 42), (3, 42), 1, 1, 'altin', 16); T.kapsul((-3, 32.6), (3, 32.6), 1, 1, 'altin', 16); T.cokgen([(-2.6, 41.4), (2.6, 41.4), (.5, 37.4), (2.6, 33.4), (-2.6, 33.4), (-.5, 37.4)], 'cam', 2, 15); T.parla([(-1.6, 35), (1.6, 35), (2.2, 33.6), (-2.2, 33.6)], 'altin', 3, 17); T.nokta(0, 37, 'altin', 3, 18)
    T.kapsul((0, 48), (0, 52), 2.6, 2.4, 'tas', 4); T.elips((0, 57), 5, 6.4, 'tas', 8, kay=.04); T.cokgen([(-5.6, 60), (-6, 52), (-7.6, 46), (-4, 48), (-3.6, 56)], 'tas', 0, 7); T.cokgen([(5.4, 60), (6, 52), (7.6, 46), (4.4, 48), (3.8, 56)], 'tas', 1, 7); [T.nokta(x, 56, 'gece', 1, 40, 2, 1) for x in (-3, 1)]; cizik(T, (0, 56), (.6, 54), d=-1); T.nokta(-1, 52, 'gece', 2, 40, 3, 1)
    T.cokgen([(-6, 61), (6, 61), (7, 68), (3.6, 64.6), (0, 70), (-3.6, 64.6), (-7, 68)], 'altin', 1, 14); T.kapsul((-5.6, 61.4), (5.6, 61.4), 1.2, 1.2, 'altin', 16); T.nokta(0, 64, 'cam', 4, 40, 1, 2); T.catlak(6, 40, -100, 20); T.catlak(-8, 28, -70, 10); T.kenarkir(3, 1.4, 8); T.taban = 0; return T
@sus('ayna', 'saray')
def _(tm, boy):   # ayaklı oval ayna: çatlak camda oyuncuya benzemeyen bir gölge. 36×70
    T = Ciz(54, 84, seed=103); A = 'altin'; [T.kapsul(a, b, 1.8, 1.5, A, 2) for a, b in (((-3, 10), (-13, 1.4)), ((3, 10), (13, 1.4)))]; [T.elips((x, 1.8), 2.4, 1.8, A, 3) for x in (-14, 14)]; T.torna(0, [(4, 2.4), (8, 4), (11, 2.6), (15, 3)], A, 4); c = (0, 40); T.elips(c, 16.6, 27, A, 0); T.elips(c, 13.4, 23.6, A, 1, kay=-.2)
    M = (T.X / 12.6) ** 2 + ((T.Y - 40) / 22.6) ** 2 <= 1; d = T.X * .8 + (T.Y - 40); T._yaz(M, np.full_like(T.X, 50.), 'cam', np.where((np.abs(d - 9) < 3) | (np.abs(d - 15) < 1), 2, np.where(T.Y > 46, 1, 0))); T.grup += 1; F = ((np.hypot(T.X * 1.1, T.Y - 44) < 5.6) | ((np.abs(T.X) < np.interp(T.Y, (16, 38, 42), (10, 7.4, 4))) & (T.Y < 42))) & M; T.m[F] = N['gece']; T.t[F] = 1; T.nokta(-3, 44, 'cam', 6, 60, 2, 1); T.nokta(1, 44, 'cam', 6, 60, 2, 1)
    q = [(7, 58), (4, 51), (7, 46), (3, 39), (5, 32)]; T.parla(q, 'cam', 3, 61, True); T.parla([(4, 51), (-3, 53), (-8, 51)], 'cam', 3, 61, True); T.parla([(3, 39), (-4, 36), (-9, 37)], 'cam', 3, 61, True); T.parla([(7, 46), (11, 44)], 'cam', 3, 61, True); T.sil([(10.4, 28), (6, 26), (9, 22.6)]); T.cokgen([(10.4, 28), (6, 26), (9, 22.6)], 'gece', 1, 40)
    kafa(T, 0, 67.6, .7, 0, -.02, None, z=60); [T.serit([(k * 4, 66), (k * 9, 65.4), (k * 14, 60)], [3.4, 3, 1], A, 20, (1, 2)) for k in (-1, 1)]; [T.elips((k * 16.4, 40), 2.2, 3, A, 20) for k in (-1, 1)]; [T.elips((x, y), 1.6, 1.6, A, 22) for x, y in ((-12, 22), (12, 22), (0, 13.6))]; T.taban = 0; return T
@sus('vazo', 'saray')
def _(tm, boy):   # yaldız ağızlı vazo, solmuş güller, dökülmüş yapraklar. 34×54
    T = Ciz(52, 70, seed=104); T.torna(0, [(0, 6.4), (2, 6.4), (3, 4), (5, 3.4), (8, 7), (14, 11), (19, 11.4), (24, 8), (27, 4.8), (30, 5), (32, 7.4)], 'cam', 0, -.14); g = T.grup - 1; T.torna(0, [(17.4, 11.7), (19.4, 11.5)], 'altin', 1); T.torna(0, [(0, 6.8), (1.8, 6.8)], 'altin', 1); T.torna(0, [(31, 7), (33, 7.8)], 'altin', 1); [cizik(T, (x * .8, 9), (x, 16), d=1, g=g) for x in (-5, 0, 5)]; kafa(T, 0, 13, .5, 0, -.14, None, z=14); T.catlak(6, 28, -80, 9)
    for x, y, r, k in ((-13, 44, 3, 1), (-6, 51, 3.4, 1), (3, 49, 3.6, 1), (11, 45, 3, 1), (15, 34, 2.6, 0), (-15, 33, 2.4, 0)):
        q = [(x * .16, 32), (x * .5, 32 + (y - 32) * .62 + (4 if not k else 0)), (x * .96, y + (3 if not k else 0)), (x, y)]; [T.kapsul(a, b, .8, .7, 'bitki', -3) for a, b in zip(q, q[1:])]; T.elips((x, y), r, r * .92, 'bez', 4); g = T.grup - 1; cizik(T, (x - r * .4, y + r * .3), (x + r * .2, y - r * .1), (x + r * .3, y + r * .5), d=-1, g=g); T.elips((x * .7, 32 + (y - 32) * .5), 2.4, 1.1, 'bitki', 2, 30 if x > 0 else 150)
    [T.elips((x, .8), 1.8, .9, 'bez', 20) for x in (-14, -10, 9, 15)]; T.taban = 0; return T
@sus('taht', 'saray')
def _(tm, boy):   # basamaklı sekide yüksek arkalıklı taht: kadife, yaldız, kafatası tepelik. 66×92
    T = Ciz(86, 108, seed=105); A, B, O = 'altin', 'bez', 'odun'; kutu(T, -32, 0, 32, 5, 'tas', 4); kutu(T, -26, 5, 26, 10, 'tas', 2); T.serit([(0, 10.4), (0, 5), (0, 4.6), (0, 0)], [20, 21, 22, 23], B, 12, (0, 1, 1, 2, 1, 0)); [cizgi(T, (k * 10, 10), (k * 11.6, 0), m=A, t=2, z=14) for k in (-1, 1)]
    for k in (-1, 1): kutu(T, min(k * 13.4, k * 18), 10, max(k * 13.4, k * 18), 76, O, 0); T.torna(k * 15.8, [(76, 3), (78, 3.4), (80, 2), (83, 3), (86, 2), (90, .6)], A, 4); T.kut(k * 15.8 - .5, 14, 1, 60, A, 1, 20)
    plaka(T, [(-14, 26), (14, 26), (14, 72), (8, 80), (0, 83), (-8, 80), (-14, 72)], A, 1, 1.6, 1); plaka(T, [(-11, 28), (11, 28), (11, 70), (6, 76), (0, 78.6), (-6, 76), (-11, 70)], B, 3, 2.4, 1); g = T.grup - 1
    for i in range(5):
        for j in range(3 - i % 2): x, y = (-7 + j * 7) if i % 2 == 0 else (-3.5 + j * 7), 34 + i * 8.6; T.nokta(x, y, A, 2, 40); cizik(T, (x - 3.4, y + 4), (x, y), (x + 3.4, y + 4), d=-1, g=g)
    plaka(T, [(-17, 26), (17, 26), (20, 31), (-20, 31)], B, 14, 2, 2); kutu(T, -19, 22, 19, 26.4, A, 13); plaka(T, [(-17, 10), (17, 10), (17, 22), (-17, 22)], O, 8, 1.4, 1); kafa(T, 0, 16, .5, 0, -.1, None, z=24); [T.serit([(k * 3, 15.6), (k * 8, 17), (k * 13, 14)], [2.4, 2.2, 1], A, 20, (1, 2)) for k in (-1, 1)]
    for k in (-1, 1): T.torna(k * 20, [(10, 3.4), (13, 2.6), (20, 3.2), (30, 2.6), (37, 3)], O, 18); T.kapsul((k * 18, 39), (k * 22.4, 39), 2.8, 2.8, A, 20); T.elips((k * 21, 39), 3.4, 3.4, A, 24); cizik(T, (k * 21 - 1, 39), (k * 21 + 1, 39), d=-1)
    [T.serit([(k * 5, 82), (k * 11, 84.6), (k * 15, 81)], [4, 3.6, 1.4], A, 8, (1, 2)) for k in (-1, 1)]; kafa(T, 0, 85.6, .94, 0, -.02, None, z=20); T.cokgen([(-5, 90), (5, 90), (6, 96), (3, 93), (0, 97.4), (-3, 93), (-6, 96)], A, 2, 26); T.taban = 0; return T
