// swift-tools-version: 6.0
// Android kitaplığı: Cekirdek/ aynen (derle.sh bağlar) + Kopru.swift + JNI kapısı. iPhone uygulaması bunu kullanmaz.
import PackageDescription
let package = Package(name: "Acolyte", products: [.library(name: "Acolyte", type: .dynamic, targets: ["Acolyte"])], targets: [
    .target(name: "CJni"),
    .target(name: "Acolyte", dependencies: ["CJni"], swiftSettings: [.swiftLanguageMode(.v5)]),
])
