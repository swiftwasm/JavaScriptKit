#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_trappingGlobal_get")
fileprivate func bjs_trappingGlobal_get_extern() -> Int32
#else
fileprivate func bjs_trappingGlobal_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_trappingGlobal_get() -> Int32 {
    return bjs_trappingGlobal_get_extern()
}

func _$trappingGlobal_get() -> Int {
    let ret = bjs_trappingGlobal_get()
    _swift_js_trap_on_exception()
    return Int.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_unwindingGlobal_get")
fileprivate func bjs_unwindingGlobal_get_extern() -> Int32
#else
fileprivate func bjs_unwindingGlobal_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_unwindingGlobal_get() -> Int32 {
    return bjs_unwindingGlobal_get_extern()
}

func _$unwindingGlobal_get() -> Int {
    let ret = bjs_unwindingGlobal_get()
    return Int.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_checked")
fileprivate func bjs_checked_extern(_ valueWord0: Int32, _ valueWord1: Int32, _ valueWord2: Int32) -> Int32
#else
fileprivate func bjs_checked_extern(_ valueWord0: Int32, _ valueWord1: Int32, _ valueWord2: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_checked(_ valueWord0: Int32, _ valueWord1: Int32, _ valueWord2: Int32) -> Int32 {
    return bjs_checked_extern(valueWord0, valueWord1, valueWord2)
}

func _$checked(_ value: String) throws(JSException) -> String {
    let ret0 = value.bridgeJSWithLoweredParameter { (valueWord0, valueWord1, valueWord2) in
        let ret = bjs_checked(valueWord0, valueWord1, valueWord2)
        return ret
    }
    let ret = ret0
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_trapping")
fileprivate func bjs_trapping_extern(_ valueWord0: Int32, _ valueWord1: Int32, _ valueWord2: Int32) -> Int32
#else
fileprivate func bjs_trapping_extern(_ valueWord0: Int32, _ valueWord1: Int32, _ valueWord2: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_trapping(_ valueWord0: Int32, _ valueWord1: Int32, _ valueWord2: Int32) -> Int32 {
    return bjs_trapping_extern(valueWord0, valueWord1, valueWord2)
}

func _$trapping(_ value: String) -> String {
    let ret0 = value.bridgeJSWithLoweredParameter { (valueWord0, valueWord1, valueWord2) in
        let ret = bjs_trapping(valueWord0, valueWord1, valueWord2)
        return ret
    }
    let ret = ret0
    _swift_js_trap_on_exception()
    return String.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_unwinding")
fileprivate func bjs_unwinding_extern(_ valueWord0: Int32, _ valueWord1: Int32, _ valueWord2: Int32) -> Int32
#else
fileprivate func bjs_unwinding_extern(_ valueWord0: Int32, _ valueWord1: Int32, _ valueWord2: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_unwinding(_ valueWord0: Int32, _ valueWord1: Int32, _ valueWord2: Int32) -> Int32 {
    return bjs_unwinding_extern(valueWord0, valueWord1, valueWord2)
}

func _$unwinding(_ value: String) -> String {
    let ret0 = value.bridgeJSWithLoweredParameter { (valueWord0, valueWord1, valueWord2) in
        let ret = bjs_unwinding(valueWord0, valueWord1, valueWord2)
        return ret
    }
    let ret = ret0
    return String.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_unwindingVoid")
fileprivate func bjs_unwindingVoid_extern() -> Void
#else
fileprivate func bjs_unwindingVoid_extern() -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_unwindingVoid() -> Void {
    return bjs_unwindingVoid_extern()
}

func _$unwindingVoid() -> Void {
    bjs_unwindingVoid()
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_Trapping_init")
fileprivate func bjs_Trapping_init_extern(_ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32) -> Int32
#else
fileprivate func bjs_Trapping_init_extern(_ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_Trapping_init(_ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32) -> Int32 {
    return bjs_Trapping_init_extern(nameWord0, nameWord1, nameWord2)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_Trapping_make_static")
fileprivate func bjs_Trapping_make_static_extern() -> Int32
#else
fileprivate func bjs_Trapping_make_static_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_Trapping_make_static() -> Int32 {
    return bjs_Trapping_make_static_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_Trapping_name_get")
fileprivate func bjs_Trapping_name_get_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_Trapping_name_get_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_Trapping_name_get(_ self: Int32) -> Int32 {
    return bjs_Trapping_name_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_Trapping_name_set")
fileprivate func bjs_Trapping_name_set_extern(_ self: Int32, _ newValueWord0: Int32, _ newValueWord1: Int32, _ newValueWord2: Int32) -> Void
#else
fileprivate func bjs_Trapping_name_set_extern(_ self: Int32, _ newValueWord0: Int32, _ newValueWord1: Int32, _ newValueWord2: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_Trapping_name_set(_ self: Int32, _ newValueWord0: Int32, _ newValueWord1: Int32, _ newValueWord2: Int32) -> Void {
    return bjs_Trapping_name_set_extern(self, newValueWord0, newValueWord1, newValueWord2)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_Trapping_call")
fileprivate func bjs_Trapping_call_extern(_ self: Int32) -> Void
#else
fileprivate func bjs_Trapping_call_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_Trapping_call(_ self: Int32) -> Void {
    return bjs_Trapping_call_extern(self)
}

func _$Trapping_init(_ name: String) -> JSObject {
    let ret0 = name.bridgeJSWithLoweredParameter { (nameWord0, nameWord1, nameWord2) in
        let ret = bjs_Trapping_init(nameWord0, nameWord1, nameWord2)
        return ret
    }
    let ret = ret0
    _swift_js_trap_on_exception()
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$Trapping_make() -> Trapping {
    let ret = bjs_Trapping_make_static()
    _swift_js_trap_on_exception()
    return Trapping.bridgeJSLiftReturn(ret)
}

func _$Trapping_name_get(_ self: JSObject) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_Trapping_name_get(selfValue)
    _swift_js_trap_on_exception()
    return String.bridgeJSLiftReturn(ret)
}

func _$Trapping_name_set(_ self: JSObject, _ newValue: String) -> Void {
    newValue.bridgeJSWithLoweredParameter { (newValueWord0, newValueWord1, newValueWord2) in
        let selfValue = self.bridgeJSLowerParameter()
        bjs_Trapping_name_set(selfValue, newValueWord0, newValueWord1, newValueWord2)
    }
    _swift_js_trap_on_exception()
}

func _$Trapping_call(_ self: JSObject, _ values: [Int]) -> [Int] {
    let _ = values.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_Trapping_call(selfValue)
    _swift_js_trap_on_exception()
    return [Int].bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_Unwinding_init")
fileprivate func bjs_Unwinding_init_extern(_ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32) -> Int32
#else
fileprivate func bjs_Unwinding_init_extern(_ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_Unwinding_init(_ nameWord0: Int32, _ nameWord1: Int32, _ nameWord2: Int32) -> Int32 {
    return bjs_Unwinding_init_extern(nameWord0, nameWord1, nameWord2)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_Unwinding_make_static")
fileprivate func bjs_Unwinding_make_static_extern() -> Int32
#else
fileprivate func bjs_Unwinding_make_static_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_Unwinding_make_static() -> Int32 {
    return bjs_Unwinding_make_static_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_Unwinding_name_get")
fileprivate func bjs_Unwinding_name_get_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_Unwinding_name_get_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_Unwinding_name_get(_ self: Int32) -> Int32 {
    return bjs_Unwinding_name_get_extern(self)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_Unwinding_name_set")
fileprivate func bjs_Unwinding_name_set_extern(_ self: Int32, _ newValueWord0: Int32, _ newValueWord1: Int32, _ newValueWord2: Int32) -> Void
#else
fileprivate func bjs_Unwinding_name_set_extern(_ self: Int32, _ newValueWord0: Int32, _ newValueWord1: Int32, _ newValueWord2: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_Unwinding_name_set(_ self: Int32, _ newValueWord0: Int32, _ newValueWord1: Int32, _ newValueWord2: Int32) -> Void {
    return bjs_Unwinding_name_set_extern(self, newValueWord0, newValueWord1, newValueWord2)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_Unwinding_call")
fileprivate func bjs_Unwinding_call_extern(_ self: Int32) -> Void
#else
fileprivate func bjs_Unwinding_call_extern(_ self: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_Unwinding_call(_ self: Int32) -> Void {
    return bjs_Unwinding_call_extern(self)
}

func _$Unwinding_init(_ name: String) -> JSObject {
    let ret0 = name.bridgeJSWithLoweredParameter { (nameWord0, nameWord1, nameWord2) in
        let ret = bjs_Unwinding_init(nameWord0, nameWord1, nameWord2)
        return ret
    }
    let ret = ret0
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$Unwinding_make() -> Unwinding {
    let ret = bjs_Unwinding_make_static()
    return Unwinding.bridgeJSLiftReturn(ret)
}

func _$Unwinding_name_get(_ self: JSObject) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_Unwinding_name_get(selfValue)
    return String.bridgeJSLiftReturn(ret)
}

func _$Unwinding_name_set(_ self: JSObject, _ newValue: String) -> Void {
    newValue.bridgeJSWithLoweredParameter { (newValueWord0, newValueWord1, newValueWord2) in
        let selfValue = self.bridgeJSLowerParameter()
        bjs_Unwinding_name_set(selfValue, newValueWord0, newValueWord1, newValueWord2)
    }
}

func _$Unwinding_call(_ self: JSObject, _ values: [Int]) -> [Int] {
    let _ = values.bridgeJSLowerParameter()
    let selfValue = self.bridgeJSLowerParameter()
    bjs_Unwinding_call(selfValue)
    return [Int].bridgeJSLiftReturn()
}