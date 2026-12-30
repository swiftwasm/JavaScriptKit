// The JavaScript APIs JavaScriptKit itself calls. They are internal, and the public wrappers keep their Swift API.
// Run `Utilities/bridge-js-generate.sh` after editing this file.

// MARK: - Constructors

@JSGetter(jsName: "Date", from: .global) var dateConstructor: JSObject
@JSGetter(jsName: "Array", from: .global) var arrayConstructor: JSObject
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
struct HostObject {
    @JSFunction static func keys(_ object: JSObject) throws(JSException) -> [String]
}

@JSFunction(jsName: "String", from: .global)
func describe(_ value: JSValue) throws(JSException) -> String

@JSFunction(jsName: "Symbol", from: .global)
func makeSymbol(_ description: JSValue) throws(JSException) -> JSUniqueRef
@JSGetter(jsName: "Symbol", from: .global) var symbolConstructor: HostSymbolConstructor

@JSClass
struct HostSymbolConstructor {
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
struct HostBigInt {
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

@JSClass(jsName: "Date", from: .global)
struct HostDate {
    @JSFunction init(_ milliseconds: Double) throws(JSException)
    @JSFunction func getFullYear() throws(JSException) -> Double
    @JSFunction func setFullYear(_ value: Double) throws(JSException)
    @JSFunction func getMonth() throws(JSException) -> Double
    @JSFunction func setMonth(_ value: Double) throws(JSException)
    @JSFunction func getDate() throws(JSException) -> Double
    @JSFunction func setDate(_ value: Double) throws(JSException)
    @JSFunction func getDay() throws(JSException) -> Double
    @JSFunction func getHours() throws(JSException) -> Double
    @JSFunction func setHours(_ value: Double) throws(JSException)
    @JSFunction func getMinutes() throws(JSException) -> Double
    @JSFunction func setMinutes(_ value: Double) throws(JSException)
    @JSFunction func getSeconds() throws(JSException) -> Double
    @JSFunction func setSeconds(_ value: Double) throws(JSException)
    @JSFunction func getMilliseconds() throws(JSException) -> Double
    @JSFunction func setMilliseconds(_ value: Double) throws(JSException)
    @JSFunction func getUTCFullYear() throws(JSException) -> Double
    @JSFunction func setUTCFullYear(_ value: Double) throws(JSException)
    @JSFunction func getUTCMonth() throws(JSException) -> Double
    @JSFunction func setUTCMonth(_ value: Double) throws(JSException)
    @JSFunction func getUTCDate() throws(JSException) -> Double
    @JSFunction func setUTCDate(_ value: Double) throws(JSException)
    @JSFunction func getUTCDay() throws(JSException) -> Double
    @JSFunction func getUTCHours() throws(JSException) -> Double
    @JSFunction func setUTCHours(_ value: Double) throws(JSException)
    @JSFunction func getUTCMinutes() throws(JSException) -> Double
    @JSFunction func setUTCMinutes(_ value: Double) throws(JSException)
    @JSFunction func getUTCSeconds() throws(JSException) -> Double
    @JSFunction func setUTCSeconds(_ value: Double) throws(JSException)
    @JSFunction func getUTCMilliseconds() throws(JSException) -> Double
    @JSFunction func setUTCMilliseconds(_ value: Double) throws(JSException)
    @JSFunction func getTimezoneOffset() throws(JSException) -> Double
    @JSFunction func toISOString() throws(JSException) -> String
    @JSFunction func toLocaleDateString() throws(JSException) -> String
    @JSFunction func toLocaleTimeString() throws(JSException) -> String
    @JSFunction func toUTCString() throws(JSException) -> String
    @JSFunction static func now() throws(JSException) -> Double
    @JSFunction func valueOf() throws(JSException) -> Double
}

@JSClass(jsName: "Array", from: .global)
struct HostArray {
    @JSFunction static func isArray(_ value: JSObject) throws(JSException) -> Bool
    @JSFunction func hasOwnProperty(_ index: Int) throws(JSException) -> Bool
    @JSGetter var length: Double
    @JSFunction func filter(_ callback: JSObject) throws(JSException) -> JSObject
}

@JSClass(jsName: "Uint8Array", from: .global)
struct HostTypedArray {
    @JSGetter var byteLength: Double
    @JSGetter var length: Double
}

@JSClass(jsName: "Error", from: .global)
struct HostError {
    @JSFunction init(_ message: String) throws(JSException)
    @JSGetter var stack: JSValue
    @JSGetter var message: String
    @JSGetter var name: String
}

@JSClass(jsName: "Promise", from: .global)
struct HostPromise {
    @JSFunction init(_ executor: JSObject) throws(JSException)
    @JSFunction static func resolve(_ value: JSValue) throws(JSException) -> JSObject
    @JSFunction static func reject(_ reason: JSValue) throws(JSException) -> JSObject
    @JSFunction func then(_ success: JSObject) throws(JSException) -> JSObject
    @JSFunction(jsName: "then")
    func thenEither(_ success: JSObject, _ failure: JSObject) throws(JSException) -> JSObject
    @JSFunction(jsName: "catch") func onFailure(_ failure: JSObject) throws(JSException) -> JSObject
    @JSFunction func finally(_ body: JSObject) throws(JSException) -> JSObject
}
