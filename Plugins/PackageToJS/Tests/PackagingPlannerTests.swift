import Foundation
import Testing

@testable import PackageToJS

@Suite struct PackagingPlannerTests {
    struct BuildSnapshot: Codable, Equatable {
        let npmInstalls: [String]
    }
    class TestPackagingSystem: PackagingSystem {
        var npmInstallCalls: [String] = []
        var writtenFiles: [String] = []
        func npmInstall(packageDir: String) throws {
            npmInstallCalls.append(packageDir)
        }

        func writeFile(atPath: String, content: Data) throws {
            writtenFiles.append(atPath)
            try content.write(to: URL(fileURLWithPath: atPath))
        }

        func wasmOpt(_ arguments: [String], input: String, output: String) throws {
            try FileManager.default.copyItem(
                at: URL(fileURLWithPath: input),
                to: URL(fileURLWithPath: output)
            )
        }
    }

    func snapshotBuildPlan(
        filePath: String = #filePath,
        function: String = #function,
        sourceLocation: SourceLocation = #_sourceLocation,
        variant: String? = nil,
        body: (inout MiniMake) throws -> MiniMake.TaskKey
    ) throws {
        var make = MiniMake(explain: false, printProgress: { _, _ in })
        let rootKey = try body(&make)
        let fingerprint = try make.computeFingerprint(root: rootKey, prettyPrint: true)
        try assertSnapshot(
            filePath: filePath,
            function: function,
            sourceLocation: sourceLocation,
            variant: variant,
            input: fingerprint
        )
    }

    typealias DebugInfoFormat = PackageToJS.DebugInfoFormat
    typealias WASIRuntime = PackageToJS.PackageOptions.WASIRuntime

    @Test(arguments: [
        (
            variant: "debug", configuration: "debug", noOptimize: false,
            debugInfoFormat: DebugInfoFormat.none, wasiRuntime: WASIRuntime.browserWASIShim, enableCodeCoverage: false
        ),
        (
            variant: "debug_uwasi", configuration: "debug", noOptimize: false,
            debugInfoFormat: DebugInfoFormat.none, wasiRuntime: WASIRuntime.uwasi, enableCodeCoverage: false
        ),
        (
            variant: "debug_uwasi_coverage", configuration: "debug", noOptimize: false,
            debugInfoFormat: DebugInfoFormat.none, wasiRuntime: WASIRuntime.uwasi, enableCodeCoverage: true
        ),
        (
            variant: "release", configuration: "release", noOptimize: false,
            debugInfoFormat: DebugInfoFormat.none, wasiRuntime: WASIRuntime.browserWASIShim, enableCodeCoverage: false
        ),
        (
            variant: "release_no_optimize", configuration: "release", noOptimize: true,
            debugInfoFormat: DebugInfoFormat.none, wasiRuntime: WASIRuntime.browserWASIShim, enableCodeCoverage: false
        ),
        (
            variant: "release_dwarf", configuration: "release", noOptimize: false,
            debugInfoFormat: DebugInfoFormat.dwarf, wasiRuntime: WASIRuntime.browserWASIShim, enableCodeCoverage: false
        ),
        (
            variant: "release_name", configuration: "release", noOptimize: false,
            debugInfoFormat: DebugInfoFormat.name, wasiRuntime: WASIRuntime.browserWASIShim, enableCodeCoverage: false
        ),
    ])
    func planBuild(
        variant: String,
        configuration: String,
        noOptimize: Bool,
        debugInfoFormat: PackageToJS.DebugInfoFormat,
        wasiRuntime: WASIRuntime,
        enableCodeCoverage: Bool
    ) throws {
        var options = PackageToJS.PackageOptions()
        options.wasiRuntime = wasiRuntime
        options.enableCodeCoverage = enableCodeCoverage
        let system = TestPackagingSystem()
        let planner = PackagingPlanner(
            options: options,
            packageId: "test",
            intermediatesDir: BuildPath(prefix: "INTERMEDIATES"),
            selfPackageDir: BuildPath(prefix: "SELF_PACKAGE"),
            skeletons: [],
            outputDir: BuildPath(prefix: "OUTPUT"),
            wasmProductArtifact: BuildPath(prefix: "WASM_PRODUCT_ARTIFACT"),
            wasmFilename: "main.wasm",
            configuration: configuration,
            selfPath: BuildPath(prefix: "PLANNER_SOURCE_PATH"),
            system: system
        )
        try snapshotBuildPlan(variant: variant) { make in
            try planner.planBuild(
                make: &make,
                buildOptions: PackageToJS.BuildOptions(
                    product: "test",
                    noOptimize: noOptimize,
                    debugInfoFormat: debugInfoFormat,
                    packageOptions: options
                )
            )
        }
    }

    @Test func planTestBuild() throws {
        let options = PackageToJS.PackageOptions()
        let system = TestPackagingSystem()
        let planner = PackagingPlanner(
            options: options,
            packageId: "test",
            intermediatesDir: BuildPath(prefix: "INTERMEDIATES"),
            selfPackageDir: BuildPath(prefix: "SELF_PACKAGE"),
            skeletons: [],
            outputDir: BuildPath(prefix: "OUTPUT"),
            wasmProductArtifact: BuildPath(prefix: "WASM_PRODUCT_ARTIFACT"),
            wasmFilename: "main.wasm",
            configuration: "debug",
            selfPath: BuildPath(prefix: "PLANNER_SOURCE_PATH"),
            system: system
        )
        try snapshotBuildPlan { make in
            let (root, binDir) = try planner.planTestBuild(make: &make)
            #expect(binDir.description == "$OUTPUT/bin")
            return root
        }
    }

    @Test func editingJavaScriptModuleOnlyResyncsModules() throws {
        try withTemporaryDirectory { temporaryDirectory, _ in
            let skeleton = temporaryDirectory.appending(path: "BridgeJS.json")
            let module = temporaryDirectory.appending(path: "module.mjs")
            let wasm = temporaryDirectory.appending(path: "main.wasm")
            let plannerSource = temporaryDirectory.appending(path: "PackageToJS.swift")
            let output = temporaryDirectory.appending(path: "output")
            let intermediates = temporaryDirectory.appending(path: "intermediates")

            let bridgeSkeleton = BridgeJSSkeleton(
                moduleName: "TestModule",
                imported: ImportedModuleSkeleton(
                    children: [
                        ImportedFileSkeleton(
                            functions: [
                                ImportedFunctionSkeleton(
                                    name: "value",
                                    from: .snippet("/module.mjs"),
                                    parameters: [],
                                    returnType: .void,
                                    onException: nil
                                )
                            ],
                            types: []
                        )
                    ]
                )
            )
            try JSONEncoder().encode(bridgeSkeleton).write(to: skeleton)
            try Data("export const value = 1;\n".utf8).write(to: module)
            try Data([0x00, 0x61, 0x73, 0x6d, 0x01, 0x00, 0x00, 0x00]).write(to: wasm)
            try Data().write(to: plannerSource)

            let system = TestPackagingSystem()
            let planner = PackagingPlanner(
                options: PackageToJS.PackageOptions(),
                packageId: "test",
                intermediatesDir: BuildPath(absolute: intermediates.path),
                selfPackageDir: BuildPath(
                    absolute: URL(fileURLWithPath: #filePath)
                        .deletingLastPathComponent()
                        .deletingLastPathComponent()
                        .deletingLastPathComponent()
                        .deletingLastPathComponent()
                        .path
                ),
                skeletons: [
                    .init(
                        source: skeleton,
                        targetDirectory: temporaryDirectory
                    )
                ],
                outputDir: BuildPath(absolute: output.path),
                wasmProductArtifact: BuildPath(absolute: wasm.path),
                wasmFilename: "main.wasm",
                configuration: "debug",
                selfPath: BuildPath(absolute: plannerSource.path),
                system: system
            )
            var make = MiniMake(printProgress: { _, _ in })
            let root = try planner.planBuild(
                make: &make,
                buildOptions: PackageToJS.BuildOptions(
                    product: "test",
                    noOptimize: false,
                    debugInfoFormat: .none,
                    packageOptions: PackageToJS.PackageOptions()
                )
            )
            let scope = MiniMake.VariableScope(variables: [:])

            try make.build(output: root, scope: scope)

            let copiedModule = output.appending(
                path: "bridge-js-modules/TestModule/module.mjs"
            )
            #expect(try String(contentsOf: copiedModule, encoding: .utf8) == "export const value = 1;\n")
            let initialLinkCount = system.writtenFiles.filter { $0.hasSuffix("/bridge-js.js") }.count
            #expect(initialLinkCount == 1)

            try Data("export const value = 2;\n".utf8).write(to: module)
            try FileManager.default.setAttributes(
                [.modificationDate: Date().addingTimeInterval(10)],
                ofItemAtPath: module.path
            )
            try make.build(output: root, scope: scope)

            #expect(try String(contentsOf: copiedModule, encoding: .utf8) == "export const value = 2;\n")
            #expect(system.writtenFiles.filter { $0.hasSuffix("/bridge-js.js") }.count == initialLinkCount)
        }
    }

    /// A module importing `names` from `module` as `() -> ()` functions, so that their glue isn't dropped as unused
    private func wasmModule(importing names: [String], from module: String) -> Data {
        func name(_ value: String) -> [UInt8] {
            [UInt8(value.utf8.count)] + Array(value.utf8)
        }
        let typeSection: [UInt8] = [0x01, 0x60, 0x00, 0x00]
        var importSection: [UInt8] = [UInt8(names.count)]
        for importName in names {
            importSection += name(module) + name(importName) + [0x00, 0x00]
        }
        var bytes: [UInt8] = [0x00, 0x61, 0x73, 0x6d, 0x01, 0x00, 0x00, 0x00]
        bytes += [0x01, UInt8(typeSection.count)] + typeSection
        bytes += [0x02, UInt8(importSection.count)] + importSection
        return Data(bytes)
    }

    /// A bare specifier must not suppress copying of local modules that appear alongside it.
    @Test func mixedLocalAndBareModulesBothWork() throws {
        try withTemporaryDirectory { temporaryDirectory, _ in
            let skeleton = temporaryDirectory.appending(path: "BridgeJS.json")
            let module = temporaryDirectory.appending(path: "module.mjs")
            let wasm = temporaryDirectory.appending(path: "main.wasm")
            let plannerSource = temporaryDirectory.appending(path: "PackageToJS.swift")
            let output = temporaryDirectory.appending(path: "output")
            let intermediates = temporaryDirectory.appending(path: "intermediates")

            let bridgeSkeleton = BridgeJSSkeleton(
                moduleName: "TestModule",
                imported: ImportedModuleSkeleton(
                    children: [
                        ImportedFileSkeleton(
                            functions: [
                                ImportedFunctionSkeleton(
                                    name: "value",
                                    from: .snippet("/module.mjs"),
                                    parameters: [],
                                    returnType: .void,
                                    onException: nil
                                ),
                                ImportedFunctionSkeleton(
                                    name: "basename",
                                    from: .module("node:path"),
                                    parameters: [],
                                    returnType: .void,
                                    onException: nil
                                ),
                            ],
                            types: []
                        )
                    ]
                )
            )
            try JSONEncoder().encode(bridgeSkeleton).write(to: skeleton)
            try Data("export const value = 1;\n".utf8).write(to: module)
            try wasmModule(importing: ["bjs_value", "bjs_basename"], from: "TestModule").write(to: wasm)
            try Data().write(to: plannerSource)

            let system = TestPackagingSystem()
            let planner = PackagingPlanner(
                options: PackageToJS.PackageOptions(),
                packageId: "test",
                intermediatesDir: BuildPath(absolute: intermediates.path),
                selfPackageDir: BuildPath(
                    absolute: URL(fileURLWithPath: #filePath)
                        .deletingLastPathComponent()
                        .deletingLastPathComponent()
                        .deletingLastPathComponent()
                        .deletingLastPathComponent()
                        .path
                ),
                skeletons: [.init(source: skeleton, targetDirectory: temporaryDirectory)],
                outputDir: BuildPath(absolute: output.path),
                wasmProductArtifact: BuildPath(absolute: wasm.path),
                wasmFilename: "main.wasm",
                configuration: "debug",
                selfPath: BuildPath(absolute: plannerSource.path),
                system: system
            )
            var make = MiniMake(printProgress: { _, _ in })
            let root = try planner.planBuild(
                make: &make,
                buildOptions: PackageToJS.BuildOptions(
                    product: "test",
                    noOptimize: false,
                    debugInfoFormat: .none,
                    packageOptions: PackageToJS.PackageOptions()
                )
            )
            try make.build(output: root, scope: MiniMake.VariableScope(variables: [:]))

            let copiedModule = output.appending(path: "bridge-js-modules/TestModule/module.mjs")
            #expect(try String(contentsOf: copiedModule, encoding: .utf8) == "export const value = 1;\n")
            let generated = try String(contentsOf: output.appending(path: "bridge-js.js"), encoding: .utf8)
            #expect(generated.contains("from \"node:path\""))
            #expect(generated.contains("bridge-js-modules/TestModule/module.mjs"))
        }
    }

    /// A bare specifier such as "node:path" is resolved by the JavaScript host at load
    /// time, so packaging must not look for a file on disk or copy anything for it.
    @Test func bareJavaScriptModuleIsNotCopied() throws {
        try withTemporaryDirectory { temporaryDirectory, _ in
            let skeleton = temporaryDirectory.appending(path: "BridgeJS.json")
            let wasm = temporaryDirectory.appending(path: "main.wasm")
            let plannerSource = temporaryDirectory.appending(path: "PackageToJS.swift")
            let output = temporaryDirectory.appending(path: "output")
            let intermediates = temporaryDirectory.appending(path: "intermediates")

            let bridgeSkeleton = BridgeJSSkeleton(
                moduleName: "TestModule",
                imported: ImportedModuleSkeleton(
                    children: [
                        ImportedFileSkeleton(
                            functions: [
                                ImportedFunctionSkeleton(
                                    name: "basename",
                                    from: .module("node:path"),
                                    parameters: [],
                                    returnType: .void,
                                    onException: nil
                                )
                            ],
                            types: []
                        )
                    ]
                )
            )
            try JSONEncoder().encode(bridgeSkeleton).write(to: skeleton)
            try wasmModule(importing: ["bjs_basename"], from: "TestModule").write(to: wasm)
            try Data().write(to: plannerSource)

            let system = TestPackagingSystem()
            let planner = PackagingPlanner(
                options: PackageToJS.PackageOptions(),
                packageId: "test",
                intermediatesDir: BuildPath(absolute: intermediates.path),
                selfPackageDir: BuildPath(
                    absolute: URL(fileURLWithPath: #filePath)
                        .deletingLastPathComponent()
                        .deletingLastPathComponent()
                        .deletingLastPathComponent()
                        .deletingLastPathComponent()
                        .path
                ),
                skeletons: [
                    .init(
                        source: skeleton,
                        targetDirectory: temporaryDirectory
                    )
                ],
                outputDir: BuildPath(absolute: output.path),
                wasmProductArtifact: BuildPath(absolute: wasm.path),
                wasmFilename: "main.wasm",
                configuration: "debug",
                selfPath: BuildPath(absolute: plannerSource.path),
                system: system
            )
            var make = MiniMake(printProgress: { _, _ in })
            let root = try planner.planBuild(
                make: &make,
                buildOptions: PackageToJS.BuildOptions(
                    product: "test",
                    noOptimize: false,
                    debugInfoFormat: .none,
                    packageOptions: PackageToJS.PackageOptions()
                )
            )
            try make.build(output: root, scope: MiniMake.VariableScope(variables: [:]))

            #expect(!FileManager.default.fileExists(atPath: output.appending(path: "bridge-js-modules").path))
            let generated = try String(
                contentsOf: output.appending(path: "bridge-js.js"),
                encoding: .utf8
            )
            #expect(generated.contains("from \"node:path\""))
        }
    }

    /// Targets without a BridgeJS skeleton can contribute hooks, and a hooks module can
    /// import the files next to it.
    @Test func instantiateHooksArePackaged() throws {
        try withTemporaryDirectory { temporaryDirectory, _ in
            let wasm = temporaryDirectory.appending(path: "main.wasm")
            let plannerSource = temporaryDirectory.appending(path: "PackageToJS.swift")
            let output = temporaryDirectory.appending(path: "output")
            try Data([0x00, 0x61, 0x73, 0x6d, 0x01, 0x00, 0x00, 0x00]).write(to: wasm)
            try Data().write(to: plannerSource)

            let hooks = try ["First", "Second"].map { name in
                let target = try makeTarget(
                    named: name,
                    in: temporaryDirectory,
                    files: [
                        "bridge-js.config.json": #"{ "instantiateHooks": "/JavaScript/overridden.js" }"#,
                        "bridge-js.config.local.json": #"{ "instantiateHooks": "/JavaScript/hooks.js" }"#,
                        "JavaScript/hooks.js": "import \"./data/data.js\";\n",
                        "JavaScript/data/data.js": "export default \"\(name)\";\n",
                    ]
                )
                return try #require(try InstantiateHooksInput.load(targetName: name, targetDirectory: target))
            }
            let planner = PackagingPlanner(
                options: PackageToJS.PackageOptions(),
                packageId: "test",
                intermediatesDir: BuildPath(absolute: temporaryDirectory.appending(path: "intermediates").path),
                selfPackageDir: BuildPath(absolute: ExampleTests.repoPath.path),
                skeletons: [],
                instantiateHooks: hooks,
                outputDir: BuildPath(absolute: output.path),
                wasmProductArtifact: BuildPath(absolute: wasm.path),
                wasmFilename: "main.wasm",
                configuration: "debug",
                selfPath: BuildPath(absolute: plannerSource.path),
                system: TestPackagingSystem()
            )
            var make = MiniMake(printProgress: { _, _ in })
            let root = try planner.planBuild(
                make: &make,
                buildOptions: PackageToJS.BuildOptions(
                    product: "test",
                    noOptimize: false,
                    debugInfoFormat: .none,
                    packageOptions: PackageToJS.PackageOptions()
                )
            )
            try make.build(output: root, scope: MiniMake.VariableScope(variables: [:]))

            func content(_ path: String) throws -> String {
                try String(contentsOf: output.appending(path: path), encoding: .utf8)
            }
            #expect(try content("bridge-js-modules/First/JavaScript/data/data.js") == "export default \"First\";\n")
            #expect(try content("bridge-js-modules/Second/JavaScript/data/data.js") == "export default \"Second\";\n")
            #expect(
                try content("instantiate-hooks.js") == """
                    import * as hooks0 from "./bridge-js-modules/First/JavaScript/hooks.js";
                    import * as hooks1 from "./bridge-js-modules/Second/JavaScript/hooks.js";

                    /** @type {Pick<import("./instantiate.d").InstantiateOptions, "addToCoreImports" | "instrumentInstance">[]} */
                    export const instantiateHooks = [hooks0, hooks1];

                    """
            )
        }
    }

    @Test(arguments: ["JavaScript/hooks.js", "/JavaScript/missing.js", "/hooks.js", "/./hooks.js"])
    func invalidInstantiateHooksPath(path: String) throws {
        try withTemporaryDirectory { temporaryDirectory, _ in
            let target = try makeTarget(
                named: "Target",
                in: temporaryDirectory,
                files: ["JavaScript/hooks.js": "", "hooks.js": ""]
            )
            let hooks = InstantiateHooksInput(targetName: "Target", targetDirectory: target, path: path)
            #expect(throws: PackageToJSError.self) { try hooks.files() }
        }
    }

    private func makeTarget(named name: String, in directory: URL, files: [String: String]) throws -> URL {
        let target = directory.appending(path: name)
        for (path, content) in files {
            let file = target.appending(path: path)
            try FileManager.default.createDirectory(
                at: file.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try Data(content.utf8).write(to: file)
        }
        return target
    }
}

@Suite struct WasmFeaturesTests {
    private func memoryImport(shared: Bool) -> ImportEntry {
        ImportEntry(
            module: "env",
            name: "memory",
            kind: .memory(type: MemoryType(minimum: 17, maximum: 65536, shared: shared, index: .i32))
        )
    }

    @Test func noImports() {
        let features = WasmFeatures(imports: [])
        #expect(features.isWASI == false)
        #expect(features.sharedMemory == false)
        #expect(features.importedMemory == nil)
    }

    @Test func wasiImport() {
        let features = WasmFeatures(imports: [
            ImportEntry(module: "wasi_snapshot_preview1", name: "proc_exit", kind: .function)
        ])
        #expect(features.isWASI == true)
        #expect(features.sharedMemory == false)
    }

    @Test func unsharedMemoryImport() {
        let features = WasmFeatures(imports: [memoryImport(shared: false)])
        #expect(features.sharedMemory == false)
        #expect(features.importedMemory?.minimum == 17)
    }

    @Test func sharedMemoryImport() {
        let features = WasmFeatures(imports: [
            memoryImport(shared: true),
            ImportEntry(module: "wasi", name: "thread-spawn", kind: .function),
        ])
        #expect(features.sharedMemory == true)
        #expect(features.isWASI == false)
    }

    /// Only the memory imported as "env.memory" is the one instantiated by the generated
    /// JavaScript, so a memory imported under another name must not be picked up.
    @Test func otherMemoryImport() {
        let features = WasmFeatures(imports: [
            ImportEntry(
                module: "other",
                name: "memory",
                kind: .memory(type: MemoryType(minimum: 1, maximum: nil, shared: true, index: .i32))
            )
        ])
        #expect(features.sharedMemory == false)
        #expect(features.importedMemory == nil)
    }
}
