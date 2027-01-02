#if canImport(BridgeJSSkeleton)
import BridgeJSSkeleton
#endif
#if canImport(BridgeJSUtilities)
import BridgeJSUtilities
#endif

enum ExportedType {
    case `class`(ExportedClass)
    case `enum`(ExportedEnum)
    case other(tsName: String)

    var tsName: String {
        switch self {
        case .class(let klass): return klass.declarationName
        case .enum(let enumDef):
            let isPlainName = enumDef.enumType == .namespace || enumDef.emitStyle == .tsEnum
            return isPlainName ? enumDef.tsFullPath : "\(enumDef.tsFullPath)Tag"
        case .other(let tsName): return tsName
        }
    }
}

/// The state shared by the code generation of one link: the declaration graph and lookup tables.
final class JSIntrinsicRegistry {
    let graph = JSDeclGraph()
    /// The exported types of all linked modules, keyed by module and then by Swift name.
    var exportedTypes: [String: [String: ExportedType]] = [:]
    var typeResolver = ExportedTypeResolver(skeletons: [])
    /// The module that declares what is being rendered, which decides what a type name refers to.
    var currentModule = ""

    /// The imports of the linked `.wasm` module keyed by import module name, or `nil` to treat every
    /// import as used.
    var usedImports: [String: Set<String>]?

    /// Whether the linked module imports `name` from `module`, which makes its glue a root.
    func isUsedImport(module: String, name: String) -> Bool {
        guard let usedImports else { return true }
        return usedImports[module]?.contains(name) ?? false
    }

    /// Defines the intrinsic `name` in the intrinsics slot unless it is defined, and references it.
    func register(name: String, build: (CodeFragmentPrinter) throws -> Void) rethrows {
        try graph.defineOnce(.intrinsic(name)) { decl in
            try decl.part(.intrinsics, build)
        }
    }

    /// Defines the named codec `name` unless it is defined, and references it.
    func registerNamedCodec(name: String, build: (CodeFragmentPrinter) throws -> Void) rethrows {
        try graph.defineOnce(.codec(name)) { decl in
            try decl.part(.namedCodecs, build)
        }
    }

    func reset() {
        graph.reset()
        usedImports = nil
    }

    func exportedType(named name: String) -> ExportedType? {
        typeResolver.resolve(name, in: currentModule).flatMap { exportedTypes[$0.moduleName]?[$0.name] }
    }

    func helperKey(forTypeNamed name: String) -> String {
        let type = typeResolver.resolve(name, in: currentModule)
        return HelperNaming.type(module: type?.moduleName, swiftName: type?.name ?? name)
    }

    /// Returns the spelling of `symbol` and records the reference.
    func ref(_ symbol: JSSymbol) -> String {
        graph.ref(symbol)
    }
}
