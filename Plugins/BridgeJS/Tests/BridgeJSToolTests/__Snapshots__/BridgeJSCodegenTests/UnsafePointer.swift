extension PointerFields: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> PointerFields {
        let mutPtr = UnsafeMutablePointer<UInt8>.bridgeJSStackPop()
        let ptr = UnsafePointer<UInt8>.bridgeJSStackPop()
        let opaque = OpaquePointer.bridgeJSStackPop()
        let mutRaw = UnsafeMutableRawPointer.bridgeJSStackPop()
        let raw = UnsafeRawPointer.bridgeJSStackPop()
        return PointerFields(raw: raw, mutRaw: mutRaw, opaque: opaque, ptr: ptr, mutPtr: mutPtr)
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
        self.raw.bridgeJSStackPush()
        self.mutRaw.bridgeJSStackPush()
        self.opaque.bridgeJSStackPush()
        self.ptr.bridgeJSStackPush()
        self.mutPtr.bridgeJSStackPush()
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_PointerFields(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_PointerFields()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_PointerFields")
fileprivate func _bjs_struct_lower_PointerFields_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_PointerFields_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_PointerFields(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_PointerFields_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_PointerFields")
fileprivate func _bjs_struct_lift_PointerFields_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_PointerFields_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_PointerFields() -> Int32 {
    return _bjs_struct_lift_PointerFields_extern()
}

@_expose(wasm, "bjs_10TestModule_PointerFields_init")
@_cdecl("bjs_10TestModule_PointerFields_init")
public func _bjs_10TestModule_PointerFields_init(_ raw: UnsafeMutableRawPointer, _ mutRaw: UnsafeMutableRawPointer, _ opaque: UnsafeMutableRawPointer, _ ptr: UnsafeMutableRawPointer, _ mutPtr: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let mutPtr = UnsafeMutablePointer<UInt8>.bridgeJSLiftParameter(mutPtr)
    let ptr = UnsafePointer<UInt8>.bridgeJSLiftParameter(ptr)
    let opaque = OpaquePointer.bridgeJSLiftParameter(opaque)
    let mutRaw = UnsafeMutableRawPointer.bridgeJSLiftParameter(mutRaw)
    let raw = UnsafeRawPointer.bridgeJSLiftParameter(raw)
    let ret = PointerFields(raw: raw, mutRaw: mutRaw, opaque: opaque, ptr: ptr, mutPtr: mutPtr)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_takeUnsafeRawPointer")
@_cdecl("bjs_10TestModule_takeUnsafeRawPointer")
public func _bjs_10TestModule_takeUnsafeRawPointer(_ p: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let p = UnsafeRawPointer.bridgeJSLiftParameter(p)
    takeUnsafeRawPointer(_: p)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_takeUnsafeMutableRawPointer")
@_cdecl("bjs_10TestModule_takeUnsafeMutableRawPointer")
public func _bjs_10TestModule_takeUnsafeMutableRawPointer(_ p: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let p = UnsafeMutableRawPointer.bridgeJSLiftParameter(p)
    takeUnsafeMutableRawPointer(_: p)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_takeOpaquePointer")
@_cdecl("bjs_10TestModule_takeOpaquePointer")
public func _bjs_10TestModule_takeOpaquePointer(_ p: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let p = OpaquePointer.bridgeJSLiftParameter(p)
    takeOpaquePointer(_: p)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_takeUnsafePointer")
@_cdecl("bjs_10TestModule_takeUnsafePointer")
public func _bjs_10TestModule_takeUnsafePointer(_ p: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let p = UnsafePointer<UInt8>.bridgeJSLiftParameter(p)
    takeUnsafePointer(_: p)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_takeUnsafeMutablePointer")
@_cdecl("bjs_10TestModule_takeUnsafeMutablePointer")
public func _bjs_10TestModule_takeUnsafeMutablePointer(_ p: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let p = UnsafeMutablePointer<UInt8>.bridgeJSLiftParameter(p)
    takeUnsafeMutablePointer(_: p)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_returnUnsafeRawPointer")
@_cdecl("bjs_10TestModule_returnUnsafeRawPointer")
public func _bjs_10TestModule_returnUnsafeRawPointer() -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let ret = returnUnsafeRawPointer()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_returnUnsafeMutableRawPointer")
@_cdecl("bjs_10TestModule_returnUnsafeMutableRawPointer")
public func _bjs_10TestModule_returnUnsafeMutableRawPointer() -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let ret = returnUnsafeMutableRawPointer()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_returnOpaquePointer")
@_cdecl("bjs_10TestModule_returnOpaquePointer")
public func _bjs_10TestModule_returnOpaquePointer() -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let ret = returnOpaquePointer()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_returnUnsafePointer")
@_cdecl("bjs_10TestModule_returnUnsafePointer")
public func _bjs_10TestModule_returnUnsafePointer() -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let ret = returnUnsafePointer()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_returnUnsafeMutablePointer")
@_cdecl("bjs_10TestModule_returnUnsafeMutablePointer")
public func _bjs_10TestModule_returnUnsafeMutablePointer() -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let ret = returnUnsafeMutablePointer()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_roundTripPointerFields")
@_cdecl("bjs_10TestModule_roundTripPointerFields")
public func _bjs_10TestModule_roundTripPointerFields() -> Void {
    #if arch(wasm32)
    let value = PointerFields.bridgeJSLiftParameter()
    let ret = roundTripPointerFields(_: value)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension PointerFields: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = PointerFields.bridgeJSMakeTypeHandle()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "bjs_TestModule_register_type_handles")
fileprivate func _bjs_TestModule_register_type_handles_extern(_ base: UnsafePointer<Int32>?, _ count: Int32)

@_expose(wasm, "bjs_TestModule_register_type_handles")
public func _bjs_TestModule_register_type_handles() {
    let typeIds: [Int32] = [
        PointerFields.bridgeJSTypeID,
    ]
    typeIds.withUnsafeBufferPointer { buffer in
        _bjs_TestModule_register_type_handles_extern(buffer.baseAddress, Int32(buffer.count))
    }
}
#endif