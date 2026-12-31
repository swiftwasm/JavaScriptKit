extension Precision: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension DataPoint: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> DataPoint {
        let optFlag = Optional<Bool>.bridgeJSStackPop()
        let optCount = Optional<Int>.bridgeJSStackPop()
        let label = String.bridgeJSStackPop()
        let y = Double.bridgeJSStackPop()
        let x = Double.bridgeJSStackPop()
        return DataPoint(x: x, y: y, label: label, optCount: optCount, optFlag: optFlag)
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
        self.x.bridgeJSStackPush()
        self.y.bridgeJSStackPush()
        self.label.bridgeJSStackPush()
        self.optCount.bridgeJSStackPush()
        self.optFlag.bridgeJSStackPush()
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_DataPoint(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_DataPoint()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_DataPoint")
fileprivate func _bjs_struct_lower_DataPoint_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_DataPoint_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_DataPoint(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_DataPoint_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_DataPoint")
fileprivate func _bjs_struct_lift_DataPoint_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_DataPoint_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_DataPoint() -> Int32 {
    return _bjs_struct_lift_DataPoint_extern()
}

@_expose(wasm, "bjs_10TestModule_DataPoint_init")
@_cdecl("bjs_10TestModule_DataPoint_init")
public func _bjs_10TestModule_DataPoint_init(_ x: Float64, _ y: Float64, _ labelBytes: Int32, _ labelLength: Int32, _ optCountIsSome: Int32, _ optCountValue: Int32, _ optFlagIsSome: Int32, _ optFlagValue: Int32) -> Void {
    #if arch(wasm32)
    let optFlag = Optional<Bool>.bridgeJSLiftParameter(optFlagIsSome, optFlagValue)
    let optCount = Optional<Int>.bridgeJSLiftParameter(optCountIsSome, optCountValue)
    let label = String.bridgeJSLiftParameter(labelBytes, labelLength)
    let y = Double.bridgeJSLiftParameter(y)
    let x = Double.bridgeJSLiftParameter(x)
    let ret = DataPoint(x: x, y: y, label: label, optCount: optCount, optFlag: optFlag)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_DataPoint_static_dimensions_get")
@_cdecl("bjs_10TestModule_DataPoint_static_dimensions_get")
public func _bjs_10TestModule_DataPoint_static_dimensions_get() -> Int32 {
    #if arch(wasm32)
    let ret = DataPoint.dimensions
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_DataPoint_static_origin")
@_cdecl("bjs_10TestModule_DataPoint_static_origin")
public func _bjs_10TestModule_DataPoint_static_origin() -> Void {
    #if arch(wasm32)
    let ret = DataPoint.origin()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension Address: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> Address {
        let zipCode = Optional<Int>.bridgeJSStackPop()
        let city = String.bridgeJSStackPop()
        let street = String.bridgeJSStackPop()
        return Address(street: street, city: city, zipCode: zipCode)
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
        self.street.bridgeJSStackPush()
        self.city.bridgeJSStackPush()
        self.zipCode.bridgeJSStackPush()
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_Address(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_Address()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_Address")
fileprivate func _bjs_struct_lower_Address_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_Address_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_Address(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_Address_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_Address")
fileprivate func _bjs_struct_lift_Address_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_Address_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_Address() -> Int32 {
    return _bjs_struct_lift_Address_extern()
}

extension Person: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> Person {
        let email = Optional<String>.bridgeJSStackPop()
        let address = Address.bridgeJSStackPop()
        let age = Int.bridgeJSStackPop()
        let name = String.bridgeJSStackPop()
        return Person(name: name, age: age, address: address, email: email)
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
        self.name.bridgeJSStackPush()
        self.age.bridgeJSStackPush()
        self.address.bridgeJSStackPush()
        self.email.bridgeJSStackPush()
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_Person(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_Person()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_Person")
fileprivate func _bjs_struct_lower_Person_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_Person_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_Person(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_Person_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_Person")
fileprivate func _bjs_struct_lift_Person_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_Person_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_Person() -> Int32 {
    return _bjs_struct_lift_Person_extern()
}

extension Session: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> Session {
        let owner = Greeter.bridgeJSStackPop()
        let id = Int.bridgeJSStackPop()
        return Session(id: id, owner: owner)
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
        self.id.bridgeJSStackPush()
        self.owner.bridgeJSStackPush()
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_Session(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_Session()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_Session")
fileprivate func _bjs_struct_lower_Session_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_Session_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_Session(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_Session_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_Session")
fileprivate func _bjs_struct_lift_Session_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_Session_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_Session() -> Int32 {
    return _bjs_struct_lift_Session_extern()
}

extension Measurement: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> Measurement {
        let optionalPrecision = Optional<Precision>.bridgeJSStackPop()
        let precision = Precision.bridgeJSStackPop()
        let value = Double.bridgeJSStackPop()
        return Measurement(value: value, precision: precision, optionalPrecision: optionalPrecision)
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
        self.value.bridgeJSStackPush()
        self.precision.bridgeJSStackPush()
        self.optionalPrecision.bridgeJSStackPush()
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_Measurement(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_Measurement()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_Measurement")
fileprivate func _bjs_struct_lower_Measurement_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_Measurement_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_Measurement(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_Measurement_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_Measurement")
fileprivate func _bjs_struct_lift_Measurement_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_Measurement_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_Measurement() -> Int32 {
    return _bjs_struct_lift_Measurement_extern()
}

extension ConfigStruct: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> ConfigStruct {
        return ConfigStruct()
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_ConfigStruct(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_ConfigStruct()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_ConfigStruct")
fileprivate func _bjs_struct_lower_ConfigStruct_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_ConfigStruct_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_ConfigStruct(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_ConfigStruct_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_ConfigStruct")
fileprivate func _bjs_struct_lift_ConfigStruct_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_ConfigStruct_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_ConfigStruct() -> Int32 {
    return _bjs_struct_lift_ConfigStruct_extern()
}

@_expose(wasm, "bjs_10TestModule_ConfigStruct_static_maxRetries_get")
@_cdecl("bjs_10TestModule_ConfigStruct_static_maxRetries_get")
public func _bjs_10TestModule_ConfigStruct_static_maxRetries_get() -> Int32 {
    #if arch(wasm32)
    let ret = ConfigStruct.maxRetries
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_ConfigStruct_static_defaultConfig_get")
@_cdecl("bjs_10TestModule_ConfigStruct_static_defaultConfig_get")
public func _bjs_10TestModule_ConfigStruct_static_defaultConfig_get() -> Void {
    #if arch(wasm32)
    let ret = ConfigStruct.defaultConfig
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_ConfigStruct_static_defaultConfig_set")
@_cdecl("bjs_10TestModule_ConfigStruct_static_defaultConfig_set")
public func _bjs_10TestModule_ConfigStruct_static_defaultConfig_set(_ valueBytes: Int32, _ valueLength: Int32) -> Void {
    #if arch(wasm32)
    let value = String.bridgeJSLiftParameter(valueBytes, valueLength)
    ConfigStruct.defaultConfig = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_ConfigStruct_static_timeout_get")
@_cdecl("bjs_10TestModule_ConfigStruct_static_timeout_get")
public func _bjs_10TestModule_ConfigStruct_static_timeout_get() -> Float64 {
    #if arch(wasm32)
    let ret = ConfigStruct.timeout
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_ConfigStruct_static_timeout_set")
@_cdecl("bjs_10TestModule_ConfigStruct_static_timeout_set")
public func _bjs_10TestModule_ConfigStruct_static_timeout_set(_ value: Float64) -> Void {
    #if arch(wasm32)
    let value = Double.bridgeJSLiftParameter(value)
    ConfigStruct.timeout = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_ConfigStruct_static_computedSetting_get")
@_cdecl("bjs_10TestModule_ConfigStruct_static_computedSetting_get")
public func _bjs_10TestModule_ConfigStruct_static_computedSetting_get() -> Void {
    #if arch(wasm32)
    let ret = ConfigStruct.computedSetting
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_ConfigStruct_static_update")
@_cdecl("bjs_10TestModule_ConfigStruct_static_update")
public func _bjs_10TestModule_ConfigStruct_static_update(_ timeout: Float64) -> Float64 {
    #if arch(wasm32)
    let timeout = Double.bridgeJSLiftParameter(timeout)
    let ret = ConfigStruct.update(_: timeout)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension Container: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> Container {
        let optionalObject = Optional<JSObject>.bridgeJSStackPop()
        let object = JSObject.bridgeJSStackPop()
        return Container(object: object, optionalObject: optionalObject)
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
        self.object.bridgeJSStackPush()
        self.optionalObject.bridgeJSStackPush()
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_Container(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_Container()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_Container")
fileprivate func _bjs_struct_lower_Container_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_Container_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_Container(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_Container_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_Container")
fileprivate func _bjs_struct_lift_Container_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_Container_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_Container() -> Int32 {
    return _bjs_struct_lift_Container_extern()
}

extension Vector2D: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> Vector2D {
        let dy = Double.bridgeJSStackPop()
        let dx = Double.bridgeJSStackPop()
        return Vector2D(dx: dx, dy: dy)
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
        self.dx.bridgeJSStackPush()
        self.dy.bridgeJSStackPush()
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_Vector2D(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_Vector2D()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_Vector2D")
fileprivate func _bjs_struct_lower_Vector2D_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_Vector2D_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_Vector2D(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_Vector2D_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_Vector2D")
fileprivate func _bjs_struct_lift_Vector2D_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_Vector2D_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_Vector2D() -> Int32 {
    return _bjs_struct_lift_Vector2D_extern()
}

@_expose(wasm, "bjs_10TestModule_Vector2D_magnitude")
@_cdecl("bjs_10TestModule_Vector2D_magnitude")
public func _bjs_10TestModule_Vector2D_magnitude() -> Float64 {
    #if arch(wasm32)
    let _self = Vector2D.bridgeJSLiftParameter()
    let ret = _self.magnitude()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Vector2D_scaled")
@_cdecl("bjs_10TestModule_Vector2D_scaled")
public func _bjs_10TestModule_Vector2D_scaled(_ factor: Float64) -> Void {
    #if arch(wasm32)
    let factor = Double.bridgeJSLiftParameter(factor)
    let _self = Vector2D.bridgeJSLiftParameter()
    let ret = _self.scaled(by: factor)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Vector2D_describe")
@_cdecl("bjs_10TestModule_Vector2D_describe")
public func _bjs_10TestModule_Vector2D_describe() -> Void {
    #if arch(wasm32)
    let _self = Vector2D.bridgeJSLiftParameter()
    let ret = _self.describe()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Vector2D_dot")
@_cdecl("bjs_10TestModule_Vector2D_dot")
public func _bjs_10TestModule_Vector2D_dot() -> Float64 {
    #if arch(wasm32)
    let components = [Double].bridgeJSStackPop()
    let _self = Vector2D.bridgeJSLiftParameter()
    let ret = _self.dot(_: components)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension PublicSize: _BridgedSwiftStruct {
    @_spi(BridgeJS) public static func bridgeJSStackPop() -> PublicSize {
        let height = Double.bridgeJSStackPop()
        let width = Double.bridgeJSStackPop()
        return PublicSize(width: width, height: height)
    }

    @_spi(BridgeJS) public consuming func bridgeJSStackPush() {
        self.width.bridgeJSStackPush()
        self.height.bridgeJSStackPush()
    }

    public init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_PublicSize(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    public func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_PublicSize()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_PublicSize")
fileprivate func _bjs_struct_lower_PublicSize_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_PublicSize_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_PublicSize(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_PublicSize_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_PublicSize")
fileprivate func _bjs_struct_lift_PublicSize_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_PublicSize_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_PublicSize() -> Int32 {
    return _bjs_struct_lift_PublicSize_extern()
}

@_expose(wasm, "bjs_10TestModule_roundtrip")
@_cdecl("bjs_10TestModule_roundtrip")
public func _bjs_10TestModule_roundtrip() -> Void {
    #if arch(wasm32)
    let session = Person.bridgeJSLiftParameter()
    let ret = roundtrip(_: session)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_roundtripContainer")
@_cdecl("bjs_10TestModule_roundtripContainer")
public func _bjs_10TestModule_roundtripContainer() -> Void {
    #if arch(wasm32)
    let container = Container.bridgeJSLiftParameter()
    let ret = roundtripContainer(_: container)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Greeter_init")
@_cdecl("bjs_10TestModule_Greeter_init")
public func _bjs_10TestModule_Greeter_init(_ nameBytes: Int32, _ nameLength: Int32) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let name = String.bridgeJSLiftParameter(nameBytes, nameLength)
    let ret = Greeter(name: name)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Greeter_greet")
@_cdecl("bjs_10TestModule_Greeter_greet")
public func _bjs_10TestModule_Greeter_greet(_ _self: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let _self = Greeter.bridgeJSLiftParameter(_self)
    let ret = _self.greet()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Greeter_name_get")
@_cdecl("bjs_10TestModule_Greeter_name_get")
public func _bjs_10TestModule_Greeter_name_get(_ _self: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let _self = Greeter.bridgeJSLiftParameter(_self)
    let ret = _self.name
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Greeter_name_set")
@_cdecl("bjs_10TestModule_Greeter_name_set")
public func _bjs_10TestModule_Greeter_name_set(_ _self: UnsafeMutableRawPointer, _ valueBytes: Int32, _ valueLength: Int32) -> Void {
    #if arch(wasm32)
    let value = String.bridgeJSLiftParameter(valueBytes, valueLength)
    let _self = Greeter.bridgeJSLiftParameter(_self)
    _self.name = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Greeter_deinit")
@_cdecl("bjs_10TestModule_Greeter_deinit")
public func _bjs_10TestModule_Greeter_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<Greeter>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension Greeter: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_Greeter_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_Greeter_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_Greeter_wrap")
fileprivate func _bjs_Greeter_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_Greeter_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_Greeter_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_Greeter_wrap_extern(pointer)
}

extension DataPoint: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = DataPoint.bridgeJSMakeTypeHandle()
}

extension Address: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Address.bridgeJSMakeTypeHandle()
}

extension Person: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Person.bridgeJSMakeTypeHandle()
}

extension Session: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Session.bridgeJSMakeTypeHandle()
}

extension Measurement: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Measurement.bridgeJSMakeTypeHandle()
}

extension ConfigStruct: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = ConfigStruct.bridgeJSMakeTypeHandle()
}

extension Container: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Container.bridgeJSMakeTypeHandle()
}

extension Vector2D: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Vector2D.bridgeJSMakeTypeHandle()
}

extension PublicSize: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = PublicSize.bridgeJSMakeTypeHandle()
}

extension Precision: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Precision.bridgeJSMakeTypeHandle()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "bjs_TestModule_register_type_handles")
fileprivate func _bjs_TestModule_register_type_handles_extern(_ base: UnsafePointer<Int32>?, _ count: Int32)

@_expose(wasm, "bjs_TestModule_register_type_handles")
public func _bjs_TestModule_register_type_handles() {
    let typeIds: [Int32] = [
        DataPoint.bridgeJSTypeID,
        Address.bridgeJSTypeID,
        Person.bridgeJSTypeID,
        Session.bridgeJSTypeID,
        Measurement.bridgeJSTypeID,
        ConfigStruct.bridgeJSTypeID,
        Container.bridgeJSTypeID,
        Vector2D.bridgeJSTypeID,
        PublicSize.bridgeJSTypeID,
        Precision.bridgeJSTypeID,
    ]
    typeIds.withUnsafeBufferPointer { buffer in
        _bjs_TestModule_register_type_handles_extern(buffer.baseAddress, Int32(buffer.count))
    }
}
#endif