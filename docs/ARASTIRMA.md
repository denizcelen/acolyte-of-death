# 🔎 Araştırma notu (24 Ara 2026, Fletcher)
**Dürüst sınır:** kaynak siteler araştırma makinesinden açılamadı; aşağıdakiler arama motorunun sayfalardan çıkardığı özetlerdir, sayfaların tamamı okunmadı. İstisna: GitHub ücretleri resmi belge deposundan okundu, piksel yöntemi ve Mac süreleri burada ölçüldü. Kaynağı olmayan her sayı `DOVUS.md`'de başlangıç tahminidir.

| Bulgu | Tasarıma etkisi | Kaynak | Güç |
|---|---|---|---|
| Dead Cells vuruş hissini dövüş oyunlarından aldı: parçacık, kare dondurma, yavaşlatma | His katmanı, kare tabanlı hareket verisi | [Game Developer](https://www.gamedeveloper.com/design/designing-each-of-the-50-weapons-in-i-dead-cells-i-to-feel-distinctive) | 🟢 yapımcı sözü |
| "2 saniye" silah dengesi: normal ~2 sn, uzak/güvenli ~4 sn, yakın/riskli ~1 sn | Silah tablosu | [PlayStation LifeStyle](https://www.playstationlifestyle.net/2018/08/17/dead-cells-weapons-were-balanced-by-a-2-second-rule/) | 🟢 |
| God of War: iptal pencereleri isabetten önce/sonra tanımlı, düğme isabet sonrasına kadar saklanır; temel saldırıların çoğu her an iptal edilir | İptal sırası | [Game Developer](https://www.gamedeveloper.com/pc/combat-canceled-i-god-of-war-i-action-game-design) | 🟢 eski (2008) |
| Girdi saklama tipik 80–150 ms, başka kaynakta 150–200; fazlası tutuk hissettiriyor | 150 ms | [kindatechnical](https://kindatechnical.com/game-development/input-buffering-coyote-time-and-game-feel.html), [GitHub notu](https://github.com/raduacg/game-mechanics-optimizations/blob/main/72_input_buffering.md), [oyuncu şikâyeti](https://forum.norestforthewicked.com/t/input-buffering-combat-queueing-feels-too-unresponsive-in-dynamic-situations/16313) | 🟡 |
| Sekiro karşılama penceresi ~200 ms (12 kare), oyun dosyasından ölçülmüş | Karşılama penceresi | [Nexus](https://www.nexusmods.com/stellarblade/articles/199) | 🟡 topluluk ölçümü |
| Görsel tepki ~250 ms; tehlikeli saldırının uyarısı daha uzun olmalı; "resmi doğru süre yok", oynatarak ayarla | Hazırlık ≥433 ms | [codingquests](https://codingquests.io/labs/attack-telegraphs), [gamedesignking](https://gamedesignking.com/tricks/enemy-telegraphs/) | 🟡 |
| Doom (2016): düşmanlar ortak havuzdan saldırı jetonu alır, bitince bırakır | Sıra jetonu | [geliştirici notu](https://serfofcinder.itch.io/archetype-portal-to-hell/devlog/738495/enemy-ai-tech-talk) | 🟡 |
| Dead Cells mobil: önceki oyunlarında oyuncuların %80'i yüzen çubuğu seçmiş; düğme yeri/boyu değişir; arayüz yukarı taşınmış; isteğe bağlı otomatik vuruş | Kontrol tablosu | [Automaton](https://automaton-media.com/articles/newsjp/20190508-91442/), [App Store](https://apps.apple.com/us/app/-/id1389752090) | 🟢 |
| Aynı oyunun yorumlarında: düğmeler kalabalık ve küçük, kaçan karşılama | Büyük ve taşınabilir düğme, geniş dokunma alanı | App Store yorumları | 🟡 |
| Telefonda övülen yakın örnekler: Grimvalor (dayanıklılık çubuğu yok, atılma zinciri), Bleak Sword, ScourgeBringer | Dayanıklılık çubuğu yok | [TouchArcade](https://toucharcade.com/games/grimvalor), [Bleak Sword](https://en.wikipedia.org/wiki/Bleak_Sword) | 🟡 |
| Çeşitlilik, düzenler farklı **oynandığında** gerçek; yalnız sayı farkı aldatıcı. Thymesia'da ağaç karşılamanın kendisini değiştiriyor | Ağaçta 36 düğümün hepsi davranış | [bugnet](https://bugnet.io/blog/how-to-design-build-diversity-in-an-rpg), [vulkk](https://vulkk.com/2022/08/21/thymesia-talent-tree-and-essential-talents-guide/) | 🟡 |
| Dead Cells görselleri: 3D model, küçük çözünürlük, kenar yumuşatmasız, hücre gölgeleme; aynı hareket başka modelde kullanılır; titreyen piksel sorunu kalmış | Görsel üretim yöntemi | [Game Developer](https://www.gamedeveloper.com/production/art-design-deep-dive-using-a-3d-pipeline-for-2d-animation-in-i-dead-cells-i-) | 🟢 + burada denendi |
| SpriteKit parçacığında `.nearest` etkisiz | Kendi parçacık havuzu | [Apple forumu](https://developer.apple.com/forums/thread/723144) | 🟡 tek kişi |
| GitHub ücretsiz plan: özel repoda ayda 12 $ hak, standart Mac 0,062 $/dk; açık repoda ücretsiz | Repo açık: derleme sınırsız | [ücret](https://docs.github.com/en/billing/reference/actions-runner-pricing), [hak](https://docs.github.com/en/billing/concepts/product-billing/github-actions) | 🟢 |
| Ücretsiz Apple hesabı: aynı anda en çok 3 yüklenmiş uygulama, imza 7 gün | Kimlik değişmez, tek uygulama | [Sideloadly](https://sideloadly.io/faq) | 🟡 |

## Neden yan görünüm (yukarıdan değil)
Telefonda sol parmak tek eksende hassas olur, vuruş yönü nettir, havaya kaldırma ve hava kombosu mümkün olur; her hareket tek yönde çizilir (yukarıdan bakışta 4–8 yön = 4–8 kat görsel). Deniz "yan tutulan" dedi: bu yatay ekrandır, yan görünüm Fletcher'ın seçimidir.

## Bulunamayan
Hades ve Hollow Knight kare verisi, dokunmatik karşılama için ölçülmüş pencere, SE 3 dokunma gecikmesi. Bunlar aşama 1'de Deniz'in telefonunda ayarlanır.
