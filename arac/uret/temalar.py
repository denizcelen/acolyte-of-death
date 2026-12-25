# Kayan katmanlar: 7 temanın gökleri ve uzak, orta, yakın perdeleri (yatayda eksiksiz döner) + duvar meşalesi. Çizim dili karo.py'ninki: piksel = malzeme * 8 + ton; renk en sonda ışık, sis ve karanlık basamaklarından geçer.
# Ekrana konuşu (DunyaCiz.arkaPlan): uzak y = -50 + kay (-13…35), orta -80 (-26…70), yakin -110 (-40…105). Zemin çizgisi ekranda 178: uzakta 229., ortada 260., yakında 292. satır. Altı sonuna dek dolu.
import functools, math, numpy as np
from PIL import Image, ImageDraw
import karo
from karo import B4, KARANLIK, N, RS, SD, Ciz, blok, bol, dal, dev_pota, disk, gurultu, halka, hx, kafa, kay, kaya, kemer, kirik, kutu, lerp, plaka, sisir, sivri, sus_al, top, yapis, yon
from iskelet import aci, cizik, zincir
def b4(h, w): return np.tile(B4, (h // 4 + 1, w // 4 + 1))[:h, :w]
def basamak(v, n, tit=.6): return np.clip(np.floor(v * n + .5 + (b4(*v.shape) - .47) * tit), 0, n).astype(int)   # 0…1 -> 0…n, basamak sınırı 4×4 titreşimli
def rgb(c): return np.array(hx(c), float)
def gecis(pal, dur, w=445, h=250, tit=.55, ek=0.):   # dikey gök geçişi: dur = her rengin satırı; ek: basamak ekleyen alan (huzme, hale)
    y, x = np.mgrid[0:h, 0:w]; v = np.interp(y, dur, np.arange(len(pal))) + ek; i = np.clip(np.floor(v + .5 + (b4(h, w) - .47) * tit), 0, len(pal) - 1).astype(int); return np.array([hx(c) for c in pal], np.uint8)[i]
def dolu(a): return np.dstack([a, np.full(a.shape[:2], 255, np.uint8)])
class Kat:   # döngülü katman: a dizin, L ışık (0 sıcak, 1 temanın), F ek sis, D ek karanlık
    def __init__(s, tm, w, h, seed=1): s.tm, s.w, s.h, s.rg = tm, w, h, RS(seed); s.a = np.zeros((h, w), np.uint8); s.Y, s.X = np.mgrid[0:h, 0:w]; s.L = np.zeros((2, h, w)); s.F = np.zeros((h, w)); s.D = np.zeros((h, w))
    def yap(s, a, x, y): [yapis(s.a, a, int(round(y)), int(round(x)) + o) for o in (-s.w, 0, s.w)]
    def koy(s, T, x, y, taban=None): a, kx, ky = T.dizin(taban) if isinstance(T, Ciz) else T[:3]; s.yap(a, x - kx, y - ky)
    def maske(s, f): im = Image.new('1', (s.w, s.h)); d = ImageDraw.Draw(im); [f(d, o) for o in (-s.w, 0, s.w)]; return np.array(im)
    def pol(s, p, v): m = s.maske(lambda d, o: d.polygon([(x + o, y) for x, y in p], fill=1)); s.a[m] = v[m] if isinstance(v, np.ndarray) else v; return m
    def kut(s, x, y, w, h, v): s.yap(np.full((int(h), int(w)), v, np.uint8), x, y)
    def cizgi(s, p, v, g=1): m = s.maske(lambda d, o: d.line([(x + o, y) for x, y in p], fill=1, width=g)); s.a[m] = v
    def uz(s, x): return (s.X - x + s.w / 2.) % s.w - s.w / 2.   # döngülü yatay uzaklık
    def isik(s, x, y, r, guc=1.5, tur=0, sy=1.): e = np.hypot(s.uz(x), (s.Y - y) / sy) / r; s.L[tur] = np.maximum(s.L[tur], guc * np.clip(1 - e * e, 0, 1) ** 1.5)
    def dalga(s, y, *k): return y + sum(b * np.sin(np.arange(s.w) / s.w * 2 * math.pi * f + p) for f, b, p in k)   # döngülü yumuşak çizgi: (frekans, boy, faz)
    def bitir(s, sis, u, k=1., lev=2., kar=KARANLIK, nf=10, nd=8):   # -> rgba. u: taban sis payı; k: kazanç
        P, M = karo.isik_paleti(s.tm); t = s.L.sum(0); lv = np.clip(np.floor(lev + t + .5 + (b4(s.h, s.w) - .47) * .55), 0, 4).astype(int); tur = np.where(s.L[0] * (.62 + .8 * b4(s.h, s.w)) > s.L[1], 1, 2) * (t > .16)
        c = P[(tur * 5 + lv) * 2 * M + s.a][..., :3].astype(float) * k; f = basamak(np.clip(u + s.F, 0, 1), nf) / nf; f = np.where((s.a >= N['isik']) & (s.a < N['isik'] + 8), f * .35, f); d = basamak(np.clip(s.D, 0, 1), nd) / nd
        c = c + (rgb(sis) - c) * f[..., None]; c = c + (rgb(kar) - c) * d[..., None]; return np.dstack([c.round().clip(0, 255).astype(np.uint8), np.where(s.a > 0, 255, 0).astype(np.uint8)]) * (s.a > 0)[..., None]
# ----- ortak yapı parçaları
def duvarla(tm, w, h, rg, kis=0): k = karo.duvar_doku(tm); y, x = rg.randint(SD), rg.randint(SD); a = np.tile(k, (h // SD + 2, w // SD + 2))[y:y + h, x:x + w]; return np.maximum(a.astype(int) - kis, N['duvar'] + 1).astype(np.uint8)
@functools.lru_cache(None)
def orgu_doku(stil, mal, t=2):   # malzemenin düz örgüsü: gövde tonu ağırlıkta, derz ve tek tük açık taş öbek öbek
    dx, dy, yuz, ras = karo.ic_doku(stil); yy, xx = np.mgrid[0:SD, 0:SD]; g = gurultu(SD, SD, 48, 9)[(yy - dy) % SD, (xx - dx) % SD] + ras * .2; a = np.where(yuz == 0, t - 1, np.where((ras > .76) & (yuz == 3), t + 1, np.where(ras < .16, t - 1, t))); return (np.where(g > .44, a, np.where((yuz == 0) & (g > .36), t - 1, t)) + N[mal]).astype(np.uint8)
def dokula(stil, mal, w, h, rg, t=2): y, x = rg.randint(SD), rg.randint(SD); return np.tile(orgu_doku(stil, mal, t), (h // SD + 2, w // SD + 2))[y:y + h, x:x + w].copy()
def kemergoz(s, x, w, zem, omuz, tepe, ayak_, rg, ust=0, kal=7, bas=1., m='duvar', ic=6, aralik=True):   # bir göz: duvar + kemerli açıklık (saydam) + kemer taşları + iç yüzün kalınlığı; döner: açıklık maskesi
    D = N[m]; h = zem - ust; a = duvarla(s.tm, w, h, rg) - N['duvar'] + D; g = w - ayak_; mm = kemer(h, w, w / 2., h, g, zem - tepe, omuz - tepe); r = karo._cerceve(a, mm, kal, D, 4); karo.orgu(a, r, w / 2., h, omuz - tepe, zem - tepe, D, 4)
    a[mm] = 0; q = mm & ~kay(mm, ic * 2 // 3, ic); a[q] = D + 1; a[q & ~kay(q | ~mm, 0, 1)] = D + 2; q = mm & ~kay(mm, 0, -2) & ~q; a[q] = D + 3; aralik and s.yap(a, x, ust); return a, mm
def ayakla(s, x, y0, y1, g, m='duvar', bas=1, t=3, yiv=0):   # gömme ayak: gövde, başlık, taban
    D = N[m]; a = np.full((int(y1 - y0), int(g)), D + t, np.uint8); a[:, 0] = D + 1; a[:, 1:3] = D + t - 1; a[:, -3:] = D + t + 1; a[:, -1] = D + t + 2
    for i in range(yiv): x_ = int((i + 1) * g / (yiv + 1)); a[10:-12, x_] = D + t - 1; a[10:-12, x_ + 1] = D + t + 1
    s.yap(a, x - g // 2, y0)
    if bas:
        for e, h, y, k in ((6, 3, 0, 5), (4, 3, 3, 4), (2, 3, 6, 3), (1, 1, 9, 1)): s.kut(x - g // 2 - e, y0 + y, g + 2 * e, h, D + min(5, t + k - 3)); s.kut(x - g // 2 - e, y0 + y + h - 1, g + 2 * e, 1, D + 1)
        for e, h in ((2, 12), (4, 6)): s.kut(x - g // 2 - e, y1 - h, g + 2 * e, h, D + t); s.kut(x - g // 2 - e, y1 - h, g + 2 * e, 1, D + t + 2)
def zeminle(s, zem, m='duvar', t=3, taslar=(18, 38)):   # katmanın kendi zemini: açık kenar, taş sırası, altı düz karanlığa iner
    D = N[m]; y = zem; k = 0
    while y < s.h:
        h = 9 if k == 0 else 11; x = 0; kay_ = s.rg.randint(40)
        for w in bol(s.rg, s.w, *taslar): b = blok(w, h, D, max(1, t - min(2, k)), s.rg.randint(6)); s.yap(np.where(b == 0, D + 1, b), x + kay_, y); x += w
        y += h; k += 1
    s.kut(0, zem, s.w, 1, D + t + 2)
KATMAN = {}
def katman(ad): return lambda f: KATMAN.setdefault(ad, f)
# ----- mahzen: Kontun Mahzeni. Simge: dev fıçılar ve tonozlar
def dev_fici(r, seed=1, arma=1, kirik=0, mum=0):   # yatan dev fıçı: arkaya giden gövde, demir çember, çıta ağızları, tahta kapak, Kont'un tacı. Kök: kızağın altı, ortası
    y = r + 4; T = Ciz(2 * r + 60, 2 * r + 36, ky=2, kx=r + 12, seed=seed); rg = T.rg
    for t in range(30, 0, -1): disk(T, t, y + t * .1, r - .6 + 1.6 * math.sin(t / 30. * math.pi), 'demir' if t in (9, 10, 11, 23, 24, 25) else 'odun', 1, -t, 99)
    disk(T, 0, y, r, 'demir', 1, 0, 1.4); d = disk(T, 0, y, r - 2.6, 'odun', 2, 1, 1.2); g = T.grup - 1; n = int(r * .85); [cizik(T, top((0, y), yon(360. * i / n, r - 6.4)), top((0, y), yon(360. * i / n, r - 3.2)), d=-1, g=g) for i in range(n)]
    disk(T, 0, y, r - 6.6, 'odun', 1, 2); g = T.grup - 1; k = T.g == g; w = max(5, round(r * .24)); i = np.floor((T.X + w / 2.) / w); T.t[k & np.isin((i * 7 + seed) % 5, (1, 3))] = 2; T.t[k & ((T.X + w / 2.) % w < 1)] = 0; T.t[k & ((T.X + w / 2.) % w >= w - 1) & (T.Y > y - r * .3)] = 2; ust = k & (np.hypot(T.X + 1.6, T.Y - y + 2.4) > r - 6.6); T.t[ust & (T.Y > y - r * .2)] = 0
    for _ in range(int(r * .8)): c, h = rg.uniform(-.7, .7) * r, rg.uniform(-.6, .7) * r; cizik(T, (c, y + h), (c, y + h - rg.uniform(3, 9)), d=rg.choice((-1, 1)), g=g)
    if kirik: T.parla([(x * r, y + h * r) for x, h in ((-.5, -.3), (-.36, -.42), (-.34, -.2), (-.16, -.36), (-.1, -.56), (.12, -.46), (.14, -.24), (.36, -.34), (.4, -.02), (.28, .3), (.2, .1), (.14, .42), (-.06, .3), (-.1, .08), (-.2, .36), (-.36, .24), (-.38, 0))], 'gece', 1, 5); T.parla([(-r * .1, y - r * .52), (r * .1, y - r * .44), (r * .06, 5), (-r * .05, 4)], 'sivi', 2, 6); T.parla([(-r * .04, y - r * .5), (0, y - r * .5), (-r * .01, 8)], 'sivi', 4, 7)
    else: [plaka(T, [(-q, y + h * r - 2.6), (q, y + h * r - 2.6), (q, y + h * r + 2.4), (-q, y + h * r + 2.4)], 'odun', 6, 1.2, 1) for h, q in ((-.44, r * .72), (.4, r * .74))]
    if arma: q = r / 44.; f = lambda x, v: (x * q, y + (v - 1) * q); T.cokgen([f(-11, -7), f(11, -7), f(14, 7), f(6.4, 0), f(0, 11), f(-6.4, 0), f(-14, 7)], 'altin', 1, 14); T.cokgen([f(-11, -8), f(11, -8), f(11.6, -4), f(-11.6, -4)], 'altin', 2, 15); [T.elips(f(x, h), 2. * q, 2. * q, 'altin', 16) for x, h in ((-14, 8), (0, 12), (14, 8))]
    h = y - r * .72
    if not kirik: T.kapsul((0, h), (3, h), 2.2, 2, 'altin', 24); T.kapsul((2, h), (2, h - 5), 1.4, 1.2, 'altin', 24); T.kapsul((-2, h + 4), (5, h + 4), 1, 1, 'altin', 25)
    for i in range(12): T.nokta(*top((0, y), yon(30. * i + 9, r - 1.4)), 'demir', 3, 60)
    for sg in (-1, 1): plaka(T, [(sg * r * .3, 0), (sg * r * .98, 0), (sg * r * .98, r * .4), (sg * r * .8, r * .36), (sg * r * .42, 5)][::sg], 'odun', 26, 1.6, 1)
    kutu(T, -r - 3, 0, r + 14, 4, 'odun', 28); mum and (T.mum(-r * .12, y + r - 1, 6, 3, z=40, al=8)); return T
@katman('mahzen_gok')
def _():   # uzak gözlerin karanlığında mum ışıkları
    a = gecis((0x120b17, 0x190f1f, 0x231528, 0x301b32, 0x3f243b, 0x4f2e43, 0x5c3848, 0x4a2b3e, 0x35202f, 0x241626), (0, 26, 56, 88, 116, 140, 160, 190, 216, 244)); y, x = np.mgrid[0:250, 0:445]; B = b4(250, 445); rg = RS(3)
    for i, (n, zem, omuz, tepe, d) in enumerate(((13, 176, 138, 118, .94), (8, 186, 128, 98, .86))):   # iç içe uzayan iki kemer dizisi
        w = 445. / n; m = np.zeros((250, 445), bool)
        for j in range(-1, n + 1): cx = (j + (.5 if i else .2)) * w; m |= kemer(250, 445, cx, zem, w * .74, zem - tepe, omuz - tepe)
        a = np.where((~m & (y < zem + 40))[..., None], (a * d).astype(np.uint8), a); k = m & ~kay(m, 0, -1) & (B > .3); a[k] = (a[k] * 1.12).clip(0, 255).astype(np.uint8)
    for mx, my, b in ((38, 160, 1), (72, 168, 0), (131, 150, 1), (136, 153, 1), (142, 150, 1), (206, 166, 0), (238, 158, 1), (291, 170, 0), (330, 148, 1), (337, 152, 1), (398, 163, 1), (425, 169, 0), (180, 171, 0)):
        r = np.hypot(x - mx, (y - my) * 1.1); s = r < (15 if b else 8); a[s & (B > .62)] = (a[s & (B > .62)] * .8 + np.array(hx(0xb05a34)) * .2).astype(np.uint8); s = r < (8 if b else 4); a[s & (B > .4)] = (a[s & (B > .4)] * .62 + np.array(hx(0xd07038)) * .38).astype(np.uint8); a[my - 1 - b:my + 1, mx] = hx(0xffc870); a[my, mx - 1] = a[my + 1, mx] = hx(0xe08040)
    return dolu(a)
def ayna(t): a, x, y = t[:3]; return a[:, ::-1], a.shape[1] - x, y
def kucult(t, k): a, x, y = t[:3]; h, w = a.shape; b = np.array(Image.fromarray(a).resize((max(1, int(w * k)), max(1, int(h * k))), 0)); return b, int(x * k), int(y * k)   # uzaktaki aynı eşya: seyreltilmiş piksel
@katman('mahzen_uzak')
def _():   # dipte tuğla tonozlar, arasında fıçı rafları ve mumlar
    s = Kat('mahzen', 640, 330, 5); D, zem, w, rg = N['duvar'], 226, 128, s.rg
    for i in range(5):
        a, m = kemergoz(s, i * w, w, zem, 132, 82, 26, rg, kal=6); q = duvarla('mahzen', w, zem, rg, 1); h = 30 + 8 * (i % 2); k = m & (np.arange(zem)[:, None] > zem - h); s.yap(np.where(k & (a == 0), q, 0).astype(np.uint8), i * w, 0); s.kut(i * w + 13, zem - h, w - 26, 2, D + 4)
    for i in range(5): ayakla(s, i * w, 124, zem, 18, yiv=1); s.kut(i * w - 2, 0, 4, 124, D + 3); s.kut(i * w + 1, 0, 1, 124, D + 4)
    s.kut(0, 52, 640, 4, D + 3); s.kut(0, 52, 640, 1, D + 5); s.kut(0, 56, 640, 2, D + 1)
    for i, x in enumerate(range(8, 640, 16)): s.kut(x, 58, 6, 4, D + 3); s.kut(x, 58, 6, 1, D + 4)
    F = sus_al('mahzen', 'ficiyigin', 160); f = sus_al('mahzen', 'fici', 160); R = sus_al('mahzen', 'raf', 160); d1, d2 = dev_fici(24, 4, 0).dizin(), dev_fici(21, 6, 0).dizin()
    for t, x, m in ((d1, 44, 0), (d2, 92, 1), (R, 190, 1), (f, 226, 0), (F, 318, 1), (d1, 432, 0), (f, 470, 1), (d2, 558, 0), (d1, 604, 1)): s.koy(t, x, zem); m and s.isik(x, zem - 56, 64, 1.7)
    for x, y in ((92, 53), (604, 59)): s.kut(x - 1, zem - y, 2, 4, N['kemik'] + 2); s.kut(x, zem - y - 3, 1, 3, N['isik'] + 4)
    for x in (192, 448): s.koy(kucult(sus_al('mahzen', 'avize', 96), .62), x, 82); s.isik(x, 118, 66, 1.7)
    zeminle(s, zem, t=3); s.D = np.clip((96 - s.Y) / 110., 0, .8) + np.clip((s.Y - 236) / 80., 0, .7); s.F = np.clip((s.Y - 120) / 110., 0, 1) * .16 * (s.Y < zem); return s.bitir(0x4a2a40, .5)
@katman('mahzen_orta')
def _():   # geniş basık tonoz, kemerin altında dev fıçılar
    s = Kat('mahzen', 640, 370, 8); D, zem, w, rg = N['duvar'], 260, 320, s.rg
    for i in range(2): kemergoz(s, i * w, w, zem, 176, 74, 44, rg, kal=12, ic=12); x = i * w + w // 2; s.kut(x - 9, 58, 18, 22, D + 4); s.kut(x + 7, 58, 2, 22, D + 5); s.kut(x - 9, 58, 1, 22, D + 1); s.kut(x - 9, 79, 18, 1, D + 1)
    for i in range(2): ayakla(s, i * w, 168, zem, 34, yiv=2); ayakla(s, i * w, 0, 168, 22, bas=0)
    for x, r, k, kr, mu, u in ((112, 34, 0, 0, 0, 74), (66, 40, 1, 0, 0, 0), (152, 38, 0, 1, 0, 0), (244, 44, 1, 0, 1, 0), (474, 46, 1, 0, 0, 0), (566, 38, 0, 0, 1, 0)): s.koy(dev_fici(r, seed=int(x), arma=k, kirik=kr, mum=mu), x, zem - u); mu and s.isik(x, zem - 2 * r - 18, 78, 1.5)
    s.koy(sus_al('mahzen', 'avize', 190), 372, 84); s.isik(372, 150, 92, 1.8); s.koy(sus_al('mahzen', 'fici', 160), 398, zem)
    zeminle(s, zem, t=3); s.D = np.clip((78 - s.Y) / 90., 0, .85) + np.clip((s.Y - 270) / 80., 0, .85); return s.bitir(0x351e32, .4)
def govdeli(s, x, y0, y1, g, rg, m='duvar', t=2, boy=(15, 24)):   # taş örgülü kalın ayak: sıra sıra blok, sağ kenarı ışıklı
    D = N[m]; y = y0; n = 0
    while y < y1:
        h = min(rg.randint(*boy), y1 - y); q = [g] if n % 2 else [g * 2 // 3, g - g * 2 // 3]; q = q[::-1] if rg.rand() < .5 else q; k = 0
        for w in q: b = blok(w, h, D, t, rg.randint(6)); s.yap(np.where(b == 0, D + 1, b), x - g // 2 + k, y); k += w
        y += h; n += 1
    s.kut(x + g // 2 - 3, y0, 2, y1 - y0, D + t + 1); s.kut(x + g // 2 - 1, y0, 1, y1 - y0, D + t + 2); s.kut(x - g // 2, y0, 2, y1 - y0, D + 1)
@katman('mahzen_yakin')
def _():   # önde kalın ayaklar, zincirler, alçak fıçı ve şişe silüetleri: karanlık
    s = Kat('mahzen', 800, 420, 11); D, zem, rg = N['duvar'], 292, s.rg
    for x in (96, 496): kemergoz(s, x, 400, zem, 96, -10, 60, rg, kal=14, ic=0)
    for x in (96, 496):
        govdeli(s, x, 0, zem, 48, rg); ayakla(s, x, 84, 100, 48, bas=0); [s.kut(x - 24 - e, 84 + y, 48 + 2 * e, h, D + t) for e, y, h, t in ((9, 0, 5, 4), (6, 5, 4, 3), (3, 9, 4, 2), (4, zem - 100, 16, 3), (8, zem - 92, 8, 4))]; [s.kut(x - 24 - e, 84 + y, 48 + 2 * e, 1, D + 5) for e, y in ((9, 0), (4, zem - 100), (8, zem - 92))]
        for y in (150, 236): s.kut(x - 25, y, 50, 6, N['demir'] + 2); s.kut(x - 25, y, 50, 1, N['demir'] + 4); [s.kut(x + k, y + 2, 2, 2, N['demir'] + 4) for k in (-18, -2, 14)]
    f = sus_al('mahzen', 'fici', 160)
    for t, x in ((f, 150), (f, 186), (sus_al('mahzen', 'kemik', 160), 222), (f, 640), (ayna(sus_al('mahzen', 'tabut', 160)), 706)): s.koy(t, x, zem)
    [s.koy(sus_al('mahzen', 'zincir', b), x, 0) for x, b in ((300, 200), (724, 160), (352, 120))]
    zeminle(s, zem, t=3); s.D = np.clip((s.Y - 300) / 90., 0, .8) + np.clip((60 - s.Y) / 80., 0, .7); return s.bitir(0x150c18, .45, k=.92)
# ----- ocak: Kemik Ocağı. Simge: dev iskeletin kaburgalarına asılı potalar ve kor ırmağı
def duman(a, rg, n, y0, y1, pal, ust=0, kat=(1, 1)):   # göğe duman yumakları: koyu gövde, alttan ışıklı kenar
    h, w = a.shape[:2]; y, x = np.mgrid[0:h, 0:w]; B = b4(h, w)
    for _ in range(n):
        cx, cy, L = rg.randint(w), rg.randint(y0, y1), rg.randint(30, 80); m = np.zeros((h, w), bool)
        for i in range(rg.randint(5, 9)): r = rg.uniform(5, 15) * kat[0]; m |= np.hypot((x - cx - rg.uniform(-L, L) * .5) / 1.7, (y - cy - rg.uniform(-5, 5)) * 1.1) < r
        a[m] = hx(pal[0]); e = m & ~kay(m, -7, 1) & (B > .3); a[e] = hx(pal[1]); e = m & ~kay(m, -3, 1) & (B > .55); a[e] = hx(pal[2])
@katman('ocak_gok')
def _():   # kor kuyusunun kızıllığı, duman, uzak ocak ağızları
    a = gecis((0x0f0a10, 0x171014, 0x231518, 0x351c1b, 0x4b251d, 0x672f1e, 0x874021, 0xa85226, 0x7c3a20, 0x4c241b, 0x2c1716), (0, 34, 66, 94, 118, 138, 156, 176, 196, 220, 246)); y, x = np.mgrid[0:250, 0:445]; B = b4(250, 445); rg = RS(5)
    duman(a, rg, 7, 28, 78, (0x1a1115, 0x2a181a, 0x351c1b)); duman(a, rg, 6, 84, 122, (0x35201f, 0x4b271f, 0x6a3420))
    m = y > 172 + 5 * np.sin(x / 445. * 2 * math.pi * 3 + 1) + 7 * np.abs(((x * 5 // 9) % 61) / 61. - .5); a[m] = (a[m] * .62).astype(np.uint8)
    for cx, r in ((62, 9), (168, 13), (300, 10), (392, 7)):   # uzak ocak ağızları
        k = kemer(250, 445, cx, 186, r * 2, r * 2, r); d = np.hypot(x - cx, (y - 178) * 1.2); g = (d < r * 3.4) & (B > .55); a[g] = (a[g] * .55 + np.array(hx(0xd05a20)) * .45).astype(np.uint8); a[k] = hx(0xe07a28); a[k & (d < r * .8)] = hx(0xffb040); a[k & ((x - cx) % 5 == 0)] = hx(0x6a2c1a)
    for _ in range(70): u, v = rg.randint(445), int(170 - 150 * rg.rand() ** 1.5); a[v, u] = hx((0xff9a38, 0xd8621e, 0x9a4420)[min(2, int((170 - v) / 52))])   # kıvılcım
    return dolu(a)
def baca(s, x, ust, g, zem, rg, agiz=0):   # tuğla baca: yukarı daralır, bilezikli; dipte kor ağzı
    D = N['tas']; h = zem - ust; a = dokula('tugla', 'tas', g + 8, h, rg); y = np.arange(h)[:, None]; w = (g * (1 - .3 * (1 - y / float(h)))); b = np.zeros((h, 1), int); k = (h - y) % 47; b[k < 5] = 2; b[h - y[:, 0] < 9] = 3; w = (w / 2 + b).astype(int); X = np.arange(g + 8)[None] - (g + 8) // 2
    a = np.where((X >= -w) & (X < w), a, 0); a[(a > 0) & (X < -w + 3)] = D + 1; a[(a > 0) & (X >= w - 3)] = D + 3; a[(a > 0) & (X == w - 1)] = D + 4; bil = (k < 5) & (a > 0); a[bil] = D + 3; a[bil & (k == 4)] = D + 4; a[bil & (k == 0)] = D + 1; s.yap(a.astype(np.uint8), x - (g + 8) // 2, ust)
    if agiz:
        h = agiz; w = int(g * .56); m = kemer(h + 6, w + 8, (w + 8) / 2., h + 6, w, h, w * .5); a = np.zeros(m.shape, np.uint8); r = sisir(m, 3) & ~m; a[r] = D + 3; a[r & kay(m, 0, 1)] = D + 4; yy = np.broadcast_to(np.arange(h + 6)[:, None], m.shape); a[m] = np.where(yy > h * .66, N['isik'] + 5, np.where(yy > h * .4, N['isik'] + 3, N['isik'] + 1))[m]; [a.__setitem__((slice(None), c), np.where(m[:, c], N['demir'] + 1, a[:, c])) for c in range(6, w + 4, 5)]; s.yap(a, x - w // 2 - 4, zem - h - 6); s.isik(x, zem - h // 2, g * 2.2, 1.8, 1)
def kor_yuzu(s, y0, h, rg, kis=0, x0=0, x1=None):   # akan kor: parlak üst çizgi, damarlı yüzey, yüzen kabuk
    S, I = N['sivi'], N['ic']; w = (x1 or s.w) - x0; g = gurultu(64, s.w, 16, rg.randint(99))[:, x0:x0 + w]; g2 = gurultu(64, s.w, 32, rg.randint(99))[:, x0:x0 + w]; a = np.zeros((h, w), np.uint8)
    for y in range(h): v = g[(y * 3) % 64] * .6 + g2[(y * 2) % 64] * .6; a[y] = np.where(v > .8, S + 5, np.where(v > .62, S + 4, np.where(v > .4, S + 3, S + 2)))
    a[0] = S + 6; a[1] = np.where(g[7] > .4, S + 5, S + 4)
    for _ in range(int(w * h / 190)):
        L, x, y = rg.randint(8, 34), rg.randint(w), rg.randint(3, max(4, h - 2))
        for k in range(rg.randint(1, 4)): q = np.arange(x + k * 2 + rg.randint(3), x + L - k * 2); y + k < h and len(q) and a.__setitem__((y + k, q % w), I + (6 if k == 0 else 4))
    s.yap(np.where(a >= S + 1 + kis, a - np.where(a < S + 8, kis, 0), a).astype(np.uint8), x0, y0)
def kaburga(H, A, r0, r1, seed=1, kirik=1., yon_=1, m='kemik'):   # omurgadan sarkan dev kaburga: başı boğumlu, iç yüzü oluklu; kirik < 1: yarıda kırılmış
    T = Ciz(int(A + 64), H + 24, ky=H + 10, kx=int(A + 38) if yon_ > 0 else 26, seed=seed); rg = T.rg; n = 30; q = [(-yon_ * A * math.sin(math.pi * (t * .92 + .04)) ** .8 + yon_ * A * .2 * (1 - t), -H * t) for t in np.linspace(0, 1, n + 1)]; k = int(n * kirik); g = T.grup; R = lambda u: (r0 + (r1 - r0) * u) * (1 + .12 * math.sin(u * 11 + seed))
    for i in range(k): T.kapsul(q[i], q[i + 1], R(i / n), R((i + 1.) / n), m, 0, kay=.04)
    T.elips(top(q[0], (yon_ * 1., 3)), r0 * 1.35, r0 * 1.1, m, 3); T.elips(top(q[2], (-yon_ * r0 * .8, 1)), r0 * .7, r0 * .62, m, 4)
    o = [top(q[i], (-yon_ * R(i / n) * .34, 0)) for i in range(4, k - 1)]; cizik(T, *o, d=-1, g=g); cizik(T, *[top(c, (yon_, 0)) for c in o], d=1, g=g)
    for _ in range(5): i = rg.randint(3, k - 1); c = q[i]; a = aci(q[i - 1], q[i]) + 90 + rg.uniform(-25, 25); u = R(i / n); e = rg.choice((-1, 1)); cizik(T, top(c, yon(a, e * u)), top(c, yon(a + rg.uniform(-30, 30), e * u * .1)), d=-1, g=g)
    if kirik < 1: c = q[k]; T.sil([(c[0] - r0 * 1.5, c[1] - r0 * 1.6), (c[0] - r0 * 1.4, c[1] + 2), (c[0] - 2, c[1] - 3), (c[0], c[1] + 5), (c[0] + 3, c[1] - 2), (c[0] + r0 * 1.4, c[1] + 4), (c[0] + r0 * 1.5, c[1] - r0 * 1.6)])
    T.kenarkir(6, 2.); return T
def omur(g, b, seed=1):   # omurga boğumu: makara gövde, arkaya yatık diken çıkıntı, yan çıkıntı. Kök: ortası
    T = Ciz(g + 40, b * 4 + 30, ky=b + 12, seed=seed); T.torna(0, [(-g / 2. + 1, b * .5), (-g / 2. + 4, b * .66), (-g / 2. + 8, b * .6), (-g * .1, b * .42), (g * .1, b * .42), (g / 2. - 8, b * .6), (g / 2. - 4, b * .66), (g / 2. - 1, b * .5)], 'kemik', 0, .02, o=(0, 0), a=0)
    q = [(-g * .1, b * .3), (g * .06, b * 1.1), (g * .3, b * 2.1), (g * .42, b * 2.5 + seed % 3 * 2)]; [T.kapsul(u, v, r, r2, 'kemik', 3, kay=-.05) for u, v, r, r2 in zip(q, q[1:], (b * .5, b * .36, b * .27), (b * .36, b * .27, b * .3))]; cizik(T, top(q[0], (2, 4)), top(q[1], (1, 0)), top(q[2], (0, 0)), d=-1, g=T.grup - 3)
    T.kapsul((g * .02, b * .2), (g * .26, b * .5), b * .24, b * .2, 'kemik', 9); T.catlak(-g * .2, b * .4, -70, b); T.kenarkir(5, 2.); return T
@katman('ocak_uzak')
def _():   # bacalar ormanı, dipte kor gölü
    s = Kat('ocak', 640, 330, 5); D, zem, rg = N['tas'], 214, s.rg
    for x, u, g, ag in ((20, 40, 26, 0), (74, 0, 40, 22), (128, 60, 22, 0), (176, 24, 34, 18), (232, 78, 24, 0), (290, 0, 46, 26), (352, 50, 28, 0), (402, 30, 36, 20), (452, 84, 20, 0), (508, 0, 42, 24), (566, 44, 30, 16), (612, 70, 24, 0)): baca(s, x, u, g, zem, rg, ag)
    for x, y, L in ((96, 96, 62), (194, 120, 40), (312, 88, 74), (420, 112, 70), (528, 100, 30), (580, 134, 60)): s.kut(x, y, L, 5, N['demir'] + 2); s.kut(x, y, L, 1, N['demir'] + 4); s.kut(x, y + 4, L, 1, N['demir'] + 1); [s.kut(x + k, y - 1, 3, 7, N['demir'] + 3) for k in (6, L - 10)]
    y = s.dalga(zem - 7, (3, 2.5, 0), (8, 2, 1), (17, 1.2, 2)); s.a = np.where(s.Y >= y, np.where(s.Y < y + 2, D + 3, D + 2), s.a).astype(np.uint8)
    for i in range(34): w = rg.randint(9, 24); h = rg.randint(6, 13); s.yap(karo.kaya(w, h, D, 2, rg.randint(6)), rg.randint(640), zem - h + rg.randint(1, 5))
    kor_yuzu(s, zem + 2, 30, rg, 1); s.a[zem + 32:] = D + 1; [s.yap(karo.kaya(w, h, D, 1, rg.randint(6)), rg.randint(640), zem + 26 + rg.randint(60)) for w, h in zip(rg.randint(16, 40, 90), rg.randint(10, 24, 90))]
    s.L[1] = np.maximum(s.L[1], np.clip(1 - np.abs(s.Y - zem - 2) / 74., 0, 1) ** 1.3 * 1.9); s.D = np.clip((104 - s.Y) / 120., 0, .85) + np.clip((s.Y - 250) / 60., 0, .85); return s.bitir(0x5c2c20, .42)
@katman('ocak_orta')
def _():   # dev iskelet: omurga tavanda, kaburgalar kiriş; potalardan kor dökülür
    s = Kat('ocak', 640, 370, 9); D, zem, rg = N['tas'], 262, s.rg; oy = 92
    for i in range(6): x = i * 107 + 20; k = (1., 1., .5, 1., .78, 1.)[i]; s.koy(kaburga(172, 40, 7.5, 4.4, i + 1, k), x, oy + 6)
    for i in range(16): s.koy(omur(40, 19, i % 4 + 1), i * 40 + 12, oy + (i % 3 == 0))
    for x, r, L, e, d in ((186, 21, 34, -26, 104), (400, 24, 26, 0, 0), (600, 18, 44, 24, 88)): s.koy(dev_pota(r, L, e, d, int(x)), x, oy + 8); s.isik(x, oy + L + r, r * 3.4, 1.5, 1)
    y = s.dalga(zem - 4, (2, 3, 0), (5, 3, 1), (13, 1.6, 2)); m = s.Y >= y; s.a[m] = np.where(s.Y < y + 2, D + 4, D + 2)[m]
    for i in range(46): w = rg.randint(12, 34); h = rg.randint(9, 20); s.yap(karo.kaya(w, h, D, 2, rg.randint(6)), i * 14 + rg.randint(8), zem - 6 + rg.randint(0, 6))
    kor_yuzu(s, zem + 9, 16, rg); [s.isik(x, zem + 6, 70, 1.7, 1) for x in (160, 622)]
    s.a[zem + 25:] = D + 1
    for i in range(110): w = rg.randint(18, 44); h = rg.randint(12, 26); s.yap(karo.kaya(w, h, D, 2 if i < 40 else 1, rg.randint(6)), (i % 40) * 16 + rg.randint(12), zem + 18 + (i // 40) * 22 + rg.randint(6))
    s.L[1] = np.maximum(s.L[1], np.clip(1 - np.abs(s.Y - zem - 8) / 60., 0, 1) ** 1.4 * 1.6); s.D = np.clip((70 - s.Y) / 80., 0, .8) + np.clip((s.Y - 296) / 60., 0, .85); return s.bitir(0x3a1e1c, .3)
def makas(s, x, y0, y1, g, m='demir'):   # perçinli çapraz demir ayak
    D = N[m]; [s.cizgi([(x - g / 2 + 3, y), (x + g / 2 - 4, y + 30)], D + 2, 3) or s.cizgi([(x + g / 2 - 4, y), (x - g / 2 + 3, y + 30)], D + 1, 3) for y in range(int(y0), int(y1), 30)]
    for u, t in ((x - g // 2, 2), (x + g // 2 - 7, 3)): s.kut(u, y0, 7, y1 - y0, D + t); s.kut(u + 6, y0, 1, y1 - y0, D + t + 1); s.kut(u, y0, 1, y1 - y0, D + 1); [s.kut(u + 3, y, 2, 2, D + 5) for y in range(int(y0) + 6, int(y1), 15)]
    for y in range(int(y0), int(y1), 60): s.kut(x - g // 2 - 2, y - 3, g + 4, 6, D + 2); s.kut(x - g // 2 - 2, y - 3, g + 4, 1, D + 4)
@katman('ocak_yakin')
def _():   # karanlık önler: demir ayaklar, zincir perdesi, kaya yığını, dev kaburga
    s = Kat('ocak', 800, 420, 13); D, zem, rg = N['tas'], 292, s.rg
    makas(s, 150, 0, zem, 34); makas(s, 560, 0, zem, 34); s.kut(0, 60, 800, 12, N['demir'] + 2); s.kut(0, 60, 800, 2, N['demir'] + 4); s.kut(0, 71, 800, 1, N['demir'] + 1); [s.kut(x, 65, 3, 3, N['demir'] + 4) for x in range(8, 800, 25)]
    for x, b, u in ((300, 66, 0), (322, 104, 0), (700, 84, 0), (40, 52, 0)): s.koy(sus_al('ocak', 'zincir', b), x, 71)
    s.koy(kaburga(252, 60, 13, 7, 3), 420, 44); s.koy(kaburga(252, 60, 13, 7, 5, .62), 780, 44)
    s.koy(dev_pota(26, 30, 0, 0, 5), 236, 72)
    for i in range(70): w = rg.randint(18, 52); h = int(w * rg.uniform(.5, .8)); x = rg.randint(800); q = 14 * math.exp(-((x - 160) / 60.) ** 2) + 26 * math.exp(-((x - 570) / 80.) ** 2); s.yap(karo.kaya(w, h, D, 2, rg.randint(6)), x - w // 2, zem - q * rg.rand() - h * .3)
    m = s.Y >= zem + 12; s.a[m] = D + 1
    for i in range(170): w = rg.randint(20, 50); h = rg.randint(14, 30); s.yap(karo.kaya(w, h, D, 2 if i < 60 else 1, rg.randint(6)), (i % 50) * 16 + rg.randint(12), zem + 6 + (i // 50) * 24 + rg.randint(8))
    for x, y in ((90, zem + 20), (250, zem + 34), (470, zem + 16), (660, zem + 30)): q = [(x, y)]; L = rg.randint(8, 14); [q.append((q[-1][0] + rg.randint(2, 7), q[-1][1] + rg.randint(-2, 4))) for _ in range(L)]; s.cizgi(q, N['isik'] + 1, 2); s.cizgi(q[2:-3], N['isik'] + 3, 1); s.cizgi([q[4], (q[4][0] + 5, q[4][1] + 7), (q[4][0] + 4, q[4][1] + 12)], N['isik'] + 1, 1); s.isik(x + 24, y, 40, 1.3, 1)
    s.L[1] = np.maximum(s.L[1], np.clip(1 - np.abs(s.Y - zem - 6) / 70., 0, 1) ** 1.5 * 1.1); s.D = np.clip((s.Y - 320) / 80., 0, .85) + np.clip((70 - s.Y) / 80., 0, .7); return s.bitir(0x140c10, .5, k=.9)
# ----- avlu: Donuk Avlu. Simge: donmuş çan kulesi ve solgun ay
def ay(a, cx, cy, R, c, hale, lekeler, ozel=()):   # titreşimli haleli ay. c: (gövde, aydınlık, leke)
    h, w = a.shape[:2]; y, x = np.mgrid[0:h, 0:w]; B = b4(h, w); d = np.hypot(x - cx, y - cy)
    for r, e, k in hale: a[(d < R + r) & (B > e)] = hx(k)
    a[d < R] = hx(c[0]); a[(d < R) & (np.hypot(x - cx + R * .2, y - cy + R * .18) < R * .86)] = hx(c[1])
    for u, v, r in lekeler: a[(np.hypot((x - cx - u * R) * .9, y - cy - v * R) < r * R) & (d < R - 1)] = hx(c[2])
def ince_bulut(a, rg, L, pal):   # ince yatık bulut şeritleri: gövde, üst ışık
    h, w = a.shape[:2]; B = b4(h, w)
    for cy, cx, b in L:
        for k in range(rg.randint(3, 6)):
            y = cy + k * 2 + rg.randint(2); o = cx + rg.randint(-b // 3, b // 3); q = int(b * rg.uniform(.35, 1) / 2); x0, x1 = max(0, o - q), min(w, o + q)
            if x1 > x0 and 0 <= y < h - 1: a[y, x0:x1] = hx(pal[1]); a[y + 1, x0 + 3:max(x0 + 3, x1 - 5)] = hx(pal[0]); u = slice(max(0, x0 - 9), x0); a[y, u] = np.where((B[y, u] > .5)[:, None], hx(pal[0]), a[y, u]); u = slice(x1, min(w, x1 + 9)); a[y, u] = np.where((B[y, u] > .5)[:, None], hx(pal[0]), a[y, u])
@katman('avlu_gok')
def _():
    a = gecis((0x131a38, 0x18234a, 0x20305c, 0x2b416f, 0x3a5684, 0x4d6e9a, 0x6285ae, 0x7599bd, 0x5c7fa8), (0, 30, 60, 90, 118, 144, 168, 194, 240)); y, x = np.mgrid[0:250, 0:445]; rg = RS(8)
    for _ in range(90): u, v = rg.randint(445), int(rg.rand() ** 1.7 * 120); a[v, u] = hx(0xb8cce4 if rg.rand() < .25 else 0x4f6c98)
    d = np.hypot(x - 322, y - 66); a[(np.abs(d - 64) < 1.6) & (b4(250, 445) > .5)] = hx(0x6285ae); a[(np.abs(d - 64) < 4) & (b4(250, 445) > .8)] = hx(0x4d6e9a)
    ay(a, 322, 66, 33, (0x9cb4cf, 0xbccfe2, 0x8aa4c4), ((18, .74, 0x3a5684), (10, .45, 0x4d6e9a), (4, .3, 0x6285ae)), ((-.3, -.12, .2), (.2, .3, .26), (.34, -.34, .13), (-.16, .46, .12), (-.02, -.5, .1), (.5, .06, .1)))
    ince_bulut(a, rg, ((70, 250, 150), (88, 350, 170), (44, 400, 90), (110, 90, 190), (128, 230, 150), (30, 120, 90), (146, 390, 130)), (0x33507e, 0x54749e)); return dolu(a)
def zirve(s, cx, ust, alt, g, rg, m='tas', kar='ortu', t=(1, 2, 3, 4), karsinir=.62, dik=.9, yiv=7, kir=1.):   # sivri dağ: kırık sırt, ışıklı sağ yüz, yamaçtan inen oluklar, tepede kar
    h = alt - ust; w = int(g * 1.15) + 10; a = np.zeros((h, 2 * w), np.uint8); X = np.arange(2 * w) - w; n = gurultu(256, 256, yiv, rg.randint(99)); n2 = gurultu(256, 256, yiv * 3, rg.randint(99)); M, O = N[m], N[kar]
    def kirik(k, g_): v = np.interp(np.arange(h), np.arange(0, h + g_, g_), np.concatenate([[0], rg.uniform(-k, k, len(np.arange(0, h + g_, g_)) - 1)])); return v
    e, ks, ys = kirik(g * .13 * kir, 13) + kirik(3 * kir, 5), kirik(g * .09 * kir, 11) + kirik(2 * kir, 4), kirik(g * .09 * kir, 12) + kirik(2 * kir, 4)
    for y in range(h):
        u = (y + 1.) / h; q = g * u ** dik; sol, sag, sr = -q + ks[y] * min(1, u * 4), q * .92 + ys[y] * min(1, u * 4), e[y] * min(1, u * 3); ic = (X >= sol) & (X <= sag); r = X > sr; k1, k2 = (X - y * .5).astype(int) % 256, (X + y * .52).astype(int) % 256; v = np.where(r, n[k1, y // 4 % 256], n[k2, (y // 4 + 90) % 256]); v2 = np.where(r, n2[k1, y // 3 % 256], n2[k2, y // 3 % 256]); k = u + (v2 - .5) * .55 + (v - .5) * .3 < karsinir
        a[y] = np.where(ic, np.where(r, np.where(k & (v < .66), O + (4 if y < 4 else 3), M + t[3] - (v > .58)), np.where(k & (v > .52), O + 2, M + t[1] - (v < .36))), 0)
    s.yap(a, cx - w, ust)
def buzsac(s, x0, x1, y, b, rg, yog=.7, t=3):   # saçaktan sarkan buz
    x = x0
    while x < x1:
        if rg.rand() < yog: h = rg.randint(max(2, b // 3), b + 1); [s.kut(x + i, y, 1, max(1, int(h * (1 - abs(i - 1) * .45))), N['buz'] + t - (i == 0)) for i in range(3)]; s.kut(x + 1, y + h - 1, 1, 1, N['buz'] + t + 2)
        x += rg.randint(3, 6)
def mazgal(s, x0, x1, y, m='duvar', t=3, en=14, bos=9, h=10, kar=1):   # mazgallı siper; üstünde kar
    x = x0
    while x < x1 - 3: w = min(en, x1 - x); s.kut(x, y - h, w, h, N[m] + t); s.kut(x + w - 2, y - h, 2, h, N[m] + t + 1); s.kut(x, y - h, 1, h, N[m] + t - 1); kar and (s.kut(x - 1, y - h - 2, w + 2, 3, N['ortu'] + 4), s.kut(x, y - h - 3, w - 2, 1, N['ortu'] + 5)); x += en + bos
def kule(s, x, ust, zem, g, rg, m='duvar', t=2, stil='kesme', cati=0, pencere=(), kar=1):   # taş kule: örgü, köşe ışığı, silme; cati: sivri külahın boyu
    h = zem - ust; a = dokula(stil, m, g, h, rg, t); D = N[m]; a[:, :3] = np.minimum(a[:, :3], D + t - 1); a[:, -4:] = D + t + 1; a[:, -1] = D + t + 2; s.yap(a, x - g // 2, ust)
    for y in (ust, *range(ust + 58, zem - 20, 62)): s.kut(x - g // 2 - 3, y, g + 6, 5, D + t + 1); s.kut(x - g // 2 - 3, y, g + 6, 1, D + t + 2); s.kut(x - g // 2 - 3, y + 5, g + 6, 1, D + 1); kar and (s.kut(x - g // 2 - 3, y - 1, g + 6, 2, N['ortu'] + 4), buzsac(s, x - g // 2 - 2, x + g // 2 + 2, y + 5, 9, rg, .5))
    if cati:
        w = g // 2 + 5; [s.kut(x - int(w * (i / cati) ** .92) - 1, ust - cati + i, 2 * int(w * (i / cati) ** .92) + 2, 1, D + t - 1) for i in range(cati)]; k = lambda i: int(w * (i / cati) ** .92)
        for i in range(cati): y = ust - cati + i; q = int(k(i) * (.15 + .25 * math.sin(i * .35))); s.kut(x + q, y, max(1, k(i) - q + 1), 1, N['ortu'] + (4 if kar and (i % 13) < 9 else 3) if kar else D + t + 1); kar and i % 9 == 0 and s.kut(x - k(i), y, max(2, k(i) // 2), 2, N['ortu'] + 3)
        s.kut(x, ust - cati - 12, 1, 13, D + t); s.kut(x - 2, ust - cati - 8, 5, 1, D + t)
    for px_, py, pw, ph, i in pencere:
        q = kemer(ph + 3, pw + 6, pw / 2. + 3, ph + 3, pw, ph, pw * .8); b = np.zeros(q.shape, np.uint8); b[sisir(q, 1) & ~q] = D + t + 2; b[q] = N['cam'] + 6 if i else N['gece'] + 3; b[q & (np.arange(pw + 6)[None] == pw // 2 + 3)] = D + 1; s.yap(b, x + px_ - pw // 2 - 3, py); i and s.isik(x + px_, py + ph // 2, 26, 1.4)
def can(r, buz=1):   # donmuş dev çan. Kök: askının üstü
    T = Ciz(2 * r + 24, int(r * 2.6) + 20, ky=int(r * 2.6) + 16, seed=3); T.torna(0, [(-r * 2.1, r * 1.08), (-r * 1.96, r * 1.12), (-r * 1.8, r * .98), (-r * 1.3, r * .74), (-r * .7, r * .64), (-r * .34, r * .5), (-r * .2, r * .2)], 'altin', 0, -.1); T.torna(0, [(-r * 1.62, r * .9), (-r * 1.52, r * .88)], 'altin', 1, .1); T.torna(0, [(-r * .72, r * .68), (-r * .64, r * .67)], 'altin', 1, .1); T.kapsul((0, 0), (0, -r * .3), r * .14, r * .14, 'demir', 2); T.elips((1, -r * 2.2), r * .2, r * .24, 'demir', -2)
    if buz: T.cokgen([(-r * .62, -r * .6), (-r * .44, -r * .26), (r * .4, -r * .3), (r * .5, -r * .62), (r * .2, -r * .8), (-r * .1, -r * .66), (-r * .4, -r * 1.02)], 'buz', 2, 40); T.cokgen([(-r * .3, -r * .3), (r * .36, -r * .34), (r * .1, -r * .56)], 'buz', 3, 41); [T.cokgen([(x * r - 2, -r * 2), (x * r + 2, -r * 2), (x * r, -r * (2 + b))], 'buz', 2 + (i % 2), 42) for i, (x, b) in enumerate(((-.9, .5), (-.6, .3), (-.3, .62), (.1, .34), (.5, .5), (.84, .26)))]
    return T
@katman('avlu_uzak')
def _():   # karlı dağlar, kale surları, donmuş çan kulesi
    s = Kat('avlu', 640, 330, 6); D, zem, rg = N['duvar'], 226, s.rg
    for x, u, g in ((40, 112, 84), (150, 84, 104), (262, 124, 78), (356, 96, 98), (560, 104, 92), (470, 130, 70), (636, 126, 60)): zirve(s, x, u, zem + 12, g, rg)
    n = s.a.copy(); s.a[:] = 0
    for x0, x1, y in ((-20, 118, 176), (118, 236, 186), (236, 392, 178), (470, 640, 182)): a = dokula('kesme', 'duvar', x1 - x0, zem + 6 - y, rg, 2); s.yap(a, x0, y); mazgal(s, x0, x1, y); s.kut(x0, y + 5, x1 - x0, 2, D + 3); [s.kut(x, y + 16, 2, 9, N['gece'] + 3) for x in range(x0 + 12, x1 - 6, 30)]
    kule(s, 118, 138, zem + 4, 34, rg, cati=46, pencere=((0, 156, 6, 14, 1),)); kule(s, 236, 150, zem + 4, 28, rg, cati=38, pencere=((0, 168, 5, 12, 0),)); kule(s, 548, 146, zem + 4, 30, rg, cati=42, pencere=((0, 164, 5, 12, 1),)); kule(s, 20, 152, zem + 4, 26, rg, pencere=((0, 172, 5, 12, 0),)); mazgal(s, 5, 36, 152, en=8, bos=4, h=7)
    x = 430; kule(s, x, 128, zem + 4, 66, rg, pencere=((-14, 176, 7, 18, 0), (14, 176, 7, 18, 1), (0, 142, 9, 20, 0))); w, y0, y1 = 58, 66, 128   # çan katı
    a = dokula('kesme', 'duvar', w, y1 - y0, rg, 2); a[:, -4:] = D + 3; a[:, -1] = D + 4; a[:, :3] = D + 1; m = kemer(y1 - y0, w, w / 2., y1 - y0 - 6, 38, 48, 22); r = sisir(m, 3) & ~m; a[r] = D + 4; a[m] = 0; s.yap(a, x - w // 2, y0); s.koy(can(14), x, y0 + 12); s.kut(x - 19, y0 + 11, 38, 3, N['odun'] + 3); s.kut(x - w // 2 - 4, y1 - 6, w + 8, 6, D + 3); s.kut(x - w // 2 - 4, y1 - 8, w + 8, 3, N['ortu'] + 4); buzsac(s, x - w // 2 - 3, x + w // 2 + 3, y1, 16, rg, .8)
    kule(s, x, y0 - 5, y0, w + 6, rg, cati=54); buzsac(s, x - w // 2 - 2, x + w // 2 + 2, y0, 13, rg, .75); [kule(s, x + e, y0 - 8, y0, 8, rg, cati=20) for e in (-32, 32)]
    for i, (dx, b, g) in enumerate(((-33, 74, 7), (-27, 46, 5), (28, 58, 6))): [s.kut(x + dx - max(1, int(g * (1 - (q / b) ** 1.6) / 2)), y1 + 2 + q, max(2, int(g * (1 - (q / b) ** 1.6))), 1, N['buz'] + 3) or s.kut(x + dx, y1 + 2 + q, 1, 1, N['buz'] + 5) for q in range(b)]   # kuleden inen buz
    k = s.a > 0; s.F = np.where(k, .2 * np.clip((s.Y - 150) / 76., 0, 1), .1 + .3 * np.clip((s.Y - 110) / 90., 0, 1)); s.a = np.where(k, s.a, n); y = s.dalga(zem, (2, 3, 0), (5, 2, 1)); m = s.Y >= y; s.a[m] = N['ortu'] + 3; s.a[(s.Y >= y) & (s.Y < y + 2)] = N['ortu'] + 4; s.a[s.Y > y + 26] = N['ortu'] + 2; s.F[m] = .1; s.D = np.clip((s.Y - 246) / 84., 0, .7); return s.bitir(0x5d80aa, .42)
def dev_agac(b, seed, tm, kal=1., yat=0, kok=5, kar=(6, 5, 3)):   # b piksel boyunda yaşlı kuru ağaç
    T = Ciz(int(b * 1.35), int(b * 1.2) + 10, kx=int(b * .66), seed=seed); rg = T.rg; m = 'bitki'; r = b * .068 * kal
    for a, L in ((196, .16), (222, .1), (-14, .17), (-40, .11), (250, .06))[:kok]: k = (math.cos(math.radians(a)) * r * .7, r * .5); q = top(k, yon(a, L * b)); T.kapsul(k, (q[0], max(-1, q[1] * .2)), r * .55, 1.2, m, 2)
    P = [(yat * b * u * u + rg.uniform(-1, 1) * r * .4, b * u * .48 + 1, r * (1 - .42 * u ** .8)) for u in np.linspace(0, 1, 6)]; karo.govde(T, P, m); q = P[-1][:2]; o = P[3][:2]; c = P[-1][2]
    for (x, y), a, L, g, n in ((q, 124, .165, .7, 4), (top(q, (1, 0)), 58, .18, .74, 4), (q, 92, .15, .56, 3), (o, 22, .13, .52, 3), (P[2][:2], 160, .1, .42, 2), (P[4][:2], 148, .13, .5, 3)): dal(T, (x, y), a + yat * -30, L * b, g * c, m, -1, n, rg, .16)
    r = min(r, 9.) * .8; T.parla([top(P[2][:2], (x * r * .3, h * r * .5)) for x, h in ((-1, -1.6), (.8, -1.8), (1.3, 0), (.6, 1.8), (-.8, 1.4))], 'gece', 1, 40); karo.ortule(T, tm, kal=3, esik=4, t=kar); T.taban = 0; T.tek = 1; return T
def tekparca(a):   # gövdeye bağlı olmayan kırıntıları at (kopuk dal uçları havada çizgi gibi duruyordu)
    m = a > 0; g = m.copy(); g[:len(m) * 2 // 3] = False
    while 1:
        p = np.pad(g, 1); p = p[:-2] | p[1:-1] | p[2:]; h = m & (p[:, :-2] | p[:, 1:-1] | p[:, 2:])
        if (h == g).all(): return np.where(g, a, 0).astype(a.dtype)
        g = h
def koyT(s, T, x, y, kis=0): a, kx, ky = T.dizin(getattr(T, 'taban', None)); a = T.son(a, kx, ky) if hasattr(T, 'son') else a; a = tekparca(a) if getattr(T, 'tek', 0) else a; s.yap(a, x - kx, y - ky)
def karlik(s, zem, L, son):   # üst üste binen kar sırtları: ışığa bakan yamaçta kalın açık kenar, ötekinde gölge. L = [(zem'den aşağı, dalgalar, ton)]; son'dan aşağısı taş
    O = N['ortu']
    for i, (dy, w, t) in enumerate(L):
        y = s.dalga(zem + dy, *w); e = (np.roll(y, -4).astype(float) - np.roll(y, 4)) / 8.; m = s.Y >= y; s.a[m] = O + t; s.a[m & (s.Y < y + np.clip(-e * 60, 0, 7).round())] = O + max(1, t - 1); s.a[m & (s.Y < y + np.where(e > .02, 3, np.where(e > -.12, 2, 1)))] = O + t + 1; i == 0 and s.a.__setitem__(m & (s.Y < y + 1) & (e > -.12), O + min(5, t + 2))
        if i == 0: y0 = y
    s.a[s.Y > y0 + son] = N['tas'] + 1; return y0
@katman('avlu_orta')
def _():   # karlı iç avlu: kapı kulesi, sur, kırık duvar, kuru ağaçlar
    s = Kat('avlu', 640, 370, 9); D, zem, rg = N['duvar'], 262, s.rg
    koyT(s, dev_agac(150, 4, 'avlu'), 486, zem + 2); koyT(s, dev_agac(120, 9, 'avlu', yat=-.12), 614, zem + 2)
    for x0, x1, y, k in ((-40, 214, 190, 1), (376, 440, 208, 1)): a = dokula('kesme', 'duvar', x1 - x0, zem + 6 - y, rg, 3); s.yap(a, x0, y); mazgal(s, x0, x1, y, t=3, en=18, bos=11, h=13); s.kut(x0, y + 6, x1 - x0, 3, D + 4); s.kut(x0, y + 9, x1 - x0, 1, D + 2); buzsac(s, x0, x1, y + 9, 10, rg, .45)
    for i in range(4):   # sur dibinde kör kemerler
        x = 4 + i * 52; m = kemer(60, 46, 23, 60, 30, 52, 20); a = np.zeros(m.shape, np.uint8); r = sisir(m, 4) & ~m; a[r] = D + 4; a[r & kay(m, 0, 1)] = D + 5; a[m] = D + 1; a[m & ~kay(m, 4, 4)] = N['gece'] + 4; s.yap(a, x - 8, zem + 2 - 60); buzsac(s, x + 2, x + 28, zem - 48, 12, rg, .7)
    for x0, w, y in ((440, 44, 226), (484, 30, 240), (560, 34, 236), (594, 60, 222)): a = dokula('kesme', 'duvar', w, zem + 6 - y, rg, 3); k = karo.duvar_tepe('avlu', w, rg); yy = np.arange(a.shape[0])[:, None]; a[yy < k // 2] = 0; a = karo.kaplama('ortu', 3, 1, t=(6, 5, 4))(a, 0, 0); s.yap(a, x0, y)
    a = dokula('kesme', 'duvar', 110, zem + 6 - 136, rg, 3); m = kemer(a.shape[0], 110, 55, a.shape[0], 66, 94, 40); r = sisir(m, 8) & ~m; a[r] = D + 4; karo.orgu(a, r, 55, a.shape[0], 40, 94, D, 4); a[m] = 0; q = m & ~kay(m, 6, 8); a[q] = D + 1; X, Y = np.meshgrid(np.arange(110), np.arange(a.shape[0])); p = m & ~q & (Y < 92) & ((X % 11 < 2) | (Y % 13 < 2)); a[p] = N['demir'] + 2; a[p & (X % 11 == 1)] = N['demir'] + 3; a[m & (Y >= 92) & (Y < 99) & (X % 11 < 2)] = N['demir'] + 4   # yarı inmiş parmaklık
    s.yap(a, 240, 136); mazgal(s, 240, 350, 136, t=3, en=16, bos=9, h=12); s.kut(240, 141, 110, 3, D + 4); buzsac(s, 262, 328, 178, 14, rg, .6)
    for x, sd in ((226, 3), (364, 5)): kule(s, x, 116, zem + 4, 48, rg, t=3, pencere=((0, 196, 7, 20, x == 364), (0, 142, 7, 18, 0))); s.kut(x - 29, 108, 58, 9, D + 3); s.kut(x - 29, 108, 58, 1, D + 5); [s.kut(x - 27 + i * 9, 117, 5, 5, D + 2) for i in range(6)]; mazgal(s, x - 29, x + 29, 108, t=3, en=12, bos=7, h=12); buzsac(s, x - 27, x + 27, 122, 14, rg, .55)
    y = karlik(s, zem, [(-1, ((2, 2, 0), (5, 3, 1), (11, 1.4, 2)), 3), (15, ((3, 5, 2), (4, 3, 0), (7, 2, 1)), 3), (32, ((2, 6, 4), (5, 4, 2)), 2), (50, ((3, 6, 1), (4, 4, 3)), 1)], 78); s.D = np.clip((s.Y - 284) / 76., 0, .85); s.F = np.clip((s.Y - 190) / 80., 0, 1) * .16 * (s.Y < y); return s.bitir(0x34507e, .36)
@katman('avlu_yakin')
def _():   # karanlık önler: kar yüklü ağaçlar, demir çit, fener direği
    s = Kat('avlu', 800, 420, 12); zem, rg = 292, s.rg
    koyT(s, dev_agac(236, 11, 'avlu', yat=.06, kar=(5, 4, 2)), 120, zem + 3); koyT(s, dev_agac(200, 23, 'avlu', yat=-.1, kar=(5, 4, 2)), 566, zem + 3)
    for x in (236, 284, 332, 660, 708): s.koy(sus_al('avlu', 'cit', 160), x, zem + 2)
    for x, y0 in ((404, 226), (756, 232)): kule(s, x, y0, zem + 4, 20, rg, m='tas', t=2); s.kut(x - 14, y0 - 6, 28, 6, N['tas'] + 3); s.kut(x - 12, y0 - 10, 24, 4, N['ortu'] + 4); s.kut(x - 8, y0 - 12, 14, 2, N['ortu'] + 5)
    y = karlik(s, zem, [(0, ((2, 4, 1), (5, 3, 0), (9, 2, 2)), 2), (18, ((3, 6, 0), (4, 4, 2), (7, 2, 1)), 2), (38, ((2, 7, 3), (5, 4, 1)), 1)], 66); s.D = np.clip((s.Y - 300) / 90., 0, .9); return s.bitir(0x111a36, .5, k=.9)
# ----- manastir: Batık Manastır. Simge: suya gömülmüş sütunlar, gül pencereden süzülen huzme
def gul(R, renk):   # gül pencere: (2R+13)² renk dizisi + maske; 12 yaprak, ara gözler, göbek. renk: taş koyu/orta/açık, kurşun, camlar…
    n = 2 * R + 13; y, x = np.mgrid[0:n, 0:n] - n // 2; r = np.hypot(x, y); t = np.arctan2(-y, x); a = np.zeros((n, n), int); isk = (x * .45 - y * .9) / np.maximum(r, 1); a[r <= R + 5] = 2; a[(r <= R + 5) & (isk > .5)] = 3; a[(r <= R + 5) & (isk < -.4)] = 1; a[(r <= R + 1.6)] = 1; a[r <= R] = 2
    for i in range(12):
        q = t - math.pi / 6 * i; u, v = r * np.cos(q), r * np.sin(q); w = np.interp(u, (R * .3, R * .72), (R * .045, R * .17)); m = ((u > R * .32) & (u <= R * .72) & (np.abs(v) <= w)) | (np.hypot(u - R * .72, v) <= R * .17); c = 5 + (i * 5) % 4; a[m] = c; a[m & (np.abs(u - R * .56) < .6)] = 4; a[m & (np.abs(u - R * .74) < .6)] = 4; a[m & (np.hypot(u - R * .73, v) < R * .075)] = 5 + (i * 5 + 2) % 4; q = t - math.pi / 6 * (i + .5); u, v = r * np.cos(q), r * np.sin(q); a[np.hypot(u - R * .9, v) <= R * .065] = 5 + (i + 1) % 4
    a[r <= R * .27] = 3; a[r <= R * .235] = 4
    for i in range(6): q = t - math.pi / 3 * i; u, v = r * np.cos(q), r * np.sin(q); a[np.hypot(u - R * .13, v) <= R * .085] = 5 + i % 2 * 2
    a[r <= R * .06] = 9; return np.array([(0, 0, 0)] + [hx(c) for c in renk], np.uint8)[a], a
def huzme(h, w, L):   # eğik ışık huzmeleri: L = (üst x, üst y, genişlik, eğim, açılma, güç); döner alan
    y, x = np.mgrid[0:h, 0:w].astype(float); r = np.zeros((h, w))
    for x0, y0, g, e, ac, k in L: d = y - y0; c = x0 + e * d; q = np.abs(x - c) / (g / 2. + ac * np.maximum(d, 0)); r += np.where(d > 0, np.clip((1 - q) * 3.2, 0, 1) * k * np.clip(1 - d / 230., .2, 1), 0)
    return r
@katman('manastir_gok')
def _():
    cx, cy, R = 304, 82, 46; y, x = np.mgrid[0:250, 0:445]; d = np.hypot(x - cx, y - cy); ek = huzme(250, 445, [(cx + o, cy + k, g, -.86, .045, .95) for o, k, g in ((-34, -8, 15), (-8, -26, 22), (22, -18, 17), (36, 6, 9))]) + np.clip(1 - d / 112., 0, 1) * 2.1
    a = gecis((0x07101a, 0x091721, 0x0c2029, 0x102b34, 0x153840, 0x1c484d, 0x24595b, 0x2e6c69, 0x3c8078), (0, 40, 84, 126, 170, 330, 400, 500, 600), ek=ek * (y < 186)); s = y >= 186; r = RS(4)
    for i in range(64):   # sudaki yansı: huzmenin ve pencerenin kırık çizgileri
        j = 186 + i; k = max(0, 185 - int(i * 1.5)); o = int(round(2.4 * math.sin(i * .8) + 1.5 * math.sin(i * 2.1))); a[j] = (np.roll(a[k], o, 0) * .6).astype(np.uint8)
        for _ in range(4): u, L = r.randint(445), r.randint(5, 30) * (1 if i < 30 else 2) // 2; g = i % 3 == 0; g and a.__setitem__((j, slice(u, u + L)), hx(0x2e6c69 if abs(u - 250 + i) < 70 else 0x153840))
    c, m = gul(R, (0x0c1c26, 0x16313a, 0x2a5252, 0x0a1820, 0x3a9a84, 0x7a9a4c, 0x3f78a4, 0x5fb892, 0xd8f4c4)); n = len(m); o = slice(cy - n // 2, cy - n // 2 + n), slice(cx - n // 2, cx - n // 2 + n); a[o][m > 0] = c[m > 0]
    for i, y0 in enumerate((100, 128, 150)): k = kemer(250, 445, (52, 150, 408)[i], 186, 34, 186 - y0, 34) & ~s; a[k] = np.maximum(a[k], np.array(hx(0x102b34)) * (1 + 0 * i)).astype(np.uint8)
    return dolu(a)
def yansit(s, y0, rg, k=1.2, kis=1, renk=(3, 2, 1), cizgi_=3., sis=-.24, der=76):   # y0 satırından aşağısı su: üstünün kırık yansısı + yatay ışıltılar
    S = N['sivi']; b = s.a.copy()
    for i in range(s.h - y0):
        q = y0 - 1 - int(i * k); r = np.roll(b[q], int(round(1.7 * math.sin(i * .85) + 1.1 * math.sin(i * 2.3)))) if q > 0 else np.zeros(s.w, np.uint8); d = S + renk[min(len(renk) - 1, i // 22)]; t = r % 8; s.a[y0 + i] = np.where((r > 0) & (i < der), np.where(t > kis + 1, r - kis, r // 8 * 8 + 1), d)
        if i % 3 == 0:
            for _ in range(int(cizgi_ * s.w / 160. * max(.3, 1 - i / 90.))): u, L = rg.randint(s.w), rg.randint(4, 12 + i // 2); s.a[y0 + i, np.arange(u, u + L) % s.w] = S + (4 if i < 34 else 3)
    s.a[y0] = S + 5; s.a[y0 + 1, gurultu(1, s.w, 16, 3)[0] > .45] = S + 4; s.F[y0:] = sis; s.D[y0:] += np.clip((np.arange(s.h - y0) - 20) / 90., 0, .75)[:, None]
def yosunperde(s, x0, x1, y, b, rg, yog=.5, t=2, m='ortu'):   # sarkan yosun: öbek öbek ince şeritler
    g = gurultu(1, 256, 16, rg.randint(99))[0]
    for x in range(int(x0), int(x1)):
        if rg.rand() < yog * (.35 + 1.1 * g[x % 256]): L = int(b * rg.uniform(.25, 1) * (.3 + g[x % 256])); u = 0.; [s.kut(x + int(u), y + i, 1, 4, N[m] + t - (i > L * .6) + (rg.rand() < .2)) for i in range(0, max(1, L), 4)]; s.kut(x, y + max(1, L), 1, 1, N[m] + t + 1)
def tasicam(w, h, rg, tur=0):   # gotik pencere: iki mızrak göz + tepe gülü; camı temanın 'cam' tonları. Döner dizin (çerçevesiz)
    C, T = N['cam'], N['duvar']; m = kemer(h, w, w / 2., h, w, h, w * .84); a = np.zeros((h, w), np.uint8); y, x = np.mgrid[0:h, 0:w]; a[m] = T + 4; g = (w - 6) / 2.; ust = int(w * .62)
    for i in (0, 1):
        q = kemer(h, w, 1.5 + g / 2 + i * (g + 3), h, g, h - ust, g * .8); X = x - int(1.5 + g / 2 + i * (g + 3)); p, r = (X + y) // 7, (X - y) // 7; u = np.where((p + r) % 4 == 0, 2, np.where((p - r) % 5 == 0, 4, np.where((p - r) % 5 == 2, 6 if i else 5, 3))); a[q] = (C + u)[q]; a[q & (((X + y) % 7 == 0) | ((X - y) % 7 == 0))] = C + 1; a[q & (y % 21 == 3)] = C + 1
    q = np.hypot(x + .5 - w / 2., y - ust + w * .17) <= w * .19; a[q] = C + 5; a[np.hypot(x + .5 - w / 2., y - ust + w * .17) <= w * .1] = C + 6; return a
@katman('manastir_uzak')
def _():   # batık nef: sivri kemerler, üstte üçlü galeri ve vitraylar, yansıyan su
    s = Kat('manastir', 640, 330, 7); D, zem, w, rg = N['duvar'], 208, 128, s.rg
    for i in range(5):
        kemergoz(s, i * w, w, zem, 152, 88, 34, rg, kal=6, ic=7); x = i * w + w // 2
        for k in (-1, 0, 1): q = kemer(26, 18, 9, 26, 13, 22, 10); a = np.where(q, N['gece'] + 4, 0).astype(np.uint8); a[sisir(q, 1) & ~q] = D + 4; s.yap(a, x - 9 + k * 24, 52)
        a = tasicam(34, 52, rg); b = np.pad(a, 3); r = sisir(b > 0, 3) & (b == 0); b[r] = D + 4; s.yap(b, x - 20, -12)
        if i in (1, 3): s.isik(x, 20, 58, 1.6, 1)
    for i in range(5):
        ayakla(s, i * w, 140, zem, 22, yiv=2); ayakla(s, i * w, 0, 140, 12, bas=0, yiv=1); [s.kut(i * w - 14, y, 28, 3, D + t) for y, t in ((46, 5), (80, 5))]; yosunperde(s, i * w - 13, i * w + 14, 146, 26, rg, .6)
    s.kut(0, 80, 640, 3, D + 4); s.kut(0, 83, 640, 1, D + 1); s.kut(0, 46, 640, 3, D + 4); s.kut(0, 49, 640, 1, D + 1); yosunperde(s, 0, 640, 84, 18, rg, .22); s.F = np.clip((s.Y - 90) / 120., 0, 1) * .16; s.D = np.clip((30 - s.Y) / 90., 0, .4); yansit(s, zem, rg); return s.bitir(0x1f5a5a, .4)
def dev_sutun(tm, r, H, seed=1, kirik=0, yos=1, yiv=(-60, -38, -15, 15, 38, 60), kay_=-.06):   # kalın yivli sütun; kirik: tepesi kopuk
    T = Ciz(int(r * 4.4), H + 8, ky=2, seed=seed); rg = T.rg; q = r / 10.6; P0 = [(0, 16 * q), (4 * q, 16 * q), (5 * q, 13 * q), (8 * q, 14 * q), (10 * q, 13.6 * q), (12 * q, 11.4 * q)]; P1 = [(0, 17 * q), (5 * q, 17 * q), (6 * q, 13.6 * q), (10 * q, 14.6 * q), (16 * q, 11.4 * q), (18 * q, 11.8 * q), (19.5 * q, 10.6 * q)]
    alt, ust, g = karo.govde_sutun(T, H, P0, r, P1 if not kirik else [(0, r), (1, r)], yiv=yiv, ek=46, kay=kay_)
    if not kirik: kutu(T, -18 * q, H - 5 * q, 18 * q, H, z=30); [T.elips((x * q, H - 11 * q), 3 * q, 4.4 * q, 'tas', 24, kay=-.1) for x in (-10, -3.4, 3.4, 10)]
    else: T.sil([(-r * 2, H + 9), (-r * 1.2, H - 6 * q), (-r * .7, H - 14 * q), (-r * .3, H - 9 * q), (0, H - 17 * q), (r * .5, H - 6 * q), (r * .8, H - 10 * q), (r * 1.3, H - 2), (r * 2, H + 9)])
    [T.catlak(rg.uniform(-r * .5, r * .5), H * u, -80, 26 * q) for u in (.35, .62, .85)]
    if yos:
        a, y = rg.uniform(0, 6), alt
        while y < ust - (r * 2.2 if kirik else 0): x = math.sin(a) * r * .92; T.kapsul((x, y), (math.sin(a + .5) * r * .92, y + 9), 1.3, 1.3, 'bitki', r + 1 if math.cos(a) > -.1 else -30); math.cos(a) > -.1 and rg.rand() < .7 and T.elips((x + rg.uniform(-2, 2), y + 3), 3.2, 2.3, 'ortu', r + 4, rg.uniform(-40, 40)); a += .5; y += 9
    T.kenarkir(8, 2.4, 14); karo.ortule(T, tm, yog=.7); return T
def aziz(tm, k=1.5, H=0, seed=2):   # suya gömülü başlıklı aziz, arkasında kırık taş hale
    T = Ciz(int(56 * k), int(72 * k) + H, ky=4, seed=seed); H and karo.kaide(T, 26 * k * .7, H, z=-4); karo.kesis(T, H, k); c = (0, H + 47 * k); halka(T, c, 14 * k, 14 * k, 2.4 * k, 'tas', -6); T.sil([top(c, yon(a, r * k)) for a, r in ((18, 10), (12, 17), (50, 18), (44, 10))]); T.catlak(-4, H + 30 * k, -80, 30); T.kenarkir(7, 2.); karo.ortule(T, tm, yog=.8); return T
@katman('manastir_orta')
def _():   # suya gömülü sütunlar, yıkık kemer, aziz heykeli, titreşimli ışık huzmesi
    s = Kat('manastir', 640, 370, 10); D, zem, rg = N['duvar'], 250, s.rg; f = huzme(370, 640, [(300, 0, 46, -.62, .06, .5), (392, 0, 24, -.62, .05, .42), (90, 0, 34, -.62, .05, .4)]); k = (f > b4(370, 640) * 1.15 + .12) & (s.Y < zem); s.a[k] = N['sivi'] + 4; hz = k.copy()
    a = np.zeros((zem, 262), np.uint8); m = kemer(zem, 262, 131, zem, 196, 176, 128); r = sisir(m, 13) & ~m; a[r] = N['tas'] + 2; karo.orgu(a, r, 131, zem, 128, 176, N['tas'], 3, adim=6); e = r & ~kay(r, 0, -2); a[e] = N['tas'] + 3; e = r & ~kay(r, 2, 0); a[e] = N['tas'] + 4; e = r & ~kay(r, 0, 2); a[e] = N['tas'] + 1; X, Y = np.meshgrid(np.arange(262), np.arange(zem)); kr = (X > 150) & (Y < 96 + (X - 150) * .2 + 7 * np.sin(X * .7) + 5 * np.sin(X * 1.9)); a[kr] = 0; a[Y > 142] = 0; b = karo.kaplama('ortu', 2, 0, .7, (4, 3, 2), .3)(a, 0, 0); s.yap(b, 26, 0)
    for x, r, H, kr, sd in ((46, 15, 110, 0, 3), (268, 15, 118, 0, 5), (178, 12, 62, 1, 7), (394, 14, 128, 1, 9), (560, 17, 262, 0, 11)): koyT(s, dev_sutun('manastir', r, H, sd, kr), x, zem + 4)
    T = Ciz(130, 60, ky=16, kx=20, seed=4); T.torna(0, [(0, 13), (6, 14), (8, 12.6), (92, 12), (95, 12)], 'tas', 0, -.05, o=(0, 8), a=7); [cizik(T, (4, y), (90, y + 11), d=-1) for y in (2, 7, 13, 18)]; T.sil([(88, 40), (93, 26), (87, 22), (92, 14), (86, 8), (110, -4), (120, 40)]); T.kenarkir(6, 2.2); karo.ortule(T, 'manastir', yog=.8); koyT(s, T, 432, zem + 5)
    koyT(s, aziz('manastir'), 330, zem + 14); yosunperde(s, 30, 184, 86, 40, rg, .34); [yosunperde(s, x - 24, x + 24, y, 34, rg, .55) for x, y in ((46, zem - 104), (268, zem - 112), (560, 6), (560, 22))]
    s.F = np.where(hz & (s.a == N['sivi'] + 4), .1, np.clip((s.Y - 130) / 130., 0, 1) * .16); s.D = np.clip((14 - s.Y) / 60., 0, .4); yansit(s, zem, rg, k=1.1, sis=-.2); return s.bitir(0x174a4c, .3)
@katman('manastir_yakin')
def _():   # karanlık önler: kalın sütunlar, yosun perdeleri, su otları
    s = Kat('manastir', 800, 420, 14); D, zem, rg = N['tas'], 288, s.rg
    for x, r, H, kr, sd in ((96, 21, 292, 0, 4), (514, 22, 292, 0, 6), (640, 17, 96, 1, 8), (300, 15, 58, 1, 2)): koyT(s, dev_sutun('manastir', r, H, sd, kr, kay_=-.12), x, zem + 4)
    for x0, x1, y, b in ((60, 134, 30, 60), (476, 552, 30, 66), (180, 330, 0, 92), (356, 430, 0, 60), (590, 780, 0, 84)): yosunperde(s, x0, x1, y, b, rg, .42, t=1); y == 0 and s.kut(x0 - 6, 0, x1 - x0 + 12, 4, D + 1)
    T = sus_al('mahzen', 'zincir', 48)
    for x in (230, 244, 394, 690, 706, 720): b = rg.randint(26, 64); q = [(x + 3 * math.sin(i * .13 + x), zem + 4 - i) for i in range(b)]; s.cizgi(q, N['bitki'] + 3, 2); s.cizgi(q[b // 2:], N['ortu'] + 2, 1); [s.cizgi([q[i], (q[i][0] + e * 7, q[i][1] - 6)], N['ortu'] + 2, 2) for i, e in zip(range(12, b, 11), (1, -1) * 9)]
    s.D = np.zeros((420, 800)); yansit(s, zem, rg, k=1., sis=0., renk=(2, 1, 1), der=60, cizgi_=2.2); return s.bitir(0x07141c, .5, k=.92)
# ----- ucurum: Darağacı Uçurumu. Simge: darağaçları ve asma köprü, altında bulut denizi
def kume(cx, cy, L, r, rg, h, w):   # parçalı bulut maskesi: yatık loblar, altı düze yakın, uçları tel tel
    y, x = np.mgrid[0:h, 0:w]; m = np.zeros((h, w), bool)
    for i in range(int(L / r * 1.9)): u = rg.uniform(-1, 1); q = r * (1.1 - abs(u) ** 1.4 * .85) * rg.uniform(.6, 1.15); m |= (np.hypot((x - cx - u * L / 2) / rg.uniform(1.5, 2.6), y - cy + q * .3) < q) & (y < cy + q * rg.uniform(.35, .6))
    for _ in range(5): u = rg.choice((-1, 1)); x0 = int(cx + u * L * rg.uniform(.3, .62)); q = rg.randint(10, 26); yy = int(cy - rg.randint(-3, 6)); m[max(0, yy):yy + rg.randint(1, 3), max(0, x0 - q):max(0, x0 + q)] = 1
    return m
@katman('ucurum_gok')
def _():
    y, x = np.mgrid[0:250, 0:445]; gx, gy = 306, 172; d = np.hypot((x - gx) * .62, (y - gy) * 1.25); a = gecis((0x11132c, 0x191b3c, 0x25234c, 0x37295a, 0x4e3160, 0x6c3c5c, 0x8c4a54, 0xac5e4a, 0xc67844, 0xd6924c), (0, 26, 54, 82, 106, 128, 146, 162, 178, 210), ek=np.clip(1 - d / 80., 0, 1) * 1.1); rg = RS(9); B = b4(250, 445)
    for _ in range(60): u, v = rg.randint(445), int(rg.rand() ** 1.6 * 74); a[v, u] = hx(0x8e84a8 if rg.rand() < .3 else 0x4c4470)
    g = np.hypot(x - gx, y - gy); a[(g < 32) & (B > .5)] = hx(0xd6924c); a[g < 23] = hx(0xe2aa5c); a[(g < 23) & (np.hypot(x - gx + 3, y - gy + 4) < 19)] = hx(0xeabd74)
    for y0, x0, L in ((166, 270, 92), (173, 300, 74), (179, 252, 120), (160, 322, 50)): [a.__setitem__((y0 + k, slice(x0 + k * 7, x0 + L - k * 9)), hx((0xbc684a, 0x9a5054)[k])) for k in (0, 1)]
    for cx, cy, L, r, p in ((60, 40, 170, 17, 0), (242, 26, 130, 12, 0), (416, 50, 150, 16, 0), (150, 86, 150, 10, 1), (352, 92, 170, 11, 1), (14, 112, 110, 8, 2), (238, 122, 140, 7, 2), (424, 130, 100, 7, 2), (120, 140, 90, 5, 2)):   # karnı ufuktan ışıklı
        k, o, u, e = ((0x1a1a3a, 0x241f47, 0x4a2f58, 0x8a4a54), (0x2b2450, 0x3c2c5a, 0x6e3e58, 0xb4664c), (0x46305c, 0x5a365c, 0x93504f, 0xd08a4c))[p]; m = kume(cx, cy, L, r, rg, 250, 445); z = lambda n: m & ~kay(m, -n, 0); a[m] = hx(k); a[m & ~kay(m, 2, 0) & (B > .45)] = hx(o); s1 = z(max(4, r)); a[s1 & (B > .4)] = hx(o); a[z(max(3, r // 2)) & (B > .3)] = hx(u); a[z(2)] = hx(u); a[z(1)] = hx(e); a[z(2) & (B > .6)] = hx(e)
    return dolu(a)
KUME = ((0, 1., .9), (-.52, .68, .62), (.56, .74, .6), (.16, .56, .6), (-.95, .4, .55), (1., .46, .55), (-.3, .38, .55), (.62, .3, .55), (-.7, .22, .5), (.1, .2, .6))
def kayalik(s, cx, ust, alt, g, rg, tepe=0., m='tas', t=2, yat=0., n=10):   # sivri kayalar kümesi: ortada uzun, yanlarda kısalan; önce arkadakiler. tepe: düz tepenin yarı eni
    w = int(g * 2) + 14; h = alt - ust + 4; a = np.zeros((h, 2 * w), np.uint8)
    if tepe > 20:   # düz tepeli yar: yan yana dört blok
        for dx in (-.74, .72, -.24, .26): b = sivri(w + dx * tepe, h, alt - ust - rg.randint(0, 3), g * .62, rg, N[m], t, dx * .04, tepe * .3, 1.1, (2 * w, h)); a = np.where(b > 0, b, a)
    for i, (dx, hf, bf) in enumerate(KUME[:n]):
        if i == 0 and tepe > 20: continue
        H = (alt - ust) * hf * (1 if i == 0 else rg.uniform(.85, 1.1)); b = sivri(w + dx * g, h, H, g * bf, rg, N[m], t, yat * (1 - abs(dx)) + dx * .05, tepe if i == 0 else 0, boyut=(2 * w, h)); a = np.where(b > 0, b, a)
    s.yap(a, cx - w, ust - 4); return cx + yat * (alt - ust)
def bulutdeniz(s, y0, rg, m='sivi', t=(3, 4, 5, 6), r=(9, 20), yog=1.):   # vadiyi dolduran bulut denizi; üst kenarı ışıklı yumaklar, altı dolu
    M = N[m]; Y, X = s.Y, s.X
    for k, (dy, q) in enumerate(((0, 1.), (13, 1.15), (30, 1.3))):
        z = np.zeros((s.h, s.w), bool)
        for i in range(int(s.w / (r[0] * 1.5) * yog)): x, R = rg.randint(s.w), rg.uniform(*r) * q; yy = y0 + dy + rg.uniform(-3, 6); z |= (np.hypot(s.uz(x) / 1.6, Y - yy) < R)
        z |= Y > y0 + dy; s.a[z] = M + t[max(0, 2 - k)]; e = z & ~kay(z, 1, 0); e2 = z & ~kay(z, 4, -1) & (b4(s.h, s.w) > .4); s.a[e2] = M + t[min(3, 3 - k)]; s.a[e] = M + t[min(3, 3 - k)]
def koprule(s, a, b, sark_, rg, dir=16, kop=(), t=2, adim_=5):   # asma köprü: iki direk çifti, sarkan güverte, tutamak ipleri; kop: eksik tahtaların yerleri (0…1)
    O, I = N['odun'], N['bitki']; n = int(abs(b[0] - a[0])); f = lambda u, c: (a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u + c * 4 * u * (1 - u)); U = np.linspace(0, 1, n)
    s.cizgi([(x, y - dir) for x, y in (f(u, sark_ * 1.12) for u in U)], I + t + 1, 1); s.cizgi([f(u, sark_) for u in U], I + t, 1)
    for i in range(0, n, 11): u = i / float(n); x, y = f(u, sark_); s.cizgi([(x, y), (x, f(u, sark_ * 1.12)[1] - dir)], I + t, 1)
    for i in range(0, n, adim_):
        u = i / float(n); x, y = f(u, sark_)
        if any(abs(u - k) < .018 for k in kop): rg.rand() < .6 and s.cizgi([(x, y), (x + 1, y + rg.randint(4, 9))], O + t, 2); continue
        s.kut(x, y - 1, adim_ - 1, 3, O + t + 1); s.kut(x, y - 1, adim_ - 1, 1, O + t + 2); s.kut(x, y + 1, adim_ - 1, 1, O + t - 1)
    for (x, y), e in ((a, -1), (b, 1)): [s.kut(x + e * k - 2, y - dir - 5, 4, dir + 14, O + t + (k > 3)) or s.kut(x + e * k + 1, y - dir - 5, 1, dir + 14, O + t + 2) for k in (0, 7)]
@katman('ucurum_uzak')
def _():   # pus içinde sivri kayalar, ince köprü, tepede darağaçları
    s = Kat('ucurum', 640, 330, 5); rg = s.rg; D_ = kucult(sus_al('ucurum', 'daragaci', 160), .5)
    for x, u, g, n in ((22, 116, 30, 4), (206, 134, 30, 4), (336, 160, 30, 3), (450, 124, 30, 4), (642, 158, 24, 3)): kayalik(s, x, u, 262, g, rg, 0, t=2, n=n)
    n = s.a.copy(); s.a[:] = 0
    for x, u, g, tp, e in ((82, 92, 46, 8, .05), (268, 120, 40, 10, 0), (396, 108, 42, 9, -.04), (510, 66, 38, 0, .08), (584, 142, 40, 10, 0)): kayalik(s, x, u, 262, g, rg, tp, t=2, yat=e)
    koprule(s, (280, 122), (380, 110), 13, rg, dir=8, kop=(.42,), adim_=4); s.koy(D_, 92, 93); s.koy(ayna(D_), 584, 143); s.koy(kucult(sus_al('ucurum', 'daragaci', 160), .34), 264, 121)
    for x, y in ((130, 74), (142, 80), (118, 84), (356, 62), (368, 68)): s.cizgi([(x - 4, y - 2), (x - 1, y), (x, y + 1), (x + 1, y), (x + 4, y - 3)], N['gece'] + 5, 1)
    k = s.a > 0; s.F = np.where(k, 0, .22) + np.clip((s.Y - 150) / 90., 0, 1) * .46; s.a = np.where(k, s.a, n); bulutdeniz(s, 226, rg, t=(3, 4, 5, 5), r=(6, 19)); s.F[(s.a // 8 == N['sivi'] // 8)] = .16; s.D = np.clip((s.Y - 262) / 70., 0, .6); return s.bitir(0x6e425a, .34)
def uclu_daragaci(seed=3):   # üç ilmekli uzun darağacı; ortadaki ipte demir kafes. 130×104
    T = Ciz(156, 116, seed=seed); K = karo
    for x in (-56, 56): K.tahta(T, (x, 0), (x + 1, 94), 6.4, z=0, damar=4); K.tahta(T, (x, 70), (x + (20 if x < 0 else -20), 91), 4, z=-1); K.kaya_(T, x - 7, -1, 12, 8, 'tas', 1, 2, z=12); K.kaya_(T, x + 6, -1, 14, 9, 'tas', 1, 4, z=13)
    K.tahta(T, (-68, 93), (68, 95), 5.6, z=4, damar=6)
    for x, b in ((-30, 34), (34, 27)): [K.ip(T, (x + k, 91.6), (x + k, 97.6), .8, 'odun', 9) for k in (-1, 1)]; K.ilmek(T, x, 92, b, 8)
    zincir(T, [(2, 91), (2, 72)], 'demir', 8, 2., 3.8); halka(T, (2, 69), 3, 3, 1.4, 'demir', 9); K.karga_(T, -52, 96, yon_=-1); K.karga_(T, 22, 97)
    [T.kapsul((2 + x, 34), (2 + x, 58), .9, .9, 'demir', 6) for x in (-9, -4.5, 0, 4.5, 9)]; [T.kapsul((2 + x, 58), (2 + x * .2, 67), .9, .9, 'demir', 6) for x in (-9, -4.5, 0, 4.5, 9)]; [T.kapsul((-8, y), (12, y), 1.1, 1.1, 'demir', 7) for y in (34, 46, 58)]; K.kafa(T, 0, 40, .7, 10, -.1, z=1); T.kapsul((-4, 36), (8, 36), 1, 1, 'kemik', 1); return T
def otlat(s, rg, x0, x1, n, m='ortu', b=9, t=2, ruz=3.):   # kayaların üst kenarına rüzgârda yatan kuru ot
    for _ in range(n):
        x = rg.randint(x0, x1) % s.w; y = np.argmax(s.a[:, x] > 0)
        if s.a[y, x] // 8 == N['tas'] // 8: h = rg.randint(b // 2, b + 1); e = rg.uniform(.4, 1.) * ruz; s.cizgi([(x, y), (x + e * .3, y - h * .6), (x + e, y - h)], N[m] + t + rg.randint(0, 2), 1)
@katman('ucurum_orta')
def _():   # yakın yarlar, üç ilmekli darağacı, uzun asma köprü
    s = Kat('ucurum', 640, 370, 8); rg = s.rg; G = sus_al('ucurum', 'daragaci', 160)
    kayalik(s, 612, 88, 330, 58, rg, 0, t=2, yat=-.05); kayalik(s, 268, 186, 330, 46, rg, 0, t=2, n=7)
    kayalik(s, 70, 160, 340, 74, rg, 52, t=2, n=8); kayalik(s, 502, 150, 340, 58, rg, 62, t=2, n=7)
    koprule(s, (120, 163), (436, 153), 30, rg, dir=17, kop=(.3, .34, .62), t=2, adim_=6); s.koy(uclu_daragaci(), 502, 152); s.koy(G, 44, 162); s.koy(sus_al('mezarlik', 'mezar2', 160), 92, 162)
    otlat(s, rg, 10, 130, 60); otlat(s, rg, 440, 566, 50); bulutdeniz(s, 266, rg, t=(2, 3, 4, 5), r=(10, 24)); s.F = np.clip((s.Y - 170) / 110., 0, 1) * .34; s.F[s.a // 8 == N['sivi'] // 8] = .06; s.D = np.clip((s.Y - 300) / 70., 0, .75); return s.bitir(0x4a2f4e, .3)
@katman('ucurum_yakin')
def _():   # karanlık önler: sivri kayalar, eğik darağacı, yırtık sancak
    s = Kat('ucurum', 800, 420, 15); rg = s.rg; kayalik(s, 96, 92, 330, 66, rg, 0, t=2, yat=.06, n=7); kayalik(s, 742, 160, 330, 50, rg, 0, t=2, yat=-.05, n=6); kayalik(s, 410, 246, 330, 50, rg, 0, t=2, n=5); kayalik(s, 566, 226, 340, 66, rg, 40, t=2, n=8)
    s.koy(ayna(sus_al('ucurum', 'daragaci', 160)), 570, 229)
    T = Ciz(70, 130, kx=16, seed=6); karo.tahta(T, (0, 0), (3, 118), 4, z=0, damar=4); karo.tahta(T, (-6, 106), (34, 108), 3, z=2); T.serit([(16, 107), (17, 92), (14, 76), (18, 60), (15, 48)], [30, 30, 29, 27, 20], 'bez', 1, (0, 1, 2, 1, 1, 2, 0)); T.sil([(0, 44), (8, 62), (12, 48), (17, 66), (21, 46), (26, 58), (34, 40)]); T.sil([(18, 84), (23, 80), (20, 72)]); s.koy(T, 330, 296)
    m = s.Y >= s.dalga(296, (2, 5, 0), (5, 4, 1), (11, 2, 2)); s.a[m] = N['tas'] + 1
    for i in range(120): w = rg.randint(20, 56); h = rg.randint(14, 32); s.yap(karo.kaya(w, h, N['tas'], 2 if i < 40 else 1, rg.randint(6)), (i % 40) * 20 + rg.randint(16), 290 + (i // 40) * 26 + rg.randint(10))
    otlat(s, rg, 0, 800, 230, b=12, ruz=5.); s.D = np.clip((s.Y - 320) / 80., 0, .9); return s.bitir(0x17122a, .5, k=.9)
# ----- saray. Simge: ay ışıklı dev pencereler, kadife perdeler, avizeler
@katman('saray_gok')
def _():   # pencerelerin ardındaki gece: hilal, tel bulut, uzak kuleler
    a = gecis((0x0f0d22, 0x16142f, 0x201d42, 0x2c2857, 0x3a356c, 0x4a4580, 0x5a5590, 0x443e74), (0, 34, 68, 100, 130, 156, 182, 230)); y, x = np.mgrid[0:250, 0:445]; B = b4(250, 445); rg = RS(6)
    for _ in range(110): u, v = rg.randint(445), int(rg.rand() ** 1.5 * 150); a[v, u] = hx(0xc8c8f0 if rg.rand() < .22 else 0x5e5a94)
    cx, cy, R = 296, 74, 31; d = np.hypot(x - cx, y - cy); a[(d < R + 20) & (B > .74)] = hx(0x3a356c); a[(d < R + 9) & (B > .45)] = hx(0x4a4580); ic = np.hypot(x - cx + 13, y - cy + 7) < R - 4.5; k = (d < R) & ~ic; a[(d < R) & ic] = hx(0x2a2654); a[k] = hx(0xb8b8dc); a[k & (np.hypot(x - cx + 10, y - cy + 5) > R + .5)] = hx(0xd8d8ee); a[(d < R) & ic & (np.hypot(x - cx - 5, y - cy - 8) < 5)] = hx(0x322e60)
    ince_bulut(a, rg, ((92, 262, 160), (106, 372, 150), (60, 96, 150), (124, 128, 190), (44, 402, 100), (138, 330, 170)), (0x373268, 0x5a5590))
    for u, w, h in ((24, 18, 50), (58, 12, 34), (96, 22, 62), (142, 14, 40), (190, 18, 46), (236, 12, 30), (270, 20, 58), (330, 14, 38), (366, 24, 66), (412, 14, 42)):   # uzak saray kuleleri
        o = 200 - h; a[o:, max(0, u - w // 2):u + w // 2] = hx(0x2a2654); [a.__setitem__((o - i, slice(max(0, u - int((w / 2 + 2) * (1 - i / 20.))), u + int((w / 2 + 2) * (1 - i / 20.)) + 1)), hx(0x2a2654)) for i in range(20)]; a[o + 12:o + 17, u - 1:u + 1] = hx(0xd09a50)
    a[200:] = hx(0x2a2654); return dolu(a)
def damali(s, y0, en, rg, m='tas', t=3):   # damalı mermer zemin: aşağı indikçe büyüyen kareler
    M = N[m]; y = y0; h = 4; n = 0
    while y < s.h: k = ((s.X + n * en // 3) // en + n) % 2; b = slice(y, y + h); s.a[b] = np.where(k == 0, M + t, M + t - 1)[b]; s.a[y] = M + t - 1; g = gurultu(s.h, s.w, 16, 5)[b]; s.a[b] = np.where((g > .72) & (s.a[b] > M + 1), s.a[b] - 1, s.a[b]); y += h; h += 3 if n % 2 else 2; n += 1
    s.kut(0, y0, s.w, 2, M + t + 2)
def firfir(s, x0, x1, y, d, en=54, m='bez', t=1):   # tavandan sarkan kıvrımlı kadife saçak: iç içe kıvrımlar, sırma kenar, püskül
    M, A = N[m], N['altin']; n = max(1, round((x1 - x0) / float(en))); w = (x1 - x0) / float(n)
    for i in range(n):
        for k in range(int(w)):
            u = (k + .5) / w; v = d * (.34 + .66 * math.sin(math.pi * u) ** .75); x = int(x0 + i * w + k) % s.w; r = np.arange(int(v)) / v; f = (r * 4.6 + .5 * math.sin(math.pi * u)) % 1; c = np.where(f < .22, t + 3, np.where(f < .55, t + 2, np.where(f < .8, t + 1, t))) - (r < .1); s.a[y:y + int(v), x] = M + np.clip(c, 0, 5); s.a[y + int(v), x] = A + 4; s.a[y + int(v) + 1, x] = A + 2 + (x % 3 == 0) * 2
        x = int(x0 + i * w); s.kut(x - 3, y, 7, int(d * .5), M + t + 1); s.kut(x - 1, y, 2, int(d * .5), M + t + 3); s.kut(x - 3, y + int(d * .5), 7, 2, A + 4); s.kut(x - 2, y + int(d * .5) + 2, 5, 5, A + 2); s.kut(x - 1, y + int(d * .5) + 2, 1, 5, A + 4)
def yaldiz(s, y, h, m='duvar', t=3, dis=0):   # boydan boya silme: taş bant, yaldız çizgi, istenirse diş sırası
    s.kut(0, y, s.w, h, N[m] + t); s.kut(0, y, s.w, 1, N[m] + t + 2); s.kut(0, y + h - 1, s.w, 1, N[m] + 1); s.kut(0, y + 2, s.w, 1, N['altin'] + 3); dis and [s.kut(x, y + h, 5, 4, N[m] + t) or s.kut(x, y + h, 5, 1, N[m] + t + 1) for x in range(0, s.w, 10)]
def dev_pencere(w, h):   # ince çubuklu yüksek pencere: camı saydam. Döner dizin
    D, A = N['duvar'], N['altin']; W, H = w + 22, h + 16; m = kemer(H, W, W / 2., H, w, h, w * .5); a = np.zeros((H, W), np.uint8); r = sisir(m, 7) & ~m; a[r] = D + 4; a[r & kay(m, 0, 2)] = D + 5; a[sisir(m, 7) & ~sisir(m, 6)] = D + 2; a[sisir(m, 4) & ~sisir(m, 3)] = A + 3; x, y = np.meshgrid(np.arange(W) - W // 2, np.arange(H)); c = H - h + w // 2
    q = m & ((np.abs(x) <= 1) | ((np.abs(np.abs(x) - w // 4) < 1) & (y > c)) | (((y - c) % 26 < 2) & (y >= c))); a[q] = D + 3; a[q & (x == 1)] = D + 5; an = np.degrees(np.arctan2(c - y, x)); u = m & (y < c) & ((np.abs(np.hypot(x, c - y) - w * .27) < 1) | (np.minimum(np.abs(an - 45), np.abs(an - 135)) < 2.2)); a[u] = D + 4; return a
@katman('saray_uzak')
def _():   # kabartmalı duvar, ay ışığı giren dev pencereler, yarım perdeler
    s = Kat('saray', 640, 330, 6); D, A, zem, rg = N['duvar'], N['altin'], 226, s.rg; s.a = np.tile(karo.duvar_doku('saray'), (1, 2))[:330, :640].copy(); s.a[:, 320:] = s.a[:, :320]; P = dev_pencere(66, 146); m = kemer(P.shape[0], P.shape[1], P.shape[1] / 2., P.shape[0], 66, 146, 33); per = kucult(sus_al('saray', 'perde', 270), .62)
    for i in range(4):
        x = 80 + i * 160; y = 200 - P.shape[0]; u = np.arange(P.shape[1]) + x - P.shape[1] // 2; v = np.arange(P.shape[0]) + y; k = np.ix_(v, u % 640); s.a[k] = np.where(m, 0, s.a[k]); s.yap(P, u[0], y); s.kut(x - 46, 200, 92, 4, D + 4); s.kut(x - 46, 200, 92, 1, D + 5)
        s.kut(x - 58, 24, 116, 3, A + 3); s.kut(x - 58, 26, 116, 1, A + 1); s.koy(per, x - 40, 26); s.koy(ayna(per), x + 40, 26); firfir(s, x - 54, x + 54, 26, 20, 36)
    for i in range(4): ayakla(s, i * 160, 36, zem, 22, yiv=3); s.kut(i * 160 - 17, 33, 34, 3, A + 3); s.kut(i * 160 - 11, 47, 22, 2, A + 2); s.kut(i * 160 - 13, zem - 14, 26, 2, A + 2)
    h = zem - 204; s.kut(0, 204, 640, h, N['odun'] + 1); s.kut(0, 204, 640, 1, A + 3); s.kut(0, 205, 640, 1, A + 1); [s.kut(x + 3, 209, 26, h - 7, N['odun'] + 2) or s.kut(x + 5, 211, 22, h - 11, N['odun'] + 1) for x in range(0, 640, 32)]
    for i in range(4): s.kut(i * 160 - 13, 204, 26, h, D + 3); s.kut(i * 160 + 10, 204, 2, h, D + 5); s.kut(i * 160 - 13, zem - 12, 26, 2, A + 2)
    yaldiz(s, 8, 10, dis=1); damali(s, zem, 32, rg, t=3); f = np.zeros((330, 640))
    for i in range(4): x = 80 + i * 160; q = s.Y - 60.; c = s.uz(x - 0) + q * .52; f = np.maximum(f, np.clip((1 - np.abs(c) / (33 + q * .04)) * 5, 0, 1) * (q > 0) * np.clip(1.25 - q / 260., 0, 1))
    s.L[1] = np.where(s.a // 8 == N['bez'] // 8, 0, f * 1.15); s.D = np.clip((40 - s.Y) / 70., 0, .6) + np.clip((s.Y - 250) / 80., 0, .7); return s.bitir(0x3a2348, .34)
@katman('saray_orta')
def _():   # yaldız başlıklı dev sütunlar, yanlarına toplanmış kadife, avizeler
    s = Kat('saray', 640, 370, 9); D, A, T, zem, rg = N['duvar'], N['altin'], N['tas'], 260, s.rg; per = sus_al('saray', 'perde', 230); av = sus_al('saray', 'avize', 190)
    for x in (0, 320): s.koy(ayna(per), x - 38, 52); s.koy(per, x + 38, 52)
    for x in (0, 320): s.koy(buyut_sutun(17, zem - 30), x, zem + 1)
    yaldiz(s, 0, 24, t=2); yaldiz(s, 24, 14, t=3, dis=1); s.kut(0, 38, 640, 4, D + 1); firfir(s, 0, 640, 42, 44, 53)
    for x, c in ((160, 1), (480, 1)): s.koy(av, x, 66); s.isik(x, 66 + 76, 96, 1.5)
    damali(s, zem, 32, rg, t=3); s.kut(0, zem + 6, 640, 9, N['bez'] + 3); s.kut(0, zem + 6, 640, 1, A + 4); s.kut(0, zem + 14, 640, 1, A + 2); s.kut(0, zem + 7, 640, 1, N['bez'] + 4); s.D = np.clip((50 - s.Y) / 70., 0, .7) + np.clip((s.Y - 290) / 70., 0, .85); return s.bitir(0x2c1a38, .36)
def buyut_sutun(r, H, seed=4):   # sarayın dev mermer sütunu: yivli gövde, yaldız bilezik ve başlık
    T = Ciz(int(r * 4.4), H + 6, ky=2, seed=seed); q = r / 11.2; alt, ust, g = karo.govde_sutun(T, H, [(0, 17 * q), (5 * q, 17 * q), (6 * q, 14.4 * q), (9 * q, 15.4 * q), (11 * q, 14.6 * q), (13 * q, 12.2 * q)], r, [(0, 19 * q), (5 * q, 19 * q), (6 * q, 15 * q), (8 * q, 16.4 * q), (22 * q, 11.6 * q)], yiv=(-66, -48, -30, -11, 11, 30, 48, 66), ek=80, kay=-.05)
    kutu(T, -18 * q, 0, 18 * q, 5 * q, z=30); kutu(T, -20 * q, H - 5 * q, 20 * q, H, z=30); T.torna(0, [(H - 22 * q, 11.6 * q), (H - 9 * q, 16.6 * q), (H - 7.4 * q, 16.6 * q)], 'altin', 1, -.1); [T.elips((x * q, H - (14 + abs(x) * .1) * q), 2.8 * q, 5.4 * q, 'altin', 17 * q, x * 1.6, kay=.1) for x in (-10.4, -3.6, 3.6, 10.4)]
    for y in (H - 25 * q, 13.4 * q, *np.arange(alt + 62, ust - 40, 108)): T.torna(0, [(y, 12.4 * q), (y + 2.6 * q, 12.4 * q)], 'altin', 1.4)
    T.catlak(-4, H * .52, -70, 30); return T
@katman('saray_yakin')
def _():   # karanlık önler: dev sütun, perde ucu, korkuluk, avize gölgesi
    s = Kat('saray', 800, 420, 12); D, A, T, zem, rg = N['duvar'], N['altin'], N['tas'], 292, s.rg; per = sus_al('saray', 'perde', 300)
    for x in (110, 530): s.koy(per, x + 48, 22); s.koy(ayna(per), x - 48, 22)
    for x in (110, 530): s.koy(buyut_sutun(23, zem - 10), x, zem + 2)
    yaldiz(s, 0, 16, t=2); firfir(s, 0, 800, 16, 40, 80)
    for x0, x1 in ((206, 434), (626, 810)):   # korkuluk
        s.kut(x0, zem - 34, x1 - x0, 6, T + 3); s.kut(x0, zem - 34, x1 - x0, 1, T + 5); s.kut(x0, zem - 29, x1 - x0, 1, T + 1); s.kut(x0, zem - 6, x1 - x0, 6, T + 2)
        for x in range(x0 + 10, x1 - 4, 14): [s.kut(x - w, zem - 28 + y, 2 * w, h, T + 2) or s.kut(x + w - 1, zem - 28 + y, 1, h, T + 4) for y, h, w in ((0, 3, 3), (3, 5, 2), (8, 8, 4), (16, 3, 2), (19, 3, 3))]
        for x in (x0, x1): s.kut(x - 7, zem - 40, 14, 40, T + 2); s.kut(x + 5, zem - 40, 2, 40, T + 4); s.kut(x - 9, zem - 43, 18, 4, T + 3); s.kut(x - 9, zem - 43, 18, 1, T + 5)
    damali(s, zem, 40, rg, t=2); s.D = np.clip((s.Y - 306) / 80., 0, .85) + np.clip((40 - s.Y) / 70., 0, .5); return s.bitir(0x150c1c, .48, k=.9)
# ----- mezarlik (eski bolge1_* dörtlüsünün yüksek haritaya uygun hâli). Simge: dev ay, tepede kilise, selviler, başlıklı ölüm meleği
@katman('mezarlik_gok')
def _():
    a = gecis((0x0f0c1e, 0x141028, 0x1b1634, 0x231d42, 0x2d2652, 0x393061, 0x473b70, 0x55467c, 0x3d3260), (0, 26, 56, 86, 114, 140, 162, 184, 236)); rg = RS(3); y, x = np.mgrid[0:250, 0:445]; B = b4(250, 445)
    for _ in range(110): u, v = rg.randint(445), int(rg.rand() ** 1.6 * 128); a[v, u] = hx(0xc6bcd8 if rg.rand() < .24 else 0x5a4e84)
    ay(a, 306, 66, 36, (0xa598b4, 0xcdc2d2, 0x8d7fa0), ((26, .8, 0x2d2652), (15, .5, 0x393061), (6, .3, 0x473b70)), ((-.34, -.1, .2), (.16, .34, .24), (.36, -.32, .14), (-.12, .5, .11), (-.04, -.52, .1), (.52, .1, .1), (-.5, .3, .09)))
    ince_bulut(a, rg, ((60, 330, 120), (82, 268, 170), (48, 262, 80), (102, 90, 190), (118, 372, 170), (34, 70, 100), (136, 200, 170)), (0x231d42, 0x3d3364)); return dolu(a)
def selvi(s, x, zem, h, g, rg, m='bitki', t=2):   # ince uzun mezarlık selvisi: tırtıklı alev biçimi, sağ yanı ışıklı
    M = N[m]; n = gurultu(64, 64, 5, rg.randint(99))
    for i in range(int(h)):
        u = i / float(h); w = g * (.5 * math.sin(math.pi * min(1, u ** .62 * .98)) ** .8 + .04) * (1 - .22 * (i % 7 < 2)); a, b = int(x - w - rg.randint(0, 2)), int(x + w * .9 + rg.randint(0, 2)); y = zem - h + i
        for q in range(a, b + 1): v = (q - x) / max(1., w); s.kut(q, y, 1, 1, M + max(1, min(5, t + (v > .25) + (n[i % 64, q % 64] > .62) - (v < -.35) - (n[(i + 9) % 64, (q + 5) % 64] > .66))))
    s.kut(x - 1, zem - 2, 3, 4, M + 1)
def toprak(s, zem, dalga_, rg, m='tas', t=2, ort='ortu', cim=1., b=5):   # mezarlık toprağı: açık kenar, içinde gömülü taşlar, kenarda ot
    M, O = N[m], N[ort]; y = s.dalga(zem, *dalga_); k = s.Y >= y; s.a[k] = M + t; s.a[k & (s.Y < y + 4)] = M + t + 1; s.a[k & (s.Y < y + 1.5)] = O + t + 1
    for i in range(int(s.w * .16)): x = rg.randint(s.w); w = rg.randint(7, 20); d = rg.randint(7, s.h - zem); s.yap(karo.kaya(w, int(w * .55) + 3, M, t + (rg.rand() < .4) if d < 46 else t, rg.randint(6)), x, y[x] + d)
    for i in range(int(s.w * cim * .7)): x = rg.randint(s.w); h = rg.randint(2, b + 1); e = rg.uniform(-2, 2.4); s.cizgi([(x, y[x] + 1), (x + e * .4, y[x] - h * .6), (x + e, y[x] - h)], O + t + rg.randint(0, 2), 1)
    return y
def kilise(s, x, zem, rg, k=1., isikli=True):   # gotik kilise: sivri alınlıklı ön yüz, gül pencere, çan kulesi, payandalı yan nef
    D, C, G = N['duvar'], N['isik'], N['gece']; w, h, L = int(46 * k), int(58 * k), int(86 * k); cam_ = C + 2 if isikli else G + 3
    a = dokula('kesme', 'duvar', L, int(h * .72), rg, 2); s.yap(a, x + w // 2, zem - a.shape[0]); y0 = zem - a.shape[0]   # yan nef
    for i in range(int(26 * k)): s.kut(x + w // 2 - 2, y0 - i, L + 4 - int(i * .7), 1, D + (2 if (i + 1) % 5 else 1)); i % 5 == 0 and s.kut(x + w // 2 - 2, y0 - i, L + 4 - int(i * .7), 1, D + 3)
    s.kut(x + w // 2 - 2, y0, L + 4, 2, D + 4)
    s.kut(x + w // 2, zem, L, 16, D + 2); s.kut(x + w // 2, zem - 4, L, 3, D + 3)   # subasman: tepe eğimli, altı boş kalmasın
    for i in range(4): u = x + w // 2 + int((i + .5) * L / 4); m = kemer(24, 11, 5.5, 22, 7, 20, 9); b = np.where(m, cam_ - 1 if isikli and i != 1 else G + 3, 0).astype(np.uint8); b[sisir(m, 1) & ~m] = D + 4; b[m & (np.arange(11)[None] == 5)] = D + 1; s.yap(b, u - 5, zem - int(h * .56)); v = x + w // 2 + int((i + 1) * L / 4) - 3; s.kut(v, zem - int(h * .5), 6, int(h * .5), D + 3); s.kut(v + 4, zem - int(h * .5), 2, int(h * .5), D + 4); s.kut(v - 1, zem - int(h * .5) - 2, 8, 3, D + 4)
    a = dokula('kesme', 'duvar', w, h, rg, 3); a[:, -3:] = D + 4; a[:, :2] = D + 2; s.yap(a, x - w // 2, zem - h); al = int(40 * k)
    for i in range(al): q = int((w / 2 + 3) * (i + 1) / al); s.kut(x - q, zem - h - al + i, 2 * q, 1, D + 3); s.kut(x - q, zem - h - al + i, 2, 1, D + 2); s.kut(x + q - 3, zem - h - al + i, 3, 1, D + 5)
    s.kut(x, zem - h - al - 12, 1, 13, D + 4); s.kut(x - 3, zem - h - al - 8, 7, 1, D + 4); r = int(11 * k); y, X = np.mgrid[-r - 2:r + 3, -r - 2:r + 3]; d = np.hypot(X, y); t = np.arctan2(y, X); g = np.where(d <= r + 2, D + 5, 0); g[d <= r] = cam_ + 1 if isikli else G + 3; g[(d <= r) & (np.abs(((t * 8 / (2 * math.pi)) % 1) - .5) < .8 / np.maximum(d, 1.6))] = D + 1; g[np.abs(d - r * .5) < .6] = D + 1; s.yap(g.astype(np.uint8), x - r - 2, zem - h - 2 - r)   # gül pencere
    m = kemer(int(30 * k), int(24 * k), 12 * k, int(30 * k), 14 * k, 27 * k, 12 * k); b = np.where(m, G + 2, 0).astype(np.uint8); b[sisir(m, 2) & ~m] = D + 5; s.yap(b, x - int(12 * k), zem - int(30 * k)); kule(s, x - w // 2 - int(13 * k), zem - int(104 * k), zem, int(26 * k), rg, t=3, cati=int(52 * k), pencere=((0, zem - int(92 * k), 6, 17, 0), (0, zem - int(46 * k), 5, 13, 0)), kar=0)
    if isikli: s.isik(x, zem - h - 2, 34 * k, 1.3); s.isik(x + w // 2 + L // 2, zem - int(h * .42), 40 * k, .8)
@katman('mezarlik_uzak')
def _():   # tepede kilise, sırt boyunca selviler, küçük haçlar, yıkık kule
    s = Kat('mezarlik', 640, 330, 4); rg = s.rg; O = N['ortu']; y = s.dalga(196, (2, 13, 2.2), (3, 6, .4)); s.a[s.Y >= y] = N['duvar'] + 3
    for i in range(46): x = rg.randint(640); h = rg.randint(24, 56); (s.kut(x, y[x] - 9, 1, 12, N['duvar'] + 3), s.kut(x - 2, y[x] - 6, 5, 1, N['duvar'] + 3)) if i % 3 == 0 else selvi(s, x, int(y[x]) + 3, h, h * .13, rg, 'duvar', 3) if i % 3 == 1 else None
    n = s.a.copy(); s.a[:] = 0; tepe = s.dalga(222, (1, 12, 2.4), (2, 8, .3), (5, 2, 1)); z = lambda x: int(tepe[x % 640]) + 4
    kilise(s, 206, z(206), rg, .95); kule(s, 520, z(520) - 74, z(520), 30, rg, t=3, pencere=((0, z(520) - 60, 7, 18, 0), (0, z(520) - 30, 5, 12, 0)), kar=0); s.pol([(500, z(520) - 80), (512, z(520) - 80), (508, z(520) - 66), (516, z(520) - 58), (511, z(520) - 48), (500, z(520) - 44)], 0); s.a[(s.a == 0) & (n < 0)] = 0
    for x, h, g in ((96, 78, 9), (112, 62, 8), (130, 88, 10), (346, 82, 10), (364, 64, 8), (384, 92, 11), (402, 58, 7), (566, 70, 8), (584, 86, 10), (604, 60, 8), (20, 66, 8), (462, 72, 9)): selvi(s, x, z(x) + 2, h, g, rg)
    koyT(s, dev_agac(76, 21, 'mezarlik'), 446, z(446)); koyT(s, dev_agac(64, 33, 'mezarlik', yat=-.1), 60, z(60)); toprak(s, 222, ((1, 12, 2.4), (2, 8, .3), (5, 2, 1)), rg, 'duvar', 2, b=3)
    for ad, x in (('mezar1', 150), ('mezar2', 38), ('mezar3', 420), ('mezar1', 482), ('hacbuyuk', 322), ('mezar2', 496), ('mezar1', 78), ('mezar3', 300), ('mezar1', 618), ('mezar2', 548)): s.koy(kucult(sus_al('mezarlik', ad, 160), .5), x, z(x) + rg.randint(0, 5))
    k = s.a > 0; s.F = np.where(k, 0, .2) + np.clip((s.Y - 176) / 70., 0, 1) * .36; s.a = np.where(k, s.a, n); s.D = np.clip((s.Y - 250) / 80., 0, .7); return s.bitir(0x4a3d74, .36)
def olum_melegi():   # kanatlı, başlıklı melek anıtı; bir kanadı kırık. 150×150
    T = Ciz(190, 176, seed=8); karo.kaide(T, 40, 34); plaka(T, [(-13, 10), (13, 10), (13, 27), (-13, 27)], 'tas', 1, 1.2, 0); [cizik(T, (-9, u), (9 - u % 4, u), d=-1) for u in (14, 18, 22)]; karo.kutu(T, -16, 34, 16, 39, 'tas', 2)
    for q, kr in ((-1, 9), (1, 5)): karo.kanat(T, q, q * 6, 82, 58, n=7, z=-8, a0=78, yay=17, kir=kr)
    karo.kesis(T, 39, 1.22); T.catlak(5, 78, -95, 30); T.catlak(-30, 100, -70, 18); T.kenarkir(9, 2.2, 20); karo.otlar(T, -26, 26, 14, 7); T.taban = 0; return T
@katman('mezarlik_orta')
def _():   # aile türbeleri, ölüm meleği, selviler, yaşlı ağaç, mezar sıraları
    s = Kat('mezarlik', 640, 370, 6); rg = s.rg; W = ((2, 4, .6), (3, 3, 2), (7, 1.4, 1)); y = s.dalga(258, *W); z = lambda x: int(y[x % 640]) + 3; S = lambda ad, x, d=0, a=0: s.koy((ayna if a else (lambda t: t))(sus_al('mezarlik', ad, 160)), x, z(x) + d)
    for x, h, g in ((22, 142, 15), (48, 112, 13), (420, 150, 16), (448, 118, 13), (626, 124, 14)): selvi(s, x, z(x) + 2, h, g, rg)
    koyT(s, dev_agac(158, 14, 'mezarlik', yat=.05), 548, z(548) + 2); koyT(s, dev_agac(112, 27, 'mezarlik', yat=-.12), 262, z(262) + 2); [S('cit', x) for x in (84, 132, 566, 614)]
    n = s.a.copy(); S('turbe', 176); koyT(s, olum_melegi(), 344, z(344) + 2); toprak(s, 258, W, rg, b=6)
    for ad, x, d, a in (('mezar1', 250, 3, 0), ('mezar2', 290, 6, 0), ('mezar3', 402, 4, 0), ('hacbuyuk', 486, 4, 0), ('mezar1', 446, 7, 1), ('mezar2', 600, 6, 1), ('mezar3', 106, 6, 1), ('mezar1', 66, 8, 0), ('mezar2', 20, 5, 0), ('tabut', 526, 7, 0)): S(ad, x, d, a)
    s.F = np.clip((s.Y - 176) / 90., 0, 1) * .26 * (s.Y < y + 8); s.D = np.clip((s.Y - 280) / 80., 0, .85); return s.bitir(0x41356a, .3)
def mezar_kapisi():   # iki taş baba, arasında kemerli demir kapı; bir kanadı açık. 132×128
    T = Ciz(156, 140, seed=12); M = 'tas'
    for q in (-1, 1): a, b = sorted((q * 46, q * 62)); karo.kutu(T, a, 0, b, 74, M, 0); karo.kutu(T, a - 3, 0, b + 3, 9, M, 2); karo.kutu(T, a - 3, 74, b + 3, 80, M, 2); karo.kutu(T, a - 1, 80, b + 1, 83, M, 1); [cizik(T, (a, u), (b, u), d=-1) for u in (22, 35, 48, 61)]; T.torna(q * 54, [(83, 4), (86, 3), (89, 6), (94, 7), (98, 5), (101, 1)], M, 1)
    T.kenarkir(9, 2.2, 10)
    q = [(math.cos(v) * 46, 74 + math.sin(v) * 26) for v in np.linspace(math.pi, 0, 17)]; [T.kapsul(u, v, 1.7, 1.7, 'demir', 4) for u, v in zip(q, q[1:])]; [T.kapsul(u, v, 1.1, 1.1, 'demir', 4) for u, v in zip([(x * .86, y_ - 6) for x, y_ in q], [(x * .86, y_ - 6) for x, y_ in q][1:])]; kafa(T, -.6, 102, 1.05, 0, -.1, None, z=12); [T.kapsul((x * .3, 80), (x, 97 - abs(x) * .22), .9, .9, 'demir', 3) for x in (-30, -16, 16, 30)]
    for x in range(-42, 1, 7): h = 72 + 18 * math.sqrt(max(0, 1 - (x / 46.) ** 2)); T.kapsul((x, 3), (x, h - 14), 1.1, 1.1, 'demir', 2); T.torna(x, [(h - 15, 2.2), (h - 9, .5)], 'demir', 3)
    for y in (12, 44): T.kapsul((-46, y), (0, y), 1.3, 1.3, 'demir', 3)
    for i, x in enumerate((42, 37, 33, 30)): T.kapsul((x, 3 - i), (x, 72 - i * 1.5), 1.1, 1.1, 'demir', 5 + i); T.torna(x, [(71 - i, 2.2), (77 - i, .5)], 'demir', 6 + i)
    [T.kapsul((45, y), (29, y - 4), 1.3, 1.3, 'demir', 9) for y in (12, 44)]; T.kapsul((1, 2), (1, 88), 1.6, 1.6, 'demir', 4); karo.otlar(T, -66, -40, 14, 8); karo.otlar(T, 40, 68, 14, 8); T.taban = 0; return T
def dev_hac(egik=7):   # yana yatmış iri taş haç: halkalı, kolu çatlak. 64×112
    T = Ciz(100, 134, kx=46, seed=9); R = karo.yerel((0, 0), egik, 1.); p = lambda q: [R(*u) for u in q]; [karo.kaya_(T, x, -2, w, w * .5, 'tas', 1, v, z=12) for x, w, v in ((-16, 18, 1), (14, 20, 3), (0, 14, 5))]; plaka(T, p([(-9, -4), (9, -4), (6.6, 112), (-6.6, 112)]), 'tas', 0, 2, 1); plaka(T, p([(-30, 74), (30, 74), (30, 88), (-30, 88)]), 'tas', 1, 2, 1); halka(T, R(0, 81), 20, 20, 3, 'tas', -2); [cizik(T, *p(q), d=-1) for q in (((-4, 10), (-3, 66)), ((4, 10), (3, 66)), ((-24, 81), (-9, 81)), ((9, 81), (24, 81)))]
    T.elips(R(0, 81), 5, 5, 'tas', 5); T.catlak(*R(18, 88), -100, 16); T.sil(p([(26, 90), (31, 90), (31, 82), (28, 84)])); T.kenarkir(8, 2.4, 10); karo.otlar(T, -26, 26, 18, 9); T.taban = 0; return T
@katman('mezarlik_yakin')
def _():   # karanlık önler: dev ağaçlar, demir kapı, yatık haç, parmaklık
    s = Kat('mezarlik', 800, 420, 9); rg = s.rg; W = ((2, 5, 1), (5, 3, 0), (9, 1.6, 2)); y = s.dalga(290, *W); z = lambda x: int(y[x % 800]) + 3; C = sus_al('mezarlik', 'cit', 160)
    koyT(s, dev_agac(238, 41, 'mezarlik', yat=.07), 118, z(118) + 2); koyT(s, dev_agac(196, 52, 'mezarlik', yat=-.1), 640, z(640) + 2); [s.koy(C, x, z(x)) for x in (270, 318, 468, 516, 748, 796)]; koyT(s, mezar_kapisi(), 394, z(394) + 2); koyT(s, dev_hac(), 574, z(574) + 2)
    toprak(s, 290, W, rg, t=1, cim=1.5, b=9); [s.koy(sus_al('mezarlik', ad, 160), x, z(x) + 5) for ad, x in (('mezar1', 206), ('mezar3', 40), ('mezar2', 708))]
    s.D = np.clip((s.Y - 306) / 84., 0, .9); return s.bitir(0x120d24, .5, k=.9)
# ----- duvar meşalesi: demir kol, sepet, dört karelik alev. Kök: altı, ortası
def mesale(i):
    T = Ciz(26, 34, ky=4, kx=12, seed=5); kutu(T, -1.6, 0, 1.6, 10, 'odun', 0, 1, 1.); kutu(T, -3.4, 2, 3.4, 4.4, 'demir', 2, 1, 1.); kutu(T, -2.6, 7, 2.6, 8.6, 'demir', 2, 1, 1.); T.cokgen([(-2.4, 9), (2.4, 9), (4.4, 13), (-4.4, 13)], 'demir', 1, 3); T.kapsul((-4, 13), (4, 13), .8, .8, 'demir', 5); [T.kapsul((x * .6, 9.6), (x, 13), .5, .5, 'demir', 6) for x in (-3.4, 0, 3.4)]
    b, e, u = ((10.5, .7, .2), (12, -.5, -.3), (9.5, -1.1, .1), (11.5, .4, .4))[i]; T.alev(u, 12.6, b, 20, e); T.alev(u - 2.2, 12.6, b * .52, 20, -e * .6); T.alev(u + 2.3, 12.4, b * (.46 + .06 * (i % 2)), 20, e * .8); T.nokta(*((2, 24), (-2, 25), (1, 23), (-3, 22))[i], 'isik', (3, 2, 4, 2)[i], 30); i % 2 and T.nokta(3, 21, 'isik', 2, 30)
    a, kx, ky = T.dizin(0); return karo.boya(a, 'mahzen'), kx, ky
ATLAS = {'cevre': lambda: {f'mesale_{i}': mesale(i) for i in range(4)}}
def _duz(ad): return {ad: (KATMAN[ad](), 0, 0)}
DUZ = {ad: functools.partial(_duz, ad) for ad in KATMAN}
