extension Direction: _BridgedSwiftCaseEnum {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 {
        return bridgeJSRawValue
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int32) -> Direction {
        return bridgeJSLiftParameter(value)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int32) -> Direction {
        return Direction(bridgeJSRawValue: value)!
    }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Int32 {
        return bridgeJSLowerParameter()
    }

    @_spi(BridgeJS) @usableFromInline init?(bridgeJSRawValue: Int32) {
        switch bridgeJSRawValue {
        case 0:
            self = .north
        case 1:
            self = .south
        case 2:
            self = .east
        case 3:
            self = .west
        default:
            return nil
        }
    }

    @_spi(BridgeJS) @usableFromInline var bridgeJSRawValue: Int32 {
        switch self {
        case .north:
            return 0
        case .south:
            return 1
        case .east:
            return 2
        case .west:
            return 3
        }
    }
}

extension Status: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension Point: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> Point {
        let y = Double.bridgeJSStackPop()
        let x = Double.bridgeJSStackPop()
        return Point(x: x, y: y)
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
        self.x.bridgeJSStackPush()
        self.y.bridgeJSStackPush()
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_Point(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_Point()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_Point")
fileprivate func _bjs_struct_lower_Point_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_Point_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_Point(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_Point_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_Point")
fileprivate func _bjs_struct_lift_Point_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_Point_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_Point() -> Int32 {
    return _bjs_struct_lift_Point_extern()
}

@_expose(wasm, "bjs_10TestModule_processIntArray")
@_cdecl("bjs_10TestModule_processIntArray")
public func _bjs_10TestModule_processIntArray() -> Void {
    #if arch(wasm32)
    let values = [Int].bridgeJSStackPop()
    let ret = processIntArray(_: values)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processUInt64Array")
@_cdecl("bjs_10TestModule_processUInt64Array")
public func _bjs_10TestModule_processUInt64Array() -> Void {
    #if arch(wasm32)
    let values = [UInt64].bridgeJSStackPop()
    let ret = processUInt64Array(_: values)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processStringArray")
@_cdecl("bjs_10TestModule_processStringArray")
public func _bjs_10TestModule_processStringArray() -> Void {
    #if arch(wasm32)
    let values = [String].bridgeJSStackPop()
    let ret = processStringArray(_: values)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processDoubleArray")
@_cdecl("bjs_10TestModule_processDoubleArray")
public func _bjs_10TestModule_processDoubleArray() -> Void {
    #if arch(wasm32)
    let values = [Double].bridgeJSStackPop()
    let ret = processDoubleArray(_: values)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processBoolArray")
@_cdecl("bjs_10TestModule_processBoolArray")
public func _bjs_10TestModule_processBoolArray() -> Void {
    #if arch(wasm32)
    let values = [Bool].bridgeJSStackPop()
    let ret = processBoolArray(_: values)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processPointArray")
@_cdecl("bjs_10TestModule_processPointArray")
public func _bjs_10TestModule_processPointArray() -> Void {
    #if arch(wasm32)
    let points = [Point].bridgeJSStackPop()
    let ret = processPointArray(_: points)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processDirectionArray")
@_cdecl("bjs_10TestModule_processDirectionArray")
public func _bjs_10TestModule_processDirectionArray() -> Void {
    #if arch(wasm32)
    let directions = [Direction].bridgeJSStackPop()
    let ret = processDirectionArray(_: directions)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processStatusArray")
@_cdecl("bjs_10TestModule_processStatusArray")
public func _bjs_10TestModule_processStatusArray() -> Void {
    #if arch(wasm32)
    let statuses = [Status].bridgeJSStackPop()
    let ret = processStatusArray(_: statuses)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_sumIntArray")
@_cdecl("bjs_10TestModule_sumIntArray")
public func _bjs_10TestModule_sumIntArray() -> Int32 {
    #if arch(wasm32)
    let values = [Int].bridgeJSStackPop()
    let ret = sumIntArray(_: values)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_findFirstPoint")
@_cdecl("bjs_10TestModule_findFirstPoint")
public func _bjs_10TestModule_findFirstPoint(_ matchingBytes: Int32, _ matchingLength: Int32) -> Void {
    #if arch(wasm32)
    let matching = String.bridgeJSLiftParameter(matchingBytes, matchingLength)
    let points = [Point].bridgeJSStackPop()
    let ret = findFirstPoint(_: points, matching: matching)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processUnsafeRawPointerArray")
@_cdecl("bjs_10TestModule_processUnsafeRawPointerArray")
public func _bjs_10TestModule_processUnsafeRawPointerArray() -> Void {
    #if arch(wasm32)
    let values = [UnsafeRawPointer].bridgeJSStackPop()
    let ret = processUnsafeRawPointerArray(_: values)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processUnsafeMutableRawPointerArray")
@_cdecl("bjs_10TestModule_processUnsafeMutableRawPointerArray")
public func _bjs_10TestModule_processUnsafeMutableRawPointerArray() -> Void {
    #if arch(wasm32)
    let values = [UnsafeMutableRawPointer].bridgeJSStackPop()
    let ret = processUnsafeMutableRawPointerArray(_: values)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processOpaquePointerArray")
@_cdecl("bjs_10TestModule_processOpaquePointerArray")
public func _bjs_10TestModule_processOpaquePointerArray() -> Void {
    #if arch(wasm32)
    let values = [OpaquePointer].bridgeJSStackPop()
    let ret = processOpaquePointerArray(_: values)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processOptionalIntArray")
@_cdecl("bjs_10TestModule_processOptionalIntArray")
public func _bjs_10TestModule_processOptionalIntArray() -> Void {
    #if arch(wasm32)
    let values = [Optional<Int>].bridgeJSStackPop()
    let ret = processOptionalIntArray(_: values)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processOptionalStringArray")
@_cdecl("bjs_10TestModule_processOptionalStringArray")
public func _bjs_10TestModule_processOptionalStringArray() -> Void {
    #if arch(wasm32)
    let values = [Optional<String>].bridgeJSStackPop()
    let ret = processOptionalStringArray(_: values)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processOptionalArray")
@_cdecl("bjs_10TestModule_processOptionalArray")
public func _bjs_10TestModule_processOptionalArray() -> Void {
    #if arch(wasm32)
    let values = Optional<[Int]>.bridgeJSLiftParameter()
    let ret = processOptionalArray(_: values)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processOptionalPointArray")
@_cdecl("bjs_10TestModule_processOptionalPointArray")
public func _bjs_10TestModule_processOptionalPointArray() -> Void {
    #if arch(wasm32)
    let points = [Optional<Point>].bridgeJSStackPop()
    let ret = processOptionalPointArray(_: points)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processOptionalDirectionArray")
@_cdecl("bjs_10TestModule_processOptionalDirectionArray")
public func _bjs_10TestModule_processOptionalDirectionArray() -> Void {
    #if arch(wasm32)
    let directions = [Optional<Direction>].bridgeJSStackPop()
    let ret = processOptionalDirectionArray(_: directions)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processOptionalStatusArray")
@_cdecl("bjs_10TestModule_processOptionalStatusArray")
public func _bjs_10TestModule_processOptionalStatusArray() -> Void {
    #if arch(wasm32)
    let statuses = [Optional<Status>].bridgeJSStackPop()
    let ret = processOptionalStatusArray(_: statuses)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processNestedIntArray")
@_cdecl("bjs_10TestModule_processNestedIntArray")
public func _bjs_10TestModule_processNestedIntArray() -> Void {
    #if arch(wasm32)
    let values = [[Int]].bridgeJSStackPop()
    let ret = processNestedIntArray(_: values)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processNestedStringArray")
@_cdecl("bjs_10TestModule_processNestedStringArray")
public func _bjs_10TestModule_processNestedStringArray() -> Void {
    #if arch(wasm32)
    let values = [[String]].bridgeJSStackPop()
    let ret = processNestedStringArray(_: values)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processNestedPointArray")
@_cdecl("bjs_10TestModule_processNestedPointArray")
public func _bjs_10TestModule_processNestedPointArray() -> Void {
    #if arch(wasm32)
    let points = [[Point]].bridgeJSStackPop()
    let ret = processNestedPointArray(_: points)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processItemArray")
@_cdecl("bjs_10TestModule_processItemArray")
public func _bjs_10TestModule_processItemArray() -> Void {
    #if arch(wasm32)
    let items = [Item].bridgeJSStackPop()
    let ret = processItemArray(_: items)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processNestedItemArray")
@_cdecl("bjs_10TestModule_processNestedItemArray")
public func _bjs_10TestModule_processNestedItemArray() -> Void {
    #if arch(wasm32)
    let items = [[Item]].bridgeJSStackPop()
    let ret = processNestedItemArray(_: items)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processJSObjectArray")
@_cdecl("bjs_10TestModule_processJSObjectArray")
public func _bjs_10TestModule_processJSObjectArray() -> Void {
    #if arch(wasm32)
    let objects = [JSObject].bridgeJSStackPop()
    let ret = processJSObjectArray(_: objects)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processOptionalJSObjectArray")
@_cdecl("bjs_10TestModule_processOptionalJSObjectArray")
public func _bjs_10TestModule_processOptionalJSObjectArray() -> Void {
    #if arch(wasm32)
    let objects = [Optional<JSObject>].bridgeJSStackPop()
    let ret = processOptionalJSObjectArray(_: objects)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_processNestedJSObjectArray")
@_cdecl("bjs_10TestModule_processNestedJSObjectArray")
public func _bjs_10TestModule_processNestedJSObjectArray() -> Void {
    #if arch(wasm32)
    let objects = [[JSObject]].bridgeJSStackPop()
    let ret = processNestedJSObjectArray(_: objects)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_multiArrayParams")
@_cdecl("bjs_10TestModule_multiArrayParams")
public func _bjs_10TestModule_multiArrayParams() -> Int32 {
    #if arch(wasm32)
    let strs = [String].bridgeJSStackPop()
    let nums = [Int].bridgeJSStackPop()
    let ret = multiArrayParams(nums: nums, strs: strs)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_multiOptionalArrayParams")
@_cdecl("bjs_10TestModule_multiOptionalArrayParams")
public func _bjs_10TestModule_multiOptionalArrayParams() -> Int32 {
    #if arch(wasm32)
    let b = Optional<[String]>.bridgeJSLiftParameter()
    let a = Optional<[Int]>.bridgeJSLiftParameter()
    let ret = multiOptionalArrayParams(a: a, b: b)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Item_deinit")
@_cdecl("bjs_10TestModule_Item_deinit")
public func _bjs_10TestModule_Item_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<Item>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension Item: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_Item_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_Item_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_Item_wrap")
fileprivate func _bjs_Item_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_Item_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_Item_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_Item_wrap_extern(pointer)
}

@_expose(wasm, "bjs_10TestModule_MultiArrayContainer_init")
@_cdecl("bjs_10TestModule_MultiArrayContainer_init")
public func _bjs_10TestModule_MultiArrayContainer_init() -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let strs = [String].bridgeJSStackPop()
    let nums = [Int].bridgeJSStackPop()
    let ret = MultiArrayContainer(nums: nums, strs: strs)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_MultiArrayContainer_numbers_get")
@_cdecl("bjs_10TestModule_MultiArrayContainer_numbers_get")
public func _bjs_10TestModule_MultiArrayContainer_numbers_get(_ _self: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let _self = MultiArrayContainer.bridgeJSLiftParameter(_self)
    let ret = _self.numbers
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_MultiArrayContainer_strings_get")
@_cdecl("bjs_10TestModule_MultiArrayContainer_strings_get")
public func _bjs_10TestModule_MultiArrayContainer_strings_get(_ _self: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let _self = MultiArrayContainer.bridgeJSLiftParameter(_self)
    let ret = _self.strings
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_MultiArrayContainer_deinit")
@_cdecl("bjs_10TestModule_MultiArrayContainer_deinit")
public func _bjs_10TestModule_MultiArrayContainer_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<MultiArrayContainer>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension MultiArrayContainer: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_MultiArrayContainer_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_MultiArrayContainer_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_MultiArrayContainer_wrap")
fileprivate func _bjs_MultiArrayContainer_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_MultiArrayContainer_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_MultiArrayContainer_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_MultiArrayContainer_wrap_extern(pointer)
}

extension Point: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Point.bridgeJSMakeTypeHandle()
}

extension Direction: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Direction.bridgeJSMakeTypeHandle()
}

extension Status: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Status.bridgeJSMakeTypeHandle()
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_checkArray")
fileprivate func bjs_checkArray_extern(_ a: Int32) -> Void
#else
fileprivate func bjs_checkArray_extern(_ a: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_checkArray(_ a: Int32) -> Void {
    return bjs_checkArray_extern(a)
}

func _$checkArray(_ a: JSObject) throws(JSException) -> Void {
    let aValue = a.bridgeJSLowerParameter()
    bjs_checkArray(aValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_checkArrayWithLength")
fileprivate func bjs_checkArrayWithLength_extern(_ a: Int32, _ b: Float64) -> Void
#else
fileprivate func bjs_checkArrayWithLength_extern(_ a: Int32, _ b: Float64) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_checkArrayWithLength(_ a: Int32, _ b: Float64) -> Void {
    return bjs_checkArrayWithLength_extern(a, b)
}

func _$checkArrayWithLength(_ a: JSObject, _ b: Double) throws(JSException) -> Void {
    let bValue = b.bridgeJSLowerParameter()
    let aValue = a.bridgeJSLowerParameter()
    bjs_checkArrayWithLength(aValue, bValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_importProcessNumbers")
fileprivate func bjs_importProcessNumbers_extern() -> Void
#else
fileprivate func bjs_importProcessNumbers_extern() -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_importProcessNumbers() -> Void {
    return bjs_importProcessNumbers_extern()
}

func _$importProcessNumbers(_ values: [Double]) throws(JSException) -> Void {
    let _ = values.bridgeJSLowerParameter()
    bjs_importProcessNumbers()
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_importGetNumbers")
fileprivate func bjs_importGetNumbers_extern() -> Void
#else
fileprivate func bjs_importGetNumbers_extern() -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_importGetNumbers() -> Void {
    return bjs_importGetNumbers_extern()
}

func _$importGetNumbers() throws(JSException) -> [Double] {
    bjs_importGetNumbers()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return [Double].bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_importTransformNumbers")
fileprivate func bjs_importTransformNumbers_extern() -> Void
#else
fileprivate func bjs_importTransformNumbers_extern() -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_importTransformNumbers() -> Void {
    return bjs_importTransformNumbers_extern()
}

func _$importTransformNumbers(_ values: [Double]) throws(JSException) -> [Double] {
    let _ = values.bridgeJSLowerParameter()
    bjs_importTransformNumbers()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return [Double].bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_importProcessStrings")
fileprivate func bjs_importProcessStrings_extern() -> Void
#else
fileprivate func bjs_importProcessStrings_extern() -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_importProcessStrings() -> Void {
    return bjs_importProcessStrings_extern()
}

func _$importProcessStrings(_ values: [String]) throws(JSException) -> [String] {
    let _ = values.bridgeJSLowerParameter()
    bjs_importProcessStrings()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return [String].bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_importProcessBooleans")
fileprivate func bjs_importProcessBooleans_extern() -> Void
#else
fileprivate func bjs_importProcessBooleans_extern() -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_importProcessBooleans() -> Void {
    return bjs_importProcessBooleans_extern()
}

func _$importProcessBooleans(_ values: [Bool]) throws(JSException) -> [Bool] {
    let _ = values.bridgeJSLowerParameter()
    bjs_importProcessBooleans()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return [Bool].bridgeJSLiftReturn()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "bjs_TestModule_register_type_handles")
fileprivate func _bjs_TestModule_register_type_handles_extern(_ base: UnsafePointer<Int32>?, _ count: Int32)

@_expose(wasm, "bjs_TestModule_register_type_handles")
public func _bjs_TestModule_register_type_handles() {
    let typeIds: [Int32] = [
        Point.bridgeJSTypeID,
        Direction.bridgeJSTypeID,
        Status.bridgeJSTypeID,
    ]
    typeIds.withUnsafeBufferPointer { buffer in
        _bjs_TestModule_register_type_handles_extern(buffer.baseAddress, Int32(buffer.count))
    }
}
#endif