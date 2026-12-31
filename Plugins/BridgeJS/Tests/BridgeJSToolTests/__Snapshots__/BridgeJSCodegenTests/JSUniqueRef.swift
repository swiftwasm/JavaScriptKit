#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "invoke_js_callback_TestModule_10TestModules7JSValueV_y")
fileprivate func invoke_js_callback_TestModule_10TestModules7JSValueV_y_extern(_ callback: Int32, _ param0Kind: Int32, _ param0Payload1: Int32, _ param0Payload2: Float64) -> Void
#else
fileprivate func invoke_js_callback_TestModule_10TestModules7JSValueV_y_extern(_ callback: Int32, _ param0Kind: Int32, _ param0Payload1: Int32, _ param0Payload2: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func invoke_js_callback_TestModule_10TestModules7JSValueV_y(_ callback: Int32, _ param0Kind: Int32, _ param0Payload1: Int32, _ param0Payload2: Float64) -> Void {
    return invoke_js_callback_TestModule_10TestModules7JSValueV_y_extern(callback, param0Kind, param0Payload1, param0Payload2)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "make_swift_closure_TestModule_10TestModules7JSValueV_y")
fileprivate func make_swift_closure_TestModule_10TestModules7JSValueV_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32
#else
fileprivate func make_swift_closure_TestModule_10TestModules7JSValueV_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func make_swift_closure_TestModule_10TestModules7JSValueV_y(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    return make_swift_closure_TestModule_10TestModules7JSValueV_y_extern(boxPtr, file, line)
}

private enum _BJS_Closure_10TestModules7JSValueV_y {
    static func bridgeJSLift(_ callbackId: Int32) -> (sending JSValue) -> Void {
        let callback = JSObject.bridgeJSLiftParameter(callbackId)
        return { [callback] param0 in
            #if arch(wasm32)
            let (param0Kind, param0Payload1, param0Payload2) = param0.bridgeJSLowerParameter()
            let callbackValue = callback.bridgeJSLowerParameter()
            invoke_js_callback_TestModule_10TestModules7JSValueV_y(callbackValue, param0Kind, param0Payload1, param0Payload2)
            _swift_js_trap_on_exception()
            #else
            fatalError("Only available on WebAssembly")
            #endif
        }
    }
}

extension JSTypedClosure where Signature == (sending JSValue) -> Void {
    static func sending(fileID: StaticString = #fileID, line: UInt32 = #line, _ body: @escaping (sending JSValue) -> Void) -> Self {
        Self(
            makeClosure: make_swift_closure_TestModule_10TestModules7JSValueV_y,
            body: body,
            fileID: fileID,
            line: line
        )
    }
}

@_expose(wasm, "invoke_swift_closure_TestModule_10TestModules7JSValueV_y")
@_cdecl("invoke_swift_closure_TestModule_10TestModules7JSValueV_y")
public func _invoke_swift_closure_TestModule_10TestModules7JSValueV_y(_ boxPtr: UnsafeMutableRawPointer, _ param0Kind: Int32, _ param0Payload1: Int32, _ param0Payload2: Float64) -> Void {
    #if arch(wasm32)
    let param0 = JSValue.bridgeJSLiftParameter(param0Kind, param0Payload1, param0Payload2)
    let closure = Unmanaged<_BridgeJSTypedClosureBox<(sending JSValue) -> Void>>.fromOpaque(boxPtr).takeUnretainedValue().closure
    closure(param0)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "invoke_js_callback_TestModule_10TestModuley_y")
fileprivate func invoke_js_callback_TestModule_10TestModuley_y_extern(_ callback: Int32) -> Void
#else
fileprivate func invoke_js_callback_TestModule_10TestModuley_y_extern(_ callback: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func invoke_js_callback_TestModule_10TestModuley_y(_ callback: Int32) -> Void {
    return invoke_js_callback_TestModule_10TestModuley_y_extern(callback)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "make_swift_closure_TestModule_10TestModuley_y")
fileprivate func make_swift_closure_TestModule_10TestModuley_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32
#else
fileprivate func make_swift_closure_TestModule_10TestModuley_y_extern(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func make_swift_closure_TestModule_10TestModuley_y(_ boxPtr: UnsafeMutableRawPointer, _ file: UnsafePointer<UInt8>, _ line: UInt32) -> Int32 {
    return make_swift_closure_TestModule_10TestModuley_y_extern(boxPtr, file, line)
}

private enum _BJS_Closure_10TestModuley_y {
    static func bridgeJSLift(_ callbackId: Int32) -> () -> Void {
        let callback = JSObject.bridgeJSLiftParameter(callbackId)
        return { [callback] in
            #if arch(wasm32)
            let callbackValue = callback.bridgeJSLowerParameter()
            invoke_js_callback_TestModule_10TestModuley_y(callbackValue)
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
            makeClosure: make_swift_closure_TestModule_10TestModuley_y,
            body: body,
            fileID: fileID,
            line: line
        )
    }
}

@_expose(wasm, "invoke_swift_closure_TestModule_10TestModuley_y")
@_cdecl("invoke_swift_closure_TestModule_10TestModuley_y")
public func _invoke_swift_closure_TestModule_10TestModuley_y(_ boxPtr: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let closure = Unmanaged<_BridgeJSTypedClosureBox<() -> Void>>.fromOpaque(boxPtr).takeUnretainedValue().closure
    closure()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_exportBorrow")
@_cdecl("bjs_10TestModule_exportBorrow")
public func _bjs_10TestModule_exportBorrow(_ ref: Int32) -> Void {
    #if arch(wasm32)
    let ref = JSUniqueRef.bridgeJSLiftParameter(ref)
    exportBorrow(_: ref)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_exportRoundTrip")
@_cdecl("bjs_10TestModule_exportRoundTrip")
public func _bjs_10TestModule_exportRoundTrip(_ ref: Int32) -> Int32 {
    #if arch(wasm32)
    let ref = JSUniqueRef.bridgeJSLiftParameter(ref)
    let ret = exportRoundTrip(_: ref)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_exportOptionalRoundTrip")
@_cdecl("bjs_10TestModule_exportOptionalRoundTrip")
public func _bjs_10TestModule_exportOptionalRoundTrip(_ refIsSome: Int32, _ refValue: Int32) -> Void {
    #if arch(wasm32)
    let ref = Optional<JSUniqueRef>.bridgeJSLiftParameter(refIsSome, refValue)
    let ret = exportOptionalRoundTrip(_: ref)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_exportThrows")
@_cdecl("bjs_10TestModule_exportThrows")
public func _bjs_10TestModule_exportThrows(_ ref: Int32) -> Int32 {
    #if arch(wasm32)
    let ref = JSUniqueRef.bridgeJSLiftParameter(ref)
    do {
        let ret = try exportThrows(_: ref)
        return ret.bridgeJSLowerReturn()
    } catch let error {
        if let error = error.thrownValue.object {
            withExtendedLifetime(error) {
                _swift_js_throw(Int32(bitPattern: $0.id))
            }
        } else {
            let jsError = JSError(message: error.description)
            withExtendedLifetime(jsError.jsObject) {
                _swift_js_throw(Int32(bitPattern: $0.id))
            }
        }
        return 0
    }
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_UniqueRefOwner_init")
@_cdecl("bjs_10TestModule_UniqueRefOwner_init")
public func _bjs_10TestModule_UniqueRefOwner_init(_ ref: Int32) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let ref = JSUniqueRef.bridgeJSLiftParameter(ref)
    let ret = UniqueRefOwner(_: ref)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_UniqueRefOwner_replace")
@_cdecl("bjs_10TestModule_UniqueRefOwner_replace")
public func _bjs_10TestModule_UniqueRefOwner_replace(_ _self: UnsafeMutableRawPointer, _ refIsSome: Int32, _ refValue: Int32) -> Void {
    #if arch(wasm32)
    let ref = Optional<JSUniqueRef>.bridgeJSLiftParameter(refIsSome, refValue)
    let _self = UniqueRefOwner.bridgeJSLiftParameter(_self)
    let ret = _self.replace(with: ref)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_UniqueRefOwner_deinit")
@_cdecl("bjs_10TestModule_UniqueRefOwner_deinit")
public func _bjs_10TestModule_UniqueRefOwner_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<UniqueRefOwner>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension UniqueRefOwner: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_UniqueRefOwner_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_UniqueRefOwner_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_UniqueRefOwner_wrap")
fileprivate func _bjs_UniqueRefOwner_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_UniqueRefOwner_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_UniqueRefOwner_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_UniqueRefOwner_wrap_extern(pointer)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_importBorrow")
fileprivate func bjs_importBorrow_extern(_ ref: Int32) -> Void
#else
fileprivate func bjs_importBorrow_extern(_ ref: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_importBorrow(_ ref: Int32) -> Void {
    return bjs_importBorrow_extern(ref)
}

func _$importBorrow(_ ref: borrowing JSUniqueRef) throws(JSException) -> Void {
    let refValue = ref.bridgeJSLowerParameter()
    bjs_importBorrow(refValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_importConsume")
fileprivate func bjs_importConsume_extern(_ ref: Int32) -> Void
#else
fileprivate func bjs_importConsume_extern(_ ref: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_importConsume(_ ref: Int32) -> Void {
    return bjs_importConsume_extern(ref)
}

func _$importConsume(_ ref: borrowing JSUniqueRef) throws(JSException) -> Void {
    let refValue = ref.bridgeJSLowerParameter()
    bjs_importConsume(refValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_importReturn")
fileprivate func bjs_importReturn_extern() -> Int32
#else
fileprivate func bjs_importReturn_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_importReturn() -> Int32 {
    return bjs_importReturn_extern()
}

func _$importReturn() throws(JSException) -> JSUniqueRef {
    let ret = bjs_importReturn()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSUniqueRef.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_importOptional")
fileprivate func bjs_importOptional_extern(_ refIsSome: Int32, _ refValue: Int32, _ otherIsSome: Int32, _ otherValue: Int32) -> Void
#else
fileprivate func bjs_importOptional_extern(_ refIsSome: Int32, _ refValue: Int32, _ otherIsSome: Int32, _ otherValue: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_importOptional(_ refIsSome: Int32, _ refValue: Int32, _ otherIsSome: Int32, _ otherValue: Int32) -> Void {
    return bjs_importOptional_extern(refIsSome, refValue, otherIsSome, otherValue)
}

func _$importOptional(_ ref: borrowing Optional<JSUniqueRef>, _ other: borrowing Optional<JSUniqueRef>) throws(JSException) -> Optional<JSUniqueRef> {
    let (otherIsSome, otherValue) = other.bridgeJSLowerParameter()
    let (refIsSome, refValue) = ref.bridgeJSLowerParameter()
    bjs_importOptional(refIsSome, refValue, otherIsSome, otherValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Optional<JSUniqueRef>.bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_importAsync")
fileprivate func bjs_importAsync_extern(_ resolveRef: Int32, _ rejectRef: Int32, _ ref: Int32, _ optionalIsSome: Int32, _ optionalValue: Int32) -> Void
#else
fileprivate func bjs_importAsync_extern(_ resolveRef: Int32, _ rejectRef: Int32, _ ref: Int32, _ optionalIsSome: Int32, _ optionalValue: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_importAsync(_ resolveRef: Int32, _ rejectRef: Int32, _ ref: Int32, _ optionalIsSome: Int32, _ optionalValue: Int32) -> Void {
    return bjs_importAsync_extern(resolveRef, rejectRef, ref, optionalIsSome, optionalValue)
}

func _$importAsync(_ ref: borrowing JSUniqueRef, _ optional: borrowing Optional<JSUniqueRef>) async throws(JSException) -> Void {
    try await _bjs_awaitPromise(makeResolveClosure: {
            JSTypedClosure<() -> Void>($0)
        }, makeRejectClosure: {
            JSTypedClosure<(sending JSValue) -> Void>.sending($0)
        }) { resolveRef, rejectRef in
        let (optionalIsSome, optionalValue) = optional.bridgeJSLowerParameter()
        let refValue = ref.bridgeJSLowerParameter()
        bjs_importAsync(resolveRef, rejectRef, refValue, optionalIsSome, optionalValue)
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_UniqueRefHolder_init")
fileprivate func bjs_UniqueRefHolder_init_extern(_ ref: Int32) -> Int32
#else
fileprivate func bjs_UniqueRefHolder_init_extern(_ ref: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_UniqueRefHolder_init(_ ref: Int32) -> Int32 {
    return bjs_UniqueRefHolder_init_extern(ref)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_UniqueRefHolder_ref_set")
fileprivate func bjs_UniqueRefHolder_ref_set_extern(_ self: Int32, _ newValue: Int32) -> Void
#else
fileprivate func bjs_UniqueRefHolder_ref_set_extern(_ self: Int32, _ newValue: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_UniqueRefHolder_ref_set(_ self: Int32, _ newValue: Int32) -> Void {
    return bjs_UniqueRefHolder_ref_set_extern(self, newValue)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_UniqueRefHolder_exchange")
fileprivate func bjs_UniqueRefHolder_exchange_extern(_ self: Int32, _ ref: Int32) -> Int32
#else
fileprivate func bjs_UniqueRefHolder_exchange_extern(_ self: Int32, _ ref: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_UniqueRefHolder_exchange(_ self: Int32, _ ref: Int32) -> Int32 {
    return bjs_UniqueRefHolder_exchange_extern(self, ref)
}

func _$UniqueRefHolder_init(_ ref: borrowing JSUniqueRef) throws(JSException) -> JSObject {
    let refValue = ref.bridgeJSLowerParameter()
    let ret = bjs_UniqueRefHolder_init(refValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$UniqueRefHolder_ref_set(_ self: JSObject, _ newValue: borrowing JSUniqueRef) throws(JSException) -> Void {
    let newValueValue = newValue.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_UniqueRefHolder_ref_set(selfValue, newValueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$UniqueRefHolder_exchange(_ self: JSObject, _ ref: borrowing JSUniqueRef) throws(JSException) -> JSUniqueRef {
    let refValue = ref.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_UniqueRefHolder_exchange(selfValue, refValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSUniqueRef.bridgeJSLiftReturn(ret)
}