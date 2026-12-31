extension PropertyEnum: _BridgedSwiftCaseEnum {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 {
        return bridgeJSRawValue
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int32) -> PropertyEnum {
        return bridgeJSLiftParameter(value)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int32) -> PropertyEnum {
        return PropertyEnum(bridgeJSRawValue: value)!
    }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Int32 {
        return bridgeJSLowerParameter()
    }

    @_spi(BridgeJS) @usableFromInline init?(bridgeJSRawValue: Int32) {
        switch bridgeJSRawValue {
        case 0:
            self = .value1
        case 1:
            self = .value2
        default:
            return nil
        }
    }

    @_spi(BridgeJS) @usableFromInline var bridgeJSRawValue: Int32 {
        switch self {
        case .value1:
            return 0
        case .value2:
            return 1
        }
    }
}

@_expose(wasm, "bjs_10TestModule_PropertyEnum_static_enumProperty_get")
@_cdecl("bjs_10TestModule_PropertyEnum_static_enumProperty_get")
public func _bjs_10TestModule_PropertyEnum_static_enumProperty_get() -> Void {
    #if arch(wasm32)
    let ret = PropertyEnum.enumProperty
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyEnum_static_enumProperty_set")
@_cdecl("bjs_10TestModule_PropertyEnum_static_enumProperty_set")
public func _bjs_10TestModule_PropertyEnum_static_enumProperty_set(_ valueBytes: Int32, _ valueLength: Int32) -> Void {
    #if arch(wasm32)
    let value = String.bridgeJSLiftParameter(valueBytes, valueLength)
    PropertyEnum.enumProperty = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyEnum_static_enumConstant_get")
@_cdecl("bjs_10TestModule_PropertyEnum_static_enumConstant_get")
public func _bjs_10TestModule_PropertyEnum_static_enumConstant_get() -> Int32 {
    #if arch(wasm32)
    let ret = PropertyEnum.enumConstant
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyEnum_static_computedEnum_get")
@_cdecl("bjs_10TestModule_PropertyEnum_static_computedEnum_get")
public func _bjs_10TestModule_PropertyEnum_static_computedEnum_get() -> Void {
    #if arch(wasm32)
    let ret = PropertyEnum.computedEnum
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyEnum_static_computedEnum_set")
@_cdecl("bjs_10TestModule_PropertyEnum_static_computedEnum_set")
public func _bjs_10TestModule_PropertyEnum_static_computedEnum_set(_ valueBytes: Int32, _ valueLength: Int32) -> Void {
    #if arch(wasm32)
    let value = String.bridgeJSLiftParameter(valueBytes, valueLength)
    PropertyEnum.computedEnum = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyNamespace_static_namespaceProperty_get")
@_cdecl("bjs_10TestModule_PropertyNamespace_static_namespaceProperty_get")
public func _bjs_10TestModule_PropertyNamespace_static_namespaceProperty_get() -> Void {
    #if arch(wasm32)
    let ret = PropertyNamespace.namespaceProperty
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyNamespace_static_namespaceProperty_set")
@_cdecl("bjs_10TestModule_PropertyNamespace_static_namespaceProperty_set")
public func _bjs_10TestModule_PropertyNamespace_static_namespaceProperty_set(_ valueBytes: Int32, _ valueLength: Int32) -> Void {
    #if arch(wasm32)
    let value = String.bridgeJSLiftParameter(valueBytes, valueLength)
    PropertyNamespace.namespaceProperty = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyNamespace_static_namespaceConstant_get")
@_cdecl("bjs_10TestModule_PropertyNamespace_static_namespaceConstant_get")
public func _bjs_10TestModule_PropertyNamespace_static_namespaceConstant_get() -> Void {
    #if arch(wasm32)
    let ret = PropertyNamespace.namespaceConstant
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyNamespace_Nested_static_nestedProperty_get")
@_cdecl("bjs_10TestModule_PropertyNamespace_Nested_static_nestedProperty_get")
public func _bjs_10TestModule_PropertyNamespace_Nested_static_nestedProperty_get() -> Int32 {
    #if arch(wasm32)
    let ret = PropertyNamespace.Nested.nestedProperty
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyNamespace_Nested_static_nestedProperty_set")
@_cdecl("bjs_10TestModule_PropertyNamespace_Nested_static_nestedProperty_set")
public func _bjs_10TestModule_PropertyNamespace_Nested_static_nestedProperty_set(_ value: Int32) -> Void {
    #if arch(wasm32)
    let value = Int.bridgeJSLiftParameter(value)
    PropertyNamespace.Nested.nestedProperty = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyNamespace_Nested_static_nestedConstant_get")
@_cdecl("bjs_10TestModule_PropertyNamespace_Nested_static_nestedConstant_get")
public func _bjs_10TestModule_PropertyNamespace_Nested_static_nestedConstant_get() -> Void {
    #if arch(wasm32)
    let ret = PropertyNamespace.Nested.nestedConstant
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyNamespace_Nested_static_nestedDouble_get")
@_cdecl("bjs_10TestModule_PropertyNamespace_Nested_static_nestedDouble_get")
public func _bjs_10TestModule_PropertyNamespace_Nested_static_nestedDouble_get() -> Float64 {
    #if arch(wasm32)
    let ret = PropertyNamespace.Nested.nestedDouble
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyNamespace_Nested_static_nestedDouble_set")
@_cdecl("bjs_10TestModule_PropertyNamespace_Nested_static_nestedDouble_set")
public func _bjs_10TestModule_PropertyNamespace_Nested_static_nestedDouble_set(_ value: Float64) -> Void {
    #if arch(wasm32)
    let value = Double.bridgeJSLiftParameter(value)
    PropertyNamespace.Nested.nestedDouble = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyClass_init")
@_cdecl("bjs_10TestModule_PropertyClass_init")
public func _bjs_10TestModule_PropertyClass_init() -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let ret = PropertyClass()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyClass_static_staticConstant_get")
@_cdecl("bjs_10TestModule_PropertyClass_static_staticConstant_get")
public func _bjs_10TestModule_PropertyClass_static_staticConstant_get() -> Void {
    #if arch(wasm32)
    let ret = PropertyClass.staticConstant
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyClass_static_staticVariable_get")
@_cdecl("bjs_10TestModule_PropertyClass_static_staticVariable_get")
public func _bjs_10TestModule_PropertyClass_static_staticVariable_get() -> Int32 {
    #if arch(wasm32)
    let ret = PropertyClass.staticVariable
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyClass_static_staticVariable_set")
@_cdecl("bjs_10TestModule_PropertyClass_static_staticVariable_set")
public func _bjs_10TestModule_PropertyClass_static_staticVariable_set(_ value: Int32) -> Void {
    #if arch(wasm32)
    let value = Int.bridgeJSLiftParameter(value)
    PropertyClass.staticVariable = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyClass_static_jsObjectProperty_get")
@_cdecl("bjs_10TestModule_PropertyClass_static_jsObjectProperty_get")
public func _bjs_10TestModule_PropertyClass_static_jsObjectProperty_get() -> Int32 {
    #if arch(wasm32)
    let ret = PropertyClass.jsObjectProperty
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyClass_static_jsObjectProperty_set")
@_cdecl("bjs_10TestModule_PropertyClass_static_jsObjectProperty_set")
public func _bjs_10TestModule_PropertyClass_static_jsObjectProperty_set(_ value: Int32) -> Void {
    #if arch(wasm32)
    let value = JSObject.bridgeJSLiftParameter(value)
    PropertyClass.jsObjectProperty = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyClass_static_classVariable_get")
@_cdecl("bjs_10TestModule_PropertyClass_static_classVariable_get")
public func _bjs_10TestModule_PropertyClass_static_classVariable_get() -> Void {
    #if arch(wasm32)
    let ret = PropertyClass.classVariable
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyClass_static_classVariable_set")
@_cdecl("bjs_10TestModule_PropertyClass_static_classVariable_set")
public func _bjs_10TestModule_PropertyClass_static_classVariable_set(_ valueBytes: Int32, _ valueLength: Int32) -> Void {
    #if arch(wasm32)
    let value = String.bridgeJSLiftParameter(valueBytes, valueLength)
    PropertyClass.classVariable = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyClass_static_computedProperty_get")
@_cdecl("bjs_10TestModule_PropertyClass_static_computedProperty_get")
public func _bjs_10TestModule_PropertyClass_static_computedProperty_get() -> Void {
    #if arch(wasm32)
    let ret = PropertyClass.computedProperty
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyClass_static_computedProperty_set")
@_cdecl("bjs_10TestModule_PropertyClass_static_computedProperty_set")
public func _bjs_10TestModule_PropertyClass_static_computedProperty_set(_ valueBytes: Int32, _ valueLength: Int32) -> Void {
    #if arch(wasm32)
    let value = String.bridgeJSLiftParameter(valueBytes, valueLength)
    PropertyClass.computedProperty = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyClass_static_readOnlyComputed_get")
@_cdecl("bjs_10TestModule_PropertyClass_static_readOnlyComputed_get")
public func _bjs_10TestModule_PropertyClass_static_readOnlyComputed_get() -> Int32 {
    #if arch(wasm32)
    let ret = PropertyClass.readOnlyComputed
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyClass_static_optionalProperty_get")
@_cdecl("bjs_10TestModule_PropertyClass_static_optionalProperty_get")
public func _bjs_10TestModule_PropertyClass_static_optionalProperty_get() -> Void {
    #if arch(wasm32)
    let ret = PropertyClass.optionalProperty
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyClass_static_optionalProperty_set")
@_cdecl("bjs_10TestModule_PropertyClass_static_optionalProperty_set")
public func _bjs_10TestModule_PropertyClass_static_optionalProperty_set(_ valueIsSome: Int32, _ valueBytes: Int32, _ valueLength: Int32) -> Void {
    #if arch(wasm32)
    let value = Optional<String>.bridgeJSLiftParameter(valueIsSome, valueBytes, valueLength)
    PropertyClass.optionalProperty = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PropertyClass_deinit")
@_cdecl("bjs_10TestModule_PropertyClass_deinit")
public func _bjs_10TestModule_PropertyClass_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<PropertyClass>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension PropertyClass: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_PropertyClass_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_PropertyClass_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_PropertyClass_wrap")
fileprivate func _bjs_PropertyClass_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_PropertyClass_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_PropertyClass_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_PropertyClass_wrap_extern(pointer)
}

extension PropertyEnum: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = PropertyEnum.bridgeJSMakeTypeHandle()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "bjs_TestModule_register_type_handles")
fileprivate func _bjs_TestModule_register_type_handles_extern(_ base: UnsafePointer<Int32>?, _ count: Int32)

@_expose(wasm, "bjs_TestModule_register_type_handles")
public func _bjs_TestModule_register_type_handles() {
    let typeIds: [Int32] = [
        PropertyEnum.bridgeJSTypeID,
    ]
    typeIds.withUnsafeBufferPointer { buffer in
        _bjs_TestModule_register_type_handles_extern(buffer.baseAddress, Int32(buffer.count))
    }
}
#endif