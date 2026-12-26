import SwiftSyntax
import SwiftSyntaxBuilder
#if canImport(BridgeJSUtilities)
import BridgeJSUtilities
#endif
#if canImport(BridgeJSSkeleton)
import BridgeJSSkeleton
#endif

enum GenericConstraintParseResult {
    case parsed(GenericParameter)
    case failed(message: String)
}

/// Outcome of attempting to resolve a type as a reference to a generic parameter.
enum GenericParameterResolution {
    case resolved(BridgeType)
    /// A non-nil message is a hard diagnostic; `nil` means the type isn't generic
    /// and the caller should fall back to normal type resolution.
    case rejected(String?)
}

func resolveGenericTypeReference(
    for type: TypeSyntax,
    genericParameterNames: [String]
) -> GenericParameterResolution {
    if let identifier = type.as(IdentifierTypeSyntax.self),
        identifier.genericArgumentClause == nil,
        genericParameterNames.contains(identifier.name.text)
    {
        return .resolved(.generic(identifier.name.text))
    }
    if let wrapped = wrappedGenericBridgeType(for: type, genericParameterNames: genericParameterNames) {
        return .resolved(wrapped)
    }
    if !genericParameterNames.isEmpty,
        let wrapped = wrappedGenericParameter(in: type, genericParameterNames: genericParameterNames)
    {
        return .rejected(
            "Generic parameter '\(wrapped)' may only be used as a bare type; wrapping it beyond 'T?', '[T]' and '[String: T]' is not supported."
        )
    }
    return .rejected(nil)
}

private func wrappedGenericParameter(
    in type: TypeSyntax,
    genericParameterNames: [String]
) -> String? {
    for token in type.tokens(viewMode: .sourceAccurate) {
        if case .identifier(let text) = token.tokenKind, genericParameterNames.contains(text) {
            return text
        }
    }
    return nil
}

private func wrappedGenericBridgeType(
    for type: TypeSyntax,
    genericParameterNames: [String]
) -> BridgeType? {
    func bareGenericName(_ inner: TypeSyntax) -> String? {
        guard let identifier = inner.as(IdentifierTypeSyntax.self),
            identifier.genericArgumentClause == nil,
            genericParameterNames.contains(identifier.name.text)
        else {
            return nil
        }
        return identifier.name.text
    }
    if let arrayType = type.as(ArrayTypeSyntax.self), let name = bareGenericName(arrayType.element) {
        return .array(.generic(name))
    }
    if let optionalType = type.as(OptionalTypeSyntax.self), let name = bareGenericName(optionalType.wrappedType) {
        return .nullable(.generic(name), .null)
    }
    if let dictType = type.as(DictionaryTypeSyntax.self),
        let keyIdentifier = dictType.key.as(IdentifierTypeSyntax.self),
        keyIdentifier.genericArgumentClause == nil,
        keyIdentifier.name.text == "String",
        let name = bareGenericName(dictType.value)
    {
        return .dictionary(.generic(name))
    }
    return nil
}

/// Builds BridgeJS skeletons from Swift source files using SwiftSyntax walk for API collection.
///
/// This is a shared entry point for producing:
/// - exported skeletons from `@JS` declarations
/// - imported skeletons from `@JSFunction/@JSGetter/@JSSetter/@JSClass` macro signatures
public final class SwiftToSkeleton {
    public let progress: ProgressReporting
    public let moduleName: String
    public let exposeToGlobal: Bool
    public let identityMode: String?

    let typeDeclResolver: TypeDeclResolver
    let externalModuleIndex: ExternalModuleIndex

    private var sourceFiles: [(sourceFile: SourceFileSyntax, inputFilePath: String)] = []
    private var usedExternalModules = Set<String>()
    private let javaScriptModuleExists: (String) throws -> Bool
    private var validatedJavaScriptModulePaths = Set<String>()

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
        self.typeDeclResolver = TypeDeclResolver()
        self.externalModuleIndex = externalModuleIndex

        // Index known types provided by JavaScriptKit
        self.typeDeclResolver.addSourceFile(
            """
            @JSClass struct JSPromise {}
            @JSClass struct JSInt8Array {}
            @JSClass struct JSUint8Array {}
            @JSClass struct JSInt16Array {}
            @JSClass struct JSUint16Array {}
            @JSClass struct JSInt32Array {}
            @JSClass struct JSUint32Array {}
            @JSClass struct JSFloat32Array {}
            @JSClass struct JSFloat64Array {}
            """
        )
    }

    public func addSourceFile(_ sourceFile: SourceFileSyntax, inputFilePath: String) {
        self.typeDeclResolver.addSourceFile(sourceFile)
        sourceFiles.append((sourceFile, inputFilePath))
    }

    private func resolveDeferredExtensions(_ exportCollectors: [ExportSwiftAPICollector]) {
        var pendingExtensions = exportCollectors.flatMap { collector in
            collector.deferredExtensions.map { (owner: collector, declaration: $0) }
        }
        var previousCount: Int
        // An extended type might be defined in another extension, so keep resolving until no more progress is made.
        repeat {
            previousCount = pendingExtensions.count
            var nextPendingExtensions: [(owner: ExportSwiftAPICollector, declaration: ExtensionDeclSyntax)] = []
            for pending in pendingExtensions {
                if !resolveExtension(pending.declaration, in: exportCollectors) {
                    nextPendingExtensions.append(pending)
                }
            }
            pendingExtensions = nextPendingExtensions
        } while pendingExtensions.count < previousCount
        for pending in pendingExtensions {
            pending.owner.diagnoseUnresolvedExtension(pending.declaration)
        }
    }

    private func resolveExtension(
        _ declaration: ExtensionDeclSyntax,
        in exportCollectors: [ExportSwiftAPICollector]
    ) -> Bool {
        for collector in exportCollectors {
            if collector.resolveExtension(declaration) {
                return true
            }
        }
        return false
    }

    public func finalize() throws -> BridgeJSSkeleton {
        var perSourceErrors: [(inputFilePath: String, errors: [DiagnosticError])] = []
        var importedFiles: [ImportedFileSkeleton] = []
        var exported = ExportedSkeleton(
            functions: [],
            classes: [],
            enums: [],
            exposeToGlobal: exposeToGlobal,
            identityMode: identityMode
        )
        var exportCollectors: [ExportSwiftAPICollector] = []

        for (sourceFile, inputFilePath) in sourceFiles {
            progress.print("Processing \(inputFilePath)")

            let exportCollector = ExportSwiftAPICollector(parent: self)
            exportCollector.walk(sourceFile)
            exportCollectors.append(exportCollector)

            let typeNameCollector = ImportSwiftMacrosJSImportTypeNameCollector(viewMode: .sourceAccurate)
            typeNameCollector.walk(sourceFile)
            let importCollector = ImportSwiftMacrosAPICollector(
                inputFilePath: inputFilePath,
                knownJSClassNames: typeNameCollector.typeNames,
                parent: self
            )
            importCollector.walk(sourceFile)

            let importOrigins =
                importCollector.importedFunctions.compactMap(\.from)
                + importCollector.importedTypes.compactMap(\.from)
                + importCollector.importedGlobalGetters.compactMap(\.from)
            // Only snippet paths are validated here. Bare module specifiers are resolved
            // by the JavaScript host (a bundler, an import map, or Node's `node_modules`
            // lookup), so there is nothing we can check without rejecting setups that
            // legitimately work.
            let snippetPaths = Set(importOrigins.compactMap(\.snippetPath))
            for path in snippetPaths.sorted() {
                if validatedJavaScriptModulePaths.contains(path) {
                    continue
                }
                let pathNode = importCollector.importedModulePathNodes[path] ?? Syntax(sourceFile)
                guard path.hasPrefix("/") else {
                    importCollector.errors.append(
                        DiagnosticError(
                            node: pathNode,
                            message: "JavaScript snippet paths must start with '/' to indicate the Swift target root: "
                                + "'\(path)'. For an external module, use 'from: .module(\"\(path)\")' instead."
                        )
                    )
                    continue
                }
                guard !path.split(separator: "/").contains("..") else {
                    importCollector.errors.append(
                        DiagnosticError(
                            node: pathNode,
                            message: "JavaScript snippet paths must not contain '..': '\(path)'."
                        )
                    )
                    continue
                }
                let lowercasedPath = path.lowercased()
                guard lowercasedPath.hasSuffix(".js") || lowercasedPath.hasSuffix(".mjs") else {
                    importCollector.errors.append(
                        DiagnosticError(
                            node: pathNode,
                            message: "JavaScript snippets must use a '.js' or '.mjs' extension: '\(path)'."
                        )
                    )
                    continue
                }
                guard try javaScriptModuleExists(path) else {
                    importCollector.errors.append(
                        DiagnosticError(
                            node: pathNode,
                            message: "JavaScript snippet file was not found at '\(path)'."
                        )
                    )
                    continue
                }
                validatedJavaScriptModulePaths.insert(path)
            }

            let importErrorsFatal = importCollector.errors.filter {
                $0.severity == .error && !$0.message.contains("Unsupported type '")
            }
            let fileWarnings = importCollector.errors.filter { $0.severity == .warning }
            warnings.append(contentsOf: fileWarnings.map { (file: inputFilePath, diagnostic: $0) })
            if !importErrorsFatal.isEmpty {
                perSourceErrors.append(
                    (inputFilePath: inputFilePath, errors: importErrorsFatal)
                )
            }

            let importedFile = ImportedFileSkeleton(
                functions: importCollector.importedFunctions,
                types: importCollector.importedTypes,
                globalGetters: importCollector.importedGlobalGetters
            )
            if !importedFile.isEmpty {
                importedFiles.append(importedFile)
            }
        }

        // Resolve extensions against all collectors. This needs to happen at this point so we can resolve both same file and cross file extensions.
        resolveDeferredExtensions(exportCollectors)

        // We have to collect diagnostics after all deferred extensions are resolved, since they could generate some.
        for ((_, inputFilePath), exportCollector) in zip(sourceFiles, exportCollectors) {
            let exportErrors = exportCollector.errors.filter { $0.severity == .error }
            let fileWarnings = exportCollector.errors.filter { $0.severity == .warning }
            warnings.append(contentsOf: fileWarnings.map { (file: inputFilePath, diagnostic: $0) })
            if !exportErrors.isEmpty {
                perSourceErrors.append(
                    (inputFilePath: inputFilePath, errors: exportErrors)
                )
            }
        }

        for collector in exportCollectors {
            collector.finalize(&exported)
        }

        perSourceErrors.append(contentsOf: diagnoseProtocolConformances(in: exported))

        if !perSourceErrors.isEmpty {
            let diagnostics = perSourceErrors.flatMap { inputFilePath, errors in
                errors.map { (file: inputFilePath, diagnostic: $0) }
            }
            throw BridgeJSCoreDiagnosticError(diagnostics: diagnostics)
        }
        let importedSkeleton: ImportedModuleSkeleton? = {
            let module = ImportedModuleSkeleton(children: importedFiles)
            if module.children.allSatisfy({ $0.functions.isEmpty && $0.types.isEmpty && $0.globalGetters.isEmpty }) {
                return nil
            }
            return module
        }()

        let exportedSkeleton: ExportedSkeleton? = exported.isEmpty ? nil : exported
        return BridgeJSSkeleton(
            moduleName: moduleName,
            exported: exportedSkeleton,
            imported: importedSkeleton,
            usedExternalModules: usedExternalModules.sorted()
        )
    }

    private func diagnoseProtocolConformances(
        in exported: ExportedSkeleton
    ) -> [(inputFilePath: String, errors: [DiagnosticError])] {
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
        var diagnostics: [(inputFilePath: String, errors: [DiagnosticError])] = []
        for declaration in typeDeclResolver.declarationsWithInheritance where !declaration.is(ProtocolDeclSyntax.self) {
            let extendedType = declaration.as(ExtensionDeclSyntax.self)?.extendedType
            let target = extendedType.flatMap { typeDeclResolver.resolveExtensionTarget($0) }
            let classDecl = declaration.as(ClassDeclSyntax.self) ?? target?.as(ClassDeclSyntax.self)
            if classDecl?.attributes.hasJSAttribute() == true { continue }
            if let extendedType, target == nil {
                var errors: [DiagnosticError] = []
                if case .swiftHeapObject = resolveExternal(for: extendedType, errors: &errors) { continue }
            }
            guard
                let name = declaration.asProtocol(NamedDeclSyntax.self)?.name.text ?? extendedType?.trimmedDescription,
                let inputFilePath = sourceFiles.first(where: { $0.sourceFile.id == declaration.root.id })?.inputFilePath
            else { continue }
            for inherited in declaration.inheritanceClause?.inheritedTypes ?? [] {
                guard let protocolDecl = typeDeclResolver.resolve(inherited.type)?.as(ProtocolDeclSyntax.self),
                    protocolDecl.attributes.hasJSAttribute(), loweredProtocols.contains(protocolDecl.name.text)
                else { continue }
                let protocolName = protocolDecl.name.text
                diagnostics.append(
                    (
                        inputFilePath,
                        [
                            DiagnosticError(
                                node: declaration,
                                message:
                                    "'\(name)' conforms to '\(protocolName)', a @JS protocol that exported APIs "
                                    + "bridge to JavaScript, but '\(name)' is not a '@JS class'. Passing it to "
                                    + "JavaScript as 'any \(protocolName)' would trap at runtime.",
                                hint:
                                    "Mark '\(name)' as a '@JS class' so it can cross the bridge, or avoid using "
                                    + "'\(protocolName)' as an existential in exported APIs."
                            )
                        ]
                    )
                )
            }
        }
        return diagnostics
    }

    /// - Parameter allowsNoncopyable: Whether the position `type` appears in can hold a noncopyable type.
    ///   Optionals inherit it from where they appear. Any other enclosing type is copyable and turns it off.
    /// - Parameter allowsNonescapable: Whether the position `type` appears in can hold a nonescapable type.
    ///   No enclosing type inherits it.
    func lookupType(
        for type: TypeSyntax,
        allowsNoncopyable: Bool,
        allowsNonescapable: Bool,
        errors: inout [DiagnosticError]
    ) -> BridgeType? {
        if let attributedType = type.as(AttributedTypeSyntax.self) {
            return lookupType(
                for: attributedType.baseType,
                allowsNoncopyable: allowsNoncopyable,
                allowsNonescapable: allowsNonescapable,
                errors: &errors
            )
        }

        // any P
        if let existentialType = type.as(SomeOrAnyTypeSyntax.self),
            existentialType.someOrAnySpecifier.tokenKind == .keyword(.any)
        {
            return lookupType(
                for: existentialType.constraint,
                allowsNoncopyable: false,
                allowsNonescapable: false,
                errors: &errors
            )
        }

        // (T)
        if let tupleType = type.as(TupleTypeSyntax.self),
            tupleType.elements.count == 1,
            let element = tupleType.elements.first
        {
            return lookupType(
                for: element.type,
                allowsNoncopyable: allowsNoncopyable,
                allowsNonescapable: allowsNonescapable,
                errors: &errors
            )
        }

        // JSTypedArray<T>
        if let identifierType = type.as(IdentifierTypeSyntax.self),
            identifierType.name.text == "JSTypedArray",
            let genericArgs = identifierType.genericArgumentClause?.arguments,
            genericArgs.count == 1,
            let elementName = genericArgs.first?.argument.as(IdentifierTypeSyntax.self)?.name.text,
            let element = TypedArrayElement(swiftType: elementName)
        {
            return .jsObject(element.swiftTypedArrayName)
        }

        // Span<T>, MutableSpan<T>
        if let spanType = Self.parseSpanType(type) {
            guard allowsNonescapable else {
                errors.append(
                    DiagnosticError(
                        node: type,
                        message: "Nonescapable type '\(type.trimmedDescription)' is not supported in this position.",
                        hint:
                            "Use it as a parameter of a synchronous '@JSFunction' declaration, "
                            + "or use 'JSTypedArray' instead"
                    )
                )
                return nil
            }
            return spanType
        }

        if let identifierType = type.as(IdentifierTypeSyntax.self),
            identifierType.name.text == "JSTypedClosure",
            let genericArgs = identifierType.genericArgumentClause?.arguments,
            genericArgs.count == 1,
            let argument = genericArgs.firstAsTypeSyntax,
            let signatureType = lookupType(
                for: argument,
                allowsNoncopyable: false,
                allowsNonescapable: false,
                errors: &errors
            ),
            case .closure(let signature, false) = signatureType
        {
            return .closure(signature, useJSTypedClosure: true)
        }

        // (T1, T2, ...) -> R
        if let functionType = type.as(FunctionTypeSyntax.self) {
            var parameters: [BridgeType] = []
            var consumingParameterIndices: [Int] = []
            for (index, param) in functionType.parameters.enumerated() {
                guard
                    let paramType = lookupType(
                        for: param.type,
                        allowsNoncopyable: true,
                        allowsNonescapable: false,
                        errors: &errors
                    )
                else {
                    return nil
                }
                if paramType.isNoncopyable, param.type.hasSpecifier(.inout) {
                    errors.append(
                        DiagnosticError(
                            node: param.type,
                            message: "Noncopyable closure parameters cannot be 'inout'.",
                            hint: "Use 'borrowing' or 'consuming' instead"
                        )
                    )
                    return nil
                }
                if paramType.isNoncopyable, param.type.hasSpecifier(.consuming) {
                    consumingParameterIndices.append(index)
                }
                parameters.append(paramType)
            }

            guard
                let returnType = lookupType(
                    for: functionType.returnClause.type,
                    allowsNoncopyable: true,
                    allowsNonescapable: false,
                    errors: &errors
                )
            else {
                return nil
            }

            let isAsync = functionType.effectSpecifiers?.asyncSpecifier != nil

            if isAsync, !returnType.isAsyncResolvable {
                errors.append(
                    DiagnosticError(
                        node: functionType,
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
            if let throwsClause = functionType.effectSpecifiers?.throwsClause {
                guard let thrownType = throwsClause.type,
                    thrownType.trimmedDescription == "JSException"
                else {
                    errors.append(
                        DiagnosticError(
                            node: throwsClause,
                            message:
                                "Only JSException is supported for thrown type of Swift closures, "
                                + "got \(throwsClause.type?.trimmedDescription ?? "unspecified")",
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

        // T?
        if let optionalType = type.as(OptionalTypeSyntax.self) {
            let wrappedType = optionalType.wrappedType
            if let baseType = lookupType(
                for: wrappedType,
                allowsNoncopyable: allowsNoncopyable,
                allowsNonescapable: false,
                errors: &errors
            ) {
                return .nullable(baseType, .null)
            }
        }
        // JSUndefinedOr<T>
        if let identifierType = type.as(IdentifierTypeSyntax.self),
            identifierType.name.text == "JSUndefinedOr",
            let genericArgs = identifierType.genericArgumentClause?.arguments,
            genericArgs.count == 1,
            let argType = TypeSyntax(genericArgs.first?.argument)
        {
            if let baseType = lookupType(
                for: argType,
                allowsNoncopyable: false,
                allowsNonescapable: false,
                errors: &errors
            ) {
                return .nullable(baseType, .undefined)
            }
        }
        // JavaScriptKit.JSUndefinedOr<T>
        if let memberType = type.as(MemberTypeSyntax.self),
            let baseType = memberType.baseType.as(IdentifierTypeSyntax.self),
            baseType.name.text == "JavaScriptKit",
            memberType.name.text == "JSUndefinedOr",
            let genericArgs = memberType.genericArgumentClause?.arguments,
            genericArgs.count == 1,
            let argType = TypeSyntax(genericArgs.first?.argument)
        {
            if let wrappedType = lookupType(
                for: argType,
                allowsNoncopyable: false,
                allowsNonescapable: false,
                errors: &errors
            ) {
                return .nullable(wrappedType, .undefined)
            }
        }
        // Optional<T>
        if let identifierType = type.as(IdentifierTypeSyntax.self),
            identifierType.name.text == "Optional",
            let genericArgs = identifierType.genericArgumentClause?.arguments,
            genericArgs.count == 1,
            let argType = TypeSyntax(genericArgs.first?.argument)
        {
            if let baseType = lookupType(
                for: argType,
                allowsNoncopyable: allowsNoncopyable,
                allowsNonescapable: false,
                errors: &errors
            ) {
                return .nullable(baseType, .null)
            }
        }
        // Swift.Optional<T>
        if let memberType = type.as(MemberTypeSyntax.self),
            let baseType = memberType.baseType.as(IdentifierTypeSyntax.self),
            baseType.name.text == "Swift",
            memberType.name.text == "Optional",
            let genericArgs = memberType.genericArgumentClause?.arguments,
            genericArgs.count == 1,
            let argType = TypeSyntax(genericArgs.first?.argument)
        {
            if let wrappedType = lookupType(
                for: argType,
                allowsNoncopyable: allowsNoncopyable,
                allowsNonescapable: false,
                errors: &errors
            ) {
                return .nullable(wrappedType, .null)
            }
        }
        // [T]
        if let arrayType = type.as(ArrayTypeSyntax.self) {
            if let elementType = lookupType(
                for: arrayType.element,
                allowsNoncopyable: false,
                allowsNonescapable: false,
                errors: &errors
            ) {
                return .array(elementType)
            }
        }
        // Array<T>
        if let identifierType = type.as(IdentifierTypeSyntax.self),
            identifierType.name.text == "Array",
            let genericArgs = identifierType.genericArgumentClause?.arguments,
            genericArgs.count == 1,
            let argType = TypeSyntax(genericArgs.first?.argument)
        {
            if let elementType = lookupType(
                for: argType,
                allowsNoncopyable: false,
                allowsNonescapable: false,
                errors: &errors
            ) {
                return .array(elementType)
            }
        }
        // Swift.Array<T>
        if let memberType = type.as(MemberTypeSyntax.self),
            let baseType = memberType.baseType.as(IdentifierTypeSyntax.self),
            baseType.name.text == "Swift",
            memberType.name.text == "Array",
            let genericArgs = memberType.genericArgumentClause?.arguments,
            genericArgs.count == 1,
            let argType = TypeSyntax(genericArgs.first?.argument)
        {
            if let elementType = lookupType(
                for: argType,
                allowsNoncopyable: false,
                allowsNonescapable: false,
                errors: &errors
            ) {
                return .array(elementType)
            }
        }
        // [String: T]
        if let dictType = type.as(DictionaryTypeSyntax.self) {
            if let keyType = lookupType(
                for: dictType.key,
                allowsNoncopyable: false,
                allowsNonescapable: false,
                errors: &errors
            ),
                keyType == .string,
                let valueType = lookupType(
                    for: dictType.value,
                    allowsNoncopyable: false,
                    allowsNonescapable: false,
                    errors: &errors
                )
            {
                return .dictionary(valueType)
            }
        }
        // Dictionary<String, T>
        if let identifierType = type.as(IdentifierTypeSyntax.self),
            identifierType.name.text == "Dictionary",
            let genericArgs = identifierType.genericArgumentClause?.arguments,
            genericArgs.count == 2,
            let keyArg = TypeSyntax(genericArgs.first?.argument),
            let valueArg = TypeSyntax(genericArgs.last?.argument),
            let keyType = lookupType(for: keyArg, allowsNoncopyable: false, allowsNonescapable: false, errors: &errors),
            keyType == .string
        {
            if let valueType = lookupType(
                for: valueArg,
                allowsNoncopyable: false,
                allowsNonescapable: false,
                errors: &errors
            ) {
                return .dictionary(valueType)
            }
        }
        // Swift.Dictionary<String, T>
        if let memberType = type.as(MemberTypeSyntax.self),
            let baseType = memberType.baseType.as(IdentifierTypeSyntax.self),
            baseType.name.text == "Swift",
            memberType.name.text == "Dictionary",
            let genericArgs = memberType.genericArgumentClause?.arguments,
            genericArgs.count == 2,
            let keyArg = TypeSyntax(genericArgs.first?.argument),
            let valueArg = TypeSyntax(genericArgs.last?.argument),
            let keyType = lookupType(for: keyArg, allowsNoncopyable: false, allowsNonescapable: false, errors: &errors),
            keyType == .string
        {
            if let valueType = lookupType(
                for: valueArg,
                allowsNoncopyable: false,
                allowsNonescapable: false,
                errors: &errors
            ) {
                return .dictionary(valueType)
            }
        }
        if let aliasDecl = typeDeclResolver.resolveTypeAlias(type) {
            if let resolvedType = lookupType(
                for: aliasDecl.initializer.value,
                allowsNoncopyable: allowsNoncopyable,
                allowsNonescapable: allowsNonescapable,
                errors: &errors
            ) {
                return resolvedType
            }
        }

        // UnsafePointer family
        if let unsafePointerType = Self.parseUnsafePointerType(type) {
            return .unsafePointer(unsafePointerType)
        }

        let typeName: String
        if let identifier = type.as(IdentifierTypeSyntax.self) {
            typeName = Self.normalizeIdentifier(identifier.name.text)
        } else {
            typeName = type.trimmedDescription
        }
        func noncopyableType(_ bridgeType: BridgeType) -> BridgeType? {
            guard allowsNoncopyable else {
                errors.append(
                    DiagnosticError(
                        node: type,
                        message: "Noncopyable type '\(typeName)' is not supported in this position.",
                        hint:
                            "Use '\(typeName)' or '\(typeName)?' as a parameter or return type of a function or closure, "
                            + "or use 'JSObject' instead"
                    )
                )
                return nil
            }
            return bridgeType
        }
        if let primitiveType = BridgeType(swiftType: typeName) {
            return primitiveType.isNoncopyable ? noncopyableType(primitiveType) : primitiveType
        }

        if let typeDecl = typeDeclResolver.resolve(type) {
            if typeDecl.is(ProtocolDeclSyntax.self) {
                let swiftCallName = computeSwiftCallName(for: typeDecl, itemName: typeDecl.name.text)
                return .swiftProtocol(swiftCallName)
            }

            if let enumDecl = typeDecl.as(EnumDeclSyntax.self) {
                let swiftCallName = computeSwiftCallName(for: enumDecl, itemName: enumDecl.name.text)
                if let jsAttribute = enumDecl.attributes.firstJSAttribute,
                    let aliasTarget = extractAliasTarget(from: jsAttribute)
                {
                    return aliasType(target: aliasTarget, swiftCallName: swiftCallName, errors: &errors)
                }
                let rawTypeString = enumDecl.inheritanceClause?.inheritedTypes.first { inheritedType in
                    let typeName = inheritedType.type.trimmedDescription
                    return ExportSwiftConstants.supportedRawTypes.contains(typeName)
                }?.type.trimmedDescription

                if let rawType = SwiftEnumRawType(rawTypeString) {
                    return .rawValueEnum(swiftCallName, rawType)
                } else {
                    let hasAnyCases = enumDecl.memberBlock.members.contains { member in
                        member.decl.is(EnumCaseDeclSyntax.self)
                    }
                    if !hasAnyCases {
                        return .namespaceEnum(swiftCallName)
                    }
                    let hasAssociatedValues =
                        enumDecl.memberBlock.members.contains { member in
                            guard let caseDecl = member.decl.as(EnumCaseDeclSyntax.self) else { return false }
                            return caseDecl.elements.contains { element in
                                if let params = element.parameterClause?.parameters {
                                    return !params.isEmpty
                                }
                                return false
                            }
                        }
                    if hasAssociatedValues {
                        return .associatedValueEnum(swiftCallName)
                    } else {
                        return .caseEnum(swiftCallName)
                    }
                }
            }

            if let structDecl = typeDecl.as(StructDeclSyntax.self) {
                let swiftCallName = computeSwiftCallName(
                    for: structDecl,
                    itemName: structDecl.name.text
                )
                if structDecl.attributes.hasAttribute(name: "JSClass") {
                    if structDecl.isNoncopyable {
                        return noncopyableType(.jsUniqueRef(swiftCallName))
                    }
                    return .jsObject(swiftCallName)
                }
                if let jsAttribute = structDecl.attributes.firstJSAttribute,
                    let aliasTarget = extractAliasTarget(from: jsAttribute)
                {
                    return aliasType(target: aliasTarget, swiftCallName: swiftCallName, errors: &errors)
                }
                return .swiftStruct(swiftCallName)
            }

            guard typeDecl.is(ClassDeclSyntax.self) || typeDecl.is(ActorDeclSyntax.self) else {
                return nil
            }
            let swiftCallName = computeSwiftCallName(for: typeDecl, itemName: typeDecl.name.text)

            // A type annotated with @JSClass is a JavaScript object wrapper (imported),
            // even if it is declared as a Swift class.
            if let classDecl = typeDecl.as(ClassDeclSyntax.self), classDecl.attributes.hasAttribute(name: "JSClass") {
                return .jsObject(swiftCallName)
            }
            if let actorDecl = typeDecl.as(ActorDeclSyntax.self), actorDecl.attributes.hasAttribute(name: "JSClass") {
                return .jsObject(swiftCallName)
            }

            if let classDecl = typeDecl.as(ClassDeclSyntax.self),
                let jsAttribute = classDecl.attributes.firstJSAttribute,
                let aliasTarget = extractAliasTarget(from: jsAttribute)
            {
                return aliasType(target: aliasTarget, swiftCallName: swiftCallName, errors: &errors)
            }

            return .swiftHeapObject(swiftCallName)
        }

        if let externalType = resolveExternal(for: type, errors: &errors) {
            return externalType
        }

        errors.append(
            DiagnosticError(
                node: type,
                message: "Unsupported type '\(type.trimmedDescription)'.",
                hint:
                    "Only primitive types, types defined in the same module, and "
                    + "`@JS` types from dependency targets that apply the BridgeJS plugin are allowed"
            )
        )
        return nil
    }

    private func resolveExternal(for type: TypeSyntax, errors: inout [DiagnosticError]) -> BridgeType? {
        resolveExternalType(for: type, errors: &errors)?.bridgeType
    }

    private func resolveExternalType(
        for type: TypeSyntax,
        errors: inout [DiagnosticError]
    ) -> ExternalModuleIndex.ExternalType? {
        guard
            !externalModuleIndex.isEmpty,
            var components = type.qualifiedComponents
        else {
            return nil
        }

        var scopedModule: String? = nil
        if components.count >= 2, externalModuleIndex.isKnownModule(components[0]) {
            scopedModule = components[0]
            components.removeFirst()
        }

        let dotPath = components.joined(separator: ".")
        let lookupResult: ExternalModuleIndex.LookupResult?
        if let moduleName = scopedModule {
            lookupResult = externalModuleIndex.lookup(dotPath: dotPath, module: moduleName)
        } else {
            lookupResult = externalModuleIndex.lookup(dotPath: dotPath)
        }

        guard let lookupResult else { return nil }
        switch lookupResult {
        case .unique(let externalType):
            usedExternalModules.insert(externalType.moduleName)
            return externalType
        case .ambiguous(let candidates):
            let moduleNames = candidates.map(\.moduleName).sorted().joined(separator: ", ")
            errors.append(
                DiagnosticError(
                    node: type,
                    message: "ambiguous use of '\(type.trimmedDescription)'",
                    hint:
                        "'\(dotPath)' is exported by multiple dependency modules: \(moduleNames). "
                        + "Qualify with a module name (e.g. '<Module>.\(dotPath)') to disambiguate."
                )
            )
            return nil
        }
    }

    fileprivate func extractAliasTarget(from jsAttribute: AttributeSyntax) -> TypeSyntax? {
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

    fileprivate func aliasType(
        target aliasTarget: TypeSyntax,
        swiftCallName: String,
        errors: inout [DiagnosticError]
    ) -> BridgeType? {
        func diagnoseChainedAlias() -> BridgeType? {
            errors.append(
                DiagnosticError(
                    node: aliasTarget,
                    message: "`@JS(as:)` target must be a `@JS` type, not another `@JS(as:)` type",
                    hint: "Use the underlying `@JS` type directly"
                )
            )
            return nil
        }
        if let targetDecl = typeDeclResolver.resolve(aliasTarget),
            let targetJSAttribute = targetDecl.attributes.firstJSAttribute,
            extractAliasTarget(from: targetJSAttribute) != nil
        {
            return diagnoseChainedAlias()
        }
        guard
            let targetType = lookupType(
                for: aliasTarget,
                allowsNoncopyable: false,
                allowsNonescapable: false,
                errors: &errors
            )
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
                    node: aliasTarget,
                    message: "`@JS(as:)` cannot target a `@JS protocol`"
                )
            )
            return nil
        }
        return .alias(name: swiftCallName, underlying: targetType)
    }

    fileprivate static func parseSpanType(_ type: TypeSyntax) -> BridgeType? {
        let name: String
        let genericArgs: GenericArgumentListSyntax?
        if let identifier = type.as(IdentifierTypeSyntax.self) {
            name = identifier.name.text
            genericArgs = identifier.genericArgumentClause?.arguments
        } else if let member = type.as(MemberTypeSyntax.self),
            member.baseType.as(IdentifierTypeSyntax.self)?.name.text == "Swift"
        {
            name = member.name.text
            genericArgs = member.genericArgumentClause?.arguments
        } else {
            return nil
        }
        guard name == "Span" || name == "MutableSpan",
            let genericArgs, genericArgs.count == 1,
            let elementName = genericArgs.firstAsTypeSyntax?.as(IdentifierTypeSyntax.self)?.name.text,
            let element = TypedArrayElement(swiftType: elementName)
        else {
            return nil
        }
        return .span(element, isMutable: name == "MutableSpan")
    }

    fileprivate static func parseUnsafePointerType(_ type: TypeSyntax) -> UnsafePointerType? {
        func parse(baseName: String, genericArg: TypeSyntax?) -> UnsafePointerType? {
            let pointee = genericArg?.trimmedDescription
            switch baseName {
            case "UnsafePointer":
                return .init(kind: .unsafePointer, pointee: pointee)
            case "UnsafeMutablePointer":
                return .init(kind: .unsafeMutablePointer, pointee: pointee)
            case "UnsafeRawPointer":
                return .init(kind: .unsafeRawPointer)
            case "UnsafeMutableRawPointer":
                return .init(kind: .unsafeMutableRawPointer)
            case "OpaquePointer":
                return .init(kind: .opaquePointer)
            default:
                return nil
            }
        }

        if let identifier = type.as(IdentifierTypeSyntax.self) {
            let baseName = identifier.name.text
            if (baseName == "UnsafePointer" || baseName == "UnsafeMutablePointer"),
                let genericArgs = identifier.genericArgumentClause?.arguments,
                genericArgs.count == 1,
                let argType = TypeSyntax(genericArgs.first?.argument)
            {
                return parse(baseName: baseName, genericArg: argType)
            }
            return parse(baseName: baseName, genericArg: nil)
        }

        if let member = type.as(MemberTypeSyntax.self),
            let base = member.baseType.as(IdentifierTypeSyntax.self),
            base.name.text == "Swift"
        {
            let baseName = member.name.text
            if (baseName == "UnsafePointer" || baseName == "UnsafeMutablePointer"),
                let genericArgs = member.genericArgumentClause?.arguments,
                genericArgs.count == 1,
                let argType = TypeSyntax(genericArgs.first?.argument)
            {
                return parse(baseName: baseName, genericArg: argType)
            }
            return parse(baseName: baseName, genericArg: nil)
        }

        return nil
    }

    /// This currently doesn’t work correctly for extensions on types defined in other modules,
    /// which is fine for now since we don’t support extending @JS types from other modules.
    /// This will need updating when we do.
    fileprivate func enclosingDeclarations(of node: some SyntaxProtocol) -> [Syntax] {
        var declarations: [Syntax] = []
        var visitedExtendedTypes: Set<SyntaxIdentifier> = []
        var currentNode: Syntax? = Syntax(node).parent

        while let parent = currentNode {
            if let extensionDecl = parent.as(ExtensionDeclSyntax.self) {
                if let extendedDecl = typeDeclResolver.resolveExtensionTarget(extensionDecl.extendedType),
                    visitedExtendedTypes.insert(extendedDecl.id).inserted
                {
                    declarations.append(Syntax(extendedDecl))
                    currentNode = Syntax(extendedDecl).parent
                } else {
                    currentNode = parent.parent
                }
            } else {
                declarations.append(parent)
                currentNode = parent.parent
            }
        }
        return declarations
    }

    /// This generates the qualified name needed for Swift code generation (e.g., "Networking.API.HTTPServer")
    fileprivate func computeSwiftCallName(for node: some SyntaxProtocol, itemName: String) -> String {
        var swiftPath: [String] = []

        for declaration in enclosingDeclarations(of: node) {
            if let enumDecl = declaration.as(EnumDeclSyntax.self),
                enumDecl.attributes.hasJSAttribute()
            {
                swiftPath.insert(enumDecl.name.text, at: 0)
            } else if let structDecl = declaration.as(StructDeclSyntax.self),
                structDecl.attributes.hasJSAttribute()
            {
                swiftPath.insert(structDecl.name.text, at: 0)
            } else if let classDecl = declaration.as(ClassDeclSyntax.self),
                classDecl.attributes.hasJSAttribute()
            {
                swiftPath.insert(classDecl.name.text, at: 0)
            }
        }

        if swiftPath.isEmpty {
            return itemName
        } else {
            return swiftPath.joined(separator: ".") + "." + itemName
        }
    }

    /// Strips surrounding backticks from an identifier (e.g. "`Foo`" -> "Foo").
    static func normalizeIdentifier(_ name: String) -> String {
        guard name.hasPrefix("`"), name.hasSuffix("`"), name.count >= 2 else {
            return name
        }
        return String(name.dropFirst().dropLast())
    }

    fileprivate static func isValidJSIdentifier(_ name: String) -> Bool {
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

    fileprivate static func isBridgeableGenericConstraint(_ constraint: String) -> Bool {
        constraint == "BridgedSwiftGenericBridgeable"
            || constraint == "JavaScriptKit.BridgedSwiftGenericBridgeable"
    }

    fileprivate func inheritsGenericBridgeability(for type: TypeSyntax, visited: Set<SyntaxIdentifier> = []) -> Bool {
        if Self.isBridgeableGenericConstraint(type.trimmedDescription) { return true }
        if let proto = typeDeclResolver.resolve(type)?.as(ProtocolDeclSyntax.self) {
            guard !visited.contains(proto.id) else { return false }
            return (proto.inheritanceClause?.inheritedTypes ?? []).contains {
                inheritsGenericBridgeability(for: $0.type, visited: visited.union([proto.id]))
            }
        }
        var errors: [DiagnosticError] = []
        return resolveExternalType(for: type, errors: &errors)?.isGenericBridgeableProtocol == true
    }

    fileprivate func resolveJSProtocolConstraint(for type: TypeSyntax) -> String? {
        if let typeDecl = typeDeclResolver.resolve(type) {
            guard let protocolDecl = typeDecl.as(ProtocolDeclSyntax.self),
                protocolDecl.attributes.hasJSAttribute()
            else {
                return nil
            }
            return protocolDecl.name.text
        }
        var scratchErrors: [DiagnosticError] = []
        if let externalType = resolveExternal(for: type, errors: &scratchErrors),
            case .swiftProtocol(let name) = externalType
        {
            return name
        }
        return nil
    }

    fileprivate func parseGenericParameterConstraints(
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
            if SwiftToSkeleton.isBridgeableGenericConstraint(element.trimmedDescription) {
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
            let swiftConstraint = element.is(MemberTypeSyntax.self) ? element.trimmedDescription : protocolName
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

}

private enum ExportSwiftConstants {
    static let supportedRawTypes = SwiftEnumRawType.supportedTypeNames
}

extension AttributeSyntax {
    /// The attribute name as text when it is a simple identifier (e.g. "JS", "JSFunction").
    /// Prefer this over `attributeName.trimmedDescription` for name checks to avoid unnecessary string work.
    fileprivate var attributeNameText: String? {
        attributeName.as(IdentifierTypeSyntax.self)?.name.text
    }
}

extension AttributeListSyntax {
    func hasJSAttribute() -> Bool {
        firstJSAttribute != nil
    }

    var firstJSAttribute: AttributeSyntax? {
        first(where: { $0.as(AttributeSyntax.self)?.attributeNameText == "JS" })?.as(AttributeSyntax.self)
    }

    /// Returns true if any attribute has the given name (e.g. "JSClass").
    func hasAttribute(name: String) -> Bool {
        contains { attribute in
            guard let syntax = attribute.as(AttributeSyntax.self) else { return false }
            return syntax.attributeNameText == name
        }
    }
}

private final class JSAttributeFinder: SyntaxVisitor {
    private(set) var found = false

    override func visit(_ node: AttributeSyntax) -> SyntaxVisitorContinueKind {
        if node.attributeNameText == "JS" {
            found = true
        }
        return .skipChildren
    }
}

private final class ExportSwiftAPICollector: SyntaxAnyVisitor {
    var exportedFunctions: [ExportedFunction] = []
    /// The names of the exported classes, in the order they were written in the source file
    var exportedClassNames: [String] = []
    var exportedClassByName: [String: ExportedClass] = [:]
    /// The names of the exported enums, in the order they were written in the source file
    var exportedEnumNames: [String] = []
    var exportedEnumByName: [String: ExportedEnum] = [:]
    /// The names of the exported protocols, in the order they were written in the source file
    var exportedProtocolNames: [String] = []
    var exportedProtocolByName: [String: ExportedProtocol] = [:]
    /// The names of the exported structs, in the order they were written in the source file
    var exportedStructNames: [String] = []
    var exportedStructByName: [String: ExportedStruct] = [:]
    var exportedAliases: [ExportedAlias] = []
    var errors: [DiagnosticError] = []
    /// Extensions collected during the walk, to be resolved after all files have been walked
    var deferredExtensions: [ExtensionDeclSyntax] = []

    func finalize(_ result: inout ExportedSkeleton) {
        result.functions.append(contentsOf: exportedFunctions)
        result.classes.append(contentsOf: exportedClassNames.map { exportedClassByName[$0]! })
        result.enums.append(contentsOf: exportedEnumNames.map { exportedEnumByName[$0]! })
        result.structs.append(contentsOf: exportedStructNames.map { exportedStructByName[$0]! })
        result.protocols.append(contentsOf: exportedProtocolNames.map { exportedProtocolByName[$0]! })
        result.aliases.append(contentsOf: exportedAliases)
    }

    /// Creates a unique key by combining name and namespace
    private func makeKey(name: String, namespace: [String]?) -> String {
        if let namespace = namespace, !namespace.isEmpty {
            return "\(namespace.joined(separator: ".")).\(name)"
        } else {
            return name
        }
    }

    struct NamespaceResolution {
        let namespace: [String]?
        var jsNamespace: [String]? = nil
        let isValid: Bool
    }

    /// Resolves and validates namespace from both @JS attribute and computed (nested) namespace
    /// Returns the effective namespace and whether validation succeeded
    private func resolveNamespace(
        from jsAttribute: AttributeSyntax,
        for node: some SyntaxProtocol,
        declarationType: String
    ) -> NamespaceResolution {
        let attributeNamespace = extractNamespace(from: jsAttribute)
        let computedNamespace = computeNamespace(for: node, includeParentTypes: true)

        if computedNamespace != nil && attributeNamespace != nil {
            diagnose(
                node: jsAttribute,
                message: "Nested \(declarationType)s cannot specify their own namespace",
                hint:
                    "Remove the namespace from @JS attribute - nested \(declarationType)s inherit namespace from parent"
            )
            return NamespaceResolution(namespace: nil, isValid: false)
        }

        let jsNamespace = computeNamespace(for: node, includeParentTypes: true, useJSNames: true)
        return NamespaceResolution(
            namespace: computedNamespace ?? attributeNamespace,
            jsNamespace: jsNamespace != computedNamespace ? jsNamespace : nil,
            isValid: true
        )
    }

    enum State {
        case topLevel
        case classBody(name: String, key: String)
        case enumBody(name: String, key: String)
        case protocolBody(name: String, key: String)
        case structBody(name: String, key: String)
    }

    struct StateStack {
        private var states: [State]
        var current: State {
            return states.last!
        }

        init(_ initialState: State) {
            self.states = [initialState]
        }
        mutating func push(state: State) {
            states.append(state)
        }

        mutating func pop() {
            _ = states.removeLast()
        }
    }

    var stateStack: StateStack = StateStack(.topLevel)
    var state: State {
        return stateStack.current
    }

    let parent: SwiftToSkeleton

    init(parent: SwiftToSkeleton) {
        self.parent = parent
        super.init(viewMode: .sourceAccurate)
    }

    private func diagnose(node: some SyntaxProtocol, message: String, hint: String? = nil) {
        errors.append(DiagnosticError(node: node, message: message, hint: hint))
    }

    private func withLookupErrors<T>(_ body: (inout [DiagnosticError]) -> T) -> T {
        var errs = self.errors
        defer { self.errors = errs }
        return body(&errs)
    }

    private func diagnoseNestedOptional(node: some SyntaxProtocol, type: String) {
        diagnose(
            node: node,
            message: "Nested optional types are not supported: \(type)",
            hint: "Use a single optional like String? instead of String?? or Optional<Optional<T>>"
        )
    }

    /// Detects whether given expression is supported as default parameter value
    private func isSupportedDefaultValueExpression(_ initClause: InitializerClauseSyntax) -> Bool {
        let expression = initClause.value

        // Function calls are checked later in extractDefaultValue (as constructors are allowed)
        // Array literals are allowed but checked in extractArrayDefaultValue
        if expression.is(DictionaryExprSyntax.self) { return false }
        if expression.is(BinaryOperatorExprSyntax.self) { return false }
        if expression.is(ClosureExprSyntax.self) { return false }

        // Method call chains (e.g., obj.foo())
        if let memberExpression = expression.as(MemberAccessExprSyntax.self),
            memberExpression.base?.is(FunctionCallExprSyntax.self) == true
        {
            return false
        }

        return true
    }

    /// Extract enum case value from member access expression
    private func extractEnumCaseValue(
        from memberExpr: MemberAccessExprSyntax,
        type: BridgeType
    ) -> DefaultValue? {
        let caseName = SwiftToSkeleton.normalizeIdentifier(memberExpr.declName.baseName.text)

        let enumName: String?
        switch type {
        case .caseEnum(let name), .rawValueEnum(let name, _), .associatedValueEnum(let name):
            enumName = name
        case .nullable(let wrappedType, _):
            switch wrappedType {
            case .caseEnum(let name), .rawValueEnum(let name, _), .associatedValueEnum(let name):
                enumName = name
            default:
                return nil
            }
        default:
            return nil
        }

        guard let enumName = enumName else { return nil }

        if memberExpr.base == nil {
            return .enumCase(enumName, caseName)
        }

        if let baseExpr = memberExpr.base?.as(DeclReferenceExprSyntax.self) {
            let baseName = baseExpr.baseName.text
            let lastComponent = enumName.split(separator: ".").last.map(String.init) ?? enumName
            if baseName == enumName || baseName == lastComponent {
                return .enumCase(enumName, caseName)
            }
        }

        return nil
    }

    /// Extracts default value from parameter's default value clause
    private func extractDefaultValue(
        from defaultClause: InitializerClauseSyntax?,
        type: BridgeType
    ) -> DefaultValue? {
        guard let defaultClause = defaultClause else {
            return nil
        }

        if !isSupportedDefaultValueExpression(defaultClause) {
            diagnose(
                node: defaultClause,
                message: "Complex default parameter expressions are not supported",
                hint: "Use simple literal values (e.g., \"text\", 42, true, nil) or simple constants"
            )
            return nil
        }

        let expr = defaultClause.value

        if expr.is(NilLiteralExprSyntax.self) {
            guard case .nullable = type else {
                diagnose(
                    node: expr,
                    message: "nil is only valid for optional parameters",
                    hint: "Make the parameter optional by adding ? to the type"
                )
                return nil
            }
            return .null
        }

        if let memberExpr = expr.as(MemberAccessExprSyntax.self),
            let enumValue = extractEnumCaseValue(from: memberExpr, type: type)
        {
            return enumValue
        }

        if let funcCall = expr.as(FunctionCallExprSyntax.self) {
            return extractConstructorDefaultValue(from: funcCall, type: type)
        }

        if let arrayExpr = expr.as(ArrayExprSyntax.self) {
            return extractArrayDefaultValue(from: arrayExpr, type: type)
        }

        if let literalValue = extractLiteralValue(from: expr, type: type) {
            return literalValue
        }

        diagnose(
            node: expr,
            message: "Unsupported default parameter value expression",
            hint: "Use simple literal values like \"text\", 42, true, false, nil, or enum cases like .caseName"
        )
        return nil
    }

    /// Extracts default value from a constructor call expression
    private func extractConstructorDefaultValue(
        from funcCall: FunctionCallExprSyntax,
        type: BridgeType
    ) -> DefaultValue? {
        guard let calledExpr = funcCall.calledExpression.as(DeclReferenceExprSyntax.self) else {
            diagnose(
                node: funcCall,
                message: "Complex constructor expressions are not supported",
                hint: "Use a simple constructor call like ClassName() or ClassName(arg: value)"
            )
            return nil
        }

        let typeName = calledExpr.baseName.text

        let isStructType: Bool
        let expectedTypeName: String?
        switch type {
        case .swiftStruct(let name), .nullable(.swiftStruct(let name), _):
            isStructType = true
            expectedTypeName = name
        case .swiftHeapObject(let name), .nullable(.swiftHeapObject(let name), _):
            isStructType = false
            expectedTypeName = name
        default:
            diagnose(
                node: funcCall,
                message: "Constructor calls are only supported for class and struct types",
                hint: "Parameter type should be a Swift class or struct"
            )
            return nil
        }

        guard let expectedTypeName = expectedTypeName,
            typeName == expectedTypeName.split(separator: ".").last.map(String.init)
        else {
            diagnose(
                node: funcCall,
                message: "Constructor type name '\(typeName)' doesn't match parameter type",
                hint: "Ensure the constructor matches the parameter type"
            )
            return nil
        }

        if isStructType {
            // For structs, extract field name/value pairs
            var fields: [DefaultValueField] = []
            for argument in funcCall.arguments {
                guard let fieldName = argument.label?.text else {
                    diagnose(
                        node: argument,
                        message: "Struct initializer arguments must have labels",
                        hint: "Use labeled arguments like MyStruct(x: 1, y: 2)"
                    )
                    return nil
                }
                guard let fieldValue = extractLiteralValue(from: argument.expression) else {
                    diagnose(
                        node: argument.expression,
                        message: "Struct field value must be a literal",
                        hint: "Use simple literals like \"text\", 42, true, false in struct fields"
                    )
                    return nil
                }
                fields.append(DefaultValueField(name: fieldName, value: fieldValue))
            }
            return .structLiteral(typeName, fields)
        } else {
            if funcCall.arguments.isEmpty {
                return .object(expectedTypeName)
            }

            var constructorArgs: [DefaultValue] = []
            for argument in funcCall.arguments {
                guard let argValue = extractLiteralValue(from: argument.expression) else {
                    diagnose(
                        node: argument.expression,
                        message: "Constructor argument must be a literal value",
                        hint: "Use simple literals like \"text\", 42, true, false in constructor arguments"
                    )
                    return nil
                }
                constructorArgs.append(argValue)
            }
            return .objectWithArguments(expectedTypeName, constructorArgs)
        }
    }

    /// Extracts a literal value from an expression with optional type checking
    private func extractLiteralValue(from expr: ExprSyntax, type: BridgeType? = nil) -> DefaultValue? {
        if expr.is(NilLiteralExprSyntax.self) {
            return .null
        }

        if let stringLiteral = expr.as(StringLiteralExprSyntax.self),
            let segment = stringLiteral.segments.first?.as(StringSegmentSyntax.self)
        {
            let value = DefaultValue.string(segment.content.text)
            if let type = type, !type.isCompatibleWith(.string) {
                return nil
            }
            return value
        }

        if let boolLiteral = expr.as(BooleanLiteralExprSyntax.self) {
            let value = DefaultValue.bool(boolLiteral.literal.text == "true")
            if let type = type, !type.isCompatibleWith(.bool) {
                return nil
            }
            return value
        }

        var numericExpr = expr
        var isNegative = false
        if let prefixExpr = expr.as(PrefixOperatorExprSyntax.self),
            prefixExpr.operator.text == "-"
        {
            numericExpr = prefixExpr.expression
            isNegative = true
        }

        if let intLiteral = numericExpr.as(IntegerLiteralExprSyntax.self),
            let intValue = Int(intLiteral.literal.text)
        {
            let value = DefaultValue.int(isNegative ? -intValue : intValue)
            if let type = type, !type.isCompatibleWith(.integer(.int)) {
                return nil
            }
            return value
        }

        if let floatLiteral = numericExpr.as(FloatLiteralExprSyntax.self) {
            if let floatValue = Float(floatLiteral.literal.text) {
                let value = DefaultValue.float(isNegative ? -floatValue : floatValue)
                if type == nil || type?.isCompatibleWith(.float) == true {
                    return value
                }
            }
            if let doubleValue = Double(floatLiteral.literal.text) {
                let value = DefaultValue.double(isNegative ? -doubleValue : doubleValue)
                if type == nil || type?.isCompatibleWith(.double) == true {
                    return value
                }
            }
        }

        return nil
    }

    /// Extracts default value from an array literal expression
    private func extractArrayDefaultValue(
        from arrayExpr: ArrayExprSyntax,
        type: BridgeType
    ) -> DefaultValue? {
        // Verify the type is an array type
        let elementType: BridgeType?
        switch type {
        case .array(let element):
            elementType = element
        case .nullable(.array(let element), _):
            elementType = element
        default:
            diagnose(
                node: arrayExpr,
                message: "Array literal is only valid for array parameters",
                hint: "Parameter type should be an array like [Int] or [String]"
            )
            return nil
        }

        var elements: [DefaultValue] = []
        for element in arrayExpr.elements {
            guard let elementValue = extractLiteralValue(from: element.expression, type: elementType) else {
                diagnose(
                    node: element.expression,
                    message: "Array element must be a literal value",
                    hint: "Use simple literals like \"text\", 42, true, false in array elements"
                )
                return nil
            }
            elements.append(elementValue)
        }

        return .array(elements)
    }

    /// Shared parameter parsing logic used by functions, initializers, and protocol methods
    private func parseParameters(
        from parameterClause: FunctionParameterClauseSyntax,
        allowDefaults: Bool = true,
        allowsNoncopyable: Bool
    ) -> [Parameter] {
        var parameters: [Parameter] = []

        for param in parameterClause.parameters {
            let resolvedType = withLookupErrors {
                self.parent.lookupType(
                    for: param.type,
                    allowsNoncopyable: allowsNoncopyable,
                    allowsNonescapable: false,
                    errors: &$0
                )
            }
            guard let type = resolvedType else {
                continue  // Skip unsupported types
            }
            if case .nullable(let wrappedType, _) = type, wrappedType.isOptional {
                diagnoseNestedOptional(node: param.type, type: param.type.trimmedDescription)
                continue
            }

            let name = SwiftToSkeleton.normalizeIdentifier(param.secondName?.text ?? param.firstName.text)
            let label = param.firstName.text

            let defaultValue: DefaultValue?
            if allowDefaults {
                defaultValue = extractDefaultValue(from: param.defaultValue, type: type)
            } else {
                defaultValue = nil
            }

            parameters.append(Parameter(label: label, name: name, type: type, defaultValue: defaultValue))
        }

        return parameters
    }

    override func visit(_ node: FunctionDeclSyntax) -> SyntaxVisitorContinueKind {
        guard node.attributes.hasJSAttribute() else {
            return .skipChildren
        }

        let isStatic = node.modifiers.contains { modifier in
            modifier.name.tokenKind == .keyword(.static) || modifier.name.tokenKind == .keyword(.class)
        }

        switch state {
        case .topLevel:
            if isStatic {
                diagnose(node: node, message: "Top-level functions cannot be static")
                return .skipChildren
            }
            if let exportedFunction = visitFunction(node: node, isStatic: false) {
                exportedFunctions.append(exportedFunction)
            }
            return .skipChildren
        case .classBody(let className, let classKey):
            if let exportedFunction = visitFunction(
                node: node,
                isStatic: isStatic,
                className: className,
                classKey: classKey
            ) {
                exportedClassByName[classKey]?.methods.append(exportedFunction)
            }
            return .skipChildren
        case .enumBody(let enumName, let enumKey):
            if !isStatic {
                diagnose(node: node, message: "Only static functions are supported in enums")
                return .skipChildren
            }
            if let exportedFunction = visitFunction(node: node, isStatic: isStatic, enumName: enumName) {
                if var currentEnum = exportedEnumByName[enumKey] {
                    currentEnum.staticMethods.append(exportedFunction)
                    exportedEnumByName[enumKey] = currentEnum
                }
            }
            return .skipChildren
        case .protocolBody(_, _):
            // Protocol methods are handled in visitProtocolMethod during protocol parsing
            return .skipChildren
        case .structBody(let structName, let structKey):
            if let exportedFunction = visitFunction(node: node, isStatic: isStatic, structName: structName) {
                if var currentStruct = exportedStructByName[structKey] {
                    currentStruct.methods.append(exportedFunction)
                    exportedStructByName[structKey] = currentStruct
                }
            }
            return .skipChildren
        }
    }

    private func visitFunction(
        node: FunctionDeclSyntax,
        isStatic: Bool,
        className: String? = nil,
        classKey: String? = nil,
        enumName: String? = nil,
        structName: String? = nil
    ) -> ExportedFunction? {
        guard let jsAttribute = node.attributes.firstJSAttribute else {
            return nil
        }

        _ = computeExplicitAtLeastInternalAccessControl(
            for: node,
            message: "@JS function visibility must be at least internal"
        )

        if let genericClause = node.genericParameterClause, let firstGenericParam = genericClause.parameters.first {
            diagnose(
                node: firstGenericParam,
                message:
                    "Generic parameters on exported @JS functions are not supported yet. Generic functions are currently only supported on imported @JSFunction declarations."
            )
            return nil
        }

        let name = node.name.text
        let jsName = extractValidatedJSName(from: jsAttribute)

        let attributeNamespace = extractNamespace(from: jsAttribute)
        let computedNamespace = computeNamespace(for: node)

        let finalNamespace: [String]?

        if let computed = computedNamespace, !computed.isEmpty {
            finalNamespace = computed
        } else {
            finalNamespace = attributeNamespace
        }

        if attributeNamespace != nil, case .classBody = state {
            diagnose(
                node: jsAttribute,
                message: "Namespace is only needed in top-level declaration",
                hint: "Remove the namespace from @JS attribute or move this function to top-level"
            )
        }

        if attributeNamespace != nil, case .enumBody = state {
            diagnose(
                node: jsAttribute,
                message: "Namespace is not supported for enum static functions",
                hint: "Remove the namespace from @JS attribute - enum functions inherit namespace from enum"
            )
        }

        let parameters = parseParameters(
            from: node.signature.parameterClause,
            allowDefaults: true,
            allowsNoncopyable: true
        )
        let returnType: BridgeType
        if let returnClause = node.signature.returnClause {
            let resolvedType = withLookupErrors {
                self.parent.lookupType(
                    for: returnClause.type,
                    allowsNoncopyable: true,
                    allowsNonescapable: false,
                    errors: &$0
                )
            }

            if let type = resolvedType, case .nullable(let wrappedType, _) = type, wrappedType.isOptional {
                diagnoseNestedOptional(node: returnClause.type, type: returnClause.type.trimmedDescription)
                return nil
            }

            guard let type = resolvedType else { return nil }
            returnType = type
        } else {
            returnType = .void
        }

        let abiName: String
        let staticContext: StaticContext?

        switch state {
        case .topLevel:
            staticContext = nil
        case .classBody(_, let classKey):
            if isStatic {
                let classAbiName = exportedClassByName[classKey]?.abiName ?? "unknown"
                staticContext = .className(classAbiName)
            } else {
                staticContext = nil
            }
        case .enumBody(let enumName, let enumKey):
            if !isStatic {
                diagnose(node: node, message: "Only static functions are supported in enums")
                return nil
            }

            let isNamespaceEnum = exportedEnumByName[enumKey]?.cases.isEmpty ?? true
            let swiftCallName = exportedEnumByName[enumKey]?.swiftCallName ?? enumName
            staticContext = isNamespaceEnum ? .namespaceEnum(swiftCallName) : .enumName(enumName)
        case .protocolBody(_, _):
            return nil
        case .structBody(_, let structKey):
            if isStatic {
                let structAbiName = exportedStructByName[structKey]?.abiName ?? "unknown"
                staticContext = .structName(structAbiName)
            } else {
                staticContext = nil
            }
        }

        let classNameForABI: String?
        switch state {
        case .classBody(_, let classKey):
            classNameForABI = exportedClassByName[classKey]?.abiName
        case .structBody(_, let structKey):
            classNameForABI = exportedStructByName[structKey]?.abiName
        default:
            classNameForABI = nil
        }
        abiName = ABINameGenerator.generateABIName(
            baseName: jsName ?? name,
            namespace: finalNamespace,
            staticContext: isStatic ? staticContext : nil,
            className: classNameForABI
        )

        guard let effects = collectEffects(signature: node.signature, isStatic: isStatic) else {
            return nil
        }

        return ExportedFunction(
            name: name,
            jsName: jsName,
            abiName: abiName,
            parameters: parameters,
            returnType: returnType,
            effects: effects,
            namespace: finalNamespace,
            staticContext: staticContext,
            documentation: extractDocumentation(from: node)
        )
    }

    /// Returns the doc comment (`///` or `/** */`) attached to a declaration, with
    /// markers stripped and DocC field lists (`- Parameters:`, `- Returns:`) preserved.
    private func extractDocumentation(from node: some SyntaxProtocol) -> String? {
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

    private func stripBlockComment(_ text: String) -> [String] {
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

    private func collectEffects(signature: FunctionSignatureSyntax, isStatic: Bool = false) -> Effects? {
        let isAsync = signature.effectSpecifiers?.asyncSpecifier != nil
        var isThrows = false
        if let throwsClause: ThrowsClauseSyntax = signature.effectSpecifiers?.throwsClause {
            // Limit the thrown type to JSException for now
            guard let thrownType = throwsClause.type else {
                diagnose(
                    node: throwsClause,
                    message: "Thrown type is not specified, only JSException is supported for now"
                )
                return nil
            }
            guard thrownType.trimmedDescription == "JSException" else {
                diagnose(
                    node: throwsClause,
                    message: "Only JSException is supported for thrown type, got \(thrownType.trimmedDescription)"
                )
                return nil
            }
            isThrows = true
        }
        return Effects(isAsync: isAsync, isThrows: isThrows, isStatic: isStatic)
    }

    private func extractJSName(
        from jsAttribute: AttributeSyntax
    ) -> String? {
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

    private func extractValidatedJSName(
        from jsAttribute: AttributeSyntax
    ) -> String? {
        guard let jsName = extractJSName(from: jsAttribute) else { return nil }
        guard SwiftToSkeleton.isValidJSIdentifier(jsName) else {
            diagnose(
                node: jsAttribute,
                message: "`\(jsName)` is not a valid JavaScript identifier"
            )
            return nil
        }
        return jsName
    }

    private func diagnoseUnsupportedJSName(
        from jsAttribute: AttributeSyntax
    ) {
        guard extractJSName(from: jsAttribute) != nil else { return }
        diagnose(
            node: jsAttribute,
            message: "A separate name for JavaScript is not supported here"
        )
    }

    private func extractNamespace(
        from jsAttribute: AttributeSyntax
    ) -> [String]? {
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

    private func extractEnumStyle(
        from jsAttribute: AttributeSyntax
    ) -> EnumEmitStyle? {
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

    private func extractIdentityMode(from jsAttribute: AttributeSyntax) -> Bool? {
        guard let arguments = jsAttribute.arguments?.as(LabeledExprListSyntax.self),
            let identityArg = arguments.first(where: { $0.label?.text == "identityMode" })
        else { return nil }
        let text = identityArg.expression.trimmedDescription
        return text == "true"
    }

    override func visit(_ node: InitializerDeclSyntax) -> SyntaxVisitorContinueKind {
        guard let jsAttribute = node.attributes.firstJSAttribute else { return .skipChildren }

        _ = computeExplicitAtLeastInternalAccessControl(
            for: node,
            message: "@JS initializer visibility must be at least internal"
        )

        diagnoseUnsupportedJSName(from: jsAttribute)

        if let optionalMark = node.optionalMark {
            diagnose(
                node: optionalMark,
                message: "@JS initializer cannot be failable",
                hint: "Export a static function that returns an optional of the type instead"
            )
            return .skipChildren
        }

        switch state {
        case .classBody(_, let classKey):
            if extractNamespace(from: jsAttribute) != nil {
                diagnose(
                    node: jsAttribute,
                    message: "Namespace is not supported for initializer declarations",
                    hint: "Remove the namespace from @JS attribute"
                )
            }

            let parameters = parseParameters(
                from: node.signature.parameterClause,
                allowDefaults: true,
                allowsNoncopyable: true
            )

            guard let effects = collectEffects(signature: node.signature) else {
                return .skipChildren
            }

            let classAbiName = exportedClassByName[classKey]?.abiName ?? "unknown"
            let constructor = ExportedConstructor(
                abiName: "bjs_\(classAbiName)_init",
                parameters: parameters,
                effects: effects,
                documentation: extractDocumentation(from: node)
            )
            exportedClassByName[classKey]?.constructor = constructor

        case .structBody(_, let structKey):
            if extractNamespace(from: jsAttribute) != nil {
                diagnose(
                    node: jsAttribute,
                    message: "Namespace is not supported for initializer declarations",
                    hint: "Remove the namespace from @JS attribute"
                )
            }

            let parameters = parseParameters(
                from: node.signature.parameterClause,
                allowDefaults: true,
                allowsNoncopyable: false
            )

            guard let effects = collectEffects(signature: node.signature) else {
                return .skipChildren
            }
            if effects.isAsync || effects.isThrows {
                diagnose(
                    node: node,
                    message: "@JS struct initializer cannot be async or throw",
                    hint: "BridgeJS calls this initializer to rebuild struct values passed from JavaScript"
                )
                return .skipChildren
            }

            let structAbiName = exportedStructByName[structKey]?.abiName ?? "unknown"
            let constructor = ExportedConstructor(
                abiName: "bjs_\(structAbiName)_init",
                parameters: parameters,
                effects: effects,
                documentation: extractDocumentation(from: node)
            )
            exportedStructByName[structKey]?.constructor = constructor

        case .enumBody(_, _):
            diagnose(node: node, message: "Initializers are not supported inside enums")

        case .topLevel, .protocolBody(_, _):
            diagnose(node: node, message: "@JS init must be inside a @JS class or struct")
        }

        return .skipChildren
    }

    override func visit(_ node: VariableDeclSyntax) -> SyntaxVisitorContinueKind {
        guard let jsAttribute = node.attributes.firstJSAttribute else { return .skipChildren }

        _ = computeExplicitAtLeastInternalAccessControl(
            for: node,
            message: "@JS property visibility must be at least internal"
        )

        let isStatic = node.modifiers.contains { modifier in
            modifier.name.tokenKind == .keyword(.static) || modifier.name.tokenKind == .keyword(.class)
        }

        let attributeNamespace = extractNamespace(from: jsAttribute)
        if attributeNamespace != nil {
            diagnose(
                node: jsAttribute,
                message: "Namespace parameter within @JS attribute is not supported for property declarations",
                hint:
                    "Remove the namespace from @JS attribute. If you need dedicated namespace, consider using a nested enum or class instead."
            )
        }

        let computedNamespace = computeNamespace(for: node)
        let finalNamespace: [String]?

        if let computed = computedNamespace, !computed.isEmpty {
            finalNamespace = computed
        } else {
            finalNamespace = nil
        }

        // Determine static context and validate placement
        let staticContext: StaticContext?

        switch state {
        case .classBody(_, let classKey):
            if isStatic {
                let classAbiName = exportedClassByName[classKey]?.abiName ?? "unknown"
                staticContext = .className(classAbiName)
            } else {
                staticContext = nil
            }
        case .enumBody(let enumName, let enumKey):
            if !isStatic {
                diagnose(node: node, message: "Only static properties are supported in enums")
                return .skipChildren
            }
            let isNamespaceEnum = exportedEnumByName[enumKey]?.cases.isEmpty ?? true
            // Use swiftCallName for the full Swift call path (handles nested enums correctly)
            let swiftCallName = exportedEnumByName[enumKey]?.swiftCallName ?? enumName
            staticContext =
                isStatic ? (isNamespaceEnum ? .namespaceEnum(swiftCallName) : .enumName(swiftCallName)) : nil
        case .topLevel:
            diagnose(node: node, message: "@JS var must be inside a @JS class or enum")
            return .skipChildren
        case .protocolBody(let protocolName, let protocolKey):
            return visitProtocolProperty(node: node, protocolName: protocolName, protocolKey: protocolKey)
        case .structBody(_, let structKey):
            if isStatic {
                let structAbiName = exportedStructByName[structKey]?.abiName ?? "unknown"
                staticContext = .structName(structAbiName)
            } else {
                diagnose(node: node, message: "@JS var must be static in structs (instance fields don't need @JS)")
                return .skipChildren
            }
        }

        let jsName = extractValidatedJSName(from: jsAttribute)
        if jsName != nil, node.bindings.count > 1 {
            diagnose(
                node: jsAttribute,
                message: "Name targets declaration with multiple bindings",
                hint: "Declare each property with a different JS name separately"
            )
        }

        // Process each binding (variable declaration)
        for binding in node.bindings {
            guard let pattern = binding.pattern.as(IdentifierPatternSyntax.self) else {
                diagnose(node: binding.pattern, message: "Complex patterns not supported for @JS properties")
                continue
            }

            let propertyName = pattern.identifier.text

            guard let typeAnnotation = binding.typeAnnotation else {
                diagnose(node: binding, message: "@JS property must have explicit type annotation")
                continue
            }

            guard
                let propertyType = withLookupErrors({
                    self.parent.lookupType(
                        for: typeAnnotation.type,
                        allowsNoncopyable: false,
                        allowsNonescapable: false,
                        errors: &$0
                    )
                })
            else {
                continue
            }

            // Check if property is readonly
            let isLet = node.bindingSpecifier.tokenKind == .keyword(.let)
            let isGetterOnly = node.bindings.contains(where: { self.hasOnlyGetter($0.accessorBlock) })

            let hasRestrictedSetter = node.modifiers.contains { modifier in
                modifier.isAccessControl && modifier.detail?.detail.text == "set" && !modifier.isAtLeastInternal
            }
            let isReadonly = isLet || isGetterOnly || hasRestrictedSetter

            let exportedProperty = ExportedProperty(
                name: propertyName,
                jsName: jsName,
                type: propertyType,
                isReadonly: isReadonly,
                isStatic: isStatic,
                namespace: finalNamespace,
                staticContext: staticContext,
                documentation: extractDocumentation(from: node)
            )

            if case .enumBody(_, let key) = state {
                if var currentEnum = exportedEnumByName[key] {
                    currentEnum.staticProperties.append(exportedProperty)
                    exportedEnumByName[key] = currentEnum
                }
            } else if case .structBody(_, let key) = state {
                exportedStructByName[key]?.properties.append(exportedProperty)
            } else if case .classBody(_, let key) = state {
                exportedClassByName[key]?.properties.append(exportedProperty)
            }
        }

        return .skipChildren
    }

    override func visit(_ node: ClassDeclSyntax) -> SyntaxVisitorContinueKind {
        let name = node.name.text

        guard let jsAttribute = node.attributes.firstJSAttribute else {
            return .skipChildren
        }

        let jsName = extractValidatedJSName(from: jsAttribute)

        if let aliasTarget = parent.extractAliasTarget(from: jsAttribute) {
            recordAlias(node: node, jsAttribute: jsAttribute, aliasTarget: aliasTarget)
            return .skipChildren
        }

        let namespaceResult = resolveNamespace(from: jsAttribute, for: node, declarationType: "class")
        guard namespaceResult.isValid else {
            return .skipChildren
        }
        let effectiveNamespace = namespaceResult.namespace
        let swiftCallName = parent.computeSwiftCallName(for: node, itemName: name)
        let explicitAccessControl = computeExplicitAtLeastInternalAccessControl(
            for: node,
            message: "Class visibility must be at least internal"
        )
        let classIdentityMode = extractIdentityMode(from: jsAttribute)
        let isFinal = node.modifiers.contains { $0.name.tokenKind == .keyword(.final) } ? true : nil
        let exportedClass = ExportedClass(
            name: name,
            jsName: jsName,
            swiftCallName: swiftCallName,
            explicitAccessControl: explicitAccessControl,
            constructor: nil,
            methods: [],
            properties: [],
            namespace: effectiveNamespace,
            jsNamespace: namespaceResult.jsNamespace,
            identityMode: classIdentityMode,
            documentation: extractDocumentation(from: node),
            isFinal: isFinal
        )
        let uniqueKey = makeKey(name: name, namespace: effectiveNamespace)

        stateStack.push(state: .classBody(name: name, key: uniqueKey))
        exportedClassByName[uniqueKey] = exportedClass
        exportedClassNames.append(uniqueKey)
        return .visitChildren
    }

    override func visitPost(_ node: ClassDeclSyntax) {
        // Make sure we pop the state stack only if we're in a class body state (meaning we successfully pushed)
        if case .classBody(_, _) = stateStack.current {
            stateStack.pop()
        }
    }

    override func visit(_ node: ExtensionDeclSyntax) -> SyntaxVisitorContinueKind {
        // Defer until all type declarations in the module have been collected.
        deferredExtensions.append(node)
        return .skipChildren
    }

    func diagnoseUnresolvedExtension(_ ext: ExtensionDeclSyntax) {
        guard containsJSAnnotatedDeclaration(ext.memberBlock.members) else {
            return
        }
        diagnose(
            node: ext.extendedType,
            message: "Unsupported type '\(ext.extendedType.trimmedDescription)'.",
            hint: "You can only extend `@JS` annotated types defined in the same module"
        )
    }

    private func containsJSAnnotatedDeclaration(_ members: MemberBlockItemListSyntax) -> Bool {
        let finder = JSAttributeFinder(viewMode: .sourceAccurate)
        finder.walk(members)
        return finder.found
    }

    /// Walks extension members under the matching type’s state, returning whether the type was found.
    func resolveExtension(_ ext: ExtensionDeclSyntax) -> Bool {
        guard let extendedDecl = parent.typeDeclResolver.resolveExtensionTarget(ext.extendedType) else {
            return false
        }
        let swiftCallName = parent.computeSwiftCallName(for: extendedDecl, itemName: extendedDecl.name.text)
        let state: State
        if let entry = exportedClassByName.first(where: { $0.value.swiftCallName == swiftCallName }) {
            state = .classBody(name: entry.value.name, key: entry.key)
        } else if let entry = exportedStructByName.first(where: { $0.value.swiftCallName == swiftCallName }) {
            state = .structBody(name: entry.value.name, key: entry.key)
        } else if let entry = exportedEnumByName.first(where: { $0.value.swiftCallName == swiftCallName }) {
            state = .enumBody(name: entry.value.name, key: entry.key)
        } else if exportedProtocolByName.values.contains(where: { $0.name == swiftCallName }) {
            diagnose(
                node: ext.extendedType,
                message: "Protocol extensions are not supported by BridgeJS.",
                hint: "You cannot extend `@JS` protocol '\(swiftCallName)' with additional members"
            )
            return true
        } else {
            return false
        }
        stateStack.push(state: state)
        for member in ext.memberBlock.members {
            walk(member)
        }
        stateStack.pop()
        return true
    }

    private func recordAlias(
        node: some SyntaxProtocol & NamedDeclSyntax,
        jsAttribute: AttributeSyntax,
        aliasTarget: TypeSyntax
    ) {
        let swiftCallName = parent.computeSwiftCallName(for: node, itemName: node.name.text)
        if extractJSName(from: jsAttribute) != nil {
            diagnose(
                node: jsAttribute,
                message: "A separate name for JavaScript is not supported on `@JS(as:)` types",
                hint: "Remove the name argument; an alias adopts its target's representation"
            )
            return
        }
        if extractNamespace(from: jsAttribute) != nil {
            errors.append(
                DiagnosticError(
                    node: node,
                    message: "`namespace` is not supported on `@JS(as:)` types",
                    hint: "Remove the `namespace:` argument; an alias adopts its target's representation"
                )
            )
            return
        }
        var lookupErrors: [DiagnosticError] = []
        guard
            let aliasBridgeType = parent.aliasType(
                target: aliasTarget,
                swiftCallName: swiftCallName,
                errors: &lookupErrors
            ),
            case .alias(_, let underlying) = aliasBridgeType
        else {
            errors.append(contentsOf: lookupErrors)
            return
        }
        guard underlying.aliasConformanceProtocols != nil else {
            errors.append(
                DiagnosticError(
                    node: aliasTarget,
                    message: "Representation \(underlying.swiftType) is not supported"
                )
            )
            return
        }
        exportedAliases.append(
            ExportedAlias(swiftCallName: swiftCallName, underlying: underlying)
        )
    }

    override func visit(_ node: EnumDeclSyntax) -> SyntaxVisitorContinueKind {
        guard let jsAttribute = node.attributes.firstJSAttribute else {
            return .skipChildren
        }

        let jsName = extractValidatedJSName(from: jsAttribute)

        if let aliasTarget = parent.extractAliasTarget(from: jsAttribute) {
            recordAlias(node: node, jsAttribute: jsAttribute, aliasTarget: aliasTarget)
            return .skipChildren
        }

        let name = node.name.text

        let rawType: String? = node.inheritanceClause?.inheritedTypes.first { inheritedType in
            let typeName = inheritedType.type.trimmedDescription
            return ExportSwiftConstants.supportedRawTypes.contains(typeName)
        }?.type.trimmedDescription

        let namespaceResult = resolveNamespace(from: jsAttribute, for: node, declarationType: "enum")
        guard namespaceResult.isValid else {
            return .skipChildren
        }
        let effectiveNamespace = namespaceResult.namespace
        let emitStyle = extractEnumStyle(from: jsAttribute) ?? .const
        let swiftCallName = parent.computeSwiftCallName(for: node, itemName: name)
        let explicitAccessControl = computeExplicitAtLeastInternalAccessControl(
            for: node,
            message: "Enum visibility must be at least internal"
        )

        // Create enum directly in dictionary
        let exportedEnum = ExportedEnum(
            name: name,
            jsName: jsName,
            swiftCallName: swiftCallName,
            explicitAccessControl: explicitAccessControl,
            cases: [],  // Will be populated in visit(EnumCaseDeclSyntax)
            rawType: SwiftEnumRawType(rawType),
            namespace: effectiveNamespace,
            jsNamespace: namespaceResult.jsNamespace,
            emitStyle: emitStyle,
            staticMethods: [],
            staticProperties: [],
            documentation: extractDocumentation(from: node)
        )

        let enumUniqueKey = makeKey(name: name, namespace: effectiveNamespace)
        exportedEnumByName[enumUniqueKey] = exportedEnum
        exportedEnumNames.append(enumUniqueKey)

        stateStack.push(state: .enumBody(name: name, key: enumUniqueKey))

        return .visitChildren
    }

    override func visitPost(_ node: EnumDeclSyntax) {
        guard let jsAttribute = node.attributes.firstJSAttribute else {
            // Only pop if we have a valid enum that was processed
            if case .enumBody(_, _) = stateStack.current {
                stateStack.pop()
            }
            return
        }

        guard case .enumBody(_, let enumKey) = stateStack.current else {
            return
        }

        guard let exportedEnum = exportedEnumByName[enumKey] else {
            stateStack.pop()
            return
        }

        let emitStyle = exportedEnum.emitStyle

        if case .tsEnum = emitStyle {
            if exportedEnum.rawType == .bool {
                diagnose(
                    node: jsAttribute,
                    message: "TypeScript enum style is not supported for Bool raw-value enums",
                    hint: "Use enumStyle: .const or change the raw type to String or a numeric type"
                )
            }
            if !exportedEnum.staticMethods.isEmpty {
                diagnose(
                    node: jsAttribute,
                    message: "TypeScript enum style does not support static functions",
                    hint: "Use enumStyle: .const to generate a const object that supports static functions"
                )
            }
        }

        if exportedEnum.cases.contains(where: { !$0.associatedValues.isEmpty }) {
            if case .tsEnum = emitStyle {
                diagnose(
                    node: jsAttribute,
                    message: "TypeScript enum style is not supported for associated value enums",
                    hint: "Use enumStyle: .const in order to map associated-value enums"
                )
            }
            for enumCase in exportedEnum.cases {
                for associatedValue in enumCase.associatedValues {
                    if !associatedValue.type.isSupportedAsAssociatedValue() {
                        diagnose(
                            node: node,
                            message: "Unsupported associated value type: \(associatedValue.type.swiftType)",
                            hint:
                                "Only primitive types, enums, structs, classes, JSObject, arrays, and their optionals are supported in associated-value enums"
                        )
                    }
                }
            }
        }

        stateStack.pop()
    }

    override func visit(_ node: ProtocolDeclSyntax) -> SyntaxVisitorContinueKind {
        guard let jsAttribute = node.attributes.firstJSAttribute else {
            return .skipChildren
        }

        let jsName = extractValidatedJSName(from: jsAttribute)

        if let aliasTarget = parent.extractAliasTarget(from: jsAttribute), jsName != nil {
            recordAlias(node: node, jsAttribute: jsAttribute, aliasTarget: aliasTarget)
            return .skipChildren
        }

        let name = node.name.text

        let namespaceResult = resolveNamespace(from: jsAttribute, for: node, declarationType: "protocol")
        guard namespaceResult.isValid else {
            return .skipChildren
        }
        let effectiveNamespace = namespaceResult.namespace
        _ = computeExplicitAtLeastInternalAccessControl(
            for: node,
            message: "Protocol visibility must be at least internal"
        )

        let protocolUniqueKey = makeKey(name: name, namespace: effectiveNamespace)

        var inheritedJSProtocols: [String] = []
        for inherited in node.inheritanceClause?.inheritedTypes ?? [] {
            guard let baseName = parent.resolveJSProtocolConstraint(for: inherited.type) else { continue }
            guard parent.typeDeclResolver.resolve(inherited.type)?.is(ProtocolDeclSyntax.self) == true else {
                diagnose(
                    node: inherited,
                    message: "Refining @JS protocol '\(baseName)' from another module is not supported yet.",
                    hint:
                        "Declare the inherited requirements on '\(name)' directly, or move the base protocol into this module."
                )
                return .skipChildren
            }
            if !inheritedJSProtocols.contains(baseName) {
                inheritedJSProtocols.append(baseName)
            }
        }

        exportedProtocolByName[protocolUniqueKey] = ExportedProtocol(
            name: name,
            jsName: jsName,
            methods: [],
            properties: [],
            namespace: effectiveNamespace,
            jsNamespace: namespaceResult.jsNamespace,
            documentation: extractDocumentation(from: node)
        )

        stateStack.push(state: .protocolBody(name: name, key: protocolUniqueKey))

        var methods: [ExportedFunction] = []
        for member in node.memberBlock.members {
            if let funcDecl = member.decl.as(FunctionDeclSyntax.self) {
                if let exportedFunction = visitProtocolMethod(
                    node: funcDecl,
                    protocolName: name,
                    namespace: effectiveNamespace
                ) {
                    methods.append(exportedFunction)
                }
            } else if let varDecl = member.decl.as(VariableDeclSyntax.self) {
                _ = visitProtocolProperty(node: varDecl, protocolName: name, protocolKey: protocolUniqueKey)
            }
        }

        let exportedProtocol = ExportedProtocol(
            name: name,
            jsName: jsName,
            methods: methods,
            properties: exportedProtocolByName[protocolUniqueKey]?.properties ?? [],
            namespace: effectiveNamespace,
            jsNamespace: namespaceResult.jsNamespace,
            documentation: extractDocumentation(from: node),
            inheritedJSProtocols: inheritedJSProtocols.isEmpty ? nil : inheritedJSProtocols,
            isGenericBridgeable: (node.inheritanceClause?.inheritedTypes ?? []).contains {
                parent.inheritsGenericBridgeability(for: $0.type)
            } ? true : nil
        )

        exportedProtocolByName[protocolUniqueKey] = exportedProtocol
        exportedProtocolNames.append(protocolUniqueKey)

        stateStack.pop()

        return .skipChildren
    }

    override func visit(_ node: StructDeclSyntax) -> SyntaxVisitorContinueKind {
        guard let jsAttribute = node.attributes.firstJSAttribute else {
            return .skipChildren
        }

        let jsName = extractValidatedJSName(from: jsAttribute)

        if let aliasTarget = parent.extractAliasTarget(from: jsAttribute) {
            recordAlias(node: node, jsAttribute: jsAttribute, aliasTarget: aliasTarget)
            return .skipChildren
        }

        let name = node.name.text

        let namespaceResult = resolveNamespace(from: jsAttribute, for: node, declarationType: "struct")
        guard namespaceResult.isValid else {
            return .skipChildren
        }
        let effectiveNamespace = namespaceResult.namespace
        let swiftCallName = parent.computeSwiftCallName(for: node, itemName: name)
        let explicitAccessControl = computeExplicitAtLeastInternalAccessControl(
            for: node,
            message: "Struct visibility must be at least internal"
        )

        var properties: [ExportedProperty] = []

        // Process all variables in struct as readonly (value semantics) and don't require @JS
        for member in node.memberBlock.members {
            if let varDecl = member.decl.as(VariableDeclSyntax.self) {
                let isStatic = varDecl.modifiers.contains { modifier in
                    modifier.name.tokenKind == .keyword(.static) || modifier.name.tokenKind == .keyword(.class)
                }

                // Handled with error in visitVariable
                if varDecl.attributes.hasJSAttribute() {
                    continue
                }
                // Skips static non-@JS properties
                if isStatic {
                    continue
                }

                _ = computeExplicitAtLeastInternalAccessControl(
                    for: varDecl,
                    message: "Struct field visibility must be at least internal"
                )

                for binding in varDecl.bindings {
                    guard let pattern = binding.pattern.as(IdentifierPatternSyntax.self) else {
                        continue
                    }

                    let fieldName = pattern.identifier.text

                    guard let typeAnnotation = binding.typeAnnotation else {
                        diagnose(node: binding, message: "Struct field must have explicit type annotation")
                        continue
                    }

                    guard
                        let fieldType = withLookupErrors({
                            self.parent.lookupType(
                                for: typeAnnotation.type,
                                allowsNoncopyable: false,
                                allowsNonescapable: false,
                                errors: &$0
                            )
                        })
                    else {
                        continue
                    }

                    let property = ExportedProperty(
                        name: fieldName,
                        type: fieldType,
                        isReadonly: true,
                        isStatic: false,
                        namespace: effectiveNamespace,
                        staticContext: nil,
                        documentation: extractDocumentation(from: varDecl)
                    )
                    properties.append(property)
                }
            }
        }

        let structUniqueKey = makeKey(name: name, namespace: effectiveNamespace)
        let exportedStruct = ExportedStruct(
            name: name,
            jsName: jsName,
            swiftCallName: swiftCallName,
            explicitAccessControl: explicitAccessControl,
            properties: properties,
            methods: [],
            namespace: effectiveNamespace,
            jsNamespace: namespaceResult.jsNamespace,
            documentation: extractDocumentation(from: node)
        )

        exportedStructByName[structUniqueKey] = exportedStruct
        exportedStructNames.append(structUniqueKey)

        stateStack.push(state: .structBody(name: name, key: structUniqueKey))

        return .visitChildren
    }

    override func visitPost(_ node: StructDeclSyntax) {
        if case .structBody(_, let structKey) = stateStack.current {
            stateStack.pop()
            validateStructInitOrder(node: node, structKey: structKey)
        }
    }

    private func validateStructInitOrder(node: StructDeclSyntax, structKey: String) {
        guard let exportedStruct = exportedStructByName[structKey],
            let constructor = exportedStruct.constructor
        else {
            // No explicit @JS init — synthesized memberwise init is assumed,
            // which always matches declaration order.
            return
        }

        let instanceProps = exportedStruct.properties.filter { !$0.isStatic }
        let expectedLabels = instanceProps.map(\.name)
        let actualLabels = constructor.parameters.compactMap(\.label)

        guard expectedLabels != actualLabels else { return }

        // Find the @JS init node so we can point the diagnostic at it.
        let initNode: (any SyntaxProtocol) =
            node.memberBlock.members
            .compactMap { $0.decl.as(InitializerDeclSyntax.self) }
            .first(where: { $0.attributes.hasJSAttribute() })
            ?? node

        let expectedOrder = expectedLabels.joined(separator: ", ")
        let actualOrder = actualLabels.joined(separator: ", ")

        diagnose(
            node: initNode,
            message:
                "@JS struct initializer parameters must match stored properties in declaration order. Expected (\(expectedOrder)), got (\(actualOrder))",
            hint:
                "Reorder the initializer parameters to match the property declaration order, or remove the @JS init to use the synthesized memberwise initializer"
        )
    }

    private func visitProtocolMethod(
        node: FunctionDeclSyntax,
        protocolName: String,
        namespace: [String]?
    ) -> ExportedFunction? {
        if let jsAttribute = node.attributes.firstJSAttribute {
            diagnoseUnsupportedJSName(from: jsAttribute)
        }

        let name = node.name.text

        let parameters = parseParameters(
            from: node.signature.parameterClause,
            allowDefaults: false,
            allowsNoncopyable: false
        )

        let returnType: BridgeType
        if let returnClause = node.signature.returnClause {
            let resolvedType = withLookupErrors {
                self.parent.lookupType(
                    for: returnClause.type,
                    allowsNoncopyable: false,
                    allowsNonescapable: false,
                    errors: &$0
                )
            }

            if let type = resolvedType, case .nullable(let wrappedType, _) = type, wrappedType.isOptional {
                diagnoseNestedOptional(node: returnClause.type, type: returnClause.type.trimmedDescription)
                return nil
            }

            guard let type = resolvedType else { return nil }
            returnType = type
        } else {
            returnType = .void
        }

        let abiName = ABINameGenerator.generateABIName(
            baseName: name,
            namespace: namespace,
            className: protocolName
        )

        guard let effects = collectEffects(signature: node.signature) else {
            return nil
        }

        return ExportedFunction(
            name: name,
            abiName: abiName,
            parameters: parameters,
            returnType: returnType,
            effects: effects,
            namespace: namespace,
            staticContext: nil,
            documentation: extractDocumentation(from: node)
        )
    }

    private func visitProtocolProperty(
        node: VariableDeclSyntax,
        protocolName: String,
        protocolKey: String
    ) -> SyntaxVisitorContinueKind {
        if let jsAttribute = node.attributes.firstJSAttribute {
            diagnoseUnsupportedJSName(from: jsAttribute)
        }

        for binding in node.bindings {
            guard let pattern = binding.pattern.as(IdentifierPatternSyntax.self) else {
                diagnose(node: binding.pattern, message: "Complex patterns not supported for protocol properties")
                continue
            }

            let propertyName = pattern.identifier.text

            guard let typeAnnotation = binding.typeAnnotation else {
                diagnose(node: binding, message: "Protocol property must have explicit type annotation")
                continue
            }

            guard
                let propertyType = withLookupErrors({
                    self.parent.lookupType(
                        for: typeAnnotation.type,
                        allowsNoncopyable: false,
                        allowsNonescapable: false,
                        errors: &$0
                    )
                })
            else {
                continue
            }

            guard let accessorBlock = binding.accessorBlock else {
                diagnose(
                    node: binding,
                    message: "Protocol property must specify { get } or { get set }",
                    hint: "Add { get } for readonly or { get set } for readwrite property"
                )
                continue
            }

            let isReadonly = hasOnlyGetter(accessorBlock)

            let exportedProperty = ExportedProtocolProperty(
                name: propertyName,
                type: propertyType,
                isReadonly: isReadonly,
                documentation: extractDocumentation(from: node)
            )

            if var currentProtocol = exportedProtocolByName[protocolKey] {
                var properties = currentProtocol.properties
                properties.append(exportedProperty)

                currentProtocol = ExportedProtocol(
                    name: currentProtocol.name,
                    jsName: currentProtocol.jsName,
                    methods: currentProtocol.methods,
                    properties: properties,
                    namespace: currentProtocol.namespace,
                    jsNamespace: currentProtocol.jsNamespace,
                    documentation: currentProtocol.documentation
                )
                exportedProtocolByName[protocolKey] = currentProtocol
            }
        }

        return .skipChildren
    }

    private func hasOnlyGetter(_ accessorBlock: AccessorBlockSyntax?) -> Bool {
        switch accessorBlock?.accessors {
        case .accessors(let accessors):
            // Has accessors - check if it only has a getter (no setter, willSet, or didSet)
            return !accessors.contains(where: { accessor in
                let tokenKind = accessor.accessorSpecifier.tokenKind
                return tokenKind == .keyword(.set) || tokenKind == .keyword(.willSet)
                    || tokenKind == .keyword(.didSet)
            })
        case .getter:
            // Has only a getter block
            return true
        case nil:
            // No accessor block - this is a stored property, not readonly
            return false
        }
    }

    override func visit(_ node: EnumCaseDeclSyntax) -> SyntaxVisitorContinueKind {
        guard case .enumBody(_, let enumKey) = stateStack.current else {
            return .visitChildren
        }

        for element in node.elements {
            let caseName = SwiftToSkeleton.normalizeIdentifier(element.name.text)
            let rawValue: String?
            var associatedValues: [AssociatedValue] = []

            if exportedEnumByName[enumKey]?.rawType != nil {
                if let stringLiteral = element.rawValue?.value.as(StringLiteralExprSyntax.self) {
                    rawValue = stringLiteral.segments.first?.as(StringSegmentSyntax.self)?.content.text
                } else if let boolLiteral = element.rawValue?.value.as(BooleanLiteralExprSyntax.self) {
                    rawValue = boolLiteral.literal.text
                } else {
                    var numericExpr = element.rawValue?.value
                    var isNegative = false

                    // Check for prefix operator (for negative numbers)
                    if let prefixExpr = numericExpr?.as(PrefixOperatorExprSyntax.self),
                        prefixExpr.operator.text == "-"
                    {
                        numericExpr = prefixExpr.expression
                        isNegative = true
                    }

                    if let intLiteral = numericExpr?.as(IntegerLiteralExprSyntax.self) {
                        rawValue = isNegative ? "-\(intLiteral.literal.text)" : intLiteral.literal.text
                    } else if let floatLiteral = numericExpr?.as(FloatLiteralExprSyntax.self) {
                        rawValue = isNegative ? "-\(floatLiteral.literal.text)" : floatLiteral.literal.text
                    } else {
                        rawValue = nil
                    }
                }
            } else {
                rawValue = nil
            }
            if let parameterClause = element.parameterClause {
                for param in parameterClause.parameters {
                    guard
                        let bridgeType = withLookupErrors({
                            parent.lookupType(
                                for: param.type,
                                allowsNoncopyable: false,
                                allowsNonescapable: false,
                                errors: &$0
                            )
                        })
                    else {
                        continue
                    }

                    let label = param.firstName?.text
                    associatedValues.append(AssociatedValue(label: label, type: bridgeType))
                }
            }
            let enumCase = EnumCase(
                name: caseName,
                rawValue: rawValue,
                associatedValues: associatedValues
            )
            exportedEnumByName[enumKey]?.cases.append(enumCase)
        }

        return .visitChildren
    }

    /// Computes inherited namespaces using Swift names for ABI generation or public names for exports.
    private func computeNamespace(
        for node: some SyntaxProtocol,
        includeParentTypes: Bool = false,
        useJSNames: Bool = false
    ) -> [String]? {
        var namespace: [String] = []

        for declaration in parent.enclosingDeclarations(of: node) {
            let name: String
            let jsAttribute: AttributeSyntax
            if let enumDecl = declaration.as(EnumDeclSyntax.self),
                let attribute = enumDecl.attributes.firstJSAttribute,
                !enumDecl.memberBlock.members.contains(where: { $0.decl.is(EnumCaseDeclSyntax.self) })
            {
                name = enumDecl.name.text
                jsAttribute = attribute
            } else if includeParentTypes, let structDecl = declaration.as(StructDeclSyntax.self),
                let attribute = structDecl.attributes.firstJSAttribute
            {
                name = structDecl.name.text
                jsAttribute = attribute
            } else if includeParentTypes, let classDecl = declaration.as(ClassDeclSyntax.self),
                let attribute = classDecl.attributes.firstJSAttribute
            {
                name = classDecl.name.text
                jsAttribute = attribute
            } else {
                continue
            }
            namespace.insert(useJSNames ? extractJSName(from: jsAttribute) ?? name : name, at: 0)
            if let explicitNamespace = extractNamespace(from: jsAttribute) {
                namespace = explicitNamespace + namespace
                break
            }
        }

        return namespace.isEmpty ? nil : namespace
    }

    /// Requires the node to have at least internal access control.
    private func computeExplicitAtLeastInternalAccessControl(
        for node: some WithModifiersSyntax,
        message: String
    ) -> String? {
        var parent = node.parent
        while let current = parent, !current.is(DeclSyntax.self) {
            parent = current.parent
        }
        guard
            let accessControl = node.explicitAccessControl
                ?? parent?.as(ExtensionDeclSyntax.self)?.explicitAccessControl
        else {
            return nil
        }
        guard accessControl.isAtLeastInternal else {
            diagnose(
                node: accessControl,
                message: message,
                hint: "Use `internal`, `package` or `public` access control"
            )
            return nil
        }
        return accessControl.name.text
    }
}

fileprivate extension BridgeType {
    /// Returns true if a value of `expectedType` can be assigned to this type.
    func isCompatibleWith(_ expectedType: BridgeType) -> Bool {
        switch (self, expectedType) {
        case let (lhs, rhs) where lhs == rhs:
            return true
        case (.nullable(let wrapped, _), expectedType):
            return wrapped == expectedType
        default:
            return false
        }
    }
}

import SwiftSyntax
#if canImport(BridgeJSSkeleton)
import BridgeJSSkeleton
#endif
#if canImport(BridgeJSUtilities)
import BridgeJSUtilities
#endif

private final class ImportSwiftMacrosJSImportTypeNameCollector: SyntaxAnyVisitor {
    var typeNames: Set<String> = []

    private func visitTypeDecl(_ attributes: AttributeListSyntax?, _ name: String) -> SyntaxVisitorContinueKind {
        if ImportSwiftMacrosAPICollector.AttributeChecker.hasJSClassAttribute(attributes) {
            typeNames.insert(name)
        }
        return .visitChildren
    }

    override func visit(_ node: StructDeclSyntax) -> SyntaxVisitorContinueKind {
        visitTypeDecl(node.attributes, node.name.text)
    }

    override func visit(_ node: ClassDeclSyntax) -> SyntaxVisitorContinueKind {
        visitTypeDecl(node.attributes, node.name.text)
    }
}

private final class ImportSwiftMacrosAPICollector: SyntaxAnyVisitor {
    var importedFunctions: [ImportedFunctionSkeleton] = []
    var importedTypes: [ImportedTypeSkeleton] = []
    var importedGlobalGetters: [ImportedGetterSkeleton] = []
    var importedModulePathNodes: [String: Syntax] = [:]
    var errors: [DiagnosticError] = []

    private let inputFilePath: String
    private var jsClassNames: Set<String>
    private let parent: SwiftToSkeleton
    // MARK: - State Management

    enum State {
        case topLevel
        case jsClassBody(name: String)
    }

    private var stateStack: [State] = [.topLevel]
    var state: State {
        return stateStack.last!
    }

    // Current type being collected (when in jsClassBody state)
    private struct CurrentType {
        let name: String
        let jsName: String?
        let from: JSImportFrom?
        let accessLevel: BridgeJSAccessLevel
        let isNoncopyable: Bool
        var constructor: ImportedConstructorSkeleton?
        var methods: [ImportedFunctionSkeleton]
        var staticMethods: [ImportedFunctionSkeleton]
        var getters: [ImportedGetterSkeleton]
        var setters: [ImportedSetterSkeleton]
    }
    private var currentType: CurrentType?

    // MARK: - Attribute Checking

    /// Helper struct for checking and extracting attributes
    fileprivate struct AttributeChecker {
        static func hasJSFunctionAttribute(_ attributes: AttributeListSyntax?) -> Bool {
            hasAttribute(attributes, name: "JSFunction")
        }

        static func firstJSFunctionAttribute(_ attributes: AttributeListSyntax?) -> AttributeSyntax? {
            firstAttribute(attributes, named: "JSFunction")
        }

        static func hasJSGetterAttribute(_ attributes: AttributeListSyntax?) -> Bool {
            hasAttribute(attributes, name: "JSGetter")
        }

        static func firstJSGetterAttribute(_ attributes: AttributeListSyntax?) -> AttributeSyntax? {
            firstAttribute(attributes, named: "JSGetter")
        }

        static func hasJSSetterAttribute(_ attributes: AttributeListSyntax?) -> Bool {
            hasAttribute(attributes, name: "JSSetter")
        }

        static func firstJSSetterAttribute(_ attributes: AttributeListSyntax?) -> AttributeSyntax? {
            firstAttribute(attributes, named: "JSSetter")
        }

        static func hasJSClassAttribute(_ attributes: AttributeListSyntax?) -> Bool {
            hasAttribute(attributes, name: "JSClass")
        }

        static func firstJSClassAttribute(_ attributes: AttributeListSyntax?) -> AttributeSyntax? {
            firstAttribute(attributes, named: "JSClass")
        }

        static func firstAttribute(_ attributes: AttributeListSyntax?, named name: String) -> AttributeSyntax? {
            attributes?.first { $0.as(AttributeSyntax.self)?.attributeNameText == name }?.as(AttributeSyntax.self)
        }

        static func hasAttribute(_ attributes: AttributeListSyntax?, name: String) -> Bool {
            guard let attributes else { return false }
            return attributes.contains { attribute in
                guard let syntax = attribute.as(AttributeSyntax.self) else { return false }
                return syntax.attributeNameText == name
            }
        }

    }

    /// The result of reading a `jsName:` argument.
    struct ExtractedJSName {
        /// The JavaScript member name to look up.
        ///
        /// `.default` normalizes to `"default"`: in ECMAScript a module's default
        /// export *is* its `default` named export, so no separate representation
        /// is needed downstream.
        let memberName: String
        /// True when the source spelled `.default` rather than a string literal.
        let isDefaultExportSpelling: Bool
    }

    /// Extracts the `jsName` argument value from an attribute, if present.
    private func extractJSName(from attribute: AttributeSyntax) -> ExtractedJSName? {
        guard let arguments = attribute.arguments?.as(LabeledExprListSyntax.self),
            let argument = arguments.first(where: { $0.label?.text == "jsName" })
        else {
            return nil
        }

        if let stringLiteral = argument.expression.as(StringLiteralExprSyntax.self),
            let value = stringLiteral.representedLiteralValue
        {
            return ExtractedJSName(memberName: value, isDefaultExportSpelling: false)
        }

        // An explicit `jsName: nil` means the same as omitting the argument.
        if argument.expression.is(NilLiteralExprSyntax.self) {
            return nil
        }

        // Accept the explicit `.name("...")` spelling of a plain member name.
        if let call = argument.expression.as(FunctionCallExprSyntax.self),
            call.calledExpression.trimmedDescription.split(separator: ".").last == "name"
        {
            guard call.arguments.count == 1,
                let literal = call.arguments.first?.expression.as(StringLiteralExprSyntax.self),
                let value = literal.representedLiteralValue
            else {
                errors.append(
                    DiagnosticError(
                        node: call.arguments.first?.expression ?? argument.expression,
                        message: "jsName must be a string literal or '.default'."
                    )
                )
                return nil
            }
            return ExtractedJSName(memberName: value, isDefaultExportSpelling: false)
        }

        // Accept `.default`, `JSName.default`, and the backticked spellings.
        let description = argument.expression.trimmedDescription
        let caseName = description.split(separator: ".").last.map(String.init) ?? description
        if caseName == "default" || caseName == "`default`" {
            return ExtractedJSName(memberName: "default", isDefaultExportSpelling: true)
        }

        errors.append(
            DiagnosticError(
                node: argument.expression,
                message: "jsName must be a string literal or '.default'."
            )
        )
        return nil
    }

    /// Validates that a `jsName: .default` spelling appears somewhere it can mean something.
    ///
    /// `.default` names the default export of an ECMAScript module, so it only makes
    /// sense on a top-level declaration that has a `from: .module(...)` origin.
    private func validateDefaultExportUsage(
        _ extracted: ExtractedJSName?,
        from: JSImportFrom?,
        node: some SyntaxProtocol,
        isSetter: Bool = false
    ) {
        guard let extracted, extracted.isDefaultExportSpelling else { return }

        if isSetter {
            errors.append(
                DiagnosticError(
                    node: node,
                    message: "'jsName: .default' is not supported on @JSSetter; "
                        + "ECMAScript module bindings are read-only."
                )
            )
            return
        }
        if case .jsClassBody = state {
            errors.append(
                DiagnosticError(
                    node: node,
                    message: "'jsName: .default' is not supported on a class member; "
                        + "members have no module origin. Did you mean jsName: \"default\"?"
                )
            )
            return
        }
        switch from {
        case .module, .snippet:
            return
        case .global:
            errors.append(
                DiagnosticError(
                    node: node,
                    message: "'jsName: .default' requires 'from: .module(...)' or 'from: .snippet(...)'; "
                        + "globalThis has no default export."
                )
            )
        case nil:
            errors.append(
                DiagnosticError(
                    node: node,
                    message: "'jsName: .default' requires 'from: .module(...)' or 'from: .snippet(...)'."
                )
            )
        }
    }

    private func extractJSImportFrom(from attribute: AttributeSyntax) -> JSImportFrom? {
        guard let arguments = attribute.arguments?.as(LabeledExprListSyntax.self),
            let argument = arguments.first(where: { $0.label?.text == "from" })
        else {
            return nil
        }

        if let call = argument.expression.as(FunctionCallExprSyntax.self),
            let caseName = call.calledExpression.trimmedDescription.split(separator: ".").last,
            caseName == "module" || caseName == "snippet"
        {
            let isSnippet = caseName == "snippet"
            guard call.arguments.count == 1,
                let pathExpression = call.arguments.first?.expression,
                let literal = pathExpression.as(StringLiteralExprSyntax.self),
                let path = literal.representedLiteralValue
            else {
                errors.append(
                    DiagnosticError(
                        node: call.arguments.first?.expression ?? argument.expression,
                        message: isSnippet
                            ? "JavaScript snippet path must be a string literal."
                            : "JavaScript module specifier must be a string literal."
                    )
                )
                return nil
            }
            guard !path.isEmpty else {
                errors.append(
                    DiagnosticError(
                        node: literal,
                        message: isSnippet
                            ? "JavaScript snippet path must not be empty."
                            : "JavaScript module specifier must not be empty."
                    )
                )
                return nil
            }
            if isSnippet {
                // Full validation of the path happens in `finalize()`, where the file
                // can also be checked for existence.
                if importedModulePathNodes[path] == nil {
                    importedModulePathNodes[path] = Syntax(literal)
                }
                return .snippet(path)
            }
            guard !path.hasPrefix("/") else {
                errors.append(
                    DiagnosticError(
                        node: literal,
                        message: "'\(path)' looks like a file in this target. "
                            + "Use 'from: .snippet(\"\(path)\")' for a JavaScript file you ship with the target, "
                            + "and 'from: .module(...)' for an external module (e.g. 'node:path')."
                    )
                )
                return nil
            }
            guard !path.hasPrefix("./"), !path.hasPrefix("../"), path != ".", path != ".." else {
                errors.append(
                    DiagnosticError(
                        node: literal,
                        message: "Relative JavaScript module specifiers are not supported: '\(path)'. "
                            + "Use 'from: .snippet(\"/path/to/file.js\")' for a file in this target, "
                            + "or a bare specifier for an external module (e.g. 'node:path')."
                    )
                )
                return nil
            }
            return .module(path)
        }

        // Accept `.global`, `JSImportFrom.global`, etc.
        let description = argument.expression.trimmedDescription
        let caseName = description.split(separator: ".").last.map(String.init) ?? description
        return caseName == "global" ? .global : nil
    }

    // MARK: - Validation Helpers

    /// Common validation result for setter functions
    private struct SetterValidationResult {
        let effects: Effects
        let jsName: String?
        let firstParam: FunctionParameterSyntax
        let valueType: BridgeType
    }

    /// Validates effects (throws required, async only supported for @JSFunction)
    private func validateEffects(
        _ effects: FunctionEffectSpecifiersSyntax?,
        node: some SyntaxProtocol,
        attributeName: String
    ) -> Effects? {
        guard let effects = parseEffects(effects) else {
            errors.append(
                DiagnosticError(
                    node: node,
                    message: "@\(attributeName) declarations must be throws.",
                    hint: "Declare the function as 'throws(JSException)'."
                )
            )
            return nil
        }
        if effects.isAsync && attributeName != "JSFunction" {
            errors.append(
                DiagnosticError(
                    node: node,
                    message: "@\(attributeName) declarations do not support async yet."
                )
            )
            return nil
        }
        return effects
    }

    /// Validates a setter function and extracts common information
    private func validateSetter(_ node: FunctionDeclSyntax, jsSetter: AttributeSyntax) -> SetterValidationResult? {
        guard let effects = validateEffects(node.signature.effectSpecifiers, node: node, attributeName: "JSSetter")
        else {
            return nil
        }

        let extractedJSName = extractJSName(from: jsSetter)
        validateDefaultExportUsage(extractedJSName, from: nil, node: node, isSetter: true)
        let jsName = extractedJSName?.memberName
        let parameters = node.signature.parameterClause.parameters

        guard let firstParam = parameters.first else {
            errors.append(
                DiagnosticError(
                    node: node,
                    message: "@JSSetter function must have at least one parameter."
                )
            )
            return nil
        }

        if firstParam.type.is(MissingTypeSyntax.self) {
            errors.append(
                DiagnosticError(
                    node: firstParam,
                    message: "All @JSSetter parameters must have explicit types."
                )
            )
            return nil
        }

        guard
            let valueType = withLookupErrors({
                parent.lookupType(for: firstParam.type, allowsNoncopyable: true, allowsNonescapable: false, errors: &$0)
            })
        else {
            return nil
        }

        return SetterValidationResult(
            effects: effects,
            jsName: jsName,
            firstParam: firstParam,
            valueType: valueType
        )
    }

    // MARK: - Property Name Resolution

    /// Helper for resolving property names from setter function names.
    private struct PropertyNameResolver {
        /// Resolves property name and function base name from a setter function.
        /// - Returns: (propertyName, functionBaseName) where `propertyName` is derived from the setter name,
        ///   and `functionBaseName` has lowercase first char for ABI generation.
        static func resolve(
            functionName: String,
            normalizeIdentifier: (String) -> String
        ) -> (propertyName: String, functionBaseName: String)? {
            let rawFunctionName =
                functionName.hasPrefix("`") && functionName.hasSuffix("`") && functionName.count > 2
                ? String(functionName.dropFirst().dropLast())
                : functionName

            guard rawFunctionName.hasPrefix("set"), rawFunctionName.count > 3 else {
                return nil
            }

            let derivedPropertyName = String(rawFunctionName.dropFirst(3))
            let normalized = normalizeIdentifier(derivedPropertyName)
            let propertyName = normalized.prefix(1).lowercased() + normalized.dropFirst()
            return (propertyName: propertyName, functionBaseName: propertyName)
        }
    }

    init(inputFilePath: String, knownJSClassNames: Set<String>, parent: SwiftToSkeleton) {
        self.inputFilePath = inputFilePath
        self.jsClassNames = knownJSClassNames
        self.parent = parent
        super.init(viewMode: .sourceAccurate)
    }

    private func withLookupErrors<T>(_ body: (inout [DiagnosticError]) -> T) -> T {
        var errs = self.errors
        defer { self.errors = errs }
        return body(&errs)
    }

    private func enterJSClass(
        _ typeName: String,
        jsName: String?,
        from: JSImportFrom?,
        accessLevel: BridgeJSAccessLevel,
        isNoncopyable: Bool
    ) {
        stateStack.append(.jsClassBody(name: typeName))
        currentType = CurrentType(
            name: typeName,
            jsName: jsName,
            from: from,
            accessLevel: accessLevel,
            isNoncopyable: isNoncopyable,
            constructor: nil,
            methods: [],
            staticMethods: [],
            getters: [],
            setters: []
        )
    }

    private func exitJSClass() {
        if case .jsClassBody(let typeName) = state, let type = currentType, type.name == typeName {
            importedTypes.append(
                ImportedTypeSkeleton(
                    name: type.name,
                    jsName: type.jsName,
                    from: type.from,
                    isNoncopyable: type.isNoncopyable,
                    constructor: type.constructor,
                    methods: type.methods,
                    staticMethods: type.staticMethods,
                    getters: type.getters,
                    setters: type.setters,
                    documentation: nil,
                    accessLevel: type.accessLevel
                )
            )
            currentType = nil
        }
        stateStack.removeLast()
    }

    override func visit(_ node: StructDeclSyntax) -> SyntaxVisitorContinueKind {
        if AttributeChecker.hasJSClassAttribute(node.attributes) {
            let attribute = AttributeChecker.firstJSClassAttribute(node.attributes)
            let extractedJSName = attribute.flatMap { extractJSName(from: $0) }
            let from = attribute.flatMap { extractJSImportFrom(from: $0) }
            validateDefaultExportUsage(extractedJSName, from: from, node: node)
            let accessLevel = Self.bridgeAccessLevel(from: node.modifiers)
            enterJSClass(
                node.name.text,
                jsName: extractedJSName?.memberName,
                from: from,
                accessLevel: accessLevel,
                isNoncopyable: node.isNoncopyable
            )
        }
        return .visitChildren
    }

    override func visitPost(_ node: StructDeclSyntax) {
        if AttributeChecker.hasJSClassAttribute(node.attributes) {
            exitJSClass()
        }
    }

    override func visit(_ node: ClassDeclSyntax) -> SyntaxVisitorContinueKind {
        if AttributeChecker.hasJSClassAttribute(node.attributes) {
            let attribute = AttributeChecker.firstJSClassAttribute(node.attributes)
            let extractedJSName = attribute.flatMap { extractJSName(from: $0) }
            let from = attribute.flatMap { extractJSImportFrom(from: $0) }
            validateDefaultExportUsage(extractedJSName, from: from, node: node)
            let accessLevel = Self.bridgeAccessLevel(from: node.modifiers)
            enterJSClass(
                node.name.text,
                jsName: extractedJSName?.memberName,
                from: from,
                accessLevel: accessLevel,
                isNoncopyable: false
            )
        }
        return .visitChildren
    }

    override func visitPost(_ node: ClassDeclSyntax) {
        if AttributeChecker.hasJSClassAttribute(node.attributes) {
            exitJSClass()
        }
    }

    // MARK: - Visitor Methods

    override func visit(_ node: FunctionDeclSyntax) -> SyntaxVisitorContinueKind {
        switch state {
        case .topLevel:
            return handleTopLevelFunction(node)

        case .jsClassBody(let typeName):
            guard var type = currentType, type.name == typeName else {
                return .skipChildren
            }
            let isStaticMember = isStatic(node.modifiers)
            let handled = handleClassFunction(node, typeName: typeName, isStaticMember: isStaticMember, type: &type)
            if handled {
                currentType = type
            }
            return .skipChildren
        }
    }

    private func handleTopLevelFunction(_ node: FunctionDeclSyntax) -> SyntaxVisitorContinueKind {
        if let jsFunction = AttributeChecker.firstJSFunctionAttribute(node.attributes),
            let function = parseFunction(jsFunction, node)
        {
            importedFunctions.append(function)
            return .skipChildren
        }
        // Top-level setters are not supported
        if AttributeChecker.hasJSSetterAttribute(node.attributes) {
            errors.append(
                DiagnosticError(
                    node: node,
                    message: "@JSSetter is not supported at top-level. Use it only in @JSClass types."
                )
            )
            return .skipChildren
        }
        return .visitChildren
    }

    private func handleClassFunction(
        _ node: FunctionDeclSyntax,
        typeName: String,
        isStaticMember: Bool,
        type: inout CurrentType
    ) -> Bool {
        if let jsFunction = AttributeChecker.firstJSFunctionAttribute(node.attributes) {
            if let method = parseFunction(jsFunction, node) {
                if isStaticMember {
                    type.staticMethods.append(method)
                } else {
                    type.methods.append(method)
                }
            }
            return true
        }

        if AttributeChecker.hasJSSetterAttribute(node.attributes) {
            if isStaticMember {
                errors.append(
                    DiagnosticError(
                        node: node,
                        message:
                            "@JSSetter is not supported for static members. Use it only for instance members in @JSClass types."
                    )
                )
            } else if let jsSetter = AttributeChecker.firstJSSetterAttribute(node.attributes),
                let setter = parseSetterSkeleton(jsSetter, node)
            {
                type.setters.append(setter)
            }
            return true
        }

        return false
    }

    override func visit(_ node: VariableDeclSyntax) -> SyntaxVisitorContinueKind {
        guard AttributeChecker.hasJSGetterAttribute(node.attributes) else {
            return .visitChildren
        }
        guard let jsGetter = AttributeChecker.firstJSGetterAttribute(node.attributes) else {
            return .skipChildren
        }

        switch state {
        case .topLevel:
            if let getter = parseGetterSkeleton(jsGetter, node) {
                importedGlobalGetters.append(getter)
            }
            return .skipChildren

        case .jsClassBody(let typeName):
            guard var type = currentType, type.name == typeName else {
                return .skipChildren
            }
            if isStatic(node.modifiers) {
                errors.append(
                    DiagnosticError(
                        node: node,
                        message:
                            "@JSGetter is not supported for static members. Use it only for instance members in @JSClass types."
                    )
                )
            } else if let getter = parseGetterSkeleton(jsGetter, node) {
                type.getters.append(getter)
                currentType = type
            }
            return .skipChildren
        }
    }

    override func visit(_ node: InitializerDeclSyntax) -> SyntaxVisitorContinueKind {
        guard AttributeChecker.hasJSFunctionAttribute(node.attributes) else {
            return .visitChildren
        }

        switch state {
        case .topLevel:
            return .visitChildren

        case .jsClassBody(let typeName):
            guard var type = currentType, type.name == typeName else {
                return .skipChildren
            }
            if type.constructor != nil {
                errors.append(
                    DiagnosticError(
                        node: node,
                        message: "Only one @JSFunction initializer is supported in @JSClass types."
                    )
                )
                return .skipChildren
            }
            if let parsed = parseConstructor(node, typeName: typeName) {
                type.constructor = parsed
                currentType = type
            }
            return .skipChildren
        }
    }

    // MARK: - Parsing Methods

    /// Validates and collects the generic parameter names of an imported
    /// `@JSFunction` declaration (function, method or initializer).
    ///
    /// Returns `nil` when a diagnostic was emitted; an empty array when the
    /// declaration is not generic.
    private func parseGenericParameters(
        genericParameterClause: GenericParameterClauseSyntax?,
        genericWhereClause: GenericWhereClauseSyntax?,
        node: Syntax
    ) -> [GenericParameter]? {
        var genericParameters: [GenericParameter] = []
        if let genericParameterClause {
            for genericParam in genericParameterClause.parameters {
                switch parent.parseGenericParameterConstraints(genericParam, attributeName: "@JSFunction") {
                case .failed(let message):
                    errors.append(DiagnosticError(node: Syntax(genericParam), message: message))
                    return nil
                case .parsed(let genericParameter):
                    genericParameters.append(genericParameter)
                }
            }
        }
        if genericWhereClause != nil {
            errors.append(
                DiagnosticError(
                    node: node,
                    message: "'where' clauses are not supported on @JSFunction declarations."
                )
            )
            return nil
        }
        return genericParameters
    }

    private func parseConstructor(
        _ initializer: InitializerDeclSyntax,
        typeName: String
    ) -> ImportedConstructorSkeleton? {
        guard
            let effects = validateEffects(
                initializer.signature.effectSpecifiers,
                node: initializer,
                attributeName: "JSFunction"
            )
        else {
            return nil
        }
        guard
            let genericParameters = parseGenericParameters(
                genericParameterClause: initializer.genericParameterClause,
                genericWhereClause: initializer.genericWhereClause,
                node: Syntax(initializer)
            )
        else {
            return nil
        }
        let genericParameterNames = genericParameters.map(\.name)
        if !genericParameterNames.isEmpty && effects.isAsync {
            errors.append(
                DiagnosticError(
                    node: Syntax(initializer),
                    message: "Generic @JSFunction declarations cannot be 'async' yet."
                )
            )
            return nil
        }
        let parameters = parseParameters(
            from: initializer.signature.parameterClause,
            genericParameterNames: genericParameterNames,
            effects: effects
        )
        for genericName in genericParameterNames
        where !parameters.contains(where: { $0.type.referencedGenericName == genericName }) {
            errors.append(
                DiagnosticError(
                    node: Syntax(initializer),
                    message:
                        "The generic parameter '\(genericName)' must be used in a parameter of a generic @JSFunction initializer."
                )
            )
            return nil
        }
        // Initializers without an explicit modifier inherit access from the
        // enclosing `@JSClass` (the user's example pattern: `public init(...)`
        // inside `public struct JSDocument`).
        let parentLevel = currentType?.accessLevel ?? .internal
        let accessLevel = Self.bridgeAccessLevel(from: initializer.modifiers, default: parentLevel)
        return ImportedConstructorSkeleton(
            parameters: parameters,
            accessLevel: accessLevel,
            genericParameters: genericParameters.isEmpty ? nil : genericParameters
        )
    }

    private func parseFunction(
        _ jsFunction: AttributeSyntax,
        _ node: FunctionDeclSyntax,
    ) -> ImportedFunctionSkeleton? {
        guard
            let effects = validateEffects(
                node.signature.effectSpecifiers,
                node: node,
                attributeName: "JSFunction"
            )
        else {
            return nil
        }

        guard
            let genericParameters = parseGenericParameters(
                genericParameterClause: node.genericParameterClause,
                genericWhereClause: node.genericWhereClause,
                node: Syntax(node)
            )
        else {
            return nil
        }

        let genericParameterNames = genericParameters.map(\.name)

        let baseName = SwiftToSkeleton.normalizeIdentifier(node.name.text)
        let extractedJSName = extractJSName(from: jsFunction)
        let from = extractJSImportFrom(from: jsFunction)
        validateDefaultExportUsage(extractedJSName, from: from, node: node)
        let jsName = extractedJSName?.memberName
        let name = baseName

        let parameters = parseParameters(
            from: node.signature.parameterClause,
            genericParameterNames: genericParameterNames,
            effects: effects
        )
        let returnType: BridgeType
        if let returnTypeSyntax = node.signature.returnClause?.type {
            guard
                let resolved = lookupTypeWithGenerics(
                    for: returnTypeSyntax,
                    genericParameterNames: genericParameterNames,
                    allowsNoncopyable: true,
                    allowsNonescapable: false
                )
            else {
                return nil
            }
            returnType = resolved
        } else {
            returnType = .void
        }

        if !genericParameterNames.isEmpty {
            if effects.isAsync {
                errors.append(
                    DiagnosticError(
                        node: node,
                        message: "Generic @JSFunction declarations cannot be 'async' yet."
                    )
                )
                return nil
            }
            for genericName in genericParameterNames {
                let usedInParameter = parameters.contains { $0.type.referencedGenericName == genericName }
                let usedInReturn = returnType.referencedGenericName == genericName
                if !usedInParameter && !usedInReturn {
                    errors.append(
                        DiagnosticError(
                            node: node,
                            message:
                                "The generic parameter '\(genericName)' must be used in a parameter or return type of a generic @JSFunction declaration."
                        )
                    )
                    return nil
                }
            }
        }

        let accessLevel = Self.bridgeAccessLevel(from: node.modifiers)
        return ImportedFunctionSkeleton(
            name: name,
            jsName: jsName,
            from: from,
            parameters: parameters,
            returnType: returnType,
            effects: effects,
            documentation: nil,
            accessLevel: accessLevel,
            genericParameters: genericParameters.isEmpty ? nil : genericParameters
        )
    }

    /// Extracts property info from a VariableDeclSyntax (binding, identifier, type)
    private func extractPropertyInfo(
        _ node: VariableDeclSyntax,
        errorMessage: String = "@JSGetter must declare a single stored property with an explicit type."
    ) -> (identifier: IdentifierPatternSyntax, type: TypeSyntax)? {
        guard let binding = node.bindings.first,
            let identifier = binding.pattern.as(IdentifierPatternSyntax.self),
            let typeAnnotation = binding.typeAnnotation
        else {
            errors.append(DiagnosticError(node: node, message: errorMessage))
            return nil
        }
        return (identifier, typeAnnotation.type)
    }

    private func parseGetterSkeleton(
        _ jsGetter: AttributeSyntax,
        _ node: VariableDeclSyntax
    ) -> ImportedGetterSkeleton? {
        guard let (identifier, type) = extractPropertyInfo(node) else {
            return nil
        }
        guard
            let propertyType = withLookupErrors({
                parent.lookupType(for: type, allowsNoncopyable: false, allowsNonescapable: false, errors: &$0)
            })
        else {
            return nil
        }
        let propertyName = SwiftToSkeleton.normalizeIdentifier(identifier.identifier.text)
        let extractedJSName = extractJSName(from: jsGetter)
        let from = extractJSImportFrom(from: jsGetter)
        validateDefaultExportUsage(extractedJSName, from: from, node: node)
        let accessLevel = Self.bridgeAccessLevel(from: node.modifiers)
        return ImportedGetterSkeleton(
            name: propertyName,
            jsName: extractedJSName?.memberName,
            from: from,
            type: propertyType,
            documentation: nil,
            functionName: nil,
            accessLevel: accessLevel
        )
    }

    /// Parses a setter as part of a type's property system (for instance setters)
    private func parseSetterSkeleton(
        _ jsSetter: AttributeSyntax,
        _ node: FunctionDeclSyntax
    ) -> ImportedSetterSkeleton? {
        guard let validation = validateSetter(node, jsSetter: jsSetter) else {
            return nil
        }

        let functionName = node.name.text
        guard
            let (propertyName, functionBaseName) = PropertyNameResolver.resolve(
                functionName: functionName,
                normalizeIdentifier: SwiftToSkeleton.normalizeIdentifier
            )
        else {
            return nil
        }

        let accessLevel = Self.bridgeAccessLevel(from: node.modifiers)
        return ImportedSetterSkeleton(
            name: propertyName,
            jsName: validation.jsName,
            type: validation.valueType,
            documentation: nil,
            functionName: "\(functionBaseName)_set",
            accessLevel: accessLevel
        )
    }

    // MARK: - Type and Parameter Parsing

    private func lookupTypeWithGenerics(
        for type: TypeSyntax,
        genericParameterNames: [String],
        allowsNoncopyable: Bool,
        allowsNonescapable: Bool
    ) -> BridgeType? {
        switch resolveGenericTypeReference(for: type, genericParameterNames: genericParameterNames) {
        case .resolved(let bridgeType):
            return bridgeType
        case .rejected(let message):
            if let message {
                errors.append(DiagnosticError(node: Syntax(type), message: message))
                return nil
            }
            return withLookupErrors {
                parent.lookupType(
                    for: type,
                    allowsNoncopyable: allowsNoncopyable,
                    allowsNonescapable: allowsNonescapable,
                    errors: &$0
                )
            }
        }
    }

    private func parseParameters(
        from clause: FunctionParameterClauseSyntax,
        genericParameterNames: [String] = [],
        effects: Effects
    ) -> [Parameter] {
        clause.parameters.compactMap { param in
            let type = param.type
            if type.is(MissingTypeSyntax.self) {
                errors.append(
                    DiagnosticError(
                        node: param,
                        message: "All @JSFunction parameters must have explicit types."
                    )
                )
                return nil
            }
            guard
                let bridgeType = lookupTypeWithGenerics(
                    for: type,
                    genericParameterNames: genericParameterNames,
                    allowsNoncopyable: true,
                    // An async import can use its parameters after the call returns.
                    allowsNonescapable: !effects.isAsync
                )
            else {
                return nil
            }
            let nameToken = param.secondName ?? param.firstName
            let name = SwiftToSkeleton.normalizeIdentifier(nameToken.text)
            let labelToken = param.secondName == nil ? nil : param.firstName
            let label = labelToken?.text == "_" ? nil : labelToken?.text
            return Parameter(label: label, name: name, type: bridgeType)
        }
    }

    // MARK: - Helper Methods

    private func parseEffects(_ effects: FunctionEffectSpecifiersSyntax?) -> Effects? {
        let isThrows = effects?.throwsClause != nil
        let isAsync = effects?.asyncSpecifier != nil
        guard isThrows else {
            return nil
        }
        return Effects(isAsync: isAsync, isThrows: isThrows)
    }

    private func isStatic(_ modifiers: DeclModifierListSyntax?) -> Bool {
        guard let modifiers else { return false }
        return modifiers.contains { modifier in
            modifier.name.tokenKind == .keyword(.static) || modifier.name.tokenKind == .keyword(.class)
        }
    }

    /// Maps Swift's declaration modifiers to a `BridgeJSAccessLevel` for
    /// recording on imported skeleton entries. Falls back to `default` when no
    /// access modifier is present (typically `.internal`, but the caller may
    /// override — e.g. an `init` inheriting from its enclosing `@JSClass`).
    /// `private`/`fileprivate` are mapped to the fallback because the macros
    /// already reject those access levels for `@JS*` declarations.
    fileprivate static func bridgeAccessLevel(
        from modifiers: DeclModifierListSyntax,
        default fallback: BridgeJSAccessLevel = .internal
    ) -> BridgeJSAccessLevel {
        for modifier in modifiers {
            switch modifier.name.tokenKind {
            case .keyword(.public), .keyword(.open):
                return .public
            case .keyword(.package):
                return .package
            case .keyword(.internal):
                return .internal
            default:
                continue
            }
        }
        return fallback
    }
}

extension BridgeType {
    fileprivate func isSupportedAsAssociatedValue(allowNullable: Bool = true) -> Bool {
        switch self {
        case .string, .integer, .float, .double, .bool, .caseEnum, .rawValueEnum,
            .swiftStruct, .swiftHeapObject, .jsObject, .associatedValueEnum, .array:
            return true
        case .alias(_, let underlying):
            return underlying.isSupportedAsAssociatedValue(allowNullable: false)
        case .nullable(let wrapped, _) where allowNullable:
            return wrapped.isSupportedAsAssociatedValue(allowNullable: false)
        default:
            return false
        }
    }
}

extension TypeSyntax {
    fileprivate func hasSpecifier(_ keyword: Keyword) -> Bool {
        (self.as(AttributedTypeSyntax.self)?.specifiers ?? []).contains { specifier in
            specifier.as(SimpleTypeSpecifierSyntax.self)?.specifier.tokenKind == .keyword(keyword)
        }
    }
}

extension StructDeclSyntax {
    fileprivate var isNoncopyable: Bool {
        (inheritanceClause?.inheritedTypes ?? []).contains { inherited in
            let suppressed = inherited.type.as(SuppressedTypeSyntax.self)?.type.trimmedDescription
            return suppressed == "Copyable" || suppressed == "Swift.Copyable"
        }
    }
}

extension GenericArgumentListSyntax {
    /// Compatibility helper for accessing the first argument as a TypeSyntax
    ///
    /// Note: SwiftSyntax 601 and later support InlineArrayTypeSyntax and
    /// ``GenericArgumentSyntax/argument`` is now a ``TypeSyntax`` or ``ExprSyntax``.
    fileprivate var firstAsTypeSyntax: TypeSyntax? {
        guard let first = self.first else { return nil }
        #if canImport(SwiftSyntax601)
        return first.argument.as(TypeSyntax.self)
        #else
        return TypeSyntax(first.argument)
        #endif
    }
}
