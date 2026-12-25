# Telefon kodu burada derlenemez (iOS SDK yok): App ile Cekirdek arasında aynı adlı üst düzey tür, işlev ya da değişken var mı bakar. test/calistir.sh her seferinde çalıştırır.
import glob, re, sys
ad = {}
for f in sorted(glob.glob('App/*.swift') + glob.glob('Cekirdek/**/*.swift', recursive=True)):
    for i, s in enumerate(open(f, encoding='utf-8'), 1):
        m = re.match(r'(?:@\w+(?:\([^)]*\))? )*(?:(?:final|public|nonisolated\(unsafe\)|indirect) )*(class|struct|enum|protocol|typealias|func|let|var|actor) (\w+)', s)
        if m: ad.setdefault((m[2], m[1] == 'func'), []).append(f'{f}:{i}')
cift = {k[0]: v for k, v in ad.items() if len(v) > 1 and not (k[1] and len({y.split(':')[0] for y in v}) == 1)}
for k, v in cift.items(): print('ÇİFT AD', k, *v)
sys.exit(bool(cift))
