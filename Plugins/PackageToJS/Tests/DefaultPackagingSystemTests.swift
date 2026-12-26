import Foundation
import Testing

@testable import PackageToJS

@Suite struct DefaultPackagingSystemTests {

    @Test func wasmOptFallbackHandlesNewOutputFile() throws {
        try withTemporaryDirectory { tempDir, _ in
            let inputFile = tempDir.appendingPathComponent("input.wasm")
            let outputFile = tempDir.appendingPathComponent("output.wasm")
            let inputContent = Data("input wasm content".utf8)
            try inputContent.write(to: inputFile)

            var warnings: [String] = []
            // Create system with mock which function that always fails to find wasm-opt
            let system = DefaultPackagingSystem(
                printWarning: { warnings.append($0) },
                which: { _ in throw PackageToJSError("wasm-opt not found") }
            )

            // This should work - fallback should copy file
            try system.wasmOpt(["-Os"], input: inputFile.path, output: outputFile.path)

            // Verify the output file was created with input content
            let finalContent = try Data(contentsOf: outputFile)
            #expect(finalContent == inputContent)
            #expect(warnings.contains { $0.contains("wasm-opt is not installed") })
        }
    }

    @Test func wasmOptFallbackHandlesExistingOutputFile() throws {
        try withTemporaryDirectory { tempDir, _ in
            let inputFile = tempDir.appendingPathComponent("input.wasm")
            let outputFile = tempDir.appendingPathComponent("output.wasm")
            let inputContent = Data("input wasm content".utf8)
            let existingContent = Data("existing output content".utf8)

            // Create input file and existing output file
            try inputContent.write(to: inputFile)
            try existingContent.write(to: outputFile)

            var warnings: [String] = []
            // Create system with mock which function that always fails to find wasm-opt
            let system = DefaultPackagingSystem(
                printWarning: { warnings.append($0) },
                which: { _ in throw PackageToJSError("wasm-opt not found") }
            )

            // This should work - fallback should overwrite existing file
            try system.wasmOpt(["-Os"], input: inputFile.path, output: outputFile.path)

            // Verify the output file was overwritten with input content
            let finalContent = try Data(contentsOf: outputFile)
            #expect(finalContent == inputContent)
            #expect(finalContent != existingContent)
            #expect(warnings.contains { $0.contains("wasm-opt is not installed") })
        }
    }

    private static let customSectionsByFormat: [(PackageToJS.DebugInfoFormat, Set<String>)] = [
        (.none, ["producers"]),
        (.name, ["producers", "name"]),
        (.dwarf, ["producers", "name", ".debug_abbrev", ".debug_str"]),
    ]

    @Test(arguments: customSectionsByFormat)
    func debugInfoFormatWithoutWasmOpt(format: PackageToJS.DebugInfoFormat, expected: Set<String>) throws {
        let customSections = try packagedCustomSections(
            format: format,
            which: { _ in throw PackageToJSError("wasm-opt not found") }
        )
        #expect(customSections == expected)
    }

    @Test(.enabled(if: (try? which("wasm-opt")) != nil, "Requires wasm-opt"), arguments: customSectionsByFormat)
    func debugInfoFormatWithWasmOpt(format: PackageToJS.DebugInfoFormat, expected: Set<String>) throws {
        let customSections = try packagedCustomSections(format: format, which: which)
        #expect(customSections == expected)
    }

    /// Packages a module in release mode and returns the names of the custom sections in the final wasm file.
    private func packagedCustomSections(
        format: PackageToJS.DebugInfoFormat,
        which: @escaping (String) throws -> URL
    ) throws -> Set<String> {
        struct System: PackagingSystem {
            let base: DefaultPackagingSystem

            func wasmOpt(_ arguments: [String], input: String, output: String) throws {
                try base.wasmOpt(arguments, input: input, output: output)
            }
            func npmInstall(packageDir: String) throws {}
        }

        return try withTemporaryDirectory { tempDir, _ in
            let wasm = tempDir.appending(path: "input.wasm")
            let plannerSource = tempDir.appending(path: "PackageToJS.swift")
            let output = tempDir.appending(path: "output")
            try moduleWithDebugInfo.write(to: wasm)
            try Data().write(to: plannerSource)

            let planner = PackagingPlanner(
                options: PackageToJS.PackageOptions(),
                packageId: "test",
                intermediatesDir: BuildPath(absolute: tempDir.appending(path: "intermediates").path),
                selfPackageDir: BuildPath(
                    absolute: URL(fileURLWithPath: #filePath)
                        .deletingLastPathComponent()
                        .deletingLastPathComponent()
                        .deletingLastPathComponent()
                        .deletingLastPathComponent()
                        .path
                ),
                skeletons: [],
                outputDir: BuildPath(absolute: output.path),
                wasmProductArtifact: BuildPath(absolute: wasm.path),
                wasmFilename: "main.wasm",
                configuration: "release",
                selfPath: BuildPath(absolute: plannerSource.path),
                system: System(base: DefaultPackagingSystem(printWarning: { _ in }, which: which))
            )
            var make = MiniMake(printProgress: { _, _ in })
            let root = try planner.planBuild(
                make: &make,
                buildOptions: PackageToJS.BuildOptions(
                    product: "test",
                    noOptimize: false,
                    debugInfoFormat: format,
                    packageOptions: PackageToJS.PackageOptions()
                )
            )
            try make.build(output: root, scope: MiniMake.VariableScope(variables: [:]))

            var customSections: Set<String> = []
            _ = try removeCustomSections(moduleBytes: Data(contentsOf: output.appending(path: "main.wasm"))) {
                customSections.insert($0)
                return false
            }
            return customSections
        }
    }

    /// A module exporting an empty function `run`, with DWARF, `name` and `producers` sections
    private var moduleWithDebugInfo: Data {
        func section(_ id: UInt8, _ content: [UInt8]) -> [UInt8] {
            [id, UInt8(content.count)] + content
        }
        func name(_ value: String) -> [UInt8] {
            [UInt8(value.utf8.count)] + Array(value.utf8)
        }
        var bytes: [UInt8] = [
            0x00, 0x61, 0x73, 0x6D,  // magic
            0x01, 0x00, 0x00, 0x00,  // version
        ]
        bytes += section(1, [0x01, 0x60, 0x00, 0x00])  // Type section: [() -> ()]
        bytes += section(3, [0x01, 0x00])  // Function section
        bytes += section(7, [0x01] + name("run") + [0x00, 0x00])  // Export section
        bytes += section(10, [0x01, 0x02, 0x00, 0x0B])  // Code section
        bytes += section(0, name(".debug_abbrev") + [0x00])
        bytes += section(0, name(".debug_str") + [0x61, 0x00])
        bytes += section(0, name("name") + [0x01, 0x06, 0x01, 0x00] + name("run"))
        bytes += section(0, name("producers") + [0x00])
        return Data(bytes)
    }
}
