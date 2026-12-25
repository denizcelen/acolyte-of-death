# Basılmış görsellere toplu bakış. Kullanım: python3 arac/bak.py <önek[,önek…]> <çıktı.png> [kat=2] [sütun=8]
# Her karede yer çizgisi; TEMAS karesinde vuruş kutusu (sarı) ve izin ilk karesi üst üste. Eksik kare kırmızı çarpıdır.
import os, re, sys
from PIL import Image, ImageDraw
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); on = sys.argv[1].split(','); kat = int(sys.argv[3]) if len(sys.argv) > 3 else 2; sut = int(sys.argv[4]) if len(sys.argv) > 4 else 8
G = {}; A = {}
for s in open(K + '/Kaynak/gorsel.txt'): q = s.split(' '); G[q[0]] = (q[1], *map(int, q[2:8]))
def al(ad):
    a, x, y, w, h, px, py = G[ad]
    if a not in A: A[a] = Image.open(f'{K}/Kaynak/{a}.png').convert('RGBA')
    return A[a].crop((x, y, x + w, y + h)), px, py
L = [s.rstrip().split('  # ') for s in open(K + '/yapi/gerekli.txt')] if os.path.exists(K + '/yapi/gerekli.txt') else []; not_ = {s[0]: s[1] for s in L if len(s) > 1}
ad = [s[0] for s in L if s[0].startswith(tuple(on))] or sorted((k for k in G if k.startswith(tuple(on))), key=lambda k: (re.sub(r'_?\d+$', '', k), int((re.findall(r'\d+$', k) or ['0'])[0])))
ad = list(dict.fromkeys(ad)); var = [al(a) for a in ad if a in G]
sol = max([v[1] for v in var] + [30]) + 4; sag = max([v[0].width - v[1] for v in var] + [30]) + 4; ust = max([v[2] for v in var] + [30]) + 4; alt = max([v[0].height - v[2] for v in var] + [6]) + 12
for a in ad:
    m = re.search(r'kutu (-?\d+),(-?\d+),(-?\d+),(-?\d+)', not_.get(a, ''))
    if m: sol = max(sol, 4 - int(m[1])); sag = max(sag, int(m[3]) + 4); ust = max(ust, int(m[4]) + 4)
w, h = sol + sag, ust + alt; im = Image.new('RGB', (sut * (w + 1), -(-len(ad) // sut) * (h + 1)), (90, 90, 90))
for i, a in enumerate(ad):
    k = Image.new('RGB', (w, h), (0x3b, 0x34, 0x68)); d = ImageDraw.Draw(k); d.line((0, ust, w, ust), fill=(0x23, 0x1c, 0x46)); m = re.search(r'kutu (-?\d+),(-?\d+),(-?\d+),(-?\d+)', not_.get(a, ''))
    if a in G:
        g, px, py = al(a); k.paste(g, (sol - px, ust - py), g)
        o, r = a.split('_')[0], '_'.join(a.split('_')[1:-1]); iz = f'iz_{r}_0' if o == 'oyuncu' else f'iz_{o}_{r}_0'
        if m and 'TEMAS' in not_[a] and iz in G: g, px, py = al(iz); g = g.copy(); g.putalpha(g.getchannel('A').point(lambda v: v * 5 // 8)); k.paste(g, (sol - px, ust - py), g)
    else: d.line((0, 0, w, h), fill=(200, 40, 40)); d.line((0, h, w, 0), fill=(200, 40, 40))
    if m and int(m[3]) > int(m[1]): d.rectangle((sol + int(m[1]), ust - int(m[4]), sol + int(m[3]) - 1, ust - int(m[2]) - 1), outline=(0xff, 0xc8, 0x50))
    im.paste(k, (i % sut * (w + 1), i // sut * (h + 1)))
im = im.resize((im.width * kat, im.height * kat), 0); d = ImageDraw.Draw(im)
for i, a in enumerate(ad): d.text((i % sut * (w + 1) * kat + 3, ((i // sut) * (h + 1) + h - 11) * kat + 6), a.split('_', 1)[1], fill=(235, 235, 235))
im.save(sys.argv[2]); print(sys.argv[2], im.size, len(ad), 'kare,', sum(a not in G for a in ad), 'eksik')
