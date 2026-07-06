// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "RealTimeWages",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "RealTimeWages", targets: ["RealTimeWagesApp"]),
        .library(name: "RealTimeWagesCore", targets: ["RealTimeWagesCore"])
    ],
    dependencies: [
        .package(url: "https://github.com/simibac/ConfettiSwiftUI.git", branch: "master")
    ],
    targets: [
        .target(name: "RealTimeWagesCore"),
        .executableTarget(
            name: "RealTimeWagesApp",
            dependencies: [
                "RealTimeWagesCore",
                .product(name: "ConfettiSwiftUI", package: "ConfettiSwiftUI")
            ]
        ),
        .testTarget(
            name: "RealTimeWagesCoreTests",
            dependencies: ["RealTimeWagesCore"]
        )
    ]
)
