// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CollectorsVault",
    platforms: [
        .iOS(.v17)
    ],
    targets: [
        .executableTarget(
            name: "CollectorsVault",
            path: "Sources/CollectorsVault",
            resources: [
                .process("Resources")
            ]
        )
    ]
)
