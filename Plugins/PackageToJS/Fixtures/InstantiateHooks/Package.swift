// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "InstantiateHooksCheck",
    dependencies: [.package(name: "JavaScriptKit", path: "../../../../")],
    targets: [
        .executableTarget(name: "App", dependencies: ["Counter"]),
        .target(
            name: "Counter",
            dependencies: ["JavaScriptKit"],
            exclude: ["JavaScript", "package-to-js.config.json"],
            swiftSettings: [.enableExperimentalFeature("Extern")]
        ),
    ]
)
