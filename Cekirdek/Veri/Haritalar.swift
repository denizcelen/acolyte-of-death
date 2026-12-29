// Bölüm haritaları (dil: BolumVeri.swift). Sıra = bölüm numarası. Bakmak için: python3 arac/plan.py <no> plan.png · basmak için: python3 arac/bolum.py <no>
// 12…21 Dipsiz Kuyu: beş kat, her birinin altında boss çukuru; kapısız, tek arenalı, düşmanlarını Dovus/Kuyu.swift seçer
// 0 sığınak → 1 mezarlık → 2 mahzen → 3 ocak → 4 kor kuyusu → sığınak → 5 avlu → 6 manastır  ·  7 uçurum → 8 sırt  → 3 mühürle 9 saray → 10 aynalı salon → 11 taht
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
        """,
        """
        boyut 232 52
        ad AÇIK MEZARLIK
        tema mezarlik
        carpan 100 100 100
        o 3 20 45 32
        kapi 1 5 20 -1 0.1
        hac 11 20
        yazi 13 20 {vur}: ÜST ÜSTE BAS, ZİNCİR OLUR
        hac 15 20
        yazi 18 20 {zipla}: BASILI TUT, DAHA YÜKSEK SIÇRA
        b 20 20 12 1
        b 22 21 8 1
        sunak 0 26 22
        hac 35 20
        dusman ayaklanan 38 20
        o 48 16 22 36
        d 53 16 12
        p 48 17 3
        p 53 19 3
        p 58 21 3
        p 63 19 3
        p 67 17 3
        yazi 46 20 {kac}: HAVADA DA ATILIRSIN
        o 70 20 32 32
        yazi 71 20 {i_karsila} GÖRÜNCE {karsila} · {i_kac} GÖRÜNCE {kac}
        arena 1 74 98 20 34 : ayaklanan@88,20 ayaklanan@93,20 | tazi@94,20 tazi@80,20 > silah:hancer tas:1
        o 102 20 42 32
        yazi 103 20 {degis}: SİLAH DEĞİŞTİR. DÖVÜŞÜRKEN BASARSAN GEÇİŞ VURUŞU
        b 107 20 4 3
        p 112 24 5
        p 118 25 6
        b 126 20 9 5
        p 122 22 3
        dusman okcu 121 26
        dusman okcu 131 25
        dusman ayaklanan 121 20
        o 111 6 6 14
        p 114 8 3
        p 111 11 3
        p 114 14 3
        p 111 17 3
        o 60 6 83 8
        i 60 6 83 8 2
        i 111 14 6 6
        o 59 6 1 4
        kisayol 1 59 6 -1
        o 40 6 19 6
        i 40 6 20 6
        o 40 6 6 14
        i 40 12 6 8
        p 40 8 3
        p 43 11 3
        p 40 14 3
        p 43 17 3
        p 40 19 6
        sandik 1 66 6 tilsim:kulKesesi
        dusman kalkanli 92 6
        dusman ayaklanan 80 6
        dusman kalkanli 126 6
        dusman ayaklanan 131 6
        o 137 6 6 14
        i 137 14 6 6
        p 140 8 3
        p 137 11 3
        p 140 14 3
        p 137 17 3
        p 137 19 6
        k 143 6 1 4 1
        o 144 6 8 5
        i 144 6 8 5
        sandik 2 149 6 tas:1 kul:40
        o 144 20 16 32
        sunak 1 151 20
        yazi 156 20 {agir}: BASILI TUT, PARLAYINCA BIRAK
        o 160 20 30 32
        arena 2 162 188 20 36 : kalkanli@180,20 ayaklanan@184,20 | kazmaci@180,20 okcu@168,20 > tas:1 tilsim:tuy
        o 190 20 34 28
        boss 1 192 221 20 40 : bekci@212,20 > silah:tokmak puan:1
        o 224 20 7 8
        i 224 20 7 8
        kapi 2 227 20 1 2.1
        s agac 9 20
        s mezar1 15 20
        s mezar2 18 20
        s hacbuyuk 24 22
        s ot 8 20
        s ot 34 20
        s cit 30 20
        s cit 33 20
        s mezar3 36 20
        s agac2 44 20
        s turbe 78 20
        s mezar1 86 20
        s mezar2 90 20
        s agac 96 20
        s cit 73 20
        s cit 76 20
        s ot 84 20
        s heykel 105 20
        s turbe 130 25
        s mezar1 119 20
        s ot 124 20
        s hacbuyuk 141 20
        s heykel 148 20
        s mezar2 154 20
        s ot 157 20
        s agac2 163 20
        s mezar1 170 20
        s mezar3 175 20
        s cit 183 20
        s cit 186 20
        s agac 194 20
        s turbe 206 20
        s hacbuyuk 215 20
        s mezar2 200 20
        s mezar1 219 20
        s tabut 72 6
        s tabut 88 6
        s kemik 98 6
        s tabut 104 6
        s kemik 122 6
        s tabut 134 6
        s kemik 50 6
        s kemik 147 6
        mesale 64 9
        mesale 76 9
        mesale 90 9
        mesale 106 9
        mesale 124 9
        mesale 134 9
        mesale 47 8
        mesale 226 24
        fener 30 20
        fener 69 20
        fener 101 20
        fener 136 20
        fener 146 20
        fener 159 20
        fener 190 20
        hac 82 20
        hac 172 20
        """,
        """
        boyut 200 64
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
        o 31 48 55 9
        i 31 48 55 9 2
        balta 37 57 6 190
        balta 45 57 6 150
        yazi 33 48 SALLANAN BALTA DÜŞMANI DA BİÇER
        dusman kalkanli 58 48
        dusman usak 66 48
        dusman tazi 72 48
        p 51 50 4
        p 55 53 4
        o 58 57 14 6
        i 58 57 14 6 1
        p 59 56 13
        sandik 1 68 57 silah:mizrak
        o 78 32 8 16
        i 78 32 8 16
        p 78 32 3
        p 82 35 4
        p 78 38 4
        p 82 41 4
        p 78 44 4
        o 36 30 50 11
        i 36 30 50 11 2
        arena 1 50 76 30 40 : kalkanli@58,30 usak@67,30 | kazmaci@58,30 agitci@66,35 > tas:1 tilsim:pasliHalka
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
        o 40 10 62 10
        i 40 10 62 10 2
        k 39 10 1 4 1
        o 28 10 11 6
        i 28 10 11 6
        sandik 2 31 10 tilsim:korTanesi kul:60
        o 60 8 9 2
        i 60 8 9 2
        d 60 8 9
        p 63 9 3
        o 87 8 6 2
        i 87 8 6 2
        d 87 8 6
        balta 90 20 6 160
        dusman kalkanli 78 10
        dusman usak 84 10
        dusman okcu 98 10
        o 102 10 34 13
        i 102 10 34 13 2
        arena 2 104 133 10 22 : usak@124,10 tazi@110,10 | kalkanli@112,10 agitci@118,15 kazmaci@127,10 > tas:1 kul:60
        o 136 10 10 8
        i 136 10 10 8
        sunak 1 141 10
        o 146 10 36 18
        i 146 10 36 18 2
        boss 1 148 180 10 26 : kont@170,10 > beceri:duvar puan:1
        o 182 10 14 8
        i 182 10 14 8
        kapi 2 191 10 1 3.1
        yazi 185 10 DUVARA TUTUN, {zipla} İLE DUVARDAN SIÇRA
        s ficiyigin 8 48
        s sutun 16 48
        s raf 24 42
        s fici 21 42
        s sutun 34 48
        s sutun 48 48
        s ficiyigin 62 48
        s raf 75 48
        s fici 70 48
        s raf 62 57
        s fici 65 57
        s avize 41 56
        s avize 68 48
        s ficiyigin 38 30
        s sutun 49 30
        s sutun 63 30
        s raf 71 30
        s sutun 77 30
        s avize 56 40
        s avize 70 40
        s zincir 81 47
        s zincir 44 29
        s tabut 49 10
        s sutun 56 10
        s ficiyigin 73 10
        s mumluk 83 10
        s raf 96 10
        s sutun 103 10
        s sutun 118 10
        s sutun 134 10
        s avize 111 22
        s avize 126 22
        s tabut 114 10
        s perde 139 17
        s mumluk 144 10
        s perde 150 27
        s sutun 157 10
        s avize 164 27
        s sutun 171 10
        s perde 178 27
        s tabut 186 10
        s kemik 34 10
        s kemik 53 30
        mesale 9 52
        mesale 27 45
        mesale 53 53
        mesale 77 52
        mesale 81 36
        mesale 42 33
        mesale 60 34
        mesale 75 34
        mesale 43 24
        mesale 54 14
        mesale 72 14
        mesale 99 14
        mesale 108 15
        mesale 130 15
        mesale 154 15
        mesale 175 15
        mesale 188 14
        fener 14 48
        fener 82 48
        fener 38 48
        fener 58 10
        fener 138 10
        hac 130 10
        """,
        """
        boyut 186 60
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
        o 29 34 46 12
        o 36 32 5 2
        d 36 32 5
        o 48 32 12 2
        d 48 32 12
        p 51 35 3
        p 56 35 3
        alev 45 34 150 0
        alev 65 34 130 60
        yazi 33 34 KOR KABARINCA GERİ DUR
        dusman korukcu 33 34
        dusman korKafa 44 40
        dusman zincirci 63 34
        dusman korKafa 58 41
        o 75 34 30 14
        i 75 34 30 14 2
        arena 1 78 102 34 47 : yigin@96,34 korKafa@88,40 | ors@88,34 korukcu@97,34 > tas:1 tilsim:agirZincir
        p 97 36 4
        p 101 39 3
        p 97 42 3
        p 101 45 3
        o 100 48 4 9
        i 100 48 4 9
        o 104 52 8 5
        i 104 52 8 5
        sandik 3 109 52 tilsim:ruzgarDugumu tas:1
        o 105 34 16 13
        p 107 36 3
        p 111 38 3
        b 116 34 6 7
        sandik 1 118 41 silah:zincir
        o 109 12 7 22
        i 109 12 7 22
        p 109 14 3
        p 113 17 3
        p 109 20 3
        p 113 23 3
        p 109 26 3
        p 113 29 3
        p 109 32 3
        o 52 12 64 11
        alev 98 12 140 0
        alev 88 12 140 70
        dusman ors 92 12
        dusman korukcu 78 12
        dusman korKafa 84 18
        o 64 10 9 2
        d 64 10 9
        p 67 12 3
        sandik 2 60 12 iksir
        o 52 12 6 18
        i 52 23 6 7
        p 52 14 3
        p 55 17 3
        p 52 20 3
        p 55 23 3
        o 116 12 12 9
        i 116 12 12 9
        sunak 1 122 12
        o 128 12 38 19
        boss 1 130 164 12 28 : orsAbi@156,12 orsKardes@148,12 > oz:kor puan:1
        o 166 12 14 8
        i 166 12 14 8
        kapi 2 175 12 1 4.1
        s ors 15 34
        s boru 8 34
        s zincir 24 44
        s kafes 21 33
        s kemikyigin 26 26
        s koruk 32 34
        s pota 44 45
        s zincir 54 45
        s kazan 62 34
        s pota 70 45
        s iskele 72 34
        s boru 82 34
        s zincir 86 47
        s ors 90 34
        s zincir 94 47
        s kemikyigin 107 34
        s kafes 104 46
        s zincir 112 33
        s kazan 106 12
        s pota 95 22
        s iskele 82 12
        s kemikyigin 74 12
        s zincir 72 22
        s koruk 58 12
        s ors 118 12
        s zincir 126 20
        s pota 134 30
        s kazan 132 12
        s iskele 140 12
        s boru 160 12
        s zincir 146 30
        s pota 157 30
        s kemikyigin 163 12
        s kemikyigin 170 12
        s kafes 38 29
        s kemikyigin 44 26
        mesale 9 38
        mesale 26 29
        mesale 34 29
        mesale 48 29
        mesale 77 38
        mesale 103 38
        mesale 107 54
        mesale 111 28
        mesale 55 26
        mesale 119 16
        mesale 172 16
        isik 38 34 5
        isik 54 34 7
        isik 68 12 6
        isik 134 22 6
        isik 157 22 6
        fener 17 34
        fener 74 34
        fener 106 34
        fener 116 12
        fener 101 12
        hac 47 34
        """,
        """
        boyut 104 114
        ad KOR KUYUSU
        tema ocak
        carpan 145 122 175
        o 3 98 38 11
        i 3 98 38 11 1
        kapi 1 5 98 -1 3.2
        sunak 0 12 98
        dusman madenci 28 98
        o 41 26 30 83
        b 41 92 8 2
        p 52 90 5
        b 60 84 11 2
        p 51 81 5
        b 41 76 9 2
        p 54 74 4
        p 50 69 5
        b 61 64 10 2
        p 53 62 5
        b 41 56 9 2
        p 54 53 5
        b 62 47 9 2
        p 52 44 5
        p 45 39 4
        p 54 34 5
        b 41 28 8 2
        yazi 38 98 AŞAĞIDA BİR ŞEY SOLUYOR
        dusman korKafa 56 97
        dusman zincirci 66 86
        dusman korKafa 50 86
        alev 45 78 140 0
        dusman korKafa 58 71
        dusman korKafa 50 61
        dusman ors 67 49
        alev 64 66 150 60
        dusman korKafa 57 42
        o 71 66 24 9
        i 71 66 24 9 1
        dusman madenci 75 66
        seckin zincirci ofkeli 86 66 -1 tas:1 kul:180 : KOPUK HALKA
        sandik 1 91 66 silah:yumruk
        k 95 66 1 4 1
        o 96 66 6 5
        i 96 66 6 5
        sandik 2 99 66 tas:1 kul:90
        o 16 58 25 11
        i 16 58 25 11 2
        arena 1 18 40 58 69 : zincirci@23,58 korKafa@28,64 | ors@22,58 madenci@32,58 > tas:1 tilsim:oluGoz
        o 14 30 27 9
        i 14 30 27 9 2
        sunak 1 24 30
        k 13 30 1 4 2
        o 5 30 8 5
        i 5 30 8 5
        sandik 3 8 30 tilsim:sisSisesi
        o 28 8 46 18
        boss 1 30 66 8 26 : ana@38,8 > beceri:cift puan:2
        yazi 71 8 {zipla}: HAVADAYKEN BİR KEZ DAHA
        o 74 8 9 48
        i 74 14 9 42
        p 74 13 4
        p 79 19 4
        p 74 25 4
        p 79 31 4
        p 74 37 4
        p 79 43 4
        o 83 48 16 9
        i 83 48 16 9 2
        kapi 2 93 48 1 0.2
        s ors 20 98
        s boru 9 98
        s kazan 16 98
        s zincir 25 108
        s pota 45 108
        s zincir 55 108
        s pota 66 108
        s koruk 36 98
        s kemikyigin 63 86
        s iskele 44 58
        s kazan 68 66
        s ors 75 66
        s boru 84 66
        s kafes 88 74
        s zincir 78 74
        s kemikyigin 20 58
        s pota 30 68
        s boru 37 58
        s koruk 18 30
        s ors 30 30
        s zincir 36 38
        s kemikyigin 33 8
        s kemikyigin 62 8
        s pota 34 25
        s zincir 29 25
        s pota 46 25
        s kazan 70 8
        s zincir 78 55
        s kemikyigin 88 48
        mesale 9 102
        mesale 28 102
        mesale 74 70
        mesale 88 70
        mesale 22 62
        mesale 34 62
        mesale 20 34
        mesale 32 34
        mesale 78 18
        mesale 78 30
        mesale 78 42
        mesale 86 52
        isik 56 26 12
        isik 45 90 6
        isik 65 82 6
        isik 45 74 6
        isik 66 62 6
        isik 45 54 6
        isik 50 9 9
        isik 32 10 6
        fener 34 98
        fener 46 94
        fener 69 86
        fener 48 78
        fener 73 66
        fener 47 58
        fener 63 49
        fener 38 30
        """,
        """
        boyut 232 62
        ad DONUK AVLU
        tema avlu
        carpan 165 130 205
        o 3 14 40 48
        kapi 1 5 14 -1 0.3
        sunak 0 12 14
        b 21 14 11 1
        b 23 15 7 2
        z 34 13 8
        dusman nobetci 26 17
        dusman buzSov 38 14
        yazi 33 14 BUZDA DURMAK ZOR, DÖNERKEN KAYARSIN
        o 43 10 26 52
        d 43 10 26
        b 47 10 5 4
        z 47 13 5
        b 56 10 5 5
        z 56 14 5
        b 64 10 5 4
        dusman zipkinci 66 14
        o 69 14 30 48
        z 78 13 10
        arena 1 71 97 14 30 : buzSov@90,14 tazi@80,14 | zipkinci@93,14 nobetci@88,14 tazi@78,14 > silah:yay tas:1
        o 99 14 30 9
        i 99 14 30 9 2
        sarkit 104 23
        sarkit 109 23
        sarkit 113 23
        sarkit 120 23
        dusman nobetci 112 14
        seckin buzSov zirhli 138 14 -1 tas:1 kul:200 : KIRAĞI
        o 129 14 26 39
        i 129 14 26 39 1
        b 129 22 18 2
        p 149 17 5
        p 151 20 4
        b 137 32 18 2
        p 129 27 5
        p 132 30 5
        p 149 36 5
        p 145 39 4
        p 151 41 4
        dusman canTas 139 24
        dusman zipkinci 151 34
        dusman rahip 140 34
        k 128 24 1 4 1
        o 119 24 9 6
        i 119 24 9 6
        sandik 2 121 24 tilsim:buzKalp
        o 155 14 1 4
        kisayol 1 155 14 -1
        o 156 14 14 5
        i 155 14 15 5
        o 170 14 6 28
        i 170 14 6 28
        p 170 16 3
        p 173 19 3
        p 170 22 3
        p 173 25 3
        p 170 28 3
        p 173 31 3
        p 170 34 3
        p 173 37 3
        sandik 1 164 14 oz:buz tas:1
        o 155 42 62 20
        p 170 41 6
        sunak 1 162 42
        z 184 41 24
        boss 1 180 214 42 58 : zangoc@204,42 > silah:can muhur:1 oz:can puan:1
        o 217 42 12 9
        i 217 42 12 9 2
        kapi 2 225 42 1 6.1
        s agac 9 14
        s cesme 17 14
        s cit 27 17
        s heykel 20 14
        s bank 32 14
        s karyigin 41 14
        s donmus 58 15
        s heykel 72 14
        s cesme 84 14
        s agac 94 14
        s karyigin 77 14
        s cit 89 14
        s sutun 100 14
        s sutun 108 14
        s sutun 116 14
        s sutun 127 14
        s donmus 111 14
        s cankirik 134 14
        s karyigin 142 14
        s sutun 130 24
        s bayrak 143 31
        s donmus 133 24
        s sutun 154 34
        s bayrak 147 52
        s bank 144 34
        s cankirik 159 42
        s cit 166 42
        s heykel 178 42
        s agac 187 42
        s karyigin 197 42
        s heykel 214 42 -1
        s cit 211 42
        s sutun 219 42
        s heykel 222 42
        s karyigin 160 14
        s donmus 167 14
        s karyigin 124 24
        mesale 103 18
        mesale 112 18
        mesale 122 18
        mesale 133 18
        mesale 146 18
        mesale 135 28
        mesale 152 38
        mesale 134 38
        mesale 140 46
        mesale 160 17
        mesale 172 24
        mesale 172 34
        mesale 221 46
        fener 15 14
        fener 31 14
        fener 69 14
        fener 99 14
        fener 130 14
        fener 168 42
        fener 176 42
        hac 36 14
        hac 92 14
        """,
        """
        boyut 200 64
        ad BATIK MANASTIR
        tema manastir
        carpan 185 138 240
        o 166 48 31 12
        i 166 48 31 12 2
        kapi 1 194 48 1 5.2
        sunak 0 187 48
        o 166 42 10 6
        i 166 42 10 6
        p 173 44 3
        p 169 47 4
        o 165 42 1 4
        kisayol 1 165 42 1
        o 152 42 13 4
        i 152 42 14 4
        o 108 48 58 11
        i 108 48 58 11 2
        o 140 46 8 2
        i 140 46 8 2
        d 140 46 8
        p 143 48 2
        o 122 46 7 2
        i 122 46 7 2
        d 122 46 7
        dusman zipkinci 134 48
        dusman dipteki 158 48
        dusman rahip 115 48
        dusman buzSov 130 48
        o 102 28 6 31
        i 102 28 6 31
        p 102 30 3
        p 105 33 3
        p 102 36 3
        p 105 39 3
        p 102 42 3
        p 105 45 3
        o 50 28 102 11
        i 50 28 102 11 1
        o 146 28 6 18
        i 146 28 6 18
        p 146 30 3
        p 149 33 3
        p 146 36 3
        p 149 39 3
        o 126 26 9 2
        i 126 26 9 2
        d 126 26 9
        p 129 28 3
        dusman canTas 120 28
        dusman rahip 142 28
        sandik 1 137 28 iksir
        arena 1 64 98 28 39 : rahip@70,28 buzSov@78,28 | canTas@72,28 dipteki@82,28 zipkinci@94,28 > tilsim:yankiTasi tas:1
        o 50 10 6 18
        i 50 10 6 18
        p 50 12 3
        p 53 15 3
        p 50 18 3
        p 53 21 3
        p 50 24 3
        o 56 10 50 11
        i 50 10 56 11 2
        o 62 8 9 2
        i 62 8 9 2
        d 62 8 9
        p 65 10 3
        o 80 8 6 2
        i 80 8 6 2
        d 80 8 6
        dusman dipteki 75 10
        seckin zipkinci emen 93 10 -1 tas:1 kul:220 : KARA ZIPKIN
        dusman agitci 72 17
        k 49 10 1 4 1
        o 38 10 11 6
        i 38 10 11 6
        sandik 2 41 10 tilsim:kanTasi tas:1
        sunak 1 100 10
        o 106 10 38 16
        i 106 10 38 16 2
        boss 1 108 142 10 25 : basrahip@132,10 > muhur:1 tas:2 puan:1
        o 144 10 12 8
        i 144 10 12 8
        kapi 2 152 10 1 0.3
        s vitray 180 51
        s sutun 178 48
        s mumlar 190 48
        s sira 183 48
        s sutun 163 48
        s sutun 150 48
        s vitray 156 51
        s sira 154 48
        s heykel 137 48
        s sutun 131 48
        s vitray 118 51
        s kitaplik 112 48
        s yosun 160 58
        s yosun 146 58
        s yosun 126 58
        s buhurdan 134 58
        s sutunkirik 170 42
        s canak 158 42
        s sutun 144 28
        s kitaplik 132 28
        s mumlar 124 28
        s sutun 112 28
        s heykel 110 28
        s vitray 82 31
        s sutun 74 28
        s sutun 90 28
        s yosun 68 38
        s buhurdan 82 38
        s yosun 96 38
        s sira 60 28
        s sutunkirik 57 28
        s kitaplik 58 10
        s sutun 60 10
        s vitray 76 13
        s sira 75 10
        s sutunkirik 90 10
        s yosun 66 20
        s yosun 84 20
        s mumlar 96 10
        s heykel 104 10
        s sutun 110 10
        s vitray 118 13
        s sutun 125 10
        s vitray 132 13
        s sutun 140 10
        s yosun 114 25
        s buhurdan 125 25
        s yosun 137 25
        s mumlar 149 10
        s kitaplik 45 10
        mesale 184 53
        mesale 172 53
        mesale 164 53
        mesale 142 53
        mesale 126 53
        mesale 110 53
        mesale 105 48
        mesale 105 36
        mesale 160 44
        mesale 148 38
        mesale 136 33
        mesale 116 33
        mesale 100 33
        mesale 72 33
        mesale 92 33
        mesale 54 24
        mesale 53 14
        mesale 70 15
        mesale 88 15
        mesale 112 16
        mesale 138 16
        mesale 147 14
        fener 181 48
        fener 160 48
        fener 138 48
        fener 109 48
        fener 118 28
        fener 62 28
        fener 74 10
        fener 88 10
        hac 101 48
        """,
        """
        boyut 242 66
        ad DARAĞACI UÇURUMU
        tema ucurum
        carpan 165 130 205
        o 3 30 30 36
        kapi 1 5 30 -1 0.4
        sunak 0 12 30
        b 20 30 13 1
        yazi 27 31 RÜZGAR ARKANDAN ESERKEN ATLA
        dusman ipteki 26 31
        o 33 0 37 66
        b 38 22 5 9
        b 47 22 4 11
        p 54 33 5
        b 62 22 5 9
        ruzgar 33 70 24 62 150
        dusman karga 45 40
        dusman karga 57 41
        o 70 30 30 36
        arena 1 72 98 30 46 : cellat@90,30 karga@84,40 | avci@94,30 cellat@80,30 ipteki@86,30 > tas:1 tilsim:ayKirigi
        o 100 30 10 36
        o 110 12 8 54
        p 110 14 3
        p 115 17 3
        p 110 20 3
        p 115 23 3
        p 110 26 3
        o 118 30 38 36
        b 126 30 5 3
        b 131 30 8 5
        dusman ipteki 122 30
        dusman avci 136 35
        dusman karga 144 42
        o 86 12 70 9
        i 86 12 24 9
        i 118 12 38 9 1
        dusman ipteki 103 12
        sandik 1 88 12 silah:tabut tas:2 kul:160
        o 124 10 7 2
        i 124 10 7 2
        d 124 10 7
        seckin cellat ofkeli 137 12 -1 tas:1 kul:240 : SOL EL
        dusman avci 148 12
        k 85 12 1 4 1
        o 76 12 9 6
        i 76 12 9 6
        sandik 2 79 12 tilsim:aclik tas:1
        o 150 12 6 18
        i 150 21 6 9
        p 150 14 3
        p 153 17 3
        p 150 20 3
        p 153 23 3
        p 150 26 3
        p 150 29 6
        o 156 0 30 66
        p 156 29 7
        p 166 29 7
        p 176 29 10
        ruzgar 156 186 22 62 -150
        dusman karga 162 39
        dusman karga 170 41
        dusman karga 178 39
        o 186 30 12 36
        sunak 1 192 30
        dusman avci 187 30
        o 198 30 32 36
        boss 1 200 228 30 50 : golge@220,30 > muhur:1 oz:kan puan:1
        o 230 30 9 9
        i 230 30 9 9
        kapi 2 235 30 1 8.1
        s daragaci 9 30
        s kayasivri 30 31
        s direk 17 30
        s bayrak 22 31
        s mezar1 15 30
        s iskelet 28 31
        s kopruucu 40 31
        s kopruucu 64 31
        s daragaci 75 30
        s bayrak 82 30
        s daragaci 95 30
        s kutuk 86 30
        s direk 101 30
        s kayasivri 105 30
        s bayrak 120 30
        s daragaci 135 35
        s kutuk 128 33
        s mezar1 142 30
        s mezar1 146 30
        s direk 154 30
        s iskelet 91 12
        s kafes 96 20
        s kutuk 101 12
        s iskelet 121 12
        s kafes 134 20
        s kayasivri 143 12
        s iskelet 146 12
        s kopruucu 157 30
        s kopruucu 184 30
        s bayrak 195 30
        s daragaci 202 30
        s kutuk 209 30
        s kayasivri 215 30
        s daragaci 226 30 -1
        s mezar1 222 30
        s iskelet 233 30
        s iskelet 82 12
        mesale 90 16
        mesale 107 16
        mesale 120 16
        mesale 136 16
        mesale 152 16
        mesale 153 26
        mesale 81 16
        mesale 233 34
        fener 19 30
        fener 41 31
        fener 71 30
        fener 103 30
        fener 119 30
        fener 149 30
        fener 188 30
        fener 197 30
        hac 32 31
        hac 139 30
        hac 144 30
        """,
        """
        boyut 238 76
        ad FIRTINA SIRTI
        tema ucurum
        carpan 190 140 245
        o 3 10 26 66
        kapi 1 5 10 -1 7.2
        sunak 0 12 10
        dusman yildirimci 23 10
        p 25 11 4
        o 29 14 14 62
        dusman avci 38 14
        p 39 15 4
        o 43 18 14 58
        dusman cellat 50 18
        o 57 10 12 66
        d 57 10 12
        p 60 19 3
        p 65 21 4
        ruzgar 43 70 16 60 110
        dusman karga 60 30
        o 69 24 28 52
        arena 1 71 95 24 40 : yildirimci@90,24 karga@82,34 karga@86,36 | cellat@88,24 cellat@76,24 > tas:1 tilsim:kemikZar
        o 97 0 30 76
        b 102 12 4 14
        b 111 12 4 17
        b 120 12 4 20
        ruzgar 97 127 20 70 -140
        dusman karga 107 38
        dusman karga 116 41
        o 127 24 27 8
        i 127 24 27 8 1
        p 124 24 3
        seckin yigin lanetli 142 24 -1 puan:1 kul:240 : KIRK KEMİK
        sandik 1 151 24 tilsim:golgePelerin tas:1
        o 127 34 52 42
        b 136 34 14 4
        b 138 38 10 4
        p 133 36 3
        p 134 39 4
        p 148 36 4
        dusman avci 143 42
        dusman buyucu 156 34
        arena 2 152 176 34 50 : cellat@170,34 avci@174,34 | yildirimci@172,34 cellat@160,34 karga@166,45 > tas:1 iksir
        k 153 24 1 4 1
        o 154 24 9 6
        i 154 24 9 6
        sandik 2 159 24 kul:200 tas:1
        o 179 34 10 42
        sunak 1 184 34
        o 189 34 40 42
        ruzgar 189 229 34 60 60
        boss 1 191 227 34 54 : atli@216,34 > muhur:1 puan:2
        o 229 34 7 9
        i 229 34 7 9
        kapi 2 232 34 1 0.4
        s mezar1 9 10
        s bayrak 17 10
        s kayasivri 26 10
        s kutuk 33 14
        s bayrak 41 14
        s iskelet 46 18
        s kayasivri 55 18
        s bayrak 73 24
        s kayasivri 80 24
        s daragaci 93 24
        s kutuk 85 24
        s iskelet 132 24
        s kafes 136 31
        s kayasivri 145 24
        s iskelet 157 24
        s bayrak 129 34
        s kutuk 147 38
        s bayrak 141 42
        s kayasivri 154 34
        s direk 163 34
        s mezar1 174 34
        s bayrak 181 34
        s mezar1 187 34
        s kayasivri 194 34
        s bayrak 203 34
        s kayasivri 224 34
        s bayrak 212 34
        s iskelet 219 34
        mesale 131 28
        mesale 148 28
        mesale 160 28
        mesale 231 38
        fener 15 10
        fener 31 14
        fener 54 18
        fener 70 24
        fener 96 24
        fener 130 34
        fener 150 34
        fener 178 34
        fener 189 34
        hac 20 10
        hac 36 14
        hac 158 34
        """,
        """
        boyut 224 62
        ad SARAY KAPISI
        tema saray
        carpan 215 150 300
        o 3 12 34 24
        kapi 1 5 12 -1 0.7
        sunak 0 12 12
        b 22 12 15 1
        b 24 13 13 1
        b 26 14 11 1
        b 28 15 9 1
        dusman muhafiz 33 16
        o 37 16 30 12
        i 37 16 30 12 2
        balta 43 28 10 150
        balta 57 28 10 140
        dusman muhafiz 52 16
        dusman sancaktar 58 16
        o 67 16 30 16
        i 67 16 30 16 1
        arena 1 69 95 16 30 : duellocu@90,16 | muhafiz@84,16 sancaktar@91,16 > tas:1 tilsim:ilkKan
        o 97 11 9 39
        i 97 11 9 39
        p 97 15 9
        p 102 18 4
        p 97 21 4
        p 102 24 4
        p 97 27 4
        p 102 30 4
        p 97 33 4
        p 102 36 4
        o 106 38 50 12
        i 106 38 50 12 2
        o 116 36 7 2
        i 116 36 7 2
        d 116 36 7
        o 134 36 9 2
        i 134 36 9 2
        d 134 36 9
        p 137 38 3
        balta 128 50 9 140
        dusman buyucu 131 38
        dusman muhafiz 126 38
        seckin muhafiz zirhli 149 38 -1 tas:1 kul:260 : SUSKUN NÖBET
        o 156 12 8 38
        i 156 12 8 38
        p 156 34 3
        p 161 31 3
        p 156 28 3
        p 161 25 3
        p 156 22 3
        p 161 19 3
        p 156 16 3
        sandik 1 153 38 silah:fener tas:2
        o 106 12 1 4
        kisayol 1 106 12 -1
        o 107 12 49 12
        i 106 12 50 12 1
        arena 2 112 142 12 24 : muhafiz@118,12 duellocu@124,12 | cirak@120,12 | sancaktar@118,12 muhafiz@138,12 > tas:1 tilsim:catlakCan
        k 96 11 1 4 1
        o 86 11 10 4
        i 86 11 10 4
        sandik 2 89 11 tas:2 kul:260
        o 164 12 11 9
        i 164 12 11 9
        sunak 1 169 12
        o 175 12 34 20
        i 175 12 34 20 2
        boss 1 177 207 12 30 : eskiCirak@198,12 > puan:2 tas:2
        o 209 12 12 9
        i 209 12 12 9
        kapi 2 217 12 1 10.1
        s sutun 18 12
        s heykel 9 12
        s vazo 15 12
        s heykel 35 16
        s sutun 39 16
        s sutun 50 16
        s sutun 64 16
        s vitray 54 19
        s vazo 60 16
        s perde 69 31
        s ayna 74 16
        s tablo 80 19
        s ayna 86 16
        s avize 82 31
        s perde 94 31
        s sutun 108 38
        s kitaplik 113 38
        s sutun 124 38
        s vitray 129 41
        s sutun 145 38
        s tablo 149 41
        s avize 131 49
        s avize 112 49
        s heykel 154 38
        s vazo 147 38
        s kitaplik 110 12
        s sutun 115 12
        s ayna 121 12
        s avize 127 23
        s ayna 133 12
        s sutun 139 12
        s kitaplik 146 12
        s vazo 151 12
        s perde 166 20
        s perde 173 20
        s heykel 178 12
        s sutun 184 12
        s vitray 188 15
        s avize 192 31
        s vitray 196 15
        s sutun 200 12
        s heykel 206 12 -1
        s vazo 212 12
        s vazo 92 11
        mesale 47 20
        mesale 61 20
        mesale 72 21
        mesale 92 21
        mesale 101 22
        mesale 101 34
        mesale 111 42
        mesale 126 42
        mesale 142 42
        mesale 160 40
        mesale 160 24
        mesale 113 16
        mesale 130 16
        mesale 148 16
        mesale 166 16
        mesale 182 17
        mesale 202 17
        mesale 214 16
        fener 20 12
        fener 38 16
        fener 66 16
        fener 107 38
        fener 144 38
        fener 144 12
        fener 109 12
        fener 172 12
        """,
        """
        boyut 269 50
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
        o 107 14 15 9
        i 107 14 15 9 2
        sunak 1 114 14
        o 122 14 34 17
        i 122 14 34 17 1
        p 124 18 7
        p 147 18 7
        p 135 21 8
        arena 3 124 154 14 30 : cellat@146,14 karga@136,24 karga@142,25 | avci@150,18 avci@127,18 cellat@138,14 > tas:1
        o 156 14 14 9
        i 156 14 14 9
        o 160 12 6 2
        i 160 12 6 2
        d 160 12 6
        balta 163 23 6 150
        o 170 14 36 19
        i 170 14 36 19 2
        dusman yansima 67 14
        arena 4 172 204 14 32 : cirak@196,14 | muhafiz@180,14 buyucu@198,14 duellocu@194,14 | yansima@180,14 cirak@198,14 > tilsim:olumYemini puan:2 tas:2
        o 206 14 18 9
        i 206 14 18 9 2
        sunak 2 213 14
        yazi 219 14 SON AYNA HEPSİNİ BİRDEN HATIRLAR
        o 224 14 36 19
        i 224 14 36 19 2
        boss 1 226 258 14 32 : ayna@242,14 > puan:2 tas:2
        o 260 14 8 9
        i 260 14 8 9 2
        kapi 2 265 14 1 11.1
        p 56 24 3
        o 56 27 4 14
        i 56 27 4 14
        o 60 34 30 7
        i 60 34 30 7 2
        sandik 1 86 34 tas:2 kul:300
        seckin duellocu emen 76 34 -1 puan:1 kul:280 : YARIM YÜZ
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
        s kitaplik 110 14
        s vazo 119 14
        s ayna 127 14
        s ayna 133 14
        s ayna 139 14
        s ayna 145 14
        s ayna 151 14
        s avize 130 30
        s avize 139 30
        s avize 148 30
        s sutun 157 14
        s sutun 168 14
        s heykel 174 14
        s vitray 180 17
        s sutun 184 14
        s vitray 188 17
        s sutun 192 14
        s vitray 196 17
        s heykel 203 14 -1
        s avize 184 32
        s avize 192 32
        s vazo 208 14
        s tablo 217 17
        s sutun 226 14
        s perde 228 32
        s vitray 233 17
        s vitray 251 17
        s perde 256 32
        s sutun 257 14
        s avize 235 32
        s avize 249 32
        s heykel 262 14 -1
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
        mesale 111 18
        mesale 118 18
        mesale 125 24
        mesale 153 24
        mesale 158 18
        mesale 173 20
        mesale 203 20
        mesale 209 18
        mesale 221 18
        mesale 230 20
        mesale 254 20
        mesale 263 18
        mesale 58 34
        mesale 72 38
        mesale 84 38
        fener 24 14
        fener 72 14
        fener 121 14
        fener 169 14
        fener 222 14
        """,
        """
        boyut 150 72
        ad ÖLÜMSÜZ TAHT
        tema saray
        carpan 260 165 400
        o 3 8 24 13
        i 3 8 24 13 2
        kapi 1 5 8 -1 10.2
        sunak 0 12 8
        o 27 8 40 13
        i 27 8 40 13 1
        b 34 8 33 2
        p 32 8 2
        b 44 10 23 2
        p 42 10 2
        b 54 12 13 2
        p 52 12 2
        dusman soytari 40 10
        dusman muhafiz 51 12
        dusman buyucu 63 14
        o 67 14 9 24
        i 67 14 9 24
        p 67 16 4
        p 72 19 4
        p 67 22 4
        p 72 25 4
        p 67 28 4
        p 72 31 4
        o 24 34 52 13
        i 24 34 52 13 2
        o 48 32 7 2
        i 48 32 7 2
        d 48 32 7
        balta 64 47 11 150
        balta 44 47 11 150
        dusman soytari 60 34
        seckin cirak ofkeli 40 34 1 tas:1 puan:1 : İLK ÇIRAK
        sandik 1 26 34 tas:3 kul:400
        o 24 34 7 24
        i 24 47 7 11
        p 24 36 3
        p 28 39 3
        p 24 42 3
        p 28 45 3
        p 24 48 3
        o 24 50 34 11
        i 24 50 34 11 1
        dusman duellocu 40 50
        dusman muhafiz 46 50
        sunak 1 54 50
        o 58 50 52 20
        boss 1 62 106 50 68 : kral@94,50 > puan:3 tas:3
        o 110 50 14 10
        i 110 50 14 10 2
        kapi 2 119 50 1 99.1
        s heykel 9 8
        s sutun 17 8
        s sutun 24 8
        s vitray 31 11
        s avize 40 20
        s heykel 48 12
        s sutun 57 14
        s vitray 61 17
        s ayna 65 14
        s perde 68 37
        s perde 74 37
        s sutun 58 34
        s kitaplik 52 34
        s ayna 44 34
        s sutun 36 34
        s tablo 32 37
        s avize 40 46
        s vitray 33 53
        s sutun 37 50
        s vazo 43 50
        s kitaplik 49 50
        s perde 58 69
        s sutun 64 50
        s sutun 72 50
        s avize 78 69
        s taht 101 50
        s sutun 88 50
        s avize 92 69
        s sutun 105 50
        s perde 109 69
        s heykel 68 50
        s heykel 96 50 -1
        s heykel 113 50
        s vazo 116 50
        mesale 9 12
        mesale 20 12
        mesale 36 14
        mesale 52 17
        mesale 71 20
        mesale 71 30
        mesale 56 39
        mesale 40 39
        mesale 27 40
        mesale 27 54
        mesale 46 54
        mesale 66 56
        mesale 84 56
        mesale 104 56
        mesale 114 54
        fener 30 8
        fener 66 14
        fener 70 34
        fener 34 34
        fener 52 50
        fener 58 50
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
    ]
}
