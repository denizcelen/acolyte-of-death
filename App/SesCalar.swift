import AVFoundation

/// Önceden yüklenmiş kısa sesler, sabit kanal havuzu. Telefonun müziğini kesmez, sessiz düğmesine uyar.
final class SesCalar {
    private let motor = AVAudioEngine(), karisim = AVAudioMixerNode()
    private let sinir = AVAudioUnitEffect(audioComponentDescription: AudioComponentDescription(componentType: kAudioUnitType_Effect, componentSubType: kAudioUnitSubType_PeakLimiter, componentManufacturer: kAudioUnitManufacturer_Apple, componentFlags: 0, componentFlagsMask: 0))
    private struct Kanal { let c: AVAudioPlayerNode, h: AVAudioUnitVarispeed }
    private var kanal: [Kanal] = [], sira = 0, tampon: [String: AVAudioPCMBuffer] = [:], sus = 0, hazir = false
    /// Karışım dengesi: kulakta öne çıkması gereken imzalar tam, ayrıntılar kısık
    private static let duzey: [String: Float] = ["temas": 0.75, "temas_agir": 0.95, "bas": 1, "can": 1, "crit": 0.7, "son_vurus": 1, "savur": 0.55, "savur_orta": 0.6, "savur_agir": 0.7, "adim": 0.35, "kon": 0.5, "parilti": 0.5, "uyari_karsila": 0.75, "uyari_kac": 0.8, "uyari_zipla": 0.75, "cinlama": 0.45, "yer_vur": 0.8, "denge_kir": 0.9]
    init() {
        let s = AVAudioSession.sharedInstance()
        try? s.setCategory(.ambient, options: .mixWithOthers); try? s.setPreferredIOBufferDuration(0.005)
        for u in Bundle.main.urls(forResourcesWithExtension: "wav", subdirectory: nil) ?? [] {
            if let f = try? AVAudioFile(forReading: u), let b = AVAudioPCMBuffer(pcmFormat: f.processingFormat, frameCapacity: AVAudioFrameCount(f.length)), (try? f.read(into: b)) != nil { tampon[u.deletingPathExtension().lastPathComponent] = b }
        }
        motor.attach(karisim); motor.attach(sinir)
        guard let bicim = tampon.values.first?.format else { return }
        for _ in 0..<18 {
            let k = Kanal(c: AVAudioPlayerNode(), h: AVAudioUnitVarispeed()); motor.attach(k.c); motor.attach(k.h)
            motor.connect(k.c, to: k.h, format: bicim); motor.connect(k.h, to: karisim, format: bicim); kanal.append(k)
        }
        motor.connect(karisim, to: sinir, format: nil); motor.connect(sinir, to: motor.mainMixerNode, format: nil); motor.mainMixerNode.outputVolume = 0.8
        let n = NotificationCenter.default
        n.addObserver(forName: .AVAudioEngineConfigurationChange, object: motor, queue: .main) { [weak self] _ in self?.hazir = false; self?.baslat() }
        n.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] b in
            if (b.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt) == AVAudioSession.InterruptionType.ended.rawValue { self?.baslat() } else { self?.hazir = false }
        }
    }
    func baslat() {
        guard !kanal.isEmpty, !hazir || !motor.isRunning else { return }
        try? AVAudioSession.sharedInstance().setActive(true)
        guard (try? motor.start()) != nil else { return }
        for k in kanal { k.c.play() }; hazir = true
    }
    func durdur() { hazir = false; motor.pause() }
    func kare() { if sus > 0 { sus -= 1; if sus == 0 { karisim.outputVolume = 1 } } }
    func cal(_ o: Olay, ana: Int) {
        guard hazir, motor.isRunning, ana > 0 else { return }
        if o.ses == "_sus" { sus = o.siddet; karisim.outputVolume = 0.12; return }      // son vuruştan önceki sessizlik
        guard let b = tampon["\(o.ses)_\(o.cesit)"] ?? tampon["\(o.ses)_0"] else { return }
        let k = kanal[sira]; sira = (sira + 1) % kanal.count
        k.h.rate = Float(o.perde) / 100; k.c.volume = min(1, (Self.duzey[o.ses] ?? 0.8) * Float(o.siddet) / 100 * Float(ana) / 100); k.c.pan = Float(o.x) / 160
        k.c.scheduleBuffer(b, at: nil, options: .interrupts)
    }
}
