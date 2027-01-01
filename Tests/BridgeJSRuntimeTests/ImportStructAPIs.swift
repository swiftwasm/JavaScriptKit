import JavaScriptKit

@JS
struct Point {
    var x: Int
    var y: Int
}

@JSFunction func jsTranslatePoint(_ point: Point, dx: Int, dy: Int) throws(JSException) -> Point

@JSFunction func jsRoundTripOptionalPoint(_ point: Point?) throws(JSException) -> Point?

@JS
struct ValueHolder {
    var value: JSValue
    var optional: JSValue?
    var undefinedOr: JSUndefinedOr<JSValue>
}

@JS
enum ValuePayload {
    case value(JSValue)
    case optional(JSValue?)
}

@JSFunction func jsRoundTripValueHolder(_ holder: ValueHolder) throws(JSException) -> ValueHolder
@JSFunction func jsRoundTripValuePayload(_ payload: ValuePayload) throws(JSException) -> ValuePayload
