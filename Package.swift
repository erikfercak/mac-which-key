// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "mac-which-key",
    platforms: [.macOS(.v15)],
    dependencies: [
        .package(url: "https://github.com/jpsim/Yams.git", from: "5.0.0"),
        .package(url: "https://github.com/soffes/HotKey.git", from: "0.2.1"),
    ],
    targets: [
        .executableTarget(
            name: "mac-which-key",
            dependencies: ["Yams", "HotKey"],
            path: "Sources"
        ),
    ]
)
