// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "InstantiateHooksCheck",
    dependencies: [.package(name: "JavaScriptKit", path: "../../../../")],
    targets: [
        .executableTarget(
            name: "App",
            dependencies: ["Counter", "JavaScriptKit"],
            swiftSettings: [.enableExperimentalFeature("Extern")],
            plugins: [.plugin(name: "BridgeJS", package: "JavaScriptKit")]
        ),
        // Counter only has hooks. It needs the plugin because App, which uses BridgeJS, depends on it.
        .target(
            name: "Counter",
            dependencies: ["JavaScriptKit"],
            exclude: ["JavaScript", "bridge-js.config.json"],
            swiftSettings: [.enableExperimentalFeature("Extern")],
            plugins: [.plugin(name: "BridgeJS", package: "JavaScriptKit")]
        ),
    ]
)
