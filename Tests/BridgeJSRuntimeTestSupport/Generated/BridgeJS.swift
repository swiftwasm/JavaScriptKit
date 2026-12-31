// bridge-js: skip
// swift-format-ignore-file
// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

@_spi(BridgeJS) import JavaScriptKit

extension Figure: _BridgedSwiftAssociatedValueEnum {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPopPayload(_ caseId: Int32) -> Figure {
        switch caseId {
        case 0:
            return .text(String.bridgeJSStackPop())
        case 1:
            return .empty
        default:
            fatalError("Unknown Figure case ID: \(caseId)")
        }
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPushPayload() -> Int32 {
        switch self {
        case .text(let param0):
            param0.bridgeJSStackPush()
            return Int32(0)
        case .empty:
            return Int32(1)
        }
    }
}

extension Marker: _BridgedSwiftStruct {
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> Marker {
        let label = String.bridgeJSStackPop()
        return Marker(label: label)
    }

    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        self.label.bridgeJSStackPush()
    }

    public init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_Marker(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    public func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_Marker()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_26BridgeJSRuntimeTestSupport_Marker")
fileprivate func _bjs_struct_lower_Marker_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_Marker_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_Marker(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_Marker_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_26BridgeJSRuntimeTestSupport_Marker")
fileprivate func _bjs_struct_lift_Marker_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_Marker_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_Marker() -> Int32 {
    return _bjs_struct_lift_Marker_extern()
}

@_expose(wasm, "bjs_26BridgeJSRuntimeTestSupport_SupportSameName_copyMarker")
@_cdecl("bjs_26BridgeJSRuntimeTestSupport_SupportSameName_copyMarker")
public func _bjs_26BridgeJSRuntimeTestSupport_SupportSameName_copyMarker(_ marker: Int32) -> Int32 {
    #if arch(wasm32)
    let marker = JSObject.bridgeJSLiftParameter(marker)
    let ret = copyMarker(_: marker)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_26BridgeJSRuntimeTestSupport_SupportSameName_roundTripFigure")
@_cdecl("bjs_26BridgeJSRuntimeTestSupport_SupportSameName_roundTripFigure")
public func _bjs_26BridgeJSRuntimeTestSupport_SupportSameName_roundTripFigure(_ figure: Int32) -> Void {
    #if arch(wasm32)
    let figure = Figure.bridgeJSLiftParameter(figure)
    let ret = roundTripFigure(_: figure)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_26BridgeJSRuntimeTestSupport_SupportSameName_Counter_init")
@_cdecl("bjs_26BridgeJSRuntimeTestSupport_SupportSameName_Counter_init")
public func _bjs_26BridgeJSRuntimeTestSupport_SupportSameName_Counter_init(_ labelBytes: Int32, _ labelLength: Int32) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let label = String.bridgeJSLiftParameter(labelBytes, labelLength)
    let ret = Counter(label: label)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_26BridgeJSRuntimeTestSupport_SupportSameName_Counter_next")
@_cdecl("bjs_26BridgeJSRuntimeTestSupport_SupportSameName_Counter_next")
public func _bjs_26BridgeJSRuntimeTestSupport_SupportSameName_Counter_next(_ _self: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let _self = Counter.bridgeJSLiftParameter(_self)
    let ret = _self.next()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_26BridgeJSRuntimeTestSupport_SupportSameName_Counter_deinit")
@_cdecl("bjs_26BridgeJSRuntimeTestSupport_SupportSameName_Counter_deinit")
public func _bjs_26BridgeJSRuntimeTestSupport_SupportSameName_Counter_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<Counter>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension Counter: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    public var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_SupportSameName_Counter_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    public consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_SupportSameName_Counter_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "BridgeJSRuntimeTestSupport", name: "bjs_SupportSameName_Counter_wrap")
fileprivate func _bjs_SupportSameName_Counter_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_SupportSameName_Counter_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_SupportSameName_Counter_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_SupportSameName_Counter_wrap_extern(pointer)
}

extension Marker: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Marker.bridgeJSMakeTypeHandle()
}

extension Counter: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Counter.bridgeJSMakeTypeHandle()
}

extension Figure: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Figure.bridgeJSMakeTypeHandle()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "bjs_BridgeJSRuntimeTestSupport_register_type_handles")
fileprivate func _bjs_BridgeJSRuntimeTestSupport_register_type_handles_extern(_ base: UnsafePointer<Int32>?, _ count: Int32)

@_expose(wasm, "bjs_BridgeJSRuntimeTestSupport_register_type_handles")
public func _bjs_BridgeJSRuntimeTestSupport_register_type_handles() {
    let typeIds: [Int32] = [
        Marker.bridgeJSTypeID,
        Counter.bridgeJSTypeID,
        Figure.bridgeJSTypeID,
    ]
    typeIds.withUnsafeBufferPointer { buffer in
        _bjs_BridgeJSRuntimeTestSupport_register_type_handles_extern(buffer.baseAddress, Int32(buffer.count))
    }
}
#endif