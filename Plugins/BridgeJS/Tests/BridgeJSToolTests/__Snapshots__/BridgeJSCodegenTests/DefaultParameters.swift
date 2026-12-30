extension Status: _BridgedSwiftCaseEnum {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 {
        return bridgeJSRawValue
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int32) -> Status {
        return bridgeJSLiftParameter(value)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int32) -> Status {
        return Status(bridgeJSRawValue: value)!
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
        case 2:
            self = .pending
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
        case .pending:
            return 2
        }
    }
}

extension Config: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> Config {
        let enabled = Bool.bridgeJSStackPop()
        let value = Int.bridgeJSStackPop()
        let name = String.bridgeJSStackPop()
        return Config(name: name, value: value, enabled: enabled)
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
        self.name.bridgeJSStackPush()
        self.value.bridgeJSStackPush()
        self.enabled.bridgeJSStackPush()
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_Config(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_Config()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_Config")
fileprivate func _bjs_struct_lower_Config_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_Config_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_Config(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_Config_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_Config")
fileprivate func _bjs_struct_lift_Config_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_Config_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_Config() -> Int32 {
    return _bjs_struct_lift_Config_extern()
}

extension MathOperations: _BridgedSwiftStruct {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPop() -> MathOperations {
        let baseValue = Double.bridgeJSStackPop()
        return MathOperations(baseValue: baseValue)
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPush() {
        self.baseValue.bridgeJSStackPush()
    }

    init(unsafelyCopying jsObject: JSObject) {
        _bjs_struct_lower_MathOperations(jsObject.bridgeJSLowerParameter())
        self = Self.bridgeJSStackPop()
    }

    func toJSObject() -> JSObject {
        let __bjs_self = self
        __bjs_self.bridgeJSStackPush()
        return JSObject(id: UInt32(bitPattern: _bjs_struct_lift_MathOperations()))
    }
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lower_10TestModule_MathOperations")
fileprivate func _bjs_struct_lower_MathOperations_extern(_ objectId: Int32) -> Void
#else
fileprivate func _bjs_struct_lower_MathOperations_extern(_ objectId: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lower_MathOperations(_ objectId: Int32) -> Void {
    return _bjs_struct_lower_MathOperations_extern(objectId)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "swift_js_struct_lift_10TestModule_MathOperations")
fileprivate func _bjs_struct_lift_MathOperations_extern() -> Int32
#else
fileprivate func _bjs_struct_lift_MathOperations_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_struct_lift_MathOperations() -> Int32 {
    return _bjs_struct_lift_MathOperations_extern()
}

@_expose(wasm, "bjs_10TestModule_MathOperations_init")
@_cdecl("bjs_10TestModule_MathOperations_init")
public func _bjs_10TestModule_MathOperations_init(_ baseValue: Float64) -> Void {
    #if arch(wasm32)
    let baseValue = Double.bridgeJSLiftParameter(baseValue)
    let ret = MathOperations(baseValue: baseValue)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_MathOperations_add")
@_cdecl("bjs_10TestModule_MathOperations_add")
public func _bjs_10TestModule_MathOperations_add(_ a: Float64, _ b: Float64) -> Float64 {
    #if arch(wasm32)
    let b = Double.bridgeJSLiftParameter(b)
    let a = Double.bridgeJSLiftParameter(a)
    let _self = MathOperations.bridgeJSLiftParameter()
    let ret = _self.add(a: a, b: b)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_MathOperations_multiply")
@_cdecl("bjs_10TestModule_MathOperations_multiply")
public func _bjs_10TestModule_MathOperations_multiply(_ a: Float64, _ b: Float64) -> Float64 {
    #if arch(wasm32)
    let b = Double.bridgeJSLiftParameter(b)
    let a = Double.bridgeJSLiftParameter(a)
    let _self = MathOperations.bridgeJSLiftParameter()
    let ret = _self.multiply(a: a, b: b)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_MathOperations_static_subtract")
@_cdecl("bjs_10TestModule_MathOperations_static_subtract")
public func _bjs_10TestModule_MathOperations_static_subtract(_ a: Float64, _ b: Float64) -> Float64 {
    #if arch(wasm32)
    let b = Double.bridgeJSLiftParameter(b)
    let a = Double.bridgeJSLiftParameter(a)
    let ret = MathOperations.subtract(a: a, b: b)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testStringDefault")
@_cdecl("bjs_10TestModule_testStringDefault")
public func _bjs_10TestModule_testStringDefault(_ messageBytes: Int32, _ messageLength: Int32) -> Void {
    #if arch(wasm32)
    let message = String.bridgeJSLiftParameter(messageBytes, messageLength)
    let ret = testStringDefault(message: message)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testNegativeIntDefault")
@_cdecl("bjs_10TestModule_testNegativeIntDefault")
public func _bjs_10TestModule_testNegativeIntDefault(_ value: Int32) -> Int32 {
    #if arch(wasm32)
    let value = Int.bridgeJSLiftParameter(value)
    let ret = testNegativeIntDefault(value: value)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testBoolDefault")
@_cdecl("bjs_10TestModule_testBoolDefault")
public func _bjs_10TestModule_testBoolDefault(_ flag: Int32) -> Int32 {
    #if arch(wasm32)
    let flag = Bool.bridgeJSLiftParameter(flag)
    let ret = testBoolDefault(flag: flag)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testNegativeFloatDefault")
@_cdecl("bjs_10TestModule_testNegativeFloatDefault")
public func _bjs_10TestModule_testNegativeFloatDefault(_ temp: Float32) -> Float32 {
    #if arch(wasm32)
    let temp = Float.bridgeJSLiftParameter(temp)
    let ret = testNegativeFloatDefault(temp: temp)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testDoubleDefault")
@_cdecl("bjs_10TestModule_testDoubleDefault")
public func _bjs_10TestModule_testDoubleDefault(_ precision: Float64) -> Float64 {
    #if arch(wasm32)
    let precision = Double.bridgeJSLiftParameter(precision)
    let ret = testDoubleDefault(precision: precision)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testOptionalDefault")
@_cdecl("bjs_10TestModule_testOptionalDefault")
public func _bjs_10TestModule_testOptionalDefault(_ nameIsSome: Int32, _ nameBytes: Int32, _ nameLength: Int32) -> Void {
    #if arch(wasm32)
    let name = Optional<String>.bridgeJSLiftParameter(nameIsSome, nameBytes, nameLength)
    let ret = testOptionalDefault(name: name)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testOptionalStringDefault")
@_cdecl("bjs_10TestModule_testOptionalStringDefault")
public func _bjs_10TestModule_testOptionalStringDefault(_ greetingIsSome: Int32, _ greetingBytes: Int32, _ greetingLength: Int32) -> Void {
    #if arch(wasm32)
    let greeting = Optional<String>.bridgeJSLiftParameter(greetingIsSome, greetingBytes, greetingLength)
    let ret = testOptionalStringDefault(greeting: greeting)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testMultipleDefaults")
@_cdecl("bjs_10TestModule_testMultipleDefaults")
public func _bjs_10TestModule_testMultipleDefaults(_ titleBytes: Int32, _ titleLength: Int32, _ count: Int32, _ enabled: Int32) -> Void {
    #if arch(wasm32)
    let enabled = Bool.bridgeJSLiftParameter(enabled)
    let count = Int.bridgeJSLiftParameter(count)
    let title = String.bridgeJSLiftParameter(titleBytes, titleLength)
    let ret = testMultipleDefaults(title: title, count: count, enabled: enabled)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testEnumDefault")
@_cdecl("bjs_10TestModule_testEnumDefault")
public func _bjs_10TestModule_testEnumDefault(_ status: Int32) -> Int32 {
    #if arch(wasm32)
    let status = Status.bridgeJSLiftParameter(status)
    let ret = testEnumDefault(status: status)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testComplexInit")
@_cdecl("bjs_10TestModule_testComplexInit")
public func _bjs_10TestModule_testComplexInit(_ greeter: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let greeter = DefaultGreeter.bridgeJSLiftParameter(greeter)
    let ret = testComplexInit(greeter: greeter)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testEmptyInit")
@_cdecl("bjs_10TestModule_testEmptyInit")
public func _bjs_10TestModule_testEmptyInit(_ greeter: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let greeter = EmptyGreeter.bridgeJSLiftParameter(greeter)
    let ret = testEmptyInit(greeter: greeter)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testOptionalStructDefault")
@_cdecl("bjs_10TestModule_testOptionalStructDefault")
public func _bjs_10TestModule_testOptionalStructDefault() -> Void {
    #if arch(wasm32)
    let point = Optional<Config>.bridgeJSLiftParameter()
    let ret = testOptionalStructDefault(point: point)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testOptionalStructWithValueDefault")
@_cdecl("bjs_10TestModule_testOptionalStructWithValueDefault")
public func _bjs_10TestModule_testOptionalStructWithValueDefault() -> Void {
    #if arch(wasm32)
    let point = Optional<Config>.bridgeJSLiftParameter()
    let ret = testOptionalStructWithValueDefault(point: point)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testIntArrayDefault")
@_cdecl("bjs_10TestModule_testIntArrayDefault")
public func _bjs_10TestModule_testIntArrayDefault() -> Void {
    #if arch(wasm32)
    let values = [Int].bridgeJSStackPop()
    let ret = testIntArrayDefault(values: values)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testStringArrayDefault")
@_cdecl("bjs_10TestModule_testStringArrayDefault")
public func _bjs_10TestModule_testStringArrayDefault() -> Void {
    #if arch(wasm32)
    let names = [String].bridgeJSStackPop()
    let ret = testStringArrayDefault(names: names)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testDoubleArrayDefault")
@_cdecl("bjs_10TestModule_testDoubleArrayDefault")
public func _bjs_10TestModule_testDoubleArrayDefault() -> Void {
    #if arch(wasm32)
    let values = [Double].bridgeJSStackPop()
    let ret = testDoubleArrayDefault(values: values)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testBoolArrayDefault")
@_cdecl("bjs_10TestModule_testBoolArrayDefault")
public func _bjs_10TestModule_testBoolArrayDefault() -> Void {
    #if arch(wasm32)
    let flags = [Bool].bridgeJSStackPop()
    let ret = testBoolArrayDefault(flags: flags)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testEmptyArrayDefault")
@_cdecl("bjs_10TestModule_testEmptyArrayDefault")
public func _bjs_10TestModule_testEmptyArrayDefault() -> Void {
    #if arch(wasm32)
    let items = [Int].bridgeJSStackPop()
    let ret = testEmptyArrayDefault(items: items)
    ret.bridgeJSStackPush()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_testMixedWithArrayDefault")
@_cdecl("bjs_10TestModule_testMixedWithArrayDefault")
public func _bjs_10TestModule_testMixedWithArrayDefault(_ nameBytes: Int32, _ nameLength: Int32, _ enabled: Int32) -> Void {
    #if arch(wasm32)
    let enabled = Bool.bridgeJSLiftParameter(enabled)
    let values = [Int].bridgeJSStackPop()
    let name = String.bridgeJSLiftParameter(nameBytes, nameLength)
    let ret = testMixedWithArrayDefault(name: name, values: values, enabled: enabled)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_DefaultGreeter_init")
@_cdecl("bjs_10TestModule_DefaultGreeter_init")
public func _bjs_10TestModule_DefaultGreeter_init(_ nameBytes: Int32, _ nameLength: Int32) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let name = String.bridgeJSLiftParameter(nameBytes, nameLength)
    let ret = DefaultGreeter(name: name)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_DefaultGreeter_name_get")
@_cdecl("bjs_10TestModule_DefaultGreeter_name_get")
public func _bjs_10TestModule_DefaultGreeter_name_get(_ _self: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let _self = DefaultGreeter.bridgeJSLiftParameter(_self)
    let ret = _self.name
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_DefaultGreeter_name_set")
@_cdecl("bjs_10TestModule_DefaultGreeter_name_set")
public func _bjs_10TestModule_DefaultGreeter_name_set(_ _self: UnsafeMutableRawPointer, _ valueBytes: Int32, _ valueLength: Int32) -> Void {
    #if arch(wasm32)
    let value = String.bridgeJSLiftParameter(valueBytes, valueLength)
    let _self = DefaultGreeter.bridgeJSLiftParameter(_self)
    _self.name = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_DefaultGreeter_deinit")
@_cdecl("bjs_10TestModule_DefaultGreeter_deinit")
public func _bjs_10TestModule_DefaultGreeter_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<DefaultGreeter>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension DefaultGreeter: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_DefaultGreeter_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_DefaultGreeter_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_DefaultGreeter_wrap")
fileprivate func _bjs_DefaultGreeter_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_DefaultGreeter_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_DefaultGreeter_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_DefaultGreeter_wrap_extern(pointer)
}

@_expose(wasm, "bjs_10TestModule_EmptyGreeter_init")
@_cdecl("bjs_10TestModule_EmptyGreeter_init")
public func _bjs_10TestModule_EmptyGreeter_init() -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let ret = EmptyGreeter()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_EmptyGreeter_deinit")
@_cdecl("bjs_10TestModule_EmptyGreeter_deinit")
public func _bjs_10TestModule_EmptyGreeter_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<EmptyGreeter>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension EmptyGreeter: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_EmptyGreeter_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_EmptyGreeter_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_EmptyGreeter_wrap")
fileprivate func _bjs_EmptyGreeter_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_EmptyGreeter_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_EmptyGreeter_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_EmptyGreeter_wrap_extern(pointer)
}

@_expose(wasm, "bjs_10TestModule_ConstructorDefaults_init")
@_cdecl("bjs_10TestModule_ConstructorDefaults_init")
public func _bjs_10TestModule_ConstructorDefaults_init(_ nameBytes: Int32, _ nameLength: Int32, _ count: Int32, _ enabled: Int32, _ status: Int32, _ tagIsSome: Int32, _ tagBytes: Int32, _ tagLength: Int32) -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let tag = Optional<String>.bridgeJSLiftParameter(tagIsSome, tagBytes, tagLength)
    let status = Status.bridgeJSLiftParameter(status)
    let enabled = Bool.bridgeJSLiftParameter(enabled)
    let count = Int.bridgeJSLiftParameter(count)
    let name = String.bridgeJSLiftParameter(nameBytes, nameLength)
    let ret = ConstructorDefaults(name: name, count: count, enabled: enabled, status: status, tag: tag)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_ConstructorDefaults_name_get")
@_cdecl("bjs_10TestModule_ConstructorDefaults_name_get")
public func _bjs_10TestModule_ConstructorDefaults_name_get(_ _self: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let _self = ConstructorDefaults.bridgeJSLiftParameter(_self)
    let ret = _self.name
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_ConstructorDefaults_name_set")
@_cdecl("bjs_10TestModule_ConstructorDefaults_name_set")
public func _bjs_10TestModule_ConstructorDefaults_name_set(_ _self: UnsafeMutableRawPointer, _ valueBytes: Int32, _ valueLength: Int32) -> Void {
    #if arch(wasm32)
    let value = String.bridgeJSLiftParameter(valueBytes, valueLength)
    let _self = ConstructorDefaults.bridgeJSLiftParameter(_self)
    _self.name = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_ConstructorDefaults_count_get")
@_cdecl("bjs_10TestModule_ConstructorDefaults_count_get")
public func _bjs_10TestModule_ConstructorDefaults_count_get(_ _self: UnsafeMutableRawPointer) -> Int32 {
    #if arch(wasm32)
    let _self = ConstructorDefaults.bridgeJSLiftParameter(_self)
    let ret = _self.count
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_ConstructorDefaults_count_set")
@_cdecl("bjs_10TestModule_ConstructorDefaults_count_set")
public func _bjs_10TestModule_ConstructorDefaults_count_set(_ _self: UnsafeMutableRawPointer, _ value: Int32) -> Void {
    #if arch(wasm32)
    let value = Int.bridgeJSLiftParameter(value)
    let _self = ConstructorDefaults.bridgeJSLiftParameter(_self)
    _self.count = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_ConstructorDefaults_enabled_get")
@_cdecl("bjs_10TestModule_ConstructorDefaults_enabled_get")
public func _bjs_10TestModule_ConstructorDefaults_enabled_get(_ _self: UnsafeMutableRawPointer) -> Int32 {
    #if arch(wasm32)
    let _self = ConstructorDefaults.bridgeJSLiftParameter(_self)
    let ret = _self.enabled
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_ConstructorDefaults_enabled_set")
@_cdecl("bjs_10TestModule_ConstructorDefaults_enabled_set")
public func _bjs_10TestModule_ConstructorDefaults_enabled_set(_ _self: UnsafeMutableRawPointer, _ value: Int32) -> Void {
    #if arch(wasm32)
    let value = Bool.bridgeJSLiftParameter(value)
    let _self = ConstructorDefaults.bridgeJSLiftParameter(_self)
    _self.enabled = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_ConstructorDefaults_status_get")
@_cdecl("bjs_10TestModule_ConstructorDefaults_status_get")
public func _bjs_10TestModule_ConstructorDefaults_status_get(_ _self: UnsafeMutableRawPointer) -> Int32 {
    #if arch(wasm32)
    let _self = ConstructorDefaults.bridgeJSLiftParameter(_self)
    let ret = _self.status
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_ConstructorDefaults_status_set")
@_cdecl("bjs_10TestModule_ConstructorDefaults_status_set")
public func _bjs_10TestModule_ConstructorDefaults_status_set(_ _self: UnsafeMutableRawPointer, _ value: Int32) -> Void {
    #if arch(wasm32)
    let value = Status.bridgeJSLiftParameter(value)
    let _self = ConstructorDefaults.bridgeJSLiftParameter(_self)
    _self.status = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_ConstructorDefaults_tag_get")
@_cdecl("bjs_10TestModule_ConstructorDefaults_tag_get")
public func _bjs_10TestModule_ConstructorDefaults_tag_get(_ _self: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    let _self = ConstructorDefaults.bridgeJSLiftParameter(_self)
    let ret = _self.tag
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_ConstructorDefaults_tag_set")
@_cdecl("bjs_10TestModule_ConstructorDefaults_tag_set")
public func _bjs_10TestModule_ConstructorDefaults_tag_set(_ _self: UnsafeMutableRawPointer, _ valueIsSome: Int32, _ valueBytes: Int32, _ valueLength: Int32) -> Void {
    #if arch(wasm32)
    let value = Optional<String>.bridgeJSLiftParameter(valueIsSome, valueBytes, valueLength)
    let _self = ConstructorDefaults.bridgeJSLiftParameter(_self)
    _self.tag = value
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_ConstructorDefaults_deinit")
@_cdecl("bjs_10TestModule_ConstructorDefaults_deinit")
public func _bjs_10TestModule_ConstructorDefaults_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<ConstructorDefaults>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension ConstructorDefaults: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_ConstructorDefaults_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_ConstructorDefaults_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_ConstructorDefaults_wrap")
fileprivate func _bjs_ConstructorDefaults_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_ConstructorDefaults_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_ConstructorDefaults_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_ConstructorDefaults_wrap_extern(pointer)
}

extension Config: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Config.bridgeJSMakeTypeHandle()
}

extension MathOperations: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = MathOperations.bridgeJSMakeTypeHandle()
}

extension Status: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Status.bridgeJSMakeTypeHandle()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "bjs_TestModule_register_type_handles")
fileprivate func _bjs_TestModule_register_type_handles_extern(_ base: UnsafePointer<Int32>?, _ count: Int32)

@_expose(wasm, "bjs_TestModule_register_type_handles")
public func _bjs_TestModule_register_type_handles() {
    let typeIds: [Int32] = [
        Config.bridgeJSTypeID,
        MathOperations.bridgeJSTypeID,
        Status.bridgeJSTypeID,
    ]
    typeIds.withUnsafeBufferPointer { buffer in
        _bjs_TestModule_register_type_handles_extern(buffer.baseAddress, Int32(buffer.count))
    }
}
#endif