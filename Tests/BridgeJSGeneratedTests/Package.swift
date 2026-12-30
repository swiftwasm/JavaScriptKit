// swift-tools-version: 6.3

import PackageDescription

// Builds JavaScriptKit for Wasm, so that `compile.mjs` can type-check modules against it.
let package = Package(
    name: "BridgeJSGeneratedTests",
    dependencies: [.package(name: "JavaScriptKit", path: "../../")],
    targets: [
        .target(
            name: "Probe",
            dependencies: [
                "JavaScriptKit",
                .product(name: "JavaScriptEventLoop", package: "JavaScriptKit"),
            ],
            swiftSettings: [.enableExperimentalFeature("Extern")]
        )
    ]
)
