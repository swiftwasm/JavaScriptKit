import SwiftExtract
import SwiftIfConfig
import SwiftSyntax
import SwiftSyntaxBuilder
#if canImport(BridgeJSUtilities)
import BridgeJSUtilities
#endif
#if canImport(BridgeJSSkeleton)
import BridgeJSSkeleton
#endif

/// Builds BridgeJS skeletons by lowering `SwiftExtract` analysis results.
///
/// This is a shared entry point for producing:
/// - exported skeletons from `@JS` declarations
/// - imported skeletons from `@JSFunction/@JSGetter/@JSSetter/@JSClass` macro signatures
public final class SwiftToSkeleton {
    public let progress: ProgressReporting
    public let moduleName: String
    public let exposeToGlobal: Bool
    public let identityMode: String?

    let externalModuleIndex: ExternalModuleIndex

    private var sourceFiles: [(sourceFile: SourceFileSyntax, inputFilePath: String)] = []
    private let javaScriptModuleExists: (String) throws -> Bool

    /// Non-fatal diagnostics collected during `finalize()`. These do not fail the build.
    public private(set) var warnings: [(file: String, diagnostic: DiagnosticError)] = []

    public init(
        progress: ProgressReporting,
        moduleName: String,
        exposeToGlobal: Bool,
        externalModuleIndex: ExternalModuleIndex,
        identityMode: String? = nil,
        javaScriptModuleExists: @escaping (String) throws -> Bool = { _ in false }
    ) {
        self.progress = progress
        self.moduleName = moduleName
        self.exposeToGlobal = exposeToGlobal
        self.identityMode = identityMode
        self.javaScriptModuleExists = javaScriptModuleExists
        self.externalModuleIndex = externalModuleIndex
    }

    public func addSourceFile(_ sourceFile: SourceFileSyntax, inputFilePath: String) {
        sourceFiles.append((sourceFile, inputFilePath))
    }

    // MARK: - Analysis

    /// Swift declaration stubs for the JavaScriptKit types that BridgeJS
    /// declarations may reference. Parsed by SwiftExtract as a synthetic
    /// `JavaScriptKit` module so references resolve without the real sources.
    /// Kinds, generic arity, and typealias targets must match the real
    /// declarations in `Sources/JavaScriptKit`.
    static let javaScriptKitModuleStubs: [String] = [
        "public class JSObject {}",
        "public struct JSValue {}",
        "public struct JSException: Error {}",
        "public struct JSPromise {}",
        "public struct JSUniqueRef: ~Copyable {}",
        "public class JSTypedArray<Traits> {}",
        "public typealias JSInt8Array = JSTypedArray<Int8>",
        "public typealias JSUint8Array = JSTypedArray<UInt8>",
        "public typealias JSInt16Array = JSTypedArray<Int16>",
        "public typealias JSUint16Array = JSTypedArray<UInt16>",
        "public typealias JSInt32Array = JSTypedArray<Int32>",
        "public typealias JSUint32Array = JSTypedArray<UInt32>",
        "public typealias JSFloat32Array = JSTypedArray<Float32>",
        "public typealias JSFloat64Array = JSTypedArray<Float64>",
        "public struct JSTypedClosure<Signature> {}",
        "public enum JSUndefinedOr<Wrapped> {}",
        "public protocol BridgedSwiftGenericBridgeable {}",
        "public protocol _BridgedSwiftEnumNoPayload {}",
    ]

    private struct Configuration: SwiftExtractConfiguration {
        var swiftModule: String?
        var staticBuildConfigurationFile: String? { nil }
        var buildConfiguration: (any BuildConfiguration)? { BridgeJSBuildConfiguration() }
        var swiftFilterInclude: [String]? { nil }
        var swiftFilterExclude: [String]? { nil }
        var externalModuleStubs: [String: [String]] = [:]
        var importedModuleStubs: [String: [String]]? {
            externalModuleStubs.merging(["JavaScriptKit": SwiftToSkeleton.javaScriptKitModuleStubs]) { $1 }
        }
        var effectiveMinimumInputAccessLevelMode: AccessLevelMode { .internal }
        var logLevel: LogLevel? { .error }
        // Keep declarations whose types don't resolve; bridgeability is judged
        // during lowering, where precise source anchors are available.
        var allowUnresolvedTypeReferences: Bool { true }
    }

    private final class SkeletonDiagnosticsSink: SwiftExtractDiagnosticsSink {
        var errors: [(file: String, diagnostic: DiagnosticError)] = []

        func emit(_ diagnostic: SwiftExtractDiagnostic) {
            // Skipped extensions are diagnosed by `diagnoseUnsupportedExtensions`.
            if diagnostic.node.is(ExtensionDeclSyntax.self) {
                return
            }
            errors.append(
                (
                    file: diagnostic.sourceFilePath,
                    diagnostic: DiagnosticError(
                        node: diagnostic.node,
                        message: diagnostic.message
                    )
                )
            )
        }
    }

    static let jsAttributeNames: Set<String> = [
        "JS", "JSFunction", "JSClass", "JSGetter", "JSSetter",
    ]

    /// BridgeJS's opt-in extraction policy: a declaration participates when it
    /// carries a `@JS`-family attribute, is a requirement of an extracted
    /// protocol, or is an instance field of a `@JS` struct.
    private struct Decider: ExtractDecider {
        func shouldExtract(decl: DeclSyntax, in parent: ExtractedNominalType?) -> Bool {
            // Every requirement of an extracted protocol is exported. Members
            // of protocol extensions are not requirements.
            if let parent, parent.swiftNominal.kind == .protocol {
                return decl.enclosingDeclGroup?.is(ProtocolDeclSyntax.self) == true
            }
            if let attributed = decl.asProtocol((any WithAttributesSyntax).self),
                attributed.attributes.hasJSFamilyAttribute()
            {
                return true
            }
            // Instance fields of a `@JS` struct don't need their own `@JS`.
            if let parent, parent.swiftNominal.kind == .struct,
                parent.swiftNominal.syntax.attributes.firstJSAttribute != nil,
                let varDecl = decl.as(VariableDeclSyntax.self),
                !varDecl.modifiers.containsStaticOrClass
            {
                return true
            }
            return false
        }
    }

    // MARK: - Finalize

    public func finalize() throws -> BridgeJSSkeleton {
        let sink = SkeletonDiagnosticsSink()
        let analyzer = SwiftAnalyzer(
            config: Configuration(
                swiftModule: moduleName,
                externalModuleStubs: Self.externalModuleStubs(from: externalModuleIndex)
            ),
            moduleName: moduleName,
            extractDecider: Decider(),
            diagnosticsSink: sink
        )
        var fileOrder: [String: Int] = [:]
        for (index, (sourceFile, inputFilePath)) in sourceFiles.enumerated() {
            progress.print("Processing \(inputFilePath)")
            fileOrder[inputFilePath] = index
            analyzer.add(filePath: inputFilePath, text: Self.removingConditionalCompilationDirectives(from: sourceFile))
        }
        try analyzer.analyze()
        let analysis = analyzer.result

        let context = LoweringContext(
            moduleName: moduleName,
            analyzer: analyzer,
            externalModuleIndex: externalModuleIndex,
            fileOrder: fileOrder
        )

        // Order types by their position in the input: file order first, then
        // types declared directly before types declared inside an extension,
        // then source position.
        func isDeclaredInExtension(_ type: ExtractedNominalType) -> Bool {
            var ancestor = Syntax(type.swiftNominal.syntax).parent
            while let current = ancestor {
                if current.is(ExtensionDeclSyntax.self) { return true }
                ancestor = current.parent
            }
            return false
        }
        let orderedTypes = analysis.extractedTypes.values.sorted { lhs, rhs in
            let lhsFile = fileOrder[lhs.sourceFilePath] ?? Int.max
            let rhsFile = fileOrder[rhs.sourceFilePath] ?? Int.max
            if lhsFile != rhsFile { return lhsFile < rhsFile }
            let lhsExtension = isDeclaredInExtension(lhs)
            let rhsExtension = isDeclaredInExtension(rhs)
            if lhsExtension != rhsExtension { return !lhsExtension }
            return lhs.swiftNominal.syntax.position < rhs.swiftNominal.syntax.position
        }

        let exportLowering = ExportLowering(context: context)
        var exported = ExportedSkeleton(
            functions: [],
            classes: [],
            enums: [],
            exposeToGlobal: exposeToGlobal,
            identityMode: identityMode
        )
        for function in analysis.extractedGlobalFuncs
        where function.declAttributeList?.firstJSAttribute != nil {
            exportLowering.lowerGlobalFunction(function, into: &exported)
        }
        for variable in analysis.extractedGlobalVariables
        where variable.declAttributeList?.firstJSAttribute != nil {
            exportLowering.diagnoseGlobalExportedVariable(variable)
        }
        for type in orderedTypes {
            exportLowering.lower(type, into: &exported)
        }

        let importLowering = ImportLowering(context: context)
        let importedFiles = importLowering.lower(
            analysis: analysis,
            orderedTypes: orderedTypes,
            filePaths: sourceFiles.map(\.inputFilePath)
        )

        try validateSnippetPaths(importLowering: importLowering)

        // Aggregate errors: SwiftExtract-dropped declarations first, then
        // lowering diagnostics, grouped per file in input order.
        var perFileErrors: [String: [DiagnosticError]] = [:]
        func record(_ entries: [(file: String, diagnostic: DiagnosticError)]) {
            for entry in entries {
                if entry.diagnostic.severity == .warning {
                    warnings.append(entry)
                } else {
                    perFileErrors[entry.file, default: []].append(entry.diagnostic)
                }
            }
        }
        record(diagnoseUnsupportedExtensions(analyzer: analyzer, context: context))
        record(sink.errors)
        // Imported-declaration "Unsupported type" errors are non-fatal: the
        // declaration is skipped.
        record(
            importLowering.errors.filter {
                !($0.diagnostic.severity == .error && $0.diagnostic.message.contains("Unsupported type '"))
            }
        )
        record(exportLowering.errors)
        record(diagnoseProtocolConformances(in: exported, analyzer: analyzer, context: context))

        if !perFileErrors.isEmpty {
            let diagnostics = perFileErrors.sorted { lhs, rhs in
                (fileOrder[lhs.key] ?? Int.max) < (fileOrder[rhs.key] ?? Int.max)
            }.flatMap { file, errors in
                errors.map { (file: file, diagnostic: $0) }
            }
            throw BridgeJSCoreDiagnosticError(diagnostics: diagnostics)
        }

        let importedSkeleton: ImportedModuleSkeleton? = {
            let module = ImportedModuleSkeleton(children: importedFiles)
            if module.children.allSatisfy(\.isEmpty) {
                return nil
            }
            return module
        }()

        let exportedSkeleton: ExportedSkeleton? = exported.isEmpty ? nil : exported
        return BridgeJSSkeleton(
            moduleName: moduleName,
            exported: exportedSkeleton,
            imported: importedSkeleton,
            usedExternalModules: context.usedExternalModules.sorted(),
            externalTypeModules: context.externalTypeModules
        )
    }

    /// Diagnoses extensions that declare `@JS` members on a type that is not a
    /// `@JS` type of this module. SwiftExtract skips such extensions, either as
    /// unresolved, as extensions of another module's type, or as extensions of
    /// a type it does not extract.
    private func diagnoseUnsupportedExtensions(
        analyzer: SwiftAnalyzer,
        context: LoweringContext
    ) -> [(file: String, diagnostic: DiagnosticError)] {
        var diagnostics: [(file: String, diagnostic: DiagnosticError)] = []
        for input in analyzer.inputs {
            for item in input.syntax.statements {
                guard let extensionDecl = item.item.as(ExtensionDeclSyntax.self) else { continue }
                if let target = context.resolveNominal(extensionDecl.extendedType),
                    target.moduleName == moduleName, target.kind == .protocol,
                    target.syntax.attributes.hasJSAttribute()
                {
                    diagnostics.append(
                        (
                            file: input.path,
                            diagnostic: DiagnosticError(
                                node: extensionDecl.extendedType,
                                message: "Protocol extensions are not supported by BridgeJS.",
                                hint: "You cannot extend `@JS` protocol '\(target.name)' with additional members"
                            )
                        )
                    )
                    continue
                }
                let finder = JSAttributeFinder(viewMode: .sourceAccurate)
                finder.walk(extensionDecl.memberBlock.members)
                guard finder.found else { continue }
                if let target = context.resolveNominal(extensionDecl.extendedType),
                    target.moduleName == moduleName,
                    target.syntax.attributes.hasJSAttribute()
                {
                    continue
                }
                diagnostics.append(
                    (
                        file: input.path,
                        diagnostic: DiagnosticError(
                            node: extensionDecl.extendedType,
                            message: "Unsupported type '\(extensionDecl.extendedType.trimmedDescription)'.",
                            hint: "You can only extend `@JS` annotated types defined in the same module"
                        )
                    )
                )
            }
        }
        return diagnostics
    }

    /// Diagnoses non-`@JS class` types that conform to a `@JS` protocol which
    /// exported APIs pass from Swift to JavaScript as an existential: such a
    /// value would trap at runtime when it crosses the bridge.
    private func diagnoseProtocolConformances(
        in exported: ExportedSkeleton,
        analyzer: SwiftAnalyzer,
        context: LoweringContext
    ) -> [(file: String, diagnostic: DiagnosticError)] {
        var loweredProtocols: Set<String> = []
        func collect(_ type: BridgeType, loweredBySwift: Bool) {
            switch type {
            case .swiftProtocol(let name):
                if loweredBySwift { loweredProtocols.insert(name) }
            case .array(let element), .dictionary(let element), .nullable(let element, _), .alias(_, let element):
                collect(element, loweredBySwift: loweredBySwift)
            case .closure(let signature, _):
                for parameter in signature.parameters {
                    collect(parameter, loweredBySwift: !loweredBySwift)
                }
                collect(signature.returnType, loweredBySwift: loweredBySwift)
            default:
                break
            }
        }
        func collect(_ function: ExportedFunction, loweredReturn: Bool = true) {
            for parameter in function.parameters { collect(parameter.type, loweredBySwift: !loweredReturn) }
            collect(function.returnType, loweredBySwift: loweredReturn)
        }

        for function in exported.functions + exported.classes.flatMap(\.methods)
            + exported.structs.flatMap(\.methods) + exported.enums.flatMap(\.staticMethods)
        {
            collect(function)
        }
        for constructor in exported.classes.compactMap(\.constructor) + exported.structs.compactMap(\.constructor) {
            for parameter in constructor.parameters { collect(parameter.type, loweredBySwift: false) }
        }
        for property in exported.classes.flatMap(\.properties) + exported.enums.flatMap(\.staticProperties) {
            collect(property.type, loweredBySwift: true)
            if !property.isReadonly { collect(property.type, loweredBySwift: false) }
        }
        for property in exported.structs.flatMap(\.properties) {
            collect(property.type, loweredBySwift: true)
            if !property.isStatic || !property.isReadonly { collect(property.type, loweredBySwift: false) }
        }
        for value in exported.enums.flatMap(\.cases).flatMap(\.associatedValues) {
            collect(value.type, loweredBySwift: true)
        }
        for protocolDef in exported.protocols {
            for method in protocolDef.methods { collect(method, loweredReturn: false) }
            for property in protocolDef.properties {
                collect(property.type, loweredBySwift: false)
                if !property.isReadonly { collect(property.type, loweredBySwift: true) }
            }
        }

        guard !loweredProtocols.isEmpty else { return [] }
        var diagnostics: [(file: String, diagnostic: DiagnosticError)] = []
        for input in analyzer.inputs {
            let collector = InheritingDeclCollector(viewMode: .sourceAccurate)
            collector.walk(input.syntax)
            for declaration in collector.declarations {
                let extendedType = declaration.as(ExtensionDeclSyntax.self)?.extendedType
                let target = extendedType.flatMap { context.resolveNominal($0) }
                let classDecl = declaration.as(ClassDeclSyntax.self) ?? target?.syntax.as(ClassDeclSyntax.self)
                if classDecl?.attributes.hasJSAttribute() == true { continue }
                if let target, case .swiftHeapObject = context.resolveExternalType(target)?.bridgeType {
                    continue
                }
                guard
                    let name = declaration.asProtocol(NamedDeclSyntax.self)?.name.text
                        ?? extendedType?.trimmedDescription
                else { continue }
                for inherited in declaration.inheritanceClause?.inheritedTypes ?? [] {
                    guard let protocolDecl = context.resolveNominal(inherited.type),
                        protocolDecl.moduleName == moduleName, protocolDecl.kind == .protocol,
                        protocolDecl.syntax.attributes.hasJSAttribute(),
                        loweredProtocols.contains(protocolDecl.name)
                    else { continue }
                    let protocolName = protocolDecl.name
                    diagnostics.append(
                        (
                            file: input.path,
                            diagnostic: DiagnosticError(
                                node: declaration,
                                message:
                                    "'\(name)' conforms to '\(protocolName)', a @JS protocol that exported APIs "
                                    + "bridge to JavaScript, but '\(name)' is not a '@JS class'. Passing it to "
                                    + "JavaScript as 'any \(protocolName)' would trap at runtime.",
                                hint:
                                    "Mark '\(name)' as a '@JS class' so it can cross the bridge, or avoid using "
                                    + "'\(protocolName)' as an existential in exported APIs."
                            )
                        )
                    )
                }
            }
        }
        return diagnostics
    }

    /// Returns the source with `#if`, `#elseif`, `#else` and `#endif` lines
    /// replaced by spaces, so declarations in every branch are extracted and
    /// source locations stay the same.
    static func removingConditionalCompilationDirectives(from sourceFile: SourceFileSyntax) -> String {
        final class DirectiveCollector: SyntaxVisitor {
            var ranges: [Range<AbsolutePosition>] = []

            override func visit(_ node: IfConfigDeclSyntax) -> SyntaxVisitorContinueKind {
                for clause in node.clauses {
                    let end =
                        clause.condition?.endPositionBeforeTrailingTrivia
                        ?? clause.poundKeyword.endPositionBeforeTrailingTrivia
                    ranges.append(clause.poundKeyword.positionAfterSkippingLeadingTrivia..<end)
                }
                ranges.append(
                    node.poundEndif.positionAfterSkippingLeadingTrivia..<node.poundEndif.endPositionBeforeTrailingTrivia
                )
                return .visitChildren
            }
        }
        let collector = DirectiveCollector(viewMode: .sourceAccurate)
        collector.walk(sourceFile)
        guard !collector.ranges.isEmpty else { return sourceFile.description }
        var bytes = Array(sourceFile.description.utf8)
        for range in collector.ranges {
            for offset in range.lowerBound.utf8Offset..<range.upperBound.utf8Offset
            where bytes[offset] != UInt8(ascii: "\n") && bytes[offset] != UInt8(ascii: "\r") {
                bytes[offset] = UInt8(ascii: " ")
            }
        }
        return String(decoding: bytes, as: UTF8.self)
    }

    /// Describe the `@JS` types of dependency modules to SwiftExtract as
    /// declaration stubs, so references to them resolve during analysis. The
    /// `BridgeType` mapping stays in `ExternalModuleIndex`; the stubs only
    /// carry kinds and nesting.
    static func externalModuleStubs(from index: ExternalModuleIndex) -> [String: [String]] {
        final class StubNode {
            var keyword = "enum"
            var children: [String: StubNode] = [:]
            var order: [String] = []

            func child(_ name: String) -> StubNode {
                if let existing = children[name] { return existing }
                let node = StubNode()
                children[name] = node
                order.append(name)
                return node
            }

            func render(name: String) -> String {
                let body = order.map { children[$0]!.render(name: $0) }.joined(separator: " ")
                return "public \(keyword) \(name) { \(body) }"
            }
        }

        var result: [String: [String]] = [:]
        for moduleName in index.moduleNames.sorted() {
            let root = StubNode()
            for (dotPath, bridgeType) in index.entries(module: moduleName) {
                var node = root
                for component in dotPath.split(separator: ".") {
                    node = node.child(String(component))
                }
                switch bridgeType.unaliased {
                case .swiftHeapObject: node.keyword = "class"
                case .swiftStruct: node.keyword = "struct"
                case .swiftProtocol: node.keyword = "protocol"
                default: node.keyword = "enum"
                }
            }
            result[moduleName] = root.order.map { root.children[$0]!.render(name: $0) }
        }
        return result
    }

    private func validateSnippetPaths(importLowering: ImportLowering) throws {
        var validatedJavaScriptModulePaths = Set<String>()
        let snippetPaths = Set(importLowering.importOrigins.compactMap(\.snippetPath))
        for path in snippetPaths.sorted() {
            if validatedJavaScriptModulePaths.contains(path) {
                continue
            }
            guard let pathNode = importLowering.importedModulePathNodes[path] else { continue }
            guard path.hasPrefix("/") else {
                importLowering.diagnose(
                    node: pathNode,
                    file: importLowering.importedModulePathFiles[path] ?? "",
                    message: "JavaScript snippet paths must start with '/' to indicate the Swift target root: "
                        + "'\(path)'. For an external module, use 'from: .module(\"\(path)\")' instead."
                )
                continue
            }
            guard !path.split(separator: "/").contains("..") else {
                importLowering.diagnose(
                    node: pathNode,
                    file: importLowering.importedModulePathFiles[path] ?? "",
                    message: "JavaScript snippet paths must not contain '..': '\(path)'."
                )
                continue
            }
            let lowercasedPath = path.lowercased()
            guard lowercasedPath.hasSuffix(".js") || lowercasedPath.hasSuffix(".mjs") else {
                importLowering.diagnose(
                    node: pathNode,
                    file: importLowering.importedModulePathFiles[path] ?? "",
                    message: "JavaScript snippets must use a '.js' or '.mjs' extension: '\(path)'."
                )
                continue
            }
            guard try javaScriptModuleExists(path) else {
                importLowering.diagnose(
                    node: pathNode,
                    file: importLowering.importedModulePathFiles[path] ?? "",
                    message: "JavaScript snippet file was not found at '\(path)'."
                )
                continue
            }
            validatedJavaScriptModulePaths.insert(path)
        }
    }

    /// Strips surrounding backticks from an identifier (e.g. "`Foo`" -> "Foo").
    static func normalizeIdentifier(_ name: String) -> String {
        guard name.hasPrefix("`"), name.hasSuffix("`"), name.count >= 2 else {
            return name
        }
        return String(name.dropFirst().dropLast())
    }

    static func isValidJSIdentifier(_ name: String) -> Bool {
        func isIdentifierPart(_ scalar: Unicode.Scalar, isStart: Bool) -> Bool {
            switch scalar {
            case "a"..."z", "A"..."Z", "_", "$":
                return true
            case "0"..."9":
                return !isStart
            default:
                return false
            }
        }
        guard let first = name.unicodeScalars.first, isIdentifierPart(first, isStart: true) else {
            return false
        }
        return name.unicodeScalars.dropFirst().allSatisfy { isIdentifierPart($0, isStart: false) }
    }
}

// MARK: - Lowering context

/// State shared by the export and import lowering passes: the analyzer (for
/// ad-hoc type resolution of attribute arguments), the external module index,
/// and the `SwiftType` -> `BridgeType` mapping.
final class LoweringContext {
    let moduleName: String
    let analyzer: SwiftAnalyzer
    let externalModuleIndex: ExternalModuleIndex
    let fileOrder: [String: Int]
    var usedExternalModules = Set<String>()
    private(set) var externalTypeModules: [String: String] = [:]

    init(
        moduleName: String,
        analyzer: SwiftAnalyzer,
        externalModuleIndex: ExternalModuleIndex,
        fileOrder: [String: Int]
    ) {
        self.moduleName = moduleName
        self.analyzer = analyzer
        self.externalModuleIndex = externalModuleIndex
        self.fileOrder = fileOrder
    }

    // MARK: Member order

    /// Orders members as the input declares them: members of the type body
    /// first, then members of extensions, each by file order and position.
    func sourceOrdered(_ members: [ExtractedFunc]) -> [ExtractedFunc] {
        func isInExtension(_ member: ExtractedFunc) -> Bool {
            var ancestor = Syntax(member.swiftDecl).parent
            while let current = ancestor {
                if current.is(ExtensionDeclSyntax.self) { return true }
                if current.isProtocol((any DeclGroupSyntax).self) { return false }
                ancestor = current.parent
            }
            return false
        }
        return members.enumerated().sorted { lhs, rhs in
            let lhsExtension = isInExtension(lhs.element)
            let rhsExtension = isInExtension(rhs.element)
            if lhsExtension != rhsExtension { return !lhsExtension }
            let lhsFile = lhs.element.sourceFilePath.flatMap { fileOrder[$0] } ?? Int.max
            let rhsFile = rhs.element.sourceFilePath.flatMap { fileOrder[$0] } ?? Int.max
            if lhsFile != rhsFile { return lhsFile < rhsFile }
            let lhsPosition = lhs.element.swiftDecl.position
            let rhsPosition = rhs.element.swiftDecl.position
            if lhsPosition != rhsPosition { return lhsPosition < rhsPosition }
            return lhs.offset < rhs.offset
        }.map(\.element)
    }

    // MARK: Names

    /// The qualified name used to call into Swift (e.g. "Networking.API.HTTPServer"):
    /// the type name prefixed by its `@JS`-annotated ancestors.
    func swiftCallName(for nominal: SwiftNominalTypeDeclaration) -> String {
        var path = [nominal.name]
        var ancestor = nominal.parent
        while let current = ancestor {
            if current.syntax.attributes.firstJSAttribute != nil {
                path.insert(current.name, at: 0)
            }
            ancestor = current.parent
        }
        return path.joined(separator: ".")
    }

    /// Computes the namespace inherited from `nominal` and its ancestors:
    /// `@JS` namespace enums (enums without cases) and, with
    /// `includeParentTypes`, `@JS` structs and classes. The innermost ancestor
    /// with an explicit `namespace:` argument prepends it and stops the walk.
    /// `useJSNames` uses the names exported to JavaScript instead of the Swift names.
    func namespace(
        from nominal: SwiftNominalTypeDeclaration?,
        includeParentTypes: Bool = false,
        useJSNames: Bool = false
    ) -> [String]? {
        var namespace: [String] = []
        var ancestor = nominal
        while let current = ancestor {
            defer { ancestor = current.parent }
            guard let jsAttribute = current.syntax.attributes.firstJSAttribute else { continue }
            switch current.kind {
            case .enum:
                let hasCases = current.syntax.memberBlock.members.contains { member in
                    member.decl.is(EnumCaseDeclSyntax.self)
                }
                guard !hasCases else { continue }
            case .struct, .class:
                guard includeParentTypes else { continue }
            case .actor, .protocol:
                continue
            }
            let name =
                useJSNames ? SwiftToSkeleton.extractJSNameArgument(from: jsAttribute) ?? current.name : current.name
            namespace.insert(name, at: 0)
            if let explicitNamespace = SwiftToSkeleton.extractNamespace(from: jsAttribute) {
                namespace = explicitNamespace + namespace
                break
            }
        }
        return namespace.isEmpty ? nil : namespace
    }

    // MARK: SwiftType -> BridgeType

    private static let jsTypedArrayNamesByElement: [String: String] = [
        "Int8": "JSInt8Array",
        "UInt8": "JSUint8Array",
        "Int16": "JSInt16Array",
        "UInt16": "JSUint16Array",
        "Int32": "JSInt32Array",
        "UInt32": "JSUint32Array",
        "Float": "JSFloat32Array",
        "Float32": "JSFloat32Array",
        "Double": "JSFloat64Array",
        "Float64": "JSFloat64Array",
    ]

    /// - Parameter allowsNoncopyable: Whether the position `type` appears in can hold a noncopyable type.
    ///   Optionals inherit it from where they appear. Any other enclosing type is copyable and turns it off.
    /// - Parameter allowsNonescapable: Whether the position `type` appears in can hold a nonescapable type.
    ///   No enclosing type inherits it.
    func bridgeType(
        for type: SwiftType,
        allowsNoncopyable: Bool,
        allowsNonescapable: Bool = false,
        anchor: some SyntaxProtocol,
        errors: inout [DiagnosticError]
    ) -> BridgeType? {
        switch type {
        case .nominal(let nominal):
            if let spanType = spanType(for: nominal) {
                guard allowsNonescapable else {
                    errors.append(
                        DiagnosticError(
                            node: anchor,
                            message:
                                "Nonescapable type '\(type)' is not supported in this position.",
                            hint:
                                "Use it as a parameter of a synchronous '@JSFunction' declaration, "
                                + "or use 'JSTypedArray' instead"
                        )
                    )
                    return nil
                }
                return spanType
            }
            return bridgeType(
                forNominal: nominal,
                allowsNoncopyable: allowsNoncopyable,
                anchor: anchor,
                errors: &errors
            )

        case .genericParameter(let parameter):
            return .generic(parameter.name)

        case .function(let functionType):
            return bridgeType(forFunction: functionType, anchor: anchor, errors: &errors)

        case .tuple(let elements) where elements.isEmpty:
            return .void

        case .tuple(let elements) where elements.count == 1 && elements[0].label == nil:
            return bridgeType(
                for: elements[0].type,
                allowsNoncopyable: allowsNoncopyable,
                anchor: anchor,
                errors: &errors
            )

        case .existential(let constraint):
            return bridgeType(for: constraint, allowsNoncopyable: false, anchor: anchor, errors: &errors)

        case .tuple, .metatype, .opaque, .composite, .inlineArray:
            return unsupported(type: type, anchor: anchor, errors: &errors)
        }
    }

    private func spanType(for nominal: SwiftNominalType) -> BridgeType? {
        let decl = nominal.nominalTypeDecl
        let name = decl.name.hasPrefix("Swift.") ? String(decl.name.dropFirst("Swift.".count)) : decl.name
        guard name == "Span" || name == "MutableSpan",
            decl.moduleName == "Swift" || decl.isUnresolvedTypePlaceholder,
            nominal.genericArguments.count == 1,
            let element = nominal.genericArguments[0].asNominalTypeDeclaration,
            let elementType = TypedArrayElement(swiftType: element.name)
        else {
            return nil
        }
        return .span(elementType, isMutable: name == "MutableSpan")
    }

    private func bridgeType(
        forNominal nominal: SwiftNominalType,
        allowsNoncopyable: Bool,
        anchor: some SyntaxProtocol,
        errors: inout [DiagnosticError]
    ) -> BridgeType? {
        let decl = nominal.nominalTypeDecl

        if decl.isUnresolvedTypePlaceholder {
            return unsupported(
                name: unresolvedSpelling(of: decl.name, in: anchor),
                anchor: anchor,
                errors: &errors
            )
        }

        if let known = decl.knownTypeKind {
            return bridgeType(
                forKnown: known,
                genericArguments: nominal.genericArguments,
                allowsNoncopyable: allowsNoncopyable,
                anchor: anchor,
                errors: &errors
            )
        }

        // When JavaScriptKit itself is being processed, it also declares `@JSClass` types of its own.
        let isLocalBridgedType =
            decl.moduleName == moduleName
            && SwiftToSkeleton.jsAttributeNames.contains { decl.syntax.attributes.hasAttribute(name: $0) }
        if decl.moduleName == "JavaScriptKit", !isLocalBridgedType {
            return bridgeType(
                forJavaScriptKit: decl.name,
                genericArguments: nominal.genericArguments,
                allowsNoncopyable: allowsNoncopyable,
                anchor: anchor,
                errors: &errors
            )
        }

        if decl.moduleName == moduleName {
            return bridgeType(forLocal: decl, allowsNoncopyable: allowsNoncopyable, anchor: anchor, errors: &errors)
        }

        return bridgeType(forExternal: decl, anchor: anchor, errors: &errors)
    }

    private func bridgeType(
        forKnown known: SwiftKnownTypeDeclKind,
        genericArguments: [SwiftType],
        allowsNoncopyable: Bool,
        anchor: some SyntaxProtocol,
        errors: inout [DiagnosticError]
    ) -> BridgeType? {
        switch known {
        case .bool: return .bool
        case .int: return .integer(.int)
        case .uint: return .integer(.uint)
        case .int8: return .integer(.int8)
        case .uint8: return .integer(.uint8)
        case .int16: return .integer(.int16)
        case .uint16: return .integer(.uint16)
        case .int32: return .integer(.int32)
        case .uint32: return .integer(.uint32)
        case .int64: return .integer(.int64)
        case .uint64: return .integer(.uint64)
        case .float: return .float
        case .double: return .double
        case .string: return .string
        case .void: return .void

        case .optional:
            guard let wrapped = genericArguments.first,
                let wrappedType = bridgeType(
                    for: wrapped,
                    allowsNoncopyable: allowsNoncopyable,
                    anchor: anchor,
                    errors: &errors
                )
            else { return nil }
            return .nullable(wrappedType, .null)

        case .array:
            guard let element = genericArguments.first,
                let elementType = bridgeType(for: element, allowsNoncopyable: false, anchor: anchor, errors: &errors)
            else { return nil }
            return .array(elementType)

        case .dictionary:
            guard genericArguments.count == 2 else {
                return unsupportedSpelling(anchor: anchor, errors: &errors)
            }
            guard
                let keyType = bridgeType(
                    for: genericArguments[0],
                    allowsNoncopyable: false,
                    anchor: anchor,
                    errors: &errors
                ),
                keyType == .string
            else {
                return unsupportedSpelling(anchor: anchor, errors: &errors)
            }
            guard
                let valueType = bridgeType(
                    for: genericArguments[1],
                    allowsNoncopyable: false,
                    anchor: anchor,
                    errors: &errors
                )
            else {
                return nil
            }
            return .dictionary(valueType)

        case .unsafeRawPointer:
            return .unsafePointer(.init(kind: .unsafeRawPointer))
        case .unsafeMutableRawPointer:
            return .unsafePointer(.init(kind: .unsafeMutableRawPointer))
        case .opaquePointer:
            return .unsafePointer(.init(kind: .opaquePointer))
        case .unsafePointer:
            return .unsafePointer(.init(kind: .unsafePointer, pointee: genericArguments.first?.description))
        case .unsafeMutablePointer:
            return .unsafePointer(.init(kind: .unsafeMutablePointer, pointee: genericArguments.first?.description))

        case .unsafeRawBufferPointer, .unsafeMutableRawBufferPointer,
            .unsafeBufferPointer, .unsafeMutableBufferPointer,
            .set,
            .foundationDataProtocol, .essentialsDataProtocol,
            .foundationData, .essentialsData,
            .foundationDate, .essentialsDate,
            .foundationUUID, .essentialsUUID,
            .foundationURL, .essentialsURL:
            return unsupportedSpelling(anchor: anchor, errors: &errors)
        }
    }

    private func bridgeType(
        forJavaScriptKit name: String,
        genericArguments: [SwiftType],
        allowsNoncopyable: Bool,
        anchor: some SyntaxProtocol,
        errors: inout [DiagnosticError]
    ) -> BridgeType? {
        switch name {
        case "JSObject":
            return .jsObject(nil)
        case "JSValue":
            return .jsValue
        case "JSPromise":
            return .jsObject(name)
        case "JSUniqueRef":
            return noncopyableType(
                .jsUniqueRef(nil),
                name: name,
                allowsNoncopyable: allowsNoncopyable,
                anchor: anchor,
                errors: &errors
            )
        case "JSUndefinedOr":
            guard let wrapped = genericArguments.first,
                let wrappedType = bridgeType(for: wrapped, allowsNoncopyable: false, anchor: anchor, errors: &errors)
            else { return nil }
            return .nullable(wrappedType, .undefined)
        case "JSTypedArray":
            guard let element = genericArguments.first?.asNominalTypeDeclaration,
                let typedArrayName = Self.jsTypedArrayNamesByElement[element.name]
            else {
                return unsupportedSpelling(anchor: anchor, errors: &errors)
            }
            return .jsObject(typedArrayName)
        case "JSTypedClosure":
            guard let signatureArgument = genericArguments.first,
                case .function = signatureArgument,
                let signatureType = bridgeType(
                    for: signatureArgument,
                    allowsNoncopyable: false,
                    anchor: anchor,
                    errors: &errors
                ),
                case .closure(let signature, false) = signatureType
            else {
                return unsupportedSpelling(anchor: anchor, errors: &errors)
            }
            return .closure(signature, useJSTypedClosure: true)
        default:
            return unsupported(name: name, anchor: anchor, errors: &errors)
        }
    }

    private func bridgeType(
        forFunction functionType: SwiftFunctionType,
        anchor: some SyntaxProtocol,
        errors: inout [DiagnosticError]
    ) -> BridgeType? {
        var parameters: [BridgeType] = []
        var consumingParameterIndices: [Int] = []
        for (index, parameter) in functionType.parameters.enumerated() {
            guard
                let parameterType = bridgeType(
                    for: parameter.type,
                    allowsNoncopyable: true,
                    anchor: anchor,
                    errors: &errors
                )
            else {
                return nil
            }
            if parameterType.isNoncopyable, parameter.convention == .inout {
                errors.append(
                    DiagnosticError(
                        node: anchor,
                        message: "Noncopyable closure parameters cannot be 'inout'.",
                        hint: "Use 'borrowing' or 'consuming' instead"
                    )
                )
                return nil
            }
            if parameterType.isNoncopyable, parameter.convention == .consuming {
                consumingParameterIndices.append(index)
            }
            parameters.append(parameterType)
        }
        guard
            let returnType = bridgeType(
                for: functionType.resultType,
                allowsNoncopyable: true,
                anchor: anchor,
                errors: &errors
            )
        else {
            return nil
        }

        let isAsync = functionType.isAsync
        if isAsync, !returnType.isAsyncResolvable {
            errors.append(
                DiagnosticError(
                    node: anchor,
                    message:
                        "Returning '\(returnType.swiftType)' from an async closure is not yet supported",
                    hint:
                        "Return a type lowerable through the async resolve ABI "
                        + "(String/Int/Bool/Double/Float/raw-value or case-only enum/@JS struct/JSObject/Optional/Array/Dictionary), "
                        + "or make the closure non-async."
                )
            )
            return nil
        }

        var isThrows = false
        if functionType.isThrowing {
            guard let thrownType = functionType.thrownTypedError,
                thrownType.asNominalTypeDeclaration?.name == "JSException"
            else {
                let spelled = functionType.thrownTypedError.map { "\($0)" } ?? "unspecified"
                errors.append(
                    DiagnosticError(
                        node: anchor,
                        message:
                            "Only JSException is supported for thrown type of Swift closures, "
                            + "got \(spelled)",
                        hint: "Annotate the closure as `throws(JSException)`"
                    )
                )
                return nil
            }
            isThrows = true
        }

        return .closure(
            ClosureSignature(
                parameters: parameters,
                consumingParameterIndices: consumingParameterIndices,
                returnType: returnType,
                moduleName: moduleName,
                isAsync: isAsync,
                isThrows: isThrows
            ),
            useJSTypedClosure: false
        )
    }

    private func noncopyableType(
        _ bridgeType: BridgeType,
        name: String,
        allowsNoncopyable: Bool,
        anchor: some SyntaxProtocol,
        errors: inout [DiagnosticError]
    ) -> BridgeType? {
        guard allowsNoncopyable else {
            errors.append(
                DiagnosticError(
                    node: anchor,
                    message: "Noncopyable type '\(name)' is not supported in this position.",
                    hint:
                        "Use '\(name)' or '\(name)?' as a parameter or return type of a function or closure, "
                        + "or use 'JSObject' instead"
                )
            )
            return nil
        }
        return bridgeType
    }

    private func bridgeType(
        forLocal decl: SwiftNominalTypeDeclaration,
        allowsNoncopyable: Bool,
        anchor: some SyntaxProtocol,
        errors: inout [DiagnosticError]
    ) -> BridgeType? {
        let callName = swiftCallName(for: decl)
        let attributes = decl.syntax.attributes

        if attributes.hasAttribute(name: "JSClass") {
            if let generics = decl.syntax.asProtocol((any WithGenericParametersSyntax).self)?.genericParameterClause {
                errors.append(
                    DiagnosticError(
                        node: anchor,
                        message:
                            "Generic @JSClass type '\(decl.name)\(generics.trimmedDescription)' is not supported here.",
                        hint: "Use 'JSObject' and wrap it with 'init(unsafelyWrapping:)'"
                    )
                )
                return nil
            }
            if let structDecl = decl.syntax.as(StructDeclSyntax.self), structDecl.isNoncopyable {
                return noncopyableType(
                    .jsUniqueRef(callName),
                    name: decl.name,
                    allowsNoncopyable: allowsNoncopyable,
                    anchor: anchor,
                    errors: &errors
                )
            }
            return .jsObject(callName)
        }

        switch decl.kind {
        case .protocol:
            return .swiftProtocol(callName)

        case .enum:
            guard let enumDecl = decl.syntax.as(EnumDeclSyntax.self) else {
                return unsupported(name: decl.name, anchor: anchor, errors: &errors)
            }
            if let jsAttribute = attributes.firstJSAttribute,
                let aliasTarget = SwiftToSkeleton.extractAliasTarget(from: jsAttribute)
            {
                return aliasType(target: aliasTarget, swiftCallName: callName, anchor: anchor, errors: &errors)
            }
            let rawTypeString = enumDecl.inheritanceClause?.inheritedTypes.first { inheritedType in
                SwiftEnumRawType.supportedTypeNames.contains(inheritedType.type.trimmedDescription)
            }?.type.trimmedDescription
            if let rawType = SwiftEnumRawType(rawTypeString) {
                return .rawValueEnum(callName, rawType)
            }
            let caseDecls = enumDecl.memberBlock.members.compactMap {
                $0.decl.as(EnumCaseDeclSyntax.self)
            }
            if caseDecls.isEmpty {
                return .namespaceEnum(callName)
            }
            let hasAssociatedValues = caseDecls.contains { caseDecl in
                caseDecl.elements.contains { element in
                    !(element.parameterClause?.parameters.isEmpty ?? true)
                }
            }
            return hasAssociatedValues ? .associatedValueEnum(callName) : .caseEnum(callName)

        case .struct:
            if let jsAttribute = attributes.firstJSAttribute,
                let aliasTarget = SwiftToSkeleton.extractAliasTarget(from: jsAttribute)
            {
                return aliasType(target: aliasTarget, swiftCallName: callName, anchor: anchor, errors: &errors)
            }
            return .swiftStruct(callName)

        case .class, .actor:
            if let jsAttribute = attributes.firstJSAttribute,
                let aliasTarget = SwiftToSkeleton.extractAliasTarget(from: jsAttribute)
            {
                return aliasType(target: aliasTarget, swiftCallName: callName, anchor: anchor, errors: &errors)
            }
            return .swiftHeapObject(callName)
        }
    }

    private func bridgeType(
        forExternal decl: SwiftNominalTypeDeclaration,
        anchor: some SyntaxProtocol,
        errors: inout [DiagnosticError]
    ) -> BridgeType? {
        externalType(for: decl, anchor: anchor, errors: &errors)?.bridgeType
    }

    private func externalType(
        for decl: SwiftNominalTypeDeclaration,
        anchor: some SyntaxProtocol,
        errors: inout [DiagnosticError]
    ) -> ExternalModuleIndex.ExternalType? {
        var path = [decl.name]
        var ancestor = decl.parent
        while let current = ancestor {
            path.insert(current.name, at: 0)
            ancestor = current.parent
        }
        let dotPath = path.joined(separator: ".")

        // Preserve the ambiguity diagnostic for unqualified references to a
        // name exported by several dependency modules. The source spelling
        // decides: a module-qualified reference is unambiguous.
        let spelling = anchor.trimmedDescription
        let isQualifiedSpelling =
            spelling.hasPrefix("\(decl.moduleName).") || spelling.contains(".\(decl.moduleName).")

        let lookupResult: ExternalModuleIndex.LookupResult?
        if isQualifiedSpelling {
            lookupResult = externalModuleIndex.lookup(dotPath: dotPath, module: decl.moduleName)
        } else {
            lookupResult = externalModuleIndex.lookup(dotPath: dotPath)
        }

        guard let lookupResult else {
            _ = unsupported(name: decl.name, anchor: anchor, errors: &errors)
            return nil
        }
        switch lookupResult {
        case .unique(let externalType):
            usedExternalModules.insert(externalType.moduleName)
            return ExternalModuleIndex.ExternalType(
                moduleName: externalType.moduleName,
                bridgeType: externalType.bridgeType.mapTypeNames {
                    self.storedName(ofExternalTypeNamed: $0, in: externalType.moduleName)
                },
                isGenericBridgeableProtocol: externalType.isGenericBridgeableProtocol
            )
        case .ambiguous(let candidates):
            let moduleNames = candidates.map(\.moduleName).sorted().joined(separator: ", ")
            errors.append(
                DiagnosticError(
                    node: anchor,
                    message: "ambiguous use of '\(spelling)'",
                    hint:
                        "'\(dotPath)' is exported by multiple dependency modules: \(moduleNames). "
                        + "Qualify with a module name (e.g. '<Module>.\(dotPath)') to disambiguate."
                )
            )
            return nil
        }
    }

    /// The ``ExternalTypeName`` for a type that `moduleName` refers to as `name`. It is qualified only when
    /// the bare name means something else here, because `Module.Name` does not compile if the other module
    /// also declares a type with the name of the module.
    private func storedName(ofExternalTypeNamed name: String, in moduleName: String) -> String {
        let owner = externalModuleIndex.typeResolver.resolve(name, in: moduleName) ?? (moduleName, name)
        if case .unique(let match) = externalModuleIndex.lookup(dotPath: owner.name),
            match.moduleName == owner.moduleName,
            resolveNominal("\(raw: owner.name)")?.moduleName != self.moduleName
        {
            externalTypeModules[owner.name] = owner.moduleName
            return owner.name
        }
        return ExternalTypeName.qualified(owner.name, in: owner.moduleName)
    }

    func aliasType(
        target aliasTarget: TypeSyntax,
        swiftCallName: String,
        anchor: some SyntaxProtocol,
        errors: inout [DiagnosticError]
    ) -> BridgeType? {
        func diagnoseChainedAlias() -> BridgeType? {
            errors.append(
                DiagnosticError(
                    node: anchor,
                    message: "`@JS(as:)` target must be a `@JS` type, not another `@JS(as:)` type",
                    hint: "Use the underlying `@JS` type directly"
                )
            )
            return nil
        }
        guard let targetSwiftType = try? analyzer.resolveType(aliasTarget),
            !targetSwiftType.isUnresolvedTypePlaceholder
        else {
            return unsupported(name: aliasTarget.trimmedDescription, anchor: anchor, errors: &errors)
        }
        if let targetDecl = targetSwiftType.asNominalTypeDeclaration,
            let targetJSAttribute = targetDecl.syntax.attributes.firstJSAttribute,
            SwiftToSkeleton.extractAliasTarget(from: targetJSAttribute) != nil
        {
            return diagnoseChainedAlias()
        }
        guard
            let targetType = bridgeType(for: targetSwiftType, allowsNoncopyable: false, anchor: anchor, errors: &errors)
        else {
            return nil
        }
        if case .alias = targetType {
            // Alias declared in another module.
            return diagnoseChainedAlias()
        }
        if case .swiftProtocol = targetType {
            errors.append(
                DiagnosticError(
                    node: anchor,
                    message: "`@JS(as:)` cannot target a `@JS protocol`"
                )
            )
            return nil
        }
        return .alias(name: swiftCallName, underlying: targetType)
    }

    // MARK: Protocol constraints

    func resolveNominal(_ type: TypeSyntax) -> SwiftNominalTypeDeclaration? {
        guard let swiftType = try? analyzer.resolveType(type),
            !swiftType.isUnresolvedTypePlaceholder,
            let decl = swiftType.asNominalTypeDeclaration,
            !decl.isUnresolvedTypePlaceholder
        else { return nil }
        return decl
    }

    func resolveExternalType(_ decl: SwiftNominalTypeDeclaration) -> ExternalModuleIndex.ExternalType? {
        guard decl.moduleName != moduleName, decl.moduleName != "JavaScriptKit", decl.knownTypeKind == nil else {
            return nil
        }
        var scratchErrors: [DiagnosticError] = []
        return externalType(for: decl, anchor: decl.syntax, errors: &scratchErrors)
    }

    static func isBridgeableGenericConstraint(_ constraint: String) -> Bool {
        constraint == "BridgedSwiftGenericBridgeable"
            || constraint == "JavaScriptKit.BridgedSwiftGenericBridgeable"
    }

    /// The name of the `@JS` protocol `type` refers to, or nil when it is
    /// not a `@JS` protocol of this module or a dependency.
    func resolveJSProtocolConstraint(for type: TypeSyntax) -> String? {
        guard let decl = resolveNominal(type) else { return nil }
        if decl.moduleName == moduleName {
            guard decl.kind == .protocol, decl.syntax.attributes.hasJSAttribute() else { return nil }
            return decl.name
        }
        if case .swiftProtocol(let name) = resolveExternalType(decl)?.bridgeType {
            return name
        }
        return nil
    }

    /// Whether `type` is, or refines, `BridgedSwiftGenericBridgeable`.
    func inheritsGenericBridgeability(for type: TypeSyntax, visited: Set<SyntaxIdentifier> = []) -> Bool {
        if Self.isBridgeableGenericConstraint(type.trimmedDescription) { return true }
        guard let decl = resolveNominal(type) else { return false }
        if decl.moduleName == moduleName {
            guard decl.kind == .protocol, !visited.contains(decl.syntax.id) else { return false }
            return (decl.syntax.inheritanceClause?.inheritedTypes ?? []).contains {
                inheritsGenericBridgeability(for: $0.type, visited: visited.union([decl.syntax.id]))
            }
        }
        return resolveExternalType(decl)?.isGenericBridgeableProtocol == true
    }

    enum GenericConstraintParseResult {
        case parsed(GenericParameter)
        case failed(message: String)
    }

    func parseGenericParameterConstraints(
        _ genericParam: GenericParameterSyntax,
        attributeName: String
    ) -> GenericConstraintParseResult {
        let paramName = genericParam.name.text
        guard let inheritedType = genericParam.inheritedType else {
            return .failed(
                message:
                    "Generic parameter '\(paramName)' must be constrained to 'BridgedSwiftGenericBridgeable' to be used with \(attributeName)."
            )
        }
        let elements: [TypeSyntax]
        if let composition = inheritedType.as(CompositionTypeSyntax.self) {
            elements = composition.elements.map { TypeSyntax($0.type) }
        } else {
            elements = [inheritedType]
        }
        var hasBridgeableConstraint = false
        var constraints: [String] = []
        var swiftConstraints: [String] = []
        for element in elements {
            if Self.isBridgeableGenericConstraint(element.trimmedDescription) {
                hasBridgeableConstraint = true
                continue
            }
            guard let protocolName = resolveJSProtocolConstraint(for: element) else {
                return .failed(
                    message:
                        "Generic parameter '\(paramName)' has unsupported constraint '\(element.trimmedDescription)'. "
                        + "Constraints on generic \(attributeName) declarations must be 'BridgedSwiftGenericBridgeable', "
                        + "optionally composed with '@JS' protocols (e.g. '\(paramName): BridgedSwiftGenericBridgeable & MyProtocol')."
                )
            }
            hasBridgeableConstraint = hasBridgeableConstraint || inheritsGenericBridgeability(for: element)
            if !constraints.contains(protocolName) {
                constraints.append(protocolName)
            }
            let swiftConstraint =
                element.is(MemberTypeSyntax.self)
                ? element.trimmedDescription : ExternalTypeName.swiftSpelling(protocolName)
            if !swiftConstraints.contains(swiftConstraint) {
                swiftConstraints.append(swiftConstraint)
            }
        }
        guard hasBridgeableConstraint else {
            let suggested = (["BridgedSwiftGenericBridgeable"] + swiftConstraints).joined(separator: " & ")
            return .failed(
                message:
                    "Generic parameter '\(paramName)' is missing the 'BridgedSwiftGenericBridgeable' constraint. "
                    + "Write '\(paramName): \(suggested)' to combine it with '@JS' protocol constraints on \(attributeName) declarations."
            )
        }
        return .parsed(GenericParameter(name: paramName, constraints: constraints, swiftConstraints: swiftConstraints))
    }

    // MARK: Diagnostics helpers

    /// Recovers the source spelling of an unresolved name from the anchoring
    /// type syntax, so `Foundation.URL` is reported as written rather than as
    /// the bare `URL` recorded on the placeholder.
    private func unresolvedSpelling(of name: String, in anchor: some SyntaxProtocol) -> String {
        if let memberType = Syntax(anchor).as(MemberTypeSyntax.self), memberType.name.text == name {
            return memberType.trimmedDescription
        }
        let finder = MemberTypeSpellingFinder(name: name)
        finder.walk(Syntax(anchor))
        return finder.spelling ?? name
    }

    private func unsupported(
        type: SwiftType,
        anchor: some SyntaxProtocol,
        errors: inout [DiagnosticError]
    ) -> BridgeType? {
        unsupported(name: "\(type)", anchor: anchor, errors: &errors)
    }

    private func unsupportedSpelling(
        anchor: some SyntaxProtocol,
        errors: inout [DiagnosticError]
    ) -> BridgeType? {
        unsupported(name: anchor.trimmedDescription, anchor: anchor, errors: &errors)
    }

    func unsupported(
        name: String,
        anchor: some SyntaxProtocol,
        errors: inout [DiagnosticError]
    ) -> BridgeType? {
        errors.append(
            DiagnosticError(
                node: anchor,
                message: "Unsupported type '\(name)'.",
                hint:
                    "Only primitive types, types defined in the same module, and "
                    + "`@JS` types from dependency targets that apply the BridgeJS plugin are allowed"
            )
        )
        return nil
    }
}

private final class MemberTypeSpellingFinder: SyntaxAnyVisitor {
    let name: String
    var spelling: String?

    init(name: String) {
        self.name = name
        super.init(viewMode: .sourceAccurate)
    }

    override func visit(_ node: MemberTypeSyntax) -> SyntaxVisitorContinueKind {
        if spelling == nil, node.name.text == name {
            spelling = node.trimmedDescription
            return .skipChildren
        }
        return .visitChildren
    }
}

/// Collects the non-protocol declarations and extensions that declare conformances.
private final class InheritingDeclCollector: SyntaxVisitor {
    private(set) var declarations: [any DeclGroupSyntax] = []

    private func record(_ node: some DeclGroupSyntax) -> SyntaxVisitorContinueKind {
        if node.inheritanceClause != nil {
            declarations.append(node)
        }
        return .visitChildren
    }

    override func visit(_ node: ClassDeclSyntax) -> SyntaxVisitorContinueKind { record(node) }
    override func visit(_ node: StructDeclSyntax) -> SyntaxVisitorContinueKind { record(node) }
    override func visit(_ node: EnumDeclSyntax) -> SyntaxVisitorContinueKind { record(node) }
    override func visit(_ node: ActorDeclSyntax) -> SyntaxVisitorContinueKind { record(node) }
    override func visit(_ node: ExtensionDeclSyntax) -> SyntaxVisitorContinueKind { record(node) }
    override func visit(_ node: ProtocolDeclSyntax) -> SyntaxVisitorContinueKind { .skipChildren }
    override func visit(_ node: FunctionDeclSyntax) -> SyntaxVisitorContinueKind { .skipChildren }
}

final class JSAttributeFinder: SyntaxVisitor {
    private(set) var found = false

    override func visit(_ node: AttributeSyntax) -> SyntaxVisitorContinueKind {
        if node.attributeNameText == "JS" {
            found = true
        }
        return .skipChildren
    }
}

// MARK: - Attribute helpers

extension AttributeSyntax {
    /// The attribute name as text when it is a simple identifier (e.g. "JS", "JSFunction").
    var attributeNameText: String? {
        attributeName.as(IdentifierTypeSyntax.self)?.name.text
    }
}

extension AttributeListSyntax {
    func hasJSAttribute() -> Bool {
        firstJSAttribute != nil
    }

    var firstJSAttribute: AttributeSyntax? {
        firstAttribute(named: "JS")
    }

    func firstAttribute(named name: String) -> AttributeSyntax? {
        first(where: { $0.as(AttributeSyntax.self)?.attributeNameText == name })?.as(AttributeSyntax.self)
    }

    /// Returns true if any attribute has the given name (e.g. "JSClass").
    func hasAttribute(name: String) -> Bool {
        firstAttribute(named: name) != nil
    }

    func hasJSFamilyAttribute() -> Bool {
        contains { element in
            guard let name = element.as(AttributeSyntax.self)?.attributeNameText else { return false }
            return SwiftToSkeleton.jsAttributeNames.contains(name)
        }
    }
}

extension SyntaxProtocol {
    /// The nearest type or extension declaration that contains this node.
    var enclosingDeclGroup: Syntax? {
        var ancestor = parent
        while let current = ancestor {
            if current.isProtocol((any DeclGroupSyntax).self) { return current }
            ancestor = current.parent
        }
        return nil
    }
}

extension DeclModifierListSyntax {
    var containsStaticOrClass: Bool {
        contains { modifier in
            modifier.name.tokenKind == .keyword(.static) || modifier.name.tokenKind == .keyword(.class)
        }
    }
}

extension ExtractedFunc {
    /// The attribute list of the originating declaration, when it has one.
    var declAttributeList: AttributeListSyntax? {
        swiftDecl.asProtocol((any WithAttributesSyntax).self)?.attributes
    }
}

// MARK: - Shared syntax extraction helpers

extension SwiftToSkeleton {
    static func extractJSNameArgument(from jsAttribute: AttributeSyntax) -> String? {
        guard let arguments = jsAttribute.arguments?.as(LabeledExprListSyntax.self),
            let nameArg = arguments.first,
            nameArg.label == nil,
            let stringLiteral = nameArg.expression.as(StringLiteralExprSyntax.self),
            stringLiteral.segments.count == 1,
            let name = stringLiteral.segments.first?.as(StringSegmentSyntax.self)?.content.text
        else {
            return nil
        }
        return name
    }

    static func extractNamespace(from jsAttribute: AttributeSyntax) -> [String]? {
        guard let arguments = jsAttribute.arguments?.as(LabeledExprListSyntax.self) else {
            return nil
        }
        guard let namespaceArg = arguments.first(where: { $0.label?.text == "namespace" }),
            let stringLiteral = namespaceArg.expression.as(StringLiteralExprSyntax.self),
            let namespaceString = stringLiteral.segments.first?.as(StringSegmentSyntax.self)?.content.text
        else {
            return nil
        }
        return namespaceString.split(separator: ".").map(String.init)
    }

    static func extractEnumStyle(from jsAttribute: AttributeSyntax) -> EnumEmitStyle? {
        guard let arguments = jsAttribute.arguments?.as(LabeledExprListSyntax.self),
            let styleArg = arguments.first(where: { $0.label?.text == "enumStyle" })
        else {
            return nil
        }
        let text = styleArg.expression.trimmedDescription
        if text.contains("tsEnum") {
            return .tsEnum
        }
        if text.contains("const") {
            return .const
        }
        return nil
    }

    static func extractIdentityMode(from jsAttribute: AttributeSyntax) -> Bool? {
        guard let arguments = jsAttribute.arguments?.as(LabeledExprListSyntax.self),
            let identityArg = arguments.first(where: { $0.label?.text == "identityMode" })
        else { return nil }
        let text = identityArg.expression.trimmedDescription
        return text == "true"
    }

    static func extractAliasTarget(from jsAttribute: AttributeSyntax) -> TypeSyntax? {
        guard
            let arguments = jsAttribute.arguments?.as(LabeledExprListSyntax.self),
            let asArg = arguments.first(where: { $0.label?.text == "as" }),
            let memberAccess = asArg.expression.as(MemberAccessExprSyntax.self),
            memberAccess.declName.baseName.text == "self",
            let base = memberAccess.base
        else {
            return nil
        }
        return TypeSyntax(stringLiteral: base.trimmedDescription)
    }

    /// Returns the doc comment (`///` or `/** */`) attached to a declaration, with
    /// markers stripped and DocC field lists (`- Parameters:`, `- Returns:`) preserved.
    static func extractDocumentation(from node: some SyntaxProtocol) -> String? {
        var run: [String] = []
        for piece in node.leadingTrivia {
            switch piece {
            case .docLineComment(let text):
                var line = Substring(text)
                if line.hasPrefix("///") { line = line.dropFirst(3) }
                if line.first == " " { line = line.dropFirst() }
                if line.last == "\r" { line = line.dropLast() }
                run.append(String(line))
            case .docBlockComment(let text):
                run.append(contentsOf: stripBlockComment(text))
            case .newlines(let count), .carriageReturns(let count), .carriageReturnLineFeeds(let count):
                if count >= 2 { run.removeAll() }
            case .lineComment, .blockComment:
                run.removeAll()
            default:
                continue
            }
        }
        // Trim boundary blank lines so line (`///`) and block (`/** */`) comments
        // produce a consistent skeleton value.
        while run.first?.trimmingCharacters(in: .whitespaces).isEmpty == true { run.removeFirst() }
        while run.last?.trimmingCharacters(in: .whitespaces).isEmpty == true { run.removeLast() }
        return run.isEmpty ? nil : run.joined(separator: "\n")
    }

    private static func stripBlockComment(_ text: String) -> [String] {
        var body = Substring(text)
        if body.hasPrefix("/**") { body = body.dropFirst(3) }
        if body.hasSuffix("*/") { body = body.dropLast(2) }
        return body.split(separator: "\n", omittingEmptySubsequences: false).map { raw -> String in
            var line = raw[...]
            if line.last == "\r" { line = line.dropLast() }
            while let first = line.first, first == " " || first == "\t" { line = line.dropFirst() }
            if line.first == "*" {
                line = line.dropFirst()
                if line.first == " " { line = line.dropFirst() }
            }
            return String(line)
        }
    }
}

extension StructDeclSyntax {
    var isNoncopyable: Bool {
        (inheritanceClause?.inheritedTypes ?? []).contains { inherited in
            let suppressed = inherited.type.as(SuppressedTypeSyntax.self)?.type.trimmedDescription
            return suppressed == "Copyable" || suppressed == "Swift.Copyable"
        }
    }
}
