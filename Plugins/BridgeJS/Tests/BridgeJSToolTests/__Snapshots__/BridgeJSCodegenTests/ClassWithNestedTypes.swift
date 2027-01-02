extension Account.Role: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension Account.Credentials: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> Account.Credentials {
        let token = String.bridgeJSStackPop()
        return Account.Credentials(token: token)
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
        self.token.bridgeJSStackPush()
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_Account_Credentials(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_Account_Credentials()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_Account_Credentials")
fileprivate func _bjs_struct_lower_Account_Credentials_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_Account_Credentials_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_Account_Credentials(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_Account_Credentials_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_Account_Credentials")
fileprivate func _bjs_struct_lift_Account_Credentials_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_Account_Credentials_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_Account_Credentials() -> Int32 {
    return _bjs_struct_lift_Account_Credentials_extern()
}

@_expose(wasm, "bjs_10TestModule_Account_Credentials_init")
@_cdecl("bjs_10TestModule_Account_Credentials_init")
public func _bjs_10TestModule_Account_Credentials_init(_ tokenBytes: Int32, _ tokenLength: Int32) -> Void {
    #if arch(wasm32)
    let token = String.bridgeJSLiftParameter(tokenBytes, tokenLength)
    let ret = Account.Credentials(token: token)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Account_Credentials_static_maxLength_get")
@_cdecl("bjs_10TestModule_Account_Credentials_static_maxLength_get")
public func _bjs_10TestModule_Account_Credentials_static_maxLength_get() -> Int32 {
    #if arch(wasm32)
    let ret = Account.Credentials.maxLength
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Account_Credentials_static_empty")
@_cdecl("bjs_10TestModule_Account_Credentials_static_empty")
public func _bjs_10TestModule_Account_Credentials_static_empty() -> Void {
    #if arch(wasm32)
    let ret = Account.Credentials.empty()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Account_init")
@_cdecl("bjs_10TestModule_Account_init")
public func _bjs_10TestModule_Account_init(_ nameBytes: Int32, _ nameLength: Int32) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let name = String.bridgeJSLiftParameter(nameBytes, nameLength)
    let ret = Account(name: name)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Account_describe")
@_cdecl("bjs_10TestModule_Account_describe")
public func _bjs_10TestModule_Account_describe(_ _self: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let _self = Account.bridgeJSLiftParameter(_self)
    let ret = _self.describe()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Account_name_get")
@_cdecl("bjs_10TestModule_Account_name_get")
public func _bjs_10TestModule_Account_name_get(_ _self: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let _self = Account.bridgeJSLiftParameter(_self)
    let ret = _self.name
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Account_name_set")
@_cdecl("bjs_10TestModule_Account_name_set")
public func _bjs_10TestModule_Account_name_set(_ _self: UnsafeMutableRawPointer, _ valueBytes: Int32, _ valueLength: Int32) -> Void {
    #if arch(wasm32)
    let value = String.bridgeJSLiftParameter(valueBytes, valueLength)
    let _self = Account.bridgeJSLiftParameter(_self)
    _self.name = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Account_role_get")
@_cdecl("bjs_10TestModule_Account_role_get")
public func _bjs_10TestModule_Account_role_get(_ _self: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let _self = Account.bridgeJSLiftParameter(_self)
    let ret = _self.role
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Account_static_defaultRole_get")
@_cdecl("bjs_10TestModule_Account_static_defaultRole_get")
public func _bjs_10TestModule_Account_static_defaultRole_get() -> Void {
    #if arch(wasm32)
    let ret = Account.defaultRole
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Account_deinit")
@_cdecl("bjs_10TestModule_Account_deinit")
public func _bjs_10TestModule_Account_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<Account>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension Account: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_Account_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_Account_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_Account_wrap")
fileprivate func _bjs_Account_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_Account_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_Account_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_Account_wrap_extern(pointer)
}

extension Account.Credentials: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Account.Credentials.bridgeJSMakeTypeHandle()
}

extension Account.Role: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Account.Role.bridgeJSMakeTypeHandle()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "bjs_TestModule_register_type_handles")
fileprivate func _bjs_TestModule_register_type_handles_extern(_ base: UnsafePointer<Int32>?, _ count: Int32)

@_expose(wasm, "bjs_TestModule_register_type_handles")
public func _bjs_TestModule_register_type_handles() {
    let typeIds: [Int32] = [
        Account.Credentials.bridgeJSTypeID,
        Account.Role.bridgeJSTypeID,
    ]
    typeIds.withUnsafeBufferPointer { buffer in
        _bjs_TestModule_register_type_handles_extern(buffer.baseAddress, Int32(buffer.count))
    }
}
#endif