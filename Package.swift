// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "QLTool",
    platforms: [.macOS(.v12)],
    targets: [
        .executableTarget(
            name: "QLTool",
            path: "Sources/QLTool",
            linkerSettings: [
                .linkedFramework("QuickLookUI"),
                .linkedFramework("Cocoa"),
            ]
        )
    ]
)
