// swift-tools-version: 5.9
import PackageDescription

// xtool builds this SwiftPM package into an iOS app (unsigned .ipa via
// `xtool dev build --ipa`); sideloading tools sign it with the user's
// own Apple ID.
let package = Package(
    name: "PAMeasure",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "PAMeasure", targets: ["PAMeasure"])
    ],
    targets: [
        .target(name: "PAMeasure", path: "Sources/PAMeasure")
    ]
)
