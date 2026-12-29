# Son mührün bekçisi: Taçsız. Ölümsüz Kral'ın pozları ve iskeleti, ama taçları yok; başındaki oyuktan ruh alevi yükselir, pelerini gece mavisi, altını soluk buz. Pozlar bosslar.py'de.
import numpy as np
import bosslar as B
from bosslar import yerel, yon, top, alev, kure, ruhlar_
from efekt import renk
GECE = ((0x12, 0x0f, 0x2c), (0x24, 0x22, 0x58), (0x3f, 0x43, 0x90), (0x7f, 0x90, 0xd8))
def tacsiz(p):
    t, B.TACLAR = B.TACLAR, ()      # taçlar çizilmez: tek göz, kısa boyun
    try: T = B.kral(p | dict(tac=((-999, 0, 0),) * 3))
    finally: B.TACLAR = t
    if p['bos']: return T
    k, e = p['k'], p['eg']; G = yerel(k, -e); R = yerel(G(3.4, 31), -e * .4 - p['bas']); F = p['faz']; g = {0: 1, 1: .8, 2: .5}.get(p['sn'], 0)
    if g: ruhlar_(T, R(-.4, 6), 96 - e * .3, 3, 15 * g, F * 1.4, 41, 24); kure(T, R(-.2, 6.5), 3.2 * g, 'ruh', 42)
    return T
def gorsel(a, i):
    h = B.TUR['kral'][1]; u = B.TUR['kral'][2]; T = tacsiz(h[a][i]); g = T.bitir(taban=-99 if a in u or (a, i) in u else -4); g = g.copy(); s = g[..., :3].copy()
    for m, y in (('kan', GECE), ('altin', [renk('buz', n)[:3] for n in range(4)])):
        for n in range(4): g[(s == np.array(renk(m, n)[:3])).all(-1), :3] = y[n]
    return g, T.kx, T.h - T.ky
ATLAS = {'tacsiz': lambda: {f'tacsiz_{a}_{i}': gorsel(a, i) for a, ps in B.TUR['kral'][1].items() for i in range(len(ps))}}
