import BridgeJSSkeleton

/// A Swift type to put in every `Position`.
struct TypeSample {
    /// Stable name used by `xfail.txt` and `rejected.txt`, such as `optional(int64)`.
    var name: String
    var spelling: String
    /// Names of the `SupportDeclaration`s the spelling refers to.
    var support: [String] = []
    var isNoncopyable = false
    /// The ownership of an imported function's parameter, if the type is noncopyable.
    var importOwnership = "borrowing"
    /// A bare closure type, which needs `@escaping` as a parameter and parentheses in some spellings.
    var isClosure = false
    /// Whether to also try the type inside optionals, arrays and dictionaries.
    var isWrapped = true
    /// The generic parameter clause for declarations that mention the type.
    var genericClause = ""
}

/// One case per `BridgeType` case, so that the samples can be listed.
///
/// `init(_:)` and `samples` are exhaustive: a new `BridgeType` case doesn't compile
/// until it has samples.
enum TypeKind: CaseIterable {
    case integer, float, double, string, bool, jsObject, jsValue, swiftHeapObject, void
    case jsUniqueRef, unsafePointer, span, nullable, array, dictionary
    case caseEnum, rawValueEnum, associatedValueEnum, namespaceEnum
    case swiftProtocol, swiftStruct, generic, closure, alias

    init(_ type: BridgeType) {
        switch type {
        case .integer: self = .integer
        case .float: self = .float
        case .double: self = .double
        case .string: self = .string
        case .bool: self = .bool
        case .jsObject: self = .jsObject
        case .jsValue: self = .jsValue
        case .swiftHeapObject: self = .swiftHeapObject
        case .void: self = .void
        case .jsUniqueRef: self = .jsUniqueRef
        case .unsafePointer: self = .unsafePointer
        case .span: self = .span
        case .nullable: self = .nullable
        case .array: self = .array
        case .dictionary: self = .dictionary
        case .caseEnum: self = .caseEnum
        case .rawValueEnum: self = .rawValueEnum
        case .associatedValueEnum: self = .associatedValueEnum
        case .namespaceEnum: self = .namespaceEnum
        case .swiftProtocol: self = .swiftProtocol
        case .swiftStruct: self = .swiftStruct
        case .generic: self = .generic
        case .closure: self = .closure
        case .alias: self = .alias
        }
    }

    /// The types to try. Types that cross in the same way are represented by one of them.
    var samples: [TypeSample] {
        switch self {
        case .integer:
            return [
                TypeSample(name: "int", spelling: "Int"),
                TypeSample(name: "uint32", spelling: "UInt32"),
                TypeSample(name: "int64", spelling: "Int64"),
                TypeSample(name: "uint64", spelling: "UInt64"),
            ]
        case .float: return [TypeSample(name: "float", spelling: "Float")]
        case .double: return [TypeSample(name: "double", spelling: "Double")]
        case .string: return [TypeSample(name: "string", spelling: "String")]
        case .bool: return [TypeSample(name: "bool", spelling: "Bool")]
        case .jsObject:
            return [
                TypeSample(name: "jsObject", spelling: "JSObject"),
                TypeSample(name: "jsClass", spelling: "ImportedClass", support: ["ImportedClass"]),
                TypeSample(name: "typedArray", spelling: "JSTypedArray<UInt8>"),
            ]
        case .jsValue: return [TypeSample(name: "jsValue", spelling: "JSValue")]
        case .swiftHeapObject:
            return [TypeSample(name: "swiftClass", spelling: "ExportedClass", support: ["ExportedClass"])]
        case .void: return [TypeSample(name: "void", spelling: "Void", isWrapped: false)]
        case .jsUniqueRef:
            return [
                TypeSample(name: "uniqueRef", spelling: "JSUniqueRef", isNoncopyable: true),
                TypeSample(
                    name: "uniqueJSClass",
                    spelling: "UniqueClass",
                    support: ["UniqueClass"],
                    isNoncopyable: true
                ),
            ]
        case .unsafePointer:
            return [
                TypeSample(name: "rawPointer", spelling: "UnsafeRawPointer"),
                TypeSample(name: "typedPointer", spelling: "UnsafeMutablePointer<UInt8>"),
            ]
        case .span:
            return [
                TypeSample(name: "span", spelling: "Span<UInt8>", isWrapped: false),
                TypeSample(
                    name: "mutableSpan",
                    spelling: "MutableSpan<UInt8>",
                    isNoncopyable: true,
                    importOwnership: "consuming",
                    isWrapped: false
                ),
            ]
        case .nullable, .array, .dictionary:
            // `TypeSample.wrapped` makes these from every other sample.
            return []
        case .caseEnum: return [TypeSample(name: "caseEnum", spelling: "CaseEnum", support: ["CaseEnum"])]
        case .rawValueEnum:
            // Swift has no enums with `Bool` raw values.
            return ["String", "Int", "Int64", "Double"].map {
                TypeSample(name: "rawEnum\($0)", spelling: "RawEnum\($0)", support: ["RawEnum\($0)"])
            }
        case .associatedValueEnum:
            return [TypeSample(name: "payloadEnum", spelling: "PayloadEnum", support: ["PayloadEnum"])]
        case .namespaceEnum:
            return [
                TypeSample(
                    name: "namespaceEnum",
                    spelling: "NamespaceEnum",
                    support: ["NamespaceEnum"],
                    isWrapped: false
                )
            ]
        case .swiftProtocol:
            return [TypeSample(name: "protocol", spelling: "any ExportedProtocol", support: ["ExportedProtocol"])]
        case .swiftStruct:
            return [TypeSample(name: "struct", spelling: "ExportedStruct", support: ["ExportedStruct"])]
        case .generic:
            return [
                TypeSample(
                    name: "generic",
                    spelling: "T",
                    genericClause: "<T: BridgedSwiftGenericBridgeable>"
                )
            ]
        case .closure:
            return [
                TypeSample(name: "closure", spelling: "(Int) -> Int", isClosure: true),
                TypeSample(name: "typedClosure", spelling: "JSTypedClosure<(Int) -> Int>"),
            ]
        case .alias:
            return [
                TypeSample(
                    name: "alias",
                    spelling: "AliasedStruct",
                    support: ["AliasedStruct", "AliasRepresentation"]
                )
            ]
        }
    }
}

extension TypeSample {
    /// The spelling where a prefix or suffix follows directly.
    var parenthesized: String {
        isClosure || spelling.hasPrefix("any ") ? "(\(spelling))" : spelling
    }

    /// The type itself and inside each container.
    var wrapped: [TypeSample] {
        guard isWrapped else { return [self] }
        func wrap(_ name: String, _ spelling: String) -> TypeSample {
            var sample = self
            sample.name = "\(name)(\(self.name))"
            sample.spelling = spelling
            sample.isClosure = false
            return sample
        }
        return [
            self,
            wrap("optional", "\(parenthesized)?"),
            wrap("undefinedOr", "JSUndefinedOr<\(spelling)>"),
            wrap("array", "[\(spelling)]"),
            wrap("dictionary", "[String: \(spelling)]"),
        ]
    }

    static var all: [TypeSample] {
        TypeKind.allCases.flatMap(\.samples).flatMap(\.wrapped)
    }
}

/// Declarations shared by the samples, by name.
let supportDeclarations: [String: String] = [
    "ExportedClass": "@JS class ExportedClass { @JS init() {} }",
    "ExportedStruct": "@JS struct ExportedStruct { var number: Int; var text: String }",
    "ExportedProtocol": "@JS protocol ExportedProtocol { func ping() }",
    "ImportedClass": "@JSClass struct ImportedClass { @JSGetter var id: String }",
    "UniqueClass": "@JSClass struct UniqueClass: ~Copyable { @JSGetter var id: String }",
    "CaseEnum": "@JS enum CaseEnum { case first, second }",
    "RawEnumString": #"@JS enum RawEnumString: String { case first = "a", second = "b" }"#,
    "RawEnumInt": "@JS enum RawEnumInt: Int { case first = 1, second = 2 }",
    "RawEnumInt64": "@JS enum RawEnumInt64: Int64 { case first = 1, second = 2 }",
    "RawEnumDouble": "@JS enum RawEnumDouble: Double { case first = 1, second = 2 }",
    "PayloadEnum": "@JS enum PayloadEnum { case number(Int), text(String), none }",
    "NamespaceEnum": "@JS enum NamespaceEnum { @JS static func ping() {} }",
    "AliasedStruct": """
    @JS(as: AliasRepresentation.self) struct AliasedStruct {
        consuming func bridgeToJS() -> AliasRepresentation { AliasRepresentation() }
        static func bridgeFromJS(_ value: consuming AliasRepresentation) -> AliasedStruct { AliasedStruct() }
    }
    """,
    "AliasRepresentation": "@JS final class AliasRepresentation { @JS init() {} }",
]
