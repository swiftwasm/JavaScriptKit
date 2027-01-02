@JSClass struct ImportStaticProperties {
    @JSGetter static var version: String
    @JSSetter static func setVersion(_ value: String) throws(JSException)
    @JSGetter static var shared: ImportStaticProperties?
    @JSGetter(jsName: "max-count", onException: .trap) static var maxCount: Int
    @JSSetter(jsName: "log-level") static func setLogLevel(_ value: JSValue) throws(JSException)
    // An instance property can have the same name.
    @JSGetter var version: Double
    @JSSetter func setVersion(_ value: Double) throws(JSException)
}

@JSClass(jsName: "Symbol", from: .global) struct WellKnownSymbols {
    @JSGetter static var iterator: JSObject
}

@JSClass struct StaticUniqueRef: ~Copyable {
    @JSGetter static var count: Int
}
