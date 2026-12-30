/// A wrapper around the [JavaScript `Date`
/// class](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Date) that
/// exposes its properties in a type-safe way. This doesn't 100% match the JS API, for example
/// `getMonth`/`setMonth` etc accessor methods are converted to properties, but the rest of it matches
/// in the naming. Parts of the JavaScript `Date` API that are not consistent across browsers and JS
/// implementations are not exposed in a type-safe manner, you should access the underlying `jsObject`
/// property if you need those.
public final class JSDate: JSBridgedClass {
    /// The constructor function used to create new `Date` objects.
    public static var constructor: JSObject? { _constructor.wrappedValue }
    private static let _constructor = LazyThreadLocal(initialize: { JSObject.global.Date.object })

    /// The underlying JavaScript `Date` object.
    public let jsObject: JSObject

    /** Creates a new instance of the JavaScript `Date` class with a given amount of milliseconds
     that passed since midnight 01 January 1970 UTC.
     */
    public init(millisecondsSinceEpoch: Double? = nil) {
        if let milliseconds = millisecondsSinceEpoch {
            jsObject = Self.constructor!.new(milliseconds)
        } else {
            jsObject = Self.constructor!.new()
        }
    }

    /** According to the standard, `monthIndex` is zero-indexed, where `11` is December. `day`
     represents a day of the month starting at `1`.
     */
    public init(
        year: Int,
        monthIndex: Int,
        day: Int = 1,
        hours: Int = 0,
        minutes: Int = 0,
        seconds: Int = 0,
        milliseconds: Int = 0
    ) {
        jsObject = Self.constructor!.new(year, monthIndex, day, hours, minutes, seconds, milliseconds)
    }

    public init(unsafelyWrapping jsObject: JSObject) {
        self.jsObject = jsObject
    }

    /// Year of this date in local time zone.
    public var fullYear: Int {
        get {
            Int(core_getFullYear(jsObject))
        }
        set {
            core_setFullYear(jsObject, Double(newValue))
        }
    }

    /// Month of this date in `0–11` range in local time zone.
    public var month: Int {
        get {
            Int(core_getMonth(jsObject))
        }
        set {
            core_setMonth(jsObject, Double(newValue))
        }
    }

    /// The day of the month in `1..31` range in local time zone.
    public var date: Int {
        get {
            Int(core_getDate(jsObject))
        }
        set {
            core_setDate(jsObject, Double(newValue))
        }
    }

    /// The day of the week in `0..6` range in local time zone.
    public var day: Int {
        Int(core_getDay(jsObject))
    }

    /// The amount of hours in this day from `0..23` range in local time zone.
    public var hours: Int {
        get {
            Int(core_getHours(jsObject))
        }
        set {
            core_setHours(jsObject, Double(newValue))
        }
    }

    /// The amount of minutes in this hours from `0..59` range in local time zone.
    public var minutes: Int {
        get {
            Int(core_getMinutes(jsObject))
        }
        set {
            core_setMinutes(jsObject, Double(newValue))
        }
    }

    /// The amount of seconds in this minute from `0..59` range in local time zone.
    public var seconds: Int {
        get {
            Int(core_getSeconds(jsObject))
        }
        set {
            core_setSeconds(jsObject, Double(newValue))
        }
    }

    /// The amount of milliseconds in this second `0..999` range in local time zone.
    public var milliseconds: Int {
        get {
            Int(core_getMilliseconds(jsObject))
        }
        set {
            core_setMilliseconds(jsObject, Double(newValue))
        }
    }

    /// Year of this date in the UTC time zone.
    public var utcFullYear: Int {
        get {
            Int(core_getUTCFullYear(jsObject))
        }
        set {
            core_setUTCFullYear(jsObject, Double(newValue))
        }
    }

    /// Month of this date in `0–11` range in the UTC time zone.
    public var utcMonth: Int {
        get {
            Int(core_getUTCMonth(jsObject))
        }
        set {
            core_setUTCMonth(jsObject, Double(newValue))
        }
    }

    /// The day of the month in `1..31` range in the UTC time zone.
    public var utcDate: Int {
        get {
            Int(core_getUTCDate(jsObject))
        }
        set {
            core_setUTCDate(jsObject, Double(newValue))
        }
    }

    /// The day of the week in `0..6` range in the UTC time zone.
    public var utcDay: Int {
        Int(core_getUTCDay(jsObject))
    }

    /// The amount of hours in this day from `0..23` range in the UTC time zone.
    public var utcHours: Int {
        get {
            Int(core_getUTCHours(jsObject))
        }
        set {
            core_setUTCHours(jsObject, Double(newValue))
        }
    }

    /// The amount of minutes in this hours from `0..59` range in the UTC time zone.
    public var utcMinutes: Int {
        get {
            Int(core_getUTCMinutes(jsObject))
        }
        set {
            core_setUTCMinutes(jsObject, Double(newValue))
        }
    }

    /// The amount of seconds in this minute from `0..59` range in the UTC time zone.
    public var utcSeconds: Int {
        get {
            Int(core_getUTCSeconds(jsObject))
        }
        set {
            core_setUTCSeconds(jsObject, Double(newValue))
        }
    }

    /// The amount of milliseconds in this second `0..999` range in the UTC time zone.
    public var utcMilliseconds: Int {
        get {
            Int(core_getUTCMilliseconds(jsObject))
        }
        set {
            core_setUTCMilliseconds(jsObject, Double(newValue))
        }
    }

    /// Offset in minutes between the local time zone and UTC.
    public var timezoneOffset: Int {
        Int(core_getTimezoneOffset(jsObject))
    }

    /// Returns a string conforming to ISO 8601 that contains date and time, e.g.
    /// `"2020-09-15T08:56:54.811Z"`.
    public func toISOString() -> String {
        core_toISOString(jsObject)
    }

    /// Returns a string with date parts in a format defined by user's locale, e.g. `"9/15/2020"`.
    public func toLocaleDateString() -> String {
        core_toLocaleDateString(jsObject)
    }

    /// Returns a string with time parts in a format defined by user's locale, e.g. `"10:04:14"`.
    public func toLocaleTimeString() -> String {
        core_toLocaleTimeString(jsObject)
    }

    /** Returns a string formatted according to
     [rfc7231](https://tools.ietf.org/html/rfc7231#section-7.1.1.1) and modified according to
     [ecma-262](https://www.ecma-international.org/ecma-262/10.0/index.html#sec-date.prototype.toutcstring),
     e.g. `Tue, 15 Sep 2020 09:04:40 GMT`.
     */
    public func toUTCString() -> String {
        core_toUTCString(jsObject)
    }

    /** Number of milliseconds since midnight 01 January 1970 UTC to the present moment ignoring
     leap seconds.
     */
    public static func now() -> Double {
        core_now(constructor!)
    }

    /** Number of milliseconds since midnight 01 January 1970 UTC to the given date ignoring leap
     seconds.
     */
    public func valueOf() -> Double {
        core_valueOf(jsObject)
    }
}

extension JSDate: Comparable {
    public static func == (lhs: JSDate, rhs: JSDate) -> Bool {
        return lhs.valueOf() == rhs.valueOf()
    }

    public static func < (lhs: JSDate, rhs: JSDate) -> Bool {
        return lhs.valueOf() < rhs.valueOf()
    }
}
