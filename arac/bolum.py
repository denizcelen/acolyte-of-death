# Bölüm fırını: harita metni (dil: Cekirdek/Veri/BolumVeri.swift) → tek PNG. Çizim kitaplığı: arac/uret/karo.py
# Kullanım: python3 arac/bolum.py [no …]  → Kaynak/bolum_<no>.png + gorsel.txt satırı (boş: hepsi; kucuk: yalnız duraklatma haritaları) · python3 arac/bolum.py --dosya deneme.txt çıktı.png (yalnız harita alanı)
# Sıra, arkadan öne: arka duvar (i) → süsler (s) → dolu karo → platform, diken, buz → çim, kök, moloz. Sonra ışık pişer: 5 basamak, basamak sınırı 4×4 titreşim. Aynı girdi = aynı çıktı.
import os, re, struct, sys, time, zlib, numpy as np
KOK = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); sys.path.insert(0, KOK + '/arac/uret')
import karo
from karo import B4, N, RS
KP = 16; BOS, DOLU, TEK, DIKEN, KIRIK, BUZ, GECIT = range(7)
def oku(metin):
    g = h = 0; K = None; B = dict(tema='mezarlik', ad='', i=[], s=[], mesale=[], isik=[], sunak=[], fener=[], kapi=[])
    for q in (s.split() for s in metin.strip().splitlines()):
        if not q or q[0].startswith('#'): continue
        a, n = q[0], [int(v) if re.fullmatch(r'-?\d+', v) else 0 for v in q[1:]]
        def doldur(v, x, y, w, k): K[max(0, y):max(0, y + max(1, k)), max(0, x):max(0, x + max(1, w))] = v
        if a == 'boyut': g, h = n[:2]; K = np.full((h, g), DOLU, np.uint8)
        elif a == 'ad': B['ad'] = ' '.join(q[1:])
        elif a == 'tema': B['tema'] = q[1]
        elif a in 'ob': doldur(BOS if a == 'o' else DOLU, *n[:4])
        elif a in 'pdz': doldur(dict(p=TEK, d=DIKEN, z=BUZ)[a], *n[:3], 1)
        elif a == 'k': doldur(KIRIK, *n[:4])
        elif a == 'engel': doldur(KIRIK, *n[1:5])
        elif a == 'kisayol': doldur(GECIT, n[1], n[2], 1, 4)
        elif a == 'i': B['i'].append((*n[:4], n[4] if len(n) > 4 else 0))
        elif a == 's': B['s'].append((q[1], n[1], n[2], n[3] if len(n) > 3 else 1))
        elif a in ('mesale', 'fener'): B[a].append(n[:2])
        elif a == 'isik': B[a].append(n[:3])
        elif a in ('sunak', 'kapi'): B[a].append(n[1:3])
    B.update(g=g, h=h, K=K[::-1].copy()); return B   # K artık resim düzeninde: 0. satır en üst
PAY = 5, 9, 3, 3   # sol, sağ, üst, alt karo: kamera haritanın dışına taşar (Sahneler.kamSol en çok 64, kamSag en çok 136 px; dikeyde ~32 px; sarsıntı 4 px), orada arka katman değil kaya görünsün
def genislet(B):   # kenar karoları dışarı uzatır: dolu dolu kalır, açık açık; kenara değen arka duvar da uzar
    L, R, U, A = PAY; K, g, h = B['K'], B['g'], B['h']; P = np.pad(np.where((K == BOS) | (K == TEK) | (K == DIKEN), BOS, DOLU).astype(np.uint8), ((U, A), (L, R)), mode='edge'); P[U:U + h, L:L + g] = K; r = []
    for x, y, w, k, n in B['i']: x0, x1, y0, y1 = -L if x <= 0 else x, g + R if x + w >= g else x + w, -A if y <= 0 else y, h + U if y + k >= h else y + k; r.append((x0 + L, y0 + A, x1 - x0, y1 - y0, n))
    B.update(K=P, g=g + L + R, h=h + U + A, i=r, s=[(a, x + L, y + A, q) for a, x, y, q in B['s']], **{a: [(q[0] + L, q[1] + A, *q[2:]) for q in B[a]] for a in ('mesale', 'isik', 'sunak', 'fener', 'kapi')}); return B
def buyut(a, n=KP): return np.repeat(np.repeat(a, n, 0), n, 1)
def kosu(m):   # her satırda ardışık True aralıkları: (satır, bas, son)
    p = np.pad(m, ((0, 0), (1, 1))).astype(np.int8); d = np.diff(p, axis=1); y0, x0 = np.where(d == 1); y1, x1 = np.where(d == -1); return list(zip(y0.tolist(), x0.tolist(), x1.tolist()))
def derinlik(S, R=3):   # dolu pikselin en yakın boşluğa uzaklığı; R karodan ötesi 99
    h, w = S.shape; P = np.pad(~S, R, mode='edge'); yk = np.zeros((h, w), bool)
    for j in range(2 * R + 1):
        for i in range(2 * R + 1): yk |= P[j:j + h, i:i + w]
    ys, xs = np.where(S & yk); u = np.arange(KP, dtype=np.float32) + .5; f = lambda k: k * KP - u if k > 0 else u - (k + 1) * KP if k < 0 else u * 0; D = np.full((len(ys), KP, KP), 99 ** 2, np.float32)
    for j in range(-R, R + 1):
        for i in range(-R, R + 1):
            k = np.where(P[ys + R + j, xs + R + i])[0]
            if len(k): D[k] = np.minimum(D[k], f(j)[:, None] ** 2 + f(i)[None] ** 2)
    r = np.full((h, KP, w, KP), 99, np.float32); r[ys, :, xs, :] = np.sqrt(D); return r.reshape(h * KP, w * KP)
def komsu(S, n=3):   # boş karodan yukarı, aşağı, sola, sağa ilk doluya kadar boş karo sayısı (en çok n)
    P = np.pad(S, n + 1, mode='edge'); h, w = S.shape; o = n + 1; r = []
    for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
        a = np.full((h, w), n, np.uint8)
        for k in range(n, 0, -1): a[P[o + dy * k:o + dy * k + h, o + dx * k:o + dx * k + w]] = k - 1
        r.append(a)
    return r
def bolerek(kos, ic):   # aynı satırdaki koşuyu iç mekân / açık hava sınırında böler: (satır, bas, son, iç mi, sol uç, sağ uç)
    r = []
    for y, a, b in kos:
        v = ic[y, a:b]; k = [a] + [a + i + 1 for i in np.where(v[1:] != v[:-1])[0].tolist()] + [b]; r += [(y, p, q, bool(v[p - a]), p == a, q == b) for p, q in zip(k, k[1:])]
    return r
def isla(on, a, y, x, dik=None):   # şerit yapıştırma; dik: (yatay dilim, dikey dilim, dolgu) içinde boş pikseller de yazılır (kenarda diş)
    H, W = on.shape; h, w = a.shape; y0, x0 = max(0, -y), max(0, -x); y1, x1 = min(h, H - y), min(w, W - x); a = a[y0:y1, x0:x1]; o = on[y + y0:y + y1, x + x0:x + x1]; k = a > 0; o[k] = a[k]
    if dik is not None:
        d = np.zeros((h, w), bool); d[dik[0], dik[1]] = 1; d = d[y0:y1, x0:x1] & ~k; o[d] = dik[2]
def kabuk(on, S, IC, tm, no):   # boşluğa bakan kenarlara el örgüsü şerit: önce tavan, sonra yan, en üste yürünen zemin
    h, g = S.shape; P = np.pad(S, 1, mode='edge'); ust, alt, sol, sag = P[:-2, 1:-1], P[2:, 1:-1], P[1:-1, :-2], P[1:-1, 2:]; I = np.pad(IC, 1); tn = N['gece'] + 1; tm_ = karo.STIL[tm]
    ince_y = ~ust | ~alt; koyu = {}
    for y, a, b, ic, _, _ in bolerek(kosu(S & ~alt), I[2:, 1:-1]):
        p = karo.tavan_serit(tm, (b - a) * KP, RS([no, 1, y, a]), ic)
        for c in range(a, b):
            if not ust[y, c]: p[:18 - 7, (c - a) * KP:(c - a + 1) * KP] = 0
        isla(on, p, (y + 1) * KP - 18, a * KP, (slice(15, 18), slice(None), tn if ic else 0))
    for yon, bos, ick in ((1, sag, I[1:-1, 2:]), (-1, sol, I[1:-1, :-2])):
        for x, a, b, ic, _, _ in bolerek(kosu((S & ~bos).T), ick.T):
            p = karo.duvar_serit(tm, (b - a) * KP, RS([no, 2 + yon, x, a]), ic, yon > 0); W = p.shape[1] - karo.TAS
            for c in range(a, b):
                if not (sol if yon > 0 else sag)[c, x]: p[(c - a) * KP:(c - a + 1) * KP, :W - 8] = 0
            dik = (slice(None), slice(W - 3, W), tn if ic else 0); isla(on, p if yon > 0 else p[:, ::-1], a * KP, (x + 1) * KP - W if yon > 0 else x * KP - karo.TAS, dik if yon > 0 else (dik[0], slice(karo.TAS, karo.TAS + 3), dik[2]))
    for y, a, b, ic, s0, s1 in bolerek(kosu(S & ~ust), I[:-2, 1:-1]):
        u0, u1 = s0 and a > 0 and not S[y, a - 1], s1 and b < g and not S[y, b]; p = karo.zemin_serit(tm, (b - a) * KP, RS([no, 5, y, a]), ic, u0, u1); U, T = karo.UST, karo.TAS
        for c in range(a, b): p[U + (KP - 5 if not alt[y, c] else 2 * KP if y + 1 < h and not P[y + 3, c + 1] else 99):, T + (c - a) * KP:T + (c - a + 1) * KP] = 0
        for i, u in ((0, u0), (1, u1)):
            if u: p[U + 11:, :T] = p[U + 11:, :T] if i else 0; p[U + 11:, -T:] = 0 if i else p[U + 11:, -T:]
        isla(on, p, y * KP - U, a * KP - T)
def ayrinti(on, arka, K, S, IC, tm, isik):   # platform, diken, buz; sarkanlar, köşe molozu
    h, g = S.shape; P = np.pad(S, 1, mode='edge'); I = np.pad(IC, 1)
    for y, a, b, ic, _, _ in bolerek(kosu(S & ~P[2:, 1:-1]), I[2:, 1:-1]): isla(on, karo.sarkan(tm, (b - a) * KP, RS([11, y, a]), ic), (y + 1) * KP, a * KP)
    for yon, dx in ((1, 0), (-1, 2)):
        for y, x in zip(*np.where((K == BOS) & P[2:, 1:-1] & P[1:-1, dx:g + dx])):
            rg = RS([12, y, x, dx])
            if rg.rand() < (.8 if tm == 'avlu' and not IC[y, x] else .42): m = karo.moloz(tm, rg); isla(on, m if yon > 0 else m[:, ::-1], (y + 1) * KP - 14, x * KP if yon > 0 else (x + 1) * KP - 26)
    for y, a, b in kosu(K == TEK): isla(on, karo.platform(tm, (b - a) * KP, RS([13, y, a]), (P[y + 1, a], P[y + 1, b + 1]), IC[y, a]), y * KP, a * KP)
    for y, a, b in kosu(K == BUZ): isla(on, karo.buz((b - a) * KP, RS([14, y, a])), y * KP, a * KP)
    for y, a, b in kosu(K == DIKEN):
        p, r = karo.diken(tm, (b - a) * KP, RS([15, y, a]), not P[y + 1, a], not P[y + 1, b + 1]); isla(on, p, y * KP, a * KP)
        if r: isik += [((x + .5) * KP, y * KP + 4, r, 'tema', 1.5) for x in range(a, b, 2)]
def arkaduvar(arka, S, IC, K, B, tm, isik):
    H, W = arka.shape; h, g = S.shape; nn = np.zeros((h, g), np.uint8); bos = ~S; arka[buyut(S)] = N['gece'] + 1
    for x, y, w, k, n in sorted(B['i'], key=lambda q: q[4]):
        y0, y1, x0, x1 = max(0, h - y - k), h - y, max(0, x), min(g, x + w); a, l = karo.arka_duvar(tm, (x1 - x0) * KP, (y1 - y0) * KP, n, RS([7, x0, y0, n])); arka[y0 * KP:y1 * KP, x0 * KP:x1 * KP] = a; nn[y0:y1, x0:x1] = n + 1; isik += [(x0 * KP + p, y0 * KP + q, r, t, u) for p, q, r, t, u in l]
    k = buyut((K == KIRIK) | (K == GECIT) & ~IC); d = karo.duvar_doku(tm); arka[k] = np.minimum(np.tile(d, (H // karo.SD + 1, W // karo.SD + 1))[:H, :W] - 1, N['duvar'] + 1)[k]   # kırılır duvarın ve kısayolun arkası: karanlık iç duvar
    P = np.pad(S, 1, mode='edge'); I = np.pad(IC, 1, mode='edge')
    for y, a, b in kosu(IC & bos & P[2:, 1:-1] & (nn < 3)): p = karo.supurgelik(tm, (b - a) * KP); k = arka[(y + 1) * KP - 8:(y + 1) * KP, a * KP:b * KP]; k[:] = np.where(k >= N['odun'], k, p)
    for y, a, b in kosu(IC & bos & P[:-2, 1:-1]): isla(arka, karo.kornis(tm, (b - a) * KP), y * KP, a * KP)
    for yon, dx in ((1, 2), (-1, 0)):   # duvarın açık havada biten yanı ve tepesi
        ac = IC & bos & ~I[1:-1, dx:g + dx] & ~P[1:-1, dx:g + dx]; ac[:, -1 if yon > 0 else 0] = 0
        for x, a, b in kosu(ac.T): p = karo.duvar_ucu(tm, (b - a) * KP, RS([9, x, a]), yon > 0); w = p.shape[1] - karo.TAS; isla(arka, p if yon > 0 else p[:, ::-1], a * KP, (x + 1) * KP - w if yon > 0 else x * KP - karo.TAS)
    ac = IC & bos & ~I[:-2, 1:-1] & ~P[:-2, 1:-1]; ac[0] = 0
    for y, a, b in kosu(ac):
        k = karo.duvar_tepe(tm, (b - a) * KP, RS([10, y, a])); o = arka[y * KP:y * KP + 24, a * KP:b * KP]; yy = np.arange(o.shape[0])[:, None]; o[yy < k] = 0; o[yy == k] = N['duvar'] + 5; o[(yy == k + 1) & (o > 0)] = N['duvar'] + 4
def susler(arka, S, K, B, tm, isik):   # s satırları: yer süsünün tabanı karonun altına oturur, asılı süsün tepesi karonun üstüne bağlanır; boy = o sütundaki boşluk
    h, g = S.shape; D = S | (K == KIRIK) | (K == GECIT)
    for ad, x, y, yon in B['s']:
        r = h - 1 - y
        if ad not in karo.SUS[tm] or not (0 <= r < h and 0 <= x < g): print('süs atlandı:', B['ad'], ad, x - PAY[0], y - PAY[3]); continue
        asili = karo.SUS[tm][ad][1]; n = 1
        while 0 <= (q := r + (n if asili else -n)) < h and not D[q, x]: n += 1
        a, kx, ky, l = karo.sus_al(tm, ad, n * KP); X, Y = x * KP + 8, (r if asili else r + 1) * KP; isla(arka, a if yon > 0 else a[:, ::-1], Y - ky, X - (kx if yon > 0 else a.shape[1] - kx)); isik += [(X + p * yon, Y - q, u, t, 1.9 if t == 'sicak' else 1.6) for p, q, u, t in l]
def isikla(a, on, S, B, tm, isik):   # -> basamak (0…4), tür (0 ortam, 1 sıcak, 2 temanın ışığı)
    H, W = a.shape; h, g = S.shape; q = KP // 2; L = [np.zeros((H // 2, W // 2), np.float32) for _ in range(2)]; T = np.pad(S, 1, mode='edge')
    for x, y, r, tur, guc in isik:   # duvarın arkasına geçmeyen ışık: karo ızgarasında yayılma yolu, açıkta tam daire
        R = int(np.ceil(r)) + 1; cx, cy = int(x // KP), int(y // KP); x0, x1, y0, y1 = max(0, cx - R), min(g, cx + R + 1), max(0, cy - R), min(h, cy + R + 1)
        if x1 <= x0 or y1 <= y0: continue
        s = S[y0:y1, x0:x1]; m = np.where(s, 2.3, 1.).astype(np.float32); d = np.full((y1 - y0 + 2, x1 - x0 + 2), 99, np.float32); d[min(max(cy, y0), y1 - 1) - y0 + 1, min(max(cx, x0), x1 - 1) - x0 + 1] = 0; i = slice(1, -1)
        for _ in range(R + 4):
            e = np.minimum.reduce([d[:-2, i], d[2:, i], d[i, :-2], d[i, 2:]]) + m; e = np.minimum(e, np.minimum.reduce([d[:-2, :-2], d[2:, 2:], d[:-2, 2:], d[2:, :-2]]) + m * 1.414); d[i, i] = np.minimum(d[i, i], e)
        d = np.pad(d[1:-1, 1:-1], 1, mode='edge'); n = (np.arange((x1 - x0) * q) + .5) / q + .5; u = (np.arange((y1 - y0) * q) + .5) / q + .5; f = lambda n: (n.astype(int), (n % 1).astype(np.float32)); (a0, fa), (b0, fb) = f(u), f(n)
        c = d[a0] * (1 - fa)[:, None] + d[a0 + 1] * fa[:, None]; c = c[:, b0] * (1 - fb) + c[:, b0 + 1] * fb; X = (np.arange((x1 - x0) * q) * 2 + 1 + x0 * KP - x) / KP; Y = (np.arange((y1 - y0) * q) * 2 + 1 + y0 * KP - y) / KP
        e = np.maximum(np.sqrt(X[None] ** 2 + Y[:, None] ** 2), c * .92 - .5) / r; v = np.clip(1 - e * e, 0, 1) ** 1.5 * guc; k = L[0 if tur == 'sicak' else 1][y0 * q:y1 * q, x0 * q:x1 * q]; k[:] = np.maximum(k, v) + np.minimum(k, v) * .5
    O = np.zeros((H // 2, W // 2), np.float32); yk = np.hypot(*np.mgrid[-10:10, -10:10] + .5); yk = np.clip(1.15 - yk / 9, 0, 1).astype(np.float32); dol = T[1:-1, 1:-1]   # iç köşeler koyu
    for dy, dx, py, px in ((1, -1, 1, 0), (1, 1, 1, 1), (-1, -1, 0, 0), (-1, 1, 0, 1)):
        for y, x in zip(*np.where(~S & T[1 + dy:h + 1 + dy, 1:-1] & T[1:-1, 1 + dx:g + 1 + dx])): Y, X = (y + py) * q, (x + px) * q; k = O[max(0, Y - 10):Y + 10, max(0, X - 10):X + 10]; k[:] = np.maximum(k, yk[max(0, 10 - Y):, max(0, 10 - X):][:k.shape[0], :k.shape[1]])
    t = L[0] + L[1]; V = (np.minimum(t, 2.6) * 64 - O * 64 + 2 * 64).astype(np.int16); V = np.repeat(np.repeat(V, 2, 0), 2, 1); ark = on == 0; ys, xs = np.arange(H) % KP, np.arange(W) % KP; us, al, so, sa = [buyut(k) for k in komsu(S)]
    du, dd = us * KP + ys[:, None].astype(np.uint8), al * KP + (15 - ys)[:, None].astype(np.uint8); dl, dr = so * KP + xs.astype(np.uint8), sa * KP + (15 - xs).astype(np.uint8); n = np.arange(64)
    f1 = np.where(n < 4, 1.6, np.where(n < 44, 1.15 * np.maximum(0, 1 - n / 44.) ** 1.1, 0)); f2 = np.where(n < 3, 1.1, np.where(n < 26, .7 * (1 - n / 26.), 0)); f3 = np.where(n < 2, 1., np.where(n < 5, .5, 0)); i16 = lambda f: (f * 64).astype(np.int16)
    V -= np.where(ark, i16(f1).take(du) + i16(f2).take(np.minimum(dl, dr)) + i16(f3).take(dd), 0).astype(np.int16); b = ((np.tile(B4, (H // 4 + 1, W // 4 + 1))[:H, :W] - .47) * 64 * .55).astype(np.int16)
    lev = np.clip((V + 32 + b) >> 6, 0, 4).astype(np.uint8); bh = np.tile(B4, (H // 8 + 1, W // 8 + 1))[:H // 2, :W // 2]; c = np.repeat(np.repeat(np.where(L[0] * (.62 + .8 * bh) > L[1], 1, 2) * (t > .16), 2, 0), 2, 1).astype(np.uint8); return lev, c   # iki ışığın sınırı da titreşimli
def firinla(metin, sure=None):   # -> (rgba, bölüm); resim haritadan PAY kadar geniştir
    t0 = time.time(); z = lambda ad: sure is not None and sure.append((ad, round(time.time() - t0, 3))); B = genislet(oku(metin)); K, tm, g, h = B['K'], B['tema'], B['g'], B['h']; W, H = g * KP, h * KP
    S = (K == DOLU) | (K == BUZ); IC = np.zeros((h, g), bool); arka = np.zeros((H, W), np.uint8); on = np.zeros((H, W), np.uint8); isik = []
    for x, y, w, k, n in B['i']: IC[max(0, h - y - k):h - y, max(0, x):x + w] = 1
    for x, y in B['mesale']: isik.append((x * KP + 8, H - y * KP - 14, 6, 'sicak', 2.3))
    for x, y, r in B['isik']: isik.append((x * KP + 8, H - y * KP - 8, r, 'tema', 2.))
    for x, y in B['sunak']: isik.append((x * KP + 8, H - y * KP - 30, 5, 'tema', 1.5))
    for x, y in B['fener']: isik.append((x * KP + 8, H - y * KP - 24, 4, 'tema', 1.7))
    for x, y in B['kapi']: isik.append((x * KP + 8, H - y * KP - 28, 3, 'tema', 1.1))
    # 1 · dolu kütle: her taş kendi derinliğinin tonunda
    D = derinlik(S); z('derinlik'); dis = karo.ic_doku(karo.STIL[tm][0]); sd = karo.SD; dx, dy, yuz, ras = [np.tile(a, (H // sd + 1, W // sd + 1))[:H, :W] for a in dis]
    ix = np.arange(H * W, dtype=np.int32).reshape(H, W); yy, xx = ix // W, ix % W; dc = D.ravel()[(np.clip(yy - dy, 0, H - 1) * W + np.clip(xx - dx, 0, W - 1))]; dc = np.minimum(np.where(dc == 99, D + 6, dc), D + 14) + (ras - .5) * 9
    ton = 1 + (dc[..., None] < karo.ESIK).sum(-1).astype(np.int8); t = np.where(ton > 1, np.clip(ton + np.array([-2, -1, 0, 1], np.int8)[yuz], 1, 7), 1); SP = buyut(S); on[SP] = t[SP].astype(np.uint8); z('kütle')
    kabuk(on, S, IC, tm, 1); ayrinti(on, arka, K, S, IC, tm, isik); z('kabuk')
    arkaduvar(arka, S, IC, K, B, tm, isik); z('duvar'); sm = arka.copy(); susler(arka, S, K, B, tm, isik); sm = (sm != arka) & (on == 0); z('süs')
    a = np.where(on > 0, on, arka); lev, tur = isikla(a, on, S, B, tm, isik); z('ışık'); P, M = karo.isik_paleti(tm); r = P.take(((tur.astype(np.int32) * 5 + lev) * 2 + sm) * M + a, 0); z('renk'); return r, B
def png(yol, a):   # süzgeçsiz RGBA PNG: titreşimli piksel resimde uyarlamalı süzgeçten ~%40 küçük
    h, w = a.shape[:2]; k = zlib.compressobj(9, zlib.DEFLATED, 15, 9); v = k.compress(np.concatenate([np.zeros((h, 1), np.uint8), a.reshape(h, -1)], 1).tobytes()) + k.flush(); p = lambda ad, b: struct.pack('>I', len(b)) + ad + b + struct.pack('>I', zlib.crc32(ad + b))
    with open(yol, 'wb') as d: d.write(b'\x89PNG\r\n\x1a\n' + p(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0)) + p(b'IDAT', v) + p(b'IEND', b''))
def haritalar(): return re.findall(r'"""\n(.*?)"""', open(KOK + '/Cekirdek/Veri/Haritalar.swift').read(), re.S)
def bas(no):   # Kaynak/bolum_<no>.png + gorsel.txt satırı: pivot = haritanın sol ALT köşesi (resimde PAY kadar içeride)
    from uret import yaz
    t = time.time(); r, B = firinla(haritalar()[no]); ad = f'bolum_{no}'; y = f'{KOK}/Kaynak/{ad}.png'; png(y, r); h, w = r.shape[:2]; yaz(ad, [f'{ad} {ad} 0 0 {w} {h} {PAY[0] * KP} {h - PAY[3] * KP}']); print(ad, B['ad'], B['tema'], (w, h), f'{time.time() - t:.2f} sn', os.path.getsize(y) // 1024, 'KB', flush=True)
def kucuk():   # duraklatmadaki harita: karo başına 2×2 piksel, hepsi tek atlasta (haritalar.png), pivot sol üst
    from uret import yaz
    r = [oku(m) for m in haritalar()]; G = max(b['g'] for b in r) * 2; A = np.zeros((sum(b['h'] * 2 + 2 for b in r), G, 4), np.uint8); y = 0; satir = []; renk = lambda v: (v >> 16, v >> 8 & 255, v & 255, 255)
    for no, b in enumerate(r):
        K, g, h = b['K'], b['g'], b['h']; S = (K == DOLU) | (K == BUZ); ic = np.zeros((h, g), bool)
        for x, Y, w, k, _ in b['i']: ic[max(0, h - Y - k):h - Y, max(0, x):x + w] = 1
        a = np.zeros((h, g, 4), np.uint8); a[:] = renk(0x1b1738); a[ic] = renk(0x2a2350); a[S] = renk(0x0f0c1e); a[K == KIRIK] = renk(0x4a4272); a = buyut(a.reshape(h, g, 4)[..., 0], 2)[..., None] * 0 + np.stack([buyut(a[..., i], 2) for i in range(4)], -1)
        s2 = buyut(S, 2); P = np.pad(s2, 1, mode='edge'); acik = ~P[:-2, 1:-1] | ~P[2:, 1:-1] | ~P[1:-1, :-2] | ~P[1:-1, 2:]; a[s2 & acik] = renk(0x7a70a8); a[s2 & ~P[:-2, 1:-1]] = renk(0xb8acd8)
        for v, c in ((TEK, 0x9a8ec0), (DIKEN, 0xe07a6a), (BUZ, 0x9ad0f0)):
            m = np.repeat(np.repeat(K == v, 2, 0), 2, 1); alt = np.zeros_like(m); alt[(1 if v == DIKEN else 0)::2] = 1; a[m & alt] = renk(c)
        A[y:y + h * 2, :g * 2] = a; satir.append(f'harita_{no} haritalar 0 {y} {g * 2} {h * 2} 0 0'); y += h * 2 + 2
    png(KOK + '/Kaynak/haritalar.png', A); yaz('haritalar', satir); print('haritalar', A.shape[1::-1], flush=True)
if __name__ == '__main__':
    a = sys.argv[1:]; t = time.time()
    if a and a[0] == '--dosya': s = []; r, B = firinla(open(a[1]).read(), s); r = r[PAY[2] * KP:-PAY[3] * KP, PAY[0] * KP:-PAY[1] * KP]; png(a[2], r); print(a[2], r.shape[1::-1], f'{time.time() - t:.2f} sn', os.path.getsize(a[2]) // 1024, 'KB', s if os.environ.get('SURE') else '')
    elif len(is_ := [int(v) for v in a if v != 'kucuk'] or list(range(len(haritalar())))) > 1 and a != ['kucuk']:
        import multiprocessing as mp; from concurrent.futures import ProcessPoolExecutor; mp.set_start_method('fork')
        with ProcessPoolExecutor(4) as p: list(p.map(bas, is_))
        kucuk()
    elif a and a[0] == 'kucuk': kucuk()
    else: bas(is_[0]); kucuk()
