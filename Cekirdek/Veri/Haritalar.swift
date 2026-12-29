// Bölüm haritaları (dil: BolumVeri.swift). Sıra = bölüm numarası. Bakmak için: python3 arac/plan.py <no> plan.png · basmak için: python3 arac/bolum.py <no>
// 12…21 Dipsiz Kuyu: beş kat, her birinin altında boss çukuru; kapısız, tek arenalı, düşmanlarını Dovus/Kuyu.swift seçer
// 0 sığınak → 1 mezarlık → 2 mahzen → 3 ocak → 4 kor kuyusu → sığınak → 5 avlu → 6 manastır  ·  7 uçurum → 8 sırt  → 3 mühürle 9 saray → 10 aynalı salon → 11 taht
// İsteğe bağlı: 22 Kemiklik (Sığınak'ın altı) · 23 Sessiz Kule (Donuk Avlu'nun sonu) · 24 Son Mühür (tahtın ardı, 4 mühür: gerçek son)
enum Haritalar {
    static let metin: [String] = [
        """
        boyut 100 44
        ad SIĞINAK
        tema mezarlik
        o 3 12 94 32
        b 3 12 7 9
        b 3 21 7 1
        kapi 1 14 12 -1 1.1
        yazi 18 12 AÇIK MEZARLIK
        b 40 12 21 1
        b 43 13 15 1
        sunak 0 28 12
        yazi 32 12 DİNLENDİĞİN YERDE GÜÇLENİRSİN
        kapi 7 50 14 0 9.1 muhur=3
        yazi 46 14 SARAY KAPISI ÜÇ MÜHÜR İSTER
        p 11 15 4
        p 16 18 4
        kapi 4 5 22 -1 7.1
        yazi 8 22 DARAĞACI UÇURUMU
        b 76 12 21 5
        b 88 17 9 5
        p 72 14 4
        kapi 2 81 17 0 4.2 boss=4
        yazi 84 17 KOR KUYUSU
        kapi 3 94 22 1 5.1
        yazi 90 22 DONUK AVLU
        dusman kukla 36 12 -1
        dusman kukla 63 12 -1
        kapi 5 68 12 0 12.1
        yazi 65 12 DİPSİZ KUYU: HER DALGADA DAHA DERİN
        s agac 22 12
        s agac2 64 12
        s cit 24 12
        s cit 32 12
        s mezar1 34 12
        s mezar2 38 12
        s heykel 42 13
        s heykel 59 13 -1
        s turbe 50 14
        s ot 20 12
        s ot 30 12
        s ot 62 12
        s mezar1 78 17
        s ot 86 17
        s agac 92 22
        s direk 8 22
        s kemik 26 12
        s tabut 39 12
        fener 21 12
        fener 44 14
        fener 57 14
        fener 77 17
        fener 88 22
        isik 28 14 7
        o 30 5 9 6
        i 30 5 9 6 2
        engel 1 33 11 3 1 tokmak
        p 31 6 2
        p 33 8 3
        kapi 8 37 5 0 22.1
        yazi 32 5 BURAYA İNEN GERİ ÇIKMADI
        s kemik 34 5
        mesale 34 8
        isik 34 6 4
        """,
        """
        boyut 268 52
        ad AÇIK MEZARLIK
        tema mezarlik
        carpan 100 100 100
        o 3 20 63 32
        kapi 1 5 20 -1 0.1
        hac 11 20
        yazi 13 20 {vur}: ÜST ÜSTE BAS, ZİNCİR OLUR
        hac 15 20
        yazi 18 20 {zipla}: BASILI TUT, DAHA YÜKSEK SIÇRA
        b 20 20 12 1
        b 22 21 8 1
        sunak 0 26 22
        hac 53 20
        dusman ayaklanan 56 20
        o 66 16 22 36
        d 71 16 12
        p 66 17 3
        p 71 19 3
        p 76 21 3
        p 81 19 3
        p 85 17 3
        yazi 64 20 {kac}: HAVADA DA ATILIRSIN
        o 88 20 32 32
        yazi 89 20 {i_karsila} GÖRÜNCE {karsila} · {i_kac} GÖRÜNCE {kac}
        arena 1 92 116 20 34 : ayaklanan@106,20 ayaklanan@111,20 | tazi@112,20 tazi@98,20 > silah:hancer tas:1
        o 120 20 60 32
        yazi 139 20 {degis}: SİLAH DEĞİŞTİR. DÖVÜŞÜRKEN BASARSAN GEÇİŞ VURUŞU
        b 143 20 4 3
        p 148 24 5
        p 154 25 6
        b 162 20 9 5
        p 158 22 3
        dusman okcu 157 26
        dusman okcu 167 25
        dusman ayaklanan 157 20
        o 147 6 6 14
        p 150 8 3
        p 147 11 3
        p 150 14 3
        p 147 17 3
        o 78 6 101 8
        i 78 6 101 8 2
        i 147 14 6 6
        o 77 6 1 4
        kisayol 1 77 6 -1
        o 58 6 19 6
        i 58 6 20 6
        o 58 6 6 14
        i 58 12 6 8
        p 58 8 3
        p 61 11 3
        p 58 14 3
        p 61 17 3
        p 58 19 6
        sandik 1 84 6 tilsim:kulKesesi
        dusman kalkanli 110 6
        dusman ayaklanan 98 6
        dusman kalkanli 162 6
        dusman ayaklanan 167 6
        o 173 6 6 14
        i 173 14 6 6
        p 176 8 3
        p 173 11 3
        p 176 14 3
        p 173 17 3
        p 173 19 6
        k 179 6 1 4 1
        o 180 6 8 5
        i 180 6 8 5
        sandik 2 185 6 tas:1 kul:40
        o 180 20 16 32
        sunak 1 187 20
        yazi 192 20 {agir}: BASILI TUT, PARLAYINCA BIRAK
        o 196 20 30 32
        arena 2 198 224 20 36 : kalkanli@216,20 ayaklanan@220,20 | kazmaci@216,20 okcu@204,20 > tas:1 tilsim:tuy
        o 226 20 34 28
        boss 1 228 257 20 40 : bekci@248,20 > silah:tokmak puan:1
        o 260 20 7 8
        i 260 20 7 8
        kapi 2 263 20 1 2.1
        s agac 9 20
        s mezar1 15 20
        s mezar2 18 20
        s hacbuyuk 24 22
        s ot 8 20
        s ot 52 20
        s cit 30 20
        s cit 33 20
        s mezar3 54 20
        s agac2 62 20
        s turbe 96 20
        s mezar1 104 20
        s mezar2 108 20
        s agac 114 20
        s cit 91 20
        s cit 94 20
        s ot 102 20
        s heykel 141 20
        s turbe 166 25
        s mezar1 155 20
        s ot 160 20
        s hacbuyuk 177 20
        s heykel 184 20
        s mezar2 190 20
        s ot 193 20
        s agac2 199 20
        s mezar1 206 20
        s mezar3 211 20
        s cit 219 20
        s cit 222 20
        s agac 230 20
        s turbe 242 20
        s hacbuyuk 251 20
        s mezar2 236 20
        s mezar1 255 20
        s tabut 90 6
        s tabut 106 6
        s kemik 116 6
        s tabut 140 6
        s kemik 158 6
        s tabut 170 6
        s kemik 68 6
        s kemik 183 6
        mesale 82 9
        mesale 94 9
        mesale 108 9
        mesale 142 9
        mesale 160 9
        mesale 170 9
        mesale 65 8
        mesale 262 24
        fener 30 20
        fener 87 20
        fener 119 20
        fener 172 20
        fener 182 20
        fener 195 20
        fener 226 20
        hac 100 20
        hac 208 20
        yazi 34 20 YERDEKİ TUTUNUR: ÜSTÜNDEN ATLA
        dusman ayaklanan 38 20
        b 40 20 7 4
        o 41 20 5 3
        i 41 20 5 3
        engel 1 42 23 3 1 tokmak
        p 43 21 1
        sandik 4 45 20 tas:1 kul:60
        p 38 22 2
        dusman ayaklanan 49 20
        dusman tazi 45 24
        s cit 35 20
        s hacbuyuk 41 24
        s mezar2 46 24
        s ot 48 20
        s mezar1 50 20
        hac 51 20
        b 124 20 3 2
        b 127 20 6 4
        p 133 22 3
        dusman okcu 131 24
        dusman ayaklanan 136 20
        s mezar3 122 20
        s ot 125 22
        s heykel 129 24
        s agac2 137 20
        fener 128 24
        o 129 2 3 4
        p 129 3 2
        o 132 2 7 3
        i 129 2 10 4
        engel 2 132 2 1 3 hancer
        sandik 3 137 2 tas:1 kul:60
        s tabut 124 6
        s kemik 134 6
        s kemik 135 2
        mesale 126 9
        mesale 136 9
        mesale 135 4
        """,
        """
        boyut 215 64
        ad KONTUN MAHZENİ
        tema mahzen
        carpan 115 108 125
        o 3 48 28 10
        i 3 48 28 10 2
        o 18 42 13 6
        i 18 42 13 6
        kapi 1 5 48 -1 1.2
        sunak 0 11 48
        p 19 44 4
        p 23 47 3
        p 28 47 3
        o 31 42 1 4
        kisayol 1 31 42 -1
        o 32 42 5 4
        i 31 42 6 4
        o 31 48 70 9
        i 31 48 70 9 2
        balta 37 57 6 190
        balta 45 57 6 150
        yazi 33 48 SALLANAN BALTA DÜŞMANI DA BİÇER
        dusman kalkanli 73 48
        dusman usak 81 48
        dusman tazi 87 48
        p 66 50 4
        p 70 53 4
        o 73 57 14 6
        i 73 57 14 6 1
        p 74 56 13
        sandik 1 83 57 silah:mizrak
        o 93 32 8 16
        i 93 32 8 16
        p 93 32 3
        p 97 35 4
        p 93 38 4
        p 97 41 4
        p 93 44 4
        o 36 30 65 11
        i 36 30 65 11 2
        arena 1 65 91 30 40 : kalkanli@73,30 usak@82,30 | kazmaci@73,30 agitci@81,35 > tas:1 tilsim:pasliHalka
        dusman yigin 47 30 1
        o 32 30 5 12
        i 32 30 5 12
        p 32 32 5
        p 32 35 5
        p 32 38 5
        p 32 41 5
        o 40 12 6 18
        i 40 12 6 18
        p 40 12 3
        p 43 15 3
        p 40 18 3
        p 43 21 3
        p 40 24 3
        p 43 27 3
        o 40 10 77 10
        i 40 10 77 10 2
        k 39 10 1 4 1
        o 28 10 11 6
        i 28 10 11 6
        sandik 2 31 10 tilsim:korTanesi kul:60
        o 75 8 9 2
        i 75 8 9 2
        d 75 8 9
        p 78 9 3
        o 102 8 6 2
        i 102 8 6 2
        d 102 8 6
        balta 105 20 6 160
        dusman kalkanli 93 10
        dusman usak 99 10
        dusman okcu 113 10
        o 117 10 34 13
        i 117 10 34 13 2
        arena 2 119 148 10 22 : usak@139,10 tazi@125,10 | kalkanli@127,10 agitci@133,15 kazmaci@142,10 > tas:1 kul:60
        o 151 10 10 8
        i 151 10 10 8
        sunak 1 156 10
        o 161 10 36 18
        i 161 10 36 18 2
        boss 1 163 195 10 26 : kont@185,10 > beceri:duvar puan:1
        o 197 10 14 8
        i 197 10 14 8
        kapi 2 206 10 1 3.1
        yazi 200 10 DUVARA TUTUN, {zipla} İLE DUVARDAN SIÇRA
        s ficiyigin 8 48
        s sutun 16 48
        s raf 24 42
        s fici 21 42
        s sutun 34 48
        s sutun 48 48
        s ficiyigin 77 48
        s raf 90 48
        s fici 85 48
        s raf 77 57
        s fici 80 57
        s avize 41 56
        s avize 83 48
        s ficiyigin 38 30
        s sutun 64 30
        s sutun 78 30
        s raf 86 30
        s sutun 92 30
        s avize 71 40
        s avize 85 40
        s zincir 96 47
        s zincir 44 29
        s tabut 64 10
        s sutun 71 10
        s ficiyigin 88 10
        s mumluk 98 10
        s raf 111 10
        s sutun 118 10
        s sutun 133 10
        s sutun 149 10
        s avize 126 22
        s avize 141 22
        s tabut 129 10
        s perde 154 17
        s mumluk 159 10
        s perde 165 27
        s sutun 172 10
        s avize 179 27
        s sutun 186 10
        s perde 193 27
        s tabut 201 10
        s kemik 34 10
        s kemik 68 30
        mesale 9 52
        mesale 27 45
        mesale 68 53
        mesale 92 52
        mesale 96 36
        mesale 42 33
        mesale 75 34
        mesale 90 34
        mesale 43 24
        mesale 69 14
        mesale 87 14
        mesale 114 14
        mesale 123 15
        mesale 145 15
        mesale 169 15
        mesale 190 15
        mesale 203 14
        fener 14 48
        fener 97 48
        fener 38 48
        fener 73 10
        fener 153 10
        hac 145 10
        yazi 50 48 KAN UŞAĞI YARALIYI İÇER: ÖNCE ONU BİÇ
        dusman ayaklanan 54 48
        dusman usak 60 48
        o 51 58 5 4
        i 51 58 5 4 1
        o 56 48 3 14
        i 56 57 3 5 1
        yuva 57 48
        sandik 3 52 58 tas:1 kul:90
        s mumluk 62 48
        s fici 53 58
        s sutun 50 48
        mesale 60 52
        mesale 54 60
        o 53 28 5 2
        i 53 28 5 2
        d 53 28 5
        dusman okcu 50 30 1
        p 58 33 4
        dusman agitci 60 36
        s sutun 52 30
        s sutun 59 30
        s avize 56 40
        mesale 61 34
        o 52 20 3 6
        i 52 20 3 6
        o 55 22 7 4
        i 55 22 7 4
        halka 53 24
        sandik 4 60 22 tas:2 kul:120
        s raf 57 22
        s mumluk 51 10
        s ficiyigin 56 10
        mesale 58 24
        mesale 62 14
        dusman tazi 60 10
        """,
        """
        boyut 215 60
        ad KEMİK OCAĞI
        tema ocak
        carpan 130 115 150
        o 3 34 26 11
        i 3 34 26 11 1
        kapi 1 5 34 -1 2.2
        sunak 0 11 34
        o 19 26 10 8
        i 19 26 10 8
        p 19 28 3
        p 23 31 3
        p 25 33 4
        o 29 26 1 4
        kisayol 1 29 26 -1
        o 30 26 22 4
        i 29 26 23 4
        o 29 34 61 12
        o 36 32 5 2
        d 36 32 5
        o 48 32 12 2
        d 48 32 12
        p 51 35 3
        p 56 35 3
        alev 45 34 150 0
        alev 80 34 130 60
        yazi 33 34 KOR KABARINCA GERİ DUR
        dusman korukcu 33 34
        dusman korKafa 44 40
        dusman zincirci 78 34
        dusman korKafa 58 41
        o 90 34 30 14
        i 90 34 30 14 2
        arena 1 93 117 34 47 : yigin@111,34 korKafa@103,40 | ors@103,34 korukcu@112,34 > tas:1 tilsim:agirZincir
        p 112 36 4
        p 116 39 3
        p 112 42 3
        p 116 45 3
        o 115 48 4 9
        i 115 48 4 9
        o 119 52 8 5
        i 119 52 8 5
        sandik 3 124 52 tilsim:ruzgarDugumu tas:1
        o 120 34 30 13
        p 122 36 3
        p 126 38 3
        b 131 34 20 7
        sandik 1 147 41 silah:zincir
        o 124 12 7 22
        i 124 12 7 22
        p 124 14 3
        p 128 17 3
        p 124 20 3
        p 128 23 3
        p 124 26 3
        p 128 29 3
        p 124 32 3
        o 52 12 79 11
        alev 113 12 140 0
        alev 103 12 140 70
        dusman ors 107 12
        dusman korukcu 93 12
        dusman korKafa 99 18
        o 79 10 9 2
        d 79 10 9
        p 82 12 3
        sandik 2 60 12 iksir
        o 52 12 6 18
        i 52 23 6 7
        p 52 14 3
        p 55 17 3
        p 52 20 3
        p 55 23 3
        o 131 12 26 9
        i 131 12 26 9
        sunak 1 151 12
        o 157 12 38 19
        boss 1 159 193 12 28 : orsAbi@185,12 orsKardes@177,12 > oz:kor puan:1
        o 195 12 14 8
        i 195 12 14 8
        kapi 2 204 12 1 4.1
        s ors 15 34
        s boru 8 34
        s zincir 24 44
        s kafes 21 33
        s kemikyigin 26 26
        s koruk 32 34
        s pota 44 45
        s zincir 54 45
        s kazan 77 34
        s pota 85 45
        s iskele 87 34
        s boru 97 34
        s zincir 101 47
        s ors 105 34
        s zincir 109 47
        s kemikyigin 122 34
        s kafes 119 46
        s zincir 127 33
        s kazan 121 12
        s pota 110 22
        s iskele 97 12
        s kemikyigin 89 12
        s zincir 87 22
        s koruk 58 12
        s ors 147 12
        s zincir 155 20
        s pota 163 30
        s kazan 161 12
        s iskele 169 12
        s boru 189 12
        s zincir 175 30
        s pota 186 30
        s kemikyigin 192 12
        s kemikyigin 199 12
        s kafes 38 29
        s kemikyigin 44 26
        mesale 9 38
        mesale 26 29
        mesale 34 29
        mesale 48 29
        mesale 92 38
        mesale 118 38
        mesale 122 54
        mesale 126 28
        mesale 55 26
        mesale 148 16
        mesale 201 16
        isik 38 34 5
        isik 54 34 7
        isik 83 12 6
        isik 163 22 6
        isik 186 22 6
        fener 17 34
        fener 89 34
        fener 121 34
        fener 131 12
        fener 116 12
        hac 47 34
        yazi 62 34 KÖRÜK ATEŞİ UZATIR: ARKASINA GEÇ
        alev 66 34 130 20
        b 68 34 3 2
        alev 73 34 130 85
        dusman korukcu 75 34
        dusman korKafa 70 41
        p 66 37 3
        s koruk 76 34
        s pota 68 45
        s zincir 72 45
        fener 69 36
        isik 70 35 5
        o 43 12 8 5
        i 43 12 8 5
        engel 1 51 12 1 4 yumruk
        sandik 4 45 12 tas:2 kul:120
        s kemikyigin 47 12
        mesale 48 15
        dusman yigincik 64 12
        dusman yigincik 68 12
        s kazan 72 12
        s iskele 62 12
        mesale 66 16
        o 134 10 5 2
        i 134 10 5 2
        d 134 10 5
        alev 142 12 150 40
        dusman korKafa 137 18
        dusman zincirci 144 12
        s boru 133 12
        s zincir 140 20
        s pota 137 20
        mesale 143 16
        isik 137 12 5
        """,
        """
        boyut 120 126
        ad KOR KUYUSU
        tema ocak
        carpan 145 122 175
        o 3 110 54 11
        i 3 110 54 11 1
        kapi 1 5 110 -1 3.2
        sunak 0 12 110
        dusman madenci 44 110
        o 57 26 30 95
        b 57 104 8 2
        p 68 102 5
        b 76 96 11 2
        p 67 93 5
        b 57 88 9 2
        p 70 86 4
        p 66 81 5
        b 77 76 10 2
        p 69 74 5
        b 57 68 9 2
        p 70 65 5
        b 78 59 9 2
        p 68 44 5
        p 61 39 4
        p 70 34 5
        b 57 28 8 2
        yazi 54 110 AŞAĞIDA BİR ŞEY SOLUYOR
        dusman korKafa 72 109
        dusman zincirci 82 98
        dusman korKafa 66 98
        alev 61 90 140 0
        dusman korKafa 74 83
        dusman korKafa 66 73
        dusman ors 83 61
        alev 80 78 150 60
        dusman korKafa 73 42
        o 87 78 24 9
        i 87 78 24 9 1
        dusman madenci 91 78
        seckin zincirci ofkeli 102 78 -1 tas:1 kul:180 : KOPUK HALKA
        sandik 1 107 78 silah:yumruk
        k 111 78 1 4 1
        o 112 78 6 5
        i 112 78 6 5
        sandik 2 115 78 tas:1 kul:90
        o 16 70 41 11
        i 16 70 41 11 2
        arena 1 34 56 70 81 : zincirci@39,70 korKafa@44,76 | ors@38,70 madenci@48,70 > tas:1 tilsim:oluGoz
        o 14 30 43 9
        i 14 30 43 9 2
        sunak 1 40 30
        k 13 30 1 4 2
        o 5 30 8 5
        i 5 30 8 5
        sandik 3 8 30 tilsim:sisSisesi
        o 44 8 46 18
        boss 1 46 82 8 26 : ana@54,8 > beceri:cift puan:1 tas:1
        yazi 87 8 {zipla}: HAVADAYKEN BİR KEZ DAHA
        o 90 8 9 60
        i 90 14 9 54
        p 90 13 4
        p 95 19 4
        p 90 25 4
        p 95 31 4
        p 90 37 4
        p 95 43 4
        o 99 60 16 9
        i 99 60 16 9 2
        kapi 2 109 60 1 0.2
        s ors 36 110
        s boru 9 110
        s kazan 16 110
        s zincir 41 120
        s pota 61 120
        s zincir 71 120
        s pota 82 120
        s koruk 52 110
        s kemikyigin 79 98
        s iskele 60 70
        s kazan 84 78
        s ors 91 78
        s boru 100 78
        s kafes 104 86
        s zincir 94 86
        s kemikyigin 36 70
        s pota 46 80
        s boru 53 70
        s koruk 34 30
        s ors 46 30
        s zincir 52 38
        s kemikyigin 49 8
        s kemikyigin 78 8
        s pota 50 25
        s zincir 45 25
        s pota 62 25
        s kazan 86 8
        s zincir 94 67
        s kemikyigin 104 60
        mesale 9 114
        mesale 44 114
        mesale 90 82
        mesale 104 82
        mesale 38 74
        mesale 50 74
        mesale 36 34
        mesale 48 34
        mesale 94 18
        mesale 94 30
        mesale 94 42
        mesale 102 64
        isik 72 26 12
        isik 61 102 6
        isik 81 94 6
        isik 61 86 6
        isik 82 74 6
        isik 61 66 6
        isik 66 9 9
        isik 48 10 6
        fener 50 110
        fener 62 106
        fener 85 98
        fener 64 90
        fener 89 78
        fener 63 70
        fener 79 61
        fener 54 30
        yazi 17 110 TAVANDAN İNER: GÖLGESİNDEN ÇEKİL
        o 20 108 5 2
        i 20 108 5 2 1
        d 20 108 5
        dusman madenci 29 110
        p 26 113 4
        dusman korKafa 23 116
        s zincir 22 120
        s kafes 27 120
        s kemikyigin 31 110
        mesale 19 114
        mesale 31 114
        isik 22 109 4
        b 16 70 17 11
        o 22 70 11 4
        i 22 70 11 4
        engel 1 32 70 1 4 can
        sandik 4 24 70 tas:2 kul:150
        s kemikyigin 27 70
        mesale 28 72
        b 14 34 19 5
        s kemikyigin 20 30
        s boru 28 30
        mesale 19 32
        mesale 27 32
        fener 30 30
        b 57 51 10 2
        p 72 48 5
        p 70 55 5
        dusman zincirci 62 53
        dusman korKafa 76 54
        alev 60 53 150 30
        s zincir 80 60
        s kazan 59 53
        fener 65 53
        p 90 49 4
        p 95 55 4
        mesale 94 50
        o 48 90 9 4
        i 48 90 9 4
        engel 3 56 90 1 4 yay 86 91
        sandik 5 50 90 tas:1 kul:200
        s kemikyigin 53 90
        mesale 53 92
        """,
        """
        boyut 270 62
        ad DONUK AVLU
        tema avlu
        carpan 165 130 205
        o 3 14 58 48
        kapi 1 5 14 -1 0.3
        sunak 0 12 14
        b 39 14 11 1
        b 41 15 7 2
        z 52 13 8
        dusman nobetci 44 17
        dusman buzSov 56 14
        yazi 51 14 BUZDA DURMAK ZOR, DÖNERKEN KAYARSIN
        o 61 10 26 52
        d 61 10 26
        b 65 10 5 4
        z 65 13 5
        b 74 10 5 5
        z 74 14 5
        b 82 10 5 4
        dusman zipkinci 84 14
        o 87 14 30 48
        z 96 13 10
        arena 1 89 115 14 30 : buzSov@108,14 tazi@98,14 | zipkinci@111,14 nobetci@106,14 tazi@96,14 > silah:yay tas:1
        o 117 14 50 9
        i 117 14 50 9 2
        sarkit 122 23
        sarkit 127 23
        sarkit 131 23
        sarkit 158 23
        dusman nobetci 130 14
        seckin buzSov zirhli 176 14 -1 tas:1 kul:200 : KIRAĞI
        o 167 14 26 39
        i 167 14 26 39 1
        b 167 22 18 2
        p 187 17 5
        p 189 20 4
        b 175 32 18 2
        p 167 27 5
        p 170 30 5
        p 187 36 5
        p 183 39 4
        p 189 41 4
        dusman canTas 177 24
        dusman zipkinci 189 34
        dusman rahip 178 34
        k 166 24 1 4 1
        o 157 24 9 6
        i 157 24 9 6
        sandik 2 159 24 tilsim:buzKalp
        o 193 14 1 4
        kisayol 1 193 14 -1
        o 194 14 14 5
        i 193 14 15 5
        o 208 14 6 28
        i 208 14 6 28
        p 208 16 3
        p 211 19 3
        p 208 22 3
        p 211 25 3
        p 208 28 3
        p 211 31 3
        p 208 34 3
        p 211 37 3
        sandik 1 202 14 oz:buz tas:1
        o 193 42 62 20
        p 208 41 6
        sunak 1 200 42
        z 222 41 24
        boss 1 218 252 42 58 : zangoc@242,42 > silah:can muhur:1 oz:can puan:1
        o 255 42 12 9
        i 255 42 12 9 2
        kapi 2 263 42 1 6.1
        s agac 9 14
        s cesme 35 14
        s cit 45 17
        s heykel 38 14
        s bank 50 14
        s karyigin 59 14
        s donmus 76 15
        s heykel 90 14
        s cesme 102 14
        s agac 112 14
        s karyigin 95 14
        s cit 107 14
        s sutun 118 14
        s sutun 126 14
        s sutun 134 14
        s sutun 165 14
        s donmus 129 14
        s cankirik 172 14
        s karyigin 180 14
        s sutun 168 24
        s bayrak 181 31
        s donmus 171 24
        s sutun 192 34
        s bayrak 185 52
        s bank 182 34
        s cankirik 197 42
        s cit 204 42
        s heykel 216 42
        s agac 225 42
        s karyigin 235 42
        s heykel 252 42 -1
        s cit 249 42
        s sutun 257 42
        s heykel 260 42
        s karyigin 198 14
        s donmus 205 14
        s karyigin 162 24
        mesale 121 18
        mesale 130 18
        mesale 160 18
        mesale 171 18
        mesale 184 18
        mesale 173 28
        mesale 190 38
        mesale 172 38
        mesale 178 46
        mesale 198 17
        mesale 210 24
        mesale 210 34
        mesale 259 46
        fener 15 14
        fener 49 14
        fener 87 14
        fener 117 14
        fener 168 14
        fener 206 42
        fener 214 42
        hac 54 14
        hac 110 14
        yazi 17 14 SIRTINI DÖNERSEN YÜRÜR, BAKARSAN DURUR
        z 21 13 8
        dusman nobetci 27 14
        b 31 14 3 2
        s heykel 20 14
        s heykel 24 14 -1
        s cankirik 32 16
        hac 30 14
        fener 33 16
        o 138 10 12 4
        i 138 10 12 4 2
        d 138 10 12
        b 142 10 4 4
        z 142 13 4
        sarkit 140 23
        sarkit 144 23
        sarkit 148 23
        dusman canTas 153 14
        dusman zipkinci 144 14
        s sutun 137 14
        s bank 151 14
        mesale 137 18
        mesale 151 18
        fener 152 14
        o 256 34 3 8
        i 256 34 3 8
        p 256 41 3
        p 256 36 2
        p 257 39 2
        o 259 34 9 5
        i 259 34 9 5 2
        engel 1 259 34 1 5 can
        kapi 3 264 34 0 23.1
        yazi 262 34 ÇANIN SUSTUĞU KULE
        mesale 267 37
        s heykel 261 34
        """,
        """
        boyut 232 64
        ad BATIK MANASTIR
        tema manastir
        carpan 185 138 240
        o 198 48 31 12
        i 198 48 31 12 2
        kapi 1 226 48 1 5.2
        sunak 0 219 48
        o 198 42 10 6
        i 198 42 10 6
        p 205 44 3
        p 201 47 4
        o 197 42 1 4
        kisayol 1 197 42 1
        o 164 42 33 4
        i 164 42 34 4
        o 120 48 78 11
        i 120 48 78 11 2
        o 152 46 8 2
        i 152 46 8 2
        d 152 46 8
        p 155 48 2
        o 134 46 7 2
        i 134 46 7 2
        d 134 46 7
        dusman zipkinci 146 48
        dusman dipteki 190 48
        dusman rahip 127 48
        dusman buzSov 142 48
        o 114 28 6 31
        i 114 28 6 31
        p 114 30 3
        p 117 33 3
        p 114 36 3
        p 117 39 3
        p 114 42 3
        p 117 45 3
        o 50 28 114 11
        i 50 28 114 11 1
        o 158 28 6 18
        i 158 28 6 18
        p 158 30 3
        p 161 33 3
        p 158 36 3
        p 161 39 3
        o 138 26 9 2
        i 138 26 9 2
        d 138 26 9
        p 141 28 3
        dusman canTas 132 28
        dusman rahip 154 28
        sandik 1 149 28 iksir
        arena 1 76 110 28 39 : rahip@82,28 buzSov@90,28 | canTas@84,28 dipteki@94,28 zipkinci@106,28 > tilsim:yankiTasi tas:1
        o 50 10 6 18
        i 50 10 6 18
        p 50 12 3
        p 53 15 3
        p 50 18 3
        p 53 21 3
        p 50 24 3
        o 56 10 62 11
        i 50 10 68 11 2
        o 74 8 9 2
        i 74 8 9 2
        d 74 8 9
        p 77 10 3
        o 92 8 6 2
        i 92 8 6 2
        d 92 8 6
        dusman dipteki 87 10
        seckin zipkinci emen 105 10 -1 tas:1 kul:220 : KARA ZIPKIN
        dusman agitci 84 17
        k 49 10 1 4 1
        o 38 10 11 6
        i 38 10 11 6
        sandik 2 41 10 tilsim:kanTasi tas:1
        sunak 1 112 10
        o 118 10 38 16
        i 118 10 38 16 2
        boss 1 120 154 10 25 : basrahip@144,10 > muhur:1 tas:2 puan:1
        o 156 10 32 8
        i 156 10 32 8
        kapi 2 164 10 1 0.3
        s vitray 212 51
        s sutun 210 48
        s mumlar 222 48
        s sira 215 48
        s sutun 195 48
        s sutun 162 48
        s vitray 188 51
        s sira 186 48
        s heykel 149 48
        s sutun 143 48
        s vitray 130 51
        s kitaplik 124 48
        s yosun 192 58
        s yosun 158 58
        s yosun 138 58
        s buhurdan 146 58
        s sutunkirik 202 42
        s canak 190 42
        s sutun 156 28
        s kitaplik 144 28
        s mumlar 136 28
        s sutun 124 28
        s heykel 122 28
        s vitray 94 31
        s sutun 86 28
        s sutun 102 28
        s yosun 80 38
        s buhurdan 94 38
        s yosun 108 38
        s sira 72 28
        s sutunkirik 57 28
        s kitaplik 58 10
        s sutun 72 10
        s vitray 88 13
        s sira 87 10
        s sutunkirik 102 10
        s yosun 78 20
        s yosun 96 20
        s mumlar 108 10
        s heykel 116 10
        s sutun 122 10
        s vitray 130 13
        s sutun 137 10
        s vitray 144 13
        s sutun 152 10
        s yosun 126 25
        s buhurdan 137 25
        s yosun 149 25
        s mumlar 161 10
        s kitaplik 45 10
        mesale 216 53
        mesale 204 53
        mesale 196 53
        mesale 154 53
        mesale 138 53
        mesale 122 53
        mesale 117 48
        mesale 117 36
        mesale 192 44
        mesale 160 38
        mesale 148 33
        mesale 128 33
        mesale 112 33
        mesale 84 33
        mesale 104 33
        mesale 54 24
        mesale 53 14
        mesale 82 15
        mesale 100 15
        mesale 124 16
        mesale 150 16
        mesale 159 14
        fener 213 48
        fener 192 48
        fener 150 48
        fener 121 48
        fener 130 28
        fener 74 28
        fener 86 10
        fener 100 10
        hac 113 48
        yazi 184 48 SUYUN ALTINDA BEKLER: ÇIKTIĞI ANI VUR
        dusman dipteki 178 48
        b 170 48 5 2
        p 175 51 3
        dusman zipkinci 172 50
        dusman rahip 166 48
        s sutun 181 48
        s heykel 173 50
        s sutun 165 48
        mesale 177 53
        fener 168 48
        o 172 37 3 5
        i 172 37 3 5
        p 172 39 2
        o 175 37 9 4
        i 175 37 9 4
        engel 1 175 37 1 4 fener
        sandik 3 182 37 tas:2 kul:220
        s canak 178 37
        mesale 179 39
        mesale 174 45
        p 63 31 4
        dusman agitci 65 35
        dusman dipteki 68 28
        b 60 28 3 2
        s sutun 62 30
        s mumlar 71 28
        mesale 66 33
        dusman rahip 66 10
        dusman canTas 70 10
        s sutun 63 10
        s heykel 72 10
        mesale 61 14
        mesale 70 15
        p 63 13 4
        """,
        """
        boyut 280 66
        ad DARAĞACI UÇURUMU
        tema ucurum
        carpan 165 130 205
        o 3 30 48 36
        kapi 1 5 30 -1 0.4
        sunak 0 12 30
        b 38 30 13 1
        yazi 45 31 RÜZGAR ARKANDAN ESERKEN ATLA
        dusman ipteki 44 31
        o 51 0 37 66
        b 56 22 5 9
        b 65 22 4 11
        p 72 33 5
        b 80 22 5 9
        ruzgar 51 88 24 62 150
        dusman karga 63 40
        dusman karga 75 41
        o 88 30 30 36
        arena 1 90 116 30 46 : cellat@108,30 karga@102,40 | avci@112,30 cellat@98,30 ipteki@104,30 > tas:1 tilsim:ayKirigi
        o 118 30 30 36
        o 148 12 8 54
        p 148 14 3
        p 153 17 3
        p 148 20 3
        p 153 23 3
        p 148 26 3
        o 156 30 38 36
        b 164 30 5 3
        b 169 30 8 5
        dusman ipteki 160 30
        dusman avci 174 35
        dusman karga 182 42
        o 104 12 90 9
        i 104 12 44 9
        i 156 12 38 9 1
        dusman ipteki 121 12
        sandik 1 106 12 silah:tabut tas:2 kul:160
        o 162 10 7 2
        i 162 10 7 2
        d 162 10 7
        seckin cellat ofkeli 175 12 -1 tas:1 kul:240 : SOL EL
        dusman avci 186 12
        k 103 12 1 4 1
        o 94 12 9 6
        i 94 12 9 6
        sandik 2 97 12 tilsim:aclik tas:1
        o 188 12 6 18
        i 188 21 6 9
        p 188 14 3
        p 191 17 3
        p 188 20 3
        p 191 23 3
        p 188 26 3
        p 188 29 6
        o 194 0 30 66
        p 194 29 7
        p 204 29 7
        p 214 29 10
        ruzgar 194 224 22 62 -150
        dusman karga 200 39
        dusman karga 208 41
        dusman karga 216 39
        o 224 30 12 36
        sunak 1 230 30
        dusman avci 225 30
        o 236 30 32 36
        boss 1 238 266 30 50 : golge@258,30 > muhur:1 oz:kan puan:1
        o 268 30 9 9
        i 268 30 9 9
        kapi 2 273 30 1 8.1
        s daragaci 9 30
        s kayasivri 48 31
        s direk 35 30
        s bayrak 40 31
        s mezar1 15 30
        s iskelet 46 31
        s kopruucu 58 31
        s kopruucu 82 31
        s daragaci 93 30
        s bayrak 100 30
        s daragaci 113 30
        s kutuk 104 30
        s direk 119 30
        s kayasivri 143 30
        s bayrak 158 30
        s daragaci 173 35
        s kutuk 166 33
        s mezar1 180 30
        s mezar1 184 30
        s direk 192 30
        s iskelet 109 12
        s kafes 114 20
        s kutuk 119 12
        s iskelet 159 12
        s kafes 172 20
        s kayasivri 181 12
        s iskelet 184 12
        s kopruucu 195 30
        s kopruucu 222 30
        s bayrak 233 30
        s daragaci 240 30
        s kutuk 247 30
        s kayasivri 253 30
        s daragaci 264 30 -1
        s mezar1 260 30
        s iskelet 271 30
        s iskelet 100 12
        mesale 108 16
        mesale 145 16
        mesale 158 16
        mesale 174 16
        mesale 190 16
        mesale 191 26
        mesale 99 16
        mesale 271 34
        fener 37 30
        fener 59 31
        fener 89 30
        fener 121 30
        fener 157 30
        fener 187 30
        fener 226 30
        fener 235 30
        hac 50 31
        hac 177 30
        hac 182 30
        yazi 16 30 İPİNİ KES: DÜŞTÜĞÜ YER DE YIKILIR
        o 20 0 5 66
        dusman ipteki 29 30
        dusman yigincik 31 30
        s direk 17 30
        s direk 27 30
        s kutuk 32 30
        hac 33 30
        dusman karga 24 39
        b 125 30 4 2
        b 129 30 7 4
        p 137 32 3
        dusman avci 132 34
        dusman karga 128 40
        dusman ipteki 139 30
        s direk 126 32
        s direk 131 34
        s kutuk 140 30
        fener 130 34
        dusman cellat 134 12
        p 124 15 4
        dusman karga 128 17
        s iskelet 131 12
        s kafes 137 20
        mesale 126 16
        mesale 138 16
        o 126 6 3 6
        i 126 6 3 6
        p 126 8 2
        o 129 6 9 4
        i 129 6 9 4
        engel 1 129 6 1 4 testere
        sandik 3 136 6 tas:2 kul:260
        mesale 133 8
        """,
        """
        boyut 276 76
        ad FIRTINA SIRTI
        tema ucurum
        carpan 190 140 245
        o 3 10 44 66
        kapi 1 5 10 -1 7.2
        sunak 0 12 10
        dusman yildirimci 41 10
        p 43 11 4
        o 47 14 14 62
        dusman avci 56 14
        p 57 15 4
        o 61 18 14 58
        dusman cellat 68 18
        o 75 10 12 66
        d 75 10 12
        p 78 19 3
        p 83 21 4
        ruzgar 61 88 16 60 110
        dusman karga 78 30
        o 87 24 28 52
        arena 1 89 113 24 40 : yildirimci@108,24 karga@100,34 karga@104,36 | cellat@106,24 cellat@94,24 > tas:1 tilsim:kemikZar
        o 115 0 30 76
        b 120 12 4 14
        b 129 12 4 17
        b 138 12 4 20
        ruzgar 115 145 20 70 -140
        dusman karga 125 38
        dusman karga 134 41
        o 145 24 47 8
        i 145 24 47 8 1
        p 142 24 3
        seckin yigin lanetli 160 24 -1 tas:1 kul:240 : KIRK KEMİK
        sandik 1 169 24 tilsim:golgePelerin tas:1
        o 145 34 72 42
        b 154 34 14 4
        b 156 38 10 4
        p 151 36 3
        p 152 39 4
        p 166 36 4
        dusman avci 161 42
        dusman buyucu 194 34
        arena 2 190 214 34 50 : cellat@208,34 avci@212,34 | yildirimci@210,34 cellat@198,34 karga@204,45 > tas:1 iksir
        k 191 24 1 4 1
        o 192 24 9 6
        i 192 24 9 6
        sandik 2 197 24 kul:200 tas:1
        o 217 34 10 42
        sunak 1 222 34
        o 227 34 40 42
        ruzgar 227 267 34 60 60
        boss 1 229 265 34 54 : atli@254,34 > muhur:1 puan:1 tas:1
        o 267 34 7 9
        i 267 34 7 9
        kapi 2 270 34 1 0.4
        s mezar1 9 10
        s bayrak 17 10
        s kayasivri 44 10
        s kutuk 51 14
        s bayrak 59 14
        s iskelet 64 18
        s kayasivri 73 18
        s bayrak 91 24
        s kayasivri 98 24
        s daragaci 111 24
        s kutuk 103 24
        s iskelet 150 24
        s kafes 154 31
        s kayasivri 163 24
        s iskelet 195 24
        s bayrak 147 34
        s kutuk 165 38
        s bayrak 159 42
        s kayasivri 192 34
        s direk 201 34
        s mezar1 212 34
        s bayrak 219 34
        s mezar1 225 34
        s kayasivri 232 34
        s bayrak 241 34
        s kayasivri 262 34
        s bayrak 250 34
        s iskelet 257 34
        mesale 149 28
        mesale 166 28
        mesale 198 28
        mesale 269 38
        fener 15 10
        fener 49 14
        fener 72 18
        fener 88 24
        fener 114 24
        fener 148 34
        fener 168 34
        fener 216 34
        fener 227 34
        hac 38 10
        hac 54 14
        hac 196 34
        yazi 18 10 ŞİMŞEK ÇUBUĞA İNER: ÇUBUKTAN UZAK DUR
        b 22 10 4 2
        dusman yildirimci 30 10
        p 27 13 4
        dusman okcu 28 14
        s direk 20 10
        s direk 33 10
        s mezar1 24 12
        fener 34 10
        b 173 34 4 2
        b 177 34 6 4
        p 184 36 3
        dusman avci 180 38
        dusman yildirimci 186 34
        s direk 174 36
        s kayasivri 179 38
        fener 182 38
        dusman yigin 180 24
        p 172 27 4
        dusman okcu 174 28
        s iskelet 183 24
        s daragaci 176 24
        mesale 175 29
        mesale 185 28
        b 125 42 7 1
        sandik 3 126 43 tas:2 kul:220
        halka 134 44
        s mezar1 129 43
        """,
        """
        boyut 264 62
        ad SARAY KAPISI
        tema saray
        carpan 215 150 300
        o 3 12 54 24
        kapi 1 5 12 -1 0.7
        sunak 0 12 12
        b 42 12 15 1
        b 44 13 13 1
        b 46 14 11 1
        b 48 15 9 1
        dusman muhafiz 53 16
        o 57 16 30 12
        i 57 16 30 12 2
        balta 63 28 10 150
        balta 77 28 10 140
        dusman muhafiz 72 16
        dusman sancaktar 78 16
        o 87 16 30 16
        i 87 16 30 16 1
        arena 1 89 115 16 30 : duellocu@110,16 | muhafiz@104,16 sancaktar@111,16 > tas:1 tilsim:ilkKan
        o 117 11 9 39
        i 117 11 9 39
        p 117 15 9
        p 122 18 4
        p 117 21 4
        p 122 24 4
        p 117 27 4
        p 122 30 4
        p 117 33 4
        p 122 36 4
        o 126 38 70 12
        i 126 38 70 12 2
        o 156 36 7 2
        i 156 36 7 2
        d 156 36 7
        o 174 36 9 2
        i 174 36 9 2
        d 174 36 9
        p 177 38 3
        balta 168 50 9 140
        dusman buyucu 171 38
        dusman muhafiz 166 38
        seckin muhafiz zirhli 189 38 -1 tas:1 kul:260 : KÖR NÖBET
        o 196 12 8 38
        i 196 12 8 38
        p 196 34 3
        p 201 31 3
        p 196 28 3
        p 201 25 3
        p 196 22 3
        p 201 19 3
        p 196 16 3
        sandik 1 193 38 silah:fener tas:2
        o 126 12 1 4
        kisayol 1 126 12 -1
        o 127 12 69 12
        i 126 12 70 12 1
        arena 2 152 182 12 24 : muhafiz@158,12 duellocu@164,12 | cirak@160,12 | sancaktar@158,12 muhafiz@178,12 > tas:1 tilsim:catlakCan
        k 116 11 1 4 1
        o 106 11 10 4
        i 106 11 10 4
        sandik 2 109 11 tas:2 kul:260
        o 204 12 11 9
        i 204 12 11 9
        sunak 1 209 12
        o 215 12 34 20
        i 215 12 34 20 2
        boss 1 217 247 12 30 : eskiCirak@238,12 > puan:1 tas:3
        o 249 12 12 9
        i 249 12 12 9
        kapi 2 257 12 1 10.1
        s sutun 38 12
        s heykel 9 12
        s vazo 15 12
        s heykel 55 16
        s sutun 59 16
        s sutun 70 16
        s sutun 84 16
        s vitray 74 19
        s vazo 80 16
        s perde 89 31
        s ayna 94 16
        s tablo 100 19
        s ayna 106 16
        s avize 102 31
        s perde 114 31
        s sutun 128 38
        s kitaplik 153 38
        s sutun 164 38
        s vitray 169 41
        s sutun 185 38
        s tablo 189 41
        s avize 171 49
        s avize 152 49
        s heykel 194 38
        s vazo 187 38
        s kitaplik 150 12
        s sutun 155 12
        s ayna 161 12
        s avize 167 23
        s ayna 173 12
        s sutun 179 12
        s kitaplik 186 12
        s vazo 191 12
        s perde 206 20
        s perde 213 20
        s heykel 218 12
        s sutun 224 12
        s vitray 228 15
        s avize 232 31
        s vitray 236 15
        s sutun 240 12
        s heykel 246 12 -1
        s vazo 252 12
        s vazo 112 11
        mesale 67 20
        mesale 81 20
        mesale 92 21
        mesale 112 21
        mesale 121 22
        mesale 121 34
        mesale 151 42
        mesale 166 42
        mesale 182 42
        mesale 200 40
        mesale 200 24
        mesale 153 16
        mesale 170 16
        mesale 188 16
        mesale 206 16
        mesale 222 17
        mesale 242 17
        mesale 254 16
        fener 40 12
        fener 58 16
        fener 86 16
        fener 127 38
        fener 184 38
        fener 184 12
        fener 129 12
        fener 212 12
        yazi 18 12 SANCAK ÖTEKİLERİ HIZLANDIRIR: ÖNCE ONU DEVİR
        b 22 12 5 2
        p 28 15 4
        dusman muhafiz 29 12
        dusman sancaktar 34 12
        s heykel 24 14
        s sutun 31 12
        s vazo 20 12
        fener 26 14
        p 133 41 5
        dusman buyucu 135 42
        balta 141 50 9 130
        dusman duellocu 147 38
        s sutun 131 38
        s perde 138 49
        s sutun 145 38
        mesale 134 45
        mesale 146 42
        dusman sancaktar 146 12
        dusman muhafiz 143 12
        s sutun 130 12
        s sutun 141 12
        mesale 131 16
        mesale 144 16
        o 133 6 3 6
        i 133 6 3 6
        p 133 8 2
        o 136 6 9 4
        i 136 6 9 4
        engel 1 136 6 1 4 tabut
        sandik 3 143 6 tas:2 kul:300
        s vazo 139 6
        mesale 140 8
        """,
        """
        boyut 313 50
        ad AYNALI SALON
        tema saray
        carpan 240 160 350
        o 3 14 22 12
        i 3 14 22 12 2
        kapi 1 5 14 -1 9.2
        sunak 0 13 14
        yazi 19 14 HER AYNA BİR ÖNCEKİ ÖLÜMÜNÜ HATIRLAR
        o 25 14 34 17
        i 25 14 34 17 1
        p 27 18 7
        p 50 18 7
        p 38 21 8
        arena 1 27 57 14 30 : ors@48,14 korKafa@42,22 | zincirci@32,14 zincirci@52,14 korKafa@42,23 > tas:1
        o 59 14 14 9
        i 59 14 14 9
        balta 65 23 6 140
        o 73 14 34 17
        i 73 14 34 17 1
        p 75 18 7
        p 98 18 7
        z 84 13 12
        arena 2 75 105 14 30 : buzSov@96,14 rahip@102,14 | buzSov@90,14 zipkinci@79,18 zipkinci@101,18 > tas:1 kul:260
        o 107 14 37 9
        i 107 14 37 9 2
        sunak 1 136 14
        o 144 14 34 17
        i 144 14 34 17 1
        p 146 18 7
        p 169 18 7
        p 157 21 8
        arena 3 146 176 14 30 : cellat@168,14 karga@158,24 karga@164,25 | avci@172,18 avci@149,18 cellat@160,14 > tas:1
        o 178 14 36 9
        i 178 14 36 9
        o 204 12 6 2
        i 204 12 6 2
        d 204 12 6
        balta 207 23 6 150
        o 214 14 36 19
        i 214 14 36 19 2
        dusman yansima 67 14
        arena 4 216 248 14 32 : cirak@240,14 | muhafiz@224,14 buyucu@242,14 duellocu@238,14 | yansima@224,14 cirak@242,14 > tilsim:olumYemini tas:3
        o 250 14 18 9
        i 250 14 18 9 2
        sunak 2 257 14
        yazi 263 14 SON AYNA HEPSİNİ BİRDEN HATIRLAR
        o 268 14 36 19
        i 268 14 36 19 2
        boss 1 270 302 14 32 : ayna@286,14 > puan:1 tas:3
        o 304 14 8 9
        i 304 14 8 9 2
        kapi 2 309 14 1 11.1
        p 56 24 3
        o 56 27 4 14
        i 56 27 4 14
        o 60 34 30 7
        i 60 34 30 7 2
        sandik 1 86 34 tas:2 kul:300
        seckin duellocu emen 76 34 -1 tas:1 kul:280 : YARIM YÜZ
        s heykel 9 14
        s vazo 17 14
        s sutun 22 14
        s ayna 30 14
        s ayna 36 14
        s ayna 42 14
        s ayna 48 14
        s ayna 54 14
        s avize 33 30
        s avize 42 30
        s avize 51 30
        s sutun 60 14
        s tablo 69 17
        s vitray 80 17
        s vitray 90 17
        s vitray 100 17
        s avize 85 30
        s avize 95 30
        s perde 74 30
        s perde 105 30
        s kitaplik 132 14
        s vazo 141 14
        s ayna 149 14
        s ayna 155 14
        s ayna 161 14
        s ayna 167 14
        s ayna 173 14
        s avize 152 30
        s avize 161 30
        s avize 170 30
        s sutun 201 14
        s sutun 212 14
        s heykel 218 14
        s vitray 224 17
        s sutun 228 14
        s vitray 232 17
        s sutun 236 14
        s vitray 240 17
        s heykel 247 14 -1
        s avize 228 32
        s avize 236 32
        s vazo 252 14
        s tablo 261 17
        s sutun 270 14
        s perde 272 32
        s vitray 277 17
        s vitray 295 17
        s perde 300 32
        s sutun 301 14
        s avize 279 32
        s avize 293 32
        s heykel 306 14 -1
        s kitaplik 64 34
        s vazo 69 34
        s kitaplik 80 34
        s tablo 75 37
        mesale 10 18
        mesale 20 18
        mesale 28 24
        mesale 56 20
        mesale 66 18
        mesale 76 24
        mesale 104 24
        mesale 133 18
        mesale 140 18
        mesale 147 24
        mesale 175 24
        mesale 202 18
        mesale 217 20
        mesale 247 20
        mesale 253 18
        mesale 265 18
        mesale 274 20
        mesale 298 20
        mesale 307 18
        mesale 58 34
        mesale 72 38
        mesale 84 38
        fener 24 14
        fener 72 14
        fener 143 14
        fener 213 14
        fener 266 14
        yazi 109 14 YANSIMA SENİ TERS YAPAR: DİKENE SÜR
        o 116 12 5 2
        i 116 12 5 2
        d 116 12 5
        dusman yansima 125 14
        s sutun 112 14
        s ayna 122 14
        s sutun 128 14
        mesale 114 18
        mesale 124 18
        balta 184 23 6 140
        dusman buyucu 193 14
        dusman duellocu 198 14
        s sutun 181 14
        s perde 191 22
        s sutun 199 14
        mesale 183 18
        mesale 196 18
        fener 200 14
        o 187 23 3 5
        i 187 23 3 5
        o 190 24 8 4
        i 190 24 8 4
        yuva 188 14
        sandik 2 196 24 tas:2 kul:320
        mesale 193 26
        """,
        """
        boyut 163 72
        ad ÖLÜMSÜZ TAHT
        tema saray
        carpan 260 165 400
        o 3 8 24 13
        i 3 8 24 13 2
        kapi 1 5 8 -1 10.2
        sunak 0 12 8
        o 27 8 53 13
        i 27 8 53 13 1
        b 34 8 46 2
        p 32 8 2
        b 44 10 36 2
        p 42 10 2
        b 67 12 13 2
        p 65 12 2
        dusman soytari 40 10
        dusman muhafiz 64 12
        dusman buyucu 76 14
        o 80 14 9 24
        i 80 14 9 24
        p 80 16 4
        p 85 19 4
        p 80 22 4
        p 85 25 4
        p 80 28 4
        p 85 31 4
        o 24 34 65 13
        i 24 34 65 13 2
        o 61 32 7 2
        i 61 32 7 2
        d 61 32 7
        balta 77 47 11 150
        balta 44 47 11 150
        dusman soytari 73 34
        seckin cirak ofkeli 40 34 1 tas:2 : İLK ÇIRAK
        sandik 1 26 34 tas:3 kul:400
        o 24 34 7 24
        i 24 47 7 11
        p 24 36 3
        p 28 39 3
        p 24 42 3
        p 28 45 3
        p 24 48 3
        o 24 50 47 11
        i 24 50 47 11 1
        dusman duellocu 40 50
        dusman muhafiz 46 50
        sunak 1 67 50
        o 71 50 52 20
        boss 1 75 119 50 68 : kral@107,50 > puan:1 tas:5
        o 123 50 14 10
        i 123 50 14 10 2
        kapi 2 132 50 1 99.1
        s heykel 9 8
        s sutun 17 8
        s sutun 24 8
        s vitray 31 11
        s avize 40 20
        s heykel 61 12
        s sutun 70 14
        s vitray 74 17
        s ayna 78 14
        s perde 81 37
        s perde 87 37
        s sutun 71 34
        s kitaplik 65 34
        s ayna 44 34
        s sutun 36 34
        s tablo 32 37
        s avize 40 46
        s vitray 33 53
        s sutun 37 50
        s vazo 43 50
        s kitaplik 62 50
        s perde 71 69
        s sutun 77 50
        s sutun 85 50
        s avize 91 69
        s taht 114 50
        s sutun 101 50
        s avize 105 69
        s sutun 118 50
        s perde 122 69
        s heykel 81 50
        s heykel 109 50 -1
        s heykel 126 50
        s vazo 129 50
        mesale 9 12
        mesale 20 12
        mesale 36 14
        mesale 65 17
        mesale 84 20
        mesale 84 30
        mesale 69 39
        mesale 40 39
        mesale 27 40
        mesale 27 54
        mesale 46 54
        mesale 79 56
        mesale 97 56
        mesale 117 56
        mesale 127 54
        fener 30 8
        fener 79 14
        fener 83 34
        fener 34 34
        fener 65 50
        fener 71 50
        yazi 48 12 BIÇAĞI KARŞILA: SANA GEÇER
        dusman soytari 56 12
        p 50 15 4
        dusman buyucu 52 16
        s sutun 54 12
        s heykel 49 12
        mesale 53 16
        p 49 37 6
        dusman muhafiz 54 34
        dusman buyucu 51 38
        s sutun 48 34
        s sutun 58 34
        mesale 56 39
        balta 53 61 9 150
        dusman muhafiz 59 50
        dusman soytari 56 50
        s sutun 50 50
        s heykel 61 50
        mesale 49 54
        mesale 57 54
        o 14 34 9 5
        i 14 34 9 5 2
        engel 1 23 34 1 4 yay 87 35
        sandik 2 16 34 tas:3 kul:400
        mesale 19 37
        b 23 38 1 1
        kapi 3 128 50 0 24.1 muhur=4
        yazi 125 50 DÖRT MÜHRÜ TAŞIYAN AŞAĞI İNER
        """,
        """
        boyut 46 26
        ad MAHZEN KATI
        tema mahzen
        o 5 7 36 14
        i 5 7 36 14 2
        arena 1 6 40 7 21 : ayaklanan@20,7
        
        p 9 11 7
        p 30 11 7
        s zincir 8 20
        s zincir 37 20
        s avize 23 20
        s sutun 6 7
        s sutun 17 7
        s sutun 28 7
        s sutun 39 7
        s tabut 12 7
        s kemik 22 7
        s mumluk 34 7
        s perde 14 20
        s perde 32 20
        mesale 11 13
        mesale 23 11
        mesale 34 13
        fener 9 7
        fener 36 7
        """,
        """
        boyut 46 28
        ad MEZAR ÇUKURU
        tema mahzen
        o 5 7 36 16
        i 5 7 36 16 1
        arena 1 6 40 7 23 : ayaklanan@20,7
        
        s zincir 9 22
        s zincir 12 22
        s zincir 33 22
        s zincir 36 22
        s avize 17 22
        s avize 28 22
        s tabut 8 7
        s tabut 14 7
        s tabut 31 7
        s tabut 37 7
        s kemik 20 7
        s kemik 26 7
        s mumluk 11 7
        s mumluk 34 7
        s sutun 6 7
        s sutun 39 7
        mesale 14 13
        mesale 22 14
        mesale 31 13
        """,
        """
        boyut 46 26
        ad OCAK KATI
        tema ocak
        o 5 7 36 14
        i 5 7 36 14 1
        arena 1 6 40 7 21 : ayaklanan@20,7
        
        p 17 11 12
        alev 11 7 230 0
        alev 34 7 230 115
        s zincir 10 20
        s pota 23 20
        s zincir 35 20
        s ors 23 7
        s kemikyigin 8 7
        s kazan 37 7
        s boru 6 7
        s koruk 20 7
        s iskele 27 7
        s kafes 14 20
        s kafes 31 20
        mesale 14 13
        mesale 31 13
        fener 14 7
        fener 31 7
        """,
        """
        boyut 46 28
        ad DÖKÜM ÇUKURU
        tema ocak
        o 5 7 36 16
        i 5 7 36 16 2
        arena 1 6 40 7 23 : ayaklanan@20,7
        
        s pota 12 22
        s pota 33 22
        s zincir 8 22
        s zincir 18 22
        s zincir 27 22
        s zincir 37 22
        s kafes 22 22
        s kazan 9 7
        s kazan 36 7
        s ors 15 7
        s kemikyigin 30 7
        s iskele 20 7
        s boru 39 7
        s boru 6 7
        mesale 13 13
        mesale 23 13
        mesale 32 13
        """,
        """
        boyut 46 26
        ad BOĞULMUŞ KAT
        tema manastir
        o 5 7 36 14
        i 5 7 36 14 1
        arena 1 6 40 7 21 : ayaklanan@20,7
        
        z 17 6 12
        p 8 11 5
        p 21 11 4
        p 33 11 5
        s vitray 12 7
        s vitray 34 7
        s sutun 6 7
        s sutun 17 7
        s sutun 29 7
        s sutun 39 7
        s buhurdan 23 20
        s yosun 9 20
        s yosun 37 20
        s mumlar 10 7
        s sutunkirik 25 7
        s heykel 21 7
        s canak 36 7
        mesale 20 14
        mesale 27 14
        fener 8 7
        fener 38 7
        """,
        """
        boyut 46 28
        ad SU ÇUKURU
        tema manastir
        o 5 7 36 16
        i 5 7 36 16 2
        arena 1 6 40 7 23 : ayaklanan@20,7
        
        s vitray 23 7
        s vitray 13 7
        s vitray 33 7
        s sutun 8 7
        s sutun 18 7
        s sutun 28 7
        s sutun 38 7
        s yosun 10 22
        s yosun 26 22
        s yosun 35 22
        s buhurdan 15 22
        s buhurdan 31 22
        s sira 11 7
        s sira 35 7
        s sutunkirik 20 7
        s heykel 26 7
        mesale 10 13
        mesale 36 13
        """,
        """
        boyut 46 30
        ad RÜZGARLI KAT
        tema ucurum
        o 5 7 36 19
        arena 1 6 40 7 25 : ayaklanan@20,7
        ruzgar 6 40 7 25 45
        p 13 11 6
        p 27 11 6
        s daragaci 10 7
        s daragaci 35 7 -1
        s bayrak 7 7
        s bayrak 38 7
        s kayasivri 17 7
        s iskelet 23 7
        s kutuk 28 7
        s mezar1 20 7
        fener 12 7
        fener 25 7
        fener 33 7
        """,
        """
        boyut 46 30
        ad İNFAZ ÇUKURU
        tema ucurum
        o 5 7 36 19
        arena 1 6 40 7 25 : ayaklanan@20,7
        s daragaci 14 7
        s daragaci 31 7 -1
        s bayrak 9 7
        s bayrak 21 7
        s bayrak 25 7
        s bayrak 37 7
        s kayasivri 7 7
        s kayasivri 39 7
        s iskelet 18 7
        s kutuk 23 7
        s mezar1 34 7
        s mezar1 11 7
        fener 16 7
        fener 29 7
        """,
        """
        boyut 46 26
        ad AYNALI KAT
        tema saray
        o 5 7 36 14
        i 5 7 36 14 1
        arena 1 6 40 7 21 : ayaklanan@20,7
        
        balta 23 21 11 190
        p 7 11 7
        p 32 11 7
        s sutun 6 7
        s sutun 15 7
        s sutun 31 7
        s sutun 39 7
        s ayna 11 7
        s ayna 35 7
        s heykel 19 7
        s heykel 28 7 -1
        s vazo 21 7
        s vazo 26 7
        s perde 9 20
        s perde 37 20
        s avize 13 20
        s avize 33 20
        mesale 17 12
        mesale 29 12
        fener 8 7
        fener 38 7
        """,
        """
        boyut 46 28
        ad TAHT ÇUKURU
        tema saray
        o 5 7 36 16
        i 5 7 36 16 2
        arena 1 6 40 7 23 : ayaklanan@20,7
        
        s taht 23 7
        s vitray 14 7
        s vitray 32 7
        s sutun 8 7
        s sutun 18 7
        s sutun 28 7
        s sutun 38 7
        s heykel 11 7
        s heykel 35 7 -1
        s perde 12 22
        s perde 34 22
        s avize 20 22
        s avize 26 22
        s vazo 16 7
        s vazo 30 7
        mesale 10 14
        mesale 36 14
        """,
        """
        boyut 76 46
        ad KEMİKLİK
        tema mahzen
        carpan 165 130 210
        o 4 34 26 8
        i 4 34 26 8
        kapi 1 10 34 0 0.8
        yazi 14 34 KAPAĞI KIPIRDAYAN SANDIK, SANDIK DEĞİLDİR
        sandik 1 18 34 kul:150
        dusman yalan 25 34 -1
        o 30 20 5 22
        i 30 20 5 22 1
        p 30 30 3
        p 32 27 3
        p 30 24 3
        p 32 21 3
        o 20 20 9 5
        i 20 20 9 5 2
        k 29 20 1 3 1
        sandik 2 21 20 tas:1 kul:260
        o 35 20 31 10
        i 35 20 31 10
        o 44 17 4 3
        i 44 17 4 3
        d 44 17 4
        dusman agitci 40 20
        p 49 23 5
        dusman okcu 51 24
        dusman kalkanli 53 20
        dusman yalan 57 20 -1
        dusman usak 62 20
        o 66 8 5 22
        i 66 8 9 22 1
        o 71 8 4 6
        p 68 16 3
        p 66 13 3
        p 68 10 3
        sunak 0 72 8
        o 36 8 30 8
        i 36 8 30 8 2
        b 36 12 2 4
        arena 1 40 62 8 16 : yalan@50,8 usak@44,8 | kalkanli@44,8 agitci@56,8 yalan@58,8 > kul:320 tas:1
        o 9 8 27 8
        i 9 8 27 8
        yazi 33 8 BİRİ GERÇEK
        seckin yalan ofkeli 28 8 1 tas:2 : AÇ GÖZ
        dusman yalan 23 8 1
        sandik 3 18 8 tilsim:yalanDisi
        dusman yalan 13 8 1
        o 8 8 1 4
        kisayol 1 8 8 -1
        o 4 8 4 26
        i 4 8 5 26 1
        p 6 10 2
        p 4 13 2
        p 6 16 2
        p 4 19 2
        p 6 22 2
        p 4 25 2
        p 6 28 2
        p 4 31 2
        p 4 33 4
        s tabut 21 34
        s kemik 16 34
        s sutun 12 34
        s sutun 28 34
        s mumluk 8 34
        s kemik 24 20
        s tabut 26 20
        s kemik 37 20
        s sutun 39 20
        s zincir 46 28
        s tabut 42 20
        s kemik 55 20
        s sutun 59 20
        s sutun 65 20
        s avize 57 29
        s kemik 70 8
        s sutun 64 8
        s tabut 47 8
        s sutun 53 8
        s kemik 59 8
        s tabut 42 8 -1
        s zincir 50 15
        s kemik 34 8
        s tabut 31 8
        s sutun 25 8
        s kemik 21 8
        s tabut 15 8
        s sutun 11 8
        s zincir 20 15
        s zincir 30 15
        mesale 10 38
        mesale 20 38
        mesale 23 23
        mesale 38 25
        mesale 48 26
        mesale 60 25
        mesale 70 12
        mesale 45 12
        mesale 57 12
        mesale 34 11
        mesale 25 12
        mesale 15 12
        fener 27 34
        fener 36 20
        fener 64 20
        fener 39 8
        fener 10 8
        """,
        """
        boyut 66 72
        ad SESSİZ KULE
        tema manastir
        carpan 185 138 245
        o 16 6 40 9
        i 16 6 40 9
        kapi 1 19 6 0 5.3
        yazi 24 6 HALKASINDA RUH DOLMAZ, YETENEK SUSAR
        dusman suskun 41 6
        p 50 8 3
        p 53 11 3
        p 50 14 3
        o 50 15 6 3
        i 50 15 6 3
        p 50 17 6
        o 16 18 40 9
        i 16 18 40 9 1
        dusman rahip 43 18
        o 35 17 5 1
        d 35 17 5
        dusman suskun 30 18
        dusman zipkinci 24 18
        p 19 20 3
        p 16 23 3
        p 19 26 3
        o 16 27 6 3
        i 16 27 6 3
        p 16 29 6
        o 16 30 40 10
        i 16 30 40 10 2
        k 15 30 1 3 1
        o 7 30 8 5
        i 7 30 8 5
        sandik 2 9 30 tas:1 kul:300
        sunak 0 24 30
        arena 1 28 49 30 40 : canTas@44,30 suskun@38,30 | suskun@32,30 buzSov@44,30 rahip@46,30 > kul:360 tas:1
        p 50 32 3
        p 53 35 3
        p 50 38 3
        o 50 40 6 4
        i 50 40 6 4
        p 53 41 3
        p 50 43 6
        o 16 44 40 9
        i 16 44 40 9 1
        seckin suskun zirhli 36 44 1 tas:2 kul:200 : DİLSİZ ÇAN
        p 19 46 3
        p 16 49 3
        p 19 52 3
        o 16 53 6 3
        i 16 53 6 3
        p 16 55 6
        o 16 56 40 12
        i 16 56 40 12 2
        dusman canTas 34 56 -1
        sandik 3 48 56 tilsim:sessizYemin tas:2
        o 56 56 1 5
        i 56 56 1 5
        o 57 6 5 55
        i 57 6 5 55 1
        p 57 44 3
        p 59 32 3
        p 57 20 3
        o 56 6 1 4
        kisayol 1 56 6 -1
        s sutun 22 6
        s yosun 27 6
        s heykel 31 6
        s sutun 36 6
        s vitray 33 9
        s sutunkirik 46 6
        s yosun 49 6
        s sutun 48 18
        s sira 45 18
        s kitaplik 33 18
        s sutun 27 18
        s vitray 38 21
        s vitray 29 21
        s yosun 40 18
        s canak 10 30
        s canak 13 30
        s mumlar 21 30
        s mumlar 27 30
        s sutun 30 30
        s sutun 47 30
        s vitray 38 34
        s heykel 35 30
        s heykel 42 30 -1
        s buhurdan 32 39
        s buhurdan 45 39
        s sutun 48 44
        s sira 45 44
        s sira 41 44
        s vitray 36 47
        s sutun 28 44
        s kitaplik 25 44
        s yosun 31 44
        s mumlar 22 56
        s sutun 26 56
        s vitray 30 60
        s vitray 40 60
        s heykel 44 56
        s heykel 52 56 -1
        s buhurdan 35 67
        s buhurdan 48 67
        s sutun 54 56
        mesale 20 10
        mesale 29 11
        mesale 44 11
        mesale 24 22
        mesale 34 23
        mesale 46 23
        mesale 22 34
        mesale 33 35
        mesale 44 35
        mesale 11 33
        mesale 24 48
        mesale 33 48
        mesale 45 48
        mesale 24 60
        mesale 36 61
        mesale 46 61
        mesale 59 50
        mesale 59 26
        mesale 59 10
        fener 38 6
        fener 46 18
        fener 26 30
        fener 40 44
        fener 30 56
        fener 60 6
        """,
        """
        boyut 100 34
        ad SON MÜHÜR
        tema saray
        carpan 280 170 450
        o 4 10 30 10
        i 4 10 30 10
        kapi 1 8 10 0 11.3
        yazi 14 10 DÖRT MÜHÜR, DÖRT KURAL
        sunak 0 26 10
        o 34 10 48 18
        i 34 10 48 18 1
        boss 1 38 78 10 28 : tacsiz@66,10 > tas:4 kul:1500
        o 82 10 14 9
        i 82 10 14 9 2
        kapi 2 92 10 1 99.2
        s sutun 6 10
        s heykel 11 10
        s perde 18 19
        s sutun 20 10
        s heykel 30 10 -1
        s sutun 32 10
        s avize 24 19
        s sutun 37 10
        s vitray 43 14
        s perde 40 27
        s sutun 47 10
        s avize 52 27
        s vitray 58 14
        s taht 58 10
        s sutun 69 10
        s avize 64 27
        s vitray 73 14
        s perde 76 27
        s sutun 79 10
        s heykel 84 10
        s heykel 95 10 -1
        s perde 88 18
        mesale 9 14
        mesale 17 14
        mesale 28 14
        mesale 40 17
        mesale 50 17
        mesale 66 17
        mesale 76 17
        mesale 86 14
        mesale 94 14
        fener 22 10
        fener 35 10
        fener 87 10
        """,
    ]
}
