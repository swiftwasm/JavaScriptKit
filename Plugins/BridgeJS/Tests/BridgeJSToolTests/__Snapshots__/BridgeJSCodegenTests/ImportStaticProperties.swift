#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_ImportStaticProperties_version_get_static")
fileprivate func bjs_ImportStaticProperties_version_get_static_extern() -> Int32
#else
fileprivate func bjs_ImportStaticProperties_version_get_static_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_ImportStaticProperties_version_get_static() -> Int32 {
    return bjs_ImportStaticProperties_version_get_static_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_ImportStaticProperties_shared_get_static")
fileprivate func bjs_ImportStaticProperties_shared_get_static_extern() -> Void
#else
fileprivate func bjs_ImportStaticProperties_shared_get_static_extern() -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_ImportStaticProperties_shared_get_static() -> Void {
    return bjs_ImportStaticProperties_shared_get_static_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_ImportStaticProperties_maxCount_get_static")
fileprivate func bjs_ImportStaticProperties_maxCount_get_static_extern() -> Int32
#else
fileprivate func bjs_ImportStaticProperties_maxCount_get_static_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_ImportStaticProperties_maxCount_get_static() -> Int32 {
    return bjs_ImportStaticProperties_maxCount_get_static_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_ImportStaticProperties_version_set_static")
fileprivate func bjs_ImportStaticProperties_version_set_static_extern(_ newValueWord0: Int32, _ newValueWord1: Int32, _ newValueWord2: Int32) -> Void
#else
fileprivate func bjs_ImportStaticProperties_version_set_static_extern(_ newValueWord0: Int32, _ newValueWord1: Int32, _ newValueWord2: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_ImportStaticProperties_version_set_static(_ newValueWord0: Int32, _ newValueWord1: Int32, _ newValueWord2: Int32) -> Void {
    return bjs_ImportStaticProperties_version_set_static_extern(newValueWord0, newValueWord1, newValueWord2)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_ImportStaticProperties_logLevel_set_static")
fileprivate func bjs_ImportStaticProperties_logLevel_set_static_extern(_ newValue: Int32) -> Void
#else
fileprivate func bjs_ImportStaticProperties_logLevel_set_static_extern(_ newValue: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_ImportStaticProperties_logLevel_set_static(_ newValue: Int32) -> Void {
    return bjs_ImportStaticProperties_logLevel_set_static_extern(newValue)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_ImportStaticProperties_version_get")
fileprivate func bjs_ImportStaticProperties_version_get_extern(_ self: Int32) -> Float64
#else
fileprivate func bjs_ImportStaticProperties_version_get_extern(_ self: Int32) -> Float64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_ImportStaticProperties_version_get(_ self: Int32) -> Float64 {
    return bjs_ImportStaticProperties_version_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_ImportStaticProperties_version_set")
fileprivate func bjs_ImportStaticProperties_version_set_extern(_ self: Int32, _ newValue: Float64) -> Void
#else
fileprivate func bjs_ImportStaticProperties_version_set_extern(_ self: Int32, _ newValue: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_ImportStaticProperties_version_set(_ self: Int32, _ newValue: Float64) -> Void {
    return bjs_ImportStaticProperties_version_set_extern(self, newValue)
}

func _$ImportStaticProperties_version_get() throws(JSException) -> String {
    let ret = bjs_ImportStaticProperties_version_get_static()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

func _$ImportStaticProperties_shared_get() throws(JSException) -> Optional<ImportStaticProperties> {
    bjs_ImportStaticProperties_shared_get_static()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Optional<ImportStaticProperties>.bridgeJSLiftReturn()
}

func _$ImportStaticProperties_maxCount_get() -> Int {
    let ret = bjs_ImportStaticProperties_maxCount_get_static()
    _swift_js_trap_on_exception()
    return Int.bridgeJSLiftReturn(ret)
}

func _$ImportStaticProperties_version_set(_ newValue: String) throws(JSException) -> Void {
    newValue.bridgeJSWithLoweredParameter { (newValueWord0, newValueWord1, newValueWord2) in
        bjs_ImportStaticProperties_version_set_static(newValueWord0, newValueWord1, newValueWord2)
    }
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$ImportStaticProperties_logLevel_set(_ newValue: JSValue) throws(JSException) -> Void {
    let newValueValue = newValue.bridgeJSLowerParameter()
    bjs_ImportStaticProperties_logLevel_set_static(newValueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

func _$ImportStaticProperties_version_get(_ self: JSObject) throws(JSException) -> Double {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_ImportStaticProperties_version_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Double.bridgeJSLiftReturn(ret)
}

func _$ImportStaticProperties_version_set(_ self: JSObject, _ newValue: Double) throws(JSException) -> Void {
    let newValueValue = newValue.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_ImportStaticProperties_version_set(selfValue, newValueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_WellKnownSymbols_iterator_get_static")
fileprivate func bjs_WellKnownSymbols_iterator_get_static_extern() -> Int32
#else
fileprivate func bjs_WellKnownSymbols_iterator_get_static_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_WellKnownSymbols_iterator_get_static() -> Int32 {
    return bjs_WellKnownSymbols_iterator_get_static_extern()
}

func _$WellKnownSymbols_iterator_get() throws(JSException) -> JSObject {
    let ret = bjs_WellKnownSymbols_iterator_get_static()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_StaticUniqueRef_count_get_static")
fileprivate func bjs_StaticUniqueRef_count_get_static_extern() -> Int32
#else
fileprivate func bjs_StaticUniqueRef_count_get_static_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_StaticUniqueRef_count_get_static() -> Int32 {
    return bjs_StaticUniqueRef_count_get_static_extern()
}

func _$StaticUniqueRef_count_get() throws(JSException) -> Int {
    let ret = bjs_StaticUniqueRef_count_get_static()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Int.bridgeJSLiftReturn(ret)
}