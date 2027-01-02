/// A wrapper around [the JavaScript `Symbol`
/// class](https://developer.mozilla.org/docs/Web/JavaScript/Reference/Global_Objects/Symbol)
/// that exposes its properties in a type-safe and Swifty way.
@JSClass(jsName: "Symbol", from: .global)
public struct JSSymbol: JSValueCompatible, CustomStringConvertible {
    @JSGetter(jsName: "description") var _description: String?
    @JSFunction(jsName: "for") static func _for(_ key: JSValue) throws(JSException) -> JSSymbol
    @JSFunction(jsName: "keyFor") static func _keyFor(_ symbol: JSSymbol) throws(JSException) -> JSValue
}

extension JSSymbol {
    public var name: String? { try! _description }

    public var description: String { jsObject.description }

    public init(_ description: JSString) {
        self = try! makeSymbol(description.jsValue)
    }
    @_disfavoredOverload
    public init(_ description: String) {
        self.init(JSString(description))
    }

    public static func construct(from value: JSValue) -> JSSymbol? {
        value.symbol
    }

    public static func `for`(key: JSString) -> JSSymbol {
        try! _for(key.jsValue)
    }

    @_disfavoredOverload
    public static func `for`(key: String) -> JSSymbol {
        try! _for(key.jsValue)
    }

    public static func key(for symbol: JSSymbol) -> JSString? {
        try! _keyFor(symbol).jsString
    }

    @_disfavoredOverload
    public static func key(for symbol: JSSymbol) -> String? {
        try! _keyFor(symbol).string
    }

    public var jsValue: JSValue {
        .symbol(self)
    }
}

extension JSSymbol {
    public static var asyncIterator: JSSymbol! { try! symbolConstructor.asyncIterator }
    public static var hasInstance: JSSymbol! { try! symbolConstructor.hasInstance }
    public static var isConcatSpreadable: JSSymbol! { try! symbolConstructor.isConcatSpreadable }
    public static var iterator: JSSymbol! { try! symbolConstructor.iterator }
    public static var match: JSSymbol! { try! symbolConstructor.match }
    public static var matchAll: JSSymbol! { try! symbolConstructor.matchAll }
    public static var replace: JSSymbol! { try! symbolConstructor.replace }
    public static var search: JSSymbol! { try! symbolConstructor.search }
    public static var species: JSSymbol! { try! symbolConstructor.species }
    public static var split: JSSymbol! { try! symbolConstructor.split }
    public static var toPrimitive: JSSymbol! { try! symbolConstructor.toPrimitive }
    public static var toStringTag: JSSymbol! { try! symbolConstructor.toStringTag }
    public static var unscopables: JSSymbol! { try! symbolConstructor.unscopables }
}
