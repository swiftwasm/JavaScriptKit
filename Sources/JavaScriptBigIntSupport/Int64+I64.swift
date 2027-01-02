import JavaScriptKit

extension UInt64: JavaScriptKit.ConvertibleToJSValue, JavaScriptKit.TypedArrayElement {
    public static var typedArrayClass: JSObject { bigUint64ArrayConstructor }

    public var jsValue: JSValue { .bigInt(JSBigInt(unsigned: self)) }
}

extension Int64: JavaScriptKit.ConvertibleToJSValue, JavaScriptKit.TypedArrayElement {
    public static var typedArrayClass: JSObject { bigInt64ArrayConstructor }

    public var jsValue: JSValue { .bigInt(JSBigInt(self)) }
}
