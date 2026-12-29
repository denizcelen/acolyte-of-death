# Bölgeye özgü dokuz düşman (Yansıma oyuncunun kendi görsellerini kullanır). Her tür: kendi silüeti, kendi gözü, kendi malzemesi. Ortak parçalar iskelet.py'de.
from iskelet import *
from yenidusman import I
TUR = {}; s_, c_ = math.sin, math.cos
def yur(b, hiz=8., kal=4., boy=18., sek=1.2, eg=6, **f_):   # yürüyüş: b pozundan altı kare; f_: ad -> işlev(faz)
    r = []
    for f in range(6):
        t = f * math.pi / 3; r.append(b | adim(f, hiz=hiz, kal=kal, boy=boy, sek=sek) | dict(eg=b['eg'] + eg + 1.5 * s_(2 * t), fn=12 * s_(t)) | {a: g(t) for a, g in f_.items()})
    return r
def nefes(b, **f_):   # duruş: dört kare
    return [b | dict(k=(b['k'][0], b['k'][1] - d * .5), eg=b['eg'] + d * 1.4, bas=b['bas'] + d * 2, e1=(b['e1'][0], b['e1'][1] - d * .5), e2=(b['e2'][0], b['e2'][1] - d * .4), fn=(7, 0, -7, 0)[i]) | {a: g(d) for a, g in f_.items()} for i, d in enumerate((0, .8, 1.5, .8))]
# ============ KONTUN MAHZENİ ============
# --- Kan Uşağı: eğik duran sıska kâhya; dik yaka, kırlangıç kuyruk, elinde kocaman kadeh, öteki elinde uzun tırnaklar; gözünde tek yuvarlak cam
def usak(p):
    T = Tuval(170, 130, 78, 26); k, e = p['k'], p['eg']; G = yerel(k, -e); C = 'siyah'
    bacaklar(T, p, 9.8, 2.4, C, C, 'gece', 1.7, -1, 5.4, 1.8); o1, o2 = G(2.6, 14), G(-2.6, 14.4)
    d2, h2 = uzuv(T, o2, p['e2'], 10, 10.6, (2.6, 2., 1.7), 'kadife', -4, 6); T.elips(h2, 2., 1.9, 'bez', 7)
    for x in (-3.4, .6): kumas(T, etek(G, x, 2, 19 - (x > 0) * 4, e, 4, p['fn'] * .12 - 2), [4.6, 5.4, 5, 3.4, 1.6], 'kadife', -1 + (x > 0) * 4, (0, 1, 2), ((.2, 3), (.7, 5)))   # iki kuyruk
    T.kapsul(G(0, 0), G(0, 12), 3.4, 5.4, 'kadife', 0); g = T.grup - 1; T.cokgen([G(1.6, 14.6), G(5.4, 13), G(4.2, 2), G(2.6, 1.4)], 'bez', 2, 5.6); cizik(T, G(2.2, 13), G(2.6, 2), d=-2, g=g); [T.nokta(*G(4.2, y), 'altin', 3, 9) for y in (10.4, 7.2, 4)]
    if p['kad']:   # kadeh: sap, tas, içinde koyu lila
        K = yerel(top(h2, (0, 1)), p['kd']); T.kapsul(K(0, -4), K(0, 3), .9, .9, 'altin', 9); T.kapsul(K(-2.8, -4.4), K(2.8, -4.4), .9, .9, 'altin', 9); T.cokgen([K(-5, 11), K(5.4, 11), K(3.6, 4.4), K(1, 2.6), K(-1, 2.6), K(-3.4, 4.4)], 'altin', 2, 9.4); g = T.grup - 1; leke(T, [K(-5, 11), K(-1.6, 11), K(-1.4, 3), K(-3.4, 4.4)], -1, g); T.cokgen([K(-4.4, 12), K(4.8, 12), K(4.8, 10.4), K(-4.4, 10.4)], 'lila', 1 + p['dol'], 9.8)
        if p['dol'] > 1: [T.nokta(*K(x, 14 + y), 'lila', 3, 20) for x, y in ((-2, 0), (1.6, 2.4), (3.4, -.4))]
    d1, h = uzuv(T, o1, p['e1'], 10, 10.6, (2.9, 2.2, 1.9), 'kadife', 9, 12); T.kapsul(lerp(d1, h, .72), h, 2.3, 2.4, 'bez', 13); T.elips(h, 2.1, 2., 'kemik', 14); a = p['tr']
    for i in range(4): q = yon(a + 24 - i * 16, 7. + (i in (1, 2)) * 2); T.kapsul(h, top(h, q), .9, .3, 'kemik', 14.4 + i * .1)
    R = yerel(G(3., 18.6), -e * .4 - p['bas'])   # yaka, dar uzun baş, geriye yapışık saç
    plaka(T, [R(-2., -6), R(-7, -3), R(-8.6, 6.6), R(-4.4, 2.4), R(-1.6, -1)], 'kadife', 6, 1.2, 2); T.elips(R(0, 1.4), 4.6, 6., 'kemik', 10, -e); T.kapsul(R(2.8, .4), R(6.4, -1.4), 1.3, .6, 'kemik', 12); T.kapsul(R(-.4, -3.4), R(2.4, -4.6), 2., 1.4, 'kemik', 10.4)
    T.cokgen([R(-5, 1), R(-5.4, 5), R(-2.4, 8), R(2.4, 7.8), R(3.8, 5.6), R(-1, 5), R(-2.6, 0)], 'siyah', 1, 14); T.kapsul(R(-5, 2), R(-10, -1 + p['fn'] * .1), 1.2, .5, 'siyah', 6); cizik(T, R(1.4, -3), R(4.2, -3.4), d=-2)
    q = p['sn']; c = R(3., 2.); T.elips(c, 2.4, 2.4, 'altin', 14.6); T.elips(c, 1.5, 1.5, 'gece', 18); T.nokta(c[0], c[1], 'kadife' if q else 'kor', max(0, 3 - q), 40) if q < 3 else None
    zincir(T, [R(3.4, .4), R(2, -3), G(4, 11)], 'altin', 15, .6, 2.); return T
U = lambda **q: I(**{a: v for a, v in q.items()}) | dict(kad=1, kd=0, dol=1, tr=-40) | {a: v for a, v in q.items() if a in ('kad', 'kd', 'dol', 'tr')}
b = U(k=(0, 19), eg=16, e1=(9, 15), e2=(-6, 27), on=(4, 0), ar=(-5, 0), bas=6); H = {}
H['bekle'] = nefes(b, kd=lambda d: 6 - d * 6, tr=lambda d: -46 + d * 8); H['yuru'] = yur(b, hiz=7, eg=6, e1=lambda t: (11 + 2 * c_(t), 18), kd=lambda t: 5 * s_(t))
H |= tepki(b, 1., vyukari=dict(tr=70, kad=0), vorta=dict(tr=10, kad=0), vasagi=dict(tr=-60, kad=0), havada=dict(tr=120, kad=0), yerde=dict(tr=180, kad=0), sersem=dict(tr=-90, kad=0), acik=dict(tr=100, kad=0), cokus=dict(tr=-10, kad=0))
h = b | dict(k=(-5, 18), eg=-8, e1=(-10, 31), e2=(-13, 24), tr=110, on=(6, 0), ar=(-10, 0), bas=8, kd=14); v = b | dict(k=(9, 15), eg=36, e1=(29, 19), e2=(-7, 20), tr=-12, on=(17, 0), ar=(-9, 0), ay=(0, -24), bas=-14, kd=-16)
H['pence'] = vur(b, h, v, v | dict(e1=(25, 9), tr=-50, eg=42), dict(tr=126, e1=(-12, 32)))
h = b | dict(k=(0, 20), eg=-10, e1=(12, 24), e2=(6, 44), tr=30, kd=-14, dol=1, bas=-14); v = h | dict(eg=-20, e2=(3, 46), kd=-40, dol=2, bas=-24, e1=(8, 34), tr=70)
H['ic'] = vur(b, h, v, v | dict(dol=0, kd=-60, k=(0, 19)), dict(dol=2, e2=(6, 45), k=(0, 21)))
TUR['usak'] = (usak, H, ('havada',))
# ============ KEMİK OCAĞI ============
# --- Körükçü: iri kısa bacaklı demirci yamağı; bedeni kadar körüğü iki kulpundan tutar, ağzından kor ışığı çıkar; başında ızgaralı demir kova
def korukcu(p):
    T = Tuval(220, 140, 92, 26); k, e = p['k'], p['eg']; G = yerel(k, -e)
    bacaklar(T, p, 7.6, 4., 'deri', None, 'demir', 3., -1, 5, 2.9); o1, o2 = G(4.4, 13.6), G(-3, 14.4)
    B = yerel(p['kb'], p['kq']); a = p['ac']; ust, alt = B(-9, 4 + 9.4 * a), B(-9, -4 - 9.4 * a)
    d2, h2 = uzuv(T, o2, ust, 9.4, 9.6, (4., 3.2, 3.), 'ten', -4, 12); T.elips(h2, 2.8, 2.6, 'deri', 20)
    T.kapsul(G(0, 1), G(-1, 11.6), 7.6, 9., 'ten', 0); T.elips(G(-3, 13), 9., 7.4, 'deri', .6, -e); kumas(T, etek(G, 2.4, 12, 19, e, 4, p['fn'] * .1), [8, 11, 12, 12.6, 12], 'deri', 9, (1, 2, 2, 1, 0), ((.12, 3), (.4, 1), (.66, 4), (.92, 2))); T.kapsul(G(-6.6, 3), G(7.6, 2.4), 1.3, 1.3, 'pas', 10)
    # körük: iki tahta kanat, arada kıvrımlı deri, önde demir ağız
    n = [B(14, 0)]; ky = lambda y: [B(-9 + i * 5.6, y * (4 + 9.4 * a) * (1 - (i / 4.4) ** 1.5)) for i in range(5)]
    U_, A_ = ky(1), ky(-1); T.cokgen(U_ + A_[::-1], 'kulkizil', 2, 14); g = T.grup - 1
    for i in range(5): x = -7.4 + i * 3.6; q = (1 - ((x + 9) / 24.6) ** 1.5) * (4 + 9.4 * a); cizik(T, B(x, q), B(x + 1.6, 0), B(x, -q), d=-1, g=g); cizik(T, B(x + 1, q), B(x + 2.6, 0), B(x + 1, -q), d=1, g=g)
    for l, z in ((U_, 15), (A_, 15.2)): T.kapsul(l[0], l[-1], 1.8, 1.2, 'ahsap', z)
    T.kapsul(ust, B(-14, 5 + 10.6 * a), 1.3, 1.2, 'ahsap', 15.4); T.kapsul(alt, B(-14, -5 - 10.6 * a), 1.3, 1.2, 'ahsap', 15.4); T.kapsul(B(11, 0), B(17, 0), 2.6, 2.2, 'demir', 16); T.kapsul(B(17, 0), B(23, 0), 1.7, 2.3, 'demir', 16.4); [T.nokta(*B(x, y), 'altin', 3, 22) for x, y in ((12, 1.4), (12, -1.6))]
    c = B(23.6, 0); T.elips(c, 1.4, 2., 'kor' if p['kr'] else 'gece', 24); T.nokta(c[0], c[1], 'kor', 1 + p['kr'], 40) if p['sn'] < 2 else None
    d1, h = uzuv(T, o1, alt, 9.4, 9.6, (4.6, 3.6, 3.2), 'ten', 17, 21); T.kapsul(lerp(d1, h, .5), h, 3.4, 3.4, 'deri', 21.4); T.elips(h, 3., 2.8, 'deri', 22)
    R = yerel(G(5.6, 19.2), -e * .4 - p['bas']); T.kapsul(R(0, -4.6), R(0, -3), 4.6, 4.8, 'ten', 10)   # kova baş, ızgara
    plaka(T, [R(-5.4, -4.6), R(6.4, -4.6), R(5.2, 8), R(-4.2, 8)], 'pas', 20, 1.6, 2, .02); g = T.grup - 1; T.kapsul(R(-5.8, -4.6), R(6.8, -4.6), 1., 1., 'demir', 22); T.kapsul(R(-4.6, 8), R(5.6, 8), .9, .9, 'demir', 22); cizik(T, R(-2, 7), R(-3, 1), R(-1.8, -2), d=-1, g=g)
    for y in (3.6, .8): isik(T, R(.6, y), R(5.2, y), m='gece', t=0, z=23); (isik(T, R(1.4, y), R(5, y), m='kor', t=max(0, 2 - p['sn']), z=24) if p['sn'] < 3 else None)
    return T
Kk = lambda **q: I(**q) | dict(kb=(14, 16), kq=0, ac=.6, kr=1) | {a: v for a, v in q.items() if a in ('kb', 'kq', 'ac', 'kr')}
b = Kk(k=(0, 15.4), eg=10, on=(7, 0), ar=(-7, 0)); H = {}
H['bekle'] = nefes(b, ac=lambda d: .4 + d * .24, kb=lambda d: (14, 16 - d * .4)); H['yuru'] = yur(b, hiz=6, kal=3, boy=15, sek=1.2, eg=4, kb=lambda t: (14 + c_(t), 17 + .8 * s_(2 * t)), kq=lambda t: 3 * s_(t))
H |= tepki(b, .8, vyukari=dict(kb=(12, 30), kq=50, ac=.9), vorta=dict(kb=(6, 17), kq=20, ac=.2), vasagi=dict(kb=(16, 8), kq=-24, ac=.3), havada=[dict(kb=(6, 34), kq=80, ac=.8), dict(kb=(-6, 30), kq=120, ac=.7)], sersem=[dict(kb=(15, 7), kq=-16, ac=.2, kr=0), dict(kb=(16, 6.4), kq=-20, ac=.15, kr=0)],
           acik=[dict(kb=(3, 32), kq=60, ac=1.), dict(kb=(5, 24), kq=30, ac=.8)], yerde=dict(kb=(14, 8), kq=20, ac=.3, kr=0), olum=[{}, {}, dict(kr=0), dict(kr=0, ac=.1, kb=(14, 5), kq=0)], cokus=[{}, dict(kb=(18, 6), kq=-8, ac=.2, kr=0), dict(kb=(20, 4), kq=0, ac=.12, kr=0), dict(kb=(20, 4), kq=0, ac=.08, kr=0)])
h = b | dict(k=(-4, 15), eg=-6, kb=(8, 20), kq=20, ac=1.15, on=(6, 0), ar=(-10, 0), bas=6); v = b | dict(k=(4, 14), eg=20, kb=(19, 18), kq=6, ac=.05, on=(12, 0), ar=(-9, 0), bas=-10, kr=2)
H['kor'] = vur(b, h, v | dict(kq=26), v | dict(kq=14), dict(ac=1.25, kr=2, kb=(7, 20.6)))
h = b | dict(k=(-5, 14.4), eg=-2, kb=(8, 16), kq=2, ac=1.3, on=(7, 0), ar=(-12, 0)); v = b | dict(k=(1, 13.4), eg=18, kb=(18, 15), kq=0, ac=.45, on=(12, 0), ar=(-12, 0), bas=-8, kr=2)
H['ufle'] = [ara(b, h, .5), h, h | dict(ac=1.4, kb=(7, 16)), v, v | dict(ac=.1, kb=(19, 15)), ara(v, b, .6)]
h = b | dict(k=(-5, 16), eg=-14, kb=(0, 26), kq=70, ac=.1, on=(6, 0), ar=(-10, 0)); v = b | dict(k=(9, 13), eg=32, kb=(24, 14), kq=-20, ac=.1, on=(17, 0), ar=(-8, 0), bas=-14)
H['vur'] = vur(b, h, v, v | dict(kb=(23, 11), kq=-28), dict(kb=(-3, 28), kq=80))
TUR['korukcu'] = (korukcu, H, ('havada',))
# ============ KOR KUYUSU ============
# --- Asılı Madenci: alnında mumlu miğfer, sırtında halat kangalı, bir eli tırmanma kancası, öteki kazma; yüzü kurum maskesi, tek göz mum ışığı
def madenci(p):
    T = Tuval(190, 170, 84, 28); k, e = p['k'], p['eg']; G = yerel(k, -e)
    kn = bacaklar(T, p, 9., 2.9, 'bez', None, 'deri', 2.2, -1, 4.8, 2.4); [T.kapsul(lerp(d, bi, .1), lerp(d, bi, .3), 3.2, 3.2, 'deri', z) for (ka, d, bi), z in zip(kn, (6, -3))]   # dizlik
    o1, o2 = G(3, 13), G(-2.6, 13.6); d2, h2 = uzuv(T, o2, p['e2'], 9.8, 10.4, (2.7, 2.2, 2.), 'ten', -5, 3 if p['ks'] else -2); T.elips(h2, 2.4, 2.2, 'deri', 5)
    S2 = sap(h2, p['s2']); c = [S2(-1), S2(4), S2(8, .4), S2(10.6, 3.4), S2(9.6, 7), S2(6.4, 8.2)]   # tırmanma kancası
    for i in range(5): T.kapsul(c[i], c[i + 1], (1.3, 1.4, 1.4, 1.2, .9)[i], (1.4, 1.4, 1.2, .9, .4)[i], 'celik', 6)
    T.kapsul(G(0, 0), G(0, 11.6), 4.2, 5.8, 'ten', 0); kumas(T, etek(G, .6, 11.4, 17, e, 3, p['fn'] * .08), [8, 10, 9.4, 9], 'deri', 4, (1, 2, 1, 0), ((.2, 3), (.7, 4)))
    for i in range(3): halka(T, G(-5.4, 10.4 - i * .6), 6.4 - i * .5, 5.8 - i * .5, 1.7, 'saman', 5 + i * .4, -e, kay=.05 * i)   # halat kangalı
    T.kapsul(G(-5, 15), G(4.6, 3), 1.1, 1.1, 'saman', 10); T.kapsul(G(-3.8, 1.6), G(4.6, 1.2), 1.3, 1.3, 'deri', 9)
    S = sap(p['e1'], p['sil'], p['ag']); T.kapsul(S(-9), S(17), 1.3, 1.3, 'ahsap', 12)   # kazma
    l = [S(14, -10), S(17, -5.6), S(18, 0), S(17, 5.6), S(14, 10)]; [T.kapsul(l[i], l[i + 1], (.4, 1.6, 2., 1.6)[i], (1.6, 2., 1.6, .4)[i], 'celik', 14) for i in range(4)]; T.kapsul(S(15.6), S(19.4), 1.9, 1.9, 'pas', 14.6)
    d1, h = uzuv(T, o1, p['e1'], 9.8, 10.4, (3., 2.5, 2.2), 'ten', 15, 17); sargi(T, lerp(d1, h, .4), h, 2.4, 2); T.elips(h, 2.5, 2.3, 'deri', 18)
    R = yerel(G(3.2, 18.4), -e * .4 - p['bas']); T.elips(R(0, .4), 5., 5.4, 'ten', 10); T.cokgen([R(-1, -.6), R(5.4, -.2), R(5, -5), R(1, -6.4), R(-2, -4)], 'siyah', 1, 16)   # ağız bezi
    T.kapsul(R(-6.4, 3), R(7.6, 2.4), 1.2, 1., 'pas', 17); T.elips(R(0, 4.4), 6., 4.6, 'pas', 15.4); T.kapsul(R(-3, 7.4), R(3, 7.6), 1.1, 1., 'demir', 18); m = R(4.6, 5.6)   # miğfer, mum
    T.kapsul(m, top(m, (0, 4)), 1.5, 1.4, 'kemik', 20); q = p['sn']
    if q < 2: alev(T, top(m, (0, 5.4)), 90 + p['fn'], 6.4 - q * 2, 1.7, p['fn'] * .2, 40)
    T.elips(R(3., .9), 1.9, 1.4, 'gece', 17.6); g = R(3.2, 1.2); T.nokta(g[0], g[1], 'kor', max(0, 3 - q), 41, 2, 1) if q < 3 else None; return T
Md = lambda **q: I(**q) | dict(s2=100, ks=0) | {a: v for a, v in q.items() if a in ('s2', 'ks')}
b = Md(k=(0, 17.6), eg=12, e1=(13, 19), e2=(-6, 16), sil=58, s2=-60, on=(6, 0), ar=(-6, 0)); H = {}
H['bekle'] = nefes(b, sil=lambda d: 58 + 4 * d); H['yuru'] = yur(b, hiz=7.4, boy=17, e1=lambda t: (13 + c_(t), 20), sil=lambda t: 64 + 5 * s_(t), e2=lambda t: (-6 - 4 * c_(t), 16))
H |= tepki(b, .94, vyukari=dict(sil=100, s2=140), vorta=dict(sil=80, s2=30), vasagi=dict(sil=-14, s2=-40), havada=[dict(sil=130, s2=150), dict(sil=150, s2=190)], sersem=dict(sil=-24, s2=-90), acik=[dict(sil=134, s2=150), dict(sil=170, s2=200)], yerde=dict(sil=176, s2=180), cokus=[{}, dict(sil=-10, s2=-30), dict(sil=0, s2=-10), dict(sil=0, s2=0)])
as_ = b | dict(k=(0, 21), eg=-4, e2=(-1, 52), s2=88, e1=(12, 24), sil=40, on=(3, 5), ar=(-4, 1.4), ay=(-30, -50), bas=22, ks=1); H['asili'] = [as_, as_ | dict(k=(1, 23), on=(6, 9), ar=(-6, 3), e1=(13, 27), sil=52)]
h = b | dict(k=(-4, 18.4), eg=-14, e1=(-1, 41), sil=126, e2=(8, 25), s2=20, on=(6, 0), ar=(-9, 0), bas=8); v = b | dict(k=(9, 13), eg=40, e1=(32, 17), sil=-8, e2=(3, 16), s2=-50, on=(17, 0), ar=(-9, 0), ay=(0, -26), bas=-16)
H['kazma'] = vur(b, h, v, v | dict(e1=(31, 10), sil=-28), dict(e1=(-3, 41), sil=136, k=(-5, 18)))
g0 = as_ | dict(k=(0, 24), eg=26, bas=30, e1=(9, 20), sil=-30, on=(6, 13), ar=(-3, 10)); g1 = b | dict(k=(0, 19), eg=8, e1=(13, 36), e2=(-11, 36), sil=70, s2=100, on=(5, 6), ar=(-5, 3), ay=(-50, -60), bas=26); g2 = b | dict(k=(0, 9.6), eg=34, e1=(16, 11), e2=(-10, 9), sil=-6, s2=-30, on=(9, 0), ar=(-8, 0), bas=6)
H['dus'] = [as_ | dict(bas=30), g0, g0 | dict(k=(0, 25), eg=32), g1, g2, ara(g2, b, .5)]
TUR['madenci'] = (madenci, H, ('havada', 'asili'))
# ============ DONUK AVLU ============
# --- Donmuş Nöbetçi: kare omuzlu taş kesilmiş zırh; köşeli kule miğfer, omuzlarında ve mızrağında buz sarkıtı; göz ince dik buz yarığı. heykel: bütünüyle buz içinde, gözü sönük
def nobetci(p):
    T = Tuval(230, 150, 92, 26); k, e = p['k'], p['eg']; G = yerel(k, -e); hy = p['hy']; C = 'tas'
    kn = bacaklar(T, p, 10., 3.6, C, None, C, 2.6, -1, 5, 2.9); [T.kapsul(lerp(d, bi, .1), lerp(d, bi, .8), 3.8, 3.4, 'demir', z) for (ka, d, bi), z in zip(kn, (5, -3))]
    o1, o2 = G(5, 15.6), G(-4.4, 16); S = sap(p['e1'], p['sil'], p['ag']); h2 = S(p['iki']) if p['iki'] else p['e2']; d2, h2 = uzuv(T, o2, h2, 10, 10.6, (3.6, 3., 2.8), 'demir', -5, 10 if p['iki'] else -3); T.elips(h2, 2.8, 2.6, C, 16 if p['iki'] else -2)
    kumas(T, etek(G, -5, 14, 26, e, 4, p['fn'] * .1 - 2), [11, 13, 13.4, 13, 12], 'yildiz', -4, (0, 1, 0, 1), ((.12, 4), (.4, 2), (.7, 5), (.92, 2)))   # sert pelerin
    plaka(T, [G(-5, -2), G(5.6, -2), G(6.8, 7), G(8.6, 15.4), G(-8, 16), G(-6.4, 7)], C, 1, 2.2, 1, .05); g = T.grup - 1; cizik(T, G(1, 15), G(1.4, 0), d=-1, g=g); cizik(T, G(-6, 7), G(7, 6.4), d=-1, g=g); T.kapsul(G(-5.4, .6), G(6, .2), 1.5, 1.5, 'demir', 6)
    kumas(T, etek(G, 1.4, -1, 9, e, 2, 0), [9, 10, 9.6], 'yildiz', 5, (1, 2, 1), ((.3, 3), (.7, 2)))
    T.kapsul(S(-20), S(34), 1.4, 1.3, 'demir', 13); plaka(T, [S(33, -2.8), S(38, -4.2), S(50, 0), S(38, 4.2), S(33, 2.8)], 'buz', 14, 1.4, 2, .08); T.kapsul(S(32), S(34.6), 2.3, 2.3, C, 14.6)
    for x in (10, 18, 26): q = S(x); kristal(T, q, -90, 4.6 + (x % 4) + hy * 2, 1.2, 14.4)
    d1, h = uzuv(T, o1, p['e1'], 10, 10.6, (3.9, 3.3, 3.), 'demir', 15, 17); T.elips(h, 3., 2.8, C, 18)
    for o, z in ((o2, -1), (o1, 20)): plaka(T, [top(o, (-6.4, -2)), top(o, (-5.4, 4.4)), top(o, (4.6, 5.2)), top(o, (6.6, -1)), top(o, (4, -4)), top(o, (-4, -4))], C, z, 1.7, 2, .04); [kristal(T, top(o, (x, 4)), a, L + hy * 2, 1.7, z + 2) for x, a, L in ((-4.6, 124, 8), (-1.6, 102, 9))[:2 if z > 0 else 1]]
    R = yerel(G(1.4, 21.4), -e * .4 - p['bas'])   # kule miğfer
    plaka(T, [R(-5.2, -4.6), R(5.6, -4.6), R(6.2, 6.4), R(5.8, 10), R(3.4, 8), R(1, 10.4), R(-1.6, 8), R(-4, 10), R(-5.8, 6.4)], C, 24, 1.7, 2, .06); g = T.grup - 1; cizik(T, R(-5, 5.4), R(5.8, 5.4), d=-1, g=g); T.kapsul(R(-4.4, -4.8), R(5, -4.8), 1.3, 1.3, 'demir', 25); [kristal(T, R(x, 8.6), a - e * .4 - p['bas'], L + hy * 2, 1.5, 23) for x, a, L in ((-3.6, 108, 6), (3.4, 76, 5))]
    q = p['sn'] if not hy else 3; isik(T, R(2.4, 4), R(2.4, -2.6), m='gece', t=0, z=30); isik(T, R(3.4, 4), R(3.4, -2.6), m='gece', t=0, z=30)
    if q < 3: isik(T, R(3., 3.2 - q), R(3., -1.8 + q), m='buz', t=3 - q, z=34)
    if hy:   # buz kılıf: ayak dibinde kütle, gövdede levhalar
        for x, a, L, w in ((-9, 104, 17, 4), (8, 80, 15, 3.6), (-3, 96, 11, 4), (3.6, 84, 12, 4)): kristal(T, (x, -1), a, L, w, 26)
        for x, y, a, L in ((-7, 12, 250, 9), (4, 15, 280, 8), (0, 24, 270, 7)): kristal(T, G(x, y - 2), a, L, 2.2, 26)
    return T
Nb = lambda **q: I(**q) | dict(hy=0) | {a: v for a, v in q.items() if a in ('hy',)}
b = Nb(k=(0, 19.6), eg=6, e1=(12, 25), e2=(-8, 18), sil=82, on=(6, 0), ar=(-6, 0)); H = {}
H['bekle'] = nefes(b, sil=lambda d: 82 + 2 * d); H['yuru'] = yur(b, hiz=10, kal=5, boy=18.6, sek=1.6, eg=12, e1=lambda t: (13 + 2 * c_(t), 24), sil=lambda t: 40 + 6 * s_(t), e2=lambda t: (-8 - 4 * c_(t), 18)); H['heykel'] = [b | dict(hy=1, eg=0, bas=0, on=(5, 0), ar=(-5, 0), sil=90, e1=(11, 25), e2=(-7, 17))]
H |= tepki(b, 1.03, vyukari=dict(sil=112), vorta=dict(sil=100), vasagi=dict(sil=10), havada=[dict(sil=130), dict(sil=152)], sersem=dict(sil=-10), acik=[dict(sil=128), dict(sil=160)], yerde=dict(sil=177), cokus=[{}, dict(sil=-6), dict(sil=0), dict(sil=0)])
h = b | dict(k=(-7, 17), eg=-4, e1=(-9, 24), sil=0, iki=13, on=(5, 0), ar=(-12, 0), bas=2); v = b | dict(k=(11, 14.6), eg=30, e1=(26, 24), sil=0, iki=-12, on=(20, 0), ar=(-10, 0), ay=(0, -26), bas=-22)
H['mizrak'] = vur(b, h, v, v | dict(e1=(20, 24)), dict(k=(-8, 16.6), e1=(-12, 24)))
h = b | dict(k=(-4, 21), eg=-16, e1=(-3, 44), sil=118, iki=-9, on=(7, 1), ar=(-9, 0), ay=(16, 0), bas=8); v = b | dict(k=(11, 13), eg=42, e1=(25, 17), sil=-20, iki=-9, on=(20, 0), ar=(-10, 0), ay=(0, -26), bas=-18)
H['cak'] = vur(b, h, v, v | dict(e1=(24, 14), sil=-24), dict(e1=(-5, 45), sil=126, k=(-5, 21.6)))
TUR['nobetci'] = (nobetci, H, ('havada',))
# ============ BATIK MANASTIR ============
# --- Dipteki: şişmiş boğulmuş beden; yere değen perdeli eller, yosun saçlar, sırtında deniz kabuğu ve ağ parçası; göz yosunun ardında iki soluk balık gözü
def dipteki(p):
    T = Tuval(190, 130, 88, 26); k, e = p['k'], p['eg']; G = yerel(k, -e); C = 'islak'
    bacaklar(T, p, 6.6, 3.2, C, None, C, 2.3, -1, 5.6, 2.); o1, o2 = G(5, 11), G(-2, 12.6)
    d2, h2 = uzuv(T, o2, p['e2'], 12, 13, (2.9, 2.2, 2.), C, -5, 4)
    def pence(h, a, z):   # perdeli el
        for i, x in enumerate((-34, -8, 18, 44)): T.kapsul(h, top(h, yon(a + x, 7.4)), 1.1, .6, C, z, kay=.12)
        T.cokgen([h] + [top(h, yon(a + x, 5.2)) for x in (-34, -8, 18, 44)], 'curuk', 1, z - .2); T.elips(h, 2.4, 2.2, C, z + .3)
    pence(h2, p['t2'], 5)
    T.elips(G(-2.4, 6), 10.4, 8.4, C, 0, -e, .02); g = T.grup - 1; T.elips(G(3, 3.4), 7.6, 6., 'curuk', 2, -e, .04)   # sırt kamburu, solgun karın
    for x, y in ((-9, 8), (-6.4, 12), (-2, 13.4)): cizik(T, G(x, y), G(x + 3, y - 4), d=-1, g=g)
    for c, a_ in ((G(-9.4, 10), 150), (G(-5.6, 13.6), 118), (G(-1, 14.6), 96)): T.cokgen([top(c, yon(a_ - 90, 2.2)), top(c, yon(a_ + 90, 2.2)), top(c, yon(a_, 5.6))], 'curuk', 2, 1)   # sırt yüzgeci
    ag = [G(-10, 3), G(-6, 9), G(0, 11), G(5, 8)]; cizgi(T, *ag, m='bez', t=2, z=12); cizgi(T, *[top(q, (0, -4)) for q in ag], m='bez', t=1, z=12); [cizgi(T, q, top(q, (1, -5)), m='bez', t=2, z=12.1) for q in ag]
    R = yerel(G(8.4, 11.4), -e * .4 - p['bas']); T.elips(R(0, 0), 6.2, 5.6, C, 10); T.cokgen([R(1.4, -1.4), R(6.4, -1.6), R(6, -3.4 - p['ger']), R(1.6, -4 - p['ger'])], 'gece', 0, 16)
    for x in (2.6, 4., 5.4): T.nokta(*R(x, -1.9), 'kemik', 3, 22); T.nokta(*R(x - .4, -3.2 - p['ger']), 'kemik', 2, 22)
    for i, (x, y, L) in enumerate(((-4.6, 3, 15), (-2, 5, 17), (.8, 5.4, 12), (3.4, 4.6, 7.6))): l = kiv_cizgi(R(x, y), p['sc'] + i * 5, 4, L / 4, 5, 9, p['fn'] * .1 + i); T.serit(l, [2.6, 3, 2.6, 2, .8], 'curuk', 17 + i * .2, (0, 1, 2), .01)   # yosun saç
    q = p['sn']; c = R(2.4, 1.6); c2 = R(5.4, 1.4); [T.elips(c_, r, r, 'gece', 20) for c_, r in ((c, 2.), (c2, 1.5))]
    if q < 3: T.elips(c, 1.4, 1.4, 'ruh', 24, kay=.3 - q * .3); T.nokta(c[0] + .4, c[1], 'gece', 0, 41); T.nokta(c2[0], c2[1], 'ruh', max(0, 3 - q), 41)
    d1, h = uzuv(T, o1, p['e1'], 12, 13, (3.2, 2.5, 2.2), C, 22, 24); pence(h, p['t1'], 25); T.elips(top(o1, (0, .6)), 3.8, 3.2, C, 25.4, kay=.04); return T
Dp = lambda **q: I(**q) | dict(t1=-20, t2=-20, sc=-100) | {a: v for a, v in q.items() if a in ('t1', 't2', 'sc')}
b = Dp(k=(-2, 13), eg=26, e1=(17, 4), e2=(6, 3), on=(3, 0), ar=(-8, 0), ger=1, bas=-10); H = {}
H['bekle'] = nefes(b, ger=lambda d: 1 + d); H['yuru'] = yur(b, hiz=6, kal=3, boy=12.4, sek=1.2, eg=6, e1=lambda t: (17 + 6 * c_(t), 3 + max(0, 4 * s_(t))), e2=lambda t: (8 - 6 * c_(t), 3 + max(0, -4 * s_(t))))
H |= tepki(b, .7, vyukari=dict(t1=50, t2=120, sc=-60), vorta=dict(t1=20, sc=-30), vasagi=dict(t1=-20, sc=-140), havada=[dict(t1=120, t2=140, sc=-30), dict(t1=150, t2=160, sc=0)], sersem=dict(t1=-60, t2=-70), acik=[dict(t1=110, t2=130, sc=-70), dict(t1=150, t2=170)], yerde=dict(t1=178, t2=178, sc=170), cokus=[{}, dict(t1=-10, t2=-10), dict(t1=0, t2=0, sc=-20), dict(t1=0, t2=0, sc=-10)])
g0 = b | dict(k=(0, 3), eg=10, e1=(12, 12), e2=(-10, 10), t1=70, t2=110, on=(5, -2), ar=(-5, -2), bas=-16, sc=-80); v = b | dict(k=(2, 17), eg=2, e1=(20, 24), e2=(16, 32), t1=-6, t2=6, on=(6, 0), ar=(-7, 0), ger=5, bas=-20, sc=-70)
H['yakala'] = [g0 | dict(k=(0, 0)), g0, g0 | dict(k=(0, 6), e1=(13, 22), e2=(-9, 21), t1=84, t2=96), v, v | dict(e1=(15, 18), e2=(12, 22), t1=-50, t2=-40, ger=2), ara(v, b, .6)]
TUR['dipteki'] = (dipteki, H, ('havada',))
# ============ DARAĞACI UÇURUMU ============
# --- İpteki: boynunda ilmek, başında dikişli çuval, uzun yırtık gömlek; kolları gevşek, bir ayağında pranga topu. Göz: çuvalın tek düğme deliğinden mor ışık
def ipteki(p):
    T = Tuval(190, 150, 88, 28); k, e = p['k'], p['eg']; G = yerel(k, -e)
    kn = bacaklar(T, p, 9.4, 2.1, 'ten', None, 'ten', 1.7, -1, 4.6, 1.7); T.kapsul(lerp(kn[1][1], kn[1][2], .7), lerp(kn[1][1], kn[1][2], .95), 2.4, 2.4, 'demir', 0)
    zincir(T, sark(kn[1][2], p['pt'], 7, 2), 'demir', 1, 1.5, 2.8); T.elips(p['pt'], 4.2, 4.2, 'demir', 2)   # pranga topu
    o1, o2 = G(2.4, 12.4), G(-2.4, 12.8); d2, h2 = uzuv(T, o2, p['e2'], 9.8, 10, (2.2, 1.7, 1.5), 'ten', -5, -3); T.elips(h2, 1.9, 1.8, 'ten', -2.6); T.kapsul(lerp(d2, h2, .7), lerp(d2, h2, .9), 2., 2., 'saman', -2)
    T.kapsul(G(0, 0), G(0, 12), 3.4, 5., 'bez', 0); kumas(T, etek(G, .2, 6, 17, e, 4, p['fn'] * .16), [9, 9.6, 10.4, 11, 10.6], 'bez', 3, (1, 2, 1, 2, 0), ((.08, 5), (.3, 2), (.5, 7), (.72, 3), (.93, 6)))
    g = T.grup - 1; T.kapsul(G(-3.6, 5.4), G(4, 5), 1., 1., 'saman', 6); cizik(T, G(-1, 11), G(1, 7), d=-2); cizik(T, G(2.6, 11), G(1.2, 7), d=-2)
    d1, h = uzuv(T, o1, p['e1'], 9.8, 10, (2.4, 1.9, 1.7), 'ten', 9, 11); T.elips(h, 2., 1.9, 'ten', 12); w = lerp(d1, h, .82); T.kapsul(lerp(d1, h, .7), lerp(d1, h, .92), 2.2, 2.2, 'saman', 12); zincir(T, kiv_cizgi(w, -90 + p['fn'], 2, 3), 'saman', 12.4, .8, 2)
    B = G(1.4, 17.8); R = yerel(B, -e * .5 - p['bas']); T.elips(R(0, 2), 5.4, 6.2, 'saman', 10, -e * .5 - p['bas'], -.12); g = T.grup - 1; T.cokgen([R(-3.6, -2.4), R(4, -2.4), R(5.4, -6), R(1, -4.8), R(-4.6, -6.4)], 'saman', 1, 9.6)   # çuval
    cizik(T, R(-1, 8), R(-.4, 2), R(-1.6, -3), d=-1, g=g); [cizik(T, R(-1.8, y), R(.4, y + .6), d=-1, g=g) for y in (5.4, 2.8, .2)]; [T.nokta(*R(x, -1.2 + (x % 2) * .8), 'gece', 0, 22) for x in (1.4, 2.6, 3.8, 5.)]
    T.kapsul(R(-4, -3), R(4.2, -3.2), 1.5, 1.5, 'ahsap', 14, kay=.1); T.elips(R(-3.4, -1), 2., 2.6, 'ahsap', 14.4)   # ilmek
    q = R(-3.4, .4); l = [q, top(q, yon(p['ipa'], 5)), top(q, yon(p['ipa'], 10))] if p['ip'] else kiv_cizgi(q, p['ipa'], 4, 3.4, -10)
    for i in range(len(l) - 1): T.kapsul(l[i], l[i + 1], 1., .9, 'ahsap', 14 if p['ip'] and i == 0 else 8, kay=.05 + .12 * (i % 2))
    c = R(3., 2.6); T.elips(c, 1.9, 1.9, 'gece', 20); q = p['sn']
    if q < 3: T.nokta(c[0] - .3, c[1], 'lila', max(0, 3 - q), 41, 2, 2)
    cizgi(T, R(-.4, 3.8), R(1.6, 1.4), m='gece', t=0, z=21); return T
Ip = lambda **q: I(**q) | dict(pt=(-14, 4), ip=0, ipa=-120) | {a: v for a, v in q.items() if a in ('pt', 'ip', 'ipa')}
b = Ip(k=(0, 18), eg=14, e1=(12, 17), e2=(-4, 14), on=(5, 0), ar=(-6, 0), bas=16, pt=(-15, 3.4)); H = {}
H['bekle'] = nefes(b, ipa=lambda d: -120 + 6 * d); H['yuru'] = yur(b, hiz=7, kal=3.4, boy=17.4, eg=6, e1=lambda t: (12 + 3 * c_(t), 18), e2=lambda t: (-3 - 4 * c_(t), 15), pt=lambda t: (-17 + 1.4 * s_(t), 3.6), ipa=lambda t: -150 + 10 * s_(t))
H |= tepki(b, .95, vyukari=dict(pt=(-12, 3.6), ipa=-60), vorta=dict(pt=(-18, 3.6), ipa=-20), vasagi=dict(pt=(-15, 3.6), ipa=160), havada=[dict(pt=(18, 8), ipa=-100), dict(pt=(24, 5), ipa=-120)], sersem=dict(pt=(-13, 3.6)), acik=dict(pt=(-18, 3.6), ipa=-90), yerde=dict(pt=(20, 3.6), ipa=176), olum=[dict(pt=(10, 6)), dict(pt=(18, 4)), {}, {}], cokus=dict(pt=(-20, 3.6), ipa=-160))
a0 = b | dict(k=(0, 17), eg=2, e1=(6, 9), e2=(-5, 9), on=(3, -1), ar=(-3, 1), ay=(-60, -70), bas=26, ip=1, ipa=92, pt=(-4, -9)); H['asili'] = [a0, a0 | dict(e1=(7, 9.6), e2=(-6, 9), pt=(-3, -9), on=(4, -.6), fn=6, bas=22)]
ge = a0 | dict(eg=-16, on=(8, 5), ar=(3, 3), e1=(10, 14), e2=(-8, 18), pt=(-1, -5), ipa=80, fn=-14, bas=10); v = a0 | dict(eg=22, on=(16, 13), ar=(4, 1), ay=(10, -40), e1=(-6, 16), e2=(-14, 20), pt=(6, -6), ipa=112, fn=24, bas=-8)
H['salla'] = [ara(a0, ge, .5) | dict(ip=1), ge, ge | dict(eg=-22, on=(10, 8)), v, v | dict(eg=16, on=(13, 8)), ara(v, a0, .6) | dict(ip=1)]
h = b | dict(k=(-3, 18), eg=-6, on=(5, 9), ar=(-6, 0), e1=(8, 24), e2=(-10, 22), ay=(-20, 0), bas=8); v = b | dict(k=(4, 18.6), eg=-22, on=(27, 20), ar=(-3, 0), ay=(56, 0), e1=(-2, 27), e2=(-13, 24), bas=20, ipa=-70)
H['tekme'] = vur(b, h, v, v | dict(on=(24, 10), eg=-8), dict(on=(3, 11)))
TUR['ipteki'] = (ipteki, H, ('havada', 'asili', 'salla'))
# ============ FIRTINA SIRTI ============
# --- Yıldırımcı: uzun ince; bakır huni şapkanın ucunda top, yakasında bobin halkaları, sırtında demir çubuk demeti, çatallı asa; göz: vizörde titreyen beyaz zikzak
def yildirimci(p):
    T = Tuval(200, 160, 88, 26); k, e = p['k'], p['eg']; G = yerel(k, -e); C = 'yildiz'
    bacaklar(T, p, 9.6, 2.5, 'siyah', None, 'deri', 2., -1, 5, 2.); o1, o2 = G(2.6, 13.4), G(-2.6, 13.8)
    for i in range(4): a = 112 - i * 9 - e; q = G(-5 + i * 1.2, 3); T.kapsul(q, top(q, yon(a, 23 + i % 2 * 3)), .9, .8, 'demir', -8 + i * .1, kay=.05 * i); T.kapsul(top(q, yon(a, 22 + i % 2 * 3)), top(q, yon(a, 26 + i % 2 * 3)), 1.3, .3, 'celik', -7.6)
    T.kapsul(G(-6, 6), G(-5, 14), 2.8, 3.2, 'deri', -6); d2, h2 = uzuv(T, o2, p['e2'], 9.8, 10.2, (2.7, 2.2, 1.9), C, -5, -2); T.elips(h2, 2.2, 2., 'deri', -1)
    kumas(T, etek(G, -.4, 13, 28, e, 5, p['fn'] * .16), [9.4, 9, 10.4, 12.4, 14, 13], C, 1, (0, 1, 2, 1, 2, 0), ((.08, 5), (.28, 2), (.46, 6), (.66, 3), (.86, 6))); g = T.grup - 1
    cizik(T, G(2.4, 12), G(3, 0), G(2.6, -10), d=-2, g=g); T.kapsul(G(-4, 2.4), G(4.6, 2), 1.3, 1.3, 'tunc', 6); [T.nokta(*G(3.6, y), 'altin', 3, 9) for y in (10, 6.6, -2, -6)]
    S = sap(p['e1'], p['sil'], p['ag']); T.kapsul(S(-18), S(18), 1.2, 1.2, 'ahsap', 12)   # çatal asa
    for y in (1, -1): T.kapsul(S(17), S(21, 4 * y), 1.1, 1., 'tunc', 13); T.kapsul(S(21, 4 * y), S(28, 4 * y), 1., .5, 'tunc', 13)
    for x in (13, 15.4): T.kapsul(S(x, -1.8), S(x, 1.8), .9, .9, 'tunc', 13.4)
    if p['sm']:
        q = [S(24, -3.6), S(25.4, -1), S(23.4, .8), S(25, 3.6)]; isik(T, *q, m='ruh', t=3, z=60); isik(T, *[top(a, (0, 1)) for a in q], m='ruh', t=2, z=59)
        if p['sm'] > 1: isik(T, S(28, 0), S(32, 2.4), S(33, -1.6), S(38, .6), m='ruh', t=3, z=60); isik(T, S(27, 3.6), S(31, 7), S(32, 5), m='ruh', t=2, z=60)
    d1, h = uzuv(T, o1, p['e1'], 9.8, 10.2, (3., 2.4, 2.1), C, 14, 16); T.kapsul(lerp(d1, h, .6), h, 2.6, 2.7, 'deri', 17); T.elips(h, 2.4, 2.2, 'deri', 18)
    R = yerel(G(1.8, 18.6), -e * .4 - p['bas'])
    for i in range(3): T.elips(R(-.4, -5.4 + i * 1.7), 6.4 - i * 1., 1.5, 'tunc', 13 + i * .4, -e * .4 - p['bas'], .06 * i)   # bobin yaka
    T.elips(R(0, 1), 4.6, 5., 'siyah', 14); T.cokgen([R(-.4, 2.6), R(5.4, 2.4), R(5., -1.4), R(0, -1.6)], 'gece', 0, 19)
    plaka(T, [R(-8.4, 3), R(9.4, 2.4), R(4.6, 6), R(1.6, 14.4), R(-.2, 14.6), R(-3.6, 6.4)], 'tunc', 20, 1.5, 2, .06); g = T.grup - 1; cizik(T, R(-3.6, 6.4), R(4.4, 6), d=-2, g=g); T.kapsul(R(.7, 14), R(.6, 18), .9, .8, 'demir', 21); T.elips(R(.6, 19.4), 2.2, 2.2, 'altin', 22)
    q = p['sn']
    if q < 3: l = [R(.4, .2), R(1.8, 1.6), R(2.8, -.4), R(4.8, 1.2)]; isik(T, *l, m='ruh', t=3 - q, z=40)
    if p['sm'] > 1: c = R(.6, 19.4); [isik(T, top(c, yon(a, 2.6)), top(c, yon(a + 14, 5.4)), m='ruh', t=3, z=60) for a in (30, 100, 170)]
    return T
Yl = lambda **q: I(**q) | dict(sm=0) | {a: v for a, v in q.items() if a in ('sm',)}
b = Yl(k=(0, 19.6), eg=6, e1=(12, 24), e2=(-6, 16), sil=78, on=(5, 0), ar=(-5, 0), bas=2); H = {}
H['bekle'] = nefes(b, sil=lambda d: 78 + 3 * d); H['bekle'][2] |= dict(sm=1); H['yuru'] = yur(b, hiz=7.4, boy=18.8, eg=5, e1=lambda t: (13 + c_(t), 24), sil=lambda t: 72 + 5 * s_(t), e2=lambda t: (-6 - 4 * c_(t), 17))
H |= tepki(b, 1.03, vyukari=dict(sil=112), vorta=dict(sil=96), vasagi=dict(sil=8), havada=[dict(sil=130), dict(sil=150)], sersem=dict(sil=-14), acik=[dict(sil=126), dict(sil=160)], yerde=dict(sil=177), cokus=[{}, dict(sil=-6), dict(sil=0), dict(sil=0)])
h = b | dict(k=(-2, 19), eg=-12, e1=(9, 21), sil=100, e2=(-12, 36), on=(6, 0), ar=(-7, 0), bas=4); v = b | dict(k=(5, 16.4), eg=26, e1=(10, 18), sil=112, e2=(27, 23), on=(13, 0), ar=(-8, 0), bas=-10)
H['dik'] = vur(b, h, v, v | dict(e2=(24, 14)), dict(e2=(-14, 35), k=(-3, 18.4)))
h = b | dict(k=(0, 21), eg=-8, e1=(8, 40), sil=92, e2=(-13, 33), on=(6, 0), ar=(-7, 0), bas=-16, sm=1); v = b | dict(k=(3, 15.4), eg=18, e1=(17, 22), sil=74, e2=(13, 14), on=(10, 0), ar=(-9, 0), sm=2, bas=4)
H['simsek'] = vur(b, h, v, v | dict(sm=1), dict(sm=2, e1=(8, 42)))
h = b | dict(k=(-4, 18), eg=-8, e1=(-7, 27), sil=150, e2=(9, 24), on=(6, 0), ar=(-9, 0)); v = b | dict(k=(9, 15), eg=30, e1=(24, 22), sil=2, e2=(-4, 16), on=(17, 0), ar=(-9, 0), ay=(0, -24), bas=-14, sm=1)
H['asa'] = vur(b, h, v, v | dict(e1=(22, 15), sil=-24), dict(e1=(-9, 27), sil=160))
TUR['yildirimci'] = (yildirimci, H, ('havada',))
# ============ SARAY KAPISI ============
# --- Sancaktar: kapalı miğferli piyade; boyunun iki katı sancak direği, uçuşan kızıl sancak (üstünde altın göz), göğsünde eğik kuşak, belinde kısa kılıç
def sancaktar(p):
    T = Tuval(260, 190, 100, 26); k, e = p['k'], p['eg']; G = yerel(k, -e); C = 'demir'
    kn = bacaklar(T, p, 10, 3.2, 'kadife', None, C, 2.5, -1, 5, 2.4); [T.kapsul(lerp(d, bi, .1), lerp(d, bi, .85), 3.1, 2.7, C, z) for (ka, d, bi), z in zip(kn, (5, -3))]
    o1, o2 = G(4, 14.6), G(-3.6, 15); S = sap(p['e1'], p['sil'], p['ag']); h2 = S(p['iki']) if p['iki'] else p['e2']; d2, h2 = uzuv(T, o2, h2, 10, 10.4, (3.2, 2.7, 2.5), 'kadife', -5, 11 if p['iki'] else -3); T.elips(h2, 2.6, 2.4, C, 17 if p['iki'] else -2)
    if p['dr']:   # direk ve sancak
        T.kapsul(S(-24), S(44), 1.3, 1.2, 'ahsap', 12); T.cokgen([S(44, -2.4), S(52, 0), S(44, 2.4)], 'altin', 2, 14); T.kapsul(S(43, -3), S(43, 3), 1.2, 1.2, 'altin', 14)
        a = p['bk']; l = kiv_cizgi(S(33), a, 6, 4.6, 0, 16, p['fn'] * .12 + p['dl'], 1.); uc = T.serit(l, [19, 18.6, 18, 17.6, 17, 16.4, 16], 'kadife', 8, (2, 1, 2, 1, 2), .02)
        d = yon(aci(l[-2], l[-1]), 1); [T.cokgen([uc(u - .17), uc(u + .17), top(uc(u), (d[0] * L, d[1] * L))], 'kadife', 1, 7.8, False) for u, L in ((.17, 8), (.5, 2.4), (.83, 9))]; T.grup += 1
        c = lerp(l[2], l[3], .6); halka(T, c, 4.6, 3.4, 1.2, 'altin', 12, a % 180, kay=.1); T.elips(c, 1.4, 1.4, 'altin', 12.4)
    plaka(T, [G(-4.4, -1), G(5, -1), G(6, 7), G(7.4, 14.8), G(-7, 15.4), G(-5.6, 7)], C, 1, 2., 1, .05); g = T.grup - 1; cizik(T, G(1.4, 14), G(1.6, 0), d=-1, g=g); T.kapsul(G(-6, 14.6), G(5.4, 2), 1.7, 1.7, 'altin', 7); T.kapsul(G(-4.8, .8), G(5.4, .4), 1.4, 1.4, 'deri', 7)
    kumas(T, etek(G, .8, -.4, 11, e, 3, p['fn'] * .08), [9.4, 11, 11.6, 11], 'kadife', 5, (1, 2, 1, 2, 0), ((.12, 2), (.5, 3), (.88, 2)))
    q = G(-3, 1); T.kapsul(q, top(q, yon(-128 - e * .5, 15)), 1.2, .8, 'siyah', 8); T.kapsul(q, top(q, yon(52 - e * .5, 4)), 1., 1., 'altin', 8.4)
    d1, h = uzuv(T, o1, p['e1'], 10, 10.4, (3.5, 2.9, 2.7), 'kadife', 15, 17); T.kapsul(lerp(d1, h, .5), h, 3.1, 3., C, 17.4); T.elips(h, 2.8, 2.6, C, 18)
    for o, z in ((o2, -1), (o1, 20)): T.elips(top(o, (-.4, 1.4)), 5., 3.8, C, z, -e - 10, .05); T.kapsul(top(o, (-4, -1)), top(o, (3.6, -2)), .9, .9, 'altin', z + 3)
    R = yerel(G(1.6, 20.4), -e * .4 - p['bas']); T.elips(R(0, .6), 5.4, 6.2, C, 12); g = T.grup - 1; T.cokgen([R(.6, 3.4), R(6.8, 1.6), R(5.4, -5), R(.8, -5.4)], C, 2, 20); g = T.grup - 1; [cizik(T, R(x, -1.6), R(x - .2, -4), d=-2, g=g) for x in (2.2, 3.8, 5.2)]
    T.kapsul(R(-4.6, 4), R(5, 3.6), 1., 1., 'altin', 20.6); T.kapsul(R(-1, 6.4), R(1, 9.4), 1.6, .8, 'altin', 16); q = p['sn']; isik(T, R(1.6, 1.4), R(6., .6), m='gece', t=0, z=24); isik(T, R(1.6, .4), R(6., -.4), m='gece', t=0, z=24)
    if q < 3: isik(T, R(3., .8), R(5.4, .2), m='altin', t=3 - q, z=30)
    return T
Sn = lambda **q: I(**q) | dict(dr=1, bk=170, dl=0) | {a: v for a, v in q.items() if a in ('dr', 'bk', 'dl')}
b = Sn(k=(0, 19.6), eg=4, e1=(11, 25), e2=(-6, 16), sil=88, on=(6, 0), ar=(-6, 0)); H = {}
H['bekle'] = [q | dict(dl=i * 1.57, bk=172 + (0, 4, 0, -4)[i]) for i, q in enumerate(nefes(b, sil=lambda d: 88 + d))]; H['yuru'] = [q | dict(dl=i * 1.05) for i, q in enumerate(yur(b, hiz=8, boy=18.6, eg=6, e1=lambda t: (12 + c_(t), 25), sil=lambda t: 82 + 2 * s_(t), bk=lambda t: 176 + 5 * s_(t), e2=lambda t: (-6 - 5 * c_(t), 17)))]
H |= tepki(b, 1.03, vyukari=dict(sil=112, bk=120), vorta=dict(sil=104, bk=150), vasagi=dict(sil=24, bk=140), havada=[dict(sil=128, bk=60), dict(sil=150, bk=60)], sersem=dict(sil=20, bk=-100), acik=[dict(sil=124, bk=-60), dict(sil=152, bk=-80)], yerde=dict(sil=176, bk=-6), cokus=[{}, dict(sil=6, bk=-150), dict(sil=2, bk=178), dict(sil=1, bk=178)])
h = b | dict(k=(-6, 17.4), eg=-2, e1=(-7, 23), sil=4, iki=14, on=(5, 0), ar=(-12, 0), bk=196); v = b | dict(k=(11, 14.8), eg=28, e1=(27, 24), sil=0, iki=-13, on=(19, 0), ar=(-10, 0), ay=(0, -26), bas=-20, bk=182)
H['durt'] = vur(b, h, v, v | dict(e1=(20, 24), bk=200), dict(k=(-7, 17), e1=(-10, 23)))
h = b | dict(k=(0, 21), eg=-12, e1=(8, 41), sil=90, iki=-10, on=(6, 0), ar=(-7, 0), bas=-14, bk=150); v = b | dict(k=(4, 13.6), eg=24, e1=(17, 19), sil=90, iki=8, on=(11, 0), ar=(-9, 0), bk=186, dl=2)
H['dik'] = vur(b, h, v, v | dict(dr=0, k=(3, 15), eg=12, iki=0, e2=(-8, 18)), dict(e1=(8, 44)), son=b | dict(dr=0, e1=(12, 20)))
TUR['sancaktar'] = (sancaktar, H, ('havada',))
# ============ ÖLÜMSÜZ TAHT ============
# --- Soytarı: üç uçlu çıngıraklı külah, yarısı kızıl yarısı kara giysi, kıvrık burunlu pabuç, porselen gülen maske; ağzı yukarı, tek gözü aşağı yay
def soytari(p):
    T = Tuval(180, 140, 84, 26); k, e = p['k'], p['eg']; G = yerel(k, -e); A_, B_ = 'kadife', 'siyah'
    kn = bacaklar(T, p, 9.6, 2.5, A_, B_, 'altin', 1.8, -1, 5, 1.8)
    for (ka, d, bi), z, a in zip(kn, (6, -2), p['ay']): q = top(bi, yon(a, 5)); T.kapsul(q, top(q, yon(a + 60, 3.4)), 1.1, .5, 'altin', z); T.nokta(*top(q, yon(a + 60, 4.4)), 'altin', 3, 20)
    o1, o2 = G(2.6, 12.6), G(-2.6, 13); d2, h2 = uzuv(T, o2, p['e2'], 9.8, 10, (2.6, 2., 1.7), A_, -5, 4); T.kapsul(lerp(d2, h2, .8), h2, 2.2, 2.6, 'altin', 4.6); T.elips(h2, 1.9, 1.8, 'kemik', 6)
    T.kapsul(G(0, 0), G(0, 11.6), 3.4, 5., B_, 0); g = T.grup - 1; T.cokgen([G(1, 16), G(7, 15), G(5, -2), G(.6, -2)], A_, 2, 5.2); [T.cokgen([G(x, y + 2.4), G(x + 1.6, y), G(x, y - 2.4), G(x - 1.6, y)], 'altin', 2, 6) for x, y in ((-1.6, 8.6), (3.2, 5.4), (-1.4, 2.6))]
    for i in range(5): a = -150 + i * 30 - e; T.cokgen([G(-3.6 + i * 1.7, .4), G(-1.4 + i * 1.7, .4), top(G(-2.4 + i * 1.7, 0), yon(a, 7.4))], (A_, B_)[i % 2], 2, 6.4)   # sivri etek
    d1, h = uzuv(T, o1, p['e1'], 9.8, 10, (2.8, 2.2, 1.9), B_, 12, 15); T.kapsul(lerp(d1, h, .8), h, 2.3, 2.7, 'altin', 16); T.elips(h, 2., 1.9, 'kemik', 17)
    if p['bc']: S = sap(h, p['sil']); T.kapsul(S(-1), S(4), 1., 1., 'altin', 18); T.cokgen([S(3.6, -1.8), S(12, 0), S(3.6, 1.8)], 'celik', 3, 18.4)
    N = G(1, 15.4)   # fırfır yaka
    for i in range(9): a = 200 + i * 20 - e; T.cokgen([top(N, yon(a - 9, 3)), top(N, yon(a + 9, 3)), top(N, yon(a, 7.6 + i % 2))], ('altin', 'kemik')[i % 2], 2, 13)
    R = yerel(G(1.8, 19.6), -e * .4 - p['bas']); f = p['fn'] * .8
    for a, L, m_, z in ((150 + f, 14, B_, 9), (102 + f * .5, 14, A_, 9.4), (38 - f, 13, B_, 15)):   # külahın üç ucu
        l = kiv_cizgi(R(0, 3.6), a - e * .4 - p['bas'], 5, L / 5, (14 if a > 90 else -16) * (1 if a > 104 or a < 90 else .4)); T.serit(l, [6.4, 5.6, 4.4, 3.2, 2., .8], m_, z, (1, 2, 1), .01); T.elips(top(l[-1], (0, -.6)), 1.6, 1.6, 'altin', z + 1)
    T.elips(R(0, 1), 5., 5.6, B_, 12); plaka(T, [R(-.6, 5.6), R(3.6, 5.4), R(5.8, 2), R(6.2, -1.6), R(4., -5.6), R(.6, -4.8), R(-1.4, 0)], 'kemik', 20, 1.6, 3, .05); g = T.grup - 1
    T.kapsul(R(5.6, .4), R(8, -.6), 1.1, .7, 'kemik', 21); isik(T, R(1.6, -1.8), R(2.8, -3.4), R(5, -3), m='kadife', t=1, z=30); T.nokta(*R(1.2, -.6), 'kadife', 2, 30); q = p['sn']
    isik(T, R(1.4, 1.2), R(2.6, 2.8), R(4.4, 1.6), m='gece', t=0, z=30); (isik(T, R(1.8, 1.), R(2.8, 1.8), R(4., 1.2), m='altin', t=3 - q, z=31) if q < 3 else None); return T
Sy = lambda **q: I(**q) | dict(bc=0) | {a: v for a, v in q.items() if a in ('bc',)}
b = Sy(k=(0, 18), eg=2, e1=(11, 27), e2=(-9, 27), sil=70, on=(5, 0), ar=(-6, 0), bas=-6); H = {}
H['bekle'] = [q | dict(e1=(11, 27 + (0, 3, 0, -2)[i]), e2=(-9, 27 + (-2, 0, 3, 0)[i]), bas=(-6, 8, -4, -14)[i]) for i, q in enumerate(nefes(b))]; H['yuru'] = yur(b, hiz=8.4, kal=7, boy=18, sek=2.6, eg=4, e1=lambda t: (11 + 2 * c_(t), 25 + 3 * s_(t)), e2=lambda t: (-9, 25 - 3 * s_(t)), bas=lambda t: 8 * s_(t))
H |= tepki(b, .96, yerde={}, cokus={})
h = b | dict(k=(-3, 18), eg=-14, e1=(-10, 33), sil=130, bc=1, e2=(12, 25), on=(8, 5), ar=(-6, 0), ay=(20, 0), bas=6); v = b | dict(k=(5, 16), eg=26, e1=(25, 23), sil=0, e2=(-11, 21), on=(13, 0), ar=(-9, 0), ay=(0, -20), bas=-12)
H['at'] = vur(b, h, v, v | dict(e1=(20, 14)), dict(e1=(-12, 34), sil=140))
h = b | dict(k=(0, 13), eg=20, e1=(9, 12), sil=-60, bc=1, e2=(-4, 11), on=(6, 0), ar=(-7, 0), bas=20); v = b | dict(k=(0, 24), eg=-8, e1=(20, 34), sil=20, e2=(-18, 34), on=(7, 8), ar=(-7, 9), ay=(-40, -50), bas=-10)
H['yaylim'] = vur(b, h, v, v | dict(e1=(-16, 36), e2=(17, 32), k=(0, 25)), dict(k=(0, 12)))
h = b | dict(k=(-3, 18), eg=-6, on=(5, 10), ar=(-5, 0), ay=(-20, 0), e1=(8, 29), e2=(-13, 29)); v = b | dict(k=(5, 18.4), eg=-26, on=(27, 21), ar=(-1, 0), ay=(60, 0), e1=(0, 30), e2=(-15, 27), bas=22)
H['tekme'] = vur(b, h, v, v | dict(on=(24, 9), eg=-8), dict(on=(3, 12)))
TUR['soytari'] = (soytari, H, ('havada', 'yaylim'))
def gorsel(t, a, i):
    f, h, u = TUR[t]; T = f(h[a][i]); return T.bitir(taban=-99 if a in u else -4), T.kx, T.h - T.ky
def atlas(t): return {f'{t}_{a}_{i}': gorsel(t, a, i) for a, ps in TUR[t][1].items() for i in range(len(ps))}
ATLAS = {t: (lambda t=t: atlas(t)) for t in TUR}
