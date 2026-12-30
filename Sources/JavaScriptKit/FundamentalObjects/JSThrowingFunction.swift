#if !hasFeature(Embedded) || compiler(>=6.4)
import _CJavaScriptKit

/// A `JSFunction` wrapper that enables throwing function calls.
/// Exceptions produced by JavaScript functions will be thrown as `JSValue`.
public class JSThrowingFunction {
    private let base: JSObject
    public init(_ base: JSObject) {
        self.base = base
    }

    /// Call this function with given `arguments` and binding given `this` as context.
    /// - Parameters:
    ///   - this: The value to be passed as the `this` parameter to this function.
    ///   - arguments: Arguments to be passed to this function.
    /// - Returns: The result of this call.
    @discardableResult
    public func callAsFunction(this: JSObject? = nil, arguments: [ConvertibleToJSValue]) throws -> JSValue {
        try invokeJSFunction(base, arguments: arguments.map { $0.jsValue }, this: this)
    }

    /// Calls with already converted values need no existential argument array.
    @discardableResult
    public func callAsFunction(this: JSObject? = nil, arguments: [JSValue]) throws -> JSValue {
        try invokeJSFunction(base, arguments: arguments, this: this)
    }

    /// A variadic arguments version of `callAsFunction`.
    @discardableResult
    public func callAsFunction(this: JSObject? = nil, _ arguments: ConvertibleToJSValue...) throws -> JSValue {
        try self(this: this, arguments: arguments)
    }

    /// Instantiate an object from this function as a throwing constructor.
    ///
    /// Guaranteed to return an object because either:
    ///
    /// - a. the constructor explicitly returns an object, or
    /// - b. the constructor returns nothing, which causes JS to return the `this` value, or
    /// - c. the constructor returns undefined, null or a non-object, in which case JS also returns `this`.
    ///
    /// - Parameter arguments: Arguments to be passed to this constructor function.
    /// - Returns: A new instance of this constructor.
    public func new(arguments: [ConvertibleToJSValue]) throws -> JSObject {
        try arguments.withRawJSValues { bufferPointer -> Result<JSObject, JSException> in
            let argv = bufferPointer.baseAddress
            let argc = bufferPointer.count

            var exceptionRawKind = JavaScriptRawValueKindAndFlags()
            var exceptionPayload1 = JavaScriptPayload1()
            var exceptionPayload2 = JavaScriptPayload2()
            let resultObj = swjs_call_throwing_new(
                self.base.id,
                argv,
                Int32(argc),
                &exceptionRawKind,
                &exceptionPayload1,
                &exceptionPayload2
            )
            let exceptionKind = JavaScriptValueKindAndFlags(bitPattern: exceptionRawKind)
            if exceptionKind.isException {
                let exception = RawJSValue(
                    kind: exceptionKind.kind,
                    payload1: exceptionPayload1,
                    payload2: exceptionPayload2
                )
                return .failure(JSException(exception.jsValue))
            }
            return .success(JSObject(id: resultObj))
        }.get()
    }

    /// A variadic arguments version of `new`.
    public func new(_ arguments: ConvertibleToJSValue...) throws -> JSObject {
        try new(arguments: arguments)
    }
}

private func invokeJSFunction(
    _ jsFunc: JSObject,
    arguments jsValues: [JSValue],
    this: JSObject?
) throws -> JSValue {
    #if Tracing
    let traceEnd = JSTracingHooks.beginJSCall(
        this.map {
            .method(receiver: $0, methodName: nil, arguments: jsValues)
        } ?? .function(function: jsFunc, arguments: jsValues)
    )
    defer { traceEnd?() }
    #endif
    let (result, isException) = jsValues.withRawJSValues {
        jsFunc.invokeRaw($0, this: this, catching: true)
    }
    if isException {
        throw JSException(result.jsValue)
    }
    return result.jsValue
}
#endif
