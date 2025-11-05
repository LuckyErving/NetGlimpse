// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "NetGlimpse",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .executable(
            name: "NetGlimpse",
            targets: ["NetGlimpse"]
        )
    ],
    targets: [
        .executableTarget(
            name: "NetGlimpse",
            path: "Sources"
        )
    ]
)
