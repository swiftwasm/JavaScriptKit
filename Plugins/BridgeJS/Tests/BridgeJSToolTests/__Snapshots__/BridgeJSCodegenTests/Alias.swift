extension HasOptionalUserId where Self: _BridgedSwiftProtocolWrapper {
    var userId: Optional<UserId> {
        get {
            let jsObjectValue = jsObject.bridgeJSLowerParameter()
            bjs_HasOptionalUserId_userId_get(jsObjectValue)
            _swift_js_trap_on_exception()
            return Optional<UserId>.bridgeJSLiftReturnFromSideChannel()
        }
    }
}

struct AnyHasOptionalUserId: HasOptionalUserId, _BridgedSwiftProtocolWrapper {
    let jsObject: JSObject

    static func bridgeJSLiftParameter(_ value: Int32) -> Self {
        return AnyHasOptionalUserId(jsObject: JSObject(id: UInt32(bitPattern: value)))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_HasOptionalUserId_userId_get")
fileprivate func bjs_HasOptionalUserId_userId_get_extern(_ jsObject: Int32) -> Void
#else
fileprivate func bjs_HasOptionalUserId_userId_get_extern(_ jsObject: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_HasOptionalUserId_userId_get(_ jsObject: Int32) -> Void {
    return bjs_HasOptionalUserId_userId_get_extern(jsObject)
}

extension InnerTag: _BridgedSwiftAssociatedValueEnum {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPopPayload(_ caseId: Int32) -> InnerTag {
        switch caseId {
        case 0:
            return .payload(Int.bridgeJSStackPop())
        case 1:
            return .empty
        default:
            fatalError("Unknown InnerTag case ID: \(caseId)")
        }
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPushPayload() -> Int32 {
        switch self {
        case .payload(let param0):
            param0.bridgeJSStackPush()
            return Int32(0)
        case .empty:
            return Int32(1)
        }
    }
}

@_expose(wasm, "bjs_10TestModule_roundtripPolygon")
@_cdecl("bjs_10TestModule_roundtripPolygon")
public func _bjs_10TestModule_roundtripPolygon(_ polygon: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let polygon = Polygon.bridgeJSLiftParameter(polygon)
    let ret = roundtripPolygon(_: polygon)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_optionalPolygon")
@_cdecl("bjs_10TestModule_optionalPolygon")
public func _bjs_10TestModule_optionalPolygon(_ polygonIsSome: Int32, _ polygonValue: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let polygon = Optional<Polygon>.bridgeJSLiftParameter(polygonIsSome, polygonValue)
    let ret = optionalPolygon(_: polygon)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_polygonArray")
@_cdecl("bjs_10TestModule_polygonArray")
public func _bjs_10TestModule_polygonArray() -> Void {
    #if arch(wasm32)
    let polygons = [Polygon].bridgeJSStackPop()
    let ret = polygonArray(_: polygons)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_validatePolygon")
@_cdecl("bjs_10TestModule_validatePolygon")
public func _bjs_10TestModule_validatePolygon(_ polygon: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let polygon = Polygon.bridgeJSLiftParameter(polygon)
    do {
        let ret = try validatePolygon(_: polygon)
        return ret.bridgeJSLowerReturn()
    } catch let error {
        if let error = error.thrownValue.object {
            withExtendedLifetime(error) {
                _swift_js_throw(Int32(bitPattern: $0.id))
            }
        } else {
            let jsError = JSError(message: error.description)
            withExtendedLifetime(jsError.jsObject) {
                _swift_js_throw(Int32(bitPattern: $0.id))
            }
        }
        return UnsafeMutableRawPointer(bitPattern: -1).unsafelyUnwrapped
    }
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_makeTag")
@_cdecl("bjs_10TestModule_makeTag")
public func _bjs_10TestModule_makeTag(_ nameBytes: Int32, _ nameLength: Int32) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let name = String.bridgeJSLiftParameter(nameBytes, nameLength)
    let ret = makeTag(_: name)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_roundtripTags")
@_cdecl("bjs_10TestModule_roundtripTags")
public func _bjs_10TestModule_roundtripTags() -> Void {
    #if arch(wasm32)
    let xs = [Optional<AliasedTag>].bridgeJSStackPop()
    let ret = roundtripTags(_: xs)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_describeUser")
@_cdecl("bjs_10TestModule_describeUser")
public func _bjs_10TestModule_describeUser(_ owner: Int32) -> Int32 {
    #if arch(wasm32)
    let owner = AnyHasOptionalUserId.bridgeJSLiftParameter(owner)
    let ret = _bridgeJSUnwrapProtocolExportable(describeUser(_: owner), "HasOptionalUserId")
    return ret.bridgeJSLowerAsProtocolReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PolygonReference_init")
@_cdecl("bjs_10TestModule_PolygonReference_init")
public func _bjs_10TestModule_PolygonReference_init(_ underlying: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let underlying = Polygon.bridgeJSLiftParameter(underlying)
    let ret = PolygonReference(underlying: underlying)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PolygonReference_snapshot")
@_cdecl("bjs_10TestModule_PolygonReference_snapshot")
public func _bjs_10TestModule_PolygonReference_snapshot(_ _self: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let _self = PolygonReference.bridgeJSLiftParameter(_self)
    let ret = _self.snapshot()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PolygonReference_merge")
@_cdecl("bjs_10TestModule_PolygonReference_merge")
public func _bjs_10TestModule_PolygonReference_merge(_ _self: UnsafeMutableRawPointer, _ other: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let other = Polygon.bridgeJSLiftParameter(other)
    let _self = PolygonReference.bridgeJSLiftParameter(_self)
    let ret = _self.merge(_: other)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PolygonReference_static_origin")
@_cdecl("bjs_10TestModule_PolygonReference_static_origin")
public func _bjs_10TestModule_PolygonReference_static_origin() -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let ret = PolygonReference.origin()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_PolygonReference_deinit")
@_cdecl("bjs_10TestModule_PolygonReference_deinit")
public func _bjs_10TestModule_PolygonReference_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<PolygonReference>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension PolygonReference: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_PolygonReference_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_PolygonReference_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_PolygonReference_wrap")
fileprivate func _bjs_PolygonReference_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_PolygonReference_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_PolygonReference_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_PolygonReference_wrap_extern(pointer)
}

@_expose(wasm, "bjs_10TestModule_TagReference_init")
@_cdecl("bjs_10TestModule_TagReference_init")
public func _bjs_10TestModule_TagReference_init(_ underlying: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let underlying = Tag.bridgeJSLiftParameter(underlying)
    let ret = TagReference(underlying: underlying)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_TagReference_deinit")
@_cdecl("bjs_10TestModule_TagReference_deinit")
public func _bjs_10TestModule_TagReference_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<TagReference>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension TagReference: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_TagReference_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_TagReference_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_TagReference_wrap")
fileprivate func _bjs_TagReference_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_TagReference_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_TagReference_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_TagReference_wrap_extern(pointer)
}

extension PolygonReference: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = PolygonReference.bridgeJSMakeTypeHandle()
}

extension TagReference: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = TagReference.bridgeJSMakeTypeHandle()
}

extension InnerTag: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = InnerTag.bridgeJSMakeTypeHandle()
}

extension Polygon: _BridgedSwiftAlias, _BridgedSwiftStackType {}

extension Tag: _BridgedSwiftAlias, _BridgedSwiftStackType {}

extension Tagged: _BridgedSwiftAlias, _BridgedSwiftStackType {}

extension Canvas: _BridgedSwiftAlias, _BridgedSwiftStackType {}

extension AliasedTag: _BridgedSwiftAlias, _BridgedSwiftAssociatedValueEnum {}

extension UserId: _BridgedSwiftAlias, _BridgedSwiftStackType {}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_acceptTagged")
fileprivate func bjs_acceptTagged_extern(_ taggedWord0: Int32, _ taggedWord1: Int32, _ taggedWord2: Int32) -> Void
#else
fileprivate func bjs_acceptTagged_extern(_ taggedWord0: Int32, _ taggedWord1: Int32, _ taggedWord2: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_acceptTagged(_ taggedWord0: Int32, _ taggedWord1: Int32, _ taggedWord2: Int32) -> Void {
    return bjs_acceptTagged_extern(taggedWord0, taggedWord1, taggedWord2)
}

func _$acceptTagged(_ tagged: Tagged) throws(JSException) -> Void {
    tagged.bridgeJSWithLoweredParameter { (taggedWord0, taggedWord1, taggedWord2) in
        bjs_acceptTagged(taggedWord0, taggedWord1, taggedWord2)
    }
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_acceptOptionalTagged")
fileprivate func bjs_acceptOptionalTagged_extern(_ taggedIsSome: Int32, _ taggedWord0: Int32, _ taggedWord1: Int32, _ taggedWord2: Int32) -> Void
#else
fileprivate func bjs_acceptOptionalTagged_extern(_ taggedIsSome: Int32, _ taggedWord0: Int32, _ taggedWord1: Int32, _ taggedWord2: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_acceptOptionalTagged(_ taggedIsSome: Int32, _ taggedWord0: Int32, _ taggedWord1: Int32, _ taggedWord2: Int32) -> Void {
    return bjs_acceptOptionalTagged_extern(taggedIsSome, taggedWord0, taggedWord1, taggedWord2)
}

func _$acceptOptionalTagged(_ tagged: Optional<Tagged>) throws(JSException) -> Void {
    tagged.bridgeJSWithLoweredParameter { (taggedIsSome, taggedWord0, taggedWord1, taggedWord2) in
        bjs_acceptOptionalTagged(taggedIsSome, taggedWord0, taggedWord1, taggedWord2)
    }
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_roundtripTagged")
fileprivate func bjs_roundtripTagged_extern(_ taggedWord0: Int32, _ taggedWord1: Int32, _ taggedWord2: Int32) -> Int32
#else
fileprivate func bjs_roundtripTagged_extern(_ taggedWord0: Int32, _ taggedWord1: Int32, _ taggedWord2: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_roundtripTagged(_ taggedWord0: Int32, _ taggedWord1: Int32, _ taggedWord2: Int32) -> Int32 {
    return bjs_roundtripTagged_extern(taggedWord0, taggedWord1, taggedWord2)
}

func _$roundtripTagged(_ tagged: Tagged) throws(JSException) -> Tagged {
    let ret0 = tagged.bridgeJSWithLoweredParameter { (taggedWord0, taggedWord1, taggedWord2) in
        let ret = bjs_roundtripTagged(taggedWord0, taggedWord1, taggedWord2)
        return ret
    }
    let ret = ret0
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Tagged.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_produceOptionalCanvas")
fileprivate func bjs_produceOptionalCanvas_extern() -> Void
#else
fileprivate func bjs_produceOptionalCanvas_extern() -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_produceOptionalCanvas() -> Void {
    return bjs_produceOptionalCanvas_extern()
}

func _$produceOptionalCanvas() throws(JSException) -> Optional<Canvas> {
    bjs_produceOptionalCanvas()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return Optional<Canvas>.bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_Surface_init")
fileprivate func bjs_Surface_init_extern() -> Int32
#else
fileprivate func bjs_Surface_init_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_Surface_init() -> Int32 {
    return bjs_Surface_init_extern()
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_Surface_label_get")
fileprivate func bjs_Surface_label_get_extern(_ self: Int32) -> Int32
#else
fileprivate func bjs_Surface_label_get_extern(_ self: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_Surface_label_get(_ self: Int32) -> Int32 {
    return bjs_Surface_label_get_extern(self)
}

func _$Surface_init() throws(JSException) -> JSObject {
    let ret = bjs_Surface_init()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return JSObject.bridgeJSLiftReturn(ret)
}

func _$Surface_label_get(_ self: JSObject) throws(JSException) -> String {
    let selfValue = self.bridgeJSLowerParameter()
    let ret = bjs_Surface_label_get(selfValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return String.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "bjs_TestModule_register_type_handles")
fileprivate func _bjs_TestModule_register_type_handles_extern(_ base: UnsafePointer<Int32>?, _ count: Int32)

@_expose(wasm, "bjs_TestModule_register_type_handles")
public func _bjs_TestModule_register_type_handles() {
    let typeIds: [Int32] = [
        PolygonReference.bridgeJSTypeID,
        TagReference.bridgeJSTypeID,
        InnerTag.bridgeJSTypeID,
    ]
    typeIds.withUnsafeBufferPointer { buffer in
        _bjs_TestModule_register_type_handles_extern(buffer.baseAddress, Int32(buffer.count))
    }
}
#endif