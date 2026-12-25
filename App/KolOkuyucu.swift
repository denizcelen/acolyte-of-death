import GameController

/// Bluetooth oyun kolu (Xbox düzeni): bağlanır bağlanmaz çalışır. Yalnız tuşların durumunu okur; ne yaptıkları Kol.swift'te yazar.
final class KolOkuyucu {
    private var kol: GCController?
    /// Kol bağlandı (kol) ya da ayrıldı (nil)
    var degisti: ((GCController?) -> Void)?
    private var kenar: Set<KolTus> = []      // iki kare arasında basılıp bırakılan tuş kaybolmaz
    func baslat() {
        let n = NotificationCenter.default
        n.addObserver(forName: .GCControllerDidConnect, object: nil, queue: .main) { [weak self] b in if let k = b.object as? GCController { self?.bagla(k) } }
        n.addObserver(forName: .GCControllerDidDisconnect, object: nil, queue: .main) { [weak self] b in
            guard let s = self, let k = b.object as? GCController, k === s.kol else { return }
            s.kol = nil; s.kenar = []; if let y = GCController.controllers().first(where: { $0 !== k && $0.extendedGamepad != nil }) { s.bagla(y) } else { s.degisti?(nil) }
        }
        if let k = GCController.controllers().first(where: { $0.extendedGamepad != nil }) { bagla(k) }
    }
    private func bagla(_ k: GCController) {
        guard let g = k.extendedGamepad, k !== kol else { return }
        kol = k; k.playerIndex = .index1; kenar = []
        // menü ve görünüm tuşları iPhone'un kendi hareketlerine gitmeden oyuna gelsin
        g.buttonMenu.preferredSystemGestureState = .disabled; g.buttonOptions?.preferredSystemGestureState = .disabled
        for (t, b) in tuslar(g) { b.pressedChangedHandler = { [weak self] _, _, basili in if basili { self?.kenar.insert(t) } } }
        degisti?(k)
    }
    private func tuslar(_ g: GCExtendedGamepad) -> [(KolTus, GCControllerButtonInput)] {
        var l: [(KolTus, GCControllerButtonInput)] = [(.a, g.buttonA), (.b, g.buttonB), (.x, g.buttonX), (.y, g.buttonY), (.lb, g.leftShoulder), (.rb, g.rightShoulder), (.lt, g.leftTrigger), (.rt, g.rightTrigger), (.menu, g.buttonMenu)]
        if let b = g.buttonOptions { l.append((.harita, b)) }; if let b = g.leftThumbstickButton { l.append((.l3, b)) }; if let b = g.rightThumbstickButton { l.append((.r3, b)) }
        return l
    }
    func oku() -> KolDurum? {
        guard let g = kol?.extendedGamepad else { return nil }
        func yuz(_ v: Float) -> Int { Int((v * 100).rounded()) }
        var d = KolDurum(); d.x = yuz(g.leftThumbstick.xAxis.value); d.y = yuz(g.leftThumbstick.yAxis.value)
        d.yx = g.dpad.right.isPressed ? 1 : (g.dpad.left.isPressed ? -1 : 0); d.yy = g.dpad.up.isPressed ? 1 : (g.dpad.down.isPressed ? -1 : 0)
        d.tus = kenar; kenar = []
        for (t, b) in tuslar(g) where b.isPressed || (t == .lt || t == .rt) && b.value > 0.3 { d.tus.insert(t) }
        return d
    }
}
