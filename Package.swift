// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "SmartActions",
    platforms: [.iOS(.v16), .macOS(.v11)],
    products: [
        .library(name: "SmartActionsCore", targets: ["SmartActionsCore"]),
        .executable(name: "SmartActionsApp", targets: ["SmartActionsApp"])
    ],
    targets: [
        .target(name: "SmartActionsCore", dependencies: []),
            .target(name: "SmartActionsIntents", dependencies: ["SmartActionsCore"], path: "Sources/SmartActionsIntents"),
    .executableTarget(name: "SmartActionsApp", dependencies: ["SmartActionsCore", "SmartActionsIntents"]),
        .testTarget(name: "SmartActionsTests", dependencies: ["SmartActionsCore", "SmartActionsIntents"])    ]
)
