// This file is shared between BridgeTool and BridgeJSLink

// MARK: - Namespaced Type Protocol

public protocol NamespacedExportedType {
    var name: String { get }
    var jsName: String? { get }
    /// The namespace using Swift declaration names, retained for ABI generation.
    var namespace: [String]? { get }
    /// The public namespace when an enclosing declaration has an exported name override.
    var jsNamespace: [String]? { get }
}

extension NamespacedExportedType {
    public var resolvedJSName: String { jsName ?? name }
    public var resolvedJSNamespace: [String]? { jsNamespace ?? namespace }

    public var abiName: String {
        if let namespace = namespace, !namespace.isEmpty {
            return (namespace + [name]).joined(separator: "_")
        }
        return name
    }

    public var tsPathComponents: [String] {
        (resolvedJSNamespace ?? []) + [resolvedJSName]
    }

    public var tsFullPath: String {
        tsPathComponents.joined(separator: ".")
    }
}

// MARK: - ABI Name Generation

/// Utility for generating consistent ABI names across all exported and imported types
public struct ABINameGenerator {
    static let prefixComponent = "bjs"

    /// The length keeps module `A_B` with type `C` apart from module `A` with type `B_C`.
    public static func moduleComponent(_ moduleName: String) -> String {
        "\(moduleName.count)\(moduleName)"
    }

    /// ABI name for an operation on an exported type that has no declaration of its own.
    public static func exportedTypeABIName(
        moduleName: String,
        type: some NamespacedExportedType,
        operation: String
    ) -> String {
        [prefixComponent, moduleComponent(moduleName), type.abiName, operation].joined(separator: "_")
    }

    public static func structLowerName(moduleName: String, type: ExportedStruct) -> String {
        "swift_js_struct_lower_\(moduleComponent(moduleName))_\(type.abiName)"
    }

    public static func structLiftName(moduleName: String, type: ExportedStruct) -> String {
        "swift_js_struct_lift_\(moduleComponent(moduleName))_\(type.abiName)"
    }

    public static func promiseResolveName(moduleName: String, type: BridgeType) -> String {
        "promise_resolve_\(moduleComponent(moduleName))_\(type.mangleTypeName)"
    }

    public static func genericTypeIdParameterName(index: Int) -> String { "_generic\(index)TypeId" }

    public static func typeRegistrationFunctionName(moduleName: String) -> String {
        "bjs_\(moduleName)_register_type_handles"
    }

    public static let coreTypeRegistrationFunctionName = "bjs_core_register_type_handles"

    /// Generates ABI name using standardized namespace + context pattern
    ///
    /// Wasm exports share one namespace across the linked modules, so they need a `moduleName`.
    /// Imports are already separated by their Wasm import module.
    public static func generateABIName(
        moduleName: String? = nil,
        baseName: String,
        namespace: [String]? = nil,
        staticContext: StaticContext? = nil,
        operation: String? = nil,
        className: String? = nil
    ) -> String {

        let namespacePart: String?
        if let namespace = namespace, !namespace.isEmpty {
            namespacePart = namespace.joined(separator: "_")
        } else {
            namespacePart = nil
        }

        let contextPart: String?
        if let staticContext = staticContext {
            switch staticContext {
            case .className(let name), .enumName(let name), .structName(let name):
                contextPart = name
            case .namespaceEnum:
                contextPart = namespacePart
            }
        } else if let className = className {
            contextPart = className
        } else {
            contextPart = namespacePart
        }

        var components = [ABINameGenerator.prefixComponent]
        if let moduleName {
            components.append(moduleComponent(moduleName))
        }
        if let context = contextPart {
            components.append(context)
        }

        if staticContext != nil {
            components.append("static")
        }

        components.append(baseName)

        if let operation = operation {
            components.append(operation)
        }

        return components.joined(separator: "_")
    }

    static func generateImportedABIName(
        baseName: String,
        context: ImportedTypeSkeleton? = nil,
        operation: String? = nil
    ) -> String {
        return [ABINameGenerator.prefixComponent, context?.name, baseName, operation].compactMap { $0 }.joined(
            separator: "_"
        )
    }
}

// MARK: - Types

/// Context for bridge operations that determines which types are valid
public enum BridgeContext: Sendable {
    case importTS
    case exportSwift
}

/// Access level applied to bridge-generated declarations.
///
/// Ordering (`Comparable`) reflects visibility breadth, so taking `max` of two
/// levels yields the more permissive one — used to merge a single closure
/// signature seen across surfaces with different declared access.
public enum BridgeJSAccessLevel: String, Codable, Equatable, Hashable, Sendable, Comparable {
    case `internal`
    case package
    case `public`

    public static func < (lhs: BridgeJSAccessLevel, rhs: BridgeJSAccessLevel) -> Bool {
        lhs.order < rhs.order
    }

    private var order: Int {
        switch self {
        case .internal: return 0
        case .package: return 1
        case .public: return 2
        }
    }

    /// Returns the modifier keyword to emit, or nil for the default (internal).
    public var modifierKeyword: String? {
        switch self {
        case .internal: return nil
        case .package: return "package"
        case .public: return "public"
        }
    }
}

public struct ClosureSignature: Codable, Equatable, Hashable, Sendable {
    public internal(set) var parameters: [BridgeType]
    public internal(set) var returnType: BridgeType
    /// Simplified Swift ABI-style mangling with module prefix
    // <moduleLength><module> + params + _ + return
    // Examples:
    //   - 4MainSS_Si (Main module, String->Int)
    //   - 6MyAppSiSi_y (MyApp module, Int,Int->Void)
    public let mangleName: String
    public let isAsync: Bool
    public let isThrows: Bool
    public let moduleName: String
    /// When true, closure parameters are annotated with `sending` in Swift.
    /// Used for async Promise resolve/reject callbacks where values are
    /// transferred through a continuation.
    public let sendingParameters: Bool
    /// Indices of the noncopyable parameters declared `consuming`, or `nil` if there are none.
    /// Other noncopyable parameters are `borrowing`, except that `sending` ones are always consumed.
    public let consumingParameterIndices: [Int]?

    public init(
        parameters: [BridgeType],
        consumingParameterIndices: [Int],
        returnType: BridgeType,
        moduleName: String,
        isAsync: Bool = false,
        isThrows: Bool = false,
        sendingParameters: Bool = false
    ) {
        self.parameters = parameters
        self.returnType = returnType
        self.moduleName = moduleName
        self.isAsync = isAsync
        self.isThrows = isThrows
        self.sendingParameters = sendingParameters
        self.consumingParameterIndices = consumingParameterIndices.isEmpty ? nil : consumingParameterIndices
        let signaturePart = Self.mangleSignature(
            parameters: parameters,
            consumingParameterIndices: consumingParameterIndices,
            returnType: returnType,
            isAsync: isAsync,
            isThrows: isThrows,
            sendingParameters: sendingParameters
        )
        self.mangleName = "\(moduleName.count)\(moduleName)\(signaturePart)"
    }

    fileprivate static func mangleSignature(
        parameters: [BridgeType],
        consumingParameterIndices: [Int],
        returnType: BridgeType,
        isAsync: Bool,
        isThrows: Bool,
        sendingParameters: Bool
    ) -> String {
        let paramPart =
            parameters.isEmpty
            ? "y"
            : parameters.enumerated().map { index, type in
                type.mangleTypeName + (consumingParameterIndices.contains(index) ? "n" : "")
            }.joined()
        let sendingPart = sendingParameters ? "s" : ""
        let effects = (isAsync ? "Ya" : "") + (isThrows ? "K" : "")
        return "\(sendingPart)\(effects)\(paramPart)_\(returnType.mangleTypeName)"
    }
}

public enum UnsafePointerKind: String, Codable, Equatable, Hashable, Sendable {
    case unsafePointer
    case unsafeMutablePointer
    case unsafeRawPointer
    case unsafeMutableRawPointer
    case opaquePointer
}

public struct UnsafePointerType: Codable, Equatable, Hashable, Sendable {
    public let kind: UnsafePointerKind
    /// The pointee type name for generic pointer types (e.g. `UInt8` for `UnsafePointer<UInt8>`).
    public let pointee: String?

    public init(kind: UnsafePointerKind, pointee: String? = nil) {
        self.kind = kind
        self.pointee = pointee
    }
}

/// An element type of `JSTypedArray`, whose Swift and JavaScript memory layouts match.
public enum TypedArrayElement: String, CaseIterable, Codable, Equatable, Hashable, Sendable {
    case int8 = "Int8"
    case uint8 = "UInt8"
    case int16 = "Int16"
    case uint16 = "UInt16"
    case int32 = "Int32"
    case uint32 = "UInt32"
    case float = "Float"
    case double = "Double"

    public init?(swiftType: String) {
        switch swiftType {
        case "Float32": self = .float
        case "Float64": self = .double
        default: self.init(rawValue: swiftType)
        }
    }

    public var swiftType: String { rawValue }

    /// The name of the JavaScript TypedArray constructor.
    public var jsTypedArrayName: String {
        switch self {
        case .int8: return "Int8Array"
        case .uint8: return "Uint8Array"
        case .int16: return "Int16Array"
        case .uint16: return "Uint16Array"
        case .int32: return "Int32Array"
        case .uint32: return "Uint32Array"
        case .float: return "Float32Array"
        case .double: return "Float64Array"
        }
    }

    /// The name of the `JSTypedArray` type alias in JavaScriptKit.
    public var swiftTypedArrayName: String { "JS\(jsTypedArrayName)" }
}

/// JS semantics for optional/nullable types: which value represents "absent".
public enum JSOptionalKind: String, Codable, Equatable, Hashable, Sendable {
    case null
    case undefined

    /// The JS literal for absence (e.g. in generated glue).
    public var absenceLiteral: String {
        switch self {
        case .null: return "null"
        case .undefined: return "undefined"
        }
    }

    /// JS expression that is true when the value is present. `value` is the variable name.
    public func presenceCheck(value: String) -> String {
        switch self {
        case .null: return "\(value) != null"
        case .undefined: return "\(value) !== undefined"
        }
    }
}

public enum IntegerWidth: String, Codable, Equatable, Hashable, Sendable {
    case word  // Int / UInt (ptr-sized, 32-bit on wasm32)
    case w8, w16, w32, w64
}

public struct BridgeIntegerType: Codable, Equatable, Hashable, Sendable {
    public let width: IntegerWidth
    public let isSigned: Bool

    public static let int = BridgeIntegerType(width: .word, isSigned: true)
    public static let uint = BridgeIntegerType(width: .word, isSigned: false)
    public static let int8 = BridgeIntegerType(width: .w8, isSigned: true)
    public static let uint8 = BridgeIntegerType(width: .w8, isSigned: false)
    public static let int16 = BridgeIntegerType(width: .w16, isSigned: true)
    public static let uint16 = BridgeIntegerType(width: .w16, isSigned: false)
    public static let int32 = BridgeIntegerType(width: .w32, isSigned: true)
    public static let uint32 = BridgeIntegerType(width: .w32, isSigned: false)
    public static let int64 = BridgeIntegerType(width: .w64, isSigned: true)
    public static let uint64 = BridgeIntegerType(width: .w64, isSigned: false)

    public var is64Bit: Bool { width == .w64 }
    public var wasmCoreType: WasmCoreType { is64Bit ? .i64 : .i32 }

    public var swiftTypeName: String {
        switch (width, isSigned) {
        case (.word, true): return "Int"
        case (.word, false): return "UInt"
        case (.w8, true): return "Int8"
        case (.w8, false): return "UInt8"
        case (.w16, true): return "Int16"
        case (.w16, false): return "UInt16"
        case (.w32, true): return "Int32"
        case (.w32, false): return "UInt32"
        case (.w64, true): return "Int64"
        case (.w64, false): return "UInt64"
        }
    }

    public var tsTypeName: String { is64Bit ? "bigint" : "number" }

    public var mangleTypeName: String {
        switch (width, isSigned) {
        case (.word, true): return "Si"
        case (.word, false): return "Su"
        case (.w8, true): return "s8"
        case (.w8, false): return "u8"
        case (.w16, true): return "s16"
        case (.w16, false): return "u16"
        case (.w32, true): return "s32"
        case (.w32, false): return "u32"
        case (.w64, true): return "s64"
        case (.w64, false): return "u64"
        }
    }
}

public enum BridgeType: Codable, Equatable, Hashable, Sendable {
    case integer(BridgeIntegerType), float, double, string, bool, jsObject(String?), swiftHeapObject(String),
        void
    /// A `~Copyable` `@JSClass` struct, or `JSUniqueRef` when the name is `nil`.
    /// JavaScript sees the same thing as for `jsObject`.
    case jsUniqueRef(String?)
    case unsafePointer(UnsafePointerType)
    /// `Span`, or `MutableSpan` when `isMutable` is true. JavaScript sees a TypedArray view of Wasm memory.
    case span(TypedArrayElement, isMutable: Bool)
    indirect case nullable(BridgeType, JSOptionalKind)
    indirect case array(BridgeType)
    indirect case dictionary(BridgeType)
    case caseEnum(String)
    case rawValueEnum(String, SwiftEnumRawType)
    case associatedValueEnum(String)
    case namespaceEnum(String)
    case swiftProtocol(String)
    case swiftStruct(String)
    case generic(String)
    indirect case closure(ClosureSignature, useJSTypedClosure: Bool)
    indirect case alias(name: String, underlying: BridgeType)
}

extension BridgeType {
    public var referencedGenericName: String? {
        switch self {
        case .generic(let name): return name
        case .array(.generic(let name)): return name
        case .nullable(.generic(let name), _): return name
        case .dictionary(.generic(let name)): return name
        default: return nil
        }
    }

    /// `JSValue` is bridged like any `@JSClass` type.
    public static var jsValue: BridgeType { .jsObject("JSValue") }

    public static let genericBridgeablePrimitives: [(token: String, type: BridgeType)] = [
        ("Bool", .bool),
        ("Int", .integer(.int)),
        ("Int8", .integer(.int8)),
        ("UInt8", .integer(.uint8)),
        ("Int16", .integer(.int16)),
        ("UInt16", .integer(.uint16)),
        ("Int32", .integer(.int32)),
        ("UInt32", .integer(.uint32)),
        ("UInt", .integer(.uint)),
        ("Int64", .integer(.int64)),
        ("UInt64", .integer(.uint64)),
        ("Float", .float),
        ("Double", .double),
        ("String", .string),
        ("JSValue", .jsValue),
    ]

}

public struct GenericBridgeableTypeEntry: Sendable {
    public let swiftName: String
    public let bridgeType: BridgeType

    public init(swiftName: String, bridgeType: BridgeType) {
        self.swiftName = swiftName
        self.bridgeType = bridgeType
    }
}

extension ExportedEnum {
    public var genericBridgeType: BridgeType? {
        switch enumType {
        case .simple:
            return .caseEnum(swiftCallName)
        case .rawValue:
            guard let rawType = rawType else { return nil }
            return .rawValueEnum(swiftCallName, rawType)
        case .associatedValue:
            return .associatedValueEnum(swiftCallName)
        case .namespace:
            return nil
        }
    }
}

extension ExportedSkeleton {
    /// Keep this order in sync with the generated registration codec array.
    public var genericBridgeableTypeEntries: [GenericBridgeableTypeEntry] {
        var entries: [GenericBridgeableTypeEntry] = []
        for structDef in structs {
            entries.append(
                GenericBridgeableTypeEntry(
                    swiftName: structDef.swiftCallName,
                    bridgeType: .swiftStruct(structDef.swiftCallName)
                )
            )
        }
        for klass in classes where klass.isFinal == true {
            entries.append(
                GenericBridgeableTypeEntry(
                    swiftName: klass.swiftCallName,
                    bridgeType: .swiftHeapObject(klass.swiftCallName)
                )
            )
        }
        for enumDef in enums {
            guard let bridgeType = enumDef.genericBridgeType else { continue }
            entries.append(GenericBridgeableTypeEntry(swiftName: enumDef.swiftCallName, bridgeType: bridgeType))
        }
        for proto in protocols where proto.isGenericBridgeable == true {
            entries.append(
                GenericBridgeableTypeEntry(
                    swiftName: "Any\(proto.name)",
                    bridgeType: .swiftProtocol(proto.name)
                )
            )
        }
        return entries
    }
}

extension BridgeJSSkeleton {
    public var typeRegistrationEntries: [GenericBridgeableTypeEntry]? {
        let exportedEntries = exported?.genericBridgeableTypeEntries ?? []
        guard !exportedEntries.isEmpty else { return nil }
        return exportedEntries
    }
}

public enum WasmCoreType: String, Codable, Sendable {
    case i32, i64, f32, f64, pointer
}

public enum SwiftEnumRawType: RawRepresentable, Codable, Equatable, Hashable, Sendable {
    case string
    case bool
    case integer(BridgeIntegerType)
    case float
    case double

    private static let integerTypeMappings: [(name: String, type: BridgeIntegerType)] = [
        ("Int", .int),
        ("Int32", .int32),
        ("Int64", .int64),
        ("UInt", .uint),
        ("UInt32", .uint32),
        ("UInt64", .uint64),
    ]

    public static let supportedTypeNames =
        [
            "String",
            "Bool",
            "Float",
            "Double",
        ] + integerTypeMappings.map(\.name)

    public var rawValue: String {
        switch self {
        case .string:
            return "String"
        case .bool:
            return "Bool"
        case .integer(let integerType):
            return integerType.swiftTypeName
        case .float:
            return "Float"
        case .double:
            return "Double"
        }
    }

    public var wasmCoreType: WasmCoreType? {
        switch self {
        case .string:
            return nil
        case .bool:
            return .i32
        case .integer(let integerType):
            return integerType.wasmCoreType
        case .float:
            return .f32
        case .double:
            return .f64
        }
    }

    public var integerType: BridgeIntegerType? {
        guard case .integer(let integerType) = self else {
            return nil
        }
        return integerType
    }

    public init?(rawValue: String) {
        if let integerType = Self.integerTypeMappings.first(where: { $0.name == rawValue })?.type {
            self = .integer(integerType)
            return
        }
        switch rawValue {
        case "String":
            self = .string
        case "Bool":
            self = .bool
        case "Float":
            self = .float
        case "Double":
            self = .double
        default:
            return nil
        }
    }

    public init?(_ rawTypeString: String?) {
        guard let rawTypeString else {
            return nil
        }
        self.init(rawValue: rawTypeString)
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(String.self)
        guard let value = Self(rawValue: rawValue) else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Unknown Swift enum raw type: \(rawValue)"
            )
        }
        self = value
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

/// Represents a struct field with name and default value for default parameter values
public struct DefaultValueField: Codable, Equatable, Sendable {
    public let name: String
    public let value: DefaultValue

    public init(name: String, value: DefaultValue) {
        self.name = name
        self.value = value
    }
}

public enum DefaultValue: Codable, Equatable, Sendable {
    case string(String)
    case int(Int)
    case float(Float)
    case double(Double)
    case bool(Bool)
    case null
    case enumCase(String, String)  // enumName, caseName
    case object(String)  // className for parameterless constructor
    case objectWithArguments(String, [DefaultValue])  // className, constructor argument values
    case structLiteral(String, [DefaultValueField])  // structName, field name/value pairs
    indirect case array([DefaultValue])  // array literal with element values
}

public struct Parameter: Codable, Equatable, Sendable {
    public let label: String?
    public let name: String
    public let type: BridgeType
    public let defaultValue: DefaultValue?

    public var hasDefault: Bool {
        return defaultValue != nil
    }

    public init(label: String?, name: String, type: BridgeType, defaultValue: DefaultValue? = nil) {
        self.label = label
        self.name = name
        self.type = type
        self.defaultValue = defaultValue
    }
}

public struct GenericParameter: Codable, Equatable, Hashable, Sendable {
    public let name: String
    public let constraints: [String]
    public let swiftConstraints: [String]?

    public init(name: String, constraints: [String] = [], swiftConstraints: [String]? = nil) {
        self.name = name
        self.constraints = constraints
        self.swiftConstraints = swiftConstraints == constraints ? nil : swiftConstraints
    }

    private enum CodingKeys: String, CodingKey {
        case name, constraints, swiftConstraints
    }

    public init(from decoder: any Decoder) throws {
        if let single = try? decoder.singleValueContainer(), let name = try? single.decode(String.self) {
            self.name = name
            self.constraints = []
            self.swiftConstraints = nil
            return
        }
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.constraints = try container.decodeIfPresent([String].self, forKey: .constraints) ?? []
        self.swiftConstraints = try container.decodeIfPresent([String].self, forKey: .swiftConstraints)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        if !constraints.isEmpty {
            try container.encode(constraints, forKey: .constraints)
        }
        try container.encodeIfPresent(swiftConstraints, forKey: .swiftConstraints)
    }
}

// MARK: - BridgeSkeleton Visitor

public protocol BridgeSkeletonVisitor {
    /// Called when a closure type is encountered during traversal.
    ///
    /// `accessLevel` reflects the source access of the enclosing declaration,
    /// so visitors can derive an appropriate access level for any
    /// bridge-generated helpers tied to this signature (e.g. typed closure
    /// inits in `ClosureCodegen`).
    mutating func visitClosure(
        _ signature: ClosureSignature,
        useJSTypedClosure: Bool,
        accessLevel: BridgeJSAccessLevel
    )
    mutating func visitImportedFunction(_ function: ImportedFunctionSkeleton)
    mutating func visitProtocolMethod(_ method: ExportedFunction, accessLevel: BridgeJSAccessLevel)
}

public extension BridgeSkeletonVisitor {
    mutating func visitClosure(
        _ signature: ClosureSignature,
        useJSTypedClosure: Bool,
        accessLevel: BridgeJSAccessLevel
    ) {}
    mutating func visitImportedFunction(_ function: ImportedFunctionSkeleton) {}
    mutating func visitProtocolMethod(_ method: ExportedFunction, accessLevel: BridgeJSAccessLevel) {}
}

public struct BridgeSkeletonWalker<Visitor: BridgeSkeletonVisitor> {
    public var visitor: Visitor
    /// Tracks the access level of the enclosing declaration during traversal.
    /// Saved/restored around each declaration that introduces an access boundary.
    private var currentAccessLevel: BridgeJSAccessLevel = .internal

    public init(visitor: Visitor) {
        self.visitor = visitor
    }

    public mutating func walk(_ type: BridgeType) {
        switch type {
        case .closure(let signature, let useJSTypedClosure):
            visitor.visitClosure(
                signature,
                useJSTypedClosure: useJSTypedClosure,
                accessLevel: currentAccessLevel
            )
            for paramType in signature.parameters {
                walk(paramType)
            }
            walk(signature.returnType)
        case .nullable(let wrapped, _):
            walk(wrapped)
        case .array(let element):
            walk(element)
        case .dictionary(let value):
            walk(value)
        default:
            break
        }
    }
    public mutating func walk(_ parameters: [Parameter]) {
        for param in parameters {
            walk(param.type)
        }
    }
    public mutating func walk(_ function: ExportedFunction) {
        walk(function.parameters)
        walk(function.returnType)
    }
    public mutating func walk(_ constructor: ExportedConstructor) {
        walk(constructor.parameters)
    }
    public mutating func walk(_ skeleton: ExportedSkeleton) {
        for function in skeleton.functions {
            walk(function)
        }
        for klass in skeleton.classes {
            withAccessLevel(klass.explicitAccessControl) {
                if let constructor = klass.constructor {
                    $0.walk(constructor.parameters)
                }
                for method in klass.methods {
                    $0.walk(method)
                }
                for property in klass.properties {
                    $0.walk(property.type)
                }
            }
        }
        for proto in skeleton.protocols {
            for method in proto.methods {
                visitor.visitProtocolMethod(method, accessLevel: currentAccessLevel)
                walk(method)
            }
            for property in proto.properties {
                walk(property.type)
            }
        }
        for structDecl in skeleton.structs {
            withAccessLevel(structDecl.explicitAccessControl) {
                for property in structDecl.properties {
                    $0.walk(property.type)
                }
                if let constructor = structDecl.constructor {
                    $0.walk(constructor.parameters)
                }
                for method in structDecl.methods {
                    $0.walk(method)
                }
            }
        }
        for enumDecl in skeleton.enums {
            withAccessLevel(enumDecl.explicitAccessControl) {
                for enumCase in enumDecl.cases {
                    for associatedValue in enumCase.associatedValues {
                        $0.walk(associatedValue.type)
                    }
                }
                for method in enumDecl.staticMethods {
                    $0.walk(method)
                }
                for property in enumDecl.staticProperties {
                    $0.walk(property.type)
                }
            }
        }
    }
    public mutating func walk(_ function: ImportedFunctionSkeleton) {
        visitor.visitImportedFunction(function)
        withAccessLevel(function.accessLevel) {
            $0.walk(function.parameters)
            $0.walk(function.returnType)
        }
    }
    public mutating func walk(_ skeleton: ImportedModuleSkeleton) {
        for fileSkeleton in skeleton.children {
            for getter in fileSkeleton.globalGetters {
                withAccessLevel(getter.accessLevel) { $0.walk(getter.type) }
            }
            for setter in fileSkeleton.globalSetters {
                withAccessLevel(setter.accessLevel) { $0.walk(setter.type) }
            }
            for function in fileSkeleton.functions {
                walk(function)
            }
            for type in fileSkeleton.types {
                withAccessLevel(type.accessLevel) {
                    if let constructor = type.constructor {
                        $0.withAccessLevel(constructor.accessLevel) { $0.walk(constructor.parameters) }
                    }
                    for getter in type.getters + type.staticGetters {
                        $0.withAccessLevel(getter.accessLevel) { $0.walk(getter.type) }
                    }
                    for setter in type.setters + type.staticSetters {
                        $0.withAccessLevel(setter.accessLevel) { $0.walk(setter.type) }
                    }
                    for method in type.methods + type.staticMethods {
                        $0.walk(method)
                    }
                }
            }
        }
    }
    public mutating func walk(_ skeleton: BridgeJSSkeleton) {
        if let exported = skeleton.exported {
            walk(exported)
        }
        if let imported = skeleton.imported {
            walk(imported)
        }
    }

    /// Sets `currentAccessLevel` to `level` for the duration of `body`, restoring
    /// the prior value afterward. A nil level (e.g. for exported decls without
    /// an explicit modifier) inherits the outer level rather than overwriting it.
    private mutating func withAccessLevel(
        _ level: BridgeJSAccessLevel?,
        _ body: (inout BridgeSkeletonWalker) -> Void
    ) {
        let saved = currentAccessLevel
        if let level {
            currentAccessLevel = level
        }
        body(&self)
        currentAccessLevel = saved
    }

    /// String-typed convenience: maps `"public"`/`"package"`/`"internal"` from
    /// `Exported*.explicitAccessControl` to the typed enum. Unknown strings
    /// (e.g. `"open"`, `"private"`) hit the assert in debug builds and inherit
    /// the outer level in release — the `@JSExport` macros reject those cases
    /// upstream, so this is a defensive guard against future schema drift.
    private mutating func withAccessLevel(
        _ rawLevel: String?,
        _ body: (inout BridgeSkeletonWalker) -> Void
    ) {
        let level: BridgeJSAccessLevel?
        if let rawLevel {
            level = BridgeJSAccessLevel(rawValue: rawLevel)
            assert(level != nil, "Unexpected access level string: \(rawLevel)")
        } else {
            level = nil
        }
        withAccessLevel(level, body)
    }
}

public struct Effects: Codable, Equatable, Sendable {
    public var isAsync: Bool
    public var isThrows: Bool
    public var isStatic: Bool

    public init(isAsync: Bool, isThrows: Bool, isStatic: Bool = false) {
        self.isAsync = isAsync
        self.isThrows = isThrows
        self.isStatic = isStatic
    }
}

// MARK: - Static Function Context

public enum StaticContext: Codable, Equatable, Sendable {
    case className(String)
    case structName(String)
    case enumName(String)
    case namespaceEnum(String)
}

// MARK: - Struct Skeleton

public struct StructField: Codable, Equatable, Sendable {
    public let name: String
    public let type: BridgeType

    public init(name: String, type: BridgeType) {
        self.name = name
        self.type = type
    }
}

public struct ExportedStruct: Codable, Equatable, Sendable, NamespacedExportedType {
    public let name: String
    public let jsName: String?
    public let swiftCallName: String
    public let explicitAccessControl: String?
    public var properties: [ExportedProperty]
    public var constructor: ExportedConstructor?
    public var methods: [ExportedFunction]
    public let namespace: [String]?
    public let jsNamespace: [String]?
    public var documentation: String?

    public init(
        name: String,
        jsName: String? = nil,
        swiftCallName: String,
        explicitAccessControl: String?,
        properties: [ExportedProperty] = [],
        constructor: ExportedConstructor? = nil,
        methods: [ExportedFunction] = [],
        namespace: [String]?,
        jsNamespace: [String]? = nil,
        documentation: String? = nil
    ) {
        self.name = name
        self.jsName = jsName
        self.swiftCallName = swiftCallName
        self.explicitAccessControl = explicitAccessControl
        self.properties = properties
        self.constructor = constructor
        self.methods = methods
        self.namespace = namespace
        self.jsNamespace = jsNamespace
        self.documentation = documentation
    }
}

// MARK: - Enum Skeleton

public struct AssociatedValue: Codable, Equatable, Sendable {
    public let label: String?
    public let type: BridgeType

    public init(label: String?, type: BridgeType) {
        self.label = label
        self.type = type
    }
}

public struct EnumCase: Codable, Equatable, Sendable {
    public let name: String
    public let rawValue: String?
    public let associatedValues: [AssociatedValue]

    public var isSimple: Bool {
        associatedValues.isEmpty
    }
    public init(name: String, rawValue: String?, associatedValues: [AssociatedValue] = []) {
        self.name = name
        self.rawValue = rawValue
        self.associatedValues = associatedValues
    }
}

extension EnumCase {
    /// Generates JavaScript/TypeScript value representation for this enum case
    public func jsValue(rawType: SwiftEnumRawType?, index: Int) -> String {
        guard let rawType = rawType else {
            return "\(index)"
        }
        let rawValue = self.rawValue ?? self.name
        switch rawType {
        case .string:
            return "\"\(rawValue)\""
        case .bool:
            return rawValue.lowercased() == "true" ? "true" : "false"
        case .float, .double:
            return rawValue
        case .integer(let integerType):
            return integerType.is64Bit ? "\(rawValue)n" : rawValue
        }
    }
}

public enum EnumEmitStyle: String, Codable, Sendable {
    case const
    case tsEnum
}

public struct ExportedEnum: Codable, Equatable, Sendable, NamespacedExportedType {
    public static let valuesSuffix = "Values"
    public static let objectSuffix = "Object"

    public let name: String
    public let jsName: String?
    public let swiftCallName: String
    public let tsFullPath: String
    public let explicitAccessControl: String?
    public var cases: [EnumCase]
    public let rawType: SwiftEnumRawType?
    public let namespace: [String]?
    public let jsNamespace: [String]?
    public let emitStyle: EnumEmitStyle
    public var staticMethods: [ExportedFunction]
    public var staticProperties: [ExportedProperty] = []
    public var documentation: String?
    public var enumType: EnumType {
        if cases.isEmpty {
            return .namespace
        } else if cases.allSatisfy(\.isSimple) {
            return rawType != nil ? .rawValue : .simple
        } else {
            return .associatedValue
        }
    }

    /// Set by the linker when `resolvedJSName` cannot be the base of the flat declaration names.
    public var declarationNameOverride: String?

    public var valuesName: String {
        emitStyle == .tsEnum ? resolvedJSName : "\(resolvedJSName)\(Self.valuesSuffix)"
    }

    /// The name of the module-level JavaScript constant, which namespaces do not separate.
    public var valuesDeclarationName: String {
        guard let declarationNameOverride else { return valuesName }
        return emitStyle == .tsEnum ? declarationNameOverride : "\(declarationNameOverride)\(Self.valuesSuffix)"
    }

    public var objectTypeName: String {
        "\(declarationNameOverride ?? resolvedJSName)\(Self.objectSuffix)"
    }

    public init(
        name: String,
        jsName: String? = nil,
        swiftCallName: String,
        explicitAccessControl: String?,
        cases: [EnumCase],
        rawType: SwiftEnumRawType?,
        namespace: [String]?,
        jsNamespace: [String]? = nil,
        emitStyle: EnumEmitStyle,
        staticMethods: [ExportedFunction] = [],
        staticProperties: [ExportedProperty] = [],
        documentation: String? = nil
    ) {
        self.name = name
        self.jsName = jsName
        self.swiftCallName = swiftCallName
        self.tsFullPath = ((jsNamespace ?? namespace ?? []) + [jsName ?? name]).joined(separator: ".")
        self.explicitAccessControl = explicitAccessControl
        self.cases = cases
        self.rawType = rawType
        self.namespace = namespace
        self.jsNamespace = jsNamespace
        self.emitStyle = emitStyle
        self.staticMethods = staticMethods
        self.staticProperties = staticProperties
        self.documentation = documentation
    }
}

public enum EnumType: String, Codable, Sendable {
    case simple  // enum Direction { case north, south, east }
    case rawValue  // enum Mode: String { case light = "light" }
    case associatedValue  // enum Result { case success(String), failure(Int) }
    case namespace  // enum Utils { } (empty, used as namespace)
}

// MARK: - Exported Skeleton

public struct ExportedProtocolProperty: Codable, Equatable, Sendable {
    public let name: String
    public let type: BridgeType
    public let isReadonly: Bool
    public var documentation: String?

    public init(
        name: String,
        type: BridgeType,
        isReadonly: Bool,
        documentation: String? = nil
    ) {
        self.name = name
        self.type = type
        self.isReadonly = isReadonly
        self.documentation = documentation
    }
}

public struct ExportedProtocol: Codable, Equatable, NamespacedExportedType {
    public let name: String
    public let jsName: String?
    public let methods: [ExportedFunction]
    public let properties: [ExportedProtocolProperty]
    public let namespace: [String]?
    public let jsNamespace: [String]?
    public var documentation: String?
    public var inheritedJSProtocols: [String]?
    public var isGenericBridgeable: Bool?

    public init(
        name: String,
        jsName: String? = nil,
        methods: [ExportedFunction],
        properties: [ExportedProtocolProperty] = [],
        namespace: [String]? = nil,
        jsNamespace: [String]? = nil,
        documentation: String? = nil,
        inheritedJSProtocols: [String]? = nil,
        isGenericBridgeable: Bool? = nil
    ) {
        self.name = name
        self.jsName = jsName
        self.methods = methods
        self.properties = properties
        self.namespace = namespace
        self.jsNamespace = jsNamespace
        self.documentation = documentation
        self.inheritedJSProtocols = inheritedJSProtocols
        self.isGenericBridgeable = isGenericBridgeable
    }
}

public struct ExportedFunction: Codable, Equatable, Sendable {
    public var name: String
    public var jsName: String?
    public var abiName: String
    public var parameters: [Parameter]
    public var returnType: BridgeType
    public var effects: Effects
    public var namespace: [String]?
    public var staticContext: StaticContext?
    public var documentation: String?

    public var resolvedJSName: String { jsName ?? name }

    public init(
        name: String,
        jsName: String? = nil,
        abiName: String,
        parameters: [Parameter],
        returnType: BridgeType,
        effects: Effects,
        namespace: [String]? = nil,
        staticContext: StaticContext? = nil,
        documentation: String? = nil
    ) {
        self.name = name
        self.jsName = jsName
        self.abiName = abiName
        self.parameters = parameters
        self.returnType = returnType
        self.effects = effects
        self.namespace = namespace
        self.staticContext = staticContext
        self.documentation = documentation
    }
}

public struct ExportedClass: Codable, NamespacedExportedType {
    public var name: String
    public var jsName: String?
    /// Set by the linker when `resolvedJSName` cannot be the name of a flat declaration.
    public var declarationNameOverride: String?
    public var swiftCallName: String
    public var explicitAccessControl: String?
    public var constructor: ExportedConstructor?
    public var methods: [ExportedFunction]
    public var properties: [ExportedProperty]
    public var namespace: [String]?
    public var jsNamespace: [String]?
    public var identityMode: Bool?  // nil = use config default, true/false = override
    public var documentation: String?
    public var isFinal: Bool?

    public init(
        name: String,
        jsName: String? = nil,
        swiftCallName: String,
        explicitAccessControl: String?,
        constructor: ExportedConstructor? = nil,
        methods: [ExportedFunction],
        properties: [ExportedProperty] = [],
        namespace: [String]? = nil,
        jsNamespace: [String]? = nil,
        identityMode: Bool? = nil,
        documentation: String? = nil,
        isFinal: Bool? = nil
    ) {
        self.name = name
        self.jsName = jsName
        self.swiftCallName = swiftCallName
        self.explicitAccessControl = explicitAccessControl
        self.constructor = constructor
        self.methods = methods
        self.properties = properties
        self.namespace = namespace
        self.jsNamespace = jsNamespace
        self.identityMode = identityMode
        self.documentation = documentation
        self.isFinal = isFinal
    }
}

extension ExportedClass {
    /// The name of the JavaScript class and the TypeScript interface, which namespaces do not separate.
    public var declarationName: String { declarationNameOverride ?? resolvedJSName }
}

public struct ExportedConstructor: Codable, Equatable, Sendable {
    public var abiName: String
    public var parameters: [Parameter]
    public var effects: Effects
    public var namespace: [String]?
    public var documentation: String?

    public init(
        abiName: String,
        parameters: [Parameter],
        effects: Effects,
        namespace: [String]? = nil,
        documentation: String? = nil
    ) {
        self.abiName = abiName
        self.parameters = parameters
        self.effects = effects
        self.namespace = namespace
        self.documentation = documentation
    }
}

public struct ExportedProperty: Codable, Equatable, Sendable {
    public var moduleName: String
    public var name: String
    public var jsName: String?
    public var type: BridgeType
    public var isReadonly: Bool
    public var isStatic: Bool
    public var namespace: [String]?
    public var staticContext: StaticContext?
    public var documentation: String?

    public var resolvedJSName: String { jsName ?? name }

    public init(
        moduleName: String,
        name: String,
        jsName: String? = nil,
        type: BridgeType,
        isReadonly: Bool = false,
        isStatic: Bool = false,
        namespace: [String]? = nil,
        staticContext: StaticContext? = nil,
        documentation: String? = nil
    ) {
        self.moduleName = moduleName
        self.name = name
        self.jsName = jsName
        self.type = type
        self.isReadonly = isReadonly
        self.isStatic = isStatic
        self.namespace = namespace
        self.staticContext = staticContext
        self.documentation = documentation
    }

    public func callName(prefix: String? = nil) -> String {
        if let staticContext = staticContext {
            switch staticContext {
            case .className(let baseName), .enumName(let baseName), .structName(let baseName),
                .namespaceEnum(let baseName):
                return "\(baseName).\(name)"
            }
        }
        if let prefix = prefix {
            return "\(prefix).\(name)"
        }
        return name
    }

    public func getterAbiName(className: String = "") -> String {
        return ABINameGenerator.generateABIName(
            moduleName: moduleName,
            baseName: name,
            namespace: namespace,
            staticContext: isStatic ? staticContext : nil,
            operation: "get",
            className: isStatic ? nil : className
        )
    }

    public func setterAbiName(className: String = "") -> String {
        return ABINameGenerator.generateABIName(
            moduleName: moduleName,
            baseName: name,
            namespace: namespace,
            staticContext: isStatic ? staticContext : nil,
            operation: "set",
            className: isStatic ? nil : className
        )
    }
}

public struct ExportedAlias: Codable, Equatable, Sendable {
    public let swiftCallName: String
    public let underlying: BridgeType

    public init(swiftCallName: String, underlying: BridgeType) {
        self.swiftCallName = swiftCallName
        self.underlying = underlying
    }
}

public struct ExportedSkeleton: Codable {
    public var functions: [ExportedFunction]
    public var classes: [ExportedClass]
    public var enums: [ExportedEnum]
    public var structs: [ExportedStruct]
    public var protocols: [ExportedProtocol]
    public var aliases: [ExportedAlias]
    /// Whether to expose exported APIs to the global namespace.
    ///
    /// When `true`, exported functions, classes, and namespaces are available
    /// via `globalThis` in JavaScript. When `false`, they are only available
    /// through the exports object.
    public var exposeToGlobal: Bool

    /// The identity mode for exported Swift heap objects.
    ///
    /// When `"pointer"`, Swift heap objects are tracked by pointer identity.
    /// When `"none"` or `nil`, no identity tracking is performed.
    public var identityMode: String?

    public init(
        functions: [ExportedFunction],
        classes: [ExportedClass],
        enums: [ExportedEnum],
        structs: [ExportedStruct] = [],
        protocols: [ExportedProtocol] = [],
        aliases: [ExportedAlias] = [],
        exposeToGlobal: Bool,
        identityMode: String? = nil
    ) {
        self.functions = functions
        self.classes = classes
        self.enums = enums
        self.structs = structs
        self.protocols = protocols
        self.aliases = aliases
        self.exposeToGlobal = exposeToGlobal
        self.identityMode = identityMode
    }

    public mutating func append(_ other: ExportedSkeleton) {
        self.functions.append(contentsOf: other.functions)
        self.classes.append(contentsOf: other.classes)
        self.enums.append(contentsOf: other.enums)
        self.structs.append(contentsOf: other.structs)
        self.protocols.append(contentsOf: other.protocols)
        self.aliases.append(contentsOf: other.aliases)
        assert(self.exposeToGlobal == other.exposeToGlobal)
        assert(self.identityMode == other.identityMode)
    }

    public var isEmpty: Bool {
        functions.isEmpty && classes.isEmpty && enums.isEmpty && structs.isEmpty && protocols.isEmpty && aliases.isEmpty
    }
}

// MARK: - Imported Skeleton

/// Controls where BridgeJS reads imported JS values from.
///
/// - `global`: Read from `globalThis`.
/// - `snippet`: Read from a `/`-rooted JavaScript file inside the Swift target,
///   which packaging copies into the generated output.
/// - `module`: Read from an external ECMAScript module named by a bare specifier
///   that the JavaScript host resolves (e.g. `node:path`, `lodash/fp`).
///
/// `.global` encodes as the string `"global"`; the other two encode as tagged
/// objects that name their kind, so the JSON mirrors the Swift cases and is
/// readable without knowing that a `/`-prefixed string means one thing and any
/// other string means another. A plain string is never used for a specifier,
/// which also avoids colliding with the `"global"` sentinel — `global` is itself
/// a valid npm package name.
public enum JSImportFrom: Codable, Equatable, Sendable {
    case global
    case snippet(String)
    case module(String)

    private enum CodingKeys: String, CodingKey {
        case kind, path, specifier
    }

    public init(from decoder: any Decoder) throws {
        if let container = try? decoder.singleValueContainer(), let value = try? container.decode(String.self) {
            guard value == "global" else {
                throw DecodingError.dataCorruptedError(
                    in: container,
                    debugDescription: "Unknown import origin '\(value)'. Expected \"global\"."
                )
            }
            self = .global
            return
        }
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try container.decode(String.self, forKey: .kind)
        switch kind {
        case "snippet":
            let path = try container.decode(String.self, forKey: .path)
            // A snippet names a file we resolve inside the Swift target, so it must be
            // rooted there and must not traverse out of it.
            guard path.hasPrefix("/"), !path.split(separator: "/").contains("..") else {
                throw DecodingError.dataCorruptedError(
                    forKey: .path,
                    in: container,
                    debugDescription: "Snippet path '\(path)' must start with '/' and must not contain '..'."
                )
            }
            self = .snippet(path)
        case "module":
            let specifier = try container.decode(String.self, forKey: .specifier)
            // A bare specifier is resolved by the JavaScript host, so almost anything is
            // legal, but the shapes that can never work are rejected here as well as at
            // parse time: an empty specifier, a relative one, and a rooted path.
            guard !specifier.isEmpty else {
                throw DecodingError.dataCorruptedError(
                    forKey: .specifier,
                    in: container,
                    debugDescription: "Module specifier must not be empty."
                )
            }
            guard !specifier.hasPrefix("."), !specifier.hasPrefix("/") else {
                throw DecodingError.dataCorruptedError(
                    forKey: .specifier,
                    in: container,
                    debugDescription: "Module specifier '\(specifier)' must not be a path. Use a snippet instead."
                )
            }
            self = .module(specifier)
        default:
            throw DecodingError.dataCorruptedError(
                forKey: .kind,
                in: container,
                debugDescription: "Unknown import origin kind '\(kind)'. Expected \"snippet\" or \"module\"."
            )
        }
    }

    public func encode(to encoder: any Encoder) throws {
        switch self {
        case .global:
            var container = encoder.singleValueContainer()
            try container.encode("global")
        case .snippet(let path):
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode("snippet", forKey: .kind)
            try container.encode(path, forKey: .path)
        case .module(let specifier):
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode("module", forKey: .kind)
            try container.encode(specifier, forKey: .specifier)
        }
    }

    /// The path of a target-local JavaScript file, rooted at the Swift target directory.
    public var snippetPath: String? {
        guard case .snippet(let path) = self else { return nil }
        return path
    }

    /// The bare specifier of an external ECMAScript module, resolved by the JavaScript host.
    public var moduleSpecifier: String? {
        guard case .module(let specifier) = self else { return nil }
        return specifier
    }
}

/// What an import that does not throw does if JavaScript throws.
public enum ImportedExceptionBehavior: String, Codable, Equatable, Sendable {
    /// Stop with the description of the exception.
    case trap
    /// Let the exception unwind the Swift frames without running their cleanup.
    case unsafeUnwind
}

public struct ImportedFunctionSkeleton: Codable {
    public let name: String
    /// The JavaScript function/method name to call, if different from `name`.
    public let jsName: String?
    /// Where this function is looked up from in JavaScript.
    public let from: JSImportFrom?
    public let parameters: [Parameter]
    public let returnType: BridgeType
    public let effects: Effects
    public let documentation: String?
    /// Source access level of the originating Swift declaration. Used to
    /// determine the access level of bridge-generated helpers (e.g. typed
    /// closure inits) that surface through this function's signature.
    public let accessLevel: BridgeJSAccessLevel
    public let genericParameters: [GenericParameter]?
    /// What happens if JavaScript throws, or `nil` to throw a `JSException`.
    public let onException: ImportedExceptionBehavior?
    public var genericParameterNames: [String] { (genericParameters ?? []).map(\.name) }
    public var isGeneric: Bool { !genericParameterNames.isEmpty }

    public var resolvedJSName: String { jsName ?? name }

    public init(
        name: String,
        jsName: String? = nil,
        from: JSImportFrom? = nil,
        parameters: [Parameter],
        returnType: BridgeType,
        effects: Effects = Effects(isAsync: false, isThrows: true),
        documentation: String? = nil,
        accessLevel: BridgeJSAccessLevel = .internal,
        genericParameters: [GenericParameter]? = nil,
        onException: ImportedExceptionBehavior?
    ) {
        self.name = name
        self.jsName = jsName
        self.from = from
        self.parameters = parameters
        self.returnType = returnType
        self.effects = effects
        self.documentation = documentation
        self.accessLevel = accessLevel
        self.genericParameters = genericParameters
        self.onException = onException
    }

    private enum CodingKeys: String, CodingKey {
        case name, jsName, from, parameters, returnType, effects, documentation, accessLevel, genericParameters,
            onException
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.jsName = try container.decodeIfPresent(String.self, forKey: .jsName)
        self.from = try container.decodeIfPresent(JSImportFrom.self, forKey: .from)
        self.parameters = try container.decode([Parameter].self, forKey: .parameters)
        self.returnType = try container.decode(BridgeType.self, forKey: .returnType)
        self.effects = try container.decode(Effects.self, forKey: .effects)
        self.documentation = try container.decodeIfPresent(String.self, forKey: .documentation)
        self.accessLevel = try container.decodeIfPresent(BridgeJSAccessLevel.self, forKey: .accessLevel) ?? .internal
        self.genericParameters = try container.decodeIfPresent([GenericParameter].self, forKey: .genericParameters)
        self.onException = try container.decodeIfPresent(ImportedExceptionBehavior.self, forKey: .onException)
    }

    public func abiName(context: ImportedTypeSkeleton?) -> String {
        return abiName(context: context, operation: nil)
    }

    public func abiName(context: ImportedTypeSkeleton?, operation: String?) -> String {
        return ABINameGenerator.generateImportedABIName(
            baseName: name,
            context: context,
            operation: operation
        )
    }
}

public struct ImportedConstructorSkeleton: Codable {
    public let parameters: [Parameter]
    /// Source access level of the originating Swift `init`. Inherits from the
    /// enclosing `@JSClass` type when not annotated explicitly.
    public let accessLevel: BridgeJSAccessLevel
    public let genericParameters: [GenericParameter]?
    /// What happens if JavaScript throws, or `nil` to throw a `JSException`.
    public let onException: ImportedExceptionBehavior?
    public var genericParameterNames: [String] { (genericParameters ?? []).map(\.name) }
    public var isGeneric: Bool { !genericParameterNames.isEmpty }

    public init(
        parameters: [Parameter],
        accessLevel: BridgeJSAccessLevel = .internal,
        genericParameters: [GenericParameter]? = nil,
        onException: ImportedExceptionBehavior?
    ) {
        self.parameters = parameters
        self.accessLevel = accessLevel
        self.genericParameters = genericParameters
        self.onException = onException
    }

    private enum CodingKeys: String, CodingKey {
        case parameters, accessLevel, genericParameters, onException
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.parameters = try container.decode([Parameter].self, forKey: .parameters)
        self.accessLevel = try container.decodeIfPresent(BridgeJSAccessLevel.self, forKey: .accessLevel) ?? .internal
        self.genericParameters = try container.decodeIfPresent([GenericParameter].self, forKey: .genericParameters)
        self.onException = try container.decodeIfPresent(ImportedExceptionBehavior.self, forKey: .onException)
    }

    public func abiName(context: ImportedTypeSkeleton) -> String {
        return ABINameGenerator.generateImportedABIName(
            baseName: "init",
            context: context
        )
    }
}

public struct ImportedGetterSkeleton: Codable {
    public let name: String
    /// The JavaScript property name to read from, if different from `name`.
    public let jsName: String?
    /// Where this property is looked up from in JavaScript (only used for global getters).
    public let from: JSImportFrom?
    public let type: BridgeType
    public let documentation: String?
    /// Name of the getter function if it's a separate function (from @JSGetter)
    public let functionName: String?
    /// Source access level of the originating Swift declaration.
    public let accessLevel: BridgeJSAccessLevel
    /// What happens if JavaScript throws, or `nil` to throw a `JSException`.
    public let onException: ImportedExceptionBehavior?

    public var resolvedJSName: String { jsName ?? name }

    public init(
        name: String,
        jsName: String? = nil,
        from: JSImportFrom? = nil,
        type: BridgeType,
        documentation: String? = nil,
        functionName: String? = nil,
        accessLevel: BridgeJSAccessLevel = .internal,
        onException: ImportedExceptionBehavior?
    ) {
        self.name = name
        self.jsName = jsName
        self.from = from
        self.type = type
        self.documentation = documentation
        self.functionName = functionName
        self.accessLevel = accessLevel
        self.onException = onException
    }

    private enum CodingKeys: String, CodingKey {
        case name, jsName, from, type, documentation, functionName, accessLevel, onException
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.jsName = try container.decodeIfPresent(String.self, forKey: .jsName)
        self.from = try container.decodeIfPresent(JSImportFrom.self, forKey: .from)
        self.type = try container.decode(BridgeType.self, forKey: .type)
        self.documentation = try container.decodeIfPresent(String.self, forKey: .documentation)
        self.functionName = try container.decodeIfPresent(String.self, forKey: .functionName)
        self.accessLevel = try container.decodeIfPresent(BridgeJSAccessLevel.self, forKey: .accessLevel) ?? .internal
        self.onException = try container.decodeIfPresent(ImportedExceptionBehavior.self, forKey: .onException)
    }

    /// - Parameter isStatic: Whether this is a property of the JavaScript class itself, which can have the
    ///   same name as a property of its instances.
    public func abiName(context: ImportedTypeSkeleton?, isStatic: Bool) -> String {
        ABINameGenerator.generateImportedABIName(
            baseName: functionName ?? "\(name)_get",
            context: context,
            operation: isStatic ? "static" : nil
        )
    }
}

public struct ImportedSetterSkeleton: Codable {
    public let name: String
    /// The JavaScript property name to write to, if different from `name`.
    public let jsName: String?
    public let type: BridgeType
    public let documentation: String?
    /// Name of the setter function if it's a separate function (from @JSSetter)
    public let functionName: String?
    /// Source access level of the originating Swift declaration.
    public let accessLevel: BridgeJSAccessLevel
    /// What happens if JavaScript throws, or `nil` to throw a `JSException`.
    public let onException: ImportedExceptionBehavior?

    public var resolvedJSName: String { jsName ?? name }

    public init(
        name: String,
        jsName: String? = nil,
        type: BridgeType,
        documentation: String? = nil,
        functionName: String? = nil,
        accessLevel: BridgeJSAccessLevel = .internal,
        onException: ImportedExceptionBehavior?
    ) {
        self.name = name
        self.jsName = jsName
        self.type = type
        self.documentation = documentation
        self.functionName = functionName
        self.accessLevel = accessLevel
        self.onException = onException
    }

    private enum CodingKeys: String, CodingKey {
        case name, jsName, type, documentation, functionName, accessLevel, onException
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.jsName = try container.decodeIfPresent(String.self, forKey: .jsName)
        self.type = try container.decode(BridgeType.self, forKey: .type)
        self.documentation = try container.decodeIfPresent(String.self, forKey: .documentation)
        self.functionName = try container.decodeIfPresent(String.self, forKey: .functionName)
        self.accessLevel = try container.decodeIfPresent(BridgeJSAccessLevel.self, forKey: .accessLevel) ?? .internal
        self.onException = try container.decodeIfPresent(ImportedExceptionBehavior.self, forKey: .onException)
    }

    /// - Parameter isStatic: Whether this is a property of the JavaScript class itself, which can have the
    ///   same name as a property of its instances.
    public func abiName(context: ImportedTypeSkeleton?, isStatic: Bool) -> String {
        ABINameGenerator.generateImportedABIName(
            baseName: functionName ?? "\(name)_set",
            context: context,
            operation: isStatic ? "static" : nil
        )
    }
}

public struct ImportedTypeSkeleton: Codable {
    public let name: String
    /// The JavaScript constructor name to use for `init(...)`, if different from `name`.
    public let jsName: String?
    /// Where this constructor is looked up from in JavaScript.
    public let from: JSImportFrom?
    public let constructor: ImportedConstructorSkeleton?
    public let methods: [ImportedFunctionSkeleton]
    /// Static methods available on the JavaScript constructor.
    public var staticMethods: [ImportedFunctionSkeleton]
    public let getters: [ImportedGetterSkeleton]
    public let setters: [ImportedSetterSkeleton]
    /// Reads of properties of the JavaScript constructor.
    public let staticGetters: [ImportedGetterSkeleton]
    /// Writes to properties of the JavaScript constructor.
    public let staticSetters: [ImportedSetterSkeleton]
    public let documentation: String?
    /// Source access level of the originating Swift `@JSClass` declaration.
    public let accessLevel: BridgeJSAccessLevel
    /// `true` if the Swift struct is `~Copyable`, `nil` otherwise.
    public let isNoncopyable: Bool?

    public var resolvedJSName: String { jsName ?? name }

    /// Whether any member looks up the JavaScript constructor.
    public var usesJSConstructor: Bool {
        constructor != nil || !staticMethods.isEmpty || !staticGetters.isEmpty || !staticSetters.isEmpty
    }

    public init(
        name: String,
        jsName: String? = nil,
        from: JSImportFrom? = nil,
        isNoncopyable: Bool,
        constructor: ImportedConstructorSkeleton? = nil,
        methods: [ImportedFunctionSkeleton] = [],
        staticMethods: [ImportedFunctionSkeleton] = [],
        getters: [ImportedGetterSkeleton] = [],
        setters: [ImportedSetterSkeleton] = [],
        staticGetters: [ImportedGetterSkeleton],
        staticSetters: [ImportedSetterSkeleton],
        documentation: String? = nil,
        accessLevel: BridgeJSAccessLevel = .internal
    ) {
        self.name = name
        self.jsName = jsName
        self.from = from
        self.constructor = constructor
        self.methods = methods
        self.staticMethods = staticMethods
        self.getters = getters
        self.setters = setters
        self.staticGetters = staticGetters
        self.staticSetters = staticSetters
        self.documentation = documentation
        self.accessLevel = accessLevel
        self.isNoncopyable = isNoncopyable ? true : nil
    }

    private enum CodingKeys: String, CodingKey {
        case name, jsName, from, constructor, methods, staticMethods, getters, setters, staticGetters, staticSetters,
            documentation, accessLevel, isNoncopyable
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.jsName = try container.decodeIfPresent(String.self, forKey: .jsName)
        self.from = try container.decodeIfPresent(JSImportFrom.self, forKey: .from)
        self.constructor = try container.decodeIfPresent(ImportedConstructorSkeleton.self, forKey: .constructor)
        self.methods = try container.decode([ImportedFunctionSkeleton].self, forKey: .methods)
        self.staticMethods = try container.decode([ImportedFunctionSkeleton].self, forKey: .staticMethods)
        self.getters = try container.decode([ImportedGetterSkeleton].self, forKey: .getters)
        self.setters = try container.decode([ImportedSetterSkeleton].self, forKey: .setters)
        self.staticGetters =
            try container.decodeIfPresent([ImportedGetterSkeleton].self, forKey: .staticGetters) ?? []
        self.staticSetters =
            try container.decodeIfPresent([ImportedSetterSkeleton].self, forKey: .staticSetters) ?? []
        self.documentation = try container.decodeIfPresent(String.self, forKey: .documentation)
        self.accessLevel = try container.decodeIfPresent(BridgeJSAccessLevel.self, forKey: .accessLevel) ?? .internal
        self.isNoncopyable = try container.decodeIfPresent(Bool.self, forKey: .isNoncopyable)
    }
}

public struct ImportedFileSkeleton: Codable {
    public let functions: [ImportedFunctionSkeleton]
    public let types: [ImportedTypeSkeleton]
    /// Global-scope imported properties (e.g. `@JSGetter var console: JSConsole`)
    public let globalGetters: [ImportedGetterSkeleton]
    /// Global-scope imported properties (future use; not currently emitted by macros)
    public let globalSetters: [ImportedSetterSkeleton]

    public init(
        functions: [ImportedFunctionSkeleton],
        types: [ImportedTypeSkeleton],
        globalGetters: [ImportedGetterSkeleton] = [],
        globalSetters: [ImportedSetterSkeleton] = []
    ) {
        self.functions = functions
        self.types = types
        self.globalGetters = globalGetters
        self.globalSetters = globalSetters
    }

    private enum CodingKeys: String, CodingKey {
        case functions
        case types
        case globalGetters
        case globalSetters
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.functions = try container.decode([ImportedFunctionSkeleton].self, forKey: .functions)
        self.types = try container.decode([ImportedTypeSkeleton].self, forKey: .types)
        self.globalGetters = try container.decodeIfPresent([ImportedGetterSkeleton].self, forKey: .globalGetters) ?? []
        self.globalSetters = try container.decodeIfPresent([ImportedSetterSkeleton].self, forKey: .globalSetters) ?? []
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(functions, forKey: .functions)
        try container.encode(types, forKey: .types)
        if !globalGetters.isEmpty {
            try container.encode(globalGetters, forKey: .globalGetters)
        }
        if !globalSetters.isEmpty {
            try container.encode(globalSetters, forKey: .globalSetters)
        }
    }

    public var isEmpty: Bool {
        functions.isEmpty && types.isEmpty && globalGetters.isEmpty && globalSetters.isEmpty
    }
}

extension ImportedFileSkeleton {
    public var hasGenericDeclarations: Bool {
        functions.contains(where: \.isGeneric)
            || types.contains {
                $0.methods.contains(where: \.isGeneric)
                    || $0.staticMethods.contains(where: \.isGeneric)
                    || ($0.constructor?.isGeneric ?? false)
            }
    }
}

public struct ImportedModuleSkeleton: Codable {
    public var children: [ImportedFileSkeleton]

    public init(children: [ImportedFileSkeleton]) {
        self.children = children
    }
}

extension ImportedModuleSkeleton {
    public var hasGenericDeclarations: Bool {
        children.contains { $0.hasGenericDeclarations }
    }
}

// MARK: - Closure signature collection visitor

public struct ClosureSignatureCollectorVisitor: BridgeSkeletonVisitor {
    /// Each unique closure signature mapped to the most-permissive access level
    /// observed across all surfaces that reference it. The codegen reads this
    /// to choose the access modifier for the synthesized typed-closure init.
    public private(set) var signatureAccessLevels: [ClosureSignature: BridgeJSAccessLevel] = [:]
    /// Convenience view for callers (e.g. `BridgeJSLink`) that only need the
    /// set of unique signatures, without access metadata.
    public var signatures: Set<ClosureSignature> { Set(signatureAccessLevels.keys) }
    let moduleName: String

    /// Convenience for callers that only need to seed signatures without
    /// access metadata (e.g. exported-side walking, where closure init access
    /// is irrelevant because the synthesized init isn't surfaced to consumers).
    /// All seeded signatures default to `.internal`; if a seeded signature is
    /// later observed with a more permissive access level, the merge in
    /// `recordSignature` upgrades it.
    public init(moduleName: String, signatures: Set<ClosureSignature> = []) {
        self.moduleName = moduleName
        for signature in signatures {
            signatureAccessLevels[signature] = .internal
        }
    }

    public mutating func visitClosure(
        _ signature: ClosureSignature,
        useJSTypedClosure: Bool,
        accessLevel: BridgeJSAccessLevel
    ) {
        recordSignature(signature, accessLevel: accessLevel)

        if signature.isAsync {
            recordInjectedSignatures(
                forReturnType: signature.returnType,
                accessLevel: accessLevel
            )
        }
    }

    /// Insert `signature` at `accessLevel`, or upgrade the existing level to
    /// the more permissive of the two. Centralizing the merge here keeps
    /// `visitClosure` and `recordInjectedSignatures` in lockstep - if the
    /// merge policy ever needs to change (e.g. adding a diagnostic for
    /// conflicting levels), there's only one place to update.
    private mutating func recordSignature(
        _ signature: ClosureSignature,
        accessLevel: BridgeJSAccessLevel
    ) {
        if let existing = signatureAccessLevels[signature] {
            signatureAccessLevels[signature] = max(existing, accessLevel)
        } else {
            signatureAccessLevels[signature] = accessLevel
        }
    }
    public mutating func visitImportedFunction(_ function: ImportedFunctionSkeleton) {
        guard function.effects.isAsync else { return }

        recordInjectedSignatures(
            forReturnType: function.returnType,
            accessLevel: function.accessLevel
        )
    }

    public mutating func visitProtocolMethod(_ method: ExportedFunction, accessLevel: BridgeJSAccessLevel) {
        guard method.effects.isAsync else { return }

        recordInjectedSignatures(forReturnType: method.returnType, accessLevel: accessLevel)
    }

    private mutating func recordInjectedSignatures(
        forReturnType returnType: BridgeType,
        accessLevel: BridgeJSAccessLevel
    ) {
        // Reject callback
        recordSignature(
            ClosureSignature(
                parameters: [.jsValue],
                consumingParameterIndices: [],
                returnType: .void,
                moduleName: moduleName,
                sendingParameters: true
            ),
            accessLevel: accessLevel
        )
        // Resolve callback (typed per return type)
        if returnType == .void {
            recordSignature(
                ClosureSignature(
                    parameters: [],
                    consumingParameterIndices: [],
                    returnType: .void,
                    moduleName: moduleName
                ),
                accessLevel: accessLevel
            )
        } else {
            recordSignature(
                ClosureSignature(
                    parameters: [returnType],
                    consumingParameterIndices: [],
                    returnType: .void,
                    moduleName: moduleName,
                    sendingParameters: true
                ),
                accessLevel: accessLevel
            )
        }
    }
}

// MARK: - Unified Skeleton

/// Unified skeleton containing both exported and imported API definitions
public struct BridgeJSSkeleton: Codable {
    public let moduleName: String
    public var exported: ExportedSkeleton?
    public let imported: ImportedModuleSkeleton?
    public let usedExternalModules: [String]
    /// The modules of the external types that are stored by their bare name.
    public let externalTypeModules: [String: String]?

    public init(
        moduleName: String,
        exported: ExportedSkeleton? = nil,
        imported: ImportedModuleSkeleton? = nil,
        usedExternalModules: [String] = [],
        externalTypeModules: [String: String] = [:]
    ) {
        self.moduleName = moduleName
        self.exported = exported
        self.imported = imported
        self.usedExternalModules = usedExternalModules
        self.externalTypeModules = externalTypeModules.isEmpty ? nil : externalTypeModules
    }

    /// Distinct `async` return types needing a `Promise_resolve_<mangled>` helper, deduplicated
    /// by mangled name. Shared by the Swift codegen and JS link.
    ///
    /// This covers the whole module, because an imported declaration can take or return an
    /// `async` closure too.
    public var asyncPromiseResolveReturnTypes: [BridgeType] {
        var seen = Set<String>()
        var result: [BridgeType] = []
        func consider(_ returnType: BridgeType, _ effects: Effects) {
            guard effects.isAsync, returnType.isAsyncResolvable,
                seen.insert(returnType.mangleTypeName).inserted
            else { return }
            result.append(returnType)
        }
        if let exported {
            for function in exported.functions { consider(function.returnType, function.effects) }
            for klass in exported.classes {
                for method in klass.methods { consider(method.returnType, method.effects) }
            }
            for structDef in exported.structs {
                for method in structDef.methods { consider(method.returnType, method.effects) }
            }
            for enumDef in exported.enums {
                for method in enumDef.staticMethods { consider(method.returnType, method.effects) }
            }
        }
        for returnType in asyncClosureResolveReturnTypes {
            consider(returnType, Effects(isAsync: true, isThrows: false))
        }
        return result
    }

    private var asyncClosureResolveReturnTypes: [BridgeType] {
        let collector = AsyncClosureReturnTypeCollector()
        var walker = BridgeSkeletonWalker(visitor: collector)
        walker.walk(self)
        return walker.visitor.returnTypes
    }
}

private struct AsyncClosureReturnTypeCollector: BridgeSkeletonVisitor {
    private(set) var returnTypes: [BridgeType] = []

    mutating func visitClosure(
        _ signature: ClosureSignature,
        useJSTypedClosure: Bool,
        accessLevel: BridgeJSAccessLevel
    ) {
        guard signature.isAsync else { return }
        returnTypes.append(signature.returnType)
    }
}

// MARK: - Type names

/// The names that a skeleton uses for types of other modules.
///
/// A type is stored by its bare Swift name when that name is unambiguous, together with an entry in
/// `BridgeJSSkeleton.externalTypeModules`. Otherwise it is stored as `Module::Name`, which cannot be
/// confused with a nested type that generated Swift code also spells `Module.Name`.
public enum ExternalTypeName {
    static let separator = "::"

    public static func qualified(_ name: String, in moduleName: String) -> String {
        "\(moduleName)\(separator)\(name)"
    }

    static func split(_ name: String) -> (moduleName: String, name: String)? {
        guard let colon = name.firstIndex(of: ":") else { return nil }
        return (String(name[..<colon]), String(name[colon...].dropFirst(separator.count)))
    }

    /// The name as Swift source code spells it.
    public static func swiftSpelling(_ name: String) -> String {
        split(name).map { "\($0.moduleName).\($0.name)" } ?? name
    }
}

/// Finds the module that declares a type which a skeleton refers to by name.
public struct ExportedTypeResolver {
    private let typeNames: [String: Set<String>]
    private let externalTypeModules: [String: [String: String]]

    public init(skeletons: [(moduleName: String, skeleton: BridgeJSSkeleton)]) {
        typeNames = skeletons.reduce(into: [:]) { result, module in
            result[module.moduleName, default: []].formUnion(module.skeleton.exported?.typeNames ?? [])
        }
        externalTypeModules = skeletons.reduce(into: [:]) { result, module in
            result[module.moduleName, default: [:]].merge(module.skeleton.externalTypeModules ?? [:]) { $1 }
        }
    }

    public func resolve(_ name: String, in moduleName: String) -> (moduleName: String, name: String)? {
        if let qualified = ExternalTypeName.split(name) { return qualified }
        if typeNames[moduleName]?.contains(name) == true { return (moduleName, name) }
        return externalTypeModules[moduleName]?[name].map { ($0, name) }
    }
}

extension ExportedSkeleton {
    fileprivate var typeNames: [String] {
        classes.map(\.swiftCallName) + structs.map(\.swiftCallName) + enums.map(\.swiftCallName)
            + protocols.map(\.name) + aliases.map(\.swiftCallName)
    }
}

// MARK: - BridgeType extension

extension BridgeType {
    /// Maps Swift primitive type names to BridgeType. Returns nil for unknown types.
    public init?(swiftType: String) {
        switch swiftType {
        case "Int": self = .integer(.int)
        case "UInt": self = .integer(.uint)
        case "Int8": self = .integer(.int8)
        case "UInt8": self = .integer(.uint8)
        case "Int16": self = .integer(.int16)
        case "UInt16": self = .integer(.uint16)
        case "Int32": self = .integer(.int32)
        case "UInt32": self = .integer(.uint32)
        case "Int64": self = .integer(.int64)
        case "UInt64": self = .integer(.uint64)
        case "Float":
            self = .float
        case "Double":
            self = .double
        case "String":
            self = .string
        case "Bool":
            self = .bool
        case "JSValue":
            self = .jsValue
        case "Void":
            self = .void
        case "JSObject":
            self = .jsObject(nil)
        case "JSUniqueRef":
            self = .jsUniqueRef(nil)
        case "UnsafeRawPointer":
            self = .unsafePointer(.init(kind: .unsafeRawPointer))
        case "UnsafeMutableRawPointer":
            self = .unsafePointer(.init(kind: .unsafeMutableRawPointer))
        case "OpaquePointer":
            self = .unsafePointer(.init(kind: .opaquePointer))
        default:
            return nil
        }
    }

    public var unaliased: BridgeType {
        switch self {
        case .alias(_, let underlying): return underlying.unaliased
        case .nullable(let wrapped, let kind): return .nullable(wrapped.unaliased, kind)
        case .array(let element): return .array(element.unaliased)
        case .dictionary(let value): return .dictionary(value.unaliased)
        case .bool, .integer, .float, .double, .string, .jsObject, .jsUniqueRef,
            .swiftHeapObject, .unsafePointer, .span, .swiftProtocol, .void,
            .caseEnum, .rawValueEnum, .associatedValueEnum, .swiftStruct,
            .namespaceEnum, .closure, .generic:
            return self
        }
    }

    /// Renames the exported types this type refers to. Closures keep their mangled name, which is
    /// part of the ABI.
    public func mapTypeNames(_ rename: (String) -> String) -> BridgeType {
        switch self {
        case .swiftHeapObject(let name): return .swiftHeapObject(rename(name))
        case .swiftStruct(let name): return .swiftStruct(rename(name))
        case .swiftProtocol(let name): return .swiftProtocol(rename(name))
        case .caseEnum(let name): return .caseEnum(rename(name))
        case .rawValueEnum(let name, let rawType): return .rawValueEnum(rename(name), rawType)
        case .associatedValueEnum(let name): return .associatedValueEnum(rename(name))
        case .namespaceEnum(let name): return .namespaceEnum(rename(name))
        case .nullable(let wrapped, let kind): return .nullable(wrapped.mapTypeNames(rename), kind)
        case .array(let element): return .array(element.mapTypeNames(rename))
        case .dictionary(let value): return .dictionary(value.mapTypeNames(rename))
        case .alias(let name, let underlying):
            return .alias(name: rename(name), underlying: underlying.mapTypeNames(rename))
        case .closure(let signature, let useJSTypedClosure):
            var renamed = signature
            renamed.parameters = signature.parameters.map { $0.mapTypeNames(rename) }
            renamed.returnType = signature.returnType.mapTypeNames(rename)
            return .closure(renamed, useJSTypedClosure: useJSTypedClosure)
        case .integer, .float, .double, .string, .bool, .void, .jsObject, .jsUniqueRef, .unsafePointer,
            .span, .generic:
            return self
        }
    }

    public var abiReturnType: WasmCoreType? {
        switch self {
        case .void: return nil
        case .bool: return .i32
        case .integer(let t): return t.wasmCoreType
        case .float: return .f32
        case .double: return .f64
        case .string: return nil
        case .jsObject, .jsUniqueRef: return .i32
        case .swiftHeapObject:
            // UnsafeMutableRawPointer is returned as an i32 pointer
            return .pointer
        case .unsafePointer:
            return .pointer
        case .span:
            return nil
        case .nullable:
            return nil
        case .caseEnum:
            return .i32
        case .rawValueEnum(_, let rawType):
            return rawType.wasmCoreType
        case .associatedValueEnum:
            return nil
        case .namespaceEnum:
            return nil
        case .swiftProtocol:
            // Protocols pass JSObject IDs as Int32
            return .i32
        case .swiftStruct:
            // Structs use stack-based return (no direct WASM return type)
            return nil
        case .closure:
            // Closures pass callback ID as Int32
            return .i32
        case .array:
            // Arrays use stack-based return with length prefix (no direct WASM return type)
            return nil
        case .dictionary:
            // Dictionaries use stack-based return with entry count (no direct WASM return type)
            return nil
        case .alias(_, let underlying):
            return underlying.abiReturnType
        case .generic:
            return nil
        }
    }

    /// Returns true if this type is optional (nullable with null or undefined).
    public var isOptional: Bool {
        if case .nullable = self { return true }
        return false
    }

    /// Whether the Swift type is `~Copyable`.
    public var isNoncopyable: Bool {
        switch self {
        case .jsUniqueRef: return true
        case .span(_, let isMutable): return isMutable
        case .nullable(let wrapped, _): return wrapped.isNoncopyable
        default: return false
        }
    }

    /// Whether a value of this type can be passed to a generated `Promise_resolve_<mangled>`
    /// settlement helper, i.e. lowered through the imported-parameter ABI. Every `async`
    /// exported return settles through `_bjs_makePromise`; the few types that cannot be lowered
    /// (protocols, namespace enums, and their compositions) are diagnosed.
    public var isAsyncResolvable: Bool {
        switch self {
        case .swiftProtocol, .namespaceEnum:
            return false
        case .nullable(let wrapped, _):
            return wrapped.isAsyncResolvable
        case .array(let element):
            return element.isAsyncResolvable
        case .dictionary(let value):
            return value.isAsyncResolvable
        default:
            return true
        }
    }

    /// Simplified Swift ABI-style mangled name
    /// https://github.com/swiftlang/swift/blob/main/docs/ABI/Mangling.rst#types
    public var mangleTypeName: String {
        switch self {
        case .integer(let t): return t.mangleTypeName
        case .float: return "Sf"
        case .double: return "Sd"
        case .string: return "SS"
        case .bool: return "Sb"
        case .void: return "y"
        case .jsObject(let name):
            let typeName = name ?? "JSObject"
            return "\(Self.mangleQualifiedName(typeName))C"
        case .jsUniqueRef(let name):
            return "\(Self.mangleQualifiedName(name ?? "JSUniqueRef"))V"
        case .swiftHeapObject(let name):
            return "\(Self.mangleQualifiedName(name))C"
        case .unsafePointer(let ptr):
            func sanitize(_ s: String) -> String {
                s.filter { $0.isNumber || $0.isLetter }
            }
            let kindCode: String =
                switch ptr.kind {
                case .unsafePointer: "Sup"
                case .unsafeMutablePointer: "Sump"
                case .unsafeRawPointer: "Surp"
                case .unsafeMutableRawPointer: "Sumrp"
                case .opaquePointer: "Sop"
                }
            if let pointee = ptr.pointee, !pointee.isEmpty {
                let p = sanitize(pointee)
                return "\(kindCode)\(p.count)\(p)"
            }
            return kindCode
        case .span(let element, let isMutable):
            let name = isMutable ? "MutableSpan" : "Span"
            return "\(name.count)\(name)Vy\(element.swiftType.count)\(element.swiftType)G"
        case .nullable(let wrapped, let kind):
            let prefix = kind == .null ? "Sq" : "Su"
            return "\(prefix)\(wrapped.mangleTypeName)"
        case .caseEnum(let name),
            .rawValueEnum(let name, _),
            .associatedValueEnum(let name),
            .namespaceEnum(let name):
            return "\(Self.mangleQualifiedName(name))O"
        case .swiftProtocol(let name):
            return "\(Self.mangleQualifiedName(name))P"
        case .swiftStruct(let name):
            return "\(Self.mangleQualifiedName(name))V"
        case .closure(let signature, let useJSTypedClosure):
            let signaturePart = ClosureSignature.mangleSignature(
                parameters: signature.parameters,
                consumingParameterIndices: signature.consumingParameterIndices ?? [],
                returnType: signature.returnType,
                isAsync: signature.isAsync,
                isThrows: signature.isThrows,
                sendingParameters: signature.sendingParameters
            )
            return "K\(signaturePart)\(useJSTypedClosure ? "J" : "")"
        case .array(let elementType):
            // Array mangling: "Sa" prefix followed by element type
            return "Sa\(elementType.mangleTypeName)"
        case .dictionary(let valueType):
            // Dictionary mangling: "SD" prefix followed by value type (key is always String)
            return "SD\(valueType.mangleTypeName)"
        case .alias(let name, _):
            // `name` is the namespace-qualified swiftCallName (unique), so the underlying
            // representation isn't mangled in - aliases bridge via their JS type's ABI.
            return "Al\(Self.mangleQualifiedName(name))"
        case .generic(let name):
            return "\(name.count)\(name)T"
        }
    }

    /// Transforms a namespace-qualified name into a valid identifier by removing
    /// each dot and prefixing each component with length (e.g. `Workshop.Bench` -> `8Workshop5Bench`).
    private static func mangleQualifiedName(_ name: String) -> String {
        if let external = ExternalTypeName.split(name) {
            return "M\(ABINameGenerator.moduleComponent(external.moduleName))\(mangleQualifiedName(external.name))"
        }
        return name.split(separator: ".").map { "\($0.count)\($0)" }.joined()
    }

    /// Determines if an optional type requires side-channel communication for protocol property returns
    ///
    /// Side channels are needed when the wrapped type cannot be directly returned via WASM,
    /// or when we need to distinguish null from absent value for certain primitives.
    public func usesSideChannelForOptionalReturn() -> Bool {
        guard case .nullable(let wrappedType, _) = self else {
            return false
        }
        return wrappedType.requiresSideChannelForOptionalReturnIfWrapped
    }

    private var requiresSideChannelForOptionalReturnIfWrapped: Bool {
        switch self {
        case .string, .float, .double, .swiftProtocol:
            return true
        case .integer(let integerType):
            return !integerType.is64Bit
        case .rawValueEnum(_, let rawType):
            switch rawType {
            case .string, .float, .double:
                return true
            case .integer(let integerType):
                return !integerType.is64Bit
            default:
                return false
            }
        case .bool, .caseEnum, .swiftHeapObject, .associatedValueEnum, .jsObject, .jsUniqueRef:
            return false
        case .alias(_, let underlying):
            return underlying.requiresSideChannelForOptionalReturnIfWrapped
        default:
            return false
        }
    }
}

extension WasmCoreType {
    public var swiftReturnPlaceholderStmt: String {
        switch self {
        case .i32: return "return 0"
        case .i64: return "return 0"
        case .f32: return "return 0.0"
        case .f64: return "return 0.0"
        case .pointer: return "return UnsafeMutableRawPointer(bitPattern: -1).unsafelyUnwrapped"
        }
    }
}
