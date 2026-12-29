# Harita taslağına kuşbakışı bakış: python3 arac/plan.py <no|dosya> <çıktı.png> [kat=6]   (nesneler, düşmanlar, arenalar yazılı; her 10 karoda çizgi)
import os, re, sys
from PIL import Image, ImageDraw
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
def metinler(): return re.findall(r'"""\n(.*?)\n\s*"""', open(K + '/Cekirdek/Veri/Haritalar.swift').read(), re.S)
if __name__ == '__main__':
    a = sys.argv[1]; m = metinler()[int(a)] if a.isdigit() else open(a).read(); k = int(sys.argv[3]) if len(sys.argv) > 3 else 6; g = h = 0; im = d = None
    R = dict(o=(92, 98, 130), b=(24, 20, 36), p=(214, 170, 90), d=(255, 90, 60), z=(150, 220, 250), k=(150, 90, 160)); ust = []
    kut = lambda x, y, w, y2, c: d.rectangle((x * k, (h - y - y2) * k, (x + w) * k - 1, (h - y) * k - 1), fill=c)
    for s in m.splitlines():
        q = s.split(); 
        if not q or q[0][0] == '#': continue
        n = [int(v) if re.fullmatch(r'-?\d+', v) else 0 for v in q[1:]]; t = q[0]
        if t == 'boyut': g, h = n[:2]; im = Image.new('RGB', (g * k, h * k), R['b']); d = ImageDraw.Draw(im)
        elif t in 'ob' or t == 'k': kut(*n[:4], R[t])
        elif t in 'pdz': kut(*n[:3], 1, R[t]) if t != 'p' else d.rectangle((n[0] * k, (h - n[1] - 1) * k, (n[0] + n[2]) * k - 1, (h - n[1] - 1) * k + 1), fill=R['p'])
        elif t in ('kapi', 'sunak', 'sandik'): ust.append((n[1], n[2], t[:3].upper() + q[1] + (' ' + q[5] if t == 'kapi' else ' ' + ' '.join(q[4:]) if t == 'sandik' else ''), dict(kapi=(120, 220, 255), sunak=(90, 255, 230), sandik=(255, 220, 90))[t]))
        elif t == 'kisayol': kut(n[1], n[2], 1, 4, (90, 230, 120)); ust.append((n[1], n[2] + 4, 'GEÇ' + q[1], (90, 230, 120)))
        elif t == 'engel': kut(*n[1:5], (255, 90, 200)); ust.append((n[1], n[2] + 4, 'E:' + q[6], (255, 150, 230)))
        elif t in ('halka', 'yuva'): ust.append((n[0], n[1], t, (150, 255, 160)))
        elif t == 'dusman': ust.append((n[1], n[2], q[1], (240, 150, 150)))
        elif t == 'seckin': ust.append((n[2], n[3], q[1] + ' *', (255, 220, 90)))
        elif t in ('arena', 'boss'):
            x0, x1, y0, y1 = n[1:5]; d.rectangle((x0 * k, (h - y1) * k, x1 * k, (h - y0) * k), outline=(255, 120, 200) if t == 'arena' else (255, 60, 60)); ust.append((x0, y1, t + q[1], (255, 120, 200)))
            for a_, x, y in re.findall(r'(\w+)@(\d+),(\d+)', s): ust.append((int(x), int(y), a_, (255, 170, 210)))
        elif t in ('fener', 'hac', 'mesale', 'alev', 'balta', 'sarkit', 'yazi'): d.point([(n[0] * k + i, (h - n[1]) * k - 2 - j) for i in range(4) for j in range(4)], fill=(255, 200, 120)); 
        elif t == 'ruzgar': d.rectangle((n[0] * k, (h - n[3]) * k, n[1] * k, (h - n[2]) * k), outline=(120, 120, 220))
    for x in range(0, g, 10): d.line((x * k, 0, x * k, 5), fill=(255, 255, 255)); d.text((x * k + 2, 0), str(x), fill=(255, 255, 255))
    for y in range(0, h, 10): d.line((0, (h - y) * k, 5, (h - y) * k), fill=(255, 255, 255)); d.text((2, (h - y) * k - 11), str(y), fill=(255, 255, 255))
    for x, y, a_, c in ust: d.ellipse((x * k + 1, (h - y) * k - 5, x * k + 5, (h - y) * k - 1), fill=c); d.text((x * k - 4, (h - y) * k - 17), a_, fill=c)
    im.save(sys.argv[2]); print(sys.argv[2], im.size)
