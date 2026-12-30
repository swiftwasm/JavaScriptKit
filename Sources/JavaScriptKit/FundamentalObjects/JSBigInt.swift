import _CJavaScriptKit

/// A wrapper around [the JavaScript `BigInt`
/// class](https://developer.mozilla.org/docs/Web/JavaScript/Reference/Global_Objects/BigInt)
/// that exposes its properties in a type-safe and Swifty way.
public struct JSBigInt: JSValueCompatible, Equatable, CustomStringConvertible {
    public let jsObject: JSObject

    public static func construct(from value: JSValue) -> Self? { value.bigInt }

    public var description: String { jsObject.description }

    internal init(id: JavaScriptObjectRef) {
        self.init(JSUniqueRef(adopting: id))
    }

    public init(_ ref: consuming JSUniqueRef) {
        jsObject = JSObject(ref)
    }

    /// Instantiate a new `JSBigInt` with given Int64 value in a slow path
    /// This doesn't require [JS-BigInt-integration](https://github.com/WebAssembly/JS-BigInt-integration) feature.
    public init(_slowBridge value: Int64) {
        let value = UInt64(bitPattern: value)
        self.init(try! bigIntFromParts(UInt32(truncatingIfNeeded: value), UInt32(value >> 32), true))
    }

    /// Instantiate a new `JSBigInt` with given UInt64 value in a slow path
    /// This doesn't require [JS-BigInt-integration](https://github.com/WebAssembly/JS-BigInt-integration) feature.
    public init(_slowBridge value: UInt64) {
        self.init(try! bigIntFromParts(UInt32(truncatingIfNeeded: value), UInt32(value >> 32), false))
    }

    public var jsValue: JSValue {
        .bigInt(self)
    }

    public func clamped(bitSize: Int, signed: Bool) -> JSBigInt {
        if signed {
            return try! HostBigInt.asIntN(bitSize, jsValue).bigInt!
        } else {
            return try! HostBigInt.asUintN(bitSize, jsValue).bigInt!
        }
    }
}

public protocol JSBigIntExtended: JSValueCompatible {
    var int64Value: Int64 { get }
    var uInt64Value: UInt64 { get }

    init(_ value: Int64)
    init(unsigned value: UInt64)
}
