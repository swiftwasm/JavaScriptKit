import _CJavaScriptKit

/// `JSValue` represents a value in JavaScript.
///
/// It only holds a reference. What kind of value it refers to is known to JavaScript, so the
/// properties that check it, such as ``number``, call JavaScript.
@dynamicMemberLookup
public struct JSValue: _JSBridgedClass {
    /// The reference to the value, which can be of any kind.
    public let jsObject: JSObject

    public init(unsafelyWrapping jsObject: JSObject) {
        self.jsObject = jsObject
    }

    /// The references that `JSObjectSpace` gives to these values. Every reference to one of them has this number.
    private enum Constant {
        static let undefined: JavaScriptObjectRef = 2
        static let null: JavaScriptObjectRef = 3
        static let `true`: JavaScriptObjectRef = 4
        static let `false`: JavaScriptObjectRef = 5
    }

    private init(constant: JavaScriptObjectRef) {
        self.init(unsafelyWrapping: JSObject(id: constant))
    }

    public static func boolean(_ value: Bool) -> JSValue {
        .init(constant: value ? Constant.true : Constant.false)
    }
    public static func string(_ value: JSString) -> JSValue {
        .init(unsafelyWrapping: value.guts.jsObject)
    }
    public static func number(_ value: Double) -> JSValue {
        .init(unsafelyWrapping: makeNumber(value))
    }
    public static func object(_ value: JSObject) -> JSValue {
        .init(unsafelyWrapping: value)
    }
    public static func object(_ closure: some JSClosureProtocol) -> JSValue {
        .object(closure.jsObject)
    }
    public static var null: JSValue { .init(constant: Constant.null) }
    public static var undefined: JSValue { .init(constant: Constant.undefined) }
    public static func symbol(_ value: JSSymbol) -> JSValue {
        .init(unsafelyWrapping: value.jsObject)
    }
    public static func bigInt(_ value: JSBigInt) -> JSValue {
        .init(unsafelyWrapping: value.jsObject)
    }

    /// Returns the `Bool` value of this JS value if its type is boolean.
    /// If not, returns `nil`.
    public var boolean: Bool? {
        switch jsObject.id {
        case Constant.true: return true
        case Constant.false: return false
        default: return nil
        }
    }

    /// Returns the `String` value of this JS value if the type is string.
    /// If not, returns `nil`.
    ///
    /// Note that this accessor may copy the JS string value into Swift side memory.
    ///
    /// To avoid the copying, please consider the `jsString` instead.
    public var string: String? { stringValue(jsObject) }

    /// Returns the `JSString` value of this JS value if the type is string.
    /// If not, returns `nil`.
    public var jsString: JSString? { isString(jsObject) ? JSString(jsObject) : nil }

    /// Returns the `Double` value of this JS value if the type is number.
    /// If not, returns `nil`.
    public var number: Double? {
        let value = numberOrNaN(jsObject)
        return value.isNaN && !isNumber(jsObject) ? nil : value
    }

    /// Returns the `JSObject` of this JS value if its type is object or function.
    /// If not, returns `nil`.
    public var object: JSObject? { isObject(jsObject) ? jsObject : nil }

    // @available(*, deprecated, renamed: "object", message: "Use the .object property instead")
    public var function: JSObject? { object }

    /// Returns the `JSSymbol` of this JS value if its type is symbol.
    /// If not, returns `nil`.
    public var symbol: JSSymbol? { isSymbol(jsObject) ? JSSymbol(unsafelyWrapping: jsObject) : nil }

    /// Returns the `JSBigInt` of this JS value if its type is bigint.
    /// If not, returns `nil`.
    public var bigInt: JSBigInt? { isBigInt(jsObject) ? JSBigInt(unsafelyWrapping: jsObject) : nil }

    /// Returns the `true` if this JS value is null.
    /// If not, returns `false`.
    public var isNull: Bool { jsObject.id == Constant.null }

    /// Returns the `true` if this JS value is undefined.
    /// If not, returns `false`.
    public var isUndefined: Bool { jsObject.id == Constant.undefined }
}

/// JSValue is intentionally not `Sendable` because accessing a JSValue living in a different
/// thread is invalid. Although there are some cases where Swift allows sending a non-Sendable
/// values to other isolation domains, not conforming `Sendable` is still useful to prevent
/// accidental misuse.
@available(*, unavailable)
extension JSValue: Sendable {}

extension JSValue {
    #if !hasFeature(Embedded)
    /// An unsafe convenience method of `JSObject.subscript(_ name: String) -> ((ConvertibleToJSValue...) -> JSValue)?`
    /// - Precondition: `self` must be a JavaScript Object and specified member should be a callable object.
    public subscript(dynamicMember name: String) -> ((ConvertibleToJSValue...) -> JSValue) {
        object![dynamicMember: name]!
    }
    #endif

    /// An unsafe convenience method of `JSObject.subscript(_ index: Int) -> JSValue`
    /// - Precondition: `self` must be a JavaScript Object.
    public subscript(dynamicMember name: String) -> JSValue {
        get { self.object![name] }
        nonmutating set { self.object![name] = newValue }
    }

    /// An unsafe convenience method of `JSObject.subscript(_ index: Int) -> JSValue`
    /// - Precondition: `self` must be a JavaScript Object.
    public subscript(_ index: Int) -> JSValue {
        get { object![index] }
        nonmutating set { object![index] = newValue }
    }
}

extension JSValue {
    public func fromJSValue<Type>() -> Type? where Type: ConstructibleFromJSValue {
        return Type.construct(from: self)
    }
}

extension JSValue {
    public static func string(_ value: String) -> JSValue {
        .string(JSString(value))
    }

    /// Deprecated: Please create `JSClosure` directly and manage its lifetime manually.
    ///
    /// Migrate this usage
    ///
    /// ```swift
    /// button.addEventListener!("click", JSValue.function { _ in
    ///     ...
    ///     return JSValue.undefined
    /// })
    /// ```
    ///
    /// into below code.
    ///
    /// ```swift
    /// let eventListener = JSClosure { _ in
    ///     ...
    ///     return JSValue.undefined
    /// }
    ///
    /// button.addEventListener!("click", eventListener)
    /// ...
    /// button.removeEventListener!("click", eventListener)
    /// eventListener.release()
    /// ```
    @available(*, deprecated, message: "Please create JSClosure directly and manage its lifetime manually.")
    public static func function(_ body: @escaping ([JSValue]) -> JSValue) -> JSValue {
        .object(JSClosure(body))
    }

    @available(
        *,
        deprecated,
        renamed: "object",
        message: "JSClosure is no longer a subclass of JSObject. Use .object(closure) instead."
    )
    public static func function(_ closure: some JSClosureProtocol) -> JSValue {
        .object(closure)
    }

    @available(*, deprecated, renamed: "object", message: "Use .object(function) instead")
    public static func function(_ function: JSObject) -> JSValue { .object(function) }
}

extension JSValue: ExpressibleByStringLiteral {
    public init(stringLiteral value: String) {
        self = .string(JSString(value))
    }
}

extension JSValue: ExpressibleByIntegerLiteral {
    public init(integerLiteral value: Int32) {
        self = .number(Double(value))
    }
}

extension JSValue: ExpressibleByFloatLiteral {
    public init(floatLiteral value: Double) {
        self = .number(value)
    }
}

extension JSValue: ExpressibleByNilLiteral {
    public init(nilLiteral _: ()) {
        self = .null
    }
}

public func getJSValue(this: JSObject, name: JSString) -> JSValue {
    getKeyedProperty(this, name.guts.jsObject)
}

public func setJSValue(this: JSObject, name: JSString, value: JSValue) {
    setKeyedProperty(this, name.guts.jsObject, value)
}

public func getJSValue(this: JSObject, index: Int32) -> JSValue {
    getElement(this, index)
}

public func setJSValue(this: JSObject, index: Int32, value: JSValue) {
    setElement(this, index, value)
}

public func getJSValue(this: JSObject, symbol: JSSymbol) -> JSValue {
    getKeyedProperty(this, symbol.jsObject)
}

public func setJSValue(this: JSObject, symbol: JSSymbol, value: JSValue) {
    setKeyedProperty(this, symbol.jsObject, value)
}

extension JSValue {
    /// Return `true` if this value is an instance of the passed `constructor` function.
    /// Returns `false` for everything except objects and functions.
    /// - Parameter constructor: The constructor function to check.
    /// - Returns: The result of `instanceof` in the JavaScript environment.
    public func isInstanceOf(_ constructor: JSObject) -> Bool {
        jsObject.isInstanceOf(constructor)
    }
}

extension JSValue: CustomStringConvertible {
    public var description: String {
        try! describe(self)
    }
}

#if hasFeature(Embedded)
// Overloads of `JSValue.subscript(dynamicMember name: String) -> ((ConvertibleToJSValue...) -> JSValue)`
// for 0 through 7 arguments for Embedded Swift.
//
// These are required because the `ConvertibleToJSValue...` subscript is not
// available in Embedded Swift due to lack of support for existentials.
//
// Note: Once Embedded Swift supports parameter packs/variadic generics, we can
// replace all of these with a single method that takes a generic pack.
extension JSValue {
    @_disfavoredOverload
    public subscript(dynamicMember name: String) -> (() -> JSValue) {
        object![dynamicMember: name]!
    }

    @_disfavoredOverload
    public subscript<A0: ConvertibleToJSValue>(dynamicMember name: String) -> ((A0) -> JSValue) {
        object![dynamicMember: name]!
    }

    @_disfavoredOverload
    public subscript<
        A0: ConvertibleToJSValue,
        A1: ConvertibleToJSValue
    >(dynamicMember name: String) -> ((A0, A1) -> JSValue) {
        object![dynamicMember: name]!
    }

    @_disfavoredOverload
    public subscript<
        A0: ConvertibleToJSValue,
        A1: ConvertibleToJSValue,
        A2: ConvertibleToJSValue
    >(dynamicMember name: String) -> ((A0, A1, A2) -> JSValue) {
        object![dynamicMember: name]!
    }

    @_disfavoredOverload
    public subscript<
        A0: ConvertibleToJSValue,
        A1: ConvertibleToJSValue,
        A2: ConvertibleToJSValue,
        A3: ConvertibleToJSValue
    >(dynamicMember name: String) -> ((A0, A1, A2, A3) -> JSValue) {
        object![dynamicMember: name]!
    }

    @_disfavoredOverload
    public subscript<
        A0: ConvertibleToJSValue,
        A1: ConvertibleToJSValue,
        A2: ConvertibleToJSValue,
        A3: ConvertibleToJSValue,
        A4: ConvertibleToJSValue
    >(dynamicMember name: String) -> ((A0, A1, A2, A3, A4) -> JSValue) {
        object![dynamicMember: name]!
    }

    @_disfavoredOverload
    public subscript<
        A0: ConvertibleToJSValue,
        A1: ConvertibleToJSValue,
        A2: ConvertibleToJSValue,
        A3: ConvertibleToJSValue,
        A4: ConvertibleToJSValue,
        A5: ConvertibleToJSValue
    >(dynamicMember name: String) -> ((A0, A1, A2, A3, A4, A5) -> JSValue) {
        object![dynamicMember: name]!
    }

    @_disfavoredOverload
    public subscript<
        A0: ConvertibleToJSValue,
        A1: ConvertibleToJSValue,
        A2: ConvertibleToJSValue,
        A3: ConvertibleToJSValue,
        A4: ConvertibleToJSValue,
        A5: ConvertibleToJSValue,
        A6: ConvertibleToJSValue
    >(dynamicMember name: String) -> ((A0, A1, A2, A3, A4, A5, A6) -> JSValue) {
        object![dynamicMember: name]!
    }
}
#endif
