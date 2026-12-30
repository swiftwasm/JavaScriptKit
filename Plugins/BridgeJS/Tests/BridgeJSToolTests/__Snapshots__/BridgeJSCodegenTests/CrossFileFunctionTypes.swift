@_expose(wasm, "bjs_10TestModule_standaloneFunction")
@_cdecl("bjs_10TestModule_standaloneFunction")
public func _bjs_10TestModule_standaloneFunction(_ b: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let b = FunctionB.bridgeJSLiftParameter(b)
    let ret = standaloneFunction(b: b)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_FunctionB_init")
@_cdecl("bjs_10TestModule_FunctionB_init")
public func _bjs_10TestModule_FunctionB_init(_ valueBytes: Int32, _ valueLength: Int32) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let value = String.bridgeJSLiftParameter(valueBytes, valueLength)
    let ret = FunctionB(value: value)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_FunctionB_value_get")
@_cdecl("bjs_10TestModule_FunctionB_value_get")
public func _bjs_10TestModule_FunctionB_value_get(_ _self: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let _self = FunctionB.bridgeJSLiftParameter(_self)
    let ret = _self.value
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_FunctionB_value_set")
@_cdecl("bjs_10TestModule_FunctionB_value_set")
public func _bjs_10TestModule_FunctionB_value_set(_ _self: UnsafeMutableRawPointer, _ valueBytes: Int32, _ valueLength: Int32) -> Void {
    #if arch(wasm32)
    let value = String.bridgeJSLiftParameter(valueBytes, valueLength)
    let _self = FunctionB.bridgeJSLiftParameter(_self)
    _self.value = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_FunctionB_deinit")
@_cdecl("bjs_10TestModule_FunctionB_deinit")
public func _bjs_10TestModule_FunctionB_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<FunctionB>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension FunctionB: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_FunctionB_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_FunctionB_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_FunctionB_wrap")
fileprivate func _bjs_FunctionB_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_FunctionB_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_FunctionB_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_FunctionB_wrap_extern(pointer)
}

@_expose(wasm, "bjs_10TestModule_FunctionA_init")
@_cdecl("bjs_10TestModule_FunctionA_init")
public func _bjs_10TestModule_FunctionA_init() -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let ret = FunctionA()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_FunctionA_processB")
@_cdecl("bjs_10TestModule_FunctionA_processB")
public func _bjs_10TestModule_FunctionA_processB(_ _self: UnsafeMutableRawPointer, _ b: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let b = FunctionB.bridgeJSLiftParameter(b)
    let _self = FunctionA.bridgeJSLiftParameter(_self)
    let ret = _self.processB(b: b)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_FunctionA_createB")
@_cdecl("bjs_10TestModule_FunctionA_createB")
public func _bjs_10TestModule_FunctionA_createB(_ _self: UnsafeMutableRawPointer, _ valueBytes: Int32, _ valueLength: Int32) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let value = String.bridgeJSLiftParameter(valueBytes, valueLength)
    let _self = FunctionA.bridgeJSLiftParameter(_self)
    let ret = _self.createB(value: value)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_FunctionA_deinit")
@_cdecl("bjs_10TestModule_FunctionA_deinit")
public func _bjs_10TestModule_FunctionA_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<FunctionA>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension FunctionA: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_FunctionA_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_FunctionA_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_FunctionA_wrap")
fileprivate func _bjs_FunctionA_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_FunctionA_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_FunctionA_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_FunctionA_wrap_extern(pointer)
}