import Testing
import Foundation
@testable import PackageToJS

@Suite struct TemplatesTests {
    static let pluginPackagePath = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
    static let templatesPath =
        pluginPackagePath
        .appendingPathComponent("Templates")
    static let localTemporaryDirectory =
        pluginPackagePath
        .appendingPathComponent("Tests")
        .appendingPathComponent("TemporaryDirectory")

    /// `npx tsc -p Templates/tsconfig.json`
    /// Test both WASI runtimes in node and browser platform variants, and modules without WASI
    /// imports (`runtime: nil`).
    @Test(arguments: [
        (platform: "node", runtime: "browser-wasi-shim", sharedMemory: false, filesystem: false),
        (platform: "browser", runtime: "browser-wasi-shim", sharedMemory: false, filesystem: false),
        (platform: "node", runtime: "uwasi", sharedMemory: false, filesystem: false),
        (platform: "node", runtime: "uwasi", sharedMemory: false, filesystem: true),
        (platform: "browser", runtime: "uwasi", sharedMemory: true, filesystem: false),
        (platform: "browser", runtime: "uwasi", sharedMemory: false, filesystem: true),
        (platform: "node", runtime: nil, sharedMemory: false, filesystem: false),
        (platform: "browser", runtime: nil, sharedMemory: false, filesystem: false),
    ])
    func tscCheck(platform: String, runtime: String?, sharedMemory: Bool, filesystem: Bool) throws {
        // Use a local temporary directory to place instantiated templates so that
        // they can reference repo-root node_modules packages like @types/node.
        try FileManager.default.createDirectory(
            at: Self.localTemporaryDirectory,
            withIntermediateDirectories: true,
            attributes: nil
        )
        try withTemporaryDirectory(prefixDirectory: Self.localTemporaryDirectory) { tempDir, _ in
            let destination = tempDir.appending(path: Self.templatesPath.lastPathComponent)
            // Copy entire templates folder to temp location
            try FileManager.default.copyItem(at: Self.templatesPath, to: destination)

            // Setup preprocessing conditions
            let conditions: [String: Bool] = [
                "USE_SHARED_MEMORY": sharedMemory,
                "IS_WASI": runtime != nil,
                "USE_WASI_CDN": false,
                "USE_UWASI": runtime == "uwasi",
                "USE_UWASI_FILESYSTEM": runtime == "uwasi" && filesystem,
                "HAS_BRIDGE": false,
                "HAS_IMPORTS": false,
                "HAS_INSTANTIATE_HOOKS": true,
                "TARGET_DEFAULT_PLATFORM_NODE": platform == "node",
                "TARGET_DEFAULT_PLATFORM_BROWSER": platform == "browser",
            ]
            try Self.preprocessTemplates(at: destination, conditions: conditions)

            try InstantiateHooksInput.aggregateModule([]).write(
                to: destination.appending(path: "instantiate-hooks.js"),
                atomically: true,
                encoding: .utf8
            )

            // Run TypeScript on the preprocessed files
            #expect(try Self.runTsc(at: destination) == 0)

            let platformSource = try String(
                contentsOf: destination.appending(path: "platforms/")
                    .appending(path: "\(platform).js"),
                encoding: .utf8
            )
            for (wasiRuntime, wasiImport) in [
                ("uwasi", "from 'uwasi'"), ("browser-wasi-shim", "from '@bjorn3/browser_wasi_shim'"),
            ] {
                #expect(platformSource.contains(wasiImport) == (runtime == wasiRuntime))
            }
            if runtime == "uwasi" {
                #expect(!platformSource.contains("useAll"))
                #expect(platformSource.contains("useStdio"))
                #expect(platformSource.contains("MemoryFileSystem") == (platform == "node" && filesystem))
            }

            let manifestData = try Data(contentsOf: destination.appending(path: "package.json"))
            let manifest = try #require(
                JSONSerialization.jsonObject(with: manifestData) as? [String: Any]
            )
            let dependencies = try #require(manifest["dependencies"] as? [String: String])
            let expectedDependencies = [
                "uwasi": ["uwasi"], "browser-wasi-shim": ["@bjorn3/browser_wasi_shim"],
            ][runtime ?? "", default: []]
            #expect(dependencies.keys.sorted() == expectedDependencies)
        }
    }

    private static func preprocessTemplates(at destination: URL, conditions: [String: Bool]) throws {
        let preprocessOptions = PreprocessOptions(conditions: conditions, substitutions: [:])

        // Preprocess all JS and TS files in-place
        let enumerator = FileManager.default.enumerator(at: destination, includingPropertiesForKeys: nil)
        while let fileURL = enumerator?.nextObject() as? URL {
            guard !fileURL.hasDirectoryPath,
                fileURL.pathExtension == "js" || fileURL.pathExtension == "ts"
                    || fileURL.pathExtension == "json"
            else {
                continue
            }

            let content = try String(contentsOf: fileURL, encoding: .utf8)
            let preprocessed = try preprocess(source: content, file: fileURL.path, options: preprocessOptions)
            try preprocessed.write(to: fileURL, atomically: true, encoding: .utf8)
        }
    }

    private static func runTsc(at destination: URL) throws -> Int32 {
        let tsc = Process()
        tsc.executableURL = try which("npx")
        tsc.arguments = ["tsc", "-p", destination.appending(path: "tsconfig.json").path]
        try tsc.run()
        tsc.waitUntilExit()
        return tsc.terminationStatus
    }

    /// Every app links JavaScriptKit's own bindings, so having a bridge does not imply that the
    /// embedder has something to inject. `getImports` must only be required when it does.
    @Test(arguments: [
        (imports: "", missingGetImports: ""),
        (imports: "hostFunction(): void;", missingGetImports: "// @ts-expect-error"),
    ])
    func getImportsIsRequiredOnlyForInjectedImports(imports: String, missingGetImports: String) throws {
        try FileManager.default.createDirectory(
            at: Self.localTemporaryDirectory,
            withIntermediateDirectories: true,
            attributes: nil
        )
        try withTemporaryDirectory(prefixDirectory: Self.localTemporaryDirectory) { tempDir, _ in
            let destination = tempDir.appending(path: Self.templatesPath.lastPathComponent)
            try FileManager.default.copyItem(at: Self.templatesPath, to: destination)
            try Self.preprocessTemplates(
                at: destination,
                conditions: [
                    "USE_SHARED_MEMORY": false,
                    "IS_WASI": false,
                    "USE_WASI_CDN": false,
                    "USE_UWASI": false,
                    "USE_UWASI_FILESYSTEM": false,
                    "HAS_BRIDGE": true,
                    "HAS_IMPORTS": true,
                    "HAS_INSTANTIATE_HOOKS": false,
                    "TARGET_DEFAULT_PLATFORM_NODE": false,
                    "TARGET_DEFAULT_PLATFORM_BROWSER": true,
                ]
            )
            try """
            export type Exports = {}
            export type Imports = { \(imports) }
            export function createInstantiator(options: any, swift: any): Promise<any>;
            """.write(to: destination.appending(path: "bridge-js.d.ts"), atomically: true, encoding: .utf8)
            try """
            // @ts-check
            import { init } from "./index.js";
            import { instantiate } from "./instantiate.js";
            import { defaultBrowserSetup } from "./platforms/browser.js";
            const module = new Uint8Array();
            const getImports = () => ({ hostFunction() {} });
            init();
            init({ module, getImports });
            instantiate({ module, getImports });
            defaultBrowserSetup({ module, getImports });
            \(missingGetImports)
            init({ module });
            \(missingGetImports)
            instantiate({ module });
            \(missingGetImports)
            defaultBrowserSetup({ module });
            """.write(to: destination.appending(path: "usage.js"), atomically: true, encoding: .utf8)
            // Check what a consumer sees. The implementations expect bridge-js.js to be missing.
            let tsconfig = destination.appending(path: "tsconfig.json")
            try String(contentsOf: tsconfig, encoding: .utf8)
                .replacingOccurrences(of: #"["**/*.d.ts", "**/*.js"]"#, with: #"["usage.js"]"#)
                .write(to: tsconfig, atomically: true, encoding: .utf8)
            #expect(try Self.runTsc(at: destination) == 0)
        }
    }

    @Test func uwasiAdapterBehavior() throws {
        let node = Process()
        node.executableURL = try which("node")
        node.arguments = [
            "--test",
            Self.pluginPackagePath
                .appending(path: "Tests/Inputs/UWASIAdapterTests.mjs")
                .path,
        ]
        try node.run()
        node.waitUntilExit()
        #expect(node.terminationStatus == 0)
    }
}
