// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PerfGuard",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(name: "PerfGuard", targets: ["PerfGuard"])
    ],
    targets: [
        .target(name: "PerfGuard"),
        .testTarget(name: "PerfGuardTests", dependencies: ["PerfGuard"])
    ]
)
