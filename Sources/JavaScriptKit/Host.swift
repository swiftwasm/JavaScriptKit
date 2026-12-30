// The host interfaces are internal. The public wrappers retain their Swift API.
@JSClass(jsName: "Date", from: .global)
struct HostDate {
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
    @JSGetter var message: String
    @JSGetter var name: String
}

@JSClass(jsName: "Promise", from: .global)
struct HostPromise {
    @JSFunction func then(_ success: JSObject) throws(JSException) -> JSObject
    @JSFunction(jsName: "then")
    func thenEither(_ success: JSObject, _ failure: JSObject) throws(JSException) -> JSObject
    @JSFunction(jsName: "catch") func onFailure(_ failure: JSObject) throws(JSException) -> JSObject
    @JSFunction func finally(_ body: JSObject) throws(JSException) -> JSObject
}
