/// The [JavaScript `Date`
/// class](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Date).
///
/// Its members have the names and behavior of the JavaScript ones. The numeric members return
/// `NaN` for an invalid date.
///
/// ```swift
/// let now = try JSDate(JSDate.now())
/// let year = try now.getFullYear()
/// ```
@JSClass(jsName: "Date", from: .global)
public struct JSDate {
    @JSFunction public init(_ millisecondsSinceEpoch: Double) throws(JSException)
    @JSFunction public static func now() throws(JSException) -> Double
    @JSFunction public func getFullYear() throws(JSException) -> Double
    @JSFunction public func setFullYear(_ value: Double) throws(JSException)
    @JSFunction public func getMonth() throws(JSException) -> Double
    @JSFunction public func setMonth(_ value: Double) throws(JSException)
    @JSFunction public func getDate() throws(JSException) -> Double
    @JSFunction public func setDate(_ value: Double) throws(JSException)
    @JSFunction public func getDay() throws(JSException) -> Double
    @JSFunction public func getHours() throws(JSException) -> Double
    @JSFunction public func setHours(_ value: Double) throws(JSException)
    @JSFunction public func getMinutes() throws(JSException) -> Double
    @JSFunction public func setMinutes(_ value: Double) throws(JSException)
    @JSFunction public func getSeconds() throws(JSException) -> Double
    @JSFunction public func setSeconds(_ value: Double) throws(JSException)
    @JSFunction public func getMilliseconds() throws(JSException) -> Double
    @JSFunction public func setMilliseconds(_ value: Double) throws(JSException)
    @JSFunction public func getUTCFullYear() throws(JSException) -> Double
    @JSFunction public func setUTCFullYear(_ value: Double) throws(JSException)
    @JSFunction public func getUTCMonth() throws(JSException) -> Double
    @JSFunction public func setUTCMonth(_ value: Double) throws(JSException)
    @JSFunction public func getUTCDate() throws(JSException) -> Double
    @JSFunction public func setUTCDate(_ value: Double) throws(JSException)
    @JSFunction public func getUTCDay() throws(JSException) -> Double
    @JSFunction public func getUTCHours() throws(JSException) -> Double
    @JSFunction public func setUTCHours(_ value: Double) throws(JSException)
    @JSFunction public func getUTCMinutes() throws(JSException) -> Double
    @JSFunction public func setUTCMinutes(_ value: Double) throws(JSException)
    @JSFunction public func getUTCSeconds() throws(JSException) -> Double
    @JSFunction public func setUTCSeconds(_ value: Double) throws(JSException)
    @JSFunction public func getUTCMilliseconds() throws(JSException) -> Double
    @JSFunction public func setUTCMilliseconds(_ value: Double) throws(JSException)
    @JSFunction public func getTimezoneOffset() throws(JSException) -> Double
    @JSFunction public func toISOString() throws(JSException) -> String
    @JSFunction public func toLocaleDateString() throws(JSException) -> String
    @JSFunction public func toLocaleTimeString() throws(JSException) -> String
    @JSFunction public func toUTCString() throws(JSException) -> String
    @JSFunction public func valueOf() throws(JSException) -> Double
}

extension JSDate: JSBridgedClass {
    public static var constructor: JSObject? { try! dateConstructor }
}
