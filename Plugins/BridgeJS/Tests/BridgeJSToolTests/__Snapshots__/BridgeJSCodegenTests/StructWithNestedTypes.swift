extension Shape.Kind: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension Widget.Variant: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension Widget.Layout.Alignment: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension Shape: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> Shape {
        let label = String.bridgeJSStackPop()
        return Shape(label: label)
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
        self.label.bridgeJSStackPush()
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_Shape(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_Shape()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_Shape")
fileprivate func _bjs_struct_lower_Shape_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_Shape_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_Shape(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_Shape_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_Shape")
fileprivate func _bjs_struct_lift_Shape_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_Shape_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_Shape() -> Int32 {
    return _bjs_struct_lift_Shape_extern()
}

@_expose(wasm, "bjs_10TestModule_Shape_init")
@_cdecl("bjs_10TestModule_Shape_init")
public func _bjs_10TestModule_Shape_init(_ labelBytes: Int32, _ labelLength: Int32) -> Void {
    #if arch(wasm32)
    let label = String.bridgeJSLiftParameter(labelBytes, labelLength)
    let ret = Shape(label: label)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension Widget: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> Widget {
        let name = String.bridgeJSStackPop()
        return Widget(name: name)
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
        self.name.bridgeJSStackPush()
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_Widget(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_Widget()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_Widget")
fileprivate func _bjs_struct_lower_Widget_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_Widget_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_Widget(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_Widget_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_Widget")
fileprivate func _bjs_struct_lift_Widget_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_Widget_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_Widget() -> Int32 {
    return _bjs_struct_lift_Widget_extern()
}

@_expose(wasm, "bjs_10TestModule_Widget_init")
@_cdecl("bjs_10TestModule_Widget_init")
public func _bjs_10TestModule_Widget_init(_ nameBytes: Int32, _ nameLength: Int32) -> Void {
    #if arch(wasm32)
    let name = String.bridgeJSLiftParameter(nameBytes, nameLength)
    let ret = Widget(name: name)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension Widget.Layout: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> Widget.Layout {
        let padding = Int.bridgeJSStackPop()
        return Widget.Layout(padding: padding)
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
        self.padding.bridgeJSStackPush()
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_Widget_Layout(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_Widget_Layout()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_Widget_Layout")
fileprivate func _bjs_struct_lower_Widget_Layout_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_Widget_Layout_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_Widget_Layout(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_Widget_Layout_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_Widget_Layout")
fileprivate func _bjs_struct_lift_Widget_Layout_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_Widget_Layout_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_Widget_Layout() -> Int32 {
    return _bjs_struct_lift_Widget_Layout_extern()
}

extension Widget.Bounds: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> Widget.Bounds {
        let height = Int.bridgeJSStackPop()
        let width = Int.bridgeJSStackPop()
        return Widget.Bounds(width: width, height: height)
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
        self.width.bridgeJSStackPush()
        self.height.bridgeJSStackPush()
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_Widget_Bounds(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_Widget_Bounds()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_Widget_Bounds")
fileprivate func _bjs_struct_lower_Widget_Bounds_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_Widget_Bounds_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_Widget_Bounds(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_Widget_Bounds_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_Widget_Bounds")
fileprivate func _bjs_struct_lift_Widget_Bounds_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_Widget_Bounds_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_Widget_Bounds() -> Int32 {
    return _bjs_struct_lift_Widget_Bounds_extern()
}

@_expose(wasm, "bjs_10TestModule_Widget_Bounds_init")
@_cdecl("bjs_10TestModule_Widget_Bounds_init")
public func _bjs_10TestModule_Widget_Bounds_init(_ width: Int32, _ height: Int32) -> Void {
    #if arch(wasm32)
    let height = Int.bridgeJSLiftParameter(height)
    let width = Int.bridgeJSLiftParameter(width)
    let ret = Widget.Bounds(width: width, height: height)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Widget_Bounds_static_dimensions_get")
@_cdecl("bjs_10TestModule_Widget_Bounds_static_dimensions_get")
public func _bjs_10TestModule_Widget_Bounds_static_dimensions_get() -> Int32 {
    #if arch(wasm32)
    let ret = Widget.Bounds.dimensions
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Widget_Bounds_static_zero")
@_cdecl("bjs_10TestModule_Widget_Bounds_static_zero")
public func _bjs_10TestModule_Widget_Bounds_static_zero() -> Void {
    #if arch(wasm32)
    let ret = Widget.Bounds.zero()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension Shape: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Shape.bridgeJSMakeTypeHandle()
}

extension Widget: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Widget.bridgeJSMakeTypeHandle()
}

extension Widget.Layout: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Widget.Layout.bridgeJSMakeTypeHandle()
}

extension Widget.Bounds: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Widget.Bounds.bridgeJSMakeTypeHandle()
}

extension Shape.Kind: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Shape.Kind.bridgeJSMakeTypeHandle()
}

extension Widget.Variant: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Widget.Variant.bridgeJSMakeTypeHandle()
}

extension Widget.Layout.Alignment: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Widget.Layout.Alignment.bridgeJSMakeTypeHandle()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "bjs_TestModule_register_type_handles")
fileprivate func _bjs_TestModule_register_type_handles_extern(_ base: UnsafePointer<Int32>?, _ count: Int32)

@_expose(wasm, "bjs_TestModule_register_type_handles")
public func _bjs_TestModule_register_type_handles() {
    let typeIds: [Int32] = [
        Shape.bridgeJSTypeID,
        Widget.bridgeJSTypeID,
        Widget.Layout.bridgeJSTypeID,
        Widget.Bounds.bridgeJSTypeID,
        Shape.Kind.bridgeJSTypeID,
        Widget.Variant.bridgeJSTypeID,
        Widget.Layout.Alignment.bridgeJSTypeID,
    ]
    typeIds.withUnsafeBufferPointer { buffer in
        _bjs_TestModule_register_type_handles_extern(buffer.baseAddress, Int32(buffer.count))
    }
}
#endif