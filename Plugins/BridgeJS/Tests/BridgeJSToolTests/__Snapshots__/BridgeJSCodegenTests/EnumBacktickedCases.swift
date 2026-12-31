extension KeywordMode: _BridgedSwiftCaseEnum {
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerParameter() -> Int32 {
        return bridgeJSRawValue
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftReturn(_ value: Int32) -> KeywordMode {
        return bridgeJSLiftParameter(value)
    }
    @_spi(BridgeJS) @_transparent public static func bridgeJSLiftParameter(_ value: Int32) -> KeywordMode {
        return KeywordMode(bridgeJSRawValue: value)!
    }
    @_spi(BridgeJS) @_transparent public consuming func bridgeJSLowerReturn() -> Int32 {
        return bridgeJSLowerParameter()
    }

    @_spi(BridgeJS) @usableFromInline init?(bridgeJSRawValue: Int32) {
        switch bridgeJSRawValue {
        case 0:
            self = .`default`
        case 1:
            self = .`class`
        case 2:
            self = .plain
        default:
            return nil
        }
    }

    @_spi(BridgeJS) @usableFromInline var bridgeJSRawValue: Int32 {
        switch self {
        case .`default`:
            return 0
        case .`class`:
            return 1
        case .plain:
            return 2
        }
    }
}

extension KeywordTheme: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension KeywordPayload: _BridgedSwiftAssociatedValueEnum {
    @_spi(BridgeJS) @_transparent public static func bridgeJSStackPopPayload(_ caseId: Int32) -> KeywordPayload {
        switch caseId {
        case 0:
            return .`default`(Int.bridgeJSStackPop())
        case 1:
            return .`case`(String.bridgeJSStackPop())
        default:
            fatalError("Unknown KeywordPayload case ID: \(caseId)")
        }
    }

    @_spi(BridgeJS) @_transparent public consuming func bridgeJSStackPushPayload() -> Int32 {
        switch self {
        case .`default`(let param0):
            param0.bridgeJSStackPush()
            return Int32(0)
        case .`case`(let param0):
            param0.bridgeJSStackPush()
            return Int32(1)
        }
    }
}

@_expose(wasm, "bjs_10TestModule_roundTripKeywordMode")
@_cdecl("bjs_10TestModule_roundTripKeywordMode")
public func _bjs_10TestModule_roundTripKeywordMode(_ value: Int32) -> Int32 {
    #if arch(wasm32)
    let value = KeywordMode.bridgeJSLiftParameter(value)
    let ret = roundTripKeywordMode(_: value)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_roundTripKeywordTheme")
@_cdecl("bjs_10TestModule_roundTripKeywordTheme")
public func _bjs_10TestModule_roundTripKeywordTheme(_ valueBytes: Int32, _ valueLength: Int32) -> Void {
    #if arch(wasm32)
    let value = KeywordTheme.bridgeJSLiftParameter(valueBytes, valueLength)
    let ret = roundTripKeywordTheme(_: value)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_10TestModule_roundTripKeywordPayload")
@_cdecl("bjs_10TestModule_roundTripKeywordPayload")
public func _bjs_10TestModule_roundTripKeywordPayload(_ value: Int32) -> Void {
    #if arch(wasm32)
    let value = KeywordPayload.bridgeJSLiftParameter(value)
    let ret = roundTripKeywordPayload(_: value)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension KeywordMode: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = KeywordMode.bridgeJSMakeTypeHandle()
}

extension KeywordTheme: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = KeywordTheme.bridgeJSMakeTypeHandle()
}

extension KeywordPayload: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = KeywordPayload.bridgeJSMakeTypeHandle()
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_jsRoundTripKeywordMode")
fileprivate func bjs_jsRoundTripKeywordMode_extern(_ value: Int32) -> Int32
#else
fileprivate func bjs_jsRoundTripKeywordMode_extern(_ value: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_jsRoundTripKeywordMode(_ value: Int32) -> Int32 {
    return bjs_jsRoundTripKeywordMode_extern(value)
}

func _$jsRoundTripKeywordMode(_ value: KeywordMode) throws(JSException) -> KeywordMode {
    let valueValue = value.bridgeJSLowerParameter()
    let ret = bjs_jsRoundTripKeywordMode(valueValue)
    if let error = _swift_js_take_exception() {
        throw error
    }
    return KeywordMode.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_jsRoundTripKeywordTheme")
fileprivate func bjs_jsRoundTripKeywordTheme_extern(_ valueWord0: Int32, _ valueWord1: Int32, _ valueWord2: Int32) -> Int32
#else
fileprivate func bjs_jsRoundTripKeywordTheme_extern(_ valueWord0: Int32, _ valueWord1: Int32, _ valueWord2: Int32) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_jsRoundTripKeywordTheme(_ valueWord0: Int32, _ valueWord1: Int32, _ valueWord2: Int32) -> Int32 {
    return bjs_jsRoundTripKeywordTheme_extern(valueWord0, valueWord1, valueWord2)
}

func _$jsRoundTripKeywordTheme(_ value: KeywordTheme) throws(JSException) -> KeywordTheme {
    let ret0 = value.bridgeJSWithLoweredParameter { (valueWord0, valueWord1, valueWord2) in
        let ret = bjs_jsRoundTripKeywordTheme(valueWord0, valueWord1, valueWord2)
        return ret
    }
    let ret = ret0
    if let error = _swift_js_take_exception() {
        throw error
    }
    return KeywordTheme.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "bjs_TestModule_register_type_handles")
fileprivate func _bjs_TestModule_register_type_handles_extern(_ base: UnsafePointer<Int32>?, _ count: Int32)

@_expose(wasm, "bjs_TestModule_register_type_handles")
public func _bjs_TestModule_register_type_handles() {
    let typeIds: [Int32] = [
        KeywordMode.bridgeJSTypeID,
        KeywordTheme.bridgeJSTypeID,
        KeywordPayload.bridgeJSTypeID,
    ]
    typeIds.withUnsafeBufferPointer { buffer in
        _bjs_TestModule_register_type_handles_extern(buffer.baseAddress, Int32(buffer.count))
    }
}
#endif