import _CJavaScriptKit

private let _Symbol = LazyThreadLocal(initialize: { JSObject.global.Symbol.object! })
private var Symbol: JSObject { _Symbol.wrappedValue }

/// A wrapper around [the JavaScript `Symbol`
/// class](https://developer.mozilla.org/docs/Web/JavaScript/Reference/Global_Objects/Symbol)
/// that exposes its properties in a type-safe and Swifty way.
public struct JSSymbol: JSValueCompatible, Equatable, CustomStringConvertible {
    public let jsObject: JSObject

    public static func construct(from value: JSValue) -> Self? { value.symbol }

    public var description: String { jsObject.description }

    internal init(id: JavaScriptObjectRef) {
        self.init(JSUniqueRef(adopting: id))
    }

    public var name: String? { jsObject["description"].string }

    public init(_ description: JSString) {
        self = Symbol(description).symbol!
    }
    @_disfavoredOverload
    public init(_ description: String) {
        self.init(JSString(description))
    }

    public init(_ ref: consuming JSUniqueRef) {
        jsObject = JSObject(ref)
    }

    public static func `for`(key: JSString) -> JSSymbol {
        Symbol.for!(key).symbol!
    }

    @_disfavoredOverload
    public static func `for`(key: String) -> JSSymbol {
        Symbol.for!(key).symbol!
    }

    public static func key(for symbol: JSSymbol) -> JSString? {
        Symbol.keyFor!(symbol).jsString
    }

    @_disfavoredOverload
    public static func key(for symbol: JSSymbol) -> String? {
        Symbol.keyFor!(symbol).string
    }

    public var jsValue: JSValue {
        .symbol(self)
    }
}

extension JSSymbol {
    public static var asyncIterator: JSSymbol! { Symbol.asyncIterator.symbol }
    public static var hasInstance: JSSymbol! { Symbol.hasInstance.symbol }
    public static var isConcatSpreadable: JSSymbol! { Symbol.isConcatSpreadable.symbol }
    public static var iterator: JSSymbol! { Symbol.iterator.symbol }
    public static var match: JSSymbol! { Symbol.match.symbol }
    public static var matchAll: JSSymbol! { Symbol.matchAll.symbol }
    public static var replace: JSSymbol! { Symbol.replace.symbol }
    public static var search: JSSymbol! { Symbol.search.symbol }
    public static var species: JSSymbol! { Symbol.species.symbol }
    public static var split: JSSymbol! { Symbol.split.symbol }
    public static var toPrimitive: JSSymbol! { Symbol.toPrimitive.symbol }
    public static var toStringTag: JSSymbol! { Symbol.toStringTag.symbol }
    public static var unscopables: JSSymbol! { Symbol.unscopables.symbol }
}
