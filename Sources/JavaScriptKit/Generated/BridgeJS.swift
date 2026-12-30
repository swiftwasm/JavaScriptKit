// bridge-js: skip
// swift-format-ignore-file
// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_now_static")
fileprivate func bjs_HostDate_now_static_extern() -> Float64
#else
fileprivate func bjs_HostDate_now_static_extern() -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_now_static() -> Float64 {
    return bjs_HostDate_now_static_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getFullYear")
fileprivate func bjs_HostDate_getFullYear_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getFullYear_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getFullYear(_ self: Int32) -> Float64 {
    return bjs_HostDate_getFullYear_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setFullYear")
fileprivate func bjs_HostDate_setFullYear_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setFullYear_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setFullYear(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setFullYear_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getMonth")
fileprivate func bjs_HostDate_getMonth_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getMonth_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getMonth(_ self: Int32) -> Float64 {
    return bjs_HostDate_getMonth_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setMonth")
fileprivate func bjs_HostDate_setMonth_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setMonth_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setMonth(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setMonth_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getDate")
fileprivate func bjs_HostDate_getDate_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getDate_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getDate(_ self: Int32) -> Float64 {
    return bjs_HostDate_getDate_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setDate")
fileprivate func bjs_HostDate_setDate_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setDate_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setDate(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setDate_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getDay")
fileprivate func bjs_HostDate_getDay_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getDay_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getDay(_ self: Int32) -> Float64 {
    return bjs_HostDate_getDay_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getHours")
fileprivate func bjs_HostDate_getHours_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getHours_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getHours(_ self: Int32) -> Float64 {
    return bjs_HostDate_getHours_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setHours")
fileprivate func bjs_HostDate_setHours_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setHours_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setHours(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setHours_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getMinutes")
fileprivate func bjs_HostDate_getMinutes_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getMinutes_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getMinutes(_ self: Int32) -> Float64 {
    return bjs_HostDate_getMinutes_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setMinutes")
fileprivate func bjs_HostDate_setMinutes_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setMinutes_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setMinutes(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setMinutes_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getSeconds")
fileprivate func bjs_HostDate_getSeconds_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getSeconds_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getSeconds(_ self: Int32) -> Float64 {
    return bjs_HostDate_getSeconds_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setSeconds")
fileprivate func bjs_HostDate_setSeconds_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setSeconds_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setSeconds(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setSeconds_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getMilliseconds")
fileprivate func bjs_HostDate_getMilliseconds_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getMilliseconds_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getMilliseconds(_ self: Int32) -> Float64 {
    return bjs_HostDate_getMilliseconds_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setMilliseconds")
fileprivate func bjs_HostDate_setMilliseconds_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setMilliseconds_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setMilliseconds(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setMilliseconds_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getUTCFullYear")
fileprivate func bjs_HostDate_getUTCFullYear_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getUTCFullYear_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getUTCFullYear(_ self: Int32) -> Float64 {
    return bjs_HostDate_getUTCFullYear_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setUTCFullYear")
fileprivate func bjs_HostDate_setUTCFullYear_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setUTCFullYear_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setUTCFullYear(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setUTCFullYear_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getUTCMonth")
fileprivate func bjs_HostDate_getUTCMonth_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getUTCMonth_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getUTCMonth(_ self: Int32) -> Float64 {
    return bjs_HostDate_getUTCMonth_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setUTCMonth")
fileprivate func bjs_HostDate_setUTCMonth_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setUTCMonth_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setUTCMonth(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setUTCMonth_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getUTCDate")
fileprivate func bjs_HostDate_getUTCDate_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getUTCDate_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getUTCDate(_ self: Int32) -> Float64 {
    return bjs_HostDate_getUTCDate_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setUTCDate")
fileprivate func bjs_HostDate_setUTCDate_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setUTCDate_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setUTCDate(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setUTCDate_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getUTCDay")
fileprivate func bjs_HostDate_getUTCDay_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getUTCDay_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getUTCDay(_ self: Int32) -> Float64 {
    return bjs_HostDate_getUTCDay_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getUTCHours")
fileprivate func bjs_HostDate_getUTCHours_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getUTCHours_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getUTCHours(_ self: Int32) -> Float64 {
    return bjs_HostDate_getUTCHours_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setUTCHours")
fileprivate func bjs_HostDate_setUTCHours_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setUTCHours_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setUTCHours(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setUTCHours_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getUTCMinutes")
fileprivate func bjs_HostDate_getUTCMinutes_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getUTCMinutes_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getUTCMinutes(_ self: Int32) -> Float64 {
    return bjs_HostDate_getUTCMinutes_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setUTCMinutes")
fileprivate func bjs_HostDate_setUTCMinutes_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setUTCMinutes_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setUTCMinutes(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setUTCMinutes_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getUTCSeconds")
fileprivate func bjs_HostDate_getUTCSeconds_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getUTCSeconds_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getUTCSeconds(_ self: Int32) -> Float64 {
    return bjs_HostDate_getUTCSeconds_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setUTCSeconds")
fileprivate func bjs_HostDate_setUTCSeconds_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setUTCSeconds_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setUTCSeconds(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setUTCSeconds_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getUTCMilliseconds")
fileprivate func bjs_HostDate_getUTCMilliseconds_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getUTCMilliseconds_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getUTCMilliseconds(_ self: Int32) -> Float64 {
    return bjs_HostDate_getUTCMilliseconds_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_setUTCMilliseconds")
fileprivate func bjs_HostDate_setUTCMilliseconds_extern(_ self: Int32, _ value: Float64) -> Void
#else
fileprivate func bjs_HostDate_setUTCMilliseconds_extern(_ self: Int32, _ value: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_setUTCMilliseconds(_ self: Int32, _ value: Float64) -> Void {
    return bjs_HostDate_setUTCMilliseconds_extern(self, value)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_getTimezoneOffset")
fileprivate func bjs_HostDate_getTimezoneOffset_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_getTimezoneOffset_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_getTimezoneOffset(_ self: Int32) -> Float64 {
    return bjs_HostDate_getTimezoneOffset_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_toISOString")
fileprivate func bjs_HostDate_toISOString_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_HostDate_toISOString_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_toISOString(_ self: Int32) -> Int32 {
    return bjs_HostDate_toISOString_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_toLocaleDateString")
fileprivate func bjs_HostDate_toLocaleDateString_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_HostDate_toLocaleDateString_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_toLocaleDateString(_ self: Int32) -> Int32 {
    return bjs_HostDate_toLocaleDateString_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_toLocaleTimeString")
fileprivate func bjs_HostDate_toLocaleTimeString_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_HostDate_toLocaleTimeString_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_toLocaleTimeString(_ self: Int32) -> Int32 {
    return bjs_HostDate_toLocaleTimeString_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_toUTCString")
fileprivate func bjs_HostDate_toUTCString_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_HostDate_toUTCString_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_toUTCString(_ self: Int32) -> Int32 {
    return bjs_HostDate_toUTCString_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostDate_valueOf")
fileprivate func bjs_HostDate_valueOf_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostDate_valueOf_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_valueOf(_ self: Int32) -> Float64 {
    return bjs_HostDate_valueOf_extern(self)
}

func _$HostDate_now() throws(JSException) -> Double {
    let ret = bjs_HostDate_now_static()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_getFullYear(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getFullYear(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setFullYear(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setFullYear(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getMonth(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getMonth(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setMonth(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setMonth(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getDate(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getDate(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setDate(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setDate(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getDay(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getDay(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_getHours(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getHours(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setHours(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setHours(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getMinutes(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getMinutes(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setMinutes(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setMinutes(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getSeconds(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getSeconds(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setSeconds(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setSeconds(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getMilliseconds(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getMilliseconds(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setMilliseconds(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setMilliseconds(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getUTCFullYear(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getUTCFullYear(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setUTCFullYear(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setUTCFullYear(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getUTCMonth(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getUTCMonth(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setUTCMonth(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setUTCMonth(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getUTCDate(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getUTCDate(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setUTCDate(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setUTCDate(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getUTCDay(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getUTCDay(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_getUTCHours(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getUTCHours(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setUTCHours(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setUTCHours(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getUTCMinutes(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getUTCMinutes(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setUTCMinutes(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setUTCMinutes(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getUTCSeconds(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getUTCSeconds(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setUTCSeconds(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setUTCSeconds(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getUTCMilliseconds(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getUTCMilliseconds(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_setUTCMilliseconds(_ self: JSObject, _ value: Double) throws(JSException) -> Void {
    let valueValue = value.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_HostDate_setUTCMilliseconds(selfValue, valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$HostDate_getTimezoneOffset(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_getTimezoneOffset(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostDate_toISOString(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_toISOString(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

func _$HostDate_toLocaleDateString(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_toLocaleDateString(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

func _$HostDate_toLocaleTimeString(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_toLocaleTimeString(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

func _$HostDate_toUTCString(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_toUTCString(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

func _$HostDate_valueOf(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostDate_valueOf(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostArray_length_get")
fileprivate func bjs_HostArray_length_get_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostArray_length_get_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostArray_length_get(_ self: Int32) -> Float64 {
    return bjs_HostArray_length_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostArray_filter")
fileprivate func bjs_HostArray_filter_extern(_ self: Int32, _ callback: Int32) -> Int32
#else
fileprivate func bjs_HostArray_filter_extern(_ self: Int32, _ callback: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostArray_filter(_ self: Int32, _ callback: Int32) -> Int32 {
    return bjs_HostArray_filter_extern(self, callback)
}

func _$HostArray_length_get(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostArray_length_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostArray_filter(_ self: JSObject, _ callback: JSObject) throws(JSException) -> JSObject {
    let callbackValue = callback.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostArray_filter(selfValue, callbackValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostTypedArray_byteLength_get")
fileprivate func bjs_HostTypedArray_byteLength_get_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostTypedArray_byteLength_get_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostTypedArray_byteLength_get(_ self: Int32) -> Float64 {
    return bjs_HostTypedArray_byteLength_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostTypedArray_length_get")
fileprivate func bjs_HostTypedArray_length_get_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_HostTypedArray_length_get_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostTypedArray_length_get(_ self: Int32) -> Float64 {
    return bjs_HostTypedArray_length_get_extern(self)
}

func _$HostTypedArray_byteLength_get(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostTypedArray_byteLength_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$HostTypedArray_length_get(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostTypedArray_length_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostError_message_get")
fileprivate func bjs_HostError_message_get_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_HostError_message_get_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostError_message_get(_ self: Int32) -> Int32 {
    return bjs_HostError_message_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostError_name_get")
fileprivate func bjs_HostError_name_get_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_HostError_name_get_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostError_name_get(_ self: Int32) -> Int32 {
    return bjs_HostError_name_get_extern(self)
}

func _$HostError_message_get(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostError_message_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

func _$HostError_name_get(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostError_name_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostPromise_then")
fileprivate func bjs_HostPromise_then_extern(_ self: Int32, _ success: Int32) -> Int32
#else
fileprivate func bjs_HostPromise_then_extern(_ self: Int32, _ success: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostPromise_then(_ self: Int32, _ success: Int32) -> Int32 {
    return bjs_HostPromise_then_extern(self, success)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostPromise_thenEither")
fileprivate func bjs_HostPromise_thenEither_extern(_ self: Int32, _ success: Int32, _ failure: Int32) -> Int32
#else
fileprivate func bjs_HostPromise_thenEither_extern(_ self: Int32, _ success: Int32, _ failure: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostPromise_thenEither(_ self: Int32, _ success: Int32, _ failure: Int32) -> Int32 {
    return bjs_HostPromise_thenEither_extern(self, success, failure)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostPromise_onFailure")
fileprivate func bjs_HostPromise_onFailure_extern(_ self: Int32, _ failure: Int32) -> Int32
#else
fileprivate func bjs_HostPromise_onFailure_extern(_ self: Int32, _ failure: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostPromise_onFailure(_ self: Int32, _ failure: Int32) -> Int32 {
    return bjs_HostPromise_onFailure_extern(self, failure)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptKit", name: "bjs_HostPromise_finally")
fileprivate func bjs_HostPromise_finally_extern(_ self: Int32, _ body: Int32) -> Int32
#else
fileprivate func bjs_HostPromise_finally_extern(_ self: Int32, _ body: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostPromise_finally(_ self: Int32, _ body: Int32) -> Int32 {
    return bjs_HostPromise_finally_extern(self, body)
}

func _$HostPromise_then(_ self: JSObject, _ success: JSObject) throws(JSException) -> JSObject {
    let successValue = success.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostPromise_then(selfValue, successValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$HostPromise_thenEither(_ self: JSObject, _ success: JSObject, _ failure: JSObject) throws(JSException) -> JSObject {
    let failureValue = failure.bridgeJSLowerParameter()
    let successValue = success.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostPromise_thenEither(selfValue, successValue, failureValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$HostPromise_onFailure(_ self: JSObject, _ failure: JSObject) throws(JSException) -> JSObject {
    let failureValue = failure.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostPromise_onFailure(selfValue, failureValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$HostPromise_finally(_ self: JSObject, _ body: JSObject) throws(JSException) -> JSObject {
    let bodyValue = body.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_HostPromise_finally(selfValue, bodyValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}