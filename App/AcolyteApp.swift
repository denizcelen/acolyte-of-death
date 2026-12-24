import SwiftUI

@main struct AcolyteApp: App {
    @Environment(\.scenePhase) private var evre
    private let yonetici = Yonetici()
    var body: some Scene {
        WindowGroup {
            OyunEkrani(yonetici: yonetici)
                .ignoresSafeArea()
                .statusBarHidden()
                .persistentSystemOverlays(.hidden)
                .defersSystemGestures(on: .all)
        }
        .onChange(of: evre) { _, y in yonetici.evreDegisti(y == .active) }
    }
}

struct OyunEkrani: UIViewRepresentable {
    let yonetici: Yonetici
    func makeUIView(context: Context) -> OyunView { OyunView(yonetici: yonetici) }
    func updateUIView(_ v: OyunView, context: Context) {}
}
