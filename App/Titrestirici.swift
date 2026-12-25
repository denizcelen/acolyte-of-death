import CoreHaptics
import GameController

/// Vuruş titreşimleri: her sınıfın kendi deseni, önceden hazırlanmış. Kolla oynarken kol titrer.
final class Titrestirici {
    private var telefon: CHHapticEngine?, kol: CHHapticEngine?, desen: [Olay.Titresim: CHHapticPattern] = [:], kolDesen: [Olay.Titresim: CHHapticPattern] = [:]
    init() {
        func an(_ t: Double, _ g: Float, _ k: Float) -> CHHapticEvent { CHHapticEvent(eventType: .hapticTransient, parameters: [.init(parameterID: .hapticIntensity, value: g), .init(parameterID: .hapticSharpness, value: k)], relativeTime: t) }
        func surer(_ t: Double, _ s: Double, _ g: Float, _ k: Float) -> CHHapticEvent { CHHapticEvent(eventType: .hapticContinuous, parameters: [.init(parameterID: .hapticIntensity, value: g), .init(parameterID: .hapticSharpness, value: k), .init(parameterID: .decayTime, value: Float(s)), .init(parameterID: .sustained, value: 0)], relativeTime: t, duration: s) }
        func duz(_ t: Double, _ s: Double, _ g: Float, _ k: Float) -> CHHapticEvent { CHHapticEvent(eventType: .hapticContinuous, parameters: [.init(parameterID: .hapticIntensity, value: g), .init(parameterID: .hapticSharpness, value: k)], relativeTime: t, duration: s) }
        let l: [(Olay.Titresim, [CHHapticEvent])] = [
            (.hafif, [an(0, 0.55, 0.85)]),
            (.orta, [an(0, 0.85, 0.55), surer(0.01, 0.06, 0.5, 0.3)]),
            (.guclu, [an(0, 1, 0.4), surer(0.01, 0.16, 0.9, 0.15)]),
            (.cift, [an(0, 1, 0.9), an(0.055, 0.9, 0.6), surer(0.06, 0.08, 0.5, 0.3)]),
            (.cinlama, [an(0, 1, 1), surer(0.01, 0.5, 0.65, 0.75)]),
            (.son, [an(0.1, 1, 0.25), surer(0.11, 0.42, 1, 0.1)]),
        ]
        // kolun motorları daha yavaş kalkar: kısa vuruş yerine düz, süreli titreşim
        let k: [(Olay.Titresim, [CHHapticEvent])] = [
            (.hafif, [duz(0, 0.05, 0.35, 0.8)]), (.orta, [duz(0, 0.09, 0.6, 0.5)]), (.guclu, [duz(0, 0.18, 1, 0.3)]),
            (.cift, [duz(0, 0.05, 0.8, 0.8), duz(0.09, 0.07, 0.6, 0.4)]), (.cinlama, [duz(0, 0.16, 0.8, 1)]), (.son, [duz(0.1, 0.4, 1, 0.15)]),
        ]
        for (t, e) in l { desen[t] = try? CHHapticPattern(events: e, parameters: []) }; for (t, e) in k { kolDesen[t] = try? CHHapticPattern(events: e, parameters: []) }
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        telefon = try? CHHapticEngine(); telefon?.playsHapticsOnly = true; telefon?.isAutoShutdownEnabled = false
        telefon?.resetHandler = { [weak self] in DispatchQueue.main.async { self?.baslat() } }
        baslat()
    }
    func baslat() { try? telefon?.start(); try? kol?.start() }
    func kolBagla(_ k: GCController?) {
        kol?.stop(); kol = k?.haptics?.createEngine(withLocality: .default); kol?.isAutoShutdownEnabled = false
        kol?.resetHandler = { [weak self] in DispatchQueue.main.async { try? self?.kol?.start() } }
        try? kol?.start()
    }
    func cal(_ t: Olay.Titresim, yuzde: Int, koldan: Bool) {
        let kolda = koldan && kol != nil
        guard yuzde > 0, let m = kolda ? kol : telefon, let d = (kolda ? kolDesen : desen)[t], let c = try? m.makePlayer(with: d) else { return }
        if yuzde != 100 { try? c.sendParameters([CHHapticDynamicParameter(parameterID: .hapticIntensityControl, value: min(1, Float(yuzde) / 100), relativeTime: 0)], atTime: CHHapticTimeImmediate) }
        try? c.start(atTime: CHHapticTimeImmediate)
    }
}
