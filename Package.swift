// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Argus",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "Argus",
            path: "Sources/Argus"
        )
    ]
)
