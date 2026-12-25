#!/bin/bash
# Yolculuk botunun oynadığı bölümden kareler: arac/film.sh <çıktı.png> <tohum> <doğru %> <bölüm> <adım> [boss|arena|gez]   (SUTUN, KAT, BAS=ilk kare, SAY=kaç kare, SEC=kare numaraları, GENIS=542 KENAR=32: uzun telefon) · bölüm yerine kuyuN: Dipsiz Kuyu'ya N. derinlikten iner, son seçenek gelişim (0,1,2)
set -e; cd "$(git rev-parse --show-toplevel)"; mkdir -p yapi/ham
if [ ! -x yapi/film ] || [ -n "$(find Cekirdek arac/kare test -newer yapi/film -name '*.swift' | head -1)" ]; then arac/derle.sh film arac/kare/ressam.swift arac/kare/film.swift test/botlar.swift test/gezgin.swift test/savasci.swift test/sefer.swift test/kuyubak.swift test/bossbak.swift; fi
[ yapi/ham/gorsel.txt -nt Kaynak/gorsel.txt ] || { echo "önce arac/kare.sh ile görselleri aç"; exit 1; }
T=$(mktemp -p yapi f.XXXX); chroot /opt/sw "$PWD/yapi/film" "$PWD/yapi/ham" "$PWD/$T" "$PWD" "$2" "$3" "$4" "$5" $6
python3 - "$T" "$1" <<'P'
import sys,os; from PIL import Image
d=open(sys.argv[1],'rb').read(); e=os.environ; G=int(e.get('GENIS',445)); n=G*250*3; kat=int(e.get('KAT',1)); s=int(e.get('SUTUN',4)); b=int(e.get('BAS',0)); say=int(e.get('SAY',9999))
K=[Image.frombuffer('RGB',(G,250),d[i:i+n]) for i in range(0,len(d),n)]; t=len(K); K=K[b:b+say]
if 'SEC' in e: K=[K[int(i)] for i in e['SEC'].split(',') if int(i)<len(K)]
im=Image.new('RGB',(s*(G+2),((len(K)+s-1)//s)*252),(90,90,90))
for i,k in enumerate(K): im.paste(k,(i%s*(G+2),i//s*252))
im.resize((im.width*kat,im.height*kat),0).save(sys.argv[2]); print(sys.argv[2],len(K),'/',t,'kare')
P
cp "$T.txt" yapi/film.txt; rm -f "$T" "$T.txt"
