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
        let output = try bridgeJSLink.link()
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

    private func skeleton(
        moduleName: String,
        source: String,
        dependencies: [BridgeJSSkeleton] = []
    ) throws -> BridgeJSSkeleton {
        let swiftAPI = SwiftToSkeleton(
            progress: .silent,
            moduleName: moduleName,
            exposeToGlobal: false,
            externalModuleIndex: ExternalModuleIndex(dependencies: dependencies.map { ($0.moduleName, $0) })
        )
        swiftAPI.addSourceFile(Parser.parse(source: source), inputFilePath: "\(moduleName).swift")
        return try swiftAPI.finalize()
    }

    @Test
    func sameNamedTypesUseTheirOwnCodecs() throws {
        let core = try skeleton(
            moduleName: "Core",
            source: """
                @JS("CorePoint") public struct Point { public var x: Int }
                """
        )
        let app = try skeleton(
            moduleName: "App",
            source: """
                import Core
                @JS("AppPoint") struct Point { var label: String }
                @JS func pointConverter() -> (Core.Point) -> Point { fatalError() }
                """,
            dependencies: [core]
        )
        let (js, dts) = try BridgeJSLink(skeletons: [core, app]).link()
        #expect(dts.contains("pointConverter(): (arg0: CorePoint) => AppPoint;"))
        #expect(js.contains("structHelpers.M4CoreT5Point.lower(param0);"))
        #expect(js.contains("const structValue = structHelpers.M3AppT5Point.lift();"))
    }

    @Test
    func aliasTargetIsNotConfusedWithNestedTypeOfSameSpelling() throws {
        let core = try skeleton(
            moduleName: "Core",
            source: "@JS(\"CorePoint\") public struct Point { public var x: Int }"
        )
        let facade = try skeleton(
            moduleName: "Facade",
            source: """
                import Core
                @JS(as: Point.self) public struct Wrapper {
                    public consuming func bridgeToJS() -> Point { fatalError() }
                    public static func bridgeFromJS(_ value: consuming Point) -> Wrapper { fatalError() }
                }
                """,
            dependencies: [core]
        )
        let app = try skeleton(
            moduleName: "App",
            source: """
                import Facade
                @JS("AppPoint") struct Point { var label: String }
                @JS enum Core { @JS("NestedPoint") struct Point { var flag: Bool } }
                @JS func unwrap(_ wrapper: Wrapper) {}
                """,
            dependencies: [core, facade]
        )
        let (_, dts) = try BridgeJSLink(skeletons: [core, facade, app]).link()
        #expect(dts.contains("unwrap(wrapper: CorePoint): void;"))
    }

    /// Joining the module and namespace with `_` gives both classes the same name in the first case. The
    /// second case is the glue that separate test binaries share.
    @Test(arguments: [("C", "B_C", false), (nil, nil, true)])
    func flatClassNamesAreUnique(first: String?, second: String?, allowsRepeatedNames: Bool) throws {
        func counter(_ namespace: String?) -> String {
            "@JS\(namespace.map { "(namespace: \"\($0)\")" } ?? "") final class Counter { @JS init() {} }"
        }
        let skeletons = [
            try skeleton(moduleName: "A_B", source: counter(first)),
            try skeleton(moduleName: "A", source: counter(second)),
        ]
        let (js, dts) = try BridgeJSLink(skeletons: skeletons).link(allowsRepeatedNames: allowsRepeatedNames)
        let declarations = js.split(separator: "\n").filter { $0.contains("class ") && $0.contains("Counter") }
        #expect(declarations.count == 2)
        #expect(Set(declarations).count == 2)
        for namespace in [first, second].compactMap({ $0 }) {
            #expect(dts.contains("export namespace \(namespace) {\n    export type Counter = "))
        }
    }

    private static let toolsClass = "@JS class Tools { @JS static func run() {} }"

    private func link(_ first: String, _ second: String) throws -> (outputJs: String, outputDts: String) {
        try BridgeJSLink(skeletons: [
            skeleton(moduleName: "First", source: first), skeleton(moduleName: "Second", source: second),
        ]).link()
    }

    @Test(arguments: [
        ("@JS struct Point { var x: Int }", "@JS struct Point { var y: Int }", "Point"),
        (toolsClass, "@JS enum Tools { @JS static func run() {} }", "Tools.run"),
    ])
    func rejectsNamesRepeatedByAnotherModule(first: String, second: String, name: String) throws {
        let error = try #require(throws: BridgeJSLinkError.self) { try link(first, second) }
        #expect(error.message.contains("'\(name)' in modules 'First', 'Second'"))
    }

    @Test(arguments: [
        (toolsClass, "@JS enum Tools { @JS static func stop() {} }", "Tools: Object.assign(Tools, {"),
        ("@JS(enumStyle: .tsEnum) enum Mode { case on }", "@JS(\"Mode\") func makeMode() {}", "export const Mode = {"),
        (
            "@JS(namespace: \"Settings\") enum Mode { case on }", "@JS(\"ModeValues\") protocol Values { func run() }",
            "export const ModeValues = {"
        ),
    ])
    func keepsSameNamesInDifferentScopes(first: String, second: String, expectedJs: String) throws {
        #expect(try link(first, second).outputJs.contains(expectedJs))
    }
}
