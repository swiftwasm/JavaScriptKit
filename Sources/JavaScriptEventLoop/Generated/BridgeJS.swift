// bridge-js: skip
// swift-format-ignore-file
// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

@_spi(BridgeJS) import JavaScriptKit

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "invoke_js_callback_JavaScriptEventLoop_19JavaScriptEventLoopy_y")
fileprivate func invoke_js_callback_JavaScriptEventLoop_19JavaScriptEventLoopy_y_extern(_ callback: Int32) -> Void
#else
fileprivate func invoke_js_callback_JavaScriptEventLoop_19JavaScriptEventLoopy_y_extern(_ callback: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func invoke_js_callback_JavaScriptEventLoop_19JavaScriptEventLoopy_y(_ callback: Int32) -> Void {
    return invoke_js_callback_JavaScriptEventLoop_19JavaScriptEventLoopy_y_extern(callback)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "make_swift_closure_JavaScriptEventLoop_19JavaScriptEventLoopy_y")
fileprivate func make_swift_closure_JavaScriptEventLoop_19JavaScriptEventLoopy_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32
#else
fileprivate func make_swift_closure_JavaScriptEventLoop_19JavaScriptEventLoopy_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func make_swift_closure_JavaScriptEventLoop_19JavaScriptEventLoopy_y(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    return make_swift_closure_JavaScriptEventLoop_19JavaScriptEventLoopy_y_extern(boxPtr, file, line)
}

private enum _BJS_Closure_19JavaScriptEventLoopy_y {
    static func bridgeJSLift(_ callbackId: Int32) -> () -> Void {
        let callback = JSObject.bridgeJSLiftParameter(callbackId)
        return { [callback] in
            #if arch(wasm32)
            let callbackValue = callback.bridgeJSLowerParameter()
            invoke_js_callback_JavaScriptEventLoop_19JavaScriptEventLoopy_y(callbackValue)
            _swift_js_trap_on_exception()
            #else
            fatalError("Only available on WebAssembly")
            #endif
        }
    }
}

extension JSTypedClosure where Signature == () -> Void {
    init(fileID: StaticString = #fileID, line: UInt32 = #line, _ body: @escaping () -> Void) {
        self.init(
            makeClosure: make_swift_closure_JavaScriptEventLoop_19JavaScriptEventLoopy_y,
            body: body,
            fileID: fileID,
            line: line
        )
    }
}

@_expose(wasm, "invoke_swift_closure_JavaScriptEventLoop_19JavaScriptEventLoopy_y")
@_cdecl("invoke_swift_closure_JavaScriptEventLoop_19JavaScriptEventLoopy_y")
public func _invoke_swift_closure_JavaScriptEventLoop_19JavaScriptEventLoopy_y(_ boxPtr: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let closure = Unmanaged<_BridgeJSTypedClosureBox<() -> Void>>.fromOpaque(boxPtr).takeUnretainedValue().closure
    closure()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptEventLoop", name: "bjs_performance_get")
fileprivate func bjs_performance_get_extern() -> Int32
#else
fileprivate func bjs_performance_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_performance_get() -> Int32 {
    return bjs_performance_get_extern()
}

func _$performance_get() throws(JSException) -> _JSPerformance {
    let ret = bjs_performance_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return _JSPerformance.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptEventLoop", name: "bjs_console_get")
fileprivate func bjs_console_get_extern() -> Int32
#else
fileprivate func bjs_console_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_console_get() -> Int32 {
    return bjs_console_get_extern()
}

func _$console_get() throws(JSException) -> _JSConsole {
    let ret = bjs_console_get()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return _JSConsole.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptEventLoop", name: "bjs_scheduleTimeout")
fileprivate func bjs_scheduleTimeout_extern(_ callback: Int32, _ milliseconds: Float64) -> Void
#else
fileprivate func bjs_scheduleTimeout_extern(_ callback: Int32, _ milliseconds: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_scheduleTimeout(_ callback: Int32, _ milliseconds: Float64) -> Void {
    return bjs_scheduleTimeout_extern(callback, milliseconds)
}

func _$scheduleTimeout(_ callback: JSObject, _ milliseconds: Double) throws(JSException) -> Void {
    let millisecondsValue = milliseconds.bridgeJSLowerParameter()
    let callbackValue = callback.bridgeJSLowerParameter()
    bjs_scheduleTimeout(callbackValue, millisecondsValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptEventLoop", name: "bjs_observePromise")
fileprivate func bjs_observePromise_extern(_ promise: Int32, _ callback: Int32) -> Void
#else
fileprivate func bjs_observePromise_extern(_ promise: Int32, _ callback: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_observePromise(_ promise: Int32, _ callback: Int32) -> Void {
    return bjs_observePromise_extern(promise, callback)
}

func _$observePromise(_ promise: JSObject, _ callback: JSObject) throws(JSException) -> Void {
    let callbackValue = callback.bridgeJSLowerParameter()
    let promiseValue = promise.bridgeJSLowerParameter()
    bjs_observePromise(promiseValue, callbackValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptEventLoop", name: "bjs_makeScheduler")
fileprivate func bjs_makeScheduler_extern(_ microtask: Int32, _ resume: Int32) -> Int32
#else
fileprivate func bjs_makeScheduler_extern(_ microtask: Int32, _ resume: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_makeScheduler(_ microtask: Int32, _ resume: Int32) -> Int32 {
    return bjs_makeScheduler_extern(microtask, resume)
}

func _$makeScheduler(_ microtask: JSTypedClosure<() -> Void>, _ resume: JSTypedClosure<() -> Void>) throws(JSException) -> _JSScheduler {
    let resumeFuncRef = resume.bridgeJSLowerParameter()
    let microtaskFuncRef = microtask.bridgeJSLowerParameter()
    let ret = bjs_makeScheduler(microtaskFuncRef, resumeFuncRef)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return _JSScheduler.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptEventLoop", name: "bjs__JSScheduler_enqueueMicrotask")
fileprivate func bjs__JSScheduler_enqueueMicrotask_extern(_ self: Int32) -> Void
#else
fileprivate func bjs__JSScheduler_enqueueMicrotask_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSScheduler_enqueueMicrotask(_ self: Int32) -> Void {
    return bjs__JSScheduler_enqueueMicrotask_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptEventLoop", name: "bjs__JSScheduler_continueJobDrain")
fileprivate func bjs__JSScheduler_continueJobDrain_extern(_ self: Int32) -> Void
#else
fileprivate func bjs__JSScheduler_continueJobDrain_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSScheduler_continueJobDrain(_ self: Int32) -> Void {
    return bjs__JSScheduler_continueJobDrain_extern(self)
}

func _$_JSScheduler_enqueueMicrotask(_ self: JSObject) throws(JSException) -> Void {
    let selfValue = self.bridgeJSLowerParameter()
    bjs__JSScheduler_enqueueMicrotask(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$_JSScheduler_continueJobDrain(_ self: JSObject) throws(JSException) -> Void {
    let selfValue = self.bridgeJSLowerParameter()
    bjs__JSScheduler_continueJobDrain(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptEventLoop", name: "bjs__JSPerformance_now")
fileprivate func bjs__JSPerformance_now_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs__JSPerformance_now_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSPerformance_now(_ self: Int32) -> Float64 {
    return bjs__JSPerformance_now_extern(self)
}

func _$_JSPerformance_now(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs__JSPerformance_now(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptEventLoop", name: "bjs__JSConsole_warn")
fileprivate func bjs__JSConsole_warn_extern(_ self: Int32, _ messageWord0: Int32, _ messageWord1: Int32, _ messageWord2: Int32) -> Void
#else
fileprivate func bjs__JSConsole_warn_extern(_ self: Int32, _ messageWord0: Int32, _ messageWord1: Int32, _ messageWord2: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs__JSConsole_warn(_ self: Int32, _ messageWord0: Int32, _ messageWord1: Int32, _ messageWord2: Int32) -> Void {
    return bjs__JSConsole_warn_extern(self, messageWord0, messageWord1, messageWord2)
}

func _$_JSConsole_warn(_ self: JSObject, _ message: String) throws(JSException) -> Void {
    message.bridgeJSWithLoweredParameter { (messageWord0, messageWord1, messageWord2) in
        let selfValue = self.bridgeJSLowerParameter()
        bjs__JSConsole_warn(selfValue, messageWord0, messageWord1, messageWord2)
    }
    if let error = _swift_js_take_exception() {
        throw error
    }
}