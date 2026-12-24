# Oyunun istediği ama henüz çizilmemiş görseller. Kullanım: python3 arac/eksik.py [önek]   (liste: yapi/gerekli.txt ← test/calistir.sh gerekli)
import os, sys
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); on = sys.argv[1] if len(sys.argv) > 1 else ''
var = {s.split(' ')[0] for s in open(K + '/Kaynak/gorsel.txt')}; l = [s.rstrip() for s in open(K + '/yapi/gerekli.txt')]
e = [s for s in l if s.split(' ')[0] not in var and s.startswith((on, 'iz_' + on))]; print('\n'.join(e)); print(len(e), 'eksik /', len(l))
