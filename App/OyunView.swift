import SpriteKit
import UIKit
import ImageIO

/// Her iPhone'da 250 satır görünür; uzun ekranda yalnız genişlik artar (445–544 birim).
/// Oyun birim başına tam `kat` pikselle çizilir (`perde`), sonra bütünüyle ekrana ölçeklenir: pikseller her boyda eşit kalır (SE'de 1 birim = 3 piksel, ölçekleme yok).
struct Olcu: Equatable {
    let birim: CGFloat, kat: CGFloat, alan: CGSize, kaydir: CGPoint, genislik: Int, perde: CGSize, olcek: CGFloat      // birim: 1 çizim biriminin nokta karşılığı · alan: birim · perde: çizilen yüzey, nokta
    init(_ b: CGSize, olcek e: CGFloat) {
        let k = min(b.height / CGFloat(EKRAN_Y), b.width / (CGFloat(Yerlesim.tasarim) - 0.4)), g = (b.width / k - 0.05).rounded(.up), h = (b.height / k - 0.05).rounded(.up)
        birim = k; kat = max(1, (k * e).rounded()); alan = CGSize(width: g, height: h)
        genislik = min(Yerlesim.enCok, max(Yerlesim.tasarim, Int(g)))
        kaydir = CGPoint(x: max(0, ((g - CGFloat(genislik)) / 2).rounded(.down)), y: max(0, ((h - CGFloat(EKRAN_Y)) / 2).rounded(.down)))
        perde = CGSize(width: (g * kat + 0.01) / e, height: (h * kat + 0.01) / e); olcek = k * e / kat      // pay: piksel sayısı aşağı yuvarlanmasın
    }
}

/// Oyun yüzeyi ve dokunuşlar: dokunuşu çekirdeğin birimine çevirir.
final class OyunView: UIView {
    let yonetici: Yonetici
    /// SpriteKit ekranın kendi katını kullanır, başka katı dinlemez: yüzey tam kat boyunda kurulur, dönüşümle ekrana oturur
    private let perde = SKView()
    private var sahne: Sahne?
    private var olcu = Olcu(CGSize(width: 667, height: 375), olcek: 2)
    /// İlk kare basılana kadar açılış renginde durur: boş SKView açık gri görünür
    private let ortu = UIView()
    private var kimlik: [ObjectIdentifier: Int] = [:], sonKimlik = 0
    init(yonetici: Yonetici) {
        self.yonetici = yonetici
        super.init(frame: .zero)
        isMultipleTouchEnabled = true; isExclusiveTouch = true; backgroundColor = .black; clipsToBounds = true
        perde.ignoresSiblingOrder = true; perde.preferredFramesPerSecond = 60; perde.shouldCullNonVisibleNodes = false
        perde.backgroundColor = .black; perde.isUserInteractionEnabled = false; perde.layer.anchorPoint = .zero; addSubview(perde)
        ortu.backgroundColor = UIColor(named: "Acilis"); ortu.isUserInteractionEnabled = false; addSubview(ortu)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func layoutSubviews() {
        super.layoutSubviews(); ortu.frame = bounds
        guard bounds.width > bounds.height, bounds.height > 0, let e = window?.windowScene?.screen.scale else { return }
        let y = Olcu(bounds.size, olcek: e), p = window?.safeAreaInsets ?? .zero
        KENAR = max(0, Int((max(p.left, p.right) / y.birim).rounded(.up)) - 8)      // göstergeler tasarımda kenardan zaten 8–9 birim içeride
        if sahne != nil, y == olcu { return }
        olcu = y; EKRAN_G = y.genislik; AcilisIzi.yaz("ölçü \(bounds.size) x\(e) · birim \(y.birim) kat \(y.kat) genişlik \(EKRAN_G) kenar \(KENAR) · perde \(y.perde) ölçek \(y.olcek)")
        perde.transform = .identity; perde.bounds = CGRect(origin: .zero, size: y.perde); perde.center = .zero; perde.transform = CGAffineTransform(scaleX: y.olcek, y: y.olcek)
        let s = Sahne(yonetici: yonetici, olcu: y); s.basildi = { [weak self] in self?.ac() }; sahne = s; perde.presentScene(s)
    }
    override func safeAreaInsetsDidChange() { super.safeAreaInsetsDidChange(); setNeedsLayout() }
    override func didMoveToWindow() { super.didMoveToWindow(); setNeedsLayout() }
    private func ac() {
        guard ortu.superview != nil else { return }
        AcilisIzi.yaz("ilk kare · yüzey \((perde.layer as? CAMetalLayer)?.drawableSize ?? .zero)")
        UIView.animate(withDuration: 0.2, animations: { self.ortu.alpha = 0 }, completion: { _ in self.ortu.removeFromSuperview() })
    }
    private func yer(_ t: UITouch) -> (Int, Int) { let p = t.location(in: self); return (Int((p.x / olcu.birim - olcu.kaydir.x).rounded(.down)), Int((p.y / olcu.birim - olcu.kaydir.y).rounded(.down))) }
    override func touchesBegan(_ ts: Set<UITouch>, with e: UIEvent?) { for t in ts { sonKimlik += 1; kimlik[ObjectIdentifier(t)] = sonKimlik; let (x, y) = yer(t); yonetici.oyun.basla(sonKimlik, x, y) } }
    override func touchesMoved(_ ts: Set<UITouch>, with e: UIEvent?) { for t in ts { if let i = kimlik[ObjectIdentifier(t)] { let (x, y) = yer(t); yonetici.oyun.sur(i, x, y) } } }
    override func touchesEnded(_ ts: Set<UITouch>, with e: UIEvent?) { for t in ts { if let i = kimlik.removeValue(forKey: ObjectIdentifier(t)) { yonetici.oyun.bitir(i) } } }
    override func touchesCancelled(_ ts: Set<UITouch>, with e: UIEvent?) { touchesEnded(ts, with: e) }
}

/// Çizim listesini basar. Kural içermez.
final class Sahne: SKScene {
    let yonetici: Yonetici, kaydir: CGPoint
    var basildi: (() -> Void)?, basilan = 0
    private var spritelar: [SKSpriteNode] = [], kutular: [SKSpriteNode] = []
    private var son: TimeInterval = 0, birikim: TimeInterval = 0
    private let parlak = SKShader(source: "void main() { vec4 c = texture2D(u_texture, v_tex_coord); gl_FragColor = vec4(mix(c.rgb, vec3(0.977, 0.977, 0.941) * c.a, 0.55), c.a) * v_color_mix.a; }")
    /// Görselin biçimi tek renkte: kenar ışığı. Renk düğümün kendi renginden gelir: her ışık renginde yeniden derlenmez
    private let siluet = SKShader(source: "void main() { gl_FragColor = v_color_mix * texture2D(u_texture, v_tex_coord).a; }")
    private var isinma: [SKSpriteNode] = []
    private var olcer = Olcer(), renkler: [UInt32: UIColor] = [:], donanim = ""
    init(yonetici: Yonetici, olcu: Olcu) {
        self.yonetici = yonetici; kaydir = olcu.kaydir
        super.init(size: olcu.alan)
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
        dunyaHazirla()
        if n > 0 || spritelar.isEmpty { bas(yonetici.oyun.ciz()) }
        if basildi != nil { if basilan == 0 { isit() }; basilan += 1; if basilan == 3 { basildi?(); basildi = nil; isinma.forEach { $0.removeFromParent() } } }      // iki kare ekrana gitti
        if yonetici.olc { olcer.ekle(dt, CACurrentMediaTime() - t0, dugum: spritelar.count + kutular.count, benzetim: yonetici.adimNo) }
    }
    /// Gölgelendiriciler açılış örtüsünün altında derlenir: ilk vuruşun parlaması kare düşürmesin
    private func isit() {
        for g in [parlak, siluet] { let n = SKSpriteNode(texture: spritelar.first?.texture, size: CGSize(width: 1, height: 1)); n.shader = g; n.alpha = 0.02; n.zPosition = -1; addChild(n); isinma.append(n) }
    }
    /// Yeni bölüm ya da yeni silah: gereken atlaslar karanlıkta yüklenir, eskiler bellekten düşer
    private func dunyaHazirla() {
        let o = yonetici.oyun, a = "\(o.w.sahne) \(o.tohum) \(o.kah.takili) \(o.w.o.silahlar)"; if a == donanim { return }; donanim = a
        if Gorseller.tek.hazirla(o.atlaslar) { removeAllChildren(); spritelar = []; kutular = []; AcilisIzi.yaz("atlas \(o.atlaslar.count)") }
    }
    private func renk(_ r: UInt32) -> UIColor {
        if let k = renkler[r] { return k }
        let k = UIColor(red: CGFloat(r >> 16 & 255) / 255, green: CGFloat(r >> 8 & 255) / 255, blue: CGFloat(r & 255) / 255, alpha: 1); renkler[r] = k; return k
    }
    private func bas(_ l: [Cizim]) {
        var s = 0, k = 0
        let H = size.height - kaydir.y, X = kaydir.x
        for (z, c) in l.enumerated() {
            let n: SKSpriteNode
            if c.tur == .kutu {
                guard c.g > 0, c.h > 0 else { continue }
                if k == kutular.count { let y = SKSpriteNode(color: .white, size: .zero); y.anchorPoint = .zero; addChild(y); kutular.append(y) }
                n = kutular[k]; k += 1
                n.color = renk(c.renk); n.size = CGSize(width: c.g, height: c.h); n.position = CGPoint(x: X + CGFloat(c.x), y: H - CGFloat(c.y + c.h))
            } else {
                guard let g = Gorseller.tek.al(c.ad) else { continue }
                if s == spritelar.count { let y = SKSpriteNode(texture: g.doku); y.anchorPoint = .zero; addChild(y); spritelar.append(y) }
                n = spritelar[s]; s += 1
                let o: CGFloat = c.g > 0 && g.px > 0 ? CGFloat(c.g) / CGFloat(g.px) : 1      // yalnız dokunma düğmeleri ölçeklenir: istenen yarıçap
                n.xScale = 1; if n.texture !== g.doku { n.texture = g.doku }
                n.size = CGSize(width: CGFloat(g.g) * o, height: CGFloat(g.h) * o)
                n.xScale = c.ters ? -1 : 1
                n.position = CGPoint(x: X + (c.ters ? CGFloat(c.x + g.px) : CGFloat(c.x) - CGFloat(g.px) * o), y: H - CGFloat(c.y) - CGFloat(g.h - g.py) * o)
                n.shader = c.siluet ? siluet : (c.parla ? parlak : nil)
                n.blendMode = c.ekle ? .add : .alpha      // ışık altındakine eklenir
                if c.siluet || c.tonGuc > 0 { n.color = renk(c.ton); n.colorBlendFactor = c.siluet ? 1 : CGFloat(c.tonGuc) / 100 } else { n.colorBlendFactor = 0 }
            }
            n.alpha = CGFloat(c.saydam) / 100; n.zPosition = CGFloat(z); n.isHidden = false
        }
        for i in s..<max(s, spritelar.count) { spritelar[i].isHidden = true }
        for i in k..<max(k, kutular.count) { kutular[i].isHidden = true }
    }
}

/// Görsel dizini: Kaynak/gorsel.txt + atlaslar. Atlas gerektiğinde yüklenir; bölüm değişince gerekmeyen atılır.
final class Gorseller {
    static let tek = Gorseller()
    struct G { let doku: SKTexture, g: Int, h: Int, px: Int, py: Int }
    private struct Yer { let atlas: String, x: Int, y: Int, g: Int, h: Int, px: Int, py: Int }
    private var yer: [String: Yer] = [:], atlas: [String: SKTexture] = [:], hazir: [String: G] = [:]
    private init() {
        guard let u = Bundle.main.url(forResource: "gorsel", withExtension: "txt"), let m = try? String(contentsOf: u, encoding: .utf8) else { fatalError("gorsel.txt yok") }
        for s in m.split(separator: "\n") {
            let q = s.split(separator: " ").map(String.init), v = q.dropFirst(2).compactMap(Int.init); guard v.count >= 6 else { continue }
            yer[q[0]] = Yer(atlas: q[1], x: v[0], y: v[1], g: v[2], h: v[3], px: v[4], py: v[5])
            if q[0].hasPrefix("ha_"), let h = UInt32(q[0].dropFirst(3)) { Yazi.genislik[h] = v[2] }
        }
    }
    func al(_ ad: String) -> G? {
        if let g = hazir[ad] { return g }
        guard let y = yer[ad], let t = yukle(y.atlas) else { return nil }
        let W = t.size().width, H = t.size().height
        let d = SKTexture(rect: CGRect(x: CGFloat(y.x) / W, y: 1 - CGFloat(y.y + y.h) / H, width: CGFloat(y.g) / W, height: CGFloat(y.h) / H), in: t); d.filteringMode = .nearest
        let g = G(doku: d, g: y.g, h: y.h, px: y.px, py: y.py); hazir[ad] = g; return g
    }
    private func yukle(_ a: String) -> SKTexture? {
        if let t = atlas[a] { return t }
        guard let u = Bundle.main.url(forResource: a, withExtension: "png"), let k = CGImageSourceCreateWithURL(u as CFURL, nil), let r = CGImageSourceCreateImageAtIndex(k, 0, [kCGImageSourceShouldCacheImmediately: true] as CFDictionary) else { return nil }
        let t = SKTexture(cgImage: r); t.filteringMode = .nearest; atlas[a] = t; return t
    }
    /// Verilenler yüklenir, kalanlar atılır. Değişiklik olduysa true
    func hazirla(_ l: Set<String>) -> Bool {
        let once = Set(atlas.keys); if once == l { return false }
        for a in once.subtracting(l) { atlas[a] = nil }; hazir = hazir.filter { l.contains(yer[$0.key]!.atlas) }
        var yeni: [SKTexture] = []; for a in l.subtracting(once) { if let t = yukle(a) { yeni.append(t) } }
        SKTexture.preload(yeni) {}
        return true
    }
}

/// Mac çekiminde kare hızı ve iş süresi ölçümü (Documents/olcum.txt)
struct Olcer {
    private var n = 0, uzun = 0, top = 0.0, is_ = 0.0, enIs = 0.0
    mutating func ekle(_ dt: Double, _ i: Double, dugum: Int, benzetim: Int) {
        n += 1; if n <= 30 { return }
        top += dt; is_ += i; enIs = max(enIs, i); if dt > 0.025 { uzun += 1 }
        if n % 60 == 0 { let k = Double(n - 30); try? String(format: "fps %.1f · uzun kare %d/%d · is ort %.2f ms en cok %.2f ms · dugum %d · benzetim %d · bellek %.0f MB\n", k / top, uzun, n - 30, is_ / k * 1000, enIs * 1000, dugum, benzetim, Olcer.bellek()).write(to: URL.documentsDirectory.appending(path: "olcum.txt"), atomically: true, encoding: .utf8) }
    }
    static func bellek() -> Double {
        var b = task_vm_info_data_t(), n = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size)
        let r = withUnsafeMutablePointer(to: &b) { $0.withMemoryRebound(to: integer_t.self, capacity: Int(n)) { task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &n) } }
        return r == KERN_SUCCESS ? Double(b.phys_footprint) / 1_048_576 : 0
    }
}
