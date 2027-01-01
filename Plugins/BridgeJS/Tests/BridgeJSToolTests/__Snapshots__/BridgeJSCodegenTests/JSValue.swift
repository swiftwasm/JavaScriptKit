extension JSValueFields: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> JSValueFields {
        let optionalValue = Optional<JSObject>.bridgeJSStackPop().map { JSValue(unsafelyWrapping: $0) }
        let value = JSValue(unsafelyWrapping: JSObject.bridgeJSStackPop())
        return JSValueFields(value: value, optionalValue: optionalValue)
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
        self.value.jsObject.bridgeJSStackPush()
        self.optionalValue.bridgeJSStackPush()
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_JSValueFields(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_JSValueFields()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_JSValueFields")
fileprivate func _bjs_struct_lower_JSValueFields_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_JSValueFields_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_JSValueFields(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_JSValueFields_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_JSValueFields")
fileprivate func _bjs_struct_lift_JSValueFields_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_JSValueFields_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_JSValueFields() -> Int32 {
    return _bjs_struct_lift_JSValueFields_extern()
}

@_expose(wasm, "bjs_10TestModule_roundTripJSValue")
@_cdecl("bjs_10TestModule_roundTripJSValue")
public func _bjs_10TestModule_roundTripJSValue(_ value: Int32) -> Int32 {
    #if arch(wasm32)
    let value = JSValue.bridgeJSLiftParameter(value)
    let ret = roundTripJSValue(_: value)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_roundTripOptionalJSValue")
@_cdecl("bjs_10TestModule_roundTripOptionalJSValue")
public func _bjs_10TestModule_roundTripOptionalJSValue(_ valueIsSome: Int32, _ valueValue: Int32) -> Void {
    #if arch(wasm32)
    let value = Optional<JSValue>.bridgeJSLiftParameter(valueIsSome, valueValue)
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
public func _bjs_10TestModule_JSValueHolder_init(_ value: Int32, _ optionalValueIsSome: Int32, _ optionalValueValue: Int32) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let optionalValue = Optional<JSValue>.bridgeJSLiftParameter(optionalValueIsSome, optionalValueValue)
    let value = JSValue.bridgeJSLiftParameter(value)
    let ret = JSValueHolder(value: value, optionalValue: optionalValue)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_JSValueHolder_update")
@_cdecl("bjs_10TestModule_JSValueHolder_update")
public func _bjs_10TestModule_JSValueHolder_update(_ _self: UnsafeMutableRawPointer, _ value: Int32, _ optionalValueIsSome: Int32, _ optionalValueValue: Int32) -> Void {
    #if arch(wasm32)
    let optionalValue = Optional<JSValue>.bridgeJSLiftParameter(optionalValueIsSome, optionalValueValue)
    let value = JSValue.bridgeJSLiftParameter(value)
    let _self = JSValueHolder.bridgeJSLiftParameter(_self)
    _self.update(value: value, optionalValue: optionalValue)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_JSValueHolder_echo")
@_cdecl("bjs_10TestModule_JSValueHolder_echo")
public func _bjs_10TestModule_JSValueHolder_echo(_ _self: UnsafeMutableRawPointer, _ value: Int32) -> Int32 {
    #if arch(wasm32)
    let value = JSValue.bridgeJSLiftParameter(value)
    let _self = JSValueHolder.bridgeJSLiftParameter(_self)
    let ret = _self.echo(value: value)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_JSValueHolder_echoOptional")
@_cdecl("bjs_10TestModule_JSValueHolder_echoOptional")
public func _bjs_10TestModule_JSValueHolder_echoOptional(_ _self: UnsafeMutableRawPointer, _ valueIsSome: Int32, _ valueValue: Int32) -> Void {
    #if arch(wasm32)
    let value = Optional<JSValue>.bridgeJSLiftParameter(valueIsSome, valueValue)
    let _self = JSValueHolder.bridgeJSLiftParameter(_self)
    let ret = _self.echoOptional(_: value)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_JSValueHolder_value_get")
@_cdecl("bjs_10TestModule_JSValueHolder_value_get")
public func _bjs_10TestModule_JSValueHolder_value_get(_ _self: UnsafeMutableRawPointer) -> Int32 {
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
public func _bjs_10TestModule_JSValueHolder_value_set(_ _self: UnsafeMutableRawPointer, _ value: Int32) -> Void {
    #if arch(wasm32)
    let value = JSValue.bridgeJSLiftParameter(value)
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
public func _bjs_10TestModule_JSValueHolder_optionalValue_set(_ _self: UnsafeMutableRawPointer, _ valueIsSome: Int32, _ valueValue: Int32) -> Void {
    #if arch(wasm32)
    let value = Optional<JSValue>.bridgeJSLiftParameter(valueIsSome, valueValue)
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

extension JSValueFields: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = JSValueFields.bridgeJSMakeTypeHandle()
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_jsEchoJSValue")
fileprivate func bjs_jsEchoJSValue_extern(_ value: Int32) -> Int32
#else
fileprivate func bjs_jsEchoJSValue_extern(_ value: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_jsEchoJSValue(_ value: Int32) -> Int32 {
    return bjs_jsEchoJSValue_extern(value)
}

func _$jsEchoJSValue(_ value: JSValue) throws(JSException) -> JSValue {
    let valueValue = value.bridgeJSLowerParameter()
    let ret = bjs_jsEchoJSValue(valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSValue.bridgeJSLiftReturn(ret)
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

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "bjs_TestModule_register_type_handles")
fileprivate func _bjs_TestModule_register_type_handles_extern(_ base: UnsafePointer<Int32>?, _ count: Int32)

@_expose(wasm, "bjs_TestModule_register_type_handles")
public func _bjs_TestModule_register_type_handles() {
    let typeIds: [Int32] = [
        JSValueFields.bridgeJSTypeID,
    ]
    typeIds.withUnsafeBufferPointer { buffer in
        _bjs_TestModule_register_type_handles_extern(buffer.baseAddress, Int32(buffer.count))
    }
}
#endif