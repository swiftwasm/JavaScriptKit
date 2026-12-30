import Foundation
import SwiftSyntax
import SwiftParser
import Testing
@testable import BridgeJSLink
@testable import BridgeJSCore
@testable import BridgeJSSkeleton

@Suite struct BridgeJSLinkTests {
    private func snapshot(
        bridgeJSLink: BridgeJSLink,
        name: String? = nil,
        filePath: String = #filePath,
        function: String = #function,
        sourceLocation: Testing.SourceLocation = #_sourceLocation
    ) throws {
        // The intrinsics are the same for every input, so `snapshotIntrinsics` covers them once. What the
        // rest of the glue needs from them is still printed.
        let intrinsics = try assignedImports(BridgeJSLink().link().outputJs)
        let usedImports = try assignedImports(bridgeJSLink.link().outputJs).reduce(into: [:]) { result, entry in
            result[entry.key] = entry.value.subtracting(intrinsics[entry.key, default: []])
        }
        try assertSnapshots(
            of: bridgeJSLink.link(usedImports: usedImports),
            name: name,
            filePath: filePath,
            function: function,
            sourceLocation: sourceLocation
        )
    }

    private func assertSnapshots(
        of output: (outputJs: String, outputDts: String),
        name: String?,
        filePath: String = #filePath,
        function: String = #function,
        sourceLocation: Testing.SourceLocation = #_sourceLocation
    ) throws {
        try assertSnapshot(
            name: name,
            filePath: filePath,
            function: function,
            sourceLocation: sourceLocation,
            input: output.outputJs.data(using: .utf8)!,
            fileExtension: "js"
        )
        try assertSnapshot(
            name: name,
            filePath: filePath,
            function: function,
            sourceLocation: sourceLocation,
            input: output.outputDts.data(using: .utf8)!,
            fileExtension: "d.ts"
        )
    }

    static let inputsDirectory = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent(
        "Inputs"
    ).appendingPathComponent("MacroSwift")

    /// Target-local JavaScript module files that each input pretends to have on disk.
    static let existingModulePaths: [String: Set<String>] = [
        "JSImportModule.swift": [
            "/Modules/JSImportModule.mjs",
            "/Modules/ModuleCounter.mjs",
        ],
        "JSImportBareModule.swift": [
            "/Modules/DefaultExport.mjs"
        ],
    ]

    static func collectInputs(extension: String) -> [String] {
        let fileManager = FileManager.default
        let inputs = try! fileManager.contentsOfDirectory(atPath: Self.inputsDirectory.path)
        return inputs.filter { $0.hasSuffix(`extension`) }
    }

    /// The glue for the imports that JavaScriptKit itself declares, which PackageToJS trims to those an app uses.
    @Test
    func snapshotIntrinsics() throws {
        try assertSnapshots(of: BridgeJSLink().link(), name: "Intrinsics")
    }

    @Test(arguments: collectInputs(extension: ".swift"))
    func snapshot(input: String) throws {
        let url = Self.inputsDirectory.appendingPathComponent(input)
        let name = url.deletingPathExtension().lastPathComponent

        let sourceFile = Parser.parse(source: try String(contentsOf: url, encoding: .utf8))
        let modulePaths = Self.existingModulePaths[input] ?? []
        let importSwift = SwiftToSkeleton(
            progress: .silent,
            moduleName: "TestModule",
            exposeToGlobal: false,
            externalModuleIndex: .empty,
            javaScriptModuleExists: { modulePaths.contains($0) }
        )
        importSwift.addSourceFile(sourceFile, inputFilePath: "\(name).swift")
        let importResult = try importSwift.finalize()
        var bridgeJSLink = BridgeJSLink()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let unifiedData = try encoder.encode(importResult)
        try bridgeJSLink.addSkeletonFile(data: unifiedData)
        try snapshot(bridgeJSLink: bridgeJSLink, name: name)
    }

    @Test(arguments: [
        "Namespaces.swift",
        "StaticFunctions.swift",
        "StaticProperties.swift",
        "EnumNamespace.swift",
    ])
    func snapshotExportWithGlobal(inputFile: String) throws {
        let url = Self.inputsDirectory.appendingPathComponent(inputFile)
        let sourceFile = Parser.parse(source: try String(contentsOf: url, encoding: .utf8))
        let swiftAPI = SwiftToSkeleton(
            progress: .silent,
            moduleName: "TestModule",
            exposeToGlobal: true,
            externalModuleIndex: .empty
        )
        swiftAPI.addSourceFile(sourceFile, inputFilePath: inputFile)
        let name = url.deletingPathExtension().lastPathComponent
        let outputSkeleton = try swiftAPI.finalize()
        let bridgeJSLink: BridgeJSLink = BridgeJSLink(
            skeletons: [
                outputSkeleton
            ]
        )
        try snapshot(bridgeJSLink: bridgeJSLink, name: name + ".Global")
    }

    @Test
    func snapshotMixedModuleExposure() throws {
        let globalURL = Self.inputsDirectory.appendingPathComponent("MixedGlobal.swift")
        let globalSourceFile = Parser.parse(source: try String(contentsOf: globalURL, encoding: .utf8))
        let globalAPI = SwiftToSkeleton(
            progress: .silent,
            moduleName: "GlobalModule",
            exposeToGlobal: true,
            externalModuleIndex: .empty
        )
        globalAPI.addSourceFile(globalSourceFile, inputFilePath: "MixedGlobal.swift")
        let globalSkeleton = try globalAPI.finalize()

        let privateURL = Self.inputsDirectory.appendingPathComponent("MixedPrivate.swift")
        let privateSourceFile = Parser.parse(source: try String(contentsOf: privateURL, encoding: .utf8))
        let privateAPI = SwiftToSkeleton(
            progress: .silent,
            moduleName: "PrivateModule",
            exposeToGlobal: false,
            externalModuleIndex: .empty
        )
        privateAPI.addSourceFile(privateSourceFile, inputFilePath: "MixedPrivate.swift")
        let privateSkeleton = try privateAPI.finalize()

        let bridgeJSLink = BridgeJSLink(
            skeletons: [
                globalSkeleton,
                privateSkeleton,
            ]
        )
        try snapshot(bridgeJSLink: bridgeJSLink, name: "MixedModules")
    }

    private func linkedJS(forFixture input: String) throws -> String {
        let url = Self.inputsDirectory.appendingPathComponent(input)
        let name = url.deletingPathExtension().lastPathComponent
        let sourceFile = Parser.parse(source: try String(contentsOf: url, encoding: .utf8))
        let importSwift = SwiftToSkeleton(
            progress: .silent,
            moduleName: "TestModule",
            exposeToGlobal: false,
            externalModuleIndex: .empty
        )
        importSwift.addSourceFile(sourceFile, inputFilePath: "\(name).swift")
        let importResult = try importSwift.finalize()
        var bridgeJSLink = BridgeJSLink()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let unifiedData = try encoder.encode(importResult)
        try bridgeJSLink.addSkeletonFile(data: unifiedData)
        return try bridgeJSLink.link().0
    }

    @Test
    func perClassIdentityModeFromAnnotation() throws {
        let url = Self.inputsDirectory.appendingPathComponent("IdentityModeClass.swift")
        let sourceFile = Parser.parse(source: try String(contentsOf: url, encoding: .utf8))
        let swiftAPI = SwiftToSkeleton(
            progress: .silent,
            moduleName: "TestModule",
            exposeToGlobal: false,
            externalModuleIndex: .empty,
            identityMode: nil  // no config default
        )
        swiftAPI.addSourceFile(sourceFile, inputFilePath: "IdentityModeClass.swift")
        let outputSkeleton = try swiftAPI.finalize()

        // Verify skeleton has per-class identity mode (not captured by snapshots)
        let cachedClass = outputSkeleton.exported!.classes.first { $0.name == "CachedModel" }
        let uncachedClass = outputSkeleton.exported!.classes.first { $0.name == "UncachedModel" }
        let explicitlyUncachedClass = outputSkeleton.exported!.classes.first { $0.name == "ExplicitlyUncachedModel" }
        #expect(cachedClass?.identityMode == true)
        #expect(uncachedClass?.identityMode == nil)
        #expect(explicitlyUncachedClass?.identityMode == false)

        // Verify generated JS via snapshot
        let bridgeJSLink = BridgeJSLink(skeletons: [outputSkeleton])
        try snapshot(bridgeJSLink: bridgeJSLink, name: "IdentityModeClass.PerClass")
    }

    @Test
    func perClassIdentityModeWithConfigOverride() throws {
        let url = Self.inputsDirectory.appendingPathComponent("IdentityModeClass.swift")
        let sourceFile = Parser.parse(source: try String(contentsOf: url, encoding: .utf8))
        let swiftAPI = SwiftToSkeleton(
            progress: .silent,
            moduleName: "TestModule",
            exposeToGlobal: false,
            externalModuleIndex: .empty,
            identityMode: "pointer"  // config says pointer for all classes
        )
        swiftAPI.addSourceFile(sourceFile, inputFilePath: "IdentityModeClass.swift")
        let outputSkeleton = try swiftAPI.finalize()

        // When config says "pointer", classes without annotation get identity mode from config.
        // But @JS(identityMode: false) should still override to "without identity".
        let explicitlyUncachedClass = outputSkeleton.exported!.classes.first { $0.name == "ExplicitlyUncachedModel" }
        #expect(explicitlyUncachedClass?.identityMode == false)

        // Verify generated JS via snapshot
        let bridgeJSLink = BridgeJSLink(skeletons: [outputSkeleton])
        try snapshot(bridgeJSLink: bridgeJSLink, name: "IdentityModeClass.ConfigPointer")
    }
}
