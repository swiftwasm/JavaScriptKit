// bridge-js: skip
// swift-format-ignore-file
// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

@_spi(BridgeJS) import JavaScriptKit

#if arch(wasm32)
@_extern(wasm, module: "WASIShim", name: "bjs_logLine")
fileprivate func bjs_logLine_extern(_ lineSpanAddress: Int32, _ lineSpanCount: Int32) -> Void
#else
fileprivate func bjs_logLine_extern(_ lineSpanAddress: Int32, _ lineSpanCount: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_logLine(_ lineSpanAddress: Int32, _ lineSpanCount: Int32) -> Void {
    return bjs_logLine_extern(lineSpanAddress, lineSpanCount)
}

func _$logLine(_ line: Span<UInt8>) throws(JSException) -> Void {
    line.bridgeJSWithLoweredParameter { (lineSpanAddress, lineSpanCount) in
        bjs_logLine(lineSpanAddress, lineSpanCount)
    }
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "WASIShim", name: "bjs_errorLine")
fileprivate func bjs_errorLine_extern(_ lineSpanAddress: Int32, _ lineSpanCount: Int32) -> Void
#else
fileprivate func bjs_errorLine_extern(_ lineSpanAddress: Int32, _ lineSpanCount: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_errorLine(_ lineSpanAddress: Int32, _ lineSpanCount: Int32) -> Void {
    return bjs_errorLine_extern(lineSpanAddress, lineSpanCount)
}

func _$errorLine(_ line: Span<UInt8>) throws(JSException) -> Void {
    line.bridgeJSWithLoweredParameter { (lineSpanAddress, lineSpanCount) in
        bjs_errorLine(lineSpanAddress, lineSpanCount)
    }
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "WASIShim", name: "bjs_HostCrypto_getRandomValues_static")
fileprivate func bjs_HostCrypto_getRandomValues_static_extern(_ bytesSpanAddress: Int32, _ bytesSpanCount: Int32) -> Void
#else
fileprivate func bjs_HostCrypto_getRandomValues_static_extern(_ bytesSpanAddress: Int32, _ bytesSpanCount: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostCrypto_getRandomValues_static(_ bytesSpanAddress: Int32, _ bytesSpanCount: Int32) -> Void {
    return bjs_HostCrypto_getRandomValues_static_extern(bytesSpanAddress, bytesSpanCount)
}

func _$HostCrypto_getRandomValues(_ bytes: consuming MutableSpan<UInt8>) throws(JSException) -> Void {
    bytes.bridgeJSWithLoweredParameter { (bytesSpanAddress, bytesSpanCount) in
        bjs_HostCrypto_getRandomValues_static(bytesSpanAddress, bytesSpanCount)
    }
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "WASIShim", name: "bjs_HostDate_now_static")
fileprivate func bjs_HostDate_now_static_extern() -> Float64
#else
fileprivate func bjs_HostDate_now_static_extern() -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostDate_now_static() -> Float64 {
    return bjs_HostDate_now_static_extern()
}

func _$HostDate_now() throws(JSException) -> Double {
    let ret = bjs_HostDate_now_static()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "WASIShim", name: "bjs_HostPerformance_now_static")
fileprivate func bjs_HostPerformance_now_static_extern() -> Float64
#else
fileprivate func bjs_HostPerformance_now_static_extern() -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostPerformance_now_static() -> Float64 {
    return bjs_HostPerformance_now_static_extern()
}

func _$HostPerformance_now() throws(JSException) -> Double {
    let ret = bjs_HostPerformance_now_static()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "WASIShim", name: "bjs_HostSharedArrayBuffer_init")
fileprivate func bjs_HostSharedArrayBuffer_init_extern(_ length: Int32) -> Int32
#else
fileprivate func bjs_HostSharedArrayBuffer_init_extern(_ length: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostSharedArrayBuffer_init(_ length: Int32) -> Int32 {
    return bjs_HostSharedArrayBuffer_init_extern(length)
}

func _$HostSharedArrayBuffer_init(_ length: Int) throws(JSException) -> JSObject {
    let lengthValue = length.bridgeJSLowerParameter()
    let ret = bjs_HostSharedArrayBuffer_init(lengthValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "WASIShim", name: "bjs_HostInt32Array_init")
fileprivate func bjs_HostInt32Array_init_extern(_ buffer: Int32) -> Int32
#else
fileprivate func bjs_HostInt32Array_init_extern(_ buffer: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostInt32Array_init(_ buffer: Int32) -> Int32 {
    return bjs_HostInt32Array_init_extern(buffer)
}

func _$HostInt32Array_init(_ buffer: HostSharedArrayBuffer) throws(JSException) -> JSObject {
    let bufferValue = buffer.bridgeJSLowerParameter()
    let ret = bjs_HostInt32Array_init(bufferValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "WASIShim", name: "bjs_HostAtomics_wait_static")
fileprivate func bjs_HostAtomics_wait_static_extern(_ array: Int32, _ index: Int32, _ value: Int32, _ timeout: Float64) -> Void
#else
fileprivate func bjs_HostAtomics_wait_static_extern(_ array: Int32, _ index: Int32, _ value: Int32, _ timeout: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HostAtomics_wait_static(_ array: Int32, _ index: Int32, _ value: Int32, _ timeout: Float64) -> Void {
    return bjs_HostAtomics_wait_static_extern(array, index, value, timeout)
}

func _$HostAtomics_wait(_ array: HostInt32Array, _ index: Int, _ value: Int, _ timeout: Double) throws(JSException) -> Void {
    let timeoutValue = timeout.bridgeJSLowerParameter()
    let valueValue = value.bridgeJSLowerParameter()
    let indexValue = index.bridgeJSLowerParameter()
    let arrayValue = array.bridgeJSLowerParameter()
    bjs_HostAtomics_wait_static(arrayValue, indexValue, valueValue, timeoutValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}