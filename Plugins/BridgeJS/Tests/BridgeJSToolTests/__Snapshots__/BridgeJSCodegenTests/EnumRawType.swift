extension Theme: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension TSTheme: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension FeatureFlag: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension HttpStatus: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension TSHttpStatus: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension Priority: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension FileSize: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension UserId: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension TokenId: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension SessionId: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension Precision: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension Ratio: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

extension ImportedFlag: _BridgedSwiftEnumNoPayload, _BridgedSwiftRawValueEnum {
}

@_expose(wasm, "bjs_setTheme")
@_cdecl("bjs_setTheme")
public func _bjs_setTheme(_ themeBytes: Int32, _ themeLength: Int32) -> Void {
    #if arch(wasm32)
    let theme = Theme.bridgeJSLiftParameter(themeBytes, themeLength)
    setTheme(_: theme)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_getTheme")
@_cdecl("bjs_getTheme")
public func _bjs_getTheme() -> Void {
    #if arch(wasm32)
    let ret = getTheme()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_roundTripOptionalTheme")
@_cdecl("bjs_roundTripOptionalTheme")
public func _bjs_roundTripOptionalTheme(_ inputIsSome: Int32, _ inputBytes: Int32, _ inputLength: Int32) -> Void {
    #if arch(wasm32)
    let input = Optional<Theme>.bridgeJSLiftParameter(inputIsSome, inputBytes, inputLength)
    let ret = roundTripOptionalTheme(_: input)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_setTSTheme")
@_cdecl("bjs_setTSTheme")
public func _bjs_setTSTheme(_ themeBytes: Int32, _ themeLength: Int32) -> Void {
    #if arch(wasm32)
    let theme = TSTheme.bridgeJSLiftParameter(themeBytes, themeLength)
    setTSTheme(_: theme)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_getTSTheme")
@_cdecl("bjs_getTSTheme")
public func _bjs_getTSTheme() -> Void {
    #if arch(wasm32)
    let ret = getTSTheme()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_roundTripOptionalTSTheme")
@_cdecl("bjs_roundTripOptionalTSTheme")
public func _bjs_roundTripOptionalTSTheme(_ inputIsSome: Int32, _ inputBytes: Int32, _ inputLength: Int32) -> Void {
    #if arch(wasm32)
    let input = Optional<TSTheme>.bridgeJSLiftParameter(inputIsSome, inputBytes, inputLength)
    let ret = roundTripOptionalTSTheme(_: input)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_setFeatureFlag")
@_cdecl("bjs_setFeatureFlag")
public func _bjs_setFeatureFlag(_ flag: Int32) -> Void {
    #if arch(wasm32)
    let flag = FeatureFlag.bridgeJSLiftParameter(flag)
    setFeatureFlag(_: flag)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_getFeatureFlag")
@_cdecl("bjs_getFeatureFlag")
public func _bjs_getFeatureFlag() -> Int32 {
    #if arch(wasm32)
    let ret = getFeatureFlag()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_roundTripOptionalFeatureFlag")
@_cdecl("bjs_roundTripOptionalFeatureFlag")
public func _bjs_roundTripOptionalFeatureFlag(_ inputIsSome: Int32, _ inputValue: Int32) -> Void {
    #if arch(wasm32)
    let input = Optional<FeatureFlag>.bridgeJSLiftParameter(inputIsSome, inputValue)
    let ret = roundTripOptionalFeatureFlag(_: input)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_setHttpStatus")
@_cdecl("bjs_setHttpStatus")
public func _bjs_setHttpStatus(_ status: Int32) -> Void {
    #if arch(wasm32)
    let status = HttpStatus.bridgeJSLiftParameter(status)
    setHttpStatus(_: status)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_getHttpStatus")
@_cdecl("bjs_getHttpStatus")
public func _bjs_getHttpStatus() -> Int32 {
    #if arch(wasm32)
    let ret = getHttpStatus()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_roundTripOptionalHttpStatus")
@_cdecl("bjs_roundTripOptionalHttpStatus")
public func _bjs_roundTripOptionalHttpStatus(_ inputIsSome: Int32, _ inputValue: Int32) -> Void {
    #if arch(wasm32)
    let input = Optional<HttpStatus>.bridgeJSLiftParameter(inputIsSome, inputValue)
    let ret = roundTripOptionalHttpStatus(_: input)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_setTSHttpStatus")
@_cdecl("bjs_setTSHttpStatus")
public func _bjs_setTSHttpStatus(_ status: Int32) -> Void {
    #if arch(wasm32)
    let status = TSHttpStatus.bridgeJSLiftParameter(status)
    setTSHttpStatus(_: status)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_getTSHttpStatus")
@_cdecl("bjs_getTSHttpStatus")
public func _bjs_getTSHttpStatus() -> Int32 {
    #if arch(wasm32)
    let ret = getTSHttpStatus()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_roundTripOptionalHttpStatus")
@_cdecl("bjs_roundTripOptionalHttpStatus")
public func _bjs_roundTripOptionalHttpStatus(_ inputIsSome: Int32, _ inputValue: Int32) -> Void {
    #if arch(wasm32)
    let input = Optional<TSHttpStatus>.bridgeJSLiftParameter(inputIsSome, inputValue)
    let ret = roundTripOptionalHttpStatus(_: input)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_setPriority")
@_cdecl("bjs_setPriority")
public func _bjs_setPriority(_ priority: Int32) -> Void {
    #if arch(wasm32)
    let priority = Priority.bridgeJSLiftParameter(priority)
    setPriority(_: priority)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_getPriority")
@_cdecl("bjs_getPriority")
public func _bjs_getPriority() -> Int32 {
    #if arch(wasm32)
    let ret = getPriority()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_roundTripOptionalPriority")
@_cdecl("bjs_roundTripOptionalPriority")
public func _bjs_roundTripOptionalPriority(_ inputIsSome: Int32, _ inputValue: Int32) -> Void {
    #if arch(wasm32)
    let input = Optional<Priority>.bridgeJSLiftParameter(inputIsSome, inputValue)
    let ret = roundTripOptionalPriority(_: input)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_setFileSize")
@_cdecl("bjs_setFileSize")
public func _bjs_setFileSize(_ size: Int64) -> Void {
    #if arch(wasm32)
    let size = FileSize.bridgeJSLiftParameter(size)
    setFileSize(_: size)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_getFileSize")
@_cdecl("bjs_getFileSize")
public func _bjs_getFileSize() -> Int64 {
    #if arch(wasm32)
    let ret = getFileSize()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_roundTripOptionalFileSize")
@_cdecl("bjs_roundTripOptionalFileSize")
public func _bjs_roundTripOptionalFileSize(_ inputIsSome: Int32, _ inputValue: Int64) -> Void {
    #if arch(wasm32)
    let input = Optional<FileSize>.bridgeJSLiftParameter(inputIsSome, inputValue)
    let ret = roundTripOptionalFileSize(_: input)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_setUserId")
@_cdecl("bjs_setUserId")
public func _bjs_setUserId(_ id: Int32) -> Void {
    #if arch(wasm32)
    let id = UserId.bridgeJSLiftParameter(id)
    setUserId(_: id)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_getUserId")
@_cdecl("bjs_getUserId")
public func _bjs_getUserId() -> Int32 {
    #if arch(wasm32)
    let ret = getUserId()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_roundTripOptionalUserId")
@_cdecl("bjs_roundTripOptionalUserId")
public func _bjs_roundTripOptionalUserId(_ inputIsSome: Int32, _ inputValue: Int32) -> Void {
    #if arch(wasm32)
    let input = Optional<UserId>.bridgeJSLiftParameter(inputIsSome, inputValue)
    let ret = roundTripOptionalUserId(_: input)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_setTokenId")
@_cdecl("bjs_setTokenId")
public func _bjs_setTokenId(_ token: Int32) -> Void {
    #if arch(wasm32)
    let token = TokenId.bridgeJSLiftParameter(token)
    setTokenId(_: token)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_getTokenId")
@_cdecl("bjs_getTokenId")
public func _bjs_getTokenId() -> Int32 {
    #if arch(wasm32)
    let ret = getTokenId()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_roundTripOptionalTokenId")
@_cdecl("bjs_roundTripOptionalTokenId")
public func _bjs_roundTripOptionalTokenId(_ inputIsSome: Int32, _ inputValue: Int32) -> Void {
    #if arch(wasm32)
    let input = Optional<TokenId>.bridgeJSLiftParameter(inputIsSome, inputValue)
    let ret = roundTripOptionalTokenId(_: input)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_setSessionId")
@_cdecl("bjs_setSessionId")
public func _bjs_setSessionId(_ session: Int64) -> Void {
    #if arch(wasm32)
    let session = SessionId.bridgeJSLiftParameter(session)
    setSessionId(_: session)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_getSessionId")
@_cdecl("bjs_getSessionId")
public func _bjs_getSessionId() -> Int64 {
    #if arch(wasm32)
    let ret = getSessionId()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_roundTripOptionalSessionId")
@_cdecl("bjs_roundTripOptionalSessionId")
public func _bjs_roundTripOptionalSessionId(_ inputIsSome: Int32, _ inputValue: Int64) -> Void {
    #if arch(wasm32)
    let input = Optional<SessionId>.bridgeJSLiftParameter(inputIsSome, inputValue)
    let ret = roundTripOptionalSessionId(_: input)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_setPrecision")
@_cdecl("bjs_setPrecision")
public func _bjs_setPrecision(_ precision: Float32) -> Void {
    #if arch(wasm32)
    let precision = Precision.bridgeJSLiftParameter(precision)
    setPrecision(_: precision)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_getPrecision")
@_cdecl("bjs_getPrecision")
public func _bjs_getPrecision() -> Float32 {
    #if arch(wasm32)
    let ret = getPrecision()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_roundTripOptionalPrecision")
@_cdecl("bjs_roundTripOptionalPrecision")
public func _bjs_roundTripOptionalPrecision(_ inputIsSome: Int32, _ inputValue: Float32) -> Void {
    #if arch(wasm32)
    let input = Optional<Precision>.bridgeJSLiftParameter(inputIsSome, inputValue)
    let ret = roundTripOptionalPrecision(_: input)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_setRatio")
@_cdecl("bjs_setRatio")
public func _bjs_setRatio(_ ratio: Float64) -> Void {
    #if arch(wasm32)
    let ratio = Ratio.bridgeJSLiftParameter(ratio)
    setRatio(_: ratio)
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_getRatio")
@_cdecl("bjs_getRatio")
public func _bjs_getRatio() -> Float64 {
    #if arch(wasm32)
    let ret = getRatio()
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_roundTripOptionalRatio")
@_cdecl("bjs_roundTripOptionalRatio")
public func _bjs_roundTripOptionalRatio(_ inputIsSome: Int32, _ inputValue: Float64) -> Void {
    #if arch(wasm32)
    let input = Optional<Ratio>.bridgeJSLiftParameter(inputIsSome, inputValue)
    let ret = roundTripOptionalRatio(_: input)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_processTheme")
@_cdecl("bjs_processTheme")
public func _bjs_processTheme(_ themeBytes: Int32, _ themeLength: Int32) -> Int32 {
    #if arch(wasm32)
    let theme = Theme.bridgeJSLiftParameter(themeBytes, themeLength)
    let ret = processTheme(_: theme)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_convertPriority")
@_cdecl("bjs_convertPriority")
public func _bjs_convertPriority(_ status: Int32) -> Int32 {
    #if arch(wasm32)
    let status = HttpStatus.bridgeJSLiftParameter(status)
    let ret = convertPriority(_: status)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

@_expose(wasm, "bjs_validateSession")
@_cdecl("bjs_validateSession")
public func _bjs_validateSession(_ session: Int64) -> Void {
    #if arch(wasm32)
    let session = SessionId.bridgeJSLiftParameter(session)
    let ret = validateSession(_: session)
    return ret.bridgeJSLowerReturn()
    #else
    fatalError("Only available on WebAssembly")
    #endif
}

extension Theme: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Theme.bridgeJSMakeTypeHandle()
}

extension TSTheme: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = TSTheme.bridgeJSMakeTypeHandle()
}

extension FeatureFlag: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = FeatureFlag.bridgeJSMakeTypeHandle()
}

extension HttpStatus: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = HttpStatus.bridgeJSMakeTypeHandle()
}

extension TSHttpStatus: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = TSHttpStatus.bridgeJSMakeTypeHandle()
}

extension Priority: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Priority.bridgeJSMakeTypeHandle()
}

extension FileSize: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = FileSize.bridgeJSMakeTypeHandle()
}

extension UserId: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = UserId.bridgeJSMakeTypeHandle()
}

extension TokenId: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = TokenId.bridgeJSMakeTypeHandle()
}

extension SessionId: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = SessionId.bridgeJSMakeTypeHandle()
}

extension Precision: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Precision.bridgeJSMakeTypeHandle()
}

extension Ratio: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = Ratio.bridgeJSMakeTypeHandle()
}

extension ImportedFlag: BridgedSwiftGenericBridgeable {
    @_spi(BridgeJS) public static let bridgeJSTypeHandle = ImportedFlag.bridgeJSMakeTypeHandle()
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_takesFeatureFlag")
fileprivate func bjs_takesFeatureFlag_extern(_ flagWord0: Int32, _ flagWord1: Int32, _ flagWord2: Int32) -> Void
#else
fileprivate func bjs_takesFeatureFlag_extern(_ flagWord0: Int32, _ flagWord1: Int32, _ flagWord2: Int32) -> Void {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_takesFeatureFlag(_ flagWord0: Int32, _ flagWord1: Int32, _ flagWord2: Int32) -> Void {
    return bjs_takesFeatureFlag_extern(flagWord0, flagWord1, flagWord2)
}

func _$takesFeatureFlag(_ flag: ImportedFlag) throws(JSException) -> Void {
    flag.bridgeJSWithLoweredParameter { (flagWord0, flagWord1, flagWord2) in
        bjs_takesFeatureFlag(flagWord0, flagWord1, flagWord2)
    }
    if let error = _swift_js_take_exception() {
        throw error
    }
}

#if arch(wasm32)
@_extern(wasm, module: "TestModule", name: "bjs_returnsFeatureFlag")
fileprivate func bjs_returnsFeatureFlag_extern() -> Int32
#else
fileprivate func bjs_returnsFeatureFlag_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_returnsFeatureFlag() -> Int32 {
    return bjs_returnsFeatureFlag_extern()
}

func _$returnsFeatureFlag() throws(JSException) -> ImportedFlag {
    let ret = bjs_returnsFeatureFlag()
    if let error = _swift_js_take_exception() {
        throw error
    }
    return ImportedFlag.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "bjs", name: "bjs_TestModule_register_type_handles")
fileprivate func _bjs_TestModule_register_type_handles_extern(_ base: UnsafePointer<Int32>?, _ count: Int32)

@_expose(wasm, "bjs_TestModule_register_type_handles")
public func _bjs_TestModule_register_type_handles() {
    let typeIds: [Int32] = [
        Theme.bridgeJSTypeID,
        TSTheme.bridgeJSTypeID,
        FeatureFlag.bridgeJSTypeID,
        HttpStatus.bridgeJSTypeID,
        TSHttpStatus.bridgeJSTypeID,
        Priority.bridgeJSTypeID,
        FileSize.bridgeJSTypeID,
        UserId.bridgeJSTypeID,
        TokenId.bridgeJSTypeID,
        SessionId.bridgeJSTypeID,
        Precision.bridgeJSTypeID,
        Ratio.bridgeJSTypeID,
        ImportedFlag.bridgeJSTypeID,
    ]
    typeIds.withUnsafeBufferPointer { buffer in
        _bjs_TestModule_register_type_handles_extern(buffer.baseAddress, Int32(buffer.count))
    }
}
#endif