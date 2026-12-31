// bridge-js: skip
// swift-format-ignore-file
// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

@_spi(BridgeJS) import JavaScriptKit

extension GlobalNetworking.API.CallMethod: _BridgedSwiftCaseEnum {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 {
        return bridgeJSRawValue
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int32) -> GlobalNetworking.API.CallMethod {
        return bridgeJSLiftParameter(value)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int32) -> GlobalNetworking.API.CallMethod {
        return GlobalNetworking.API.CallMethod(bridgeJSRawValue: value)!
    }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Int32 {
        return bridgeJSLowerParameter()
    }

    @_spi(BridgeJS) @usableFromInline init?(bridgeJSRawValue: Int32) {
        switch bridgeJSRawValue {
        case 0:
            self = .get
        case 1:
            self = .post
        case 2:
            self = .put
        case 3:
            self = .delete
        default:
            return nil
        }
    }

    @_spi(BridgeJS) @usableFromInline var bridgeJSRawValue: Int32 {
        switch self {
        case .get:
            return 0
        case .post:
            return 1
        case .put:
            return 2
        case .delete:
            return 3
        }
    }
}

extension GlobalConfiguration.PublicLogLevel: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension GlobalConfiguration.AvailablePort: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension Internal.SupportedServerMethod: _BridgedSwiftCaseEnum {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 {
        return bridgeJSRawValue
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int32) -> Internal.SupportedServerMethod {
        return bridgeJSLiftParameter(value)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int32) -> Internal.SupportedServerMethod {
        return Internal.SupportedServerMethod(bridgeJSRawValue: value)!
    }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Int32 {
        return bridgeJSLowerParameter()
    }

    @_spi(BridgeJS) @usableFromInline init?(bridgeJSRawValue: Int32) {
        switch bridgeJSRawValue {
        case 0:
            self = .get
        case 1:
            self = .post
        default:
            return nil
        }
    }

    @_spi(BridgeJS) @usableFromInline var bridgeJSRawValue: Int32 {
        switch self {
        case .get:
            return 0
        case .post:
            return 1
        }
    }
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_static_namespaceProperty_get")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_static_namespaceProperty_get")
public func _bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_static_namespaceProperty_get() -> Void {
    #if arch(wasm32)
    let ret = GlobalStaticPropertyNamespace.namespaceProperty
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_static_namespaceProperty_set")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_static_namespaceProperty_set")
public func _bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_static_namespaceProperty_set(_ valueBytes: Int32, _ valueLength: Int32) -> Void {
    #if arch(wasm32)
    let value = String.bridgeJSLiftParameter(valueBytes, valueLength)
    GlobalStaticPropertyNamespace.namespaceProperty = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_static_namespaceConstant_get")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_static_namespaceConstant_get")
public func _bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_static_namespaceConstant_get() -> Void {
    #if arch(wasm32)
    let ret = GlobalStaticPropertyNamespace.namespaceConstant
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_NestedProperties_static_nestedProperty_get")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_NestedProperties_static_nestedProperty_get")
public func _bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_NestedProperties_static_nestedProperty_get() -> Int32 {
    #if arch(wasm32)
    let ret = GlobalStaticPropertyNamespace.NestedProperties.nestedProperty
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_NestedProperties_static_nestedProperty_set")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_NestedProperties_static_nestedProperty_set")
public func _bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_NestedProperties_static_nestedProperty_set(_ value: Int32) -> Void {
    #if arch(wasm32)
    let value = Int.bridgeJSLiftParameter(value)
    GlobalStaticPropertyNamespace.NestedProperties.nestedProperty = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_NestedProperties_static_nestedConstant_get")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_NestedProperties_static_nestedConstant_get")
public func _bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_NestedProperties_static_nestedConstant_get() -> Void {
    #if arch(wasm32)
    let ret = GlobalStaticPropertyNamespace.NestedProperties.nestedConstant
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_NestedProperties_static_nestedDouble_get")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_NestedProperties_static_nestedDouble_get")
public func _bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_NestedProperties_static_nestedDouble_get() -> Float64 {
    #if arch(wasm32)
    let ret = GlobalStaticPropertyNamespace.NestedProperties.nestedDouble
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_NestedProperties_static_nestedDouble_set")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_NestedProperties_static_nestedDouble_set")
public func _bjs_19BridgeJSGlobalTests_GlobalStaticPropertyNamespace_NestedProperties_static_nestedDouble_set(_ value: Float64) -> Void {
    #if arch(wasm32)
    let value = Double.bridgeJSLiftParameter(value)
    GlobalStaticPropertyNamespace.NestedProperties.nestedDouble = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalNetworking_API_TestHTTPServer_init")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalNetworking_API_TestHTTPServer_init")
public func _bjs_19BridgeJSGlobalTests_GlobalNetworking_API_TestHTTPServer_init() -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let ret = GlobalNetworking.API.TestHTTPServer()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalNetworking_API_TestHTTPServer_call")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalNetworking_API_TestHTTPServer_call")
public func _bjs_19BridgeJSGlobalTests_GlobalNetworking_API_TestHTTPServer_call(_ _self: UnsafeMutableRawPointer, _ method: Int32) -> Void {
    #if arch(wasm32)
    let method = GlobalNetworking.API.CallMethod.bridgeJSLiftParameter(method)
    let _self = GlobalNetworking.API.TestHTTPServer.bridgeJSLiftParameter(_self)
    _self.call(_: method)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalNetworking_API_TestHTTPServer_deinit")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalNetworking_API_TestHTTPServer_deinit")
public func _bjs_19BridgeJSGlobalTests_GlobalNetworking_API_TestHTTPServer_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<GlobalNetworking.API.TestHTTPServer>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension GlobalNetworking.API.TestHTTPServer: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_GlobalNetworking_API_TestHTTPServer_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_GlobalNetworking_API_TestHTTPServer_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "BridgeJSGlobalTests", name: "bjs_GlobalNetworking_API_TestHTTPServer_wrap")
fileprivate func _bjs_GlobalNetworking_API_TestHTTPServer_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_GlobalNetworking_API_TestHTTPServer_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_GlobalNetworking_API_TestHTTPServer_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_GlobalNetworking_API_TestHTTPServer_wrap_extern(pointer)
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalNetworking_APIV2_Internal_TestInternalServer_init")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalNetworking_APIV2_Internal_TestInternalServer_init")
public func _bjs_19BridgeJSGlobalTests_GlobalNetworking_APIV2_Internal_TestInternalServer_init() -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let ret = Internal.TestInternalServer()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalNetworking_APIV2_Internal_TestInternalServer_call")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalNetworking_APIV2_Internal_TestInternalServer_call")
public func _bjs_19BridgeJSGlobalTests_GlobalNetworking_APIV2_Internal_TestInternalServer_call(_ _self: UnsafeMutableRawPointer, _ method: Int32) -> Void {
    #if arch(wasm32)
    let method = Internal.SupportedServerMethod.bridgeJSLiftParameter(method)
    let _self = Internal.TestInternalServer.bridgeJSLiftParameter(_self)
    _self.call(_: method)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalNetworking_APIV2_Internal_TestInternalServer_deinit")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalNetworking_APIV2_Internal_TestInternalServer_deinit")
public func _bjs_19BridgeJSGlobalTests_GlobalNetworking_APIV2_Internal_TestInternalServer_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<Internal.TestInternalServer>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension Internal.TestInternalServer: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_GlobalNetworking_APIV2_Internal_TestInternalServer_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_GlobalNetworking_APIV2_Internal_TestInternalServer_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "BridgeJSGlobalTests", name: "bjs_GlobalNetworking_APIV2_Internal_TestInternalServer_wrap")
fileprivate func _bjs_GlobalNetworking_APIV2_Internal_TestInternalServer_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_GlobalNetworking_APIV2_Internal_TestInternalServer_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_GlobalNetworking_APIV2_Internal_TestInternalServer_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_GlobalNetworking_APIV2_Internal_TestInternalServer_wrap_extern(pointer)
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalUtils_PublicConverter_init")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalUtils_PublicConverter_init")
public func _bjs_19BridgeJSGlobalTests_GlobalUtils_PublicConverter_init() -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let ret = GlobalUtils.PublicConverter()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalUtils_PublicConverter_toString")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalUtils_PublicConverter_toString")
public func _bjs_19BridgeJSGlobalTests_GlobalUtils_PublicConverter_toString(_ _self: UnsafeMutableRawPointer, _ value: Int32) -> Void {
    #if arch(wasm32)
    let value = Int.bridgeJSLiftParameter(value)
    let _self = GlobalUtils.PublicConverter.bridgeJSLiftParameter(_self)
    let ret = _self.toString(value: value)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalUtils_PublicConverter_precision_get")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalUtils_PublicConverter_precision_get")
public func _bjs_19BridgeJSGlobalTests_GlobalUtils_PublicConverter_precision_get(_ _self: UnsafeMutableRawPointer) -> Int32 {
    #if arch(wasm32)
    let _self = GlobalUtils.PublicConverter.bridgeJSLiftParameter(_self)
    let ret = _self.precision
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalUtils_PublicConverter_precision_set")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalUtils_PublicConverter_precision_set")
public func _bjs_19BridgeJSGlobalTests_GlobalUtils_PublicConverter_precision_set(_ _self: UnsafeMutableRawPointer, _ value: Int32) -> Void {
    #if arch(wasm32)
    let value = Int.bridgeJSLiftParameter(value)
    let _self = GlobalUtils.PublicConverter.bridgeJSLiftParameter(_self)
    _self.precision = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_19BridgeJSGlobalTests_GlobalUtils_PublicConverter_deinit")
@_cdecl("bjs_19BridgeJSGlobalTests_GlobalUtils_PublicConverter_deinit")
public func _bjs_19BridgeJSGlobalTests_GlobalUtils_PublicConverter_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<GlobalUtils.PublicConverter>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension GlobalUtils.PublicConverter: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_GlobalUtils_PublicConverter_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_GlobalUtils_PublicConverter_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "BridgeJSGlobalTests", name: "bjs_GlobalUtils_PublicConverter_wrap")
fileprivate func _bjs_GlobalUtils_PublicConverter_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_GlobalUtils_PublicConverter_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_GlobalUtils_PublicConverter_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_GlobalUtils_PublicConverter_wrap_extern(pointer)
}

extension GlobalNetworking.API.CallMethod: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = GlobalNetworking.API.CallMethod.bridgeJSMakeTypeHandle()
}

extension GlobalConfiguration.PublicLogLevel: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = GlobalConfiguration.PublicLogLevel.bridgeJSMakeTypeHandle()
}

extension GlobalConfiguration.AvailablePort: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = GlobalConfiguration.AvailablePort.bridgeJSMakeTypeHandle()
}

extension Internal.SupportedServerMethod: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Internal.SupportedServerMethod.bridgeJSMakeTypeHandle()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "bjs_BridgeJSGlobalTests_register_type_handles")
fileprivate func _bjs_BridgeJSGlobalTests_register_type_handles_extern(_ base: UnsafePointer<Int32>?, _ count: Int32)

@_expose(wasm, "bjs_BridgeJSGlobalTests_register_type_handles")
public func _bjs_BridgeJSGlobalTests_register_type_handles() {
    let typeIds: [Int32] = [
        GlobalNetworking.API.CallMethod.bridgeJSTypeID,
        GlobalConfiguration.PublicLogLevel.bridgeJSTypeID,
        GlobalConfiguration.AvailablePort.bridgeJSTypeID,
        Internal.SupportedServerMethod.bridgeJSTypeID,
    ]
    typeIds.withUnsafeBufferPointer { buffer in
        _bjs_BridgeJSGlobalTests_register_type_handles_extern(buffer.baseAddress, Int32(buffer.count))
    }
}
#endif