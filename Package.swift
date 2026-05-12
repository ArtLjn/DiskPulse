// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "DiskPulse",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "DiskPulse", targets: ["DiskPulse"]),
        .library(name: "DiskPulseCore", targets: ["DiskPulseCore"])
    ],
    targets: [
        .executableTarget(
            name: "DiskPulse",
            dependencies: ["DiskPulseCore"],
            resources: [.process("Resources")]
        ),
        .target(
            name: "DiskPulseCore"
        ),
        .testTarget(
            name: "DiskPulseCoreTests",
            dependencies: ["DiskPulseCore"]
        )
    ]
)
