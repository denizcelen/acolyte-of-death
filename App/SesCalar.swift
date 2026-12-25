import AVFoundation

/// Önceden yüklenmiş kısa sesler, sabit kanal havuzu, iki katmanlı müzik ve bölge ortam sesi. Telefonun müziğini kesmez, sessiz düğmesine uyar.
final class SesCalar {
    private let motor = AVAudioEngine(), karisim = AVAudioMixerNode(), toplam = AVAudioMixerNode(), muzikKaris = AVAudioMixerNode(), hiz = AVAudioUnitVarispeed()
    private let sinir = AVAudioUnitEffect(audioComponentDescription: AudioComponentDescription(componentType: kAudioUnitType_Effect, componentSubType: kAudioUnitSubType_PeakLimiter, componentManufacturer: kAudioUnitManufacturer_Apple, componentFlags: 0, componentFlagsMask: 0))
    private struct Kanal { let c: AVAudioPlayerNode, h: AVAudioUnitVarispeed }
    private var kanal: [Kanal] = [], sira = 0, tampon: [String: AVAudioPCMBuffer] = [:], sus = 0, hazir = false, istendi = false
    /// Karışım dengesi: kulakta öne çıkması gereken imzalar tam, ayrıntılar kısık. Burada olmayan 0,8
    private static let duzey: [String: Float] = ["temas": 0.75, "temas_agir": 0.95, "bas": 1, "can": 1, "crit": 0.7, "son_vurus": 1, "savur": 0.55, "savur_orta": 0.6, "savur_agir": 0.7, "adim": 0.35, "adim_kar": 0.38, "adim_su": 0.36, "adim_tahta": 0.32, "adim_tas": 0.34, "kon": 0.5, "parilti": 0.5, "uyari_karsila": 0.75, "uyari_kac": 0.7, "uyari_zipla": 0.75, "cinlama": 0.45, "yer_vur": 0.8, "denge_kir": 0.9,
        "kul": 0.45, "tak": 0.45, "menu": 0.7, "geri": 0.7, "bos": 0.7, "kukre": 0.95, "boss_bitti": 1, "oldun": 0.95, "seviye": 0.85, "odul_buyuk": 0.85, "kan_patla": 0.7, "patlama": 0.85, "can_halka": 0.7, "simsek": 0.8, "yan": 0.55, "kana": 0.55, "don": 0.7, "cark": 0.6]
    /// Eldeki tek parça bölgeye göre başka hızda (perdede) çalar; boss'ta iki katman birden açılır
    private static let bolgeHiz: [String: Float] = ["giris": 0.8409, "siginak": 0.9439, "mezarlik": 1, "mahzen": 0.8909, "ocak": 1.0595, "avlu": 0.9439, "manastir": 0.8409, "ucurum": 1.1225, "saray": 0.8909, "boss1": 1.1225, "boss2": 1.0595]
    private var muzik: [(c: AVAudioPlayerNode, b: AVAudioPCMBuffer)] = [], muzikDuzey: [Float] = [0, 0]
    private let ortamC = AVAudioPlayerNode(); private var ortamAd: String? = nil, ortamDuzey: Float = 0, ortamVar = false
    init() {
        let s = AVAudioSession.sharedInstance()
        try? s.setCategory(.ambient, options: .mixWithOthers); try? s.setPreferredIOBufferDuration(0.005)
        // dosyalar arka planda açılır: açılış ekranı ses yüzünden beklemez
        DispatchQueue.global(qos: .userInitiated).async {
            var t: [String: AVAudioPCMBuffer] = [:]
            for u in Bundle.main.urls(forResourcesWithExtension: "wav", subdirectory: nil) ?? [] {
                if let f = try? AVAudioFile(forReading: u), let b = AVAudioPCMBuffer(pcmFormat: f.processingFormat, frameCapacity: AVAudioFrameCount(f.length)), (try? f.read(into: b)) != nil { t[u.deletingPathExtension().lastPathComponent] = b }
            }
            DispatchQueue.main.async { self.kur(t) }
        }
    }
    private func kur(_ t: [String: AVAudioPCMBuffer]) {
        tampon = t
        for n in [karisim, toplam, muzikKaris, hiz, sinir] as [AVAudioNode] { motor.attach(n) }
        guard let bicim = tampon["menu_0"]?.format else { return }
        for _ in 0..<20 {
            let k = Kanal(c: AVAudioPlayerNode(), h: AVAudioUnitVarispeed()); motor.attach(k.c); motor.attach(k.h)
            motor.connect(k.c, to: k.h, format: bicim); motor.connect(k.h, to: karisim, format: bicim); kanal.append(k)
        }
        // müzik: sakin + dövüş katmanı aynı anda döner, yalnız ses düzeyleri değişir
        for ad in ["bolge1_sakin", "bolge1_dovus"] {
            guard let b = tampon.removeValue(forKey: ad) else { continue }
            let c = AVAudioPlayerNode(); motor.attach(c); motor.connect(c, to: muzikKaris, format: b.format); c.volume = 0; muzik.append((c, b))
        }
        if let b = muzik.first?.b.format { motor.connect(muzikKaris, to: hiz, format: b); motor.connect(hiz, to: toplam, format: b) }
        if let b = tampon.first(where: { $0.key.hasPrefix("ortam_") })?.value.format { motor.attach(ortamC); motor.connect(ortamC, to: toplam, format: b); ortamC.volume = 0; ortamVar = true }
        motor.connect(karisim, to: toplam, format: nil); motor.connect(toplam, to: sinir, format: nil); motor.connect(sinir, to: motor.mainMixerNode, format: nil); motor.mainMixerNode.outputVolume = 0.8
        let n = NotificationCenter.default
        n.addObserver(forName: .AVAudioEngineConfigurationChange, object: motor, queue: .main) { [weak self] _ in self?.hazir = false; self?.baslat() }
        n.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] b in
            if (b.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt) == AVAudioSession.InterruptionType.ended.rawValue { self?.baslat() } else { self?.hazir = false }
        }
        if istendi { baslat() }
    }
    func baslat() {
        istendi = true
        guard !kanal.isEmpty, !hazir || !motor.isRunning else { return }
        try? AVAudioSession.sharedInstance().setActive(true)
        guard (try? motor.start()) != nil else { return }
        for k in kanal { k.c.play() }; hazir = true; ortamAd = nil; AcilisIzi.yaz("ses açık")
        let an = AVAudioTime(hostTime: mach_absolute_time() + AVAudioTime.hostTime(forSeconds: 0.1)); for m in muzik { m.c.stop(); m.c.scheduleBuffer(m.b, at: nil, options: .loops); m.c.play(at: an) }      // iki katman aynı anda başlar
    }
    func durdur() { istendi = false; hazir = false; motor.pause() }
    /// Her benzetim adımında: kısma süresi, müzik katmanları (dövüş ~0,5 sn'de açılır, ~2 sn'de çekilir), bölge değişince yumuşak geçiş
    func kare(muzik yuzde: Int, etki: Int, parca: (String, String?), dovus: Bool, ortam: String?, kisik: Bool) {
        if sus > 0 { sus -= 1; if sus == 0 { karisim.outputVolume = 1 } }
        guard hazir else { return }
        let bolge = String(parca.0.split(separator: "_")[0]), h = Self.bolgeHiz[bolge] ?? 1, degisiyor = abs(hiz.rate - h) > 0.001
        let kis: Float = (kisik ? 0.4 : 1) * (sus > 0 ? 0.15 : 1), ana = Float(yuzde) / 100 * kis
        for (i, m) in muzik.enumerated() {
            let hedef: Float = degisiyor ? 0 : (i == 0 ? ana * 0.5 : (dovus && parca.1 != nil || bolge.hasPrefix("boss") ? ana * 0.55 : 0)), fark = hedef - muzikDuzey[i]
            muzikDuzey[i] += fark * (sus > 0 ? 0.5 : (degisiyor ? 0.12 : (fark > 0 ? 0.09 : 0.025))); m.c.volume = muzikDuzey[i]
        }
        if degisiyor, muzikDuzey.allSatisfy({ $0 < 0.02 }) { hiz.rate = h }
        // ortam: rüzgâr, damla, kor çıtırtısı… bölgenin kendi döngüsü
        guard ortamVar else { return }
        let ad = ortam ?? "", hedef: Float = ortamAd == ad && !ad.isEmpty ? Float(etki) / 100 * 0.55 * kis : 0
        ortamDuzey += (hedef - ortamDuzey) * 0.05; ortamC.volume = ortamDuzey
        if ortamAd != ad, ortamDuzey < 0.02 { ortamAd = ad; ortamC.stop(); if let b = tampon[ad + "_0"] { ortamC.scheduleBuffer(b, at: nil, options: .loops); ortamC.play() } }
    }
    func cal(_ o: Olay, ana: Int) {
        guard hazir, motor.isRunning, ana > 0 else { return }
        if o.ses == "_sus" { sus = o.siddet; karisim.outputVolume = 0.12; return }      // son vuruştan önceki sessizlik
        guard let b = tampon["\(o.ses)_\(o.cesit)"] ?? tampon["\(o.ses)_0"] else { return }
        let k = kanal[sira]; sira = (sira + 1) % kanal.count
        k.h.rate = Float(o.perde) / 100; k.c.volume = min(1, (Self.duzey[o.ses] ?? 0.8) * Float(o.siddet) / 100 * Float(ana) / 100); k.c.pan = Float(o.x) / 160
        k.c.scheduleBuffer(b, at: nil, options: .interrupts)
    }
}
