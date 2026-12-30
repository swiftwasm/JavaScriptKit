/// A place in a declaration where a type crosses between Swift and JavaScript.
///
/// The raw value is the name used by `xfail.txt` and `rejected.txt`.
enum Position: String, CaseIterable {
    case exportParameter = "export.parameter"
    case exportResult = "export.result"
    case exportThrowingResult = "export.result.throwing"
    case exportAsyncResult = "export.result.async"
    case exportAsyncThrowingResult = "export.result.asyncThrowing"
    case exportInitParameter = "export.parameter.init"
    case exportMethodResult = "export.result.method"
    case exportProperty = "export.property"
    case exportStructField = "export.structField"
    case exportEnumPayload = "export.enumPayload"
    case protocolParameter = "protocol.parameter"
    case protocolResult = "protocol.result"
    case protocolProperty = "protocol.property"
    case importParameter = "import.parameter"
    case importResult = "import.result"
    case importAsyncResult = "import.result.async"
    case importInitParameter = "import.parameter.init"
    case importGetter = "import.getter"
    case importSetter = "import.setter"
    /// A closure implemented in JavaScript and called by Swift.
    case jsClosureArgument = "jsClosure.argument"
    case jsClosureResult = "jsClosure.result"
    /// A closure implemented in Swift and called by JavaScript, in an imported declaration.
    case swiftClosureArgument = "swiftClosure.argument"
    case swiftClosureResult = "swiftClosure.result"
    case swiftClosureThrowingResult = "swiftClosure.result.throwing"
    case swiftClosureAsyncResult = "swiftClosure.result.async"
    /// The same, returned from an exported function.
    case returnedClosureArgument = "returnedClosure.argument"
    case returnedClosureResult = "returnedClosure.result"
    case returnedClosureAsyncResult = "returnedClosure.result.async"

    /// Whether the position is part of a function that could declare a generic parameter.
    private var allowsGenericClause: Bool {
        switch self {
        case .exportParameter, .exportResult, .exportThrowingResult, .exportAsyncResult, .exportAsyncThrowingResult,
            .exportMethodResult, .importParameter, .importResult, .importAsyncResult:
            return true
        default:
            return false
        }
    }

    /// Returns a declaration with `type` in this position, or `nil` if there is no such Swift declaration.
    ///
    /// - Parameter suffix: Makes the declared names unique, so that declarations can share a module.
    func declaration(of type: TypeSample, suffix: String) -> String? {
        let generics = type.genericClause
        guard generics.isEmpty || allowsGenericClause else { return nil }

        let result = type.parenthesized
        // Swift requires an ownership specifier for noncopyable parameters.
        let exported = (type.isNoncopyable ? "consuming " : "") + (type.isClosure ? "@escaping " : "") + type.spelling
        let imported =
            (type.isNoncopyable ? "\(type.importOwnership) " : "") + (type.isClosure ? "@escaping " : "")
            + type.spelling
        let closureArgument = (type.isNoncopyable ? "borrowing " : "") + result
        let jsThrows = "throws(JSException)"

        switch self {
        case .exportParameter:
            return "@JS func f\(suffix)\(generics)(_ value: \(exported)) {}"
        case .exportResult:
            return "@JS func f\(suffix)\(generics)() -> \(result) { fatalError() }"
        case .exportThrowingResult:
            return "@JS func f\(suffix)\(generics)() \(jsThrows) -> \(result) { fatalError() }"
        case .exportAsyncResult:
            return "@JS func f\(suffix)\(generics)() async -> \(result) { fatalError() }"
        case .exportAsyncThrowingResult:
            return "@JS func f\(suffix)\(generics)() async \(jsThrows) -> \(result) { fatalError() }"
        case .exportInitParameter:
            return "@JS class C\(suffix) { @JS init(value: \(exported)) {} }"
        case .exportMethodResult:
            return "@JS class C\(suffix) { @JS func f\(generics)() -> \(result) { fatalError() } }"
        case .exportProperty:
            return """
                @JS class C\(suffix) {
                    @JS var value: \(type.spelling)
                    init(value: \(exported)) { self.value = value }
                }
                """
        case .exportStructField:
            return "@JS struct S\(suffix) { var value: \(type.spelling) }"
        case .exportEnumPayload:
            return "@JS enum E\(suffix) { case value(\(type.spelling)), empty }"
        case .protocolParameter:
            return "@JS protocol P\(suffix) { func f(_ value: \(exported)) }"
        case .protocolResult:
            return "@JS protocol P\(suffix) { func f() -> \(result) }"
        case .protocolProperty:
            return "@JS protocol P\(suffix) { var value: \(type.spelling) { get set } }"
        case .importParameter:
            return "@JSFunction func f\(suffix)\(generics)(_ value: \(imported)) \(jsThrows)"
        case .importResult:
            return "@JSFunction func f\(suffix)\(generics)() \(jsThrows) -> \(result)"
        case .importAsyncResult:
            return "@JSFunction func f\(suffix)\(generics)() async \(jsThrows) -> \(result)"
        case .importInitParameter:
            return "@JSClass struct C\(suffix) { @JSFunction init(_ value: \(imported)) \(jsThrows) }"
        case .importGetter:
            return "@JSClass struct C\(suffix) { @JSGetter var value: \(type.spelling) }"
        case .importSetter:
            return "@JSClass struct C\(suffix) { @JSSetter func setValue(_ value: \(imported)) \(jsThrows) }"
        case .jsClosureArgument:
            return "@JS func f\(suffix)(_ body: @escaping (\(closureArgument)) -> Void) {}"
        case .jsClosureResult:
            return "@JS func f\(suffix)(_ body: @escaping () -> \(result)) {}"
        case .swiftClosureArgument:
            return "@JSFunction func f\(suffix)(_ body: JSTypedClosure<(\(closureArgument)) -> Void>) \(jsThrows)"
        case .swiftClosureResult:
            return "@JSFunction func f\(suffix)(_ body: JSTypedClosure<() -> \(result)>) \(jsThrows)"
        case .swiftClosureThrowingResult:
            return "@JSFunction func f\(suffix)(_ body: JSTypedClosure<() \(jsThrows) -> \(result)>) \(jsThrows)"
        case .swiftClosureAsyncResult:
            return "@JSFunction func f\(suffix)(_ body: JSTypedClosure<() async -> \(result)>) \(jsThrows)"
        case .returnedClosureArgument:
            return "@JS func f\(suffix)() -> (\(closureArgument)) -> Void { fatalError() }"
        case .returnedClosureResult:
            return "@JS func f\(suffix)() -> () -> \(result) { fatalError() }"
        case .returnedClosureAsyncResult:
            return "@JS func f\(suffix)() -> () async -> \(result) { fatalError() }"
        }
    }
}
