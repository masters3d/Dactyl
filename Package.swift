// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "DactylCC",
    products: [
        .library(name: "DactylCC", targets: ["ScadKit", "KeyGeometry", "DactylCC"]),
        .executable(name: "dactyl", targets: ["dactyl"]),
    ],
    targets: [
        .target(name: "ScadKit"),
        .target(name: "KeyGeometry", dependencies: ["ScadKit"]),
        .target(name: "DactylCC", dependencies: ["KeyGeometry", "ScadKit"]),
        .target(name: "DactylCLI", dependencies: ["DactylCC", "ScadKit"]),
        .executableTarget(name: "dactyl", dependencies: ["DactylCLI"]),

        .testTarget(name: "ScadKitTests", dependencies: ["ScadKit"]),
        .testTarget(name: "KeyGeometryTests", dependencies: ["KeyGeometry", "ScadKit"]),
        .testTarget(name: "DactylCCTests", dependencies: ["DactylCC", "ScadKit"]),
        .testTarget(name: "DactylCLITests", dependencies: ["DactylCLI", "DactylCC"]),
    ]
)
