/// A wrapper around [the JavaScript `Error`
/// class](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Error) that
/// exposes its properties in a type-safe way.
@JSClass(jsName: "Error", from: .global)
public struct JSError: JSBridgedClass {
    @JSFunction init(_ message: String) throws(JSException)
    @JSGetter(jsName: "message") var _message: String
    @JSGetter(jsName: "name") var _name: String
    @JSGetter(jsName: "stack") var _stack: JSValue
}

extension JSError {
    /// The constructor function used to create new JavaScript `Error` objects.
    public static var constructor: JSObject? { try! errorConstructor }

    /// Creates a new instance of the JavaScript `Error` class with a given message.
    public init(message: String) {
        try! self.init(message)
    }

    /// The error message of the underlying `Error` object.
    public var message: String {
        try! _message
    }

    /// The name (usually corresponds to the name of the underlying class) of a given error.
    public var name: String {
        try! _name
    }

    /// The JavaScript call stack that led to the creation of this error object.
    public var stack: String? {
        try! _stack.string
    }

    /// Creates a new `JSValue` from this `JSError` instance.
    public var jsValue: JSValue {
        .object(jsObject)
    }
}

extension JSError: CustomStringConvertible {
    /// The textual representation of this error.
    public var description: String { jsObject.description }
}
