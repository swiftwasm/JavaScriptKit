// bridge-js: skip
// swift-format-ignore-file
// NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
// DO NOT EDIT.
//
// To update this file, just rebuild your project or run
// `swift package bridge-js`.

@_spi(BridgeJS) import JavaScriptKit

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptBigIntSupport", name: "bjs_bigInt64ArrayConstructor_get")
fileprivate func bjs_bigInt64ArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_bigInt64ArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_bigInt64ArrayConstructor_get() -> Int32 {
    return bjs_bigInt64ArrayConstructor_get_extern()
}

func _$bigInt64ArrayConstructor_get() -> JSObject {
    let ret = bjs_bigInt64ArrayConstructor_get()
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptBigIntSupport", name: "bjs_bigUint64ArrayConstructor_get")
fileprivate func bjs_bigUint64ArrayConstructor_get_extern() -> Int32
#else
fileprivate func bjs_bigUint64ArrayConstructor_get_extern() -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_bigUint64ArrayConstructor_get() -> Int32 {
    return bjs_bigUint64ArrayConstructor_get_extern()
}

func _$bigUint64ArrayConstructor_get() -> JSObject {
    let ret = bjs_bigUint64ArrayConstructor_get()
    return JSObject.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptBigIntSupport", name: "bjs_makeBigInt")
fileprivate func bjs_makeBigInt_extern(_ value: Int64) -> Int32
#else
fileprivate func bjs_makeBigInt_extern(_ value: Int64) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_makeBigInt(_ value: Int64) -> Int32 {
    return bjs_makeBigInt_extern(value)
}

func _$makeBigInt(_ value: Int64) -> JSUniqueRef {
    let valueValue = value.bridgeJSLowerParameter()
    let ret = bjs_makeBigInt(valueValue)
    return JSUniqueRef.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptBigIntSupport", name: "bjs_makeUnsignedBigInt")
fileprivate func bjs_makeUnsignedBigInt_extern(_ value: Int64) -> Int32
#else
fileprivate func bjs_makeUnsignedBigInt_extern(_ value: Int64) -> Int32 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_makeUnsignedBigInt(_ value: Int64) -> Int32 {
    return bjs_makeUnsignedBigInt_extern(value)
}

func _$makeUnsignedBigInt(_ value: UInt64) -> JSUniqueRef {
    let valueValue = value.bridgeJSLowerParameter()
    let ret = bjs_makeUnsignedBigInt(valueValue)
    return JSUniqueRef.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptBigIntSupport", name: "bjs_makeInt64")
fileprivate func bjs_makeInt64_extern(_ value: Int32) -> Int64
#else
fileprivate func bjs_makeInt64_extern(_ value: Int32) -> Int64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_makeInt64(_ value: Int32) -> Int64 {
    return bjs_makeInt64_extern(value)
}

func _$makeInt64(_ value: JSObject) -> Int64 {
    let valueValue = value.bridgeJSLowerParameter()
    let ret = bjs_makeInt64(valueValue)
    return Int64.bridgeJSLiftReturn(ret)
}

#if arch(wasm32)
@_extern(wasm, module: "JavaScriptBigIntSupport", name: "bjs_makeUInt64")
fileprivate func bjs_makeUInt64_extern(_ value: Int32) -> Int64
#else
fileprivate func bjs_makeUInt64_extern(_ value: Int32) -> Int64 {
    fatalError("Only available on WebAssembly")
}
#endif
@inline(never) fileprivate func bjs_makeUInt64(_ value: Int32) -> Int64 {
    return bjs_makeUInt64_extern(value)
}

func _$makeUInt64(_ value: JSObject) -> UInt64 {
    let valueValue = value.bridgeJSLowerParameter()
    let ret = bjs_makeUInt64(valueValue)
    return UInt64.bridgeJSLiftReturn(ret)
}