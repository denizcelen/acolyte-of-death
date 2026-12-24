import SpriteKit
import UIKit

/// Dokunuşu çekirdeğin birimine çevirir (telefonda 1 birim = 3 fiziksel piksel).
final class OyunView: SKView {
    let yonetici: Yonetici
    private var sahne: Sahne?
    private var kimlik: [ObjectIdentifier: Int] = [:], sonKimlik = 0
    init(yonetici: Yonetici) {
        self.yonetici = yonetici
        super.init(frame: .zero)
        isMultipleTouchEnabled = true; isExclusiveTouch = true; ignoresSiblingOrder = true; preferredFramesPerSecond = 60
        backgroundColor = .black; shouldCullNonVisibleNodes = false
    }
    required init?(coder: NSCoder) { fatalError() }
    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > bounds.height, bounds.height > 0 else { return }
        let o = window?.windowScene?.screen.scale ?? traitCollection.displayScale
        if let s = sahne, s.gorunum == bounds.size { return }
        let s = Sahne(yonetici: yonetici, gorunum: bounds.size, olcek: o); sahne = s; presentScene(s)
    }
    private func yer(_ t: UITouch) -> (Int, Int) { let p = t.location(in: self), k = sahne?.birim ?? 1.5, a = sahne?.kaydir ?? .zero; return (Int(p.x / k - a.x), Int(p.y / k - a.y)) }
    override func touchesBegan(_ ts: Set<UITouch>, with e: UIEvent?) { for t in ts { sonKimlik += 1; kimlik[ObjectIdentifier(t)] = sonKimlik; let (x, y) = yer(t); yonetici.oyun.basla(sonKimlik, x, y) } }
    override func touchesMoved(_ ts: Set<UITouch>, with e: UIEvent?) { for t in ts { if let i = kimlik[ObjectIdentifier(t)] { let (x, y) = yer(t); yonetici.oyun.sur(i, x, y) } } }
    override func touchesEnded(_ ts: Set<UITouch>, with e: UIEvent?) { for t in ts { if let i = kimlik.removeValue(forKey: ObjectIdentifier(t)) { yonetici.oyun.bitir(i) } } }
    override func touchesCancelled(_ ts: Set<UITouch>, with e: UIEvent?) { touchesEnded(ts, with: e) }
}

/// Çizim listesini basar. Kural içermez.
final class Sahne: SKScene {
    let yonetici: Yonetici, gorunum: CGSize
    /// 1 çizim biriminin nokta karşılığı ve ortalama kayması (birim)
    let birim: CGFloat, kaydir: CGPoint
    private var spritelar: [SKSpriteNode] = [], kutular: [SKSpriteNode] = []
    private var son: TimeInterval = 0, birikim: TimeInterval = 0
    private let parlak = SKShader(source: "void main() { vec4 c = texture2D(u_texture, v_tex_coord); gl_FragColor = vec4(mix(c.rgb, vec3(0.977, 0.977, 0.941) * c.a, 0.55), c.a) * v_color_mix.a; }")
    private var olcer = Olcer()
    init(yonetici: Yonetici, gorunum: CGSize, olcek: CGFloat) {
        self.yonetici = yonetici; self.gorunum = gorunum
        let kat = max(1, (gorunum.height * olcek / CGFloat(EKRAN_Y)).rounded(.down))      // tam kat: piksel bozulmaz
        birim = kat / olcek
        let g = gorunum.width / birim, h = gorunum.height / birim
        kaydir = CGPoint(x: max(0, ((g - CGFloat(EKRAN_G)) / 2).rounded(.down)), y: ((h - CGFloat(EKRAN_Y)) / 2).rounded(.down))
        super.init(size: CGSize(width: g, height: h))
        scaleMode = .fill; anchorPoint = .zero; backgroundColor = UIColor(red: 0.05, green: 0.043, blue: 0.094, alpha: 1)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func update(_ simdi: TimeInterval) {
        let dt = son == 0 ? 1.0 / 60 : min(0.1, simdi - son); son = simdi
        birikim += dt
        // 60 Hz ekranda kare başına tam bir adım; ufak zaman oynaması adım kaçırtmaz
        var n = Int((birikim * 60 + 0.25).rounded(.down)); n = min(max(n, 0), 3); birikim -= Double(n) / 60; if birikim > 0.05 { birikim = 0 }
        let t0 = CACurrentMediaTime()
        for _ in 0..<n { yonetici.adim() }
        if n > 0 || son == 0 { bas(yonetici.oyun.ciz()) }
        if yonetici.olc { olcer.ekle(dt, CACurrentMediaTime() - t0, dugum: spritelar.count + kutular.count, benzetim: yonetici.adimNo) }
    }
    private func bas(_ l: [Cizim]) {
        var s = 0, k = 0
        let H = size.height - kaydir.y, X = kaydir.x
        for (z, c) in l.enumerated() {
            let n: SKSpriteNode
            if c.tur == .kutu {
                if k == kutular.count { let y = SKSpriteNode(color: .white, size: .zero); y.anchorPoint = .zero; addChild(y); kutular.append(y) }
                n = kutular[k]; k += 1
                n.color = UIColor(red: CGFloat(c.renk >> 16 & 255) / 255, green: CGFloat(c.renk >> 8 & 255) / 255, blue: CGFloat(c.renk & 255) / 255, alpha: 1)
                n.size = CGSize(width: c.g, height: c.h); n.position = CGPoint(x: X + CGFloat(c.x), y: H - CGFloat(c.y + c.h))
            } else {
                guard let g = Gorseller.tek.g[c.ad] else { continue }
                if s == spritelar.count { let y = SKSpriteNode(texture: g.doku); y.anchorPoint = .zero; addChild(y); spritelar.append(y) }
                n = spritelar[s]; s += 1
                var o: CGFloat = 1
                if c.g > 0, c.ad.hasPrefix("dugme_"), let v = Duzen.varsayilan[String(c.ad.dropFirst(6).dropLast(2))] { o = CGFloat(c.g) / CGFloat(v.r) }
                n.xScale = 1; if n.texture !== g.doku { n.texture = g.doku }
                n.size = CGSize(width: CGFloat(g.g) * o, height: CGFloat(g.h) * o)
                n.xScale = c.ters ? -1 : 1
                n.position = CGPoint(x: X + (c.ters ? CGFloat(c.x + g.px) : CGFloat(c.x) - CGFloat(g.px) * o), y: H - CGFloat(c.y) - CGFloat(g.h - g.py) * o)
                n.shader = c.parla ? parlak : nil
            }
            n.alpha = CGFloat(c.saydam) / 100; n.zPosition = CGFloat(z); n.isHidden = false
        }
        for i in s..<max(s, spritelar.count) { spritelar[i].isHidden = true }
        for i in k..<max(k, kutular.count) { kutular[i].isHidden = true }
    }
}

/// Görsel dizini: Kaynak/gorsel.txt + atlaslar
final class Gorseller {
    static let tek = Gorseller()
    struct G { var doku: SKTexture, g: Int, h: Int, px: Int, py: Int }
    private(set) var g: [String: G] = [:]
    private init() {
        guard let u = Bundle.main.url(forResource: "gorsel", withExtension: "txt"), let m = try? String(contentsOf: u, encoding: .utf8) else { fatalError("gorsel.txt yok") }
        var atlas: [String: (SKTexture, CGFloat, CGFloat)] = [:]
        for s in m.split(separator: "\n") {
            let q = s.split(separator: " ").map(String.init), v = q[2...7].compactMap(Int.init)
            if atlas[q[1]] == nil, let y = Bundle.main.path(forResource: q[1], ofType: "png"), let r = UIImage(contentsOfFile: y)?.cgImage { let t = SKTexture(cgImage: r); t.filteringMode = .nearest; atlas[q[1]] = (t, CGFloat(r.width), CGFloat(r.height)) }
            guard let (t, W, H) = atlas[q[1]] else { fatalError("atlas yok: \(q[1])") }
            let d = SKTexture(rect: CGRect(x: CGFloat(v[0]) / W, y: 1 - CGFloat(v[1] + v[3]) / H, width: CGFloat(v[2]) / W, height: CGFloat(v[3]) / H), in: t); d.filteringMode = .nearest
            g[q[0]] = G(doku: d, g: v[2], h: v[3], px: v[4], py: v[5])
            if q[0].hasPrefix("ha_"), let h = UInt32(q[0].dropFirst(3)) { Yazi.genislik[h] = v[2] }
        }
        SKTexture.preload(atlas.values.map(\.0)) {}
    }
}

/// Mac çekiminde kare hızı ve iş süresi ölçümü (Documents/olcum.txt)
struct Olcer {
    private var n = 0, uzun = 0, top = 0.0, is_ = 0.0, enIs = 0.0
    mutating func ekle(_ dt: Double, _ i: Double, dugum: Int, benzetim: Int) {
        n += 1; if n <= 30 { return }
        top += dt; is_ += i; enIs = max(enIs, i); if dt > 0.025 { uzun += 1 }
        if n % 60 == 0 { let k = Double(n - 30); try? String(format: "fps %.1f · uzun kare %d/%d · is ort %.2f ms en cok %.2f ms · dugum %d · benzetim %d\n", k / top, uzun, n - 30, is_ / k * 1000, enIs * 1000, dugum, benzetim).write(to: URL.documentsDirectory.appending(path: "olcum.txt"), atomically: true, encoding: .utf8) }
    }
}
