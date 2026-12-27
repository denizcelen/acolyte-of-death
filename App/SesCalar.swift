import AVFoundation

/// Önceden yüklenmiş kısa sesler, sabit kanal havuzu, iki katmanlı müzik ve bölge ortam sesi. Telefonun müziğini kesmez, sessiz düğmesine uyar.
final class SesCalar {
    private let motor = AVAudioEngine(), karisim = AVAudioMixerNode(), toplam = AVAudioMixerNode(), muzikKaris = AVAudioMixerNode(), hiz = AVAudioUnitVarispeed()
    private let sinir = AVAudioUnitEffect(audioComponentDescription: AudioComponentDescription(componentType: kAudioUnitType_Effect, componentSubType: kAudioUnitSubType_PeakLimiter, componentManufacturer: kAudioUnitManufacturer_Apple, componentFlags: 0, componentFlagsMask: 0))
    private struct Kanal { let c: AVAudioPlayerNode, h: AVAudioUnitVarispeed }
    private var kanal: [Kanal] = [], sira = 0, tampon: [String: AVAudioPCMBuffer] = [:], hazir = false, istendi = false
    private var denge = SesDengesi()      // sayılar Cekirdek/Arayuz/SesDengesi.swift'te: Android ile ortak
    private var muzik: [(c: AVAudioPlayerNode, b: AVAudioPCMBuffer)] = []
    private let ortamC = AVAudioPlayerNode(); private var ortamVar = false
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
        motor.connect(karisim, to: toplam, format: nil); motor.connect(toplam, to: sinir, format: nil); motor.connect(sinir, to: motor.mainMixerNode, format: nil); motor.mainMixerNode.outputVolume = SesDengesi.toplam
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
        for k in kanal { k.c.play() }; hazir = true; denge.basla(); AcilisIzi.yaz("ses açık")
        let an = AVAudioTime(hostTime: mach_absolute_time() + AVAudioTime.hostTime(forSeconds: 0.1)); for m in muzik { m.c.stop(); m.c.scheduleBuffer(m.b, at: nil, options: .loops); m.c.play(at: an) }      // iki katman aynı anda başlar
    }
    func durdur() { istendi = false; hazir = false; motor.pause() }
    /// Her benzetim adımında: ne kadar açılacağını SesDengesi söyler
    func kare(muzik yuzde: Int, etki: Int, parca: (String, String?), dovus: Bool, ortam: String?, kisik: Bool) {
        if denge.susAdim() { karisim.outputVolume = 1 }
        guard hazir else { return }
        let yeni = denge.kare(muzik: yuzde, etki: etki, parca: parca, dovus: dovus, ortam: ortam, kisik: kisik)
        for (i, m) in muzik.enumerated() { m.c.volume = denge.muzik[i] }
        if hiz.rate != denge.hiz { hiz.rate = denge.hiz }
        guard ortamVar else { return }
        ortamC.volume = denge.ortam
        if yeni { ortamC.stop(); if let ad = denge.ortamAd, let b = tampon[ad + "_0"] { ortamC.scheduleBuffer(b, at: nil, options: .loops); ortamC.play() } }
    }
    func cal(_ o: Olay, ana: Int) {
        guard hazir, motor.isRunning, ana > 0 else { return }
        if o.ses == "_sus" { denge.sustur(o.siddet); karisim.outputVolume = SesDengesi.susDuzey; return }      // son vuruştan önceki sessizlik
        guard let b = tampon["\(o.ses)_\(o.cesit)"] ?? tampon["\(o.ses)_0"] else { return }
        let k = kanal[sira]; sira = (sira + 1) % kanal.count
        k.h.rate = Float(o.perde) / 100; k.c.volume = SesDengesi.etki(o, ana: ana); k.c.pan = Float(o.x) / 160
        k.c.scheduleBuffer(b, at: nil, options: .interrupts)
    }
}
