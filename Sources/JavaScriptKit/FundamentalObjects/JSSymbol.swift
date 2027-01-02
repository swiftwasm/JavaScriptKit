/// A wrapper around [the JavaScript `Symbol`
/// class](https://developer.mozilla.org/docs/Web/JavaScript/Reference/Global_Objects/Symbol)
/// that exposes its properties in a type-safe and Swifty way.
@JSClass(jsName: "Symbol", from: .global)
public struct JSSymbol: JSValueCompatible, CustomStringConvertible {
    @JSGetter(jsName: "description", onException: .trap) public var name: String?
    @JSFunction(jsName: "for", onException: .trap) static func _for(_ key: JSValue) -> JSSymbol
    @JSFunction(jsName: "keyFor", onException: .trap) static func _keyFor(_ symbol: JSSymbol) -> JSValue

    @JSGetter(onException: .trap) public static var asyncIterator: JSSymbol
    @JSGetter(onException: .trap) public static var hasInstance: JSSymbol
    @JSGetter(onException: .trap) public static var isConcatSpreadable: JSSymbol
    @JSGetter(onException: .trap) public static var iterator: JSSymbol
    @JSGetter(onException: .trap) public static var match: JSSymbol
    @JSGetter(onException: .trap) public static var matchAll: JSSymbol
    @JSGetter(onException: .trap) public static var replace: JSSymbol
    @JSGetter(onException: .trap) public static var search: JSSymbol
    @JSGetter(onException: .trap) public static var species: JSSymbol
    @JSGetter(onException: .trap) public static var split: JSSymbol
    @JSGetter(onException: .trap) public static var toPrimitive: JSSymbol
    @JSGetter(onException: .trap) public static var toStringTag: JSSymbol
    @JSGetter(onException: .trap) public static var unscopables: JSSymbol
}

extension JSSymbol {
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
        _for(key.jsValue)
    }

    @_disfavoredOverload
    public static func `for`(key: String) -> JSSymbol {
        _for(key.jsValue)
    }

    public static func key(for symbol: JSSymbol) -> JSString? {
        _keyFor(symbol).jsString
    }

    @_disfavoredOverload
    public static func key(for symbol: JSSymbol) -> String? {
        _keyFor(symbol).string
    }

    public var jsValue: JSValue {
        .symbol(self)
    }
}
