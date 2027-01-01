// The JavaScript APIs that JavaScriptKit calls and that have no `@JSClass` type of their own.
// Run `Utilities/bridge-js-generate.sh` after editing this file.

// MARK: - Constructors

@JSGetter(jsName: "Array", from: .global) var arrayConstructor: JSObject
@JSGetter(jsName: "Date", from: .global) var dateConstructor: JSObject
@JSGetter(jsName: "Error", from: .global) var errorConstructor: JSObject
@JSGetter(jsName: "Promise", from: .global) var promiseConstructor: JSObject
@JSGetter(jsName: "Int8Array", from: .global) var int8ArrayConstructor: JSObject
@JSGetter(jsName: "Uint8Array", from: .global) var uint8ArrayConstructor: JSObject
@JSGetter(jsName: "Uint8ClampedArray", from: .global) var uint8ClampedArrayConstructor: JSObject
@JSGetter(jsName: "Int16Array", from: .global) var int16ArrayConstructor: JSObject
@JSGetter(jsName: "Uint16Array", from: .global) var uint16ArrayConstructor: JSObject
@JSGetter(jsName: "Int32Array", from: .global) var int32ArrayConstructor: JSObject
@JSGetter(jsName: "Uint32Array", from: .global) var uint32ArrayConstructor: JSObject
@JSGetter(jsName: "Float32Array", from: .global) var float32ArrayConstructor: JSObject
@JSGetter(jsName: "Float64Array", from: .global) var float64ArrayConstructor: JSObject

// MARK: - Classes

@JSClass(jsName: "Object", from: .global)
struct _JSObject {
    @JSFunction static func keys(_ object: JSObject) throws(JSException) -> [String]
}

@JSFunction(jsName: "Symbol", from: .global)
func makeSymbol(_ description: JSValue) throws(JSException) -> JSObject
@JSGetter(jsName: "Symbol", from: .global) var symbolConstructor: _JSSymbolConstructor

@JSClass
struct _JSSymbolConstructor {
    @JSFunction(jsName: "for") func symbol(for key: JSValue) throws(JSException) -> JSValue
    @JSFunction func keyFor(_ symbol: JSValue) throws(JSException) -> JSValue
    @JSGetter var asyncIterator: JSValue
    @JSGetter var hasInstance: JSValue
    @JSGetter var isConcatSpreadable: JSValue
    @JSGetter var iterator: JSValue
    @JSGetter var match: JSValue
    @JSGetter var matchAll: JSValue
    @JSGetter var replace: JSValue
    @JSGetter var search: JSValue
    @JSGetter var species: JSValue
    @JSGetter var split: JSValue
    @JSGetter var toPrimitive: JSValue
    @JSGetter var toStringTag: JSValue
    @JSGetter var unscopables: JSValue
}

@JSClass(jsName: "BigInt", from: .global)
struct _JSBigInt {
    @JSFunction static func asIntN(_ bits: Int, _ value: JSValue) throws(JSException) -> JSValue
    @JSFunction static func asUintN(_ bits: Int, _ value: JSValue) throws(JSException) -> JSValue
}

@JSFunction(from: .global)
func setTimeout(_ callback: JSObject, _ milliseconds: Double) throws(JSException) -> JSValue
@JSFunction(from: .global)
func setInterval(_ callback: JSObject, _ milliseconds: Double) throws(JSException) -> JSValue
@JSFunction(from: .global)
func clearTimeout(_ timer: JSValue) throws(JSException)
@JSFunction(from: .global)
func clearInterval(_ timer: JSValue) throws(JSException)

@JSClass(jsName: "Uint8Array", from: .global)
struct _JSTypedArray {
    @JSGetter var byteLength: Double
    @JSGetter var length: Double
}

// MARK: - JavaScript/support.js

/// `String(value)`, but works for every value.
@JSFunction(from: .snippet("/JavaScript/support.js"))
func describe(_ value: JSValue) throws(JSException) -> String

@JSFunction(from: .snippet("/JavaScript/support.js"))
func countElements(_ array: JSArray) throws(JSException) -> Int

@JSFunction(from: .snippet("/JavaScript/support.js"))
func makePromiseWithResolvers() throws(JSException) -> _JSPromiseResolvers

@JSClass
struct _JSPromiseResolvers {
    @JSGetter var promise: JSPromise
    @JSFunction func resolve(_ value: JSValue) throws(JSException)
    @JSFunction func reject(_ reason: JSValue) throws(JSException)
}

// MARK: - Dynamic operations

// Operations that `JSObject` offers without `throws` let a JavaScript exception pass through to the
// JavaScript caller. Trapping would hide the exception, and turn `exit()` in a callback into a crash.

@JSClass(jsName: "Reflect", from: .global)
struct _JSReflect {
    @JSFunction static func apply(
        _ function: JSObject,
        _ this: JSValue,
        _ arguments: [JSValue]
    ) throws(JSException) -> JSValue
    @JSFunction static func construct(
        _ constructor: JSObject,
        _ arguments: [JSValue]
    ) throws(JSException) -> JSObject

    @JSFunction(jsName: "apply", onException: .unsafeUnwind)
    static func unsafeApply(_ function: JSObject, _ this: JSValue, _ arguments: [JSValue]) -> JSValue
    @JSFunction(jsName: "construct", onException: .unsafeUnwind)
    static func unsafeConstruct(_ constructor: JSObject, _ arguments: [JSValue]) -> JSObject
}

@JSFunction(jsName: "get", from: .snippet("/JavaScript/support.js"))
func getThrowingProperty(_ object: JSObject, _ name: String) throws(JSException) -> JSValue

@JSFunction(jsName: "get", from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func getProperty(_ object: JSObject, _ name: String) -> JSValue
/// Reads the property named by a reference to a string or symbol.
@JSFunction(jsName: "get", from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func getKeyedProperty(_ object: JSObject, _ key: JSObject) -> JSValue
@JSFunction(jsName: "get", from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func getElement(_ object: JSObject, _ index: Int32) -> JSValue

@JSFunction(jsName: "set", from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func setProperty(_ object: JSObject, _ name: String, _ value: JSValue)
@JSFunction(jsName: "set", from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func setKeyedProperty(_ object: JSObject, _ key: JSObject, _ value: JSValue)
@JSFunction(jsName: "set", from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func setElement(_ object: JSObject, _ index: Int32, _ value: JSValue)

@JSFunction(from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func isInstance(_ object: JSObject, _ constructor: JSObject) -> Bool
@JSFunction(from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func strictEquals(_ lhs: JSObject, _ rhs: JSObject) -> Bool
@JSFunction(from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func looseEquals(_ lhs: JSObject, _ rhs: JSObject) -> Bool
@JSFunction(from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func createObject() -> JSUniqueRef

// MARK: - Checks

@JSFunction(from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func isObject(_ value: JSObject) -> Bool
@JSFunction(from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func isString(_ value: JSObject) -> Bool
@JSFunction(from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func isNumber(_ value: JSObject) -> Bool
@JSFunction(from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func isSymbol(_ value: JSObject) -> Bool
@JSFunction(from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func isBigInt(_ value: JSObject) -> Bool
@JSFunction(from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func numberOrNaN(_ value: JSObject) -> Double
@JSFunction(from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func stringValue(_ value: JSObject) -> String?

// MARK: - Conversions

@JSFunction(jsName: "identity", from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func makeNumber(_ value: Double) -> JSObject

@JSFunction(jsName: "identity", from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func makeJSString(_ string: String) -> JSObject
@JSFunction(jsName: "identity", from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func makeSwiftString(_ string: JSObject) -> String
@JSFunction(jsName: "identity", from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func makeJSArray(_ values: [JSValue]) -> JSObject
@JSFunction(jsName: "identity", from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func makeSwiftArray(_ array: JSObject) -> [JSValue]
@JSFunction(from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func bigIntFromParts(_ lower: UInt32, _ upper: UInt32, _ isSigned: Bool) -> JSObject

// MARK: - Closures

/// Makes a function that passes its arguments to `body` as one array.
@JSFunction(from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func variadic(_ body: JSTypedClosure<([JSValue]) -> JSValue>) -> JSUniqueRef
/// Makes the function from `variadic` that is running throw after its body returns.
@JSFunction(from: .snippet("/JavaScript/support.js"), onException: .unsafeUnwind)
func reportReleasedClosure(_ file: String, _ line: Double)
