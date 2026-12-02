/// Use this protocol when your type has no single JavaScript class.
/// For example, a union type of multiple classes or primitive values.
public protocol JSBridgedType: JSValueCompatible, CustomStringConvertible {
    /// If your class is incompatible with the provided value, return `nil`.
    init?(from value: JSValue)
}

extension JSBridgedType {
    public static func construct(from value: JSValue) -> Self? {
        Self(from: value)
    }

    public var description: String { jsValue.description }
}

/// A protocol that Swift classes that are exposed to JavaScript via `@JS class` conform to.
///
/// The conformance is automatically synthesized by `@JSClass` for BridgeJS-generated declarations.
public protocol _JSBridgedClass: Equatable, _BridgedSwiftStackType {
    /// The JavaScript object wrapped by this instance.
    /// You may assume that `jsObject instanceof Self.constructor == true`
    var jsObject: JSObject { get }

    /// Create an instance wrapping the given JavaScript object.
    /// You may assume that `jsObject instanceof Self.constructor`
    init(unsafelyWrapping jsObject: JSObject)
}

extension _JSBridgedClass {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.jsObject == rhs.jsObject
    }
}

/// A protocol that `~Copyable` `@JSClass` structs conform to.
///
/// The conformance is automatically synthesized by `@JSClass`. `JSUniqueRef` conforms too, as a wrapper of itself.
///
/// The bridging methods must not be requirements of this protocol. Requirements are public, which would let
/// code without the BridgeJS SPI create a second owner of a reference.
public protocol _JSUniqueBridgedClass: ~Copyable {
    /// The reference to the wrapped JavaScript object, owned by this instance.
    var jsRef: JSUniqueRef { get }

    /// Create an instance that takes over the given reference.
    /// You may assume that the referenced object is an instance of the JavaScript class this type wraps.
    init(unsafelyWrapping jsRef: consuming JSUniqueRef)

    /// Returns the reference, ending the lifetime of this instance without releasing the JavaScript object.
    consuming func takeJSRef() -> JSUniqueRef
}

/// Conform to this protocol when your Swift class wraps a JavaScript class.
public protocol JSBridgedClass: JSBridgedType, _JSBridgedClass {
    /// The constructor function for the JavaScript class
    static var constructor: JSObject? { get }

    /// The JavaScript object wrapped by this instance.
    /// You may assume that `jsObject instanceof Self.constructor == true`
    var jsObject: JSObject { get }

    /// Create an instance wrapping the given JavaScript object.
    /// You may assume that `jsObject instanceof Self.constructor`
    init(unsafelyWrapping jsObject: JSObject)
}

extension JSBridgedClass {
    public var jsValue: JSValue { jsObject.jsValue }

    public init?(from value: JSValue) {
        guard let object = value.object else { return nil }
        self.init(from: object)
    }

    public init?(from object: JSObject) {
        guard let constructor = Self.constructor, object.isInstanceOf(constructor) else { return nil }
        self.init(unsafelyWrapping: object)
    }
}
