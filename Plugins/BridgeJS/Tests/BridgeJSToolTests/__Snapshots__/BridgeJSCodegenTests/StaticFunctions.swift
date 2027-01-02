extension Calculator: _BridgedSwiftCaseEnum {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 {
        return bridgeJSRawValue
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int32) -> Calculator {
        return bridgeJSLiftParameter(value)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int32) -> Calculator {
        return Calculator(bridgeJSRawValue: value)!
    }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Int32 {
        return bridgeJSLowerParameter()
    }

    @_spi(BridgeJS) @usableFromInline init?(bridgeJSRawValue: Int32) {
        switch bridgeJSRawValue {
        case 0:
            self = .scientific
        case 1:
            self = .basic
        default:
            return nil
        }
    }

    @_spi(BridgeJS) @usableFromInline var bridgeJSRawValue: Int32 {
        switch self {
        case .scientific:
            return 0
        case .basic:
            return 1
        }
    }
}

@_expose(wasm, "bjs_10TestModule_Calculator_static_square")
@_cdecl("bjs_10TestModule_Calculator_static_square")
public func _bjs_10TestModule_Calculator_static_square(_ value: Int32) -> Int32 {
    #if arch(wasm32)
    let value = Int.bridgeJSLiftParameter(value)
    let ret = Calculator.square(value: value)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Calculator_static_cube")
@_cdecl("bjs_10TestModule_Calculator_static_cube")
public func _bjs_10TestModule_Calculator_static_cube(_ value: Int32) -> Int32 {
    #if arch(wasm32)
    let value = Int.bridgeJSLiftParameter(value)
    let ret = Calculator.cube(value: value)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Calculator_static_version_get")
@_cdecl("bjs_10TestModule_Calculator_static_version_get")
public func _bjs_10TestModule_Calculator_static_version_get() -> Void {
    #if arch(wasm32)
    let ret = Calculator.version
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension APIResult: _BridgedSwiftAssociatedValueEnum {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPopPayload(_ caseId: Int32) -> APIResult {
        switch caseId {
        case 0:
            return .success(String.bridgeJSStackPop())
        case 1:
            return .failure(Int.bridgeJSStackPop())
        default:
            fatalError("Unknown APIResult case ID: \(caseId)")
        }
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPushPayload() -> Int32 {
        switch self {
        case .success(let param0):
            param0.bridgeJSStackPush()
            return Int32(0)
        case .failure(let param0):
            param0.bridgeJSStackPush()
            return Int32(1)
        }
    }
}

@_expose(wasm, "bjs_10TestModule_APIResult_static_roundtrip")
@_cdecl("bjs_10TestModule_APIResult_static_roundtrip")
public func _bjs_10TestModule_APIResult_static_roundtrip(_ value: Int32) -> Void {
    #if arch(wasm32)
    let value = APIResult.bridgeJSLiftParameter(value)
    let ret = APIResult.roundtrip(value: value)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_Utils_String_static_uppercase")
@_cdecl("bjs_10TestModule_Utils_String_static_uppercase")
public func _bjs_10TestModule_Utils_String_static_uppercase(_ textBytes: Int32, _ textLength: Int32) -> Void {
    #if arch(wasm32)
    let text = String.bridgeJSLiftParameter(textBytes, textLength)
    let ret = Utils.String.uppercase(_: text)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_MathUtils_init")
@_cdecl("bjs_10TestModule_MathUtils_init")
public func _bjs_10TestModule_MathUtils_init() -> UnsafeMutableRawPointer {
    #if arch(wasm32)
    let ret = MathUtils()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_MathUtils_static_subtract")
@_cdecl("bjs_10TestModule_MathUtils_static_subtract")
public func _bjs_10TestModule_MathUtils_static_subtract(_ a: Int32, _ b: Int32) -> Int32 {
    #if arch(wasm32)
    let b = Int.bridgeJSLiftParameter(b)
    let a = Int.bridgeJSLiftParameter(a)
    let ret = MathUtils.subtract(a: a, b: b)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_MathUtils_static_add")
@_cdecl("bjs_10TestModule_MathUtils_static_add")
public func _bjs_10TestModule_MathUtils_static_add(_ a: Int32, _ b: Int32) -> Int32 {
    #if arch(wasm32)
    let b = Int.bridgeJSLiftParameter(b)
    let a = Int.bridgeJSLiftParameter(a)
    let ret = MathUtils.add(a: a, b: b)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_MathUtils_multiply")
@_cdecl("bjs_10TestModule_MathUtils_multiply")
public func _bjs_10TestModule_MathUtils_multiply(_ _self: UnsafeMutableRawPointer, _ x: Int32, _ y: Int32) -> Int32 {
    #if arch(wasm32)
    let y = Int.bridgeJSLiftParameter(y)
    let x = Int.bridgeJSLiftParameter(x)
    let _self = MathUtils.bridgeJSLiftParameter(_self)
    let ret = _self.multiply(x: x, y: y)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_MathUtils_static_divide")
@_cdecl("bjs_10TestModule_MathUtils_static_divide")
public func _bjs_10TestModule_MathUtils_static_divide(_ a: Int32, _ b: Int32) -> Int32 {
    #if arch(wasm32)
    let b = Int.bridgeJSLiftParameter(b)
    let a = Int.bridgeJSLiftParameter(a)
    let ret = MathUtils.divide(a: a, b: b)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_MathUtils_static_pi_get")
@_cdecl("bjs_10TestModule_MathUtils_static_pi_get")
public func _bjs_10TestModule_MathUtils_static_pi_get() -> Float64 {
    #if arch(wasm32)
    let ret = MathUtils.pi
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_MathUtils_deinit")
@_cdecl("bjs_10TestModule_MathUtils_deinit")
public func _bjs_10TestModule_MathUtils_deinit(_ pointer: UnsafeMutableRawPointer) -> Void {
    #if arch(wasm32)
    Unmanaged<MathUtils>.fromOpaque(pointer).release()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension MathUtils: ConvertibleToJSValue, _BridgedSwiftHeapObject, _BridgedSwiftProtocolExportable {
    var jsValue: JSValue {
        return .object(JSObject(id: UInt32(bitPattern: _bjs_MathUtils_wrap(Unmanaged.passRetained(self).toOpaque()))))
    }
    consuming func bridgeJSLowerAsProtocolReturn() -> Int32 {
        _bjs_MathUtils_wrap(Unmanaged.passRetained(self).toOpaque())
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_MathUtils_wrap")
fileprivate func _bjs_MathUtils_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32
#else
fileprivate func _bjs_MathUtils_wrap_extern(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func _bjs_MathUtils_wrap(_ pointer: UnsafeMutableRawPointer) -> Int32 {
    return _bjs_MathUtils_wrap_extern(pointer)
}

extension Calculator: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Calculator.bridgeJSMakeTypeHandle()
}

extension APIResult: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = APIResult.bridgeJSMakeTypeHandle()
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "bjs_TestModule_register_type_handles")
fileprivate func _bjs_TestModule_register_type_handles_extern(_ base: UnsafePointer<Int32>?, _ count: Int32)

@_expose(wasm, "bjs_TestModule_register_type_handles")
public func _bjs_TestModule_register_type_handles() {
    let typeIds: [Int32] = [
        Calculator.bridgeJSTypeID,
        APIResult.bridgeJSTypeID,
    ]
    typeIds.withUnsafeBufferPointer { buffer in
        _bjs_TestModule_register_type_handles_extern(buffer.baseAddress, Int32(buffer.count))
    }
}
#endif