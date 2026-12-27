#!/bin/bash
# Dövüşü burada görür. Kullanım: arac/kare.sh <çıktı> <sahne> <ilk> <son> <seçenek|-> "<senaryo>"
#   seçenek: kutu,ruh,sakin,baslik,ekran=sunak/agac,kol,zengin,d=tazi@260/muhafiz@300,s=tokmak/yay · bölümde (sahne 100+no) kapi=n,sunak=n,x=karo,y=karo,usta · senaryo: "20 A:1 40 T:1" (S vur, A ağır, K kaç, C karşıla, Z zıpla, R ruh, X iksir, D değiştir, Y/T yetenek, r l u d yön)
#   çıktı .gif → 1/4 hız (YAVAS=1 gerçek hız) · .png → her kare yan yana (ADIM=n, SUTUN=n, KIRP=x,y,g,h, KAT=n) · GENIS=542 KENAR=32: çentikli uzun telefon · TABLET=1: tablet düğmeleri
set -e; cd "$(git rev-parse --show-toplevel)"; mkdir -p yapi/ham
if [ ! -x yapi/kare ] || [ -n "$(find Cekirdek arac/kare -newer yapi/kare -name '*.swift' | head -1)" ]; then arac/derle.sh kare arac/kare/ressam.swift arac/kare/kare.swift; fi
[ -f yapi/ham/gorsel.txt ] && [ -z "$(find Kaynak -newer yapi/ham/gorsel.txt \( -name '*.png' -o -name gorsel.txt \) | head -1)" ] || python3 - <<'P'
import glob,os,struct; from PIL import Image
for f in glob.glob('Kaynak/*.png'): i=Image.open(f).convert('RGBA'); open('yapi/ham/'+os.path.basename(f)[:-4]+'.ham','wb').write(struct.pack('<HH',*i.size)+i.tobytes())
open('yapi/ham/gorsel.txt','w').write(open('Kaynak/gorsel.txt').read())
P
T=$(mktemp -p yapi k.XXXX); chroot /opt/sw "$PWD/yapi/kare" "$PWD/yapi/ham" "$PWD/$T" "$2" "$3" "$4" "$5" "$6"
python3 - "$T" "$1" <<'P'
import sys,os; from PIL import Image
G=int(os.environ.get('GENIS',445)); d=open(sys.argv[1],'rb').read(); n=G*250*3; K=[Image.frombuffer('RGB',(G,250),d[i:i+n]) for i in range(0,len(d),n)]; e=os.environ; kat=int(e.get('KAT',2)); o=sys.argv[2]
if 'KIRP' in e: x,y,g,h=map(int,e['KIRP'].split(',')); K=[k.crop((x,y,x+g,y+h)) for k in K]
K=K[::int(e.get('ADIM',1))]; w,h=K[0].size
if o.endswith('.gif'): K=[k.resize((w*kat,h*kat),0).quantize(128,dither=0) for k in K]; K[0].save(o,save_all=True,append_images=K[1:],duration=int(16.7*float(e.get('YAVAS',4))),loop=0)
else:
    s=int(e.get('SUTUN',6)); im=Image.new('RGB',(s*(w+2),((len(K)+s-1)//s)*(h+2)),(90,90,90))
    for i,k in enumerate(K): im.paste(k,(i%s*(w+2),i//s*(h+2)))
    im.resize((im.width*kat,im.height*kat),0).save(o)
print(o,len(K),'kare')
P
cp "$T.txt" yapi/son.txt; rm -f "$T" "$T.txt"
