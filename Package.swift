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
    targets: [
        .target(name: "RealTimeWagesCore"),
        .executableTarget(
            name: "RealTimeWagesApp",
            dependencies: ["RealTimeWagesCore"]
        ),
        .testTarget(
            name: "RealTimeWagesCoreTests",
            dependencies: ["RealTimeWagesCore"]
        )
    ]
)
