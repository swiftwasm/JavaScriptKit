@_expose(wasm, "bjs_10TestModule_roundTripJSValue")
@_cdecl("bjs_10TestModule_roundTripJSValue")
public func _bjs_10TestModule_roundTripJSValue(_ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    #if arch(wasm32)
    let value = JSValue.bridgeJSLiftParameter(valueKind, valuePayload1, valuePayload2)
    let ret = roundTripJSValue(_: value)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_roundTripOptionalJSValue")
@_cdecl("bjs_10TestModule_roundTripOptionalJSValue")
public func _bjs_10TestModule_roundTripOptionalJSValue(_ valueIsSome: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    #if arch(wasm32)
    let value = Optional<JSValue>.bridgeJSLiftParameter(valueIsSome, valueKind, valuePayload1, valuePayload2)
    let ret = roundTripOptionalJSValue(_: value)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_roundTripJSValueArray")
@_cdecl("bjs_10TestModule_roundTripJSValueArray")
public func _bjs_10TestModule_roundTripJSValueArray() -> Void {
    #if arch(wasm32)
    let values = [JSValue].bridgeJSStackPop()
    let ret = roundTripJSValueArray(_: values)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_roundTripOptionalJSValueArray")
@_cdecl("bjs_10TestModule_roundTripOptionalJSValueArray")
public func _bjs_10TestModule_roundTripOptionalJSValueArray() -> Void {
    #if arch(wasm32)
    let values = Optional<[JSValue]>.bridgeJSLiftParameter()
    let ret = roundTripOptionalJSValueArray(_: values)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_JSValueHolder_init")
@_cdecl("bjs_10TestModule_JSValueHolder_init")
public func _bjs_10TestModule_JSValueHolder_init(_ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64, _ optionalValueIsSome: Int32, _ optionalValueKind: Int32, _ optionalValuePayload1: Int32, _ optionalValuePayload2: Float64) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let optionalValue = Optional<JSValue>.bridgeJSLiftParameter(optionalValueIsSome, optionalValueKind, optionalValuePayload1, optionalValuePayload2)
    let value = JSValue.bridgeJSLiftParameter(valueKind, valuePayload1, valuePayload2)
    let ret = JSValueHolder(value: value, optionalValue: optionalValue)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_JSValueHolder_update")
@_cdecl("bjs_10TestModule_JSValueHolder_update")
public func _bjs_10TestModule_JSValueHolder_update(_ _self: UnsafeMutableRawPointer, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64, _ optionalValueIsSome: Int32, _ optionalValueKind: Int32, _ optionalValuePayload1: Int32, _ optionalValuePayload2: Float64) -> Void {
    #if arch(wasm32)
    let optionalValue = Optional<JSValue>.bridgeJSLiftParameter(optionalValueIsSome, optionalValueKind, optionalValuePayload1, optionalValuePayload2)
    let value = JSValue.bridgeJSLiftParameter(valueKind, valuePayload1, valuePayload2)
    let _self = JSValueHolder.bridgeJSLiftParameter(_self)
    _self.update(value: value, optionalValue: optionalValue)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_JSValueHolder_echo")
@_cdecl("bjs_10TestModule_JSValueHolder_echo")
public func _bjs_10TestModule_JSValueHolder_echo(_ _self: UnsafeMutableRawPointer, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    #if arch(wasm32)
    let value = JSValue.bridgeJSLiftParameter(valueKind, valuePayload1, valuePayload2)
    let _self = JSValueHolder.bridgeJSLiftParameter(_self)
    let ret = _self.echo(value: value)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_JSValueHolder_echoOptional")
@_cdecl("bjs_10TestModule_JSValueHolder_echoOptional")
public func _bjs_10TestModule_JSValueHolder_echoOptional(_ _self: UnsafeMutableRawPointer, _ valueIsSome: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    #if arch(wasm32)
    let value = Optional<JSValue>.bridgeJSLiftParameter(valueIsSome, valueKind, valuePayload1, valuePayload2)
    let _self = JSValueHolder.bridgeJSLiftParameter(_self)
    let ret = _self.echoOptional(_: value)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_JSValueHolder_value_get")
@_cdecl("bjs_10TestModule_JSValueHolder_value_get")
public func _bjs_10TestModule_JSValueHolder_value_get(_ _self: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let _self = JSValueHolder.bridgeJSLiftParameter(_self)
    let ret = _self.value
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_JSValueHolder_value_set")
@_cdecl("bjs_10TestModule_JSValueHolder_value_set")
public func _bjs_10TestModule_JSValueHolder_value_set(_ _self: UnsafeMutableRawPointer, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    #if arch(wasm32)
    let value = JSValue.bridgeJSLiftParameter(valueKind, valuePayload1, valuePayload2)
    let _self = JSValueHolder.bridgeJSLiftParameter(_self)
    _self.value = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_JSValueHolder_optionalValue_get")
@_cdecl("bjs_10TestModule_JSValueHolder_optionalValue_get")
public func _bjs_10TestModule_JSValueHolder_optionalValue_get(_ _self: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let _self = JSValueHolder.bridgeJSLiftParameter(_self)
    let ret = _self.optionalValue
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_JSValueHolder_optionalValue_set")
@_cdecl("bjs_10TestModule_JSValueHolder_optionalValue_set")
public func _bjs_10TestModule_JSValueHolder_optionalValue_set(_ _self: UnsafeMutableRawPointer, _ valueIsSome: Int32, _ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    #if arch(wasm32)
    let value = Optional<JSValue>.bridgeJSLiftParameter(valueIsSome, valueKind, valuePayload1, valuePayload2)
    let _self = JSValueHolder.bridgeJSLiftParameter(_self)
    _self.optionalValue = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_JSValueHolder_deinit")
@_cdecl("bjs_10TestModule_JSValueHolder_deinit")
public func _bjs_10TestModule_JSValueHolder_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<JSValueHolder>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension JSValueHolder: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_JSValueHolder_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_JSValueHolder_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_JSValueHolder_wrap")
fileprivate func _bjs_JSValueHolder_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_JSValueHolder_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_JSValueHolder_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_JSValueHolder_wrap_extern(pointer)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_jsEchoJSValue")
fileprivate func bjs_jsEchoJSValue_extern(_ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void
#else
fileprivate func bjs_jsEchoJSValue_extern(_ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_jsEchoJSValue(_ valueKind: Int32, _ valuePayload1: Int32, _ valuePayload2: Float64) -> Void {
    return bjs_jsEchoJSValue_extern(valueKind, valuePayload1, valuePayload2)
}

func _$jsEchoJSValue(_ value: JSValue) throws(JSException) -> JSValue {
    let (valueKind, valuePayload1, valuePayload2) = value.bridgeJSLowerParameter()
    bjs_jsEchoJSValue(valueKind, valuePayload1, valuePayload2)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_jsEchoJSValueArray")
fileprivate func bjs_jsEchoJSValueArray_extern() -> Void
#else
fileprivate func bjs_jsEchoJSValueArray_extern() -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_jsEchoJSValueArray() -> Void {
    return bjs_jsEchoJSValueArray_extern()
}

func _$jsEchoJSValueArray(_ values: [JSValue]) throws(JSException) -> [JSValue] {
    let _ = values.bridgeJSLowerParameter()
    bjs_jsEchoJSValueArray()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return [JSValue].bridgeJSLiftReturn()
}