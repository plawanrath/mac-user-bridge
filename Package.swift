// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "MacUserBridge",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "MacUserBridge", targets: ["MacUserBridge"])
    ],
    targets: [
        .executableTarget(
            name: "MacUserBridge",
            path: "Sources"
        )
    ]
)
