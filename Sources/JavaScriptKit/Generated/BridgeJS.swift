// bridge-js: skip
// swift-format-ignore-file
// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "invoke_js_callback_JavaScriptKit_13JavaScriptKitSa7JSValueC_7JSValueC")
fileprivate func invoke_js_callback_JavaScriptKit_13JavaScriptKitSa7JSValueC_7JSValueC_extern(_ callback: Int32) -> Int32
#else
fileprivate func invoke_js_callback_JavaScriptKit_13JavaScriptKitSa7JSValueC_7JSValueC_extern(_ callback: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func invoke_js_callback_JavaScriptKit_13JavaScriptKitSa7JSValueC_7JSValueC(_ callback: Int32) -> Int32 {
    return invoke_js_callback_JavaScriptKit_13JavaScriptKitSa7JSValueC_7JSValueC_extern(callback)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "make_swift_closure_JavaScriptKit_13JavaScriptKitSa7JSValueC_7JSValueC")
fileprivate func make_swift_closure_JavaScriptKit_13JavaScriptKitSa7JSValueC_7JSValueC_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32
#else
fileprivate func make_swift_closure_JavaScriptKit_13JavaScriptKitSa7JSValueC_7JSValueC_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func make_swift_closure_JavaScriptKit_13JavaScriptKitSa7JSValueC_7JSValueC(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    return make_swift_closure_JavaScriptKit_13JavaScriptKitSa7JSValueC_7JSValueC_extern(boxPtr, file, line)
}

private enum _BJS_Closure_13JavaScriptKitSa7JSValueC_7JSValueC {
    static func bridgeJSLift(_ callbackId: Int32) -> ([JSValue]) -> JSValue {
        let callback = JSObject.bridgeJSLiftParameter(callbackId)
        return { [callback] param0 in
            #if arch(wasm32)
            let _ = param0.bridgeJSLowerParameter()
            let callbackValue = callback.bridgeJSLowerParameter()
            let ret = invoke_js_callback_JavaScriptKit_13JavaScriptKitSa7JSValueC_7JSValueC(callbackValue)
            _swift_js_trap_on_exception()
            return JSValue.bridgeJSLiftReturn(ret)
            #else
            fatalError("Only available on WebAssembly")
            #endif
        }
    }
}

extension JSTypedClosure where Signature == ([JSValue]) -> JSValue {
    init(fileID: StaticString = #fileID, line: UInt32 = #line, _ body: @escaping ([JSValue]) -> JSValue) {
        self.init(
            makeClosure: make_swift_closure_JavaScriptKit_13JavaScriptKitSa7JSValueC_7JSValueC,
            body: body,
            fileID: fileID,
            line: line
        )
    }
}

@_expose(wasm, "invoke_swift_closure_JavaScriptKit_13JavaScriptKitSa7JSValueC_7JSValueC")
@_cdecl("invoke_swift_closure_JavaScriptKit_13JavaScriptKitSa7JSValueC_7JSValueC")
public func _invoke_swift_closure_JavaScriptKit_13JavaScriptKitSa7JSValueC_7JSValueC(_ boxPtr: UnsafeMutableRawPointer) -> Int32 {
    #if arch(wasm32)
    let param0 = [JSValue].bridgeJSStackPop()
    let closure = Unmanaged<_BridgeJSTypedClosureBox<([JSValue]) -> JSValue>>.fromOpaque(boxPtr).takeUnretainedValue().closure
    let ret = closure(param0)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSArray__isArray_static")
fileprivate func bjs_JSArray__isArray_static_extern(_ value: Int32) -> Int32
#else
fileprivate func bjs_JSArray__isArray_static_extern(_ value: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSArray__isArray_static(_ value: Int32) -> Int32 {
    return bjs_JSArray__isArray_static_extern(value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSArray__length_get")
fileprivate func bjs_JSArray__length_get_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSArray__length_get_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSArray__length_get(_ self: Int32) -> Float64 {
    return bjs_JSArray__length_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSArray__hasOwnProperty")
fileprivate func bjs_JSArray__hasOwnProperty_extern(_ self: Int32, _ index: Int32) -> Int32
#else
fileprivate func bjs_JSArray__hasOwnProperty_extern(_ self: Int32, _ index: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSArray__hasOwnProperty(_ self: Int32, _ index: Int32) -> Int32 {
    return bjs_JSArray__hasOwnProperty_extern(self, index)
}

func _$JSArray__isArray(_ value: JSObject) throws(JSException) -> Bool {
    let valueValue = value.bridgeJSLowerParameter()
    let ret = bjs_JSArray__isArray_static(valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Bool.bridgeJSLiftReturn(ret)
}

func _$JSArray__length_get(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSArray__length_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSArray__hasOwnProperty(_ self: JSObject, _ index: Int) throws(JSException) -> Bool {
    let indexValue = index.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSArray__hasOwnProperty(selfValue, indexValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Bool.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_init")
fileprivate func bjs_JSDate_init_extern(_ millisecondsSinceEpoch: Float64) -> Int32
#else
fileprivate func bjs_JSDate_init_extern(_ millisecondsSinceEpoch: Float64) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_init(_ millisecondsSinceEpoch: Float64) -> Int32 {
    return bjs_JSDate_init_extern(millisecondsSinceEpoch)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_now_static")
fileprivate func bjs_JSDate_now_static_extern() -> Float64
#else
fileprivate func bjs_JSDate_now_static_extern() -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_now_static() -> Float64 {
    return bjs_JSDate_now_static_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_getFullYear")
fileprivate func bjs_JSDate_getFullYear_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSDate_getFullYear_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_getFullYear(_ self: Int32) -> Float64 {
    return bjs_JSDate_getFullYear_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_setFullYear")
fileprivate func bjs_JSDate_setFullYear_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_JSDate_setFullYear_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_setFullYear(_ self: Int32, _ value: Float64) -> Void {
    return bjs_JSDate_setFullYear_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_getMonth")
fileprivate func bjs_JSDate_getMonth_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSDate_getMonth_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_getMonth(_ self: Int32) -> Float64 {
    return bjs_JSDate_getMonth_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_setMonth")
fileprivate func bjs_JSDate_setMonth_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_JSDate_setMonth_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_setMonth(_ self: Int32, _ value: Float64) -> Void {
    return bjs_JSDate_setMonth_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_getDate")
fileprivate func bjs_JSDate_getDate_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSDate_getDate_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_getDate(_ self: Int32) -> Float64 {
    return bjs_JSDate_getDate_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_setDate")
fileprivate func bjs_JSDate_setDate_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_JSDate_setDate_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_setDate(_ self: Int32, _ value: Float64) -> Void {
    return bjs_JSDate_setDate_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_getDay")
fileprivate func bjs_JSDate_getDay_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSDate_getDay_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_getDay(_ self: Int32) -> Float64 {
    return bjs_JSDate_getDay_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_getHours")
fileprivate func bjs_JSDate_getHours_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSDate_getHours_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_getHours(_ self: Int32) -> Float64 {
    return bjs_JSDate_getHours_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_setHours")
fileprivate func bjs_JSDate_setHours_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_JSDate_setHours_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_setHours(_ self: Int32, _ value: Float64) -> Void {
    return bjs_JSDate_setHours_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_getMinutes")
fileprivate func bjs_JSDate_getMinutes_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSDate_getMinutes_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_getMinutes(_ self: Int32) -> Float64 {
    return bjs_JSDate_getMinutes_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_setMinutes")
fileprivate func bjs_JSDate_setMinutes_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_JSDate_setMinutes_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_setMinutes(_ self: Int32, _ value: Float64) -> Void {
    return bjs_JSDate_setMinutes_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_getSeconds")
fileprivate func bjs_JSDate_getSeconds_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSDate_getSeconds_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_getSeconds(_ self: Int32) -> Float64 {
    return bjs_JSDate_getSeconds_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_setSeconds")
fileprivate func bjs_JSDate_setSeconds_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_JSDate_setSeconds_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_setSeconds(_ self: Int32, _ value: Float64) -> Void {
    return bjs_JSDate_setSeconds_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_getMilliseconds")
fileprivate func bjs_JSDate_getMilliseconds_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSDate_getMilliseconds_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_getMilliseconds(_ self: Int32) -> Float64 {
    return bjs_JSDate_getMilliseconds_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_setMilliseconds")
fileprivate func bjs_JSDate_setMilliseconds_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_JSDate_setMilliseconds_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_setMilliseconds(_ self: Int32, _ value: Float64) -> Void {
    return bjs_JSDate_setMilliseconds_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_getUTCFullYear")
fileprivate func bjs_JSDate_getUTCFullYear_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSDate_getUTCFullYear_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_getUTCFullYear(_ self: Int32) -> Float64 {
    return bjs_JSDate_getUTCFullYear_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_setUTCFullYear")
fileprivate func bjs_JSDate_setUTCFullYear_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_JSDate_setUTCFullYear_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_setUTCFullYear(_ self: Int32, _ value: Float64) -> Void {
    return bjs_JSDate_setUTCFullYear_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_getUTCMonth")
fileprivate func bjs_JSDate_getUTCMonth_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSDate_getUTCMonth_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_getUTCMonth(_ self: Int32) -> Float64 {
    return bjs_JSDate_getUTCMonth_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_setUTCMonth")
fileprivate func bjs_JSDate_setUTCMonth_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_JSDate_setUTCMonth_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_setUTCMonth(_ self: Int32, _ value: Float64) -> Void {
    return bjs_JSDate_setUTCMonth_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_getUTCDate")
fileprivate func bjs_JSDate_getUTCDate_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSDate_getUTCDate_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_getUTCDate(_ self: Int32) -> Float64 {
    return bjs_JSDate_getUTCDate_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_setUTCDate")
fileprivate func bjs_JSDate_setUTCDate_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_JSDate_setUTCDate_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_setUTCDate(_ self: Int32, _ value: Float64) -> Void {
    return bjs_JSDate_setUTCDate_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_getUTCDay")
fileprivate func bjs_JSDate_getUTCDay_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSDate_getUTCDay_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_getUTCDay(_ self: Int32) -> Float64 {
    return bjs_JSDate_getUTCDay_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_getUTCHours")
fileprivate func bjs_JSDate_getUTCHours_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSDate_getUTCHours_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_getUTCHours(_ self: Int32) -> Float64 {
    return bjs_JSDate_getUTCHours_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_setUTCHours")
fileprivate func bjs_JSDate_setUTCHours_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_JSDate_setUTCHours_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_setUTCHours(_ self: Int32, _ value: Float64) -> Void {
    return bjs_JSDate_setUTCHours_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_getUTCMinutes")
fileprivate func bjs_JSDate_getUTCMinutes_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSDate_getUTCMinutes_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_getUTCMinutes(_ self: Int32) -> Float64 {
    return bjs_JSDate_getUTCMinutes_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_setUTCMinutes")
fileprivate func bjs_JSDate_setUTCMinutes_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_JSDate_setUTCMinutes_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_setUTCMinutes(_ self: Int32, _ value: Float64) -> Void {
    return bjs_JSDate_setUTCMinutes_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_getUTCSeconds")
fileprivate func bjs_JSDate_getUTCSeconds_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSDate_getUTCSeconds_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_getUTCSeconds(_ self: Int32) -> Float64 {
    return bjs_JSDate_getUTCSeconds_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_setUTCSeconds")
fileprivate func bjs_JSDate_setUTCSeconds_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_JSDate_setUTCSeconds_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_setUTCSeconds(_ self: Int32, _ value: Float64) -> Void {
    return bjs_JSDate_setUTCSeconds_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_getUTCMilliseconds")
fileprivate func bjs_JSDate_getUTCMilliseconds_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSDate_getUTCMilliseconds_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_getUTCMilliseconds(_ self: Int32) -> Float64 {
    return bjs_JSDate_getUTCMilliseconds_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_setUTCMilliseconds")
fileprivate func bjs_JSDate_setUTCMilliseconds_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_JSDate_setUTCMilliseconds_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_setUTCMilliseconds(_ self: Int32, _ value: Float64) -> Void {
    return bjs_JSDate_setUTCMilliseconds_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_getTimezoneOffset")
fileprivate func bjs_JSDate_getTimezoneOffset_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSDate_getTimezoneOffset_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_getTimezoneOffset(_ self: Int32) -> Float64 {
    return bjs_JSDate_getTimezoneOffset_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_toISOString")
fileprivate func bjs_JSDate_toISOString_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_JSDate_toISOString_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_toISOString(_ self: Int32) -> Int32 {
    return bjs_JSDate_toISOString_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_toLocaleDateString")
fileprivate func bjs_JSDate_toLocaleDateString_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_JSDate_toLocaleDateString_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_toLocaleDateString(_ self: Int32) -> Int32 {
    return bjs_JSDate_toLocaleDateString_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_toLocaleTimeString")
fileprivate func bjs_JSDate_toLocaleTimeString_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_JSDate_toLocaleTimeString_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_toLocaleTimeString(_ self: Int32) -> Int32 {
    return bjs_JSDate_toLocaleTimeString_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_toUTCString")
fileprivate func bjs_JSDate_toUTCString_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_JSDate_toUTCString_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_toUTCString(_ self: Int32) -> Int32 {
    return bjs_JSDate_toUTCString_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSDate_valueOf")
fileprivate func bjs_JSDate_valueOf_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_JSDate_valueOf_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSDate_valueOf(_ self: Int32) -> Float64 {
    return bjs_JSDate_valueOf_extern(self)
}

func _$JSDate_init(_ millisecondsSinceEpoch: Double) throws(JSException) -> JSObject {
    let millisecondsSinceEpochValue = millisecondsSinceEpoch.bridgeJSLowerParameter()
    let ret = bjs_JSDate_init(millisecondsSinceEpochValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$JSDate_now() throws(JSException) -> Double {
    let ret = bjs_JSDate_now_static()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSDate_getFullYear(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_getFullYear(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSDate_setFullYear(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_JSDate_setFullYear(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$JSDate_getMonth(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_getMonth(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSDate_setMonth(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_JSDate_setMonth(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$JSDate_getDate(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_getDate(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSDate_setDate(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_JSDate_setDate(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$JSDate_getDay(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_getDay(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSDate_getHours(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_getHours(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSDate_setHours(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_JSDate_setHours(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$JSDate_getMinutes(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_getMinutes(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSDate_setMinutes(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_JSDate_setMinutes(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$JSDate_getSeconds(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_getSeconds(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSDate_setSeconds(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_JSDate_setSeconds(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$JSDate_getMilliseconds(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_getMilliseconds(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSDate_setMilliseconds(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_JSDate_setMilliseconds(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$JSDate_getUTCFullYear(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_getUTCFullYear(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSDate_setUTCFullYear(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_JSDate_setUTCFullYear(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$JSDate_getUTCMonth(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_getUTCMonth(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSDate_setUTCMonth(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_JSDate_setUTCMonth(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$JSDate_getUTCDate(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_getUTCDate(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSDate_setUTCDate(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_JSDate_setUTCDate(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$JSDate_getUTCDay(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_getUTCDay(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSDate_getUTCHours(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_getUTCHours(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSDate_setUTCHours(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_JSDate_setUTCHours(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$JSDate_getUTCMinutes(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_getUTCMinutes(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSDate_setUTCMinutes(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_JSDate_setUTCMinutes(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$JSDate_getUTCSeconds(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_getUTCSeconds(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSDate_setUTCSeconds(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_JSDate_setUTCSeconds(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$JSDate_getUTCMilliseconds(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_getUTCMilliseconds(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSDate_setUTCMilliseconds(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_JSDate_setUTCMilliseconds(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$JSDate_getTimezoneOffset(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_getTimezoneOffset(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$JSDate_toISOString(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_toISOString(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

func _$JSDate_toLocaleDateString(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_toLocaleDateString(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

func _$JSDate_toLocaleTimeString(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_toLocaleTimeString(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

func _$JSDate_toUTCString(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_toUTCString(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

func _$JSDate_valueOf(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSDate_valueOf(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSError_init")
fileprivate func bjs_JSError_init_extern(_ messageWord0: Int32, _ messageWord1: Int32, _ messageWord2: Int32) -> Int32
#else
fileprivate func bjs_JSError_init_extern(_ messageWord0: Int32, _ messageWord1: Int32, _ messageWord2: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSError_init(_ messageWord0: Int32, _ messageWord1: Int32, _ messageWord2: Int32) -> Int32 {
    return bjs_JSError_init_extern(messageWord0, messageWord1, messageWord2)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSError__message_get")
fileprivate func bjs_JSError__message_get_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_JSError__message_get_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSError__message_get(_ self: Int32) -> Int32 {
    return bjs_JSError__message_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSError__name_get")
fileprivate func bjs_JSError__name_get_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_JSError__name_get_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSError__name_get(_ self: Int32) -> Int32 {
    return bjs_JSError__name_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSError__stack_get")
fileprivate func bjs_JSError__stack_get_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_JSError__stack_get_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSError__stack_get(_ self: Int32) -> Int32 {
    return bjs_JSError__stack_get_extern(self)
}

func _$JSError_init(_ message: String) throws(JSException) -> JSObject {
    let ret0 = message.bridgeJSWithLoweredParameter { (messageWord0, messageWord1, messageWord2) in
        let ret = bjs_JSError_init(messageWord0, messageWord1, messageWord2)
        return ret
    }
    let ret = ret0
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$JSError__message_get(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSError__message_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

func _$JSError__name_get(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSError__name_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

func _$JSError__stack_get(_ self: JSObject) throws(JSException) -> JSValue {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSError__stack_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSPromise__resolve_static")
fileprivate func bjs_JSPromise__resolve_static_extern(_ value: Int32) -> Int32
#else
fileprivate func bjs_JSPromise__resolve_static_extern(_ value: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSPromise__resolve_static(_ value: Int32) -> Int32 {
    return bjs_JSPromise__resolve_static_extern(value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSPromise__reject_static")
fileprivate func bjs_JSPromise__reject_static_extern(_ reason: Int32) -> Int32
#else
fileprivate func bjs_JSPromise__reject_static_extern(_ reason: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSPromise__reject_static(_ reason: Int32) -> Int32 {
    return bjs_JSPromise__reject_static_extern(reason)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSPromise__then")
fileprivate func bjs_JSPromise__then_extern(_ self: Int32, _ success: Int32) -> Int32
#else
fileprivate func bjs_JSPromise__then_extern(_ self: Int32, _ success: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSPromise__then(_ self: Int32, _ success: Int32) -> Int32 {
    return bjs_JSPromise__then_extern(self, success)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSPromise__thenEither")
fileprivate func bjs_JSPromise__thenEither_extern(_ self: Int32, _ success: Int32, _ failure: Int32) -> Int32
#else
fileprivate func bjs_JSPromise__thenEither_extern(_ self: Int32, _ success: Int32, _ failure: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSPromise__thenEither(_ self: Int32, _ success: Int32, _ failure: Int32) -> Int32 {
    return bjs_JSPromise__thenEither_extern(self, success, failure)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSPromise__catch")
fileprivate func bjs_JSPromise__catch_extern(_ self: Int32, _ failure: Int32) -> Int32
#else
fileprivate func bjs_JSPromise__catch_extern(_ self: Int32, _ failure: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSPromise__catch(_ self: Int32, _ failure: Int32) -> Int32 {
    return bjs_JSPromise__catch_extern(self, failure)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSPromise__finally")
fileprivate func bjs_JSPromise__finally_extern(_ self: Int32, _ body: Int32) -> Int32
#else
fileprivate func bjs_JSPromise__finally_extern(_ self: Int32, _ body: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSPromise__finally(_ self: Int32, _ body: Int32) -> Int32 {
    return bjs_JSPromise__finally_extern(self, body)
}

func _$JSPromise__resolve(_ value: JSValue) throws(JSException) -> JSPromise {
    let valueValue = value.bridgeJSLowerParameter()
    let ret = bjs_JSPromise__resolve_static(valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSPromise.bridgeJSLiftReturn(ret)
}

func _$JSPromise__reject(_ reason: JSValue) throws(JSException) -> JSPromise {
    let reasonValue = reason.bridgeJSLowerParameter()
    let ret = bjs_JSPromise__reject_static(reasonValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSPromise.bridgeJSLiftReturn(ret)
}

func _$JSPromise__then(_ self: JSObject, _ success: JSObject) throws(JSException) -> JSPromise {
    let successValue = success.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSPromise__then(selfValue, successValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSPromise.bridgeJSLiftReturn(ret)
}

func _$JSPromise__thenEither(_ self: JSObject, _ success: JSObject, _ failure: JSObject) throws(JSException) -> JSPromise {
    let failureValue = failure.bridgeJSLowerParameter()
    let successValue = success.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSPromise__thenEither(selfValue, successValue, failureValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSPromise.bridgeJSLiftReturn(ret)
}

func _$JSPromise__catch(_ self: JSObject, _ failure: JSObject) throws(JSException) -> JSPromise {
    let failureValue = failure.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSPromise__catch(selfValue, failureValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSPromise.bridgeJSLiftReturn(ret)
}

func _$JSPromise__finally(_ self: JSObject, _ body: JSObject) throws(JSException) -> JSPromise {
    let bodyValue = body.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_JSPromise__finally(selfValue, bodyValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSPromise.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSBigInt_asIntN_static")
fileprivate func bjs_JSBigInt_asIntN_static_extern(_ bits: Int32, _ value: Int32) -> Int32
#else
fileprivate func bjs_JSBigInt_asIntN_static_extern(_ bits: Int32, _ value: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSBigInt_asIntN_static(_ bits: Int32, _ value: Int32) -> Int32 {
    return bjs_JSBigInt_asIntN_static_extern(bits, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSBigInt_asUintN_static")
fileprivate func bjs_JSBigInt_asUintN_static_extern(_ bits: Int32, _ value: Int32) -> Int32
#else
fileprivate func bjs_JSBigInt_asUintN_static_extern(_ bits: Int32, _ value: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSBigInt_asUintN_static(_ bits: Int32, _ value: Int32) -> Int32 {
    return bjs_JSBigInt_asUintN_static_extern(bits, value)
}

func _$JSBigInt_asIntN(_ bits: Int, _ value: JSBigInt) throws(JSException) -> JSBigInt {
    let valueValue = value.bridgeJSLowerParameter()
    let bitsValue = bits.bridgeJSLowerParameter()
    let ret = bjs_JSBigInt_asIntN_static(bitsValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSBigInt.bridgeJSLiftReturn(ret)
}

func _$JSBigInt_asUintN(_ bits: Int, _ value: JSBigInt) throws(JSException) -> JSBigInt {
    let valueValue = value.bridgeJSLowerParameter()
    let bitsValue = bits.bridgeJSLowerParameter()
    let ret = bjs_JSBigInt_asUintN_static(bitsValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSBigInt.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSSymbol__for_static")
fileprivate func bjs_JSSymbol__for_static_extern(_ key: Int32) -> Int32
#else
fileprivate func bjs_JSSymbol__for_static_extern(_ key: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSSymbol__for_static(_ key: Int32) -> Int32 {
    return bjs_JSSymbol__for_static_extern(key)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSSymbol__keyFor_static")
fileprivate func bjs_JSSymbol__keyFor_static_extern(_ symbol: Int32) -> Int32
#else
fileprivate func bjs_JSSymbol__keyFor_static_extern(_ symbol: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSSymbol__keyFor_static(_ symbol: Int32) -> Int32 {
    return bjs_JSSymbol__keyFor_static_extern(symbol)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_JSSymbol__description_get")
fileprivate func bjs_JSSymbol__description_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs_JSSymbol__description_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_JSSymbol__description_get(_ self: Int32) -> Void {
    return bjs_JSSymbol__description_get_extern(self)
}

func _$JSSymbol__for(_ key: JSValue) throws(JSException) -> JSSymbol {
    let keyValue = key.bridgeJSLowerParameter()
    let ret = bjs_JSSymbol__for_static(keyValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSSymbol.bridgeJSLiftReturn(ret)
}

func _$JSSymbol__keyFor(_ symbol: JSSymbol) throws(JSException) -> JSValue {
    let symbolValue = symbol.bridgeJSLowerParameter()
    let ret = bjs_JSSymbol__keyFor_static(symbolValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn(ret)
}

func _$JSSymbol__description_get(_ self: JSObject) throws(JSException) -> Optional<String> {
    let selfValue = self.bridgeJSLowerParameter()
    bjs_JSSymbol__description_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Optional<String>.bridgeJSLiftReturnFromSideChannel()
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_arrayConstructor_get")
fileprivate func bjs_arrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_arrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_arrayConstructor_get() -> Int32 {
    return bjs_arrayConstructor_get_extern()
}

func _$arrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_arrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_dateConstructor_get")
fileprivate func bjs_dateConstructor_get_extern() -> Int32
#else
fileprivate func bjs_dateConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_dateConstructor_get() -> Int32 {
    return bjs_dateConstructor_get_extern()
}

func _$dateConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_dateConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_errorConstructor_get")
fileprivate func bjs_errorConstructor_get_extern() -> Int32
#else
fileprivate func bjs_errorConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_errorConstructor_get() -> Int32 {
    return bjs_errorConstructor_get_extern()
}

func _$errorConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_errorConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_promiseConstructor_get")
fileprivate func bjs_promiseConstructor_get_extern() -> Int32
#else
fileprivate func bjs_promiseConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_promiseConstructor_get() -> Int32 {
    return bjs_promiseConstructor_get_extern()
}

func _$promiseConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_promiseConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_int8ArrayConstructor_get")
fileprivate func bjs_int8ArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_int8ArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_int8ArrayConstructor_get() -> Int32 {
    return bjs_int8ArrayConstructor_get_extern()
}

func _$int8ArrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_int8ArrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_uint8ArrayConstructor_get")
fileprivate func bjs_uint8ArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_uint8ArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_uint8ArrayConstructor_get() -> Int32 {
    return bjs_uint8ArrayConstructor_get_extern()
}

func _$uint8ArrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_uint8ArrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_uint8ClampedArrayConstructor_get")
fileprivate func bjs_uint8ClampedArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_uint8ClampedArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_uint8ClampedArrayConstructor_get() -> Int32 {
    return bjs_uint8ClampedArrayConstructor_get_extern()
}

func _$uint8ClampedArrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_uint8ClampedArrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_int16ArrayConstructor_get")
fileprivate func bjs_int16ArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_int16ArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_int16ArrayConstructor_get() -> Int32 {
    return bjs_int16ArrayConstructor_get_extern()
}

func _$int16ArrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_int16ArrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_uint16ArrayConstructor_get")
fileprivate func bjs_uint16ArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_uint16ArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_uint16ArrayConstructor_get() -> Int32 {
    return bjs_uint16ArrayConstructor_get_extern()
}

func _$uint16ArrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_uint16ArrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_int32ArrayConstructor_get")
fileprivate func bjs_int32ArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_int32ArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_int32ArrayConstructor_get() -> Int32 {
    return bjs_int32ArrayConstructor_get_extern()
}

func _$int32ArrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_int32ArrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_uint32ArrayConstructor_get")
fileprivate func bjs_uint32ArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_uint32ArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_uint32ArrayConstructor_get() -> Int32 {
    return bjs_uint32ArrayConstructor_get_extern()
}

func _$uint32ArrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_uint32ArrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_float32ArrayConstructor_get")
fileprivate func bjs_float32ArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_float32ArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_float32ArrayConstructor_get() -> Int32 {
    return bjs_float32ArrayConstructor_get_extern()
}

func _$float32ArrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_float32ArrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_float64ArrayConstructor_get")
fileprivate func bjs_float64ArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_float64ArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_float64ArrayConstructor_get() -> Int32 {
    return bjs_float64ArrayConstructor_get_extern()
}

func _$float64ArrayConstructor_get() throws(JSException) -> JSObject {
    let ret = bjs_float64ArrayConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_symbolConstructor_get")
fileprivate func bjs_symbolConstructor_get_extern() -> Int32
#else
fileprivate func bjs_symbolConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_symbolConstructor_get() -> Int32 {
    return bjs_symbolConstructor_get_extern()
}

func _$symbolConstructor_get() throws(JSException) -> _JSSymbolConstructor {
    let ret = bjs_symbolConstructor_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return _JSSymbolConstructor.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_makeSymbol")
fileprivate func bjs_makeSymbol_extern(_ description: Int32) -> Int32
#else
fileprivate func bjs_makeSymbol_extern(_ description: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_makeSymbol(_ description: Int32) -> Int32 {
    return bjs_makeSymbol_extern(description)
}

func _$makeSymbol(_ description: JSValue) throws(JSException) -> JSSymbol {
    let descriptionValue = description.bridgeJSLowerParameter()
    let ret = bjs_makeSymbol(descriptionValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSSymbol.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_setTimeout")
fileprivate func bjs_setTimeout_extern(_ callback: Int32, _ milliseconds: Float64) -> Int32
#else
fileprivate func bjs_setTimeout_extern(_ callback: Int32, _ milliseconds: Float64) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_setTimeout(_ callback: Int32, _ milliseconds: Float64) -> Int32 {
    return bjs_setTimeout_extern(callback, milliseconds)
}

func _$setTimeout(_ callback: JSObject, _ milliseconds: Double) throws(JSException) -> JSValue {
    let millisecondsValue = milliseconds.bridgeJSLowerParameter()
    let callbackValue = callback.bridgeJSLowerParameter()
    let ret = bjs_setTimeout(callbackValue, millisecondsValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_setInterval")
fileprivate func bjs_setInterval_extern(_ callback: Int32, _ milliseconds: Float64) -> Int32
#else
fileprivate func bjs_setInterval_extern(_ callback: Int32, _ milliseconds: Float64) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_setInterval(_ callback: Int32, _ milliseconds: Float64) -> Int32 {
    return bjs_setInterval_extern(callback, milliseconds)
}

func _$setInterval(_ callback: JSObject, _ milliseconds: Double) throws(JSException) -> JSValue {
    let millisecondsValue = milliseconds.bridgeJSLowerParameter()
    let callbackValue = callback.bridgeJSLowerParameter()
    let ret = bjs_setInterval(callbackValue, millisecondsValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_clearTimeout")
fileprivate func bjs_clearTimeout_extern(_ timer: Int32) -> Void
#else
fileprivate func bjs_clearTimeout_extern(_ timer: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_clearTimeout(_ timer: Int32) -> Void {
    return bjs_clearTimeout_extern(timer)
}

func _$clearTimeout(_ timer: JSValue) throws(JSException) -> Void {
    let timerValue = timer.bridgeJSLowerParameter()
    bjs_clearTimeout(timerValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_clearInterval")
fileprivate func bjs_clearInterval_extern(_ timer: Int32) -> Void
#else
fileprivate func bjs_clearInterval_extern(_ timer: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_clearInterval(_ timer: Int32) -> Void {
    return bjs_clearInterval_extern(timer)
}

func _$clearInterval(_ timer: JSValue) throws(JSException) -> Void {
    let timerValue = timer.bridgeJSLowerParameter()
    bjs_clearInterval(timerValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_describe")
fileprivate func bjs_describe_extern(_ value: Int32) -> Int32
#else
fileprivate func bjs_describe_extern(_ value: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_describe(_ value: Int32) -> Int32 {
    return bjs_describe_extern(value)
}

func _$describe(_ value: JSValue) throws(JSException) -> String {
    let valueValue = value.bridgeJSLowerParameter()
    let ret = bjs_describe(valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_countElements")
fileprivate func bjs_countElements_extern(_ array: Int32) -> Int32
#else
fileprivate func bjs_countElements_extern(_ array: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_countElements(_ array: Int32) -> Int32 {
    return bjs_countElements_extern(array)
}

func _$countElements(_ array: JSArray) throws(JSException) -> Int {
    let arrayValue = array.bridgeJSLowerParameter()
    let ret = bjs_countElements(arrayValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Int.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_makePromiseWithResolvers")
fileprivate func bjs_makePromiseWithResolvers_extern() -> Int32
#else
fileprivate func bjs_makePromiseWithResolvers_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_makePromiseWithResolvers() -> Int32 {
    return bjs_makePromiseWithResolvers_extern()
}

func _$makePromiseWithResolvers() throws(JSException) -> _JSPromiseResolvers {
    let ret = bjs_makePromiseWithResolvers()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return _JSPromiseResolvers.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_getThrowingProperty")
fileprivate func bjs_getThrowingProperty_extern(_ object: Int32, _ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32) -> Int32
#else
fileprivate func bjs_getThrowingProperty_extern(_ object: Int32, _ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_getThrowingProperty(_ object: Int32, _ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32) -> Int32 {
    return bjs_getThrowingProperty_extern(object, nameWord0, nameWord1, nameWord2)
}

func _$getThrowingProperty(_ object: JSObject, _ name: String) throws(JSException) -> JSValue {
    let ret0 = name.bridgeJSWithLoweredParameter { (nameWord0, nameWord1, nameWord2) in
        let objectValue = object.bridgeJSLowerParameter()
        let ret = bjs_getThrowingProperty(objectValue, nameWord0, nameWord1, nameWord2)
        return ret
    }
    let ret = ret0
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_getProperty")
fileprivate func bjs_getProperty_extern(_ object: Int32, _ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32) -> Int32
#else
fileprivate func bjs_getProperty_extern(_ object: Int32, _ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_getProperty(_ object: Int32, _ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32) -> Int32 {
    return bjs_getProperty_extern(object, nameWord0, nameWord1, nameWord2)
}

func _$getProperty(_ object: JSObject, _ name: String) -> JSValue {
    let ret0 = name.bridgeJSWithLoweredParameter { (nameWord0, nameWord1, nameWord2) in
        let objectValue = object.bridgeJSLowerParameter()
        let ret = bjs_getProperty(objectValue, nameWord0, nameWord1, nameWord2)
        return ret
    }
    let ret = ret0
    return JSValue.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_getKeyedProperty")
fileprivate func bjs_getKeyedProperty_extern(_ object: Int32, _ key: Int32) -> Int32
#else
fileprivate func bjs_getKeyedProperty_extern(_ object: Int32, _ key: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_getKeyedProperty(_ object: Int32, _ key: Int32) -> Int32 {
    return bjs_getKeyedProperty_extern(object, key)
}

func _$getKeyedProperty(_ object: JSObject, _ key: JSObject) -> JSValue {
    let keyValue = key.bridgeJSLowerParameter()
    let objectValue = object.bridgeJSLowerParameter()
    let ret = bjs_getKeyedProperty(objectValue, keyValue)
    return JSValue.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_getElement")
fileprivate func bjs_getElement_extern(_ object: Int32, _ index: Int32) -> Int32
#else
fileprivate func bjs_getElement_extern(_ object: Int32, _ index: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_getElement(_ object: Int32, _ index: Int32) -> Int32 {
    return bjs_getElement_extern(object, index)
}

func _$getElement(_ object: JSObject, _ index: Int32) -> JSValue {
    let indexValue = index.bridgeJSLowerParameter()
    let objectValue = object.bridgeJSLowerParameter()
    let ret = bjs_getElement(objectValue, indexValue)
    return JSValue.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_setProperty")
fileprivate func bjs_setProperty_extern(_ object: Int32, _ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32, _ value: Int32) -> Void
#else
fileprivate func bjs_setProperty_extern(_ object: Int32, _ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32, _ value: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_setProperty(_ object: Int32, _ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32, _ value: Int32) -> Void {
    return bjs_setProperty_extern(object, nameWord0, nameWord1, nameWord2, value)
}

func _$setProperty(_ object: JSObject, _ name: String, _ value: JSValue) -> Void {
    name.bridgeJSWithLoweredParameter { (nameWord0, nameWord1, nameWord2) in
        let valueValue = value.bridgeJSLowerParameter()
        let objectValue = object.bridgeJSLowerParameter()
        bjs_setProperty(objectValue, nameWord0, nameWord1, nameWord2, valueValue)
    }
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_setKeyedProperty")
fileprivate func bjs_setKeyedProperty_extern(_ object: Int32, _ key: Int32, _ value: Int32) -> Void
#else
fileprivate func bjs_setKeyedProperty_extern(_ object: Int32, _ key: Int32, _ value: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_setKeyedProperty(_ object: Int32, _ key: Int32, _ value: Int32) -> Void {
    return bjs_setKeyedProperty_extern(object, key, value)
}

func _$setKeyedProperty(_ object: JSObject, _ key: JSObject, _ value: JSValue) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let keyValue = key.bridgeJSLowerParameter()
    let objectValue = object.bridgeJSLowerParameter()
    bjs_setKeyedProperty(objectValue, keyValue, valueValue)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_setElement")
fileprivate func bjs_setElement_extern(_ object: Int32, _ index: Int32, _ value: Int32) -> Void
#else
fileprivate func bjs_setElement_extern(_ object: Int32, _ index: Int32, _ value: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_setElement(_ object: Int32, _ index: Int32, _ value: Int32) -> Void {
    return bjs_setElement_extern(object, index, value)
}

func _$setElement(_ object: JSObject, _ index: Int32, _ value: JSValue) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let indexValue = index.bridgeJSLowerParameter()
    let objectValue = object.bridgeJSLowerParameter()
    bjs_setElement(objectValue, indexValue, valueValue)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_isInstance")
fileprivate func bjs_isInstance_extern(_ object: Int32, _ constructor: Int32) -> Int32
#else
fileprivate func bjs_isInstance_extern(_ object: Int32, _ constructor: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_isInstance(_ object: Int32, _ constructor: Int32) -> Int32 {
    return bjs_isInstance_extern(object, constructor)
}

func _$isInstance(_ object: JSObject, _ constructor: JSObject) -> Bool {
    let constructorValue = constructor.bridgeJSLowerParameter()
    let objectValue = object.bridgeJSLowerParameter()
    let ret = bjs_isInstance(objectValue, constructorValue)
    return Bool.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_strictEquals")
fileprivate func bjs_strictEquals_extern(_ lhs: Int32, _ rhs: Int32) -> Int32
#else
fileprivate func bjs_strictEquals_extern(_ lhs: Int32, _ rhs: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_strictEquals(_ lhs: Int32, _ rhs: Int32) -> Int32 {
    return bjs_strictEquals_extern(lhs, rhs)
}

func _$strictEquals(_ lhs: JSObject, _ rhs: JSObject) -> Bool {
    let rhsValue = rhs.bridgeJSLowerParameter()
    let lhsValue = lhs.bridgeJSLowerParameter()
    let ret = bjs_strictEquals(lhsValue, rhsValue)
    return Bool.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_looseEquals")
fileprivate func bjs_looseEquals_extern(_ lhs: Int32, _ rhs: Int32) -> Int32
#else
fileprivate func bjs_looseEquals_extern(_ lhs: Int32, _ rhs: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_looseEquals(_ lhs: Int32, _ rhs: Int32) -> Int32 {
    return bjs_looseEquals_extern(lhs, rhs)
}

func _$looseEquals(_ lhs: JSObject, _ rhs: JSObject) -> Bool {
    let rhsValue = rhs.bridgeJSLowerParameter()
    let lhsValue = lhs.bridgeJSLowerParameter()
    let ret = bjs_looseEquals(lhsValue, rhsValue)
    return Bool.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_createObject")
fileprivate func bjs_createObject_extern() -> Int32
#else
fileprivate func bjs_createObject_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_createObject() -> Int32 {
    return bjs_createObject_extern()
}

func _$createObject() -> JSUniqueRef {
    let ret = bjs_createObject()
    return JSUniqueRef.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_isObject")
fileprivate func bjs_isObject_extern(_ value: Int32) -> Int32
#else
fileprivate func bjs_isObject_extern(_ value: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_isObject(_ value: Int32) -> Int32 {
    return bjs_isObject_extern(value)
}

func _$isObject(_ value: JSObject) -> Bool {
    let valueValue = value.bridgeJSLowerParameter()
    let ret = bjs_isObject(valueValue)
    return Bool.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_isString")
fileprivate func bjs_isString_extern(_ value: Int32) -> Int32
#else
fileprivate func bjs_isString_extern(_ value: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_isString(_ value: Int32) -> Int32 {
    return bjs_isString_extern(value)
}

func _$isString(_ value: JSObject) -> Bool {
    let valueValue = value.bridgeJSLowerParameter()
    let ret = bjs_isString(valueValue)
    return Bool.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_isNumber")
fileprivate func bjs_isNumber_extern(_ value: Int32) -> Int32
#else
fileprivate func bjs_isNumber_extern(_ value: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_isNumber(_ value: Int32) -> Int32 {
    return bjs_isNumber_extern(value)
}

func _$isNumber(_ value: JSObject) -> Bool {
    let valueValue = value.bridgeJSLowerParameter()
    let ret = bjs_isNumber(valueValue)
    return Bool.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_isSymbol")
fileprivate func bjs_isSymbol_extern(_ value: Int32) -> Int32
#else
fileprivate func bjs_isSymbol_extern(_ value: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_isSymbol(_ value: Int32) -> Int32 {
    return bjs_isSymbol_extern(value)
}

func _$isSymbol(_ value: JSObject) -> Bool {
    let valueValue = value.bridgeJSLowerParameter()
    let ret = bjs_isSymbol(valueValue)
    return Bool.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_isBigInt")
fileprivate func bjs_isBigInt_extern(_ value: Int32) -> Int32
#else
fileprivate func bjs_isBigInt_extern(_ value: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_isBigInt(_ value: Int32) -> Int32 {
    return bjs_isBigInt_extern(value)
}

func _$isBigInt(_ value: JSObject) -> Bool {
    let valueValue = value.bridgeJSLowerParameter()
    let ret = bjs_isBigInt(valueValue)
    return Bool.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_numberOrNaN")
fileprivate func bjs_numberOrNaN_extern(_ value: Int32) -> Float64
#else
fileprivate func bjs_numberOrNaN_extern(_ value: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_numberOrNaN(_ value: Int32) -> Float64 {
    return bjs_numberOrNaN_extern(value)
}

func _$numberOrNaN(_ value: JSObject) -> Double {
    let valueValue = value.bridgeJSLowerParameter()
    let ret = bjs_numberOrNaN(valueValue)
    return Double.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_stringValue")
fileprivate func bjs_stringValue_extern(_ value: Int32) -> Void
#else
fileprivate func bjs_stringValue_extern(_ value: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_stringValue(_ value: Int32) -> Void {
    return bjs_stringValue_extern(value)
}

func _$stringValue(_ value: JSObject) -> Optional<String> {
    let valueValue = value.bridgeJSLowerParameter()
    bjs_stringValue(valueValue)
    return Optional<String>.bridgeJSLiftReturnFromSideChannel()
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_makeNumber")
fileprivate func bjs_makeNumber_extern(_ value: Float64) -> Int32
#else
fileprivate func bjs_makeNumber_extern(_ value: Float64) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_makeNumber(_ value: Float64) -> Int32 {
    return bjs_makeNumber_extern(value)
}

func _$makeNumber(_ value: Double) -> JSObject {
    let valueValue = value.bridgeJSLowerParameter()
    let ret = bjs_makeNumber(valueValue)
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_makeJSString")
fileprivate func bjs_makeJSString_extern(_ stringWord0: Int32, _ stringWord1: Int32, _ stringWord2: Int32) -> Int32
#else
fileprivate func bjs_makeJSString_extern(_ stringWord0: Int32, _ stringWord1: Int32, _ stringWord2: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_makeJSString(_ stringWord0: Int32, _ stringWord1: Int32, _ stringWord2: Int32) -> Int32 {
    return bjs_makeJSString_extern(stringWord0, stringWord1, stringWord2)
}

func _$makeJSString(_ string: String) -> JSObject {
    let ret0 = string.bridgeJSWithLoweredParameter { (stringWord0, stringWord1, stringWord2) in
        let ret = bjs_makeJSString(stringWord0, stringWord1, stringWord2)
        return ret
    }
    let ret = ret0
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_makeSwiftString")
fileprivate func bjs_makeSwiftString_extern(_ string: Int32) -> Int32
#else
fileprivate func bjs_makeSwiftString_extern(_ string: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_makeSwiftString(_ string: Int32) -> Int32 {
    return bjs_makeSwiftString_extern(string)
}

func _$makeSwiftString(_ string: JSObject) -> String {
    let stringValue = string.bridgeJSLowerParameter()
    let ret = bjs_makeSwiftString(stringValue)
    return String.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_makeJSArray")
fileprivate func bjs_makeJSArray_extern() -> Int32
#else
fileprivate func bjs_makeJSArray_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_makeJSArray() -> Int32 {
    return bjs_makeJSArray_extern()
}

func _$makeJSArray(_ values: [JSValue]) -> JSObject {
    let _ = values.bridgeJSLowerParameter()
    let ret = bjs_makeJSArray()
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_makeSwiftArray")
fileprivate func bjs_makeSwiftArray_extern(_ array: Int32) -> Void
#else
fileprivate func bjs_makeSwiftArray_extern(_ array: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_makeSwiftArray(_ array: Int32) -> Void {
    return bjs_makeSwiftArray_extern(array)
}

func _$makeSwiftArray(_ array: JSObject) -> [JSValue] {
    let arrayValue = array.bridgeJSLowerParameter()
    bjs_makeSwiftArray(arrayValue)
    return [JSValue].bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_bigIntFromParts")
fileprivate func bjs_bigIntFromParts_extern(_ lower: Int32, _ upper: Int32, _ isSigned: Int32) -> Int32
#else
fileprivate func bjs_bigIntFromParts_extern(_ lower: Int32, _ upper: Int32, _ isSigned: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_bigIntFromParts(_ lower: Int32, _ upper: Int32, _ isSigned: Int32) -> Int32 {
    return bjs_bigIntFromParts_extern(lower, upper, isSigned)
}

func _$bigIntFromParts(_ lower: UInt32, _ upper: UInt32, _ isSigned: Bool) -> JSBigInt {
    let isSignedValue = isSigned.bridgeJSLowerParameter()
    let upperValue = upper.bridgeJSLowerParameter()
    let lowerValue = lower.bridgeJSLowerParameter()
    let ret = bjs_bigIntFromParts(lowerValue, upperValue, isSignedValue)
    return JSBigInt.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_variadic")
fileprivate func bjs_variadic_extern(_ body: Int32) -> Int32
#else
fileprivate func bjs_variadic_extern(_ body: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_variadic(_ body: Int32) -> Int32 {
    return bjs_variadic_extern(body)
}

func _$variadic(_ body: JSTypedClosure<([JSValue]) -> JSValue>) -> JSObject {
    let bodyFuncRef = body.bridgeJSLowerParameter()
    let ret = bjs_variadic(bodyFuncRef)
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_reportReleasedClosure")
fileprivate func bjs_reportReleasedClosure_extern(_ fileWord0: Int32, _ fileWord1: Int32, _ fileWord2: Int32, _ line: Float64) -> Void
#else
fileprivate func bjs_reportReleasedClosure_extern(_ fileWord0: Int32, _ fileWord1: Int32, _ fileWord2: Int32, _ line: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_reportReleasedClosure(_ fileWord0: Int32, _ fileWord1: Int32, _ fileWord2: Int32, _ line: Float64) -> Void {
    return bjs_reportReleasedClosure_extern(fileWord0, fileWord1, fileWord2, line)
}

func _$reportReleasedClosure(_ file: String, _ line: Double) -> Void {
    file.bridgeJSWithLoweredParameter { (fileWord0, fileWord1, fileWord2) in
        let lineValue = line.bridgeJSLowerParameter()
        bjs_reportReleasedClosure(fileWord0, fileWord1, fileWord2, lineValue)
    }
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSObject_keys_static")
fileprivate func bjs__JSObject_keys_static_extern(_ object: Int32) -> Void
#else
fileprivate func bjs__JSObject_keys_static_extern(_ object: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSObject_keys_static(_ object: Int32) -> Void {
    return bjs__JSObject_keys_static_extern(object)
}

func _$_JSObject_keys(_ object: JSObject) throws(JSException) -> [String] {
    let objectValue = object.bridgeJSLowerParameter()
    bjs__JSObject_keys_static(objectValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return [String].bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSSymbolConstructor_asyncIterator_get")
fileprivate func bjs__JSSymbolConstructor_asyncIterator_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs__JSSymbolConstructor_asyncIterator_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSSymbolConstructor_asyncIterator_get(_ self: Int32) -> Void {
    return bjs__JSSymbolConstructor_asyncIterator_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSSymbolConstructor_hasInstance_get")
fileprivate func bjs__JSSymbolConstructor_hasInstance_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs__JSSymbolConstructor_hasInstance_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSSymbolConstructor_hasInstance_get(_ self: Int32) -> Void {
    return bjs__JSSymbolConstructor_hasInstance_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSSymbolConstructor_isConcatSpreadable_get")
fileprivate func bjs__JSSymbolConstructor_isConcatSpreadable_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs__JSSymbolConstructor_isConcatSpreadable_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSSymbolConstructor_isConcatSpreadable_get(_ self: Int32) -> Void {
    return bjs__JSSymbolConstructor_isConcatSpreadable_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSSymbolConstructor_iterator_get")
fileprivate func bjs__JSSymbolConstructor_iterator_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs__JSSymbolConstructor_iterator_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSSymbolConstructor_iterator_get(_ self: Int32) -> Void {
    return bjs__JSSymbolConstructor_iterator_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSSymbolConstructor_match_get")
fileprivate func bjs__JSSymbolConstructor_match_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs__JSSymbolConstructor_match_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSSymbolConstructor_match_get(_ self: Int32) -> Void {
    return bjs__JSSymbolConstructor_match_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSSymbolConstructor_matchAll_get")
fileprivate func bjs__JSSymbolConstructor_matchAll_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs__JSSymbolConstructor_matchAll_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSSymbolConstructor_matchAll_get(_ self: Int32) -> Void {
    return bjs__JSSymbolConstructor_matchAll_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSSymbolConstructor_replace_get")
fileprivate func bjs__JSSymbolConstructor_replace_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs__JSSymbolConstructor_replace_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSSymbolConstructor_replace_get(_ self: Int32) -> Void {
    return bjs__JSSymbolConstructor_replace_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSSymbolConstructor_search_get")
fileprivate func bjs__JSSymbolConstructor_search_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs__JSSymbolConstructor_search_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSSymbolConstructor_search_get(_ self: Int32) -> Void {
    return bjs__JSSymbolConstructor_search_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSSymbolConstructor_species_get")
fileprivate func bjs__JSSymbolConstructor_species_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs__JSSymbolConstructor_species_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSSymbolConstructor_species_get(_ self: Int32) -> Void {
    return bjs__JSSymbolConstructor_species_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSSymbolConstructor_split_get")
fileprivate func bjs__JSSymbolConstructor_split_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs__JSSymbolConstructor_split_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSSymbolConstructor_split_get(_ self: Int32) -> Void {
    return bjs__JSSymbolConstructor_split_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSSymbolConstructor_toPrimitive_get")
fileprivate func bjs__JSSymbolConstructor_toPrimitive_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs__JSSymbolConstructor_toPrimitive_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSSymbolConstructor_toPrimitive_get(_ self: Int32) -> Void {
    return bjs__JSSymbolConstructor_toPrimitive_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSSymbolConstructor_toStringTag_get")
fileprivate func bjs__JSSymbolConstructor_toStringTag_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs__JSSymbolConstructor_toStringTag_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSSymbolConstructor_toStringTag_get(_ self: Int32) -> Void {
    return bjs__JSSymbolConstructor_toStringTag_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSSymbolConstructor_unscopables_get")
fileprivate func bjs__JSSymbolConstructor_unscopables_get_extern(_ self: Int32) -> Void
#else
fileprivate func bjs__JSSymbolConstructor_unscopables_get_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSSymbolConstructor_unscopables_get(_ self: Int32) -> Void {
    return bjs__JSSymbolConstructor_unscopables_get_extern(self)
}

func _$_JSSymbolConstructor_asyncIterator_get(_ self: JSObject) throws(JSException) -> Optional<JSSymbol> {
    let selfValue = self.bridgeJSLowerParameter()
    bjs__JSSymbolConstructor_asyncIterator_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Optional<JSSymbol>.bridgeJSLiftReturn()
}

func _$_JSSymbolConstructor_hasInstance_get(_ self: JSObject) throws(JSException) -> Optional<JSSymbol> {
    let selfValue = self.bridgeJSLowerParameter()
    bjs__JSSymbolConstructor_hasInstance_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Optional<JSSymbol>.bridgeJSLiftReturn()
}

func _$_JSSymbolConstructor_isConcatSpreadable_get(_ self: JSObject) throws(JSException) -> Optional<JSSymbol> {
    let selfValue = self.bridgeJSLowerParameter()
    bjs__JSSymbolConstructor_isConcatSpreadable_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Optional<JSSymbol>.bridgeJSLiftReturn()
}

func _$_JSSymbolConstructor_iterator_get(_ self: JSObject) throws(JSException) -> Optional<JSSymbol> {
    let selfValue = self.bridgeJSLowerParameter()
    bjs__JSSymbolConstructor_iterator_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Optional<JSSymbol>.bridgeJSLiftReturn()
}

func _$_JSSymbolConstructor_match_get(_ self: JSObject) throws(JSException) -> Optional<JSSymbol> {
    let selfValue = self.bridgeJSLowerParameter()
    bjs__JSSymbolConstructor_match_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Optional<JSSymbol>.bridgeJSLiftReturn()
}

func _$_JSSymbolConstructor_matchAll_get(_ self: JSObject) throws(JSException) -> Optional<JSSymbol> {
    let selfValue = self.bridgeJSLowerParameter()
    bjs__JSSymbolConstructor_matchAll_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Optional<JSSymbol>.bridgeJSLiftReturn()
}

func _$_JSSymbolConstructor_replace_get(_ self: JSObject) throws(JSException) -> Optional<JSSymbol> {
    let selfValue = self.bridgeJSLowerParameter()
    bjs__JSSymbolConstructor_replace_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Optional<JSSymbol>.bridgeJSLiftReturn()
}

func _$_JSSymbolConstructor_search_get(_ self: JSObject) throws(JSException) -> Optional<JSSymbol> {
    let selfValue = self.bridgeJSLowerParameter()
    bjs__JSSymbolConstructor_search_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Optional<JSSymbol>.bridgeJSLiftReturn()
}

func _$_JSSymbolConstructor_species_get(_ self: JSObject) throws(JSException) -> Optional<JSSymbol> {
    let selfValue = self.bridgeJSLowerParameter()
    bjs__JSSymbolConstructor_species_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Optional<JSSymbol>.bridgeJSLiftReturn()
}

func _$_JSSymbolConstructor_split_get(_ self: JSObject) throws(JSException) -> Optional<JSSymbol> {
    let selfValue = self.bridgeJSLowerParameter()
    bjs__JSSymbolConstructor_split_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Optional<JSSymbol>.bridgeJSLiftReturn()
}

func _$_JSSymbolConstructor_toPrimitive_get(_ self: JSObject) throws(JSException) -> Optional<JSSymbol> {
    let selfValue = self.bridgeJSLowerParameter()
    bjs__JSSymbolConstructor_toPrimitive_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Optional<JSSymbol>.bridgeJSLiftReturn()
}

func _$_JSSymbolConstructor_toStringTag_get(_ self: JSObject) throws(JSException) -> Optional<JSSymbol> {
    let selfValue = self.bridgeJSLowerParameter()
    bjs__JSSymbolConstructor_toStringTag_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Optional<JSSymbol>.bridgeJSLiftReturn()
}

func _$_JSSymbolConstructor_unscopables_get(_ self: JSObject) throws(JSException) -> Optional<JSSymbol> {
    let selfValue = self.bridgeJSLowerParameter()
    bjs__JSSymbolConstructor_unscopables_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Optional<JSSymbol>.bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSTypedArray_byteLength_get")
fileprivate func bjs__JSTypedArray_byteLength_get_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs__JSTypedArray_byteLength_get_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSTypedArray_byteLength_get(_ self: Int32) -> Float64 {
    return bjs__JSTypedArray_byteLength_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSTypedArray_length_get")
fileprivate func bjs__JSTypedArray_length_get_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs__JSTypedArray_length_get_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSTypedArray_length_get(_ self: Int32) -> Float64 {
    return bjs__JSTypedArray_length_get_extern(self)
}

func _$_JSTypedArray_byteLength_get(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs__JSTypedArray_byteLength_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$_JSTypedArray_length_get(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs__JSTypedArray_length_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSPromiseResolvers_promise_get")
fileprivate func bjs__JSPromiseResolvers_promise_get_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs__JSPromiseResolvers_promise_get_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSPromiseResolvers_promise_get(_ self: Int32) -> Int32 {
    return bjs__JSPromiseResolvers_promise_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSPromiseResolvers_resolve")
fileprivate func bjs__JSPromiseResolvers_resolve_extern(_ self: Int32, _ value: Int32) -> Void
#else
fileprivate func bjs__JSPromiseResolvers_resolve_extern(_ self: Int32, _ value: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSPromiseResolvers_resolve(_ self: Int32, _ value: Int32) -> Void {
    return bjs__JSPromiseResolvers_resolve_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSPromiseResolvers_reject")
fileprivate func bjs__JSPromiseResolvers_reject_extern(_ self: Int32, _ reason: Int32) -> Void
#else
fileprivate func bjs__JSPromiseResolvers_reject_extern(_ self: Int32, _ reason: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSPromiseResolvers_reject(_ self: Int32, _ reason: Int32) -> Void {
    return bjs__JSPromiseResolvers_reject_extern(self, reason)
}

func _$_JSPromiseResolvers_promise_get(_ self: JSObject) throws(JSException) -> JSPromise {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs__JSPromiseResolvers_promise_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSPromise.bridgeJSLiftReturn(ret)
}

func _$_JSPromiseResolvers_resolve(_ self: JSObject, _ value: JSValue) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs__JSPromiseResolvers_resolve(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$_JSPromiseResolvers_reject(_ self: JSObject, _ reason: JSValue) throws(JSException) -> Void {
    let reasonValue = reason.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs__JSPromiseResolvers_reject(selfValue, reasonValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSReflect_apply_static")
fileprivate func bjs__JSReflect_apply_static_extern(_ function: Int32, _ this: Int32) -> Int32
#else
fileprivate func bjs__JSReflect_apply_static_extern(_ function: Int32, _ this: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSReflect_apply_static(_ function: Int32, _ this: Int32) -> Int32 {
    return bjs__JSReflect_apply_static_extern(function, this)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSReflect_construct_static")
fileprivate func bjs__JSReflect_construct_static_extern(_ constructor: Int32) -> Int32
#else
fileprivate func bjs__JSReflect_construct_static_extern(_ constructor: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSReflect_construct_static(_ constructor: Int32) -> Int32 {
    return bjs__JSReflect_construct_static_extern(constructor)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSReflect_unsafeApply_static")
fileprivate func bjs__JSReflect_unsafeApply_static_extern(_ function: Int32, _ this: Int32) -> Int32
#else
fileprivate func bjs__JSReflect_unsafeApply_static_extern(_ function: Int32, _ this: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSReflect_unsafeApply_static(_ function: Int32, _ this: Int32) -> Int32 {
    return bjs__JSReflect_unsafeApply_static_extern(function, this)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs__JSReflect_unsafeConstruct_static")
fileprivate func bjs__JSReflect_unsafeConstruct_static_extern(_ constructor: Int32) -> Int32
#else
fileprivate func bjs__JSReflect_unsafeConstruct_static_extern(_ constructor: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSReflect_unsafeConstruct_static(_ constructor: Int32) -> Int32 {
    return bjs__JSReflect_unsafeConstruct_static_extern(constructor)
}

func _$_JSReflect_apply(_ function: JSObject, _ this: JSValue, _ arguments: [JSValue]) throws(JSException) -> JSValue {
    let _ = arguments.bridgeJSLowerParameter()
    let thisValue = this.bridgeJSLowerParameter()
    let functionValue = function.bridgeJSLowerParameter()
    let ret = bjs__JSReflect_apply_static(functionValue, thisValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn(ret)
}

func _$_JSReflect_construct(_ constructor: JSObject, _ arguments: [JSValue]) throws(JSException) -> JSObject {
    let _ = arguments.bridgeJSLowerParameter()
    let constructorValue = constructor.bridgeJSLowerParameter()
    let ret = bjs__JSReflect_construct_static(constructorValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$_JSReflect_unsafeApply(_ function: JSObject, _ this: JSValue, _ arguments: [JSValue]) -> JSValue {
    let _ = arguments.bridgeJSLowerParameter()
    let thisValue = this.bridgeJSLowerParameter()
    let functionValue = function.bridgeJSLowerParameter()
    let ret = bjs__JSReflect_unsafeApply_static(functionValue, thisValue)
    return JSValue.bridgeJSLiftReturn(ret)
}

func _$_JSReflect_unsafeConstruct(_ constructor: JSObject, _ arguments: [JSValue]) -> JSObject {
    let _ = arguments.bridgeJSLowerParameter()
    let constructorValue = constructor.bridgeJSLowerParameter()
    let ret = bjs__JSReflect_unsafeConstruct_static(constructorValue)
    return JSObject.bridgeJSLiftReturn(ret)
}