extension RenamedEnumMembers: _BridgedSwiftCaseEnum {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 {
        return bridgeJSRawValue
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int32) -> RenamedEnumMembers {
        return bridgeJSLiftParameter(value)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int32) -> RenamedEnumMembers {
        return RenamedEnumMembers(bridgeJSRawValue: value)!
    }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Int32 {
        return bridgeJSLowerParameter()
    }

    @_spi(BridgeJS) @usableFromInline init?(bridgeJSRawValue: Int32) {
        switch bridgeJSRawValue {
        case 0:
            self = .active
        case 1:
            self = .inactive
        default:
            return nil
        }
    }

    @_spi(BridgeJS) @usableFromInline var bridgeJSRawValue: Int32 {
        switch self {
        case .active:
            return 0
        case .inactive:
            return 1
        }
    }
}

@_expose(wasm, "bjs_10TestModule_RenamedEnumMembers_static_describeCase")
@_cdecl("bjs_10TestModule_RenamedEnumMembers_static_describeCase")
public func _bjs_10TestModule_RenamedEnumMembers_static_describeCase() -> Void {
    #if arch(wasm32)
    let ret = RenamedEnumMembers.describe()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_RenamedEnumMembers_static_defaultValue_get")
@_cdecl("bjs_10TestModule_RenamedEnumMembers_static_defaultValue_get")
public func _bjs_10TestModule_RenamedEnumMembers_static_defaultValue_get() -> Void {
    #if arch(wasm32)
    let ret = RenamedEnumMembers.defaultValue
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_RenamedEnumMembers_static_defaultValue_set")
@_cdecl("bjs_10TestModule_RenamedEnumMembers_static_defaultValue_set")
public func _bjs_10TestModule_RenamedEnumMembers_static_defaultValue_set(_ valueBytes: Int32, _ valueLength: Int32) -> Void {
    #if arch(wasm32)
    let value = String.bridgeJSLiftParameter(valueBytes, valueLength)
    RenamedEnumMembers.defaultValue = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_RenamedNamespaceMembers_static_plus")
@_cdecl("bjs_10TestModule_RenamedNamespaceMembers_static_plus")
public func _bjs_10TestModule_RenamedNamespaceMembers_static_plus(_ a: Int32, _ b: Int32) -> Int32 {
    #if arch(wasm32)
    let b = Int.bridgeJSLiftParameter(b)
    let a = Int.bridgeJSLiftParameter(a)
    let ret = RenamedNamespaceMembers.add(_: a, _: b)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_RenamedNamespaceMembers_static_answer_get")
@_cdecl("bjs_10TestModule_RenamedNamespaceMembers_static_answer_get")
public func _bjs_10TestModule_RenamedNamespaceMembers_static_answer_get() -> Int32 {
    #if arch(wasm32)
    let ret = RenamedNamespaceMembers.answer
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_RenamedNamespaceMembers_static_answer_set")
@_cdecl("bjs_10TestModule_RenamedNamespaceMembers_static_answer_set")
public func _bjs_10TestModule_RenamedNamespaceMembers_static_answer_set(_ value: Int32) -> Void {
    #if arch(wasm32)
    let value = Int.bridgeJSLiftParameter(value)
    RenamedNamespaceMembers.answer = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension RenamedVector: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> RenamedVector {
        let dy = Double.bridgeJSStackPop()
        let dx = Double.bridgeJSStackPop()
        return RenamedVector(dx: dx, dy: dy)
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
        self.dx.bridgeJSStackPush()
        self.dy.bridgeJSStackPush()
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_RenamedVector(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_RenamedVector()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_RenamedVector")
fileprivate func _bjs_struct_lower_RenamedVector_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_RenamedVector_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_RenamedVector(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_RenamedVector_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_RenamedVector")
fileprivate func _bjs_struct_lift_RenamedVector_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_RenamedVector_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_RenamedVector() -> Int32 {
    return _bjs_struct_lift_RenamedVector_extern()
}

@_expose(wasm, "bjs_10TestModule_RenamedVector_static_origin_get")
@_cdecl("bjs_10TestModule_RenamedVector_static_origin_get")
public func _bjs_10TestModule_RenamedVector_static_origin_get() -> Void {
    #if arch(wasm32)
    let ret = RenamedVector.origin
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_RenamedVector_magnitude")
@_cdecl("bjs_10TestModule_RenamedVector_magnitude")
public func _bjs_10TestModule_RenamedVector_magnitude() -> Float64 {
    #if arch(wasm32)
    let _self = RenamedVector.bridgeJSLiftParameter()
    let ret = _self.length()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_RenamedVector_static_fromPolar")
@_cdecl("bjs_10TestModule_RenamedVector_static_fromPolar")
public func _bjs_10TestModule_RenamedVector_static_fromPolar(_ radius: Float64, _ angle: Float64) -> Void {
    #if arch(wasm32)
    let angle = Double.bridgeJSLiftParameter(angle)
    let radius = Double.bridgeJSLiftParameter(radius)
    let ret = RenamedVector.polar(radius: radius, angle: angle)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_makeGreeting")
@_cdecl("bjs_10TestModule_makeGreeting")
public func _bjs_10TestModule_makeGreeting(_ nameBytes: Int32, _ nameLength: Int32) -> Void {
    #if arch(wasm32)
    let name = String.bridgeJSLiftParameter(nameBytes, nameLength)
    let ret = renderGreeting(name: name)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_greetName")
@_cdecl("bjs_10TestModule_greetName")
public func _bjs_10TestModule_greetName(_ nameBytes: Int32, _ nameLength: Int32) -> Void {
    #if arch(wasm32)
    let name = String.bridgeJSLiftParameter(nameBytes, nameLength)
    let ret = greet(_: name)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_greetCount")
@_cdecl("bjs_10TestModule_greetCount")
public func _bjs_10TestModule_greetCount(_ count: Int32) -> Void {
    #if arch(wasm32)
    let count = Int.bridgeJSLiftParameter(count)
    let ret = greet(_: count)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Utils_Text_namespacedRenamed")
@_cdecl("bjs_10TestModule_Utils_Text_namespacedRenamed")
public func _bjs_10TestModule_Utils_Text_namespacedRenamed() -> Int32 {
    #if arch(wasm32)
    let ret = namespacedFunction()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_RenamedMembers_init")
@_cdecl("bjs_10TestModule_RenamedMembers_init")
public func _bjs_10TestModule_RenamedMembers_init(_ titleBytes: Int32, _ titleLength: Int32, _ count: Int32) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let count = Int.bridgeJSLiftParameter(count)
    let title = String.bridgeJSLiftParameter(titleBytes, titleLength)
    let ret = RenamedMembers(title: title, count: count)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_RenamedMembers_makeGreeting")
@_cdecl("bjs_10TestModule_RenamedMembers_makeGreeting")
public func _bjs_10TestModule_RenamedMembers_makeGreeting(_ _self: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let _self = RenamedMembers.bridgeJSLiftParameter(_self)
    let ret = _self.greet()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_RenamedMembers_static_makeDefault")
@_cdecl("bjs_10TestModule_RenamedMembers_static_makeDefault")
public func _bjs_10TestModule_RenamedMembers_static_makeDefault() -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let ret = RenamedMembers.createDefault()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_RenamedMembers_title_get")
@_cdecl("bjs_10TestModule_RenamedMembers_title_get")
public func _bjs_10TestModule_RenamedMembers_title_get(_ _self: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let _self = RenamedMembers.bridgeJSLiftParameter(_self)
    let ret = _self.title
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_RenamedMembers_title_set")
@_cdecl("bjs_10TestModule_RenamedMembers_title_set")
public func _bjs_10TestModule_RenamedMembers_title_set(_ _self: UnsafeMutableRawPointer, _ valueBytes: Int32, _ valueLength: Int32) -> Void {
    #if arch(wasm32)
    let value = String.bridgeJSLiftParameter(valueBytes, valueLength)
    let _self = RenamedMembers.bridgeJSLiftParameter(_self)
    _self.title = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_RenamedMembers_count_get")
@_cdecl("bjs_10TestModule_RenamedMembers_count_get")
public func _bjs_10TestModule_RenamedMembers_count_get(_ _self: UnsafeMutableRawPointer) -> Int32 {
    #if arch(wasm32)
    let _self = RenamedMembers.bridgeJSLiftParameter(_self)
    let ret = _self.count
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_RenamedMembers_static_sharedCount_get")
@_cdecl("bjs_10TestModule_RenamedMembers_static_sharedCount_get")
public func _bjs_10TestModule_RenamedMembers_static_sharedCount_get() -> Int32 {
    #if arch(wasm32)
    let ret = RenamedMembers.sharedCount
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_RenamedMembers_static_sharedCount_set")
@_cdecl("bjs_10TestModule_RenamedMembers_static_sharedCount_set")
public func _bjs_10TestModule_RenamedMembers_static_sharedCount_set(_ value: Int32) -> Void {
    #if arch(wasm32)
    let value = Int.bridgeJSLiftParameter(value)
    RenamedMembers.sharedCount = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_RenamedMembers_static_limit_get")
@_cdecl("bjs_10TestModule_RenamedMembers_static_limit_get")
public func _bjs_10TestModule_RenamedMembers_static_limit_get() -> Int32 {
    #if arch(wasm32)
    let ret = RenamedMembers.limit
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_RenamedMembers_deinit")
@_cdecl("bjs_10TestModule_RenamedMembers_deinit")
public func _bjs_10TestModule_RenamedMembers_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<RenamedMembers>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension RenamedMembers: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_RenamedMembers_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_RenamedMembers_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_RenamedMembers_wrap")
fileprivate func _bjs_RenamedMembers_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_RenamedMembers_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_RenamedMembers_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_RenamedMembers_wrap_extern(pointer)
}

extension RenamedVector: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = RenamedVector.bridgeJSMakeTypeHandle()
}

extension RenamedEnumMembers: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = RenamedEnumMembers.bridgeJSMakeTypeHandle()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "bjs_TestModule_register_type_handles")
fileprivate func _bjs_TestModule_register_type_handles_extern(_ base: UnsafePointer<Int32>?, _ count: Int32)

@_expose(wasm, "bjs_TestModule_register_type_handles")
public func _bjs_TestModule_register_type_handles() {
    let typeIds: [Int32] = [
        RenamedVector.bridgeJSTypeID,
        RenamedEnumMembers.bridgeJSTypeID,
    ]
    typeIds.withUnsafeBufferPointer { buffer in
        _bjs_TestModule_register_type_handles_extern(buffer.baseAddress, Int32(buffer.count))
    }
}
#endif