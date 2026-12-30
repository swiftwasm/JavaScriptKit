@_expose(wasm, "bjs_10TestModule_checkString")
@_cdecl("bjs_10TestModule_checkString")
public func _bjs_10TestModule_checkString() -> Void {
    #if arch(wasm32)
    let ret = checkString()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_checkString")
fileprivate func bjs_checkString_extern() -> Int32
#else
fileprivate func bjs_checkString_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_checkString() -> Int32 {
    return bjs_checkString_extern()
}

func _$checkString() throws(JSException) -> String {
    let ret = bjs_checkString()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}