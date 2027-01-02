import _CJavaScriptKit

/// A wrapper around [the JavaScript `Symbol`
/// class](https://developer.mozilla.org/docs/Web/JavaScript/Reference/Global_Objects/Symbol)
/// that exposes its properties in a type-safe and Swifty way.
public struct JSSymbol: JSValueCompatible, Equatable, CustomStringConvertible {
    /// The reference to the JavaScript symbol.
    public let jsObject: JSObject

    public var name: String? { jsObject["description"].string }

    public var description: String { jsObject.description }

    public init(_ description: JSString) {
        jsObject = try! makeSymbol(description.jsValue)
    }
    @_disfavoredOverload
    public init(_ description: String) {
        self.init(JSString(description))
    }

    /// Wraps a reference to a JavaScript symbol, without checking that it is one.
    public init(unsafelyWrapping jsObject: JSObject) {
        self.jsObject = jsObject
    }

    public static func construct(from value: JSValue) -> JSSymbol? {
        value.symbol
    }

    public static func `for`(key: JSString) -> JSSymbol {
        try! symbolConstructor.symbol(for: key.jsValue).symbol!
    }

    @_disfavoredOverload
    public static func `for`(key: String) -> JSSymbol {
        try! symbolConstructor.symbol(for: key.jsValue).symbol!
    }

    public static func key(for symbol: JSSymbol) -> JSString? {
        try! symbolConstructor.keyFor(symbol.jsValue).jsString
    }

    @_disfavoredOverload
    public static func key(for symbol: JSSymbol) -> String? {
        try! symbolConstructor.keyFor(symbol.jsValue).string
    }

    public var jsValue: JSValue {
        .symbol(self)
    }
}

extension JSSymbol {
    public static var asyncIterator: JSSymbol! { try! symbolConstructor.asyncIterator.symbol }
    public static var hasInstance: JSSymbol! { try! symbolConstructor.hasInstance.symbol }
    public static var isConcatSpreadable: JSSymbol! { try! symbolConstructor.isConcatSpreadable.symbol }
    public static var iterator: JSSymbol! { try! symbolConstructor.iterator.symbol }
    public static var match: JSSymbol! { try! symbolConstructor.match.symbol }
    public static var matchAll: JSSymbol! { try! symbolConstructor.matchAll.symbol }
    public static var replace: JSSymbol! { try! symbolConstructor.replace.symbol }
    public static var search: JSSymbol! { try! symbolConstructor.search.symbol }
    public static var species: JSSymbol! { try! symbolConstructor.species.symbol }
    public static var split: JSSymbol! { try! symbolConstructor.split.symbol }
    public static var toPrimitive: JSSymbol! { try! symbolConstructor.toPrimitive.symbol }
    public static var toStringTag: JSSymbol! { try! symbolConstructor.toStringTag.symbol }
    public static var unscopables: JSSymbol! { try! symbolConstructor.unscopables.symbol }
}
