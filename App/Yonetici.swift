import Foundation
import UIKit

/// Çekirdeği telefona bağlar: kayıt, ses, titreşim, oyun kolu, evre geçişi, Mac çekimi için açılış seçenekleri.
final class Yonetici {
    let oyun: Oyun
    let ses = SesCalar()
    let titresim = Titrestirici()
    let kol = KolOkuyucu()
    var etkin = true
    // Mac çekimi: -sahne N -secenek "usta,x=40" -senaryo "…" -dur K -olc
    private var girdiler: [Girdi] = [], dur = Int.max, kirli = false
    private(set) var adimNo = 0
    let olc: Bool
    private let deneme: Bool

    init() {
        AcilisIzi.yaz("süreç açıldı"); let a = CommandLine.arguments
        func al(_ k: String) -> String? { a.firstIndex(of: k).flatMap { $0 + 1 < a.count ? a[$0 + 1] : nil } }
        if let s = al("-sahne").flatMap(Int.init) { deneme = true; oyun = Oyun.deneme(sahne: s, (al("-secenek") ?? "").split(separator: ",").map(String.init)) }
        else { deneme = false; oyun = Oyun(ayar: Depo.oku(), tohum: UInt64(Date().timeIntervalSince1970)) }
        olc = a.contains("-olc")
        if let s = al("-senaryo") { girdiler = senaryo(s) }
        if let d = al("-dur").flatMap(Int.init) { dur = d }
        kol.degisti = { [weak self] k in guard let s = self else { return }; s.oyun.kolBaglandi(k != nil, bildir: k == nil || s.adimNo > 120); s.titresim.kolBagla(k) }
        let b = Bundle.main.infoDictionary; oyun.surum = "SÜRÜM \(b?["CFBundleShortVersionString"] ?? "") · \(b?["CFBundleVersion"] ?? "")"
        kol.baslat(); AcilisIzi.yaz("yönetici hazır")
    }
    /// Bir benzetim adımı
    func adim() {
        guard etkin, adimNo < dur else { return }
        let e = oyun.adim(adimNo < girdiler.count ? girdiler[adimNo] : Girdi(), kol: kol.oku())
        adimNo += 1
        let h = oyun.ayar.oyun.his
        for o in e {
            if !o.ses.isEmpty { ses.cal(o, ana: h.ses) }
            if o.titresim != .yok { titresim.cal(o.titresim, yuzde: h.titresim, koldan: oyun.kolda) }
        }
        ses.kare(muzik: h.muzik, etki: h.ses, parca: oyun.muzik, dovus: oyun.dovusSuruyor, ortam: oyun.ortam, kisik: oyun.muzikKisik)
        if let i = oyun.kabukIstek { oyun.kabukIstek = nil; aktar(i) }
        if oyun.ayarDegisti, oyun.ekran != .duzen { oyun.ayarDegisti = false; kirli = true }
        if kirli, adimNo % 60 == 0 { kirli = false; kaydet(bekle: false) }
    }
    private func kaydet(bekle: Bool) {
        if deneme { return }; let a = oyun.ayar
        if bekle { Depo.sira.sync { Depo.yaz(a) } } else { Depo.sira.async { Depo.yaz(a) } }
    }
    /// Kayıt aktarma: gönderirken sistemin paylaşma penceresi, alırken pano (iOS yapıştırma iznini kendisi sorar)
    private func aktar(_ i: KabukIstek) {
        switch i {
        case .panoOku:
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                let m = UIPasteboard.general.string
                DispatchQueue.main.async { self?.oyun.kayitGeldi(m) { Depo.coz(Data($0)) } }
            }
        case .kayitPaylas:
            guard let d = Depo.bayt(oyun.ayar) else { return }; let metin = oyun.paylasMetni([UInt8](d))
            DispatchQueue.main.async {
                guard let k = UIApplication.shared.connectedScenes.compactMap({ ($0 as? UIWindowScene)?.windows.first?.rootViewController }).first, k.presentedViewController == nil else { return }
                let p = UIActivityViewController(activityItems: [metin], applicationActivities: nil)
                p.popoverPresentationController?.sourceView = k.view; p.popoverPresentationController?.sourceRect = CGRect(x: k.view.bounds.midX, y: k.view.bounds.midY, width: 1, height: 1)
                k.present(p, animated: true)
            }
        }
    }
    func evreDegisti(_ a: Bool) {
        AcilisIzi.yaz("evre \(a ? "etkin" : "arkada")"); etkin = a; UIApplication.shared.isIdleTimerDisabled = a      // kolla oynarken ekrana dokunulmaz, telefon kendini kilitlemesin
        if a { ses.baslat(); titresim.baslat() } else { oyun.arkaPlan(); kaydet(bekle: true); ses.durdur() }
    }
}

/// Açılışın zaman çizgisi: yalnız Mac denemesinde (-iz <başlatma anı, sn>) Documents/iz.txt'ye yazılır
enum AcilisIzi {
    private static let bas: Double? = CommandLine.arguments.firstIndex(of: "-iz").flatMap { $0 + 1 < CommandLine.arguments.count ? Double(CommandLine.arguments[$0 + 1]) : nil }
    private static var satir: [String] = []
    static func yaz(_ s: @autoclosure () -> String) {
        guard let b = bas else { return }
        satir.append("\(Int((Date().timeIntervalSince1970 - b) * 1000)) ms  \(s())")
        try? satir.joined(separator: "\n").write(to: URL.documentsDirectory.appending(path: "iz.txt"), atomically: true, encoding: .utf8)
    }
}
