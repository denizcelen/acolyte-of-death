import CoreHaptics

/// Vuruş titreşimleri: her sınıfın kendi deseni, önceden hazırlanmış.
final class Titrestirici {
    private var motor: CHHapticEngine?, desen: [Olay.Titresim: CHHapticPattern] = [:]
    init() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        func an(_ t: Double, _ g: Float, _ k: Float) -> CHHapticEvent { CHHapticEvent(eventType: .hapticTransient, parameters: [.init(parameterID: .hapticIntensity, value: g), .init(parameterID: .hapticSharpness, value: k)], relativeTime: t) }
        func surer(_ t: Double, _ s: Double, _ g: Float, _ k: Float) -> CHHapticEvent { CHHapticEvent(eventType: .hapticContinuous, parameters: [.init(parameterID: .hapticIntensity, value: g), .init(parameterID: .hapticSharpness, value: k), .init(parameterID: .decayTime, value: Float(s)), .init(parameterID: .sustained, value: 0)], relativeTime: t, duration: s) }
        let l: [(Olay.Titresim, [CHHapticEvent])] = [
            (.hafif, [an(0, 0.55, 0.85)]),
            (.orta, [an(0, 0.85, 0.55), surer(0.01, 0.06, 0.5, 0.3)]),
            (.guclu, [an(0, 1, 0.4), surer(0.01, 0.16, 0.9, 0.15)]),
            (.cift, [an(0, 1, 0.9), an(0.055, 0.9, 0.6), surer(0.06, 0.08, 0.5, 0.3)]),
            (.cinlama, [an(0, 1, 1), surer(0.01, 0.5, 0.65, 0.75)]),
            (.son, [an(0.1, 1, 0.25), surer(0.11, 0.42, 1, 0.1)]),
        ]
        for (t, e) in l { desen[t] = try? CHHapticPattern(events: e, parameters: []) }
        motor = try? CHHapticEngine(); motor?.playsHapticsOnly = true; motor?.isAutoShutdownEnabled = false
        motor?.resetHandler = { [weak self] in DispatchQueue.main.async { self?.baslat() } }
        baslat()
    }
    func baslat() { try? motor?.start() }
    func cal(_ t: Olay.Titresim, yuzde: Int) {
        guard yuzde > 0, let m = motor, let d = desen[t], let c = try? m.makePlayer(with: d) else { return }
        if yuzde != 100 { try? c.sendParameters([CHHapticDynamicParameter(parameterID: .hapticIntensityControl, value: min(1, Float(yuzde) / 100), relativeTime: 0)], atTime: CHHapticTimeImmediate) }
        try? c.start(atTime: CHHapticTimeImmediate)
    }
}
