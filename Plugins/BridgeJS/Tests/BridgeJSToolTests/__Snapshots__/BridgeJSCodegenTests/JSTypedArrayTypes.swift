@_expose(wasm, "bjs_10TestModule_processBytes")
@_cdecl("bjs_10TestModule_processBytes")
public func _bjs_10TestModule_processBytes(_ data: Int32) -> Int32 {
    #if arch(wasm32)
    let data = JSUint8Array.bridgeJSLiftParameter(data)
    let ret = processBytes(_: data)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processFloats")
@_cdecl("bjs_10TestModule_processFloats")
public func _bjs_10TestModule_processFloats(_ data: Int32) -> Int32 {
    #if arch(wasm32)
    let data = JSFloat32Array.bridgeJSLiftParameter(data)
    let ret = processFloats(_: data)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processGenericDoubles")
@_cdecl("bjs_10TestModule_processGenericDoubles")
public func _bjs_10TestModule_processGenericDoubles(_ data: Int32) -> Int32 {
    #if arch(wasm32)
    let data = JSFloat64Array.bridgeJSLiftParameter(data)
    let ret = processGenericDoubles(_: data)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processGenericInts")
@_cdecl("bjs_10TestModule_processGenericInts")
public func _bjs_10TestModule_processGenericInts(_ data: Int32) -> Int32 {
    #if arch(wasm32)
    let data = JSInt32Array.bridgeJSLiftParameter(data)
    let ret = processGenericInts(_: data)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}