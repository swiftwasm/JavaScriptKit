/// A wrapper around [the JavaScript `BigInt`
/// class](https://developer.mozilla.org/docs/Web/JavaScript/Reference/Global_Objects/BigInt)
/// that exposes its properties in a type-safe and Swifty way.
@JSClass(jsName: "BigInt", from: .global)
public struct JSBigInt: JSValueCompatible, CustomStringConvertible {
    @JSFunction static func asIntN(_ bits: Int, _ value: JSBigInt) throws(JSException) -> JSBigInt
    @JSFunction static func asUintN(_ bits: Int, _ value: JSBigInt) throws(JSException) -> JSBigInt
}

extension JSBigInt {
    public var description: String { jsObject.description }

    public static func construct(from value: JSValue) -> JSBigInt? {
        value.bigInt
    }

    /// Instantiate a new `JSBigInt` with given Int64 value in a slow path
    /// This doesn't require [JS-BigInt-integration](https://github.com/WebAssembly/JS-BigInt-integration) feature.
    public init(_slowBridge value: Int64) {
        let value = UInt64(bitPattern: value)
        self = bigIntFromParts(UInt32(truncatingIfNeeded: value), UInt32(value >> 32), true)
    }

    /// Instantiate a new `JSBigInt` with given UInt64 value in a slow path
    /// This doesn't require [JS-BigInt-integration](https://github.com/WebAssembly/JS-BigInt-integration) feature.
    public init(_slowBridge value: UInt64) {
        self = bigIntFromParts(UInt32(truncatingIfNeeded: value), UInt32(value >> 32), false)
    }

    public var jsValue: JSValue {
        .bigInt(self)
    }

    public func clamped(bitSize: Int, signed: Bool) -> JSBigInt {
        try! signed ? Self.asIntN(bitSize, self) : Self.asUintN(bitSize, self)
    }
}

public protocol JSBigIntExtended: JSValueCompatible {
    var int64Value: Int64 { get }
    var uInt64Value: UInt64 { get }

    init(_ value: Int64)
    init(unsigned value: UInt64)
}
